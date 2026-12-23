# dotfiles

Sets up my macOS machines and keeps them in sync. Configs are symlinked from this repo, so a `git pull` updates every machine; Make targets install the software and are safe to rerun.

## New machine

1. Clone and install (Homebrew, CLI tools, apps, fonts, shell, symlinks; `setup.sh` has the full list):

   ```bash
   git clone https://github.com/Sgoettschkes/dotfiles.git ~/.dotfiles
   cd ~/.dotfiles
   make setup
   ```

   Existing files are moved to `*.backup`.

2. Language runtimes: `make asdf` (first install the build prerequisites for [Erlang](https://github.com/asdf-vm/asdf-erlang#before-asdf-install) and [PHP](https://github.com/asdf-vm/asdf-php#before-asdf-install)).
3. Claude Code: `make claude`.
4. Codex: `make codex`.
5. Mistral Vibe: `make vibe`, then put the API key in `~/.vibe/.env`.
6. Gemini: `make gemini`, then sign in with `agy login`.
7. Paseo: `make paseo` (settings + plugins).
8. Local LLMs (optional, several GB): `make ollama`.
9. By hand:
    - Machine-specific SSH hosts in `~/.ssh/config.local`.
    - 1Password: Settings → Developer → "Integrate with 1Password CLI", and Touch ID under Security.
    - Paseo: pick a Nerd Font (and font size) for the Terminal (Settings → Appearance → Code Font)
    - iTerm2: pick a Nerd Font (Profiles → Text).
    - Rectangle: import `rectangle/config.json`.
    - Nirvana: install from the Mac App Store.

## Keeping machines in sync

- **Pull**: `git pull`. Symlinked configs apply immediately.
- **New software or `bin/` script**: rerun `make setup`.
- **Changed plugins or models**: rerun `make claude`, `make paseo` or `make ollama`.
- **Paseo settings**: shared daemon settings live in `paseo/config.json`. Rerun `make paseo`; changes made in the app go into that file by hand.
- **Claude `settings.json`** is copied, not symlinked (Claude replaces symlinks on write). Compare and merge by hand:

  ```bash
  diff <(jq -S . ~/.claude/settings.json) <(jq -S . claude/settings.json)
  ```

- **Codex `config.toml`** is copied too. Compare with `diff ~/.codex/config.toml codex/config.toml`.
- **Vibe `config.toml`** is copied too. Compare with `diff ~/.vibe/config.toml vibe/config.toml`.
- **Gemini `settings.json`** is copied too (the CLI rewrites it on every start). Compare with `diff <(jq -S . ~/.gemini/antigravity-cli/settings.json) <(jq -S . gemini/settings.json)`.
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
  "disableClaudeAiConnectors": true
}
```

- **Third-party plugins**: Anthropic's `claude-security` and [elixir-phoenix](https://phxagents.dev/).
- **Own skills** live in `claude/plugins/` (`sgoettschkes-dev`: dev workflow and daily log, `sgoettschkes-gtd`: GTD). Edits apply after a Claude Code restart.
- **MCP servers** come with the plugins. Servers with secrets go into the project with `claude mcp add -s local`.
- **claude.ai connectors** are on by default. Turn them all off with `disableClaudeAiConnectors` (as this repo does), or deny single ones by name in `deniedMcpServers` (names via `claude mcp list`).

## Ollama

Models are listed in `ollama/models.txt` as `<alias> <tag>` (`ollama run small` / `ollama run big`). To change them, edit the file, rerun `make ollama` and `ollama rm` dropped ones. The server runs as a LaunchAgent with its settings in `ollama/com.sgoettschkes.ollama.plist`.

## License

MIT. See [LICENSE](LICENSE).
