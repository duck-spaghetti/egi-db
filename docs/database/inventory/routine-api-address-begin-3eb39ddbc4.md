# api.address_begin(date,jsonb,jsonb,bigint,bigint,text,text,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Verify ANNCSU receipts and reserve or reuse a build.

**routine** · planned · `005_references`

`(publication date, street_source jsonb, access_source jsonb, street_count bigint, access_count bigint, mapping text DEFAULT 'legacy/1'::text, normalization text DEFAULT 'source/0'::text, outputs jsonb DEFAULT '{}'::jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md), [`routine:geo.begin_build(date,jsonb,jsonb,bigint,bigint,text,text,jsonb)`](routine-geo-begin-build-6ef7af4c14.md)
