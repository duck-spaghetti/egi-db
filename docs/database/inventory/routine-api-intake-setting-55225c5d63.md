# api.intake_setting(uuid,boolean,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Inspect or explicitly change whether visitors can submit reports to a catalogue.

**routine** · planned · `010_moderation`

`(p_catalogue uuid, p_enabled boolean DEFAULT NULL::boolean, p_reason text DEFAULT NULL::text) → boolean`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_intake EXECUTE

## Connections

- Calls (inferred) · [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.invalidate(uuid,boolean)`](routine-catalogue-invalidate-e61877c9b3.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md)
- Reads (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.intake_settings`](table-catalogue-intake-settings.md)
- Writes (inferred) · [`table:catalogue.intake_settings`](table-catalogue-intake-settings.md)
