#!/bin/bash

# Sets up Mistral Vibe: symlinks AGENTS.md and config.toml into ~/.vibe
#
# config.toml can be symlinked: Vibe resolves the path before its atomic
# write, so in-app setting changes land in the repo file (check git diff).
# Keep secrets out of it; the API key belongs in ~/.vibe/.env (not tracked).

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
create_symlink "$DOTFILES_DIR/vibe/AGENTS.md" "$HOME/.vibe/AGENTS.md"
create_symlink "$DOTFILES_DIR/vibe/config.toml" "$HOME/.vibe/config.toml"
echo

echo -e "${GREEN}Mistral Vibe setup complete.${NC}"
