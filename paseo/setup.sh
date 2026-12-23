#!/bin/bash

# Sets up Paseo: applies the shared daemon settings, then installs the plugins
# below.
# ~/.paseo/config.json isn't symlinked: Paseo rewrites it itself, and it also
# holds machine-specific keys (listen address, plugin checkout paths). Only the
# keys in paseo/config.json are touched.

set -e

DOTFILES_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )/.." && pwd )"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

if ! command -v paseo &> /dev/null; then
    echo "Error: paseo is not installed. Run 'make setup' first."
    exit 1
fi

echo "Applying daemon settings..."

# paseo/config.json maps config paths to values. Each one is set on its own
# with 'paseo daemon config set', which validates it and reloads the daemon;
# values already in place are skipped.
while read -r key; do
    value=$(jq -cS --arg key "$key" '.[$key]' "$DOTFILES_DIR/paseo/config.json")
    current=$(paseo daemon config get "$key" --json | jq -cS '.value')
    printf "  %s ... " "$key"
    if [ "$current" = "$value" ]; then
        printf "${GREEN}kept (up to date)${NC}\n"
    elif paseo daemon config set "$key" "$value" > /dev/null; then
        printf "${GREEN}set${NC}\n"
    else
        printf "${RED}failed (paseo daemon config set $key)${NC}\n"
        exit 1
    fi
done < <(jq -r 'keys_unsorted[]' "$DOTFILES_DIR/paseo/config.json")
echo

echo "Installing plugins..."

# install_plugin <id> <source> <tag>
# Kept if already installed, whatever its version.
install_plugin() {
    local id=$1
    local source=$2
    local tag=$3
    printf "  %s ... " "$id"
    if paseo plugin ls --json 2>/dev/null | jq -e --arg id "$id" 'any(.[]; .id == $id)' > /dev/null; then
        printf "${GREEN}kept (already installed)${NC}\n"
        return 0
    fi
    if paseo plugin install "$source" --ref "$tag" &> /dev/null; then
        printf "${GREEN}installed $tag${NC}\n"
    else
        printf "${RED}failed (paseo plugin install $source --ref $tag)${NC}\n"
        return 1
    fi
}

install_plugin sidebar-style git:Sgoettschkes/paseo-sidebar-style v1.2
install_plugin better-chat git:Sgoettschkes/paseo-better-chat v2.0
install_plugin command-extras git:Sgoettschkes/paseo-command-extras v1.0

echo
echo -e "${GREEN}Paseo setup complete.${NC}"
