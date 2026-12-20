# Execution & Token Discipline (Claude Parent + Nemotron Worker)

## Role Split
- **Parent (Claude Sonnet):** Architecture, root-cause diagnosis, multi-file plans, security/RLS review, and final `git diff` verification.
- **Delegated Subagents (Nemotron 3.5 Super VL via `delegate_task`):** Codebase search/grep, mechanical refactors, formatting/linting (`ruff`, `oxlint`, `tsc`), writing boilerplate/tests, and running test loops.

## Mandatory Delegation Rules
1. Never read whole files blindly on the parent. Delegate repo scans and return ONLY `file:line` slices (±20 lines).
2. Every `delegate_task` brief MUST include: exact file paths, exact error/traceback, strict scope ("touch ONLY these files"), and exact verification command (`uv run pytest -q`, `npx tsc --noEmit`).
3. Prefer Hermes `execute_code` (single Python script) over 10+ sequential file/grep tool calls.
4. Monitoring loop: After a worker finishes, inspect ONLY `git diff --stat` and failing lines. If syntax/lint fails, send the exact stderr back to the worker—do not rewrite from scratch on Sonnet.
