---
name: start-work
description: Take a piece of dev work from a Notion 🔨 Product Backlog ticket all the way to a fresh Claude session implementing it in an isolated git worktree. Arrive at a ticket one of three ways — create a new ticket, work a specific existing ticket, or browse/filter the backlog (e.g. limited to one Epic) — then warn if the chosen ticket isn't "Selected for development" or is assigned to someone else, claim it, create a Paseo worktree workspace in the current project via the paseo-handoff skill and wait for its setup, ask how the new session should start (/phx:plan then /phx:work, /phx:quick, plain implementation, or wait for the user), write the full ticket/PR/Epic briefing to .claude/plans/<slug>/initial.md in the worktree, and hand off to a new Claude agent in that workspace. Use when the user says "do dev work", "start dev work", "work a ticket", "spin up a worktree for …", "pick up the next ticket and start building", etc.
---

# Do dev work

Get from "I want to work on something" to a fresh Claude agent implementing it in its own Paseo worktree workspace. Run everything from a Paseo agent in the **access_owl** project's main checkout.

Two Claude instances are involved:
- **This (orchestrator) instance**: steps 1–5 — arrive at a ticket, validate/claim, create the worktree, pick the start mode, write the handoff file, launch the new session.
- **The new instance** (a stand-alone Paseo agent created through the `paseo-handoff` skill, not a subagent of this one): step 6 — starts the way the chosen mode says, and suggests review/walk-through when they apply. Its briefing lives in `.claude/plans/<slug>/initial.md` (written in §5), not in its first prompt.

Pairs with `accessowl-fix-notion-ticket` (single-instance variant) and the team conventions in `.claude/memory/`.

## 1. Arrive at a ticket

Ask which path the user wants if not already clear:

- **A — Create a new ticket.** If the `accessowl-create-notion-ticket` skill is available, invoke it to gather, draft, re-read and create the ticket, and tell it to set `Status = "In progress"` and `Assign = ["<current-user-id>"]` (resolution in §2) instead of its defaults. Otherwise gather title/scope (and follow-up context like a prior PR or Epic) and create it in the **🔨 Product Backlog** data source `collection://01334783-facd-4b17-81f2-de35711770de` via `notion-create-pages` with `Status = "In progress"`, `Assign = ["<current-user-id>"]` (resolution in §2), `Type` (`"Feature ⭐️"` / `"Bug 🐞"`), `Priority` (`"Showstopper"`/`"High"`/`"Medium"`/`"Cosmetic"`), and the `Epic` relation when one applies (pass the Epic page URL). A freshly created ticket skips the §2 warnings — it's ours and claimed at creation.
- **B — Work a specific existing ticket.** From a Notion URL/id or enough title to find it (`notion-search` / `notion-fetch`). Then §2.
- **C — Browse the backlog.** Query the data source (`notion-query-data-sources` SQL over `collection://01334783-facd-4b17-81f2-de35711770de`, or the board view) honoring any filter the user gives — most commonly one **Epic** (the `Epic` relation points at `collection://691eebe0-5a82-4595-a479-5d32319d43be`), but also Status, Type, Priority, or assignee. Present candidates, let the user pick, then §2.

Whenever you read an existing ticket (paths B and C), don't stop at the page description — also fetch its **comments** via `notion-get-comments`. Comments often carry clarifications, scope changes, or decisions that never made it into the description. Fold anything relevant into the context you gather.

Before coding direction is set, confirm the work lives in **this** repo — if the symptom originates in `extractor`/`provisioner` (see `reference_repo_boundaries`), flag it and stop.

## 2. Validate & claim (paths B and C)

Resolve the current user's Notion id from the session email via `notion-get-users`.

**Re-fetch the ticket** right before claiming, then **warn** if either holds:
- `Status` is not `"Selected for development"` (still Backlog/To triage, already In progress, Completed, Rejected, …), or
- `Assign` contains someone other than the current user.

State what you found and ask whether to proceed. Never silently claim a ticket that trips either condition.

Once cleared: `notion-update-page` with `command: update_properties`, `properties: {"Status": "In progress", "Assign": "[\"<user-id>\"]"}`.

## 3. Create the worktree workspace

Pick a **short** branch name — kebab-case, ~2–4 meaningful words from the ticket title, no ticket-id noise (e.g. `app-hub-experimental2-gate`, not `app-hub-gate-web-request-flow-on-experimental2-feature-flag`). It is also the worktree slug, and `.paseo/worktree.exs` derives the dev/test DB suffixes from the slug (47 characters at most), so keep it tight.

Read the `paseo-handoff` skill (and the `paseo` skill it requires) and follow its workspace step with these values:

1. `git fetch origin main`, so the branch starts from the current `origin/main`.
2. `inspect_workspace` (no id) for the current workspace's `projectId`.
3. `create_workspace` with `isolation: "worktree"`, `mode: "branch-off"`, `branchName: <branch>`, `baseBranch: "origin/main"`, `worktreeSlug: <branch>`, `projectId`, and `title: <branch>`. If the branch already exists, use `mode: "checkout-branch"` with `branch: <branch>` instead. Note the returned `workspaceId` and `cwd` — the worktree path.

Paseo runs the `paseo.json` setup (env, build, dev DB clone, migrations, test DB) **in the background** after `create_workspace` returns, and neither MCP nor the CLI reports its status. Wait for it before §5, because the new agent must not run `mix` in a half-built worktree. Setup takes a few minutes; every setup command runs with the worktree as its cwd, so it is finished once no process has that cwd for 30 seconds:

```bash
WT=<worktree-path>; idle=0
until [ $idle -ge 3 ]; do
  sleep 10
  if lsof -d cwd -Fn 2>/dev/null | grep -qxF "n$WT"; then idle=0; else idle=$((idle+1)); fi
done
```

Run it with a 10-minute timeout. Then check the result — Paseo shows no error to this session when a setup step fails:

```bash
cd <worktree-path> && grep -E '^export (PASEO_WORKTREE|DATABASE_NAME|TEST_DATABASE_NAME|PORT|TEST_PORT)=' .env.local
PGPASSWORD=postgres psql -h localhost -U postgres -tAc "SELECT datname FROM pg_database WHERE datname IN ('<dev-db>', '<test-db>')"
PGPASSWORD=postgres psql -h localhost -U postgres -d <test-db> -tAc "SELECT count(*) FROM schema_migrations"
```

All five variables, both DBs and a non-zero migration count mean setup succeeded. Anything missing → setup failed: stop, tell the user which part is missing, and point them at the workspace's setup output in the Paseo app. Don't hand off into a broken worktree.

## 4. Choose the start mode

Ask the user via `AskUserQuestion` how the new session should start — every time, unless they already said so in this conversation. Each option maps to one variant of the template's "Your remaining steps":

| Option | Template variant | New session does |
|---|---|---|
| **Plan, then work** | A | `/phx:plan` → asks the user to `/clear` and run `/phx:work <plan>` |
| **Quick** | B | `/phx:quick` straight from the ticket — no `/phx:plan`, no plan file; asks the user if the change outgrows quick mode |
| **Implement directly** | C | implements straight from the briefing — no phx skills mentioned |
| **Wait for me** | D | confirms it's briefed, then waits for the user — no phx skills mentioned |

## 5. Write the handoff file & hand off to the new agent

The new agent starts cold; its entire briefing lives in a handoff file inside the worktree, and its initial prompt is only a pointer to it. The file, not the prompt, is the briefing because `sgoettschkes-dev:finish-work` reads the ticket URL from it later.

1. Use the branch name as the **slug**.
2. Fill in the template at `references/initial-template.md` in this skill's base directory: replace every `{placeholder}` with what §§1–4 gathered (including `{worktree-path}` — the absolute worktree path (`cwd`) returned by `create_workspace`), keep only the "Your remaining steps" variant for the chosen mode, drop the sections the template marks as deletable when they don't apply, and let nothing template-ish (placeholders, variant labels, fill-in instructions) survive into the result. Surface anything from the ticket comments the new session can't re-derive from the ticket page itself.

   Three sections are mandatory in every mode — never trim, shorten, or reword them, and never mark them deletable:
   - **"First: sync with main"**: fetches `origin/main` and rebases the new branch onto it before any work starts, because `origin/main` may have moved since the worktree was created.
   - **"Review & verification"**: tells the new session to suggest `accessowl-review` after significant code changes and `accessowl-walk-through-change` for visual changes.
   - **"Plan file block"**: propagates the review/walk-through suggestion into any plan file, the only context that survives a `/clear`.

   For modes C and D, the result must not mention any phx skill.
3. Write it to `<worktree-path>/.claude/plans/<slug>/initial.md`.
4. Hand off by following the `paseo-handoff` skill's agent step, with these overrides:
   - **Profile**: call `list_profiles` as the handoff skill says. When no profile fits, use `provider: "claude/<model this session runs on>"` with `settings.modeId: "auto"`, and tell the user you fell back.
   - **Placement**: `workspaceId` of the workspace from §3.
   - **Stand-alone**: pass `detached: true`, so the new agent has no parent link, isn't nested under this session and isn't archived with it. This overrides the handoff skill's rule against creating detached agents. With `detached: true`, `subscribe` defaults to `false`; leave it that way.
   - **Title**: `[Handoff] <ticket title>`, trimmed to 60 characters.
   - **Initial prompt**: `Follow .claude/plans/<slug>/initial.md — it is your full briefing from the sgoettschkes-dev:start-work skill.` — instead of the handoff skill's inline briefing template.

   Instead of the handoff skill's parentage check, confirm the agent is stand-alone: `create_agent` returned `detached: true`, and `get_agent_status` shows no `paseo.parent-agent-id` in `snapshot.labels`. Don't wait or poll for the agent.

## 6. In the new instance — reference only, nothing to do here

`initial.md` carries the new session's steps for the chosen mode. In mode A it writes the review/walk-through suggestion checkbox into the plan file (verbatim text in the template), so the session executing `/phx:work` after the `/clear` still gets it. In every mode it suggests **accessowl-review** after significant code changes and **accessowl-walk-through-change** for visual changes — suggest only, never run unasked.

## Done

Before launching, re-read the written `initial.md` and confirm: the "First: sync with main", "Review & verification" and "Plan file block" sections are present, and exactly one "Your remaining steps" variant remains. Then report back: the ticket (title + URL), its claimed state, the branch, workspace id and worktree path, the ports and DB names from the worktree's `.env.local`, the handoff file path (`.claude/plans/<slug>/initial.md`), the agent id, and the chosen start mode with what the new agent is doing now. Mention that the agent runs stand-alone in its workspace, not as a subagent of this session. This instance's job ends there.
