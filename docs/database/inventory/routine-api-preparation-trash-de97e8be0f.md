# api.preparation_trash(uuid,bigint,boolean,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Trash or restore a managed ordinary workspace against an expected revision.

**routine** · planned · `007_preparation`

`(p_preparation uuid, p_expected bigint, p_remove boolean, p_reason text) → bigint`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md)
- Mentions (inferred) · [`table:preparation.preparations`](table-preparation-preparations.md)
- Reads (inferred) · [`table:preparation.preparations`](table-preparation-preparations.md)
- Writes (inferred) · [`table:preparation.preparations`](table-preparation-preparations.md)
