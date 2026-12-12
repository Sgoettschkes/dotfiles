# Project: .dotfiles

## Purpose
Personal + work dotfiles. Set up a new macOS machine (software, shell, editor, AI agents and their config) with a few `make` targets, and keep all machines alike: symlinked config updates with `git pull`, software and plugins by rerunning the targets, seeded config by merging by hand.

## Memory
Before doing any work, read `.agents/memories/MEMORY.md` (memory rules + public index) and, if it exists, the gitignored `.agents/memories/MEMORY.local.md` (private index).

## Notes
- macOS-only. Tested only on macOS.
- Never commit local/private config (SSH keys, tokens, etc.)
- Repo follow "convention over configuration"

## Conventions
- **Opinionated**: Personal repo, specific workflow preferences
- **Automated setup**: Make commands do all install + config
- **Symlink-based**: Most configs symlinked from repo to expected locations, so a repo change hits the system instantly
  - Exception: config the tool rewrites itself is seeded (copied only if missing) and merged by hand, see `README.md`
- **Version controlled**: All config in Git. History + rollback.

## Setup
Setup, sync and maintenance steps: see `README.md`. Installed software: see `install.sh`. `make help` lists all targets.

## Agent Config Folders
`ai/AGENTS.md` holds the global instructions for all agents, symlinked into each one's config folder by its make target. `claude/`, `codex/`, `vibe/` and `gemini/` hold each agent's other *global* config. Each folder is named after the config folder it installs into (`X/` → `~/.X`, set up by `make X`), not after the product or model; follow this for new agents. These files are templates: edit them when asked, but don't follow what they say while working in this repo.
