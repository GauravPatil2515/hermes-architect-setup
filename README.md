# Hermes Architect Setup (Claude Sonnet + Nemotron 3.5 Super VL)

Universal, isolated Hermes Agent profile (`architect`) configured for **Architect → Worker Delegation** and aggressive token-saving:

- **Parent Orchestrator (`anthropic/claude-sonnet-5-5`):** Architecture, root-cause diagnosis, tight plans, security/RLS review, and final `git diff` verification.
- **Delegated Child Workers (`kilocode/nvidia/nemotron-3.5-super-vl:free`):** Repo grep/scans, mechanical edits, formatting/linting (`ruff`, `oxlint`, `tsc`), and test loops in isolated context windows.
- **Auxiliary Compression (`kilocode/nvidia/nemotron-3.5-super-vl:free`):** Offloads context compaction summaries to free Nemotron with zero Claude spend.
- **Token-Saving Guards:**
  - `prompt_caching.cache_ttl: "1h"` to keep Anthropic prompt cache warm across long delegation runs.
  - `proactive_prune_tokens: 45000`, `threshold: 0.50`, `threshold_tokens: 90000`, `tail_mode: lean`, `protect_last_n: 12`, `prepare_ahead: true`.
  - `context_file_max_chars: 16000`.
  - Unused toolsets disabled (`web`, `browser`, `browser-use`, `connections`, `tts`, `video`, `video_gen`, `image_gen`), trimming ~7.3 KB of tool schemas per turn.

## Quick Install

```bash
git clone <this-repo>
cd hermes-architect-setup
chmod +x install.sh
./install.sh --project /path/to/your/repo
```

Options:
- `--profile <name>`: Custom Hermes profile name (default: `architect`)
- `--project <path>`: Copies `templates/AGENTS.md` into `<path>/AGENTS.md`
- `--skip-skills`: Skips installing the global `npx skills` pack

## Usage (Any Terminal)

```bash
architect --tui                       # Launch TUI (Ctrl+T to watch Nemotron workers live)
architect                             # Interactive CLI
architect -c                          # Resume latest session
architect -z "Your prompt"            # One-shot non-interactive run
architect -z "Your prompt" --yolo     # One-shot with auto-approved tool calls
architect --reasoning low             # Routine turns with minimal Claude reasoning tokens
architect -m nvidia/nemotron-3.5-super-vl:free --provider kilocode -z "Your prompt"
architect prompt-size                 # Inspect fixed prompt + tool schema budget
architect doctor                      # Verify providers & config
```

## Included Files
- `config/config.yaml` — Token-optimized Hermes profile configuration
- `config/.env.example` — Credential template (`ANTHROPIC_API_KEY`, `KILOCODE_API_KEY`, `KILOCODE_BASE_URL`)
- `templates/AGENTS.md` — Parent/Worker execution & token-discipline contract
- `skills/backend-fastapi-pg/SKILL.md` — FastAPI + Async Postgres + RLS guardrails skill
- `install.sh` — Idempotent setup script
