# api.release_review(uuid,uuid,boolean,text,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/publication.md) · [Index](inventory-api.md)

Approve or refuse one candidate against the previous decision.

**routine** · planned · `011_publication`

`(p_catalogue uuid, p_release uuid, p_approved boolean, p_reason text, p_expected uuid DEFAULT NULL::uuid) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:catalogue.assert_releasable(catalogue.releases,uuid)`](routine-catalogue-assert-releasable-52dbd4fb25.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md)
- Mentions (inferred) · [`table:catalogue.releases`](table-catalogue-releases.md)
- Reads (inferred) · [`table:catalogue.activations`](table-catalogue-activations.md), [`table:catalogue.release_approvals`](table-catalogue-release-approvals.md), [`table:catalogue.releases`](table-catalogue-releases.md)
- Writes (inferred) · [`table:catalogue.release_approvals`](table-catalogue-release-approvals.md)
