# api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Save a private submission against an exact target or create a draft in Segnalazioni.

**routine** · planned · `010_moderation`

`(p_scope uuid, p_request uuid, p_kind text, p_entries jsonb, p_version uuid DEFAULT NULL::uuid, p_binding uuid DEFAULT NULL::uuid, p_lon double precision DEFAULT NULL::double precision, p_lat double precision DEFAULT NULL::double precision, p_private jsonb DEFAULT '{}'::jsonb) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_intake EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:access.hidden(uuid,text,uuid)`](routine-access-hidden-c06bf960ff.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.visible(uuid,uuid)`](routine-catalogue-visible-b68977b35b.md), [`routine:geo.point(double precision,double precision)`](routine-geo-point-6920b1f57e.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
- Mentions (inferred) · [`table:catalogue.reports`](table-catalogue-reports.md)
- Reads (inferred) · [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:cards.service_revisions`](table-cards-service-revisions.md), [`table:catalogue.active_targets`](table-catalogue-active-targets.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.intake_settings`](table-catalogue-intake-settings.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.reports`](table-catalogue-reports.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.preparations`](table-preparation-preparations.md)
- Writes (inferred) · [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.reports`](table-catalogue-reports.md), [`table:catalogue.submissions`](table-catalogue-submissions.md)
