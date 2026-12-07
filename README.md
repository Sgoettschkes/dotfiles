Sgoettschkes/dotfiles
=====================

[@Sgoettschkes](https://twitter.com/Sgoettschkes) on dotfiles

My dotfiles; software me use; setup instructions for my environment.

## Installation

Clone repo into `~/.dotfiles`, run install:

```bash
git clone https://github.com/Sgoettschkes/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
make install
```

Or run script direct: `./install.sh`

Install script auto-install:
- asdf
- Git
- GitHub CLI (`gh`)
- Google Workspace CLI (`gws`)
- Homebrew
- iTerm2 (macOS only)
- Mistral Vibe (`vibe`, Mistral terminal coding agent)
- Neovim
- Oh My Zsh
- ripgrep
- tree-sitter CLI
- uv (Python package runner for `uvx`)

Remove all symlinks: `make clean`

## Additional Software

**Nirvana** (GTD task manager, master for all tasks and projects) — install by hand from the Mac App Store: [Nirvana for GTD](https://apps.apple.com/app/nirvana-for-gtd/id1022913190). Use App Store build, not the direct download from nirvanahq.com.

Auto-installed via Homebrew (macOS only):

* 1Password CLI (`op`)
* claude-code
* codex (OpenAI terminal coding agent)
* docker (Docker Desktop)
* gcloud CLI (needed by `gws auth setup`)
* ngrok
* obsidian
* rectangle
* spotify
* tablepro

## Fonts

Auto-installed via Homebrew (macOS only):

* [FiraCode Nerd Font](https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/FiraCode.zip)
* [JetBrainsMono Nerd Font](https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/JetBrainsMono.zip)
* [SauceCodePro Nerd Font](https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/SourceCodePro.zip)

## rectangle configuration

Config in `rectangle/` folder. Import through settings.

## Development environment

Install script symlink SSH, Zsh, Git, asdf configs.

### Local SSH configuration

Local ssh config (must not be in git) go in `~/.ssh/config.local`.

### 1Password CLI

`op` auth through 1Password app integration: app Settings → Developer → "Integrate with 1Password CLI", plus Touch ID in Settings → Security. `op` then ask fingerprint per terminal session — no `op signin`, no `eval`. Account added to `op` by hand (master password) force old per-shell `eval $(op signin)` flow; remove with `op signout --account <shorthand> --forget`. Old tab still fail "not signed in" after switch: stale `OP_SESSION_*` from earlier `eval` win over app — `unset` it or open new tab.

### Personal scripts

`install.sh` symlink executables in `bin/` into `~/.local/bin` (already on PATH). Add command: drop executable in `bin/`, run `make install`. Symlink name match filename.

### Claude Code setup

`make install` not touch Claude. Run `make claude` per machine. Symlink Claude config (`CLAUDE.md`, skills) into `~/.claude`, register MCP servers, then install plugins.

**`settings.json` copied, not symlinked.** Claude Code rewrite `~/.claude/settings.json` whenever config change in-app (`/config`, `/model`, theme, plugin toggles), and write atomic — temp file plus `rename()`. That replace symlink with regular file, so link break silent on first setting change, and two copies drift apart unnoticed. `CLAUDE.md` stay symlinked because Claude never write it.

So `make claude` seed `~/.claude/settings.json` from `claude/settings.json` only when file not exist yet, never touch existing one. Tracked copy = bootstrap seed. Reconcile by hand after in-app settings change — `diff <(jq -S . ~/.claude/settings.json) <(jq -S . claude/settings.json)` show drift with key order normalised.

Each MCP = one `register` call in `claude/setup.sh`. Configured now:

* **Nirvana** — HTTP transport at `mcp.nirvanahq.com`
* **Chrome DevTools** — `chrome-devtools-mcp@1.4.0` for browser automation (need Chrome installed separate)

`make claude` skip MCPs already registered (so HTTP/OAuth servers like Nirvana not re-auth every run). Force re-register after config edit or token rotate: `claude mcp remove <name> -s user && make claude`. Verify with `/mcp` in Claude Code.

### Claude Code plugins

Plugin config in **`claude/settings.json`** (tracked, copied to `~/.claude/settings.json` — see note above): `enabledPlugins` hold enable toggles, `extraKnownMarketplaces` register where each plugin fetched from.

Neither key fetch plugin code. `make claude` do it: each `install_plugin` call in `claude/setup.sh` add plugin's marketplace (if repo given and not configured yet), then install plugin at user scope. Already installed = skipped. New plugin: add `enabledPlugins` entry (plus `extraKnownMarketplaces` entry unless built-in marketplace) and `install_plugin` call. Verify with `claude plugin list`.

#### claude-security

Anthropic's security review plugin from built-in `claude-plugins-official` marketplace (no `extraKnownMarketplaces` entry needed).

#### elixir-phoenix

Elixir/Phoenix support, see [phxagents.dev](https://phxagents.dev/).

### Claude Code memory

Repo memories live in `.claude/memories/` (tracked, so public); private ones in gitignored `.claude/memories/local/`. Per machine, create both local files:

`.claude/settings.local.json` (ignored by global gitignore):

```json
{ "autoMemoryDirectory": "~/.dotfiles/.claude/memories" }
```

`CLAUDE.local.md`:

```markdown
This repo is public. Private memories (personal relationships, health, addresses, account ids, private mail/calendar contents, anything machine-specific) go into `.claude/memories/local/`, indexed below instead of in `MEMORY.md`. Unsure? Ask.

- [Title](.claude/memories/local/file.md) — hook
```

### Codex setup

Run `make codex` per machine. Symlink `AGENTS.md` into `~/.codex`, then register MCP servers via `codex mcp add` (none configured yet — add `register` calls in `codex/setup.sh`). Like `make claude`, skip MCPs already registered. Verify with `codex mcp list`.

Codex rewrite `config.toml` at runtime and not load plugins/MCP from shareable overlay, so no sync possible. Stay machine-local at `~/.codex/config.toml`, hand-edited per machine.

### Codex plugins

Install these plugins by hand on each machine (`make codex` not do it). Verify with `codex plugin list`.

#### superpowers

Composable skill-based software-development methodology, see [github.com/obra/superpowers](https://github.com/obra/superpowers). Built-in `openai-curated` marketplace:

```bash
codex plugin add superpowers@openai-curated
```

#### ECC

Agent-harness "operating system": skills, instincts, memory, security rules for coding agents, see [github.com/affaan-m/ECC](https://github.com/affaan-m/ECC). Git-sourced marketplace, so register before install:

```bash
codex plugin marketplace add affaan-m/ECC
codex plugin add ecc@ecc
```

#### ponytail

Push agent toward minimal code — reuse and built-ins before write anything new, see [github.com/DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail). Git-sourced marketplace, so register before install:

```bash
codex plugin marketplace add DietrichGebert/ponytail
codex plugin add ponytail@ponytail
```

Ponytail ship two lifecycle hooks. Review and trust them via `/hooks` in Codex, then start new thread.

### Mistral Vibe setup

Run `make vibe` per machine. Symlink `vibe/AGENTS.md` and `vibe/config.toml` into `~/.vibe`.

`config.toml` symlink safe, unlike Claude `settings.json`: Vibe resolve path before atomic write, so in-app setting changes land in repo file. Review with `git diff`. MCP servers go in same file as `[[mcp_servers]]`. Keep secrets out; API key belong in untracked `~/.vibe/.env`. Rest of `~/.vibe` (caches, history, logs, `trusted_folders.toml`) = machine-local runtime state.

### Ollama

Run `make ollama` per machine (not part of `make install`: models are several GB each). Install `ollama` formula, run `ollama serve` as LaunchAgent `com.sgoettschkes.ollama`, pull every model in `ollama/models.txt`. Rerun update models; models installed but not listed get printed, not removed.

**LaunchAgent, not `brew services`.** Formula's service fix env (flash attention + q8_0 KV cache only). Own plist in `ollama/com.sgoettschkes.ollama.plist` carry full server env: localhost only, 16k context, one loaded model, 2 min keep-alive. Template rendered into `~/Library/LaunchAgents/` (binary path differ per machine). After plist edit: rerun `make ollama`. Logs: `~/.ollama/logs/server.log`.

Models (and what each is for) listed in `ollama/models.txt` as `<alias> <tag>`: `ollama run small` (fast, ~8 GB) or `ollama run big` (slow, ~18 GB). Alias = `ollama cp` of tag, share blobs, no extra disk; recopied every run because alias keep pointing at old manifest after pull. Sized for 24 GB Macs: Metal cap GPU memory at ~17.8 GiB, and loaded model's memory taken from all other apps — `big` squeeze them, so unload early with `ollama stop big`.

Add/remove model: edit `ollama/models.txt`, run `make ollama`, `ollama rm <model>` (and its alias) for dropped ones.

### asdf

After install script, install all asdf plugins and tools:

```bash
make asdf
```

**Note:** Erlang/Elixir: check [prerequisites](https://github.com/asdf-vm/asdf-erlang#before-asdf-install) before run.

**Note:** PHP: check [prerequisites](https://github.com/asdf-vm/asdf-php#before-asdf-install) before run.

**Note:** Lua 5.1 used because lazy neovim plugin manager need it.

## License

MIT. See [LICENSE](LICENSE).