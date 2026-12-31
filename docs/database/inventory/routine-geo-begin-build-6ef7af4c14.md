# geo.begin_build(date,jsonb,jsonb,bigint,bigint,text,text,jsonb)

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Validate input receipts and reserve one bounded staging build for this transaction.

**routine** · internal · `005_references`

`(publication date, street_source jsonb, access_source jsonb, street_count bigint, access_count bigint, mapping text DEFAULT 'legacy/1'::text, normalization text DEFAULT 'source/0'::text, outputs jsonb DEFAULT '{}'::jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:geo.build_key(date,text,text,text,text)`](routine-geo-build-key-1e73cd3177.md), [`routine:geo.check_receipt(jsonb,date)`](routine-geo-check-receipt-6a7817c4f4.md)
- Mentions (inferred) · [`table:geo.address_builds`](table-geo-address-builds.md)
- Reads (inferred) · [`table:geo.address_builds`](table-geo-address-builds.md)
- Target of calls (inferred) · [`routine:api.address_begin(date,jsonb,jsonb,bigint,bigint,text,text,jsonb)`](routine-api-address-begin-3eb39ddbc4.md)
- Writes (inferred) · [`table:geo.address_builds`](table-geo-address-builds.md)
