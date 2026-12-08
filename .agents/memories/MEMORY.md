# Memory Index

This repo is public, so every memory goes into one of two places:

- **Public**: `.agents/memories/`, indexed below.
- **Private**: the gitignored `.agents/memories/local/`, indexed in the gitignored `.agents/memories/MEMORY.local.md` (create it if it doesn't exist). A memory is private if it is:
  - anything others should not read
  - only relevant to this machine or setup
  - about the user, e.g. communication preferences

Rules for every memory, public or private:

- Only save what will be valuable in the future. Skip anything not needed later.
- If a file in the repo already holds the fact, point to the file instead of duplicating it. Especially code.
- Keep it short and to the point.

## How to use

- **Read**: the index lists memories only. Open a memory file when its line looks relevant to the task.
- **Save** when the user says "remember", corrects how you work, confirms a non-obvious approach, or states a preference. Don't save what only matters to the current task.
- **Format**: one memory per file, named `<slug>.md`:

  ```markdown
  ---
  name: <slug>
  description: <one line, used to decide relevance>
  metadata:
    type: user | feedback | project | reference
  ---

  <the fact; for feedback and project add **Why:** and **How to apply:** lines>
  ```

- **Index**: add one line per memory to the matching index: `- [Title](<slug>.md) — hook`. Update an existing memory instead of adding a duplicate; delete memories that turn out to be wrong.

## Memories
