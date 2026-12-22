---
name: finish-work
description: Close out a finished piece of dev work — the mirror of [[sgoettschkes-dev:start-work]]. Verifies the PR actually merged, stops the worktree's dev server, sets the Notion 🔨 Product Backlog ticket to Completed, saves the session's learnings and logs the task via sgoettschkes-dev:claude-save-context, deletes the branch on GitHub, and archives the Paseo workspace, whose teardown drops the dev/test DBs and removes the worktree. Use when the user says "finish dev work", "wrap up this ticket", "the PR is merged, clean up", "close out the worktree", "done with this branch", etc.
---

# Finish dev work

Take a merged piece of dev work and leave nothing behind: dev server stopped, ticket closed, learnings saved, task logged, worktree and DBs gone, branch deleted on GitHub, Paseo workspace archived.

Run it from the Paseo agent inside the worktree workspace. Archiving that workspace stops this agent, so the archive is the very last action.

Pairs with `sgoettschkes-dev:start-work` (which created the ticket claim, the Paseo worktree workspace, and the briefing file this skill reads).

Run the steps in order. §2 is a gate: nothing after it runs while the PR is unmerged.

## 1. Gather context — before anything is deleted

Everything that lives in the worktree (the `.claude/plans/<slug>/` briefing and plan, local commit messages, `.env.local`) disappears in §8. Collect all of it now.

```bash
git rev-parse --abbrev-ref HEAD                                        # branch
git rev-parse --show-toplevel                                          # this worktree
git worktree list --porcelain | awk '/^worktree / {print $2; exit}'     # main checkout
gh pr view <branch> --json number,url,title,state,mergedAt,mergeCommit,baseRefName
```

The **workspace**: `inspect_workspace` with no id returns this agent's workspace — note its `workspaceId`, `cwd` and `isolation`. Read `DATABASE_NAME`, `TEST_DATABASE_NAME` and `PORT` from `<worktree>/.env.local`.

The **Notion ticket URL**, in order of preference:

1. `<worktree>/.claude/plans/<slug>/initial.md` — the start-work briefing has it in its header.
2. The PR body or the branch's commit messages — the repo convention puts `Ticket: <title>` plus the Notion URL in the commit description.
3. `notion-search` for the ticket title, then confirm the match with the user.

Never guess the ticket. If none of the three lands it, ask.

## 2. Check the PR merged

The PR is merged only when `state` is `MERGED` **and** `mergedAt` is non-null. Anything else stops the flow:

- `OPEN` → report the PR state (and review state if useful) and stop. The ticket stays as it is.
- `CLOSED` with no `mergedAt` → the PR was closed unmerged. Say so and stop; abandoning work is a different flow and needs the user's call.

Also report which branch it merged into (`baseRefName`) — the ticket only moves to Completed once the change is on `main`.

## 3. Stop the dev server

Early, and well before §8: live connections to the dev DB make `dropdb` fail, and the Paseo teardown only logs dropdb errors — a running server means the worktree vanishes while its DBs stay behind as orphans.

The dev server normally runs as the workspace's **"Phoenix server"** script. `list_workspace_scripts` for this workspace; when it is running, `stop_workspace_script` with that name and confirm the returned status shows it stopped.

## 4. Complete the Notion ticket

Re-fetch the ticket (`notion-fetch`) before writing:

- Already `Completed` → skip, say so.
- `In progress` / `Has review comments` → complete it.
- Anything unexpected (`Rejected`, back in `Backlog`, …) → report and ask before touching it.

```
notion-update-page  page_id: <ticket page id>  command: update_properties
properties: {"Status": "Completed"}
```

## 5. Save context and log the task

Invoke the `sgoettschkes-dev:claude-save-context` skill. It logs the task itself via `sgoettschkes-dev:log-task`, so don't log separately. This is AccessOwl work, so the entry lands in Obsidian **and** Notion.

Hand it two overrides:

- **Versioned edits go to the main checkout, uncommitted.** The worktree's branch is already merged and §8 removes the worktree, so anything written or committed there is lost. Read and edit each versioned target at the same relative path under `<main-checkout>`, and skip its commit offer — the user ships those edits later.
- **Log entry.** The PR is merged, so the entry's verb says so — "Shipped X" / "Merged X", never "Opened PR for X". Hand it the PR URL and the ticket URL to inline.

Both skills own their approval dialogs; don't pre-approve or bypass them.

## 6. Confirm the destructive cleanup

§7 and §8 delete the remote branch, archive the workspace, remove the worktree and drop both DBs. None of that is reversible. Get an explicit go-ahead via `AskUserQuestion` first, listing exactly what goes: workspace, worktree path, dev DB, test DB, remote branch — and that archiving ends this agent.

## 7. Delete the remote branch

Through the **GitHub CLI**:

```bash
gh api repos/{owner}/{repo}/git/ref/heads/<branch>              # still there? 404 = already gone
gh api -X DELETE repos/{owner}/{repo}/git/refs/heads/<branch>   # delete it
```

Repos with "automatically delete head branches" on remove the branch at merge time — a 404 on the first call means done, not an error.

## 8. Archive the workspace

Archiving does the cleanup: it runs the `paseo.json` teardown (drops the dev and test DBs) and then removes the worktree directory.

1. Give the final report (see Done) **before** archiving — this agent stops when the archive runs.
2. `archive_workspace` with this `workspaceId`. If it reports warnings (uncommitted changes, another running agent), nothing changed: show them, with `git -C <worktree> status --short` for a dirty tree, and pass `force: true` only after the user agrees — that throws the changes away.

If teardown fails or times out, Paseo still archives the workspace but leaves the worktree on disk, and a failed `dropdb` is appended to `<main-checkout>/.git/paseo-teardown-errors.log`. The report tells the user to check both.

## Done

Report, one line each, before §8's archive: the PR (number, URL, merged into which branch), the dev server (script stopped, or nothing running), the ticket's new status, which files save-context left uncommitted in the main checkout, where the task got logged, the remote branch, and what the archive will remove (workspace, worktree path, dev and test DB names) plus where to look if it doesn't (`<main-checkout>/.git/paseo-teardown-errors.log`, the worktree path still existing). Name every step that was skipped and why.
