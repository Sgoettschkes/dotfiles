# Project: .dotfiles

## Purpose
Personal + work dotfiles. Set up a new macOS machine (software, shell, editor, AI agents and their config) with a few `make` targets, and keep all machines alike: symlinked config updates with `git pull`, software and plugins by rerunning the targets, seeded config by merging by hand.

## Memory
Before doing any work, read `.agents/memories/MEMORY.md` (memory rules + public memory index) and, if it exists, the gitignored `.agents/memories/MEMORY.local.md` (private memory index).

## Notes
- macOS-only. Tested only on macOS.
- Never commit local/private config (SSH keys, tokens, etc.)
- Repo follow "convention over configuration"

## Software Managed

`install.sh` is canonical software list. Items below shape how work happen in this repo:

- **1Password CLI (`op`)**: auth through 1Password app (Touch ID), see README. No make target use it.
- **Zsh + Oh-My-Zsh + Spaceship**: Shell env, custom prompt + plugins
- **asdf**: Version manager for languages + tools (Node.js, Python, Ruby, etc.)
- **Neovim**: Editor, Lua config
- **Claude Code**: Anthropic CLI for AI coding
- **Codex**: OpenAI terminal coding agent
- **Mistral Vibe**: Mistral terminal coding agent
- **Ollama**: Local LLM server, run as LaunchAgent; model list in `ollama/models.txt`

## Conventions
- **Opinionated**: Personal repo, specific workflow preferences
- **Automated setup**: Make commands do all install + config
- **Symlink-based**: Most configs symlinked from repo to expected locations, so a repo change hits the system instantly
  - Exception: config the tool rewrites itself is seeded (copied only if missing) and merged by hand, see `README.md`
- **Version controlled**: All config in Git. History + rollback.

## Setup
Setup, sync and maintenance steps: see `README.md`. `make help` lists all targets.

## Agent Config Folders
`claude/`, `codex/` and `vibe/` hold each agent's *global* config, installed into `~/.claude`, `~/.codex` and `~/.vibe`. Their files are templates: edit them when asked, but don't follow what they say while working in this repo.
