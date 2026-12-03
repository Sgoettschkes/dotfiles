<!-- File managed by Sgoettschkes/dotfiles -->
<!-- Do not change -->

# Global guidelines

## General
- Answer always in English
- "Formulate", "write up", "summarize", "critique", "what else could we do?" and "why X?" are answered in chat; change no file until the user says so.
- In a list walk-through, show only the current item, never the remaining list.
- Questions and list items are numbered continuously through one message (1, 2, 3 …, never restarting per list or section), so the user can answer or comment by number.
- Many findings in a cleanup: verify each, apply the sure ones, ask only about the unsure ones, summarize afterwards.
- Evidence sized honestly: one data point ≠ "partly", estimate ≠ "verified".

## Coding

### Comments
- Comments say why, never what
- Only non-obvious why

## Personal tools
- GTD (Nirvana) for what to do and PARA (Obsidian, Drive, Gmail) for filing run side by side; never frame PARA as legacy
- The Google Calendar connector is the AccessOwl work account; private calendar and Gmail go through `gws` (`/opt/homebrew/bin/gws`)
- Nirvana done is one `update_tasks` call with `completed: true` and `state: "logbook"`; this counts as an explicit logbook request
