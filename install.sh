#!/bin/bash

set -Eeuo pipefail

trap 'echo "ERROR: Script failed at line $LINENO."' ERR

if [ "$(id -u)" = 0 ]; then
    echo ":: This script shouldn't be run as root."
    exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

root_fs=$(findmnt -no FSTYPE /)

if [[ "$root_fs" == "btrfs" ]]; then
    echo ":: Btrfs detected. Use a Btrfs-compatible swapfile setup."
    exit 1
fi

# temporary directories
rofi_tmp=""
sddm_tmp=""
SUDO_KEEPALIVE_PID=""

# cleanup
cleanup() {
    if [[ -n "$rofi_tmp" && -d "$rofi_tmp" ]]; then
        rm -rf -- "$rofi_tmp"
    fi

    if [[ -n "$sddm_tmp" && -d "$sddm_tmp" ]]; then
        rm -rf -- "$sddm_tmp"
    fi

    if [[ -n "$SUDO_KEEPALIVE_PID" ]]; then
        kill "$SUDO_KEEPALIVE_PID" 2>/dev/null || true
    fi
}

trap cleanup EXIT

# authenticate once
echo ":: Administrator authentication required."
sudo -v

# keep sudo authentication alive
while true; do
    sudo -n true
    sleep 60
done 2>/dev/null &

SUDO_KEEPALIVE_PID=$!

clear
GREEN='\033[0;32m'
NONE='\033[0m'

# -----------------------------------------------------
# functions
# -----------------------------------------------------


# required packages for the installer
installer_packages=(
    "wget"
    "unzip"
    "gum"
    "figlet"
)
# retry failed commands
_retry() {
    local attempts=3
    local delay=5
    local count=1

    until "$@"; do
        if (( count >= attempts )); then
            echo ":: Command failed after $attempts attempts."
            return 1
        fi

        echo ":: Command failed. Retrying in ${delay}s... ($count/$attempts)"
        sleep "$delay"
        ((count += 1))
    done
}

# -----------------------------------------------------
# in the beningging
# -----------------------------------------------------

_retry sudo pacman -Syu --noconfirm
if ! command -v yay &>/dev/null; then
    echo ":: yay is not installed."
    exit 1
fi
echo

_retry sudo pacman -S --needed --noconfirm "${installer_packages[@]}"

if gum confirm "Have you checked the installation script before running?" ;then
    echo
    echo ":: Installing Hyprland and additional packages"
    echo
elif [ $? -eq 130 ]; then
    exit 130
else
    echo
    echo ":: Installation canceled."
    exit 1;
fi


# -----------------------------------------------------
# install required packages
# -----------------------------------------------------
echo ":: Checking that required packages are installed..."
echo

echo -e "${GREEN}"
cat <<"EOF"
 _   _                  _                 _
| | | |_   _ _ __  _ __| | __ _ _ __   __| |
| |_| | | | | '_ \| '__| |/ _` | '_ \ / _` |
|  _  | |_| | |_) | |  | | (_| | | | | (_| |
|_| |_|\__, | .__/|_|  |_|\__,_|_| |_|\__,_|
       |___/|_|

EOF
echo -e "${NONE}"

echo "Are you using systemd-boot or grub?"
boot=$(gum choose systemd-boot grub)
os_probe=false
if [[ "$boot" == "grub" ]] && gum confirm "Detect other operating systems (dual boot)?"; then
    os_probe=true
fi

# make yay faster - do not use compression
sudo sed -i "s/PKGEXT=.*/PKGEXT='.pkg.tar'/g" /etc/makepkg.conf
sudo sed -i "s/SRCEXT=.*/SRCEXT='.src.tar'/g" /etc/makepkg.conf

# -----------------------------------------------------
# core packages
# -----------------------------------------------------

echo -e "${GREEN}"
figlet "CorePackages"
echo -e "${NONE}"

# packages
_retry sudo pacman -S --needed --noconfirm hyprland rofi dunst libnotify hyprlock xdg-desktop-portal-hyprland xdg-desktop-portal-gtk sddm \
                vim zsh starship qt5-wayland qt6-wayland cliphist \
                thunar gvfs thunar-volman tumbler thunar-archive-plugin ark \
                network-manager-applet brightnessctl gnome-keyring libsecret bluez bluez-utils \
                slurp grim xclip wl-clipboard swappy polkit-gnome playerctl pacman-contrib pavucontrol blueman \
                woff2-font-awesome otf-font-awesome ttf-fira-sans ttf-nerd-fonts-symbols \
                ttf-firacode-nerd ttf-jetbrains-mono-nerd qt5-quickcontrols2 qt5-svg gnome-themes-extra breeze-icons breeze-cursors nwg-look
_retry yay -S --needed --noconfirm waybar-git wlogout qogir-gtk-theme gtk-engine-murrine qt5-graphicaleffects

# -----------------------------------------------------
# apps
# -----------------------------------------------------

# gui apps
echo -e "${GREEN}"
figlet "GUI Apps"
echo -e "${NONE}"
_retry sudo pacman -S --needed --noconfirm okular feh gwenview haruna firefox konsole kate code obs-studio
# Code - OSS extensions
code --install-extension "$SCRIPT_DIR/extensions/CoderCoder.codercoder-dark-theme-1.2.6.vsix" || echo ":: WARNING: VS Code extension failed, continuing"
_retry yay -S --needed --noconfirm pamac-all awww
_retry yay -S --needed --noconfirm gswww-git || echo ":: WARNING: gswww-git failed, continuing"
_retry yay -S --needed --noconfirm github-desktop-bin || echo ":: WARNING: github-desktop-bin failed, continuing"
sudo ln -sf /usr/bin/awww /usr/bin/swww

# set default apps
unset BROWSER
xdg-settings set default-web-browser firefox.desktop
sudo mkdir -p /usr/lib/firefox/distribution
sudo cp -f "$SCRIPT_DIR/config/firefox/distribution/policies.json" \
    /usr/lib/firefox/distribution/policies.json
xdg-mime default org.kde.kate.desktop text/plain text/x-shellscript text/x-csrc
xdg-mime default org.kde.gwenview.desktop image/png image/jpeg

# terminal utils
echo -e "${GREEN}"
figlet "TerminalUtils"
echo -e "${NONE}"
_retry sudo pacman -S --needed --noconfirm tmux fastfetch cava yazi htop fzf zoxide pkgfile
_retry yay -S --needed --noconfirm peaclock || echo ":: WARNING: peaclock failed, continuing"
_retry sudo pkgfile -u || echo ":: WARNING: pkgfile update failed, continuing"

# -----------------------------------------------------
# configs and themes
# -----------------------------------------------------

# dotfiles
echo -e "${GREEN}"
figlet "Dotfiles"
echo -e "${NONE}"

cp -rf ./config/.gtkrc-2.0 ./config/.Xresources ./config/.bashrc ./config/.zshrc ~/
cp -rf ./config/dunst ./config/gtk-3.0 ./config/gtk-4.0 ./config/hypr \
    ./config/scripts ./config/Thunar ./config/waybar ./config/fontconfig \
    ./config/wlogout ./config/fastfetch ./config/starship.toml \
    "./config/Code - OSS" \
    "./config/GitHub Desktop" \
    ~/.config
cp -f ./config/katerc ~/.config/
mkdir -p ~/.peaclock
cp -f ./config/peaclock/config ~/.peaclock/config
sudo sed -i "s/Inherits=.*/Inherits=Qogir-Dark/g" /usr/share/icons/default/index.theme
cp -f ./config/konsolerc ~/.config/
cp -f ./config/kdeglobals ~/.config/
mkdir -p ~/.local/share/konsole && cp -f ./config/konsole/* ~/.local/share/konsole/

# rofi
echo -e "${GREEN}"
figlet "Rofi"
echo -e "${NONE}"

rofi_tmp=$(mktemp -d)

clone_rofi() {
    rm -rf "$rofi_tmp/rofi"
    git clone --depth=1 https://github.com/adi1090x/rofi.git "$rofi_tmp/rofi"
}

_retry clone_rofi

(
    cd "$rofi_tmp/rofi"
    chmod +x setup.sh
    ./setup.sh
)

# Remove xterm
if pacman -Qq xterm &>/dev/null; then
    sudo pacman -R --noconfirm xterm || true
fi

# sddm
echo -e "${GREEN}"
figlet "SDDM"
echo -e "${NONE}"
sudo systemctl enable sddm
sddm_tmp=$(mktemp -d)

clone_sddm() {
    rm -rf "$sddm_tmp/simple-sddm"
    git clone --depth=1 https://github.com/JaKooLit/simple-sddm.git "$sddm_tmp/simple-sddm"
}


_retry clone_sddm
sudo mkdir -p /usr/share/sddm/themes/simple-sddm
sudo cp -a "$sddm_tmp/simple-sddm/." /usr/share/sddm/themes/simple-sddm/


sudo cp ./config/sddm/theme.conf ./config/sddm/theme.conf.user /usr/share/sddm/themes/simple-sddm/
sudo mkdir -p /etc/sddm.conf.d
printf '[Theme]\nCurrent=simple-sddm\n' | sudo tee /etc/sddm.conf.d/99-theme.conf

# wallpapers and screenshots
echo -e "${GREEN}"
figlet "WallpapersScreenshots"
echo -e "${NONE}"
mkdir -p ~/Pictures/screenshots ~/Pictures/wallpapers
cp wallpapers/* ~/Pictures/wallpapers/

# system configs
echo -e "${GREEN}"
figlet "SystemConfigs"
echo -e "${NONE}"
sudo systemctl enable bluetooth
sudo systemctl enable fstrim.timer

# swapfile
echo -e "${GREEN}"

if [[ ! -f /swapfile ]]; then
    sudo mkswap -U clear --size 8G --file /swapfile
fi

if ! swapon --show=NAME --noheadings | grep -Fxq /swapfile; then
    sudo swapon /swapfile
fi

if ! grep -qE '^[[:space:]]*/swapfile[[:space:]]' /etc/fstab; then
    echo "/swapfile none swap defaults 0 0" | sudo tee -a /etc/fstab
fi


# -----------------------------------------------------
# kernel and drivers
# -----------------------------------------------------

# zen kernel
echo -e "${GREEN}"
figlet "ZenKernel"
echo -e "${NONE}"
_retry sudo pacman -S --needed --noconfirm linux-zen linux-zen-headers
if [[ "$boot" == "systemd-boot" ]]; then
    sudo reinstall-kernels
elif [[ "$boot" == "grub" ]]; then
    sudo dracut-rebuild
    sudo mkdir -p /boot/grub/themes
    sudo mkdir -p /boot/grub/themes/CyberRe
    sudo cp -a ./config/grub/CyberRe/. /boot/grub/themes/CyberRe/
    sudo sed -i 's|^#\?GRUB_THEME=.*|GRUB_THEME="/boot/grub/themes/CyberRe/theme.txt"|' /etc/default/grub
    grep -q '^GRUB_THEME=' /etc/default/grub || echo 'GRUB_THEME="/boot/grub/themes/CyberRe/theme.txt"' | sudo tee -a /etc/default/grub
    sudo sed -i 's|^#\?GRUB_GFXMODE=.*|GRUB_GFXMODE=3000x2000,auto|' /etc/default/grub
    sudo grub-mkconfig -o /boot/grub/grub.cfg
    if [[ "$os_probe" == true ]]; then
        sudo pacman -S --needed --noconfirm os-prober
        sudo sed -i 's/^#\?GRUB_DISABLE_OS_PROBER=.*/GRUB_DISABLE_OS_PROBER=false/' /etc/default/grub
        grep -q '^GRUB_DISABLE_OS_PROBER=' /etc/default/grub || echo 'GRUB_DISABLE_OS_PROBER=false' | sudo tee -a /etc/default/grub
    fi
else
    echo ":: Invalid bootloader selection."
    exit 1
fi

# # cleanup
# echo -e "${GREEN}"
# figlet "Cleanup"
# echo -e "${NONE}"
# orphans=$(pacman -Qtdq || true)
#
# if [[ -n "$orphans" ]]; then
#     sudo pacman -Rns --noconfirm $orphans
# fi
#
# yay -Sc --noconfirm

# default shell
chsh -s "$(command -v zsh)"

echo -e "${GREEN}"
figlet "Done"
echo -e "${NONE}"

echo
echo "DONE! Please reboot your system!"
