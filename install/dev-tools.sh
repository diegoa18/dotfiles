#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(
    cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &&
    pwd -P
)"

. "$SCRIPT_DIR/lib/common.sh"

main() {
    "$DOTFILES_ROOT/install/preflight.sh"

    log "Instalando NVM (Node Version Manager)..."
    export NVM_DIR="$HOME/.nvm"
    if [ ! -d "$NVM_DIR" ]; then
        curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
    else
        log "NVM ya está instalado."
    fi

    log "Instalando Bun..."
    if [ ! -d "$HOME/.bun" ]; then
        curl -fsSL https://bun.sh/install | bash
    else
        log "Bun ya está instalado."
    fi

    log "Herramientas de desarrollo instaladas. Reinicia la terminal para usarlas."
}

main "$@"
