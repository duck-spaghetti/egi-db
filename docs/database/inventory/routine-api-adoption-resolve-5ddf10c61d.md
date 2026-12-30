# api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-api.md)

Record an exact moderator decision and return the next comparison token.

**routine** · planned · `009_catalogue`

`(p_catalogue uuid, p_adoption uuid, p_token uuid, p_action text, p_items uuid[], p_document jsonb, p_choices jsonb, p_reason text, p_target uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.corrected(uuid,uuid,uuid,jsonb,jsonb,uuid[],text)`](routine-catalogue-corrected-fec44733b7.md), [`routine:catalogue.input_access(uuid,uuid,boolean)`](routine-catalogue-input-access-921899d9c9.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md), [`routine:catalogue.pending(uuid,uuid,uuid,uuid,boolean)`](routine-catalogue-pending-2d9ce4e06e.md), [`routine:catalogue.proposed(uuid)`](routine-catalogue-proposed-039e4d4933.md), [`routine:catalogue.stage_result(catalogue.adoptions)`](routine-catalogue-stage-result-b4619e3647.md)
- Mentions (inferred) · [`table:catalogue.adoptions`](table-catalogue-adoptions.md)
- Reads (inferred) · [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.match_candidates`](table-catalogue-match-candidates.md), [`table:catalogue.offer_assignments`](table-catalogue-offer-assignments.md), [`table:catalogue.resolution_decisions`](table-catalogue-resolution-decisions.md), [`table:catalogue.resolution_members`](table-catalogue-resolution-members.md), [`table:preparation.items`](table-preparation-items.md)
- Writes (inferred) · [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.match_candidates`](table-catalogue-match-candidates.md), [`table:catalogue.resolution_decisions`](table-catalogue-resolution-decisions.md), [`table:catalogue.resolution_members`](table-catalogue-resolution-members.md)
