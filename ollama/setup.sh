#!/bin/bash

# File managed by Sgoettschkes/dotfiles
# Sets up Ollama: installs the formula, runs the server as a LaunchAgent with
# the env from com.sgoettschkes.ollama.plist, then pulls every model in models.txt

set -e

DOTFILES_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )/.." && pwd )"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

LABEL="com.sgoettschkes.ollama"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
DOMAIN="gui/$(id -u)"

echo "Installing Ollama..."
brew install ollama
OLLAMA_BIN="$(brew --prefix ollama)/bin/ollama"
echo

# The formula's own service would bind the same port with a fixed env
if brew services list | grep -q '^ollama .*started'; then
    echo -e "${YELLOW}Stopping brew services ollama in favour of the LaunchAgent...${NC}"
    brew services stop ollama
fi

echo "Setting up Ollama LaunchAgent..."
mkdir -p "$HOME/Library/LaunchAgents" "$HOME/.ollama/logs"
# Rendered copy, not a symlink: the binary path is per machine (Apple Silicon
# vs Intel prefix) and launchd does not reliably load symlinked agents at login
sed -e "s|__OLLAMA_BIN__|$OLLAMA_BIN|" -e "s|__HOME__|$HOME|g" \
    "$DOTFILES_DIR/ollama/$LABEL.plist" > "$PLIST"
launchctl bootout "$DOMAIN/$LABEL" 2>/dev/null || true
# bootout returns before the job is gone; bootstrap then fails with "5: Input/output error"
for _ in $(seq 1 20); do
    launchctl print "$DOMAIN/$LABEL" >/dev/null 2>&1 || break
    sleep 0.5
done
launchctl bootstrap "$DOMAIN" "$PLIST"
echo -e "${GREEN}✓ Loaded $PLIST${NC}"
echo

echo "Waiting for Ollama server..."
for _ in $(seq 1 30); do
    "$OLLAMA_BIN" list >/dev/null 2>&1 && break
    sleep 1
done
if ! "$OLLAMA_BIN" list >/dev/null 2>&1; then
    echo -e "${RED}✗ Ollama server not reachable, see ~/.ollama/logs/server.log${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Ollama server running${NC}"
echo

MODELS="$(grep -v -e '^#' -e '^[[:space:]]*$' "$DOTFILES_DIR/ollama/models.txt")"

echo "Pulling models..."
# Re-pulling a present model only fetches changed layers, so reruns update models
echo "$MODELS" | while read -r alias model; do
    echo "Pulling ${model}..."
    "$OLLAMA_BIN" pull "$model"
    # An alias keeps pointing at the manifest it was copied from, so recopy after every pull
    "$OLLAMA_BIN" cp "$model" "$alias"
done
echo

wanted="$(echo "$MODELS" | awk '{print $1 ":latest"; print $2}')"
extra="$("$OLLAMA_BIN" list | tail -n +2 | awk '{print $1}' | grep -vxF "$wanted" || true)"
if [ -n "$extra" ]; then
    echo -e "${YELLOW}Installed but not in models.txt (remove with 'ollama rm <model>'):${NC}"
    echo "$extra"
    echo
fi

echo -e "${GREEN}Ollama setup complete.${NC}"
