# api.address_begin(date,jsonb,jsonb,bigint,bigint,text,text,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Verify ANNCSU receipts and reserve or reuse a build.

**routine** · installed, consumer migration planned · `005_references`

`(publication date, street_source jsonb, access_source jsonb, street_count bigint, access_count bigint, mapping text DEFAULT 'legacy/1'::text, normalization text DEFAULT 'source/0'::text, outputs jsonb DEFAULT '{}'::jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Caller contract

Connect through `egi_reference_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

One `READ COMMITTED` transaction covers the build, street and civic batches and activation.

Use exact hashes, release date and counts. Keep this handle through all batches and activation. A partial build cannot commit.

### Example

```sql
SELECT * FROM api.address_begin('2026-12-01',:street_receipt,:civic_receipt,4,9);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/catalogue-fixture.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:geo.address_builds`](table-geo-address-builds.md)
- Write · [`table:geo.address_builds`](table-geo-address-builds.md)

## Connections

- Calls (inferred) · [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md), [`routine:geo.begin_build(date,jsonb,jsonb,bigint,bigint,text,text,jsonb)`](routine-geo-begin-build-6ef7af4c14.md)
