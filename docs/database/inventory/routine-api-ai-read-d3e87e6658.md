# api.ai_read(uuid,uuid,integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/ai.md) · [Index](inventory-api.md)

Show workspace job state and eligible proposals without worker credentials.

**routine** · installed, consumer migration planned · `008_ai`

`(p_preparation uuid, p_job uuid DEFAULT NULL::uuid, p_limit integer DEFAULT 100) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Read permitted job status and proposals. Worker leases and raw inputs remain private. Refresh after cancellation or reconciliation.

### Example

```sql
SELECT * FROM api.ai_read(:preparation,:job);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/08-ai.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.contact_protections`](table-access-contact-protections.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:access.source_admissions`](table-access-source-admissions.md), [`table:ai.charges`](table-ai-charges.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:ai.settings`](table-ai-settings.md), [`table:cards.contact_entries`](table-cards-contact-entries.md), [`table:preparation.acquisition_links`](table-preparation-acquisition-links.md), [`table:preparation.assertions`](table-preparation-assertions.md), [`table:preparation.locators`](table-preparation-locators.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.processing_runs`](table-preparation-processing-runs.md), [`table:preparation.proposals`](table-preparation-proposals.md), [`table:preparation.record_versions`](table-preparation-record-versions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.suppressions`](table-sources-suppressions.md)

## Connections

- Calls (inferred) · [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:ai.eligible(ai.jobs)`](routine-ai-eligible-d86212f88a.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md)
- Mentions (inferred) · [`table:ai.jobs`](table-ai-jobs.md)
- Reads (inferred) · [`table:ai.charges`](table-ai-charges.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:preparation.assertions`](table-preparation-assertions.md), [`table:preparation.locators`](table-preparation-locators.md), [`table:preparation.proposals`](table-preparation-proposals.md), [`table:sources.acquisitions`](table-sources-acquisitions.md)
