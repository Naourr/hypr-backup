# Hyprland setup for EndeavourOS

My personal Hyprland desktop (Waybar, Rofi, Konsole, Thunar, custom GRUB and login screen) as a one-shot install script for a **fresh EndeavourOS** install.
Based on [while1618/hyprland-install-script](https://github.com/while1618/hyprland-install-script).

<img width="3000" height="2000" alt="1" src="https://github.com/user-attachments/assets/cf12f4e3-0a57-4391-9dff-4daa1601dfdb" />
<img width="3000" height="2000" alt="3" src="https://github.com/user-attachments/assets/11890e3c-3a9f-4882-a4fa-61aeec76a675" />
<img width="3000" height="2000" alt="2" src="https://github.com/user-attachments/assets/15da0ec1-2252-47f6-864f-1431df585a29" />

> [!WARNING]
> **Run this on a blank slate only.** The script overwrites things without asking:
> `~/.zshrc`, `~/.bashrc`, most of `~/.config`, `/etc/default/grub`, the login screen (SDDM) config,
> `/etc/makepkg.conf` and the default cursor theme. It also adds an 8 GB swapfile, installs the
> `linux-zen` kernel, makes zsh your default shell.
>
> **Not recommended for an existing system.** If you already have a setup you like, back it up
> or install fresh instead.

## Install

1. Install EndeavourOS (online install) and choose **No Desktop**.
2. Boot, log in at the terminal with your normal user (not root).
3. Run:
   ```bash
   git clone https://github.com/Naourr/hypr-backup
   cd hypr-backup
   script -q ~/install.log -c "bash install.sh"
   ```
4. Answer the questions: **yes** to continue, your bootloader (**grub** or **systemd-boot**), and **yes** to the
   dual boot question if you have another OS, so it shows up in the boot menu.
5. It takes a while (Waybar compiles from source), so don't walk away for good: it asks for your **password**
   at the start, and again **near the end** (to change your shell to zsh). If you miss that prompt the install
   just waits for you. When it says DONE, reboot, and pick the **Hyprland**
   session on the login screen.

**If it stops with an error** , check `~/install.log` and run the script again.
It is safe to re-run after a failed or partial install. Again, don't re-run it on a finished system you have customised
because it will overwrite your changes.

## Keybindings

`SUPER` is the Windows key.

| Keys | Action |
|---|---|
| `SUPER + Q` | Close window |
| `SUPER + W` | Firefox |
| `SUPER + E` | Thunar (files) |
| `SUPER + R` | Konsole (terminal) |
| `SUPER + P` | Screenshot (area or fullscreen, saved to `~/Pictures/screenshots` and copied) |
| `SUPER + T` | Toggle floating window |
| `SUPER + A` | App launcher (Rofi) |
| `SUPER + D` | GitHub Desktop |
| `SUPER + F` | Fullscreen |
| `SUPER + C` | VS Code |

Also: `esc` close overlaying window, `SUPER + O` OBS, `SUPER + 1-0` switch workspace, `SUPER + SHIFT + 1-0` move window to workspace.

## How to...

**Bluetooth:** open **Bluetooth Manager** from the App launcher.

**Change the wallpaper:** open **gswww** from the App launcher and pick an image. The lock screen has its own background: change `path =` in `~/.config/hypr/hyprlock.conf`.

**Install software:** **Pamac** ("Add/Remove Software" in the App launcher) is a graphical package manager.
To get AUR packages in it: Pamac, then Preferences, then Third Party, and enable AUR.

**Remove the startup windows:** at login three Konsole windows open (fastfetch, yazi, peaclock) through `splash.sh`.
To turn them off, open `~/.config/hypr/hyprland.lua` and delete this line (or put `--` in front of it):
```lua
hl.exec_cmd("~/.config/scripts/splash.sh")
```
Takes effect on the next login.

## Credits

- [while1618/hyprland-install-script](https://github.com/while1618/hyprland-install-script): the base of the script and configs
- [adi1090x/rofi](https://github.com/adi1090x/rofi): Rofi themes
- [JaKooLit/simple-sddm](https://github.com/JaKooLit/simple-sddm): login screen theme
- CyberRe GRUB theme by henrique42henk (CC0), https://www.pling.com/p/1420727/
- Coder Coder Dark Theme for VS Code
