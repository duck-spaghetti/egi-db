# preparation."freeze"(uuid,uuid,text,uuid[])

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Capture an ordered selection of exact item versions as a reusable preparation version.

**routine** · internal · `007_preparation`

`(pid uuid, who uuid, note text, pins uuid[] DEFAULT NULL::uuid[]) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md)
- Reads (inferred) · [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.preparations`](table-preparation-preparations.md)
- Writes (inferred) · [`table:preparation.members`](table-preparation-members.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.versions`](table-preparation-versions.md)
