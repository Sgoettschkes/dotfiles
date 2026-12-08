#!/bin/bash

# Sets up Codex: symlinks AGENTS.md, seeds config.toml into ~/.codex, installs plugins
#
# config.toml is copied once, not symlinked: Codex rewrites it at runtime
# (project trust, marketplace revisions, UI state). Sync the two copies by hand
# and keep machine-specific state out of the repo copy.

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

echo "Setting up Codex configuration..."
mkdir -p "$HOME/.codex"
# Codex recreates its state/log/memory SQLite files at mode 644 on each run;
# re-assert owner-only here so logs, memories, and state aren't group/world readable
chmod 700 "$HOME/.codex"
for f in logs_2.sqlite logs_2.sqlite-shm logs_2.sqlite-wal \
         memories_1.sqlite \
         state_5.sqlite state_5.sqlite-shm state_5.sqlite-wal \
         goals_1.sqlite; do
    [ -e "$HOME/.codex/$f" ] && chmod 600 "$HOME/.codex/$f"
done
create_symlink "$DOTFILES_DIR/codex/AGENTS.md" "$HOME/.codex/AGENTS.md"
if [ ! -e "$HOME/.codex/config.toml" ]; then
    cp "$DOTFILES_DIR/codex/config.toml" "$HOME/.codex/config.toml"
    echo -e "${GREEN}✓ Seeded $HOME/.codex/config.toml${NC}"
else
    echo -e "${YELLOW}• $HOME/.codex/config.toml exists — left untouched${NC}"
fi
echo

if ! command -v codex &> /dev/null; then
    echo "Error: codex is not installed. Run 'make install' first."
    exit 1
fi

echo "Installing plugins..."
codex plugin add superpowers@openai-curated
codex plugin marketplace add affaan-m/ECC
codex plugin add ecc@ecc
codex plugin marketplace add DietrichGebert/ponytail
codex plugin add ponytail@ponytail
echo

echo -e "${GREEN}Codex setup complete.${NC}"
echo
echo "Trust ponytail's hooks: run /hooks in Codex, review and trust them, then start a new thread."
