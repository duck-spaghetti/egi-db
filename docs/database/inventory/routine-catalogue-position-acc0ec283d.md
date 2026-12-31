# catalogue."position"(jsonb,uuid,uuid,uuid,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/readers.md) · [Index](inventory-catalogue.md)

Resolve the approved current or frozen point for a visible address at an exact site.

**routine** · internal · `012_readers`

`(ctx jsonb, lid uuid, bid uuid, bver uuid, loc uuid, addr uuid) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.hidden(uuid,text,uuid)`](routine-access-hidden-c06bf960ff.md)
- Reads (inferred) · [`table:catalogue.adoption_members`](table-catalogue-adoption-members.md), [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.release_positions`](table-catalogue-release-positions.md), [`table:geo.observations`](table-geo-observations.md), [`table:geo.position_jobs`](table-geo-position-jobs.md), [`table:geo.reviews`](table-geo-reviews.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.members`](table-preparation-members.md)
