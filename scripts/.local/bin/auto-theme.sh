#!/usr/bin/env bash
set -euo pipefail

WALL_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/wallpapers"
HOUR=$(date +%H)

set_wallpaper() {
    local key="$1"
    local base="$2"
    for ext in png jpg jpeg webp; do
        if [ -f "$WALL_DIR/$base.$ext" ]; then
            gsettings set org.gnome.desktop.background "$key" "file://$WALL_DIR/$base.$ext"
            return 0
        fi
    done
}

# Apply custom day/night wallpapers if present
set_wallpaper picture-uri day
set_wallpaper picture-uri-dark night
gsettings set org.gnome.desktop.background picture-options 'zoom'

# Switch to dark mode between 16:00 and 06:00, light mode otherwise
if (( 10#$HOUR >= 16 || 10#$HOUR < 6 )); then
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
else
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-light'
fi
