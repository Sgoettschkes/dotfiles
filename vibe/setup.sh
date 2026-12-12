#!/bin/bash

# Sets up Mistral Vibe: symlinks ai/AGENTS.md, seeds config.toml into ~/.vibe
#
# config.toml is copied once, not symlinked, so in-app setting changes stay
# machine-local; sync the two copies by hand. Keep secrets out of the repo
# copy; the API key belongs in ~/.vibe/.env (not tracked).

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

echo "Setting up Mistral Vibe configuration..."
mkdir -p "$HOME/.vibe"
create_symlink "$DOTFILES_DIR/ai/AGENTS.md" "$HOME/.vibe/AGENTS.md"

# Replace a symlink left by earlier setups with a real copy
if [ -L "$HOME/.vibe/config.toml" ]; then
    rm "$HOME/.vibe/config.toml"
fi
if [ ! -e "$HOME/.vibe/config.toml" ]; then
    cp "$DOTFILES_DIR/vibe/config.toml" "$HOME/.vibe/config.toml"
    echo -e "${GREEN}✓ Seeded $HOME/.vibe/config.toml${NC}"
else
    echo -e "${YELLOW}• $HOME/.vibe/config.toml exists — left untouched${NC}"
fi
echo

echo -e "${GREEN}Mistral Vibe setup complete.${NC}"
