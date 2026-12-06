#!/usr/bin/env bash
# Shell Aliases & Functions — Source in ~/.bashrc or ~/.bash_profile
# source ~/niri-noctalia-dotfiles/scripts/shell-aliases.sh

# --- Colors ---
if [[ -t 1 ]]; then
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[1;33m'
    BLUE='\033[0;34m'
    MAGENTA='\033[0;35m'
    CYAN='\033[0;36m'
    NC='\033[0m' # No Color
fi

# --- Better Defaults ---
alias ls='ls --color=auto --group-directories-first'
alias ll='ls -alhF'
alias la='ls -A'
alias l='ls -CF'
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
alias diff='diff --color=auto'
alias ip='ip --color=auto'

# --- Safety ---
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'
alias ln='ln -i'

# --- Navigation ---
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'
alias -- -='cd -'

# --- System ---
alias df='df -h'
alias du='du -h'
alias free='free -h'
alias ps='ps auxf'
alias ports='ss -tulnp'
alias myip='curl -s https://ipinfo.io/ip'
alias localip='ip route get 1 | awk "{print \$7}"'

# --- Package Management (apt) ---
alias update='sudo apt update && sudo apt upgrade -y'
alias install='sudo apt install -y'
alias remove='sudo apt remove -y'
alias search='apt search'
alias autoremove='sudo apt autoremove -y'
alias cleanup='sudo apt autoclean && sudo apt autoremove -y'

# --- Git ---
alias g='git'
alias gs='git status -sb'
alias ga='git add'
alias gaa='git add -A'
alias gc='git commit -m'
alias gca='git commit --amend --no-edit'
alias gp='git push'
alias gpl='git pull'
alias gl='git log --oneline -20'
alias glo='git log --oneline --graph --decorate -20'
alias gd='git diff'
alias gdc='git diff --cached'
alias gb='git branch'
alias gco='git checkout'
alias gcb='git checkout -b'
alias grh='git reset --hard'
alias grs='git reset --soft'
alias gst='git stash'
alias gstp='git stash pop'

# --- Dotfiles ---
alias dotfiles='cd ~/niri-noctalia-dotfiles'
alias dotsync='cd ~/niri-noctalia-dotfiles && git add -A && git commit -m "sync: $(date +"%Y-%m-%d %H:%M")" && git push'

# --- Config Editing ---
alias niri-conf='${EDITOR:-nvim} ~/.config/niri/config.kdl'
alias noctalia-conf='${EDITOR:-nvim} ~/.config/noctalia/settings.json'
alias kitty-conf='${EDITOR:-nvim} ~/.config/kitty/kitty.conf'
alias bashrc-conf='${EDITOR:-nvim} ~/.bashrc'
alias starship-conf='${EDITOR:-nvim} ~/.config/starship.toml'

# --- Reload ---
alias reload='source ~/.bashrc && echo "✓ ~/.bashrc reloaded"'
alias reload-niri='niri msg action reload-config && echo "✓ Niri config reloaded"'
alias reload-noctalia='noctalia msg config-reload && echo "✓ Noctalia config reloaded"'

# --- Functions ---

# Create directory and cd into it
mkcd() {
    mkdir -p "$1" && cd "$1"
}

# Extract any archive
extract() {
    if [[ -f "$1" ]]; then
        case "$1" in
            *.tar.bz2)   tar xjf "$1"   ;;
            *.tar.gz)    tar xzf "$1"   ;;
            *.bz2)       bunzip2 "$1"   ;;
            *.rar)       unrar x "$1"   ;;
            *.gz)        gunzip "$1"    ;;
            *.tar)       tar xf "$1"    ;;
            *.tbz2)      tar xjf "$1"   ;;
            *.tgz)       tar xzf "$1"   ;;
            *.zip)       unzip "$1"     ;;
            *.Z)         uncompress "$1";;
            *.7z)        7z x "$1"      ;;
            *)           echo "'$1' cannot be extracted via extract()" ;;
        esac
    else
        echo "'$1' is not a valid file"
    fi
}

# Find file by name
ff() {
    find . -type f -iname "*$1*" 2>/dev/null
}

# Find directory by name
fd() {
    find . -type d -iname "*$1*" 2>/dev/null
}

# Search in files
sg() {
    grep -r -i "$1" . --color=auto 2>/dev/null | head -50
}

# Process grep
psg() {
    ps aux | grep -i "$1" | grep -v grep
}

# Kill process by name
killp() {
    pkill -f "$1"
}

# Weather (wttr.in) - Set WEATHER_CITY in ~/.bashrc.local or env
weather() {
    curl -s "wttr.in/${WEATHER_CITY:-${1:-}}?format=3"
}

# Cheat sheet (cheat.sh)
cheat() {
    curl -s "cheat.sh/$1"
}

# Quick backup
backup() {
    cp "$1" "$1.backup.$(date +%Y%m%d-%H%M%S)"
}

# Disk usage of current dir
dus() {
    du -h --max-depth=1 | sort -hr
}

# Make executable and run
xrun() {
    chmod +x "$1" && ./"$1"
}

# Path add (prepend)
pathadd() {
    if [[ -d "$1" ]] && [[ ":$PATH:" != *":$1:"* ]]; then
        PATH="$1:$PATH"
    fi
}

# Print each PATH entry on new line
path() {
    echo -e "${PATH//:/\\n}"
}

# --- FZF Integration (if installed) ---
if command -v fzf >/dev/null 2>&1; then
    # Ctrl+R: fuzzy history
    # Ctrl+T: fuzzy file find
    # Alt+C: fuzzy cd
    source /usr/share/doc/fzf/examples/key-bindings.bash 2>/dev/null
    source /usr/share/doc/fzf/examples/completion.bash 2>/dev/null
fi

# --- Zoxide (if installed) ---
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init bash)"
    alias cd='z'
fi

# --- Eza (if installed, better ls) ---
if command -v eza >/dev/null 2>&1; then
    alias ls='eza --group-directories-first --icons'
    alias ll='eza -alhF --group-directories-first --icons --git'
    alias tree='eza --tree --icons'
fi

# --- Bat (if installed, better cat) ---
if command -v bat >/dev/null 2>&1; then
    alias cat='bat --style=plain --paging=never'
    alias catn='bat --style=numbers --paging=never'
fi

# --- Welcome Message ---
if [[ $- == *i* ]]; then
    echo -e "${CYAN}┌─ ${GREEN}$(whoami)${CYAN} @ ${BLUE}$(hostname)${NC}"
    echo -e "${CYAN}├─ ${YELLOW}$(date '+%A, %d %B %Y %H:%M')${NC}"
    echo -e "${CYAN}├─ ${MAGENTA}$(uptime -p)${NC}"
    echo -e "${CYAN}└─ ${GREEN}$(weather 2>/dev/null | cut -d' ' -f1-)${NC}"
fi