#!/bin/bash
# Wait for awww-daemon (up to ~10 s)
for _ in $(seq 1 20); do
    awww query >/dev/null 2>&1 && break
    sleep 0.5
done

# Restore the last wallpaper, if there is one
awww restore >/dev/null 2>&1

# Nothing showing (first login): set the default
if ! awww query 2>/dev/null | grep -q 'image:'; then
    awww img "$HOME/Pictures/wallpapers/1155716.png"
fi
