# api.evidence_read(uuid,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Resolve authorized private storage for the original or an exact extraction.

**routine** · installed, consumer migration planned · `004_sources`

`(p_source uuid, p_acquisition uuid, p_extraction uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_evidence_writer EXECUTE · egi_importer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_evidence_writer` or `egi_importer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Returns a private storage descriptor. Use the exact extraction ID for a derivative. Suppressed evidence fails with 42501 even for a former reader.

### Example

```sql
SELECT * FROM api.evidence_read(:source,:acquisition);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/04-sources.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.contents`](table-sources-contents.md), [`table:sources.extractions`](table-sources-extractions.md), [`table:sources.storage_locations`](table-sources-storage-locations.md), [`table:sources.suppressions`](table-sources-suppressions.md)

## Connections

- Calls (inferred) · [`routine:sources.assert_evidence(uuid,uuid,boolean)`](routine-sources-assert-evidence-51b3cf9477.md), [`routine:sources.describe_object(uuid,uuid)`](routine-sources-describe-object-f4d5269cad.md)
