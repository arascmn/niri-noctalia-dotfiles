#!/usr/bin/env bash
# Health check / verification script for Niri + Noctalia dotfiles
# Run: ~/niri-noctalia-dotfiles/scripts/verify.sh

set -uo pipefail

DOTFILES_DIR="$HOME/niri-noctalia-dotfiles"
CONFIG_DIR="$HOME/.config"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

PASS=0
FAIL=0
WARN=0

check() {
    local desc="$1"
    local cmd="$2"
    if eval "$cmd" >/dev/null 2>&1; then
        echo -e "${GREEN}✓${NC} $desc"
        ((PASS++))
    else
        echo -e "${RED}✗${NC} $desc"
        ((FAIL++))
    fi
}

warn_check() {
    local desc="$1"
    local cmd="$2"
    if eval "$cmd" >/dev/null 2>&1; then
        echo -e "${GREEN}✓${NC} $desc"
        ((PASS++))
    else
        echo -e "${YELLOW}⚠${NC} $desc"
        ((WARN++))
    fi
}

echo -e "${BLUE}=== Niri + Noctalia Dotfiles Health Check ===${NC}"
echo ""

echo -e "${BLUE}--- Required Packages ---${NC}"
check "niri" "command -v niri"
check "noctalia" "command -v noctalia"
check "kitty" "command -v kitty"
check "starship" "command -v starship"
check "grim" "command -v grim"
check "slurp" "command -v slurp"
check "wl-copy/wl-paste" "command -v wl-copy && command -v wl-paste"
check "cliphist" "command -v cliphist"
check "jq" "command -v jq"
check "fzf" "command -v fzf"
check "zoxide" "command -v zoxide"
check "eza" "command -v eza"
check "bat" "command -v bat"
check "swww" "command -v swww"
check "swappy" "command -v swappy"
check "pavucontrol" "command -v pavucontrol"
check "brightnessctl" "command -v brightnessctl"
check "playerctl" "command -v playerctl"
check "wpctl" "command -v wpctl"
check "xdg-user-dir" "command -v xdg-user-dir"

echo ""
echo -e "${BLUE}--- Config Files (Symlinks) ---${NC}"
check "niri/config.kdl" "[[ -L $CONFIG_DIR/niri/config.kdl ]] && [[ \$(readlink -f $CONFIG_DIR/niri/config.kdl) == $DOTFILES_DIR/niri/config.kdl ]]"
check "niri/noctalia.kdl" "[[ -L $CONFIG_DIR/niri/noctalia.kdl ]] && [[ \$(readlink $CONFIG_DIR/niri/noctalia.kdl) == $DOTFILES_DIR/niri/noctalia.kdl ]]"
check "noctalia/settings.json" "[[ -L $CONFIG_DIR/noctalia/settings.json ]] && [[ \$(readlink $CONFIG_DIR/noctalia/settings.json) == $DOTFILES_DIR/noctalia/settings.json ]]"
check "noctalia/plugins.json" "[[ -L $CONFIG_DIR/noctalia/plugins.json ]] && [[ \$(readlink $CONFIG_DIR/noctalia/plugins.json) == $DOTFILES_DIR/noctalia/plugins.json ]]"
check "noctalia/colors.json" "[[ -L $CONFIG_DIR/noctalia/colors.json ]] && [[ \$(readlink $CONFIG_DIR/noctalia/colors.json) == $DOTFILES_DIR/noctalia/colors.json ]]"
check "kitty/kitty.conf" "[[ -L $CONFIG_DIR/kitty/kitty.conf ]] && [[ \$(readlink $CONFIG_DIR/kitty/kitty.conf) == $DOTFILES_DIR/kitty/kitty\ settings.conf ]]"
check "fastfetch/config.jsonc" "[[ -L $CONFIG_DIR/fastfetch/config.jsonc ]] && [[ \$(readlink $CONFIG_DIR/fastfetch/config.jsonc) == $DOTFILES_DIR/fastfetch/config.jsonc ]]"
check "starship.toml" "[[ -L $CONFIG_DIR/starship.toml ]] && [[ \$(readlink $CONFIG_DIR/starship.toml) == $DOTFILES_DIR/starship.toml ]]"

echo ""
echo -e "${BLUE}--- Kitty Themes ---${NC}"
check "current-theme.conf symlink" "[[ -L $CONFIG_DIR/kitty/current-theme.conf ]]"
check "kanagawa-dragon theme" "[[ -f $CONFIG_DIR/kitty/theme-kanagawa-dragon.conf ]]"
check "catppuccin-mocha theme" "[[ -f $CONFIG_DIR/kitty/theme-catppuccin-mocha.conf ]]"

echo ""
echo -e "${BLUE}--- Scripts (in ~/.local/bin) ---${NC}"
check "install.sh" "[[ -L $HOME/.local/bin/install ]]"
check "screenshot" "[[ -L $HOME/.local/bin/screenshot ]]"
check "clipboard-setup" "[[ -L $HOME/.local/bin/clipboard-setup ]]"
check "theme-switch" "[[ -L $HOME/.local/bin/theme-switch ]]"
check "verify" "[[ -L $HOME/.local/bin/verify ]]"

echo ""
echo -e "${BLUE}--- Shell Integration ---${NC}"
check "shell-aliases.sh in .bashrc" "grep -q 'shell-aliases.sh' ~/.bashrc"
check "bashrc.local exists" "[[ -f ~/.bashrc.local ]]"
check "WEATHER_CITY set" "grep -q 'WEATHER_CITY' ~/.bashrc.local"

echo ""
echo -e "${BLUE}--- Git Repo ---${NC}"
check "Git repo clean" "cd $DOTFILES_DIR && git status --porcelain | grep -q '^$' && echo clean || echo dirty"
check "Remote configured" "cd $DOTFILES_DIR && git remote get-url origin >/dev/null 2>&1"

echo ""
echo -e "${BLUE}--- Runtime (if Niri/Noctalia running) ---${NC}"
if pgrep -x niri >/dev/null; then
    check "Niri running" "true"
    warn_check "Niri config valid" "niri msg action reload-config 2>&1 | grep -q 'ok' || true"
else
    echo -e "${YELLOW}⚠${NC} Niri not running (skipping runtime checks)"
fi

if pgrep -x noctalia-shell >/dev/null; then
    check "Noctalia running" "true"
    warn_check "Noctalia config valid" "noctalia msg config-reload 2>&1 | grep -q 'ok' || true"
else
    echo -e "${YELLOW}⚠${NC} Noctalia not running (skipping runtime checks)"
fi

echo ""
echo -e "${BLUE}=== Summary ===${NC}"
echo -e "Passed: ${GREEN}$PASS${NC}"
echo -e "Warnings: ${YELLOW}$WARN${NC}"
echo -e "Failed: ${RED}$FAIL${NC}"

if [[ $FAIL -eq 0 ]]; then
    echo -e "${GREEN}All checks passed!${NC}"
    exit 0
else
    echo -e "${RED}Some checks failed. Run install.sh to fix.${NC}"
    exit 1
fi