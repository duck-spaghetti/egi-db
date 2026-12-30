# api.edition_seal(uuid,uuid,uuid,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Pin verified parsed members and counts into one idempotent delivery receipt.

**routine** · installed, consumer migration planned · `007_preparation`

`(p_preparation uuid, p_source uuid, p_delivery uuid, p_manifest jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_importer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Require every declared member, acquisition and record to agree. Replay the same delivery manifest. A conflicting delivery must be reconciled.

### Example

```sql
SELECT * FROM api.edition_seal(:preparation,:source,:delivery,:manifest);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/07-preparation.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:preparation.acquisition_links`](table-preparation-acquisition-links.md), [`table:preparation.acquisition_records`](table-preparation-acquisition-records.md), [`table:preparation.edition_members`](table-preparation-edition-members.md), [`table:preparation.editions`](table-preparation-editions.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.record_versions`](table-preparation-record-versions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.contents`](table-sources-contents.md), [`table:sources.registry_fences`](table-sources-registry-fences.md), [`table:sources.suppressions`](table-sources-suppressions.md)
- Write · [`table:ai.jobs`](table-ai-jobs.md), [`table:preparation.edition_members`](table-preparation-edition-members.md), [`table:preparation.editions`](table-preparation-editions.md), [`table:preparation.history`](table-preparation-history.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:sources.registry_events`](table-sources-registry-events.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:cards.elements(jsonb,integer)`](routine-cards-elements-7875d88ecd.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.edition_receipt(uuid)`](routine-preparation-edition-receipt-a73fba3751.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md), [`routine:preparation.require_acquisition(uuid,uuid,boolean)`](routine-preparation-require-acquisition-8f0b7afef8.md)
- Mentions (inferred) · [`table:preparation.editions`](table-preparation-editions.md)
- Reads (inferred) · [`table:preparation.acquisition_records`](table-preparation-acquisition-records.md), [`table:preparation.edition_members`](table-preparation-edition-members.md), [`table:preparation.editions`](table-preparation-editions.md), [`table:preparation.record_versions`](table-preparation-record-versions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.contents`](table-sources-contents.md)
- Writes (inferred) · [`table:preparation.edition_members`](table-preparation-edition-members.md), [`table:preparation.editions`](table-preparation-editions.md)
