# api.ai_dispatch(uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/ai.md) · [Index](inventory-api.md)

Revalidate authority and atomically reserve the worst-case cost before sending.

**routine** · installed, consumer migration planned · `008_ai`

`(p_job uuid, p_lease uuid) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_ai_worker EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_ai_worker`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

Reserve the maximum approved cost before external work. A reused or revoked lease raises 42501. Commit the dispatch before contacting the provider.

### Example

```sql
SELECT * FROM api.ai_dispatch(:job,:lease);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/08-ai.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.contact_protections`](table-access-contact-protections.md), [`table:access.grants`](table-access-grants.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.source_admissions`](table-access-source-admissions.md), [`table:ai.configurations`](table-ai-configurations.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:ai.settings`](table-ai-settings.md), [`table:cards.contact_entries`](table-cards-contact-entries.md), [`table:preparation.acquisition_links`](table-preparation-acquisition-links.md), [`table:preparation.assertions`](table-preparation-assertions.md), [`table:preparation.locators`](table-preparation-locators.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.processing_runs`](table-preparation-processing-runs.md), [`table:preparation.record_versions`](table-preparation-record-versions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.suppressions`](table-sources-suppressions.md)
- Write · [`table:ai.budget_periods`](table-ai-budget-periods.md), [`table:ai.budget_reservations`](table-ai-budget-reservations.md), [`table:ai.events`](table-ai-events.md), [`table:ai.jobs`](table-ai-jobs.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:ai.cost(ai.configurations,integer,integer,integer)`](routine-ai-cost-6bed32897e.md), [`routine:ai.eligible(ai.jobs)`](routine-ai-eligible-d86212f88a.md), [`routine:ai.leased(uuid,uuid,uuid)`](routine-ai-leased-5630f764a2.md)
- Mentions (inferred) · [`table:ai.jobs`](table-ai-jobs.md)
- Reads (inferred) · [`table:ai.configurations`](table-ai-configurations.md)
- Writes (inferred) · [`table:ai.budget_periods`](table-ai-budget-periods.md), [`table:ai.budget_reservations`](table-ai-budget-reservations.md), [`table:ai.events`](table-ai-events.md), [`table:ai.jobs`](table-ai-jobs.md)
