#!/bin/bash

# Sets up Paseo: installs the plugins below on the local daemon.
# Plugins are trusted, unsandboxed code, so the global switch (pluginsEnabled
# in ~/.paseo/config.json) is left to the user: Settings → Plugins.

set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

if ! command -v paseo &> /dev/null; then
    echo "Error: paseo is not installed. Run 'make install' first."
    exit 1
fi

if [ "$(jq -r '.pluginsEnabled // false' "$HOME/.paseo/config.json" 2>/dev/null)" != "true" ]; then
    echo -e "${YELLOW}⚠️  Plugins are disabled on this daemon. Enable them in Paseo → Settings → Plugins, then rerun.${NC}"
    exit 1
fi

echo "Installing plugins..."

# install_plugin <id> <source>
# Kept if already installed; update with 'paseo plugin update <id>'.
install_plugin() {
    local id=$1
    local source=$2
    printf "  %s ... " "$id"
    if paseo plugin ls --json 2>/dev/null | jq -e --arg id "$id" 'any(.[]; .id == $id)' > /dev/null; then
        printf "${GREEN}kept (already installed)${NC}\n"
        return 0
    fi
    if paseo plugin install "$source" &> /dev/null; then
        printf "${GREEN}installed${NC}\n"
    else
        printf "${RED}failed (paseo plugin install $source)${NC}\n"
        return 1
    fi
}

install_plugin paseo-inkwell-chat git:zimakki/paseo-inkwell-chat
install_plugin paseo-open-edits git:zimakki/paseo-open-edits
install_plugin paseo-project-styles git:zimakki/paseo-project-styles

echo
echo -e "${GREEN}Paseo setup complete.${NC}"
