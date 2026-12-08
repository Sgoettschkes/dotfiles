#!/bin/bash

# Sets up Claude Code: symlinks CLAUDE.md, seeds settings.json and this repo's
# CLAUDE.local.md, installs plugins.
# Plugins are installed globally but disabled; projects enable what they need.

set -e

DOTFILES_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )/.." && pwd )"

GREEN='\033[0;32m'
RED='\033[0;31m'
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

echo "Setting up Claude configuration..."
mkdir -p "$HOME/.claude"
# Claude state (history, sessions, projects) is owner-only sensitive
chmod 700 "$HOME/.claude"
create_symlink "$DOTFILES_DIR/claude/CLAUDE.md" "$HOME/.claude/CLAUDE.md"

# Not a symlink: Claude Code rewrites settings.json on every in-app config
# change (/config, /model, plugin toggles) using a temp file plus rename(),
# which replaces the symlink with a regular file. Seed it once instead and
# sync the two copies by hand.
if [ ! -e "$HOME/.claude/settings.json" ]; then
    cp "$DOTFILES_DIR/claude/settings.json" "$HOME/.claude/settings.json"
    echo -e "${GREEN}✓ Seeded $HOME/.claude/settings.json${NC}"
else
    echo -e "${YELLOW}• $HOME/.claude/settings.json exists — left untouched${NC}"
fi

# Private memory rules for this repo; the file also indexes the private
# memories in .claude/memories/local/, so never overwrite it.
if [ ! -e "$DOTFILES_DIR/CLAUDE.local.md" ]; then
    cp "$DOTFILES_DIR/claude/CLAUDE.local.md.template" "$DOTFILES_DIR/CLAUDE.local.md"
    echo -e "${GREEN}✓ Seeded $DOTFILES_DIR/CLAUDE.local.md${NC}"
else
    echo -e "${YELLOW}• $DOTFILES_DIR/CLAUDE.local.md exists — left untouched${NC}"
fi
echo

if ! command -v claude &> /dev/null; then
    echo "Error: claude is not installed. Run 'make install' first."
    exit 1
fi

echo "Installing plugins (globally disabled)..."

# install_plugin <plugin@marketplace> [marketplace-source]
# marketplace-source: GitHub repo or local path, added first unless the
# marketplace is already configured. Omit for built-in marketplaces.
# A fresh install gets enabled by Claude Code, so disable it right after:
# projects opt in via enabledPlugins in their .claude/settings.json.
install_plugin() {
    local plugin=$1
    local source=$2
    local marketplace=${plugin#*@}
    printf "  %s ... " "$plugin"
    if claude plugin list 2>/dev/null | grep -qF "$plugin"; then
        printf "${GREEN}kept (already installed)${NC}\n"
        return 0
    fi
    if [ -n "$source" ] && ! claude plugin marketplace list --json 2>/dev/null | grep -qF "\"name\": \"$marketplace\""; then
        if ! claude plugin marketplace add "$source" &> /dev/null; then
            printf "${RED}failed (marketplace add $source)${NC}\n"
            return 1
        fi
    fi
    if claude plugin install "$plugin" -s user &> /dev/null \
        && claude plugin disable "$plugin" -s user &> /dev/null; then
        printf "${GREEN}installed, disabled${NC}\n"
    else
        printf "${RED}failed${NC}\n"
        return 1
    fi
}

install_plugin claude-security@claude-plugins-official
install_plugin elixir-phoenix@oliver-kriska oliver-kriska/claude-elixir-phoenix
install_plugin sgoettschkes-dev@dotfiles "$DOTFILES_DIR/claude/plugins"
install_plugin sgoettschkes-gtd@dotfiles "$DOTFILES_DIR/claude/plugins"

echo ""
echo -e "${GREEN}Claude setup complete.${NC} Restart Claude Code to apply."
echo
echo "Plugins (and their MCP servers) are off by default. Per project (see README → Claude Code per project):"
echo "  enable plugins:  .claude/settings.json → \"enabledPlugins\": {\"<plugin@marketplace>\": true}"
echo "  MCP servers come with own plugins; others: claude mcp add <name> -s local ..."
