# dotfiles

> **Work in progress** — actively evolving, not yet at a stable release.

Reproducible Hyprland desktop for **Debian 13 (`trixie`, `amd64`)** with a monochromatic *liquid glass* aesthetic.

## Stack

- **Session:** `hyprland`, `hyprlock`, `hyprpaper`, `hyprsunset`, `greetd` + `tuigreet`
- **UI:** `waybar`, `quickshell` (popups & notifications), `rofi` (Wayland), `nautilus` (GTK4)
- **Terminal:** `ghostty`, `zsh`, `fzf`, `eza`, `bat`
- **Theming:** centralized token generator (`theme-apply`)

## Install

```bash
git clone https://github.com/diegoa18/dotfiles.git ~/Documents/dotfiles
cd ~/Documents/dotfiles
./install.sh
```

Options: `--theme <name>` (`dark-oled` | `light-glass`), `--with-dev-tools`, `--skip-system`.

## Local overrides

- **Git identity:** `~/.gitconfig.local`
- **Wallpapers:** `~/Pictures/wallpaper/`

## Tests

```bash
python3 -m unittest discover -s tests -v
```
