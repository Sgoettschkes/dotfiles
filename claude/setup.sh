#!/bin/bash

# Sets up Claude Code: symlinks config + skills, then registers MCP servers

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
mkdir -p "$HOME/.claude/skills"
create_symlink "$DOTFILES_DIR/claude/skills/sgoettschkes-log-task" "$HOME/.claude/skills/sgoettschkes-log-task"
create_symlink "$DOTFILES_DIR/claude/skills/sgoettschkes-dev-start-work" "$HOME/.claude/skills/sgoettschkes-dev-start-work"
create_symlink "$DOTFILES_DIR/claude/skills/sgoettschkes-dev-finish-work" "$HOME/.claude/skills/sgoettschkes-dev-finish-work"
create_symlink "$DOTFILES_DIR/claude/skills/sgoettschkes-log-post-eod" "$HOME/.claude/skills/sgoettschkes-log-post-eod"
create_symlink "$DOTFILES_DIR/claude/skills/sgoettschkes-log-archive-month" "$HOME/.claude/skills/sgoettschkes-log-archive-month"
create_symlink "$DOTFILES_DIR/claude/skills/sgoettschkes-gtd-clear-inboxes" "$HOME/.claude/skills/sgoettschkes-gtd-clear-inboxes"
create_symlink "$DOTFILES_DIR/claude/skills/sgoettschkes-gtd-create-project" "$HOME/.claude/skills/sgoettschkes-gtd-create-project"
create_symlink "$DOTFILES_DIR/claude/skills/sgoettschkes-gtd-finish-project" "$HOME/.claude/skills/sgoettschkes-gtd-finish-project"
create_symlink "$DOTFILES_DIR/claude/skills/sgoettschkes-gtd-sync-projects" "$HOME/.claude/skills/sgoettschkes-gtd-sync-projects"
create_symlink "$DOTFILES_DIR/claude/skills/sgoettschkes-gtd-weekly-review" "$HOME/.claude/skills/sgoettschkes-gtd-weekly-review"
create_symlink "$DOTFILES_DIR/claude/skills/sgoettschkes-claude-unify-settings" "$HOME/.claude/skills/sgoettschkes-claude-unify-settings"
create_symlink "$DOTFILES_DIR/claude/skills/sgoettschkes-claude-save-context" "$HOME/.claude/skills/sgoettschkes-claude-save-context"
echo

if ! command -v claude &> /dev/null; then
    echo "Error: claude is not installed. Run 'make install' first."
    exit 1
fi

register() {
    local name=$1
    shift
    printf "  %s ... " "$name"
    if claude mcp get "$name" &> /dev/null; then
        printf "${GREEN}kept (already registered)${NC}\n"
        return 0
    fi
    if claude mcp add "$name" -s user "$@" &> /dev/null; then
        printf "${GREEN}registered${NC}\n"
    else
        printf "${RED}failed${NC}\n"
        return 1
    fi
}

register nirvana --transport http https://mcp.nirvanahq.com/mcp

register chrome-devtools -- npx chrome-devtools-mcp@1.4.0

echo ""
echo "Installing plugins..."

# install_plugin <plugin@marketplace> [github-repo]
# github-repo: marketplace source, added first unless already configured.
# Omit for built-in marketplaces (claude-plugins-official).
install_plugin() {
    local plugin=$1
    local repo=$2
    local marketplace=${plugin#*@}
    printf "  %s ... " "$plugin"
    if claude plugin list 2>/dev/null | grep -qF "$plugin"; then
        printf "${GREEN}kept (already installed)${NC}\n"
        return 0
    fi
    if [ -n "$repo" ] && ! claude plugin marketplace list --json 2>/dev/null | grep -qF "\"name\": \"$marketplace\""; then
        if ! claude plugin marketplace add "$repo" &> /dev/null; then
            printf "${RED}failed (marketplace add $repo)${NC}\n"
            return 1
        fi
    fi
    if claude plugin install "$plugin" -s user &> /dev/null; then
        printf "${GREEN}installed${NC}\n"
    else
        printf "${RED}failed${NC}\n"
        return 1
    fi
}

install_plugin claude-security@claude-plugins-official
install_plugin elixir-phoenix@oliver-kriska oliver-kriska/claude-elixir-phoenix

echo ""
echo -e "${GREEN}MCP + plugin setup complete.${NC}"
echo -e "${YELLOW}Restart Claude Code for MCP servers + plugins to take effect.${NC}"
echo -e "${YELLOW}To force a re-register (after editing config or rotating secrets):${NC}"
echo -e "${YELLOW}  claude mcp remove <name> -s user && make claude${NC}"
