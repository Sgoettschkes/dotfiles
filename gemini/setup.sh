#!/bin/bash

# Sets up Gemini (Google's Antigravity CLI, `agy`): symlinks AGENTS.md as global rules, seeds settings.json
#
# settings.json is copied once, not symlinked: the CLI rewrites it on every
# start and on /config, /model and permission changes, replacing the file
# (which would drop a symlink) and adding machine-local state such as
# trustedWorkspaces. Sync the two copies by hand.

set -e

DOTFILES_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )/.." && pwd )"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

create_symlink() {
    local source=$1
    local target=$2

    if [ -e "$target" ] && [ ! -L "$target" ]; then
        echo -e "${YELLOW}⚠️  Backing up existing $target to $target.backup${NC}"
        mv "$target" "$target.backup"
    fi
    if [ -L "$target" ]; then
        rm "$target"
    fi
    ln -s "$source" "$target"
    echo -e "${GREEN}✓ Linked $source -> $target${NC}"
}

echo "Setting up Gemini configuration..."
mkdir -p "$HOME/.gemini/antigravity-cli"
# ~/.gemini/AGENTS.md is a global rules file, always active in every workspace
create_symlink "$DOTFILES_DIR/gemini/AGENTS.md" "$HOME/.gemini/AGENTS.md"

SETTINGS="$HOME/.gemini/antigravity-cli/settings.json"
if [ ! -e "$SETTINGS" ]; then
    cp "$DOTFILES_DIR/gemini/settings.json" "$SETTINGS"
    chmod 600 "$SETTINGS"
    echo -e "${GREEN}✓ Seeded $SETTINGS${NC}"
else
    echo -e "${YELLOW}• $SETTINGS exists — left untouched${NC}"
fi
echo

echo -e "${GREEN}Gemini setup complete.${NC}"
