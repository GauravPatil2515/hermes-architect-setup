---
name: obsidian-vault-cache
description: Use at task start or after solving complex architecture/bugs to read/store concise knowledge notes in the local Obsidian vault and save tokens across sessions.
---
# Obsidian Vault Caching & Memory (Token Saver)
Store concise knowledge notes in your Obsidian vault under `hermes-cache/<project>/` to avoid re-scanning repos every session.

1. **Lookup Before Scanning:** Before running broad repo scans, check `hermes-cache/<project>/` with `rg` or `obsidian search` for existing architecture maps, schema notes, or past bug root causes.
2. **Store After Milestones:** Delegate to Nemotron (`delegate_task`) to write/update a concise (<80 lines) Markdown note in `hermes-cache/<project>/<topic>.md` with `file:line` pointers, invariants, and gotchas—never paste raw logs.
3. **Obsidian CLI / Wikilinks:** Use `[[wikilinks]]` and frontmatter tags (`#hermes-cache`, `#<project>`) so notes stay searchable in Obsidian.
