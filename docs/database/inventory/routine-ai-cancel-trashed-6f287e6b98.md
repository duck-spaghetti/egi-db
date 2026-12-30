# ai.cancel_trashed()

[Home](../../README.md) · [Domain](../../domains/ai.md) · [Contract](../../contracts/ai.md) · [Index](inventory-ai.md)

Cancel outstanding work when a preparation is trashed.

**routine** · internal · `008_ai`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of invokes (catalogue) · [`trigger:preparation.preparations.cancel_jobs`](table-preparation-preparations.md)
- Writes (inferred) · [`table:ai.jobs`](table-ai-jobs.md)
