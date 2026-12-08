#!/bin/bash

set -euo pipefail

ROOT="$(
    cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &&
    pwd -P
)"

# shellcheck source=install/lib/common.sh
. "$ROOT/install/lib/common.sh"

THEME="dark-oled"
WITH_DEV_TOOLS=0
SKIP_SYSTEM=0

usage() {
    cat <<'USAGE'
Usage: ./install.sh [options]

Options:
  --theme <name>      Initial theme to apply (default: dark-oled)
  --with-dev-tools    Also install NVM and Bun (install/dev-tools.sh)
  --skip-system       Skip greetd/PAM system configuration (install/system.sh)
  -h, --help          Show this help message
USAGE
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --theme)
            [ "$#" -ge 2 ] || die "Missing value for --theme"
            THEME="$2"
            shift 2
            ;;
        --with-dev-tools)
            WITH_DEV_TOOLS=1
            shift
            ;;
        --skip-system)
            SKIP_SYSTEM=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            die "Unknown option: $1 (use --help)"
            ;;
    esac
done

main() {
    log "1/6 Running preflight checks"
    "$ROOT/install/preflight.sh"

    log "2/6 Installing Debian packages, locales, and fonts"
    "$ROOT/install/packages.sh"

    log "3/6 Building pinned Wayland tools (Rofi & Ghostty)"
    "$ROOT/install/rofi.sh"
    "$ROOT/install/ghostty.sh"

    log "4/6 Deploying dotfiles with GNU Stow"
    "$ROOT/install/stow.sh"

    log "5/6 Generating initial theme ($THEME)"
    "$HOME/.local/bin/theme-apply" "$THEME"

    if [ "$WITH_DEV_TOOLS" -eq 1 ]; then
        log "Installing optional dev tools (NVM & Bun)"
        "$ROOT/install/dev-tools.sh"
    fi

    if [ "$SKIP_SYSTEM" -eq 0 ]; then
        log "6/6 Configuring system services (greetd & GNOME Keyring)"
        "$ROOT/install/system.sh"
    else
        log "6/6 Skipping system configuration (--skip-system)"
    fi

    log "Dotfiles installation complete. Reboot or start Hyprland to apply."
}

main "$@"
