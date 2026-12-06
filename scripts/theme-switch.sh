#!/usr/bin/env bash
# Theme switcher for Niri + Noctalia + Kitty
# Reads theme JSON files from ~/niri-noctalia-dotfiles/themes/

set -euo pipefail

DOTFILES_DIR="$HOME/niri-noctalia-dotfiles"
THEMES_DIR="$DOTFILES_DIR/themes"
CONFIG_DIR="$HOME/.config"

# Find available themes
mapfile -t THEMES < <(find "$THEMES_DIR" -name "*.json" -exec basename {} .json \; | sort)

if [[ ${#THEMES[@]} -eq 0 ]]; then
    echo "No themes found in $THEMES_DIR"
    exit 1
fi

usage() {
    cat <<EOF
Usage: $0 [THEME]

Available themes:
$(printf '  %s\n' "${THEMES[@]}")

If no theme specified, shows interactive menu (requires fzf).

Examples:
  $0                    # Interactive menu
  $0 kanagawa-dragon    # Set theme directly
  $0 --list             # List available themes
EOF
}

get_current_theme() {
    if [[ -f "$CONFIG_DIR/niri/current-theme" ]]; then
        cat "$CONFIG_DIR/niri/current-theme"
    else
        echo "kanagawa-dragon"
    fi
}

apply_theme() {
    local theme="$1"
    local theme_file="$THEMES_DIR/$theme.json"

    if [[ ! -f "$theme_file" ]]; then
        echo "Error: Theme file not found: $theme_file"
        return 1
    fi

    echo "Applying theme: $theme"

    # Read colors from JSON (requires jq)
    local bg fg primary secondary accent error surface surface_variant on_surface outline
    bg=$(jq -r '.background' "$theme_file")
    fg=$(jq -r '.foreground' "$theme_file")
    primary=$(jq -r '.primary' "$theme_file")
    secondary=$(jq -r '.secondary' "$theme_file")
    accent=$(jq -r '.accent' "$theme_file")
    error=$(jq -r '.error' "$theme_file")
    surface=$(jq -r '.surface' "$theme_file")
    surface_variant=$(jq -r '.surface_variant' "$theme_file")
    on_surface=$(jq -r '.on_surface' "$theme_file")
    outline=$(jq -r '.outline' "$theme_file")

    # Save current theme
    echo "$theme" > "$CONFIG_DIR/niri/current-theme"

    # 1. Update Noctalia colors.json
    cat > "$CONFIG_DIR/noctalia/colors.json" <<EOF
{
  "mPrimary": "$primary",
  "mOnPrimary": "$surface",
  "mSecondary": "$secondary",
  "mOnSecondary": "$surface",
  "mTertiary": "$accent",
  "mOnTertiary": "$surface",
  "mError": "$error",
  "mOnError": "$surface",
  "mSurface": "$surface",
  "mOnSurface": "$on_surface",
  "mSurfaceVariant": "$surface_variant",
  "mOnSurfaceVariant": "$on_surface",
  "mOutline": "$outline",
  "mShadow": "#000000",
  "mHover": "$accent",
  "mOnHover": "$surface"
}
EOF

    # 2. Generate Kitty theme
    cat > "$CONFIG_DIR/kitty/theme-$theme.conf" <<EOF
# $theme theme for Kitty (auto-generated)
background $bg
foreground $fg
cursor $primary
selection_background $primary
selection_foreground $bg

color0 $surface
color1 $error
color2 $secondary
color3 $accent
color4 $primary
color5 $primary
color6 $secondary
color7 $fg
color8 $outline
color9 $error
color10 $secondary
color11 $accent
color12 $primary
color13 $primary
color14 $secondary
color15 $fg

active_border_color $primary
inactive_border_color $outline
url_color $primary
EOF

    # Update Kitty current-theme symlink
    ln -sf "$CONFIG_DIR/kitty/theme-$theme.conf" "$CONFIG_DIR/kitty/current-theme.conf"

    # 3. Update Niri background color
    sed -i "s/background-color \"#[a-fA-F0-9]\{6\}\"/background-color \"$bg\"/" "$CONFIG_DIR/niri/config.kdl"

    # 4. Reload configurations
    noctalia msg config-reload 2>/dev/null || echo "Noctalia reload failed (not running?)"
    niri msg action reload-config 2>/dev/null || echo "Niri reload failed (not running?)"

    echo "✓ Theme '$theme' applied successfully"
}

# Main
if [[ $# -eq 0 ]]; then
    if command -v fzf >/dev/null 2>&1; then
        SELECTED=$(printf '%s\n' "${THEMES[@]}" | fzf --prompt="Select theme: " --header="Current: $(get_current_theme)")
        [[ -n "$SELECTED" ]] && apply_theme "$SELECTED"
    else
        echo "Current theme: $(get_current_theme)"
        echo "Available themes: ${THEMES[*]}"
        read -p "Enter theme name: " SELECTED
        [[ -n "$SELECTED" ]] && apply_theme "$SELECTED"
    fi
elif [[ "$1" == "--list" ]]; then
    printf '%s\n' "${THEMES[@]}"
else
    apply_theme "$1"
fi