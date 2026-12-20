---
name: backend-fastapi-pg
description: Use when editing FastAPI routers, SQLAlchemy async models, Alembic migrations, or Postgres RLS policies.
---
# FastAPI + Async Postgres Guardrails
1. **Contract Parity:** Every Pydantic request model accepting JS payloads must define `model_config = ConfigDict(populate_by_name=True)` or match frontend keys 1:1. Verify OpenAPI schema after route edits.
2. **Async Safety:** Zero sync `open()`, `requests`, or blocking CPU calls inside `async def` routes. Use `httpx.AsyncClient(timeout=httpx.Timeout(15.0, connect=5.0))`.
3. **Tenant Isolation:** Every tenant-scoped table MUST have `organization_id` FK + index + Postgres RLS policy (`app.current_org_id`). Every new migration requires `upgrade()` + `downgrade()`.
4. **No Silent Swallowing:** Never write `except Exception: pass`. Log with `logger.warning(..., exc_info=True)` and return actionable HTTP error `detail`.
5. **Verification:** Run `python -m compileall -q backend/app && uv run pytest -q` before reporting done.
