# NIRI + NOCTALIA DESKTOP PROJECT

This project manages my personal Ubuntu desktop configuration.

## Environment
- OS: Ubuntu 26.04
- Window manager: Niri
- Desktop shell: Noctalia Shell v5.6.0
- Terminal: Kitty
- Shell: Bash
- Prompt: Starship
- Theme: Kanagawa Dragon

## Important architecture
- Niri is my window manager.
- Noctalia provides my bar and dock.
- I use Noctalia's built-in bar.
- I do NOT use ML4W Waybar.
- I do NOT use Hyprland.

NEVER install, launch, configure or modify Waybar.
NEVER replace Noctalia with another shell.
NEVER migrate this setup to Hyprland.

## Noctalia
- Preserve the existing bar layout and widget order.
- Preserve dock configuration and behavior.
- Preserve transparency, borders and existing visual customizations.
- Use Noctalia's own CLI and supported configuration.
- Inspect the active configuration before changing anything.
- Do not confuse config.toml with settings.toml or settings.json.
- Validate configuration changes before reloading.

Current theme:
- Palette source: community
- Palette: Kanagawa Dragon

Use the Noctalia CLI to inspect the active palette:
noctalia msg color-scheme-get

## Niri
- Preserve existing keybindings.
- Preserve monitor configuration.
- Preserve workspace behavior.
- Never replace the entire Niri configuration.
- Validate changes before applying them.
- Never restart the graphical session without permission.

## Kitty
- Preserve existing terminal settings.
- Never overwrite kitty.conf.
- Current opacity preference: 0.75.
- Keep colors consistent with Kanagawa Dragon.
- Preserve existing font and cursor customizations.

## Kanagawa Dragon palette
- Background: #181616
- Foreground: #c5c9c5
- Green: #87a987
- Blue: #8ba4b0
- Yellow: #c4b28a
- Red: #c4746e
- Pink: #a292a3
- Orange: #b6927b
- Violet: #8992a7

## Workflow
Before every modification:
1. Inspect the current configuration.
2. Identify the exact setting.
3. Explain the proposed change.
4. Back up affected files.
5. Apply the smallest change.
6. Validate the result.
7. Report the exact modifications.

Do not modify multiple desktop components simultaneously.

If uncertain about a configuration option, inspect the installed version's documentation or help output instead of guessing.

The existing desktop configuration is intentional. Improve it incrementally; do not rebuild it.
