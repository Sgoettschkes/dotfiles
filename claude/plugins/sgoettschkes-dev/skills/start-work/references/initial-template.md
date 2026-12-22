# Initial context: {ticket-title}

**Ticket**: {ticket-url}
**Branch**: {branch}
**Worktree**: {worktree-path}
**Claimed**: Status "In progress", assigned to {user-name}
**Written**: {date} by the sgoettschkes-dev:start-work skill

## Why this file exists

You are a fresh Claude session in a dedicated git worktree, launched to
implement the ticket above. This file is your full briefing: it carries
everything the orchestrator session knew that you cannot re-derive on your
own. Read it fully, then sync with main and work through "Your remaining
steps".

## Review & verification — suggest these, every time

- After **significant code changes**, suggest the user run the
  **accessowl-review** skill (`/accessowl-review`) before committing or
  opening a PR.
- When the change includes **user-visible/visual changes** checkable in a
  browser, suggest the **accessowl-walk-through-change** skill
  (`/accessowl-walk-through-change`) to present it for manual verification.

Suggest only — don't run either unasked. Nothing visual? Say so instead of
suggesting the walk-through.

## Context

{One-liner: what the ticket is about and how the PR/Epic below relate to it.}

### From the ticket comments

{Clarifications, scope changes, or decisions found in the ticket's comments
that are NOT in the description. Delete this whole section if the comments
held nothing relevant.}

### Related resources

- **Prior/related PR**: {pr-url} — read its description, diff, and discussion
  to understand the prior approach. {One line on how it relates.}
- **Epic**: {epic-url} — read the Epic and its sibling tickets to understand
  the broader effort.

{Delete any resource line that doesn't apply; delete the section if none do.}

## First: sync with main

Do this before anything in "Your remaining steps", in every mode.
`origin/main` may have moved since this worktree was created.

```bash
git fetch origin main
git rebase origin/main
```

- Leave the main checkout alone — no `pull` there, no local `main` update.
- Nothing is committed on this branch yet, so the rebase is a fast-forward.
- Either command fails (conflict, dirty tree, auth) → stop and tell the
  user. Don't force, reset or stash on your own.
- If the update brought new migrations or dependencies, run
  `mix deps.get && mix ecto.migrate` before starting.

## Your remaining steps

{Keep exactly ONE of the four variants below — the start mode the user
chose — and delete the other three together with every "Variant …" label.}

{Variant A — plan, then clear and work:}

1. Read the ticket (description **and** comments via `notion-get-comments`)
   plus every resource listed above, before planning.
2. Invoke the phx:plan skill exactly as if the user had typed
   `/phx:plan {ticket-url}` (Skill tool, skill `elixir-phoenix:plan`, the
   ticket URL as args). Steer it to save its plan as
   `.claude/plans/{slug}/plan.md`, next to this file; if it ends up under a
   different slug anyway, use that actual path in the steps below.
3. **Before you stop**, add the "Plan file block" below to the plan file.
   The plan is executed after a `/clear`, by a session that never sees your
   conversation — the plan file is the only channel that survives, so this
   step is mandatory.
4. Ask the user to run `/clear` and then `/phx:work <path-to-the-plan>`.

{Variant B — quick implementation, no phx:plan:}

1. Read the ticket (description **and** comments via `notion-get-comments`)
   plus every resource listed above.
2. Invoke the phx:quick skill exactly as if the user had typed
   `/phx:quick <one-line summary of the ticket>` (Skill tool, skill
   `elixir-phoenix:quick`, the summary as args). Do **not** run `/phx:plan`
   first.
3. If phx:quick hits its escape hatch (change too big for quick mode), stop
   and ask the user how to continue rather than switching to planning on
   your own.

{Variant C — implement directly:}

1. Read the ticket (description **and** comments via `notion-get-comments`)
   plus every resource listed above.
2. Implement the ticket directly in this session, suggesting the skills
   from "Review & verification" when they apply.

{Variant D — wait for the user:}

1. Confirm in one or two lines that you've read this briefing for
   "{ticket-title}", then wait for the user's instructions. Don't read the
   ticket or start any work until they say so.

## Plan file block

Whenever you write a plan file for this ticket, append this final checkbox
to the plan's task list, verbatim:

```markdown
- [ ] Suggest next steps to the user: the accessowl-review skill
  (/accessowl-review) if the change touched significant code, and the
  accessowl-walk-through-change skill (/accessowl-walk-through-change) if it
  includes user-visible/visual changes checkable in a browser (otherwise say
  so). Suggest only — don't run either unasked.
```
