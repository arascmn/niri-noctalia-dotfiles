#!/usr/bin/env bash
# Screenshot utility for Niri + Noctalia
# Dependencies: grim, slurp, (optional) swappy, wl-clipboard

set -euo pipefail

SAVE_DIR="$(xdg-user-dir PICTURES)/Screenshots"
mkdir -p "$SAVE_DIR"

FILENAME="Screenshot from $(date '+%Y-%m-%d %H-%M-%S').png"
FILEPATH="$SAVE_DIR/$FILENAME"

MODE="${1:-region}"

case "$MODE" in
    region)
        # Select region with slurp, capture with grim
        grim -g "$(slurp)" "$FILEPATH"
        ;;
    screen)
        # Full screen
        grim "$FILEPATH"
        ;;
    window)
        # Active window - requires jq
        GEOMETRY=$(niri msg windows | jq -r '.[] | select(.focused == true) | "\(.x),\(.y) \(.width)x\(.height)"')
        if [[ -n "$GEOMETRY" ]]; then
            grim -g "$GEOMETRY" "$FILEPATH"
        else
            grim -g "$(slurp)" "$FILEPATH"
        fi
        ;;
    *)
        echo "Usage: $0 [region|screen|window]"
        exit 1
        ;;
esac

# Copy to clipboard
wl-copy < "$FILEPATH"

# Open in swappy if available (for annotation)
if command -v swappy >/dev/null 2>&1; then
    swappy -f "$FILEPATH" -o "$FILEPATH" &
fi

# Notify
notify-send "Screenshot" "Saved to $FILENAME" -i "$FILEPATH" 2>/dev/null || true

echo "$FILEPATH"