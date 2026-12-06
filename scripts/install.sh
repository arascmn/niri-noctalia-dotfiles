#!/usr/bin/env bash
# Dotfiles Installer for Niri + Noctalia Setup
# Run: ~/niri-noctalia-dotfiles/scripts/install.sh

set -euo pipefail

DOTFILES_DIR="$HOME/niri-noctalia-dotfiles"
CONFIG_DIR="$HOME/.config"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log() { echo -e "${BLUE}[INFO]${NC} $*"; }
ok() { echo -e "${GREEN}[OK]${NC} $*"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
err() { echo -e "${RED}[ERR]${NC} $*"; }

# Backup existing configs
backup_config() {
    local target="$1"
    if [[ -e "$target" && ! -L "$target" ]]; then
        local backup="${target}.backup.$(date +%Y%m%d-%H%M%S)"
        mv "$target" "$backup"
        warn "Backed up $target → $backup"
    fi
}

# Create symlink
link_config() {
    local src="$1"
    local dst="$2"
    mkdir -p "$(dirname "$dst")"
    backup_config "$dst"
    ln -sf "$src" "$dst"
    ok "Linked $dst → $src"
}

log "Installing Niri + Noctalia dotfiles..."

# 1. Niri config
link_config "$DOTFILES_DIR/niri/config.kdl" "$CONFIG_DIR/niri/config.kdl"
link_config "$DOTFILES_DIR/niri/noctalia.kdl" "$CONFIG_DIR/niri/noctalia.kdl"

# 2. Noctalia config
link_config "$DOTFILES_DIR/noctalia/settings.json" "$CONFIG_DIR/noctalia/settings.json"
link_config "$DOTFILES_DIR/noctalia/plugins.json" "$CONFIG_DIR/noctalia/plugins.json"
link_config "$DOTFILES_DIR/noctalia/colors.json" "$CONFIG_DIR/noctalia/colors.json"

# 3. Kitty config
link_config "$DOTFILES_DIR/kitty/kitty settings.conf" "$CONFIG_DIR/kitty/kitty.conf"
link_config "$DOTFILES_DIR/kitty/main theme.conf" "$CONFIG_DIR/kitty/main-theme.conf"
# current-theme.conf symlink (created by Noctalia)
mkdir -p "$CONFIG_DIR/kitty"
ln -sf "$HOME/.cache/noctalia/colors-kitty.conf" "$CONFIG_DIR/kitty/current-theme.conf" 2>/dev/null || true

# 4. Fastfetch
link_config "$DOTFILES_DIR/fastfetch/config.jsonc" "$CONFIG_DIR/fastfetch/config.jsonc"

# 5. Starship
mkdir -p "$CONFIG_DIR"
link_config "$DOTFILES_DIR/starship.toml" "$CONFIG_DIR/starship.toml"

# 6. Scripts
mkdir -p "$HOME/.local/bin"
for script in "$DOTFILES_DIR/scripts"/*.sh; do
    [[ -f "$script" ]] || continue
    name=$(basename "$script" .sh)
    ln -sf "$script" "$HOME/.local/bin/$name"
    chmod +x "$script"
done
ok "Scripts linked to ~/.local/bin"

# 7. Shell aliases (source in .bashrc)
ALIAS_LINE="source $DOTFILES_DIR/scripts/shell-aliases.sh"
if ! grep -q "$ALIAS_LINE" "$HOME/.bashrc" 2>/dev/null; then
    echo "" >> "$HOME/.bashrc"
    echo "# Niri-Noctalia Dotfiles Aliases" >> "$HOME/.bashrc"
    echo "$ALIAS_LINE" >> "$HOME/.bashrc"
    ok "Added shell-aliases.sh to ~/.bashrc"
else
    ok "shell-aliases.sh already in ~/.bashrc"
fi

# 8. Wallpaper directory symlink
mkdir -p "$CONFIG_DIR/niri"
ln -sf "$DOTFILES_DIR/wallpapers" "$CONFIG_DIR/niri/wallpapers"
ok "Wallpapers linked"

# 9. Install recommended packages
log "Installing recommended packages..."
PACKAGES=(
    starship          # Prompt
    swww              # Wallpaper daemon (for rotation)
    fzf               # Fuzzy finder
    zoxide            # Smart cd
    eza               # Better ls
    bat               # Better cat
    jq                # JSON processor (for scripts)
)
for pkg in "${PACKAGES[@]}"; do
    if ! command -v "$pkg" >/dev/null 2>&1; then
        log "Installing $pkg..."
        sudo apt install -y "$pkg" 2>/dev/null || warn "Could not install $pkg (maybe not in repos)"
    else
        ok "$pkg already installed"
    fi
done

# 10. Enable swww-daemon for user (wallpaper rotation)
mkdir -p "$HOME/.config/systemd/user"
cat > "$HOME/.config/systemd/user/swww-daemon.service" << 'EOF'
[Unit]
Description=swww Wallpaper Daemon
After=graphical-session.target

[Service]
Type=simple
ExecStart=/usr/bin/swww-daemon
Restart=on-failure

[Install]
WantedBy=default.target
EOF
systemctl --user daemon-reload
systemctl --user enable --now swww-daemon.service 2>/dev/null || warn "Could not enable swww-daemon service"

echo ""
ok "Installation complete!"
echo ""
echo "Next steps:"
echo "  1. source ~/.bashrc          # Load aliases"
echo "  2. reload-niri               # Reload Niri config"
echo "  3. reload-noctalia           # Reload Noctalia config"
echo "  4. wallpaper-rotate.sh &     # Start wallpaper rotation (optional)"
echo ""
echo "Starship prompt will appear on next shell."