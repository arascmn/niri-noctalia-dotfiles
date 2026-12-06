#!/usr/bin/env bash
# Wallpaper Rotation for Niri (using swww)
# Dependencies: swww, swww-daemon, jq

WALLPAPER_DIR="$HOME/.config/niri/wallpapers"
INTERVAL="${1:-300}"  # seconds, default 5 minutes
TRANSITION="--transition-type wipe --transition-angle 45 --transition-duration 2 --transition-fps 60"

# Create symlink to dotfiles wallpapers if not exists
if [[ ! -d "$WALLPAPER_DIR" ]]; then
    mkdir -p "$(dirname "$WALLPAPER_DIR")"
    ln -sf "$HOME/niri-noctalia-dotfiles/wallpapers" "$WALLPAPER_DIR"
fi

# Start swww-daemon if not running
if ! pgrep -x "swww-daemon" > /dev/null; then
    swww-daemon &
    sleep 1
fi

# Get wallpaper list
mapfile -t WALLPAPERS < <(find "$WALLPAPER_DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) | sort)

if [[ ${#WALLPAPERS[@]} -eq 0 ]]; then
    echo "No wallpapers found in $WALLPAPER_DIR"
    exit 1
fi

echo "Found ${#WALLPAPERS[@]} wallpapers. Rotating every ${INTERVAL}s..."

# Randomize initial
RANDOM_INDEX=$((RANDOM % ${#WALLPAPERS[@]}))
swww img "${WALLPAPERS[$RANDOM_INDEX]}" $TRANSITION

# Loop
while true; do
    sleep "$INTERVAL"
    RANDOM_INDEX=$((RANDOM % ${#WALLPAPERS[@]}))
    swww img "${WALLPAPERS[$RANDOM_INDEX]}" $TRANSITION
done