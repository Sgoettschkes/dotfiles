# dotfiles

Sets up my macOS machines and keeps them in sync. Configs are symlinked from this repo, so a `git pull` updates every machine; Make targets install the software and are safe to rerun.

## New machine

1. Clone and install (Homebrew, CLI tools, apps, fonts, shell, symlinks; `install.sh` has the full list):

   ```bash
   git clone https://github.com/Sgoettschkes/dotfiles.git ~/.dotfiles
   cd ~/.dotfiles
   make install
   ```

   Existing files are moved to `*.backup`.

2. Language runtimes: `make asdf` (first install the build prerequisites for [Erlang](https://github.com/asdf-vm/asdf-erlang#before-asdf-install) and [PHP](https://github.com/asdf-vm/asdf-php#before-asdf-install)).
3. Claude Code: `make claude`, then set up [memory for this repo](#claude-code-memory).
4. Codex: `make codex`, then trust ponytail's hooks via `/hooks` in Codex.
5. Mistral Vibe: `make vibe`, then put the API key in `~/.vibe/.env`.
6. Local LLMs (optional, several GB): `make ollama`.
7. By hand:
   - Machine-specific SSH hosts in `~/.ssh/config.local`.
   - 1Password: Settings → Developer → "Integrate with 1Password CLI", and Touch ID under Security. Don't add accounts to `op` with the master password.
   - iTerm2: pick a Nerd Font (Profiles → Text).
   - Rectangle: import `rectangle/config.json`.
   - Nirvana: install from the Mac App Store.

## Keeping machines in sync

- **Pull**: `git pull`. Symlinked configs apply immediately.
- **New software or `bin/` script**: rerun `make install`.
- **Changed plugins or models**: rerun `make claude`, `make codex` or `make ollama`.
- **Claude `settings.json`** is copied, not symlinked (Claude replaces symlinks on write). Compare and merge by hand:

  ```bash
  diff <(jq -S . ~/.claude/settings.json) <(jq -S . claude/settings.json)
  ```

- **Codex `config.toml`** is copied too. Compare with `diff ~/.codex/config.toml codex/config.toml`.
- **Vibe `config.toml`** is copied too. Compare with `diff ~/.vibe/config.toml vibe/config.toml`.
- **Cleanup**: `make asdf-clean` drops unused runtime versions, `make clean` removes all symlinks.

`make help` lists all targets.

## Claude Code per project

`make claude` installs all plugins but disables them. Each project opts in via its `.claude/settings.json` (or `settings.local.json` for one machine only):

```json
{
  "enabledPlugins": {
    "claude-security@claude-plugins-official": true,
    "elixir-phoenix@oliver-kriska": true,
    "sgoettschkes-dev@dotfiles": true,
    "sgoettschkes-gtd@dotfiles": true
  },
  "deniedMcpServers": [{ "serverName": "claude.ai Gmail" }]
}
```

- **Third-party plugins**: Anthropic's `claude-security` and [elixir-phoenix](https://phxagents.dev/).
- **Own skills** live in `claude/plugins/` (`sgoettschkes-dev`: dev workflow and daily log, `sgoettschkes-gtd`: GTD). Edits apply after a Claude Code restart.
- **MCP servers** come with the plugins. Servers with secrets go into the project with `claude mcp add -s local`.
- **claude.ai connectors** are on everywhere; deny them one by one by name (see `claude mcp list`).

### Claude Code memory

Memories for this repo live in `.claude/memories/` (public) and `.claude/memories/local/` (private, ignored). Per machine, create:

`.claude/settings.local.json`:

```json
{ "autoMemoryDirectory": "~/.dotfiles/.claude/memories" }
```

`CLAUDE.local.md`:

```markdown
This repo is public. Private memories (personal relationships, health, addresses, account ids, private mail/calendar contents, anything machine-specific) go into `.claude/memories/local/`, indexed below instead of in `MEMORY.md`. Unsure? Ask.

- [Title](.claude/memories/local/file.md) — hook
```

## Ollama

Models are listed in `ollama/models.txt` as `<alias> <tag>` (`ollama run small` / `ollama run big`). To change them, edit the file, rerun `make ollama` and `ollama rm` dropped ones. The server runs as a LaunchAgent with its settings in `ollama/com.sgoettschkes.ollama.plist`.

## License

MIT. See [LICENSE](LICENSE).
