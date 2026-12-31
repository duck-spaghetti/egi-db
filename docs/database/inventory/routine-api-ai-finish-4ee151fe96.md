# api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/ai.md) · [Index](inventory-api.md)

Settle known usage once and accept only eligible, verified proposals.

**routine** · installed, consumer migration planned · `008_ai`

`(p_job uuid, p_lease uuid, p_dispatch uuid, p_usage jsonb, p_result jsonb) → text`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_ai_worker EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_ai_worker`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

A matching completed response replays without another charge. Changed output raises 40001. An invalid usage count raises 22023.

### Example

```sql
SELECT * FROM api.ai_finish(:job,:lease,:dispatch,:usage,:suggestions);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/08-ai.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.contact_protections`](table-access-contact-protections.md), [`table:access.grants`](table-access-grants.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.source_admissions`](table-access-source-admissions.md), [`table:ai.budget_reservations`](table-ai-budget-reservations.md), [`table:ai.charges`](table-ai-charges.md), [`table:ai.configurations`](table-ai-configurations.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:ai.settings`](table-ai-settings.md), [`table:cards.contact_entries`](table-cards-contact-entries.md), [`table:preparation.acquisition_links`](table-preparation-acquisition-links.md), [`table:preparation.assertions`](table-preparation-assertions.md), [`table:preparation.locators`](table-preparation-locators.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.processing_runs`](table-preparation-processing-runs.md), [`table:preparation.record_versions`](table-preparation-record-versions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.suppressions`](table-sources-suppressions.md)
- Write · [`table:ai.budget_periods`](table-ai-budget-periods.md), [`table:ai.charges`](table-ai-charges.md), [`table:ai.events`](table-ai-events.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:preparation.proposals`](table-preparation-proposals.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:ai.eligible(ai.jobs)`](routine-ai-eligible-d86212f88a.md), [`routine:ai.leased(uuid,uuid,uuid)`](routine-ai-leased-5630f764a2.md), [`routine:ai.settle(ai.jobs,jsonb,uuid,text)`](routine-ai-settle-9df71862ea.md), [`routine:ai.valid_result(ai.jobs,jsonb)`](routine-ai-valid-result-f32a376f00.md)
- Mentions (inferred) · [`table:ai.jobs`](table-ai-jobs.md)
- Writes (inferred) · [`table:ai.events`](table-ai-events.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:preparation.proposals`](table-preparation-proposals.md)
