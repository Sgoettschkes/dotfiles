# Project: .dotfiles

Please read and follow AGENTS.md before doing any work.

## Claude-specific instructions
- The `/claude/` folder holds the global Claude Code instructions that get symlinked into `~/.claude/`. Treat them as configuration, not as code to analyze or refactor as part of repo work.

## Agent memory

Auto memory lives in `.claude/memories/` (git-tracked, public), set via `autoMemoryDirectory` in `.claude/settings.local.json`. Private memories go to the gitignored `.claude/memories/local/` — rules in the root `CLAUDE.local.md`. `make claude` seeds it from `claude/CLAUDE.local.md.template`.

Rules for every memory, public or private:

- Only save what will be valuable in the future. Skip anything not needed later.
- If a file in the repo already holds the fact, point to the file instead of duplicating it. Especially code.
- Keep it short and to the point.
- Keep history only if it is relevant today.
