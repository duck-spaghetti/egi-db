# api.operations_queue(integer,integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/operations.md) · [Index](inventory-api.md)

List identifiers of outstanding operations without evidence, contacts or inputs.

**routine** · planned · `013_operations`

`(p_limit integer DEFAULT 100, p_offset integer DEFAULT 0) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_maintenance EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md)
- Reads (inferred) · [`table:ai.budget_reservations`](table-ai-budget-reservations.md), [`table:ai.charges`](table-ai-charges.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.intents`](table-sources-intents.md), [`table:sources.registry_events`](table-sources-registry-events.md), [`table:sources.registry_fences`](table-sources-registry-fences.md)
