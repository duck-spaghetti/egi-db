# api.ai_request(uuid,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/ai.md) · [Index](inventory-api.md)

Queue a verified public passage or reuse an identical eligible job.

**routine** · installed, consumer migration planned · `008_ai`

`(p_preparation uuid, p_assertion uuid, p_request uuid) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Reuse the key for an exact retry. Concurrent matching inputs share an active job. A missing enabled configuration raises 55000.

### Example

```sql
SELECT * FROM api.ai_request(:preparation,:assertion,:request);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/08-ai.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.contact_protections`](table-access-contact-protections.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:access.source_admissions`](table-access-source-admissions.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:ai.requests`](table-ai-requests.md), [`table:ai.settings`](table-ai-settings.md), [`table:cards.contact_entries`](table-cards-contact-entries.md), [`table:preparation.acquisition_links`](table-preparation-acquisition-links.md), [`table:preparation.assertions`](table-preparation-assertions.md), [`table:preparation.locators`](table-preparation-locators.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.processing_runs`](table-preparation-processing-runs.md), [`table:preparation.record_versions`](table-preparation-record-versions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.suppressions`](table-sources-suppressions.md)
- Write · [`table:ai.events`](table-ai-events.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:ai.requests`](table-ai-requests.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:ai.input(uuid,uuid,uuid,uuid)`](routine-ai-input-c263b5b56d.md), [`routine:preparation.assertion_source(uuid,uuid,boolean)`](routine-preparation-assertion-source-d46a87c09e.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md)
- Mentions (inferred) · [`table:ai.requests`](table-ai-requests.md)
- Reads (inferred) · [`table:ai.jobs`](table-ai-jobs.md), [`table:ai.requests`](table-ai-requests.md), [`table:ai.settings`](table-ai-settings.md)
- Writes (inferred) · [`table:ai.events`](table-ai-events.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:ai.requests`](table-ai-requests.md)
