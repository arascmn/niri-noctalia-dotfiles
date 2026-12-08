# Niri + Noctalia Dotfiles — Project Rules

## Git Rules

**NEVER push without explicit user permission.**
- No auto-push after commits
- No force push without confirmation
- User must explicitly say "push" or "git push"

## Configuration

- Weather location: Set via `WEATHER_CITY` env variable in `~/.bashrc.local` (NOT in repo)
- Personal configs: Use `~/.bashrc.local` for secrets/local overrides
- `~/.bashrc.local` is gitignored

## Commands

- `git add -A && git commit -m "..."` → OK (local only)
- `git push` → ONLY when user explicitly requests
- `git push --force` → NEVER without explicit confirmation

## Branch

- Main branch: `main`
- Remote: `origin` (https://github.com/arascmn/niri-noctalia-dotfiles)