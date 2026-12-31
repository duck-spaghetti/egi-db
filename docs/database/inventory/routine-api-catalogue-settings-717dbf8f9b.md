# api.catalogue_settings(uuid,bigint,text[],jsonb,uuid[],text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-api.md)

Replace the pinned language, vocabulary and territory choices against a working revision.

**routine** · installed, consumer migration planned · `009_catalogue`

`(p_catalogue uuid, p_expected bigint, p_languages text[], p_axes jsonb, p_territories uuid[], p_reason text) → bigint`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Submit the complete selection with its expected revision. Review competing updates. Older releases keep their vocabulary and language pins.

### Example

```sql
SELECT * FROM api.catalogue_settings(:catalogue,:revision,'{it,en}','[]',ARRAY[:territory]::uuid[],'Choose scope');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/09-catalogue.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.taxonomy_adoptions`](table-catalogue-taxonomy-adoptions.md), [`table:geo.territories`](table-geo-territories.md), [`table:i18n.revision_content_links`](table-i18n-revision-content-links.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md), [`table:taxonomy.term_revisions`](table-taxonomy-term-revisions.md), [`view:catalogue.shared_entities`](view-catalogue-shared-entities.md)
- Write · [`table:access.events`](table-access-events.md), [`table:access.grants`](table-access-grants.md), [`table:access.scopes`](table-access-scopes.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.configurations`](table-catalogue-configurations.md), [`table:catalogue.events`](table-catalogue-events.md), [`table:catalogue.language_priorities`](table-catalogue-language-priorities.md), [`table:catalogue.public_changes`](table-catalogue-public-changes.md), [`table:catalogue.taxonomy_adoptions`](table-catalogue-taxonomy-adoptions.md), [`table:catalogue.territories`](table-catalogue-territories.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:i18n.translation_update_requests`](table-i18n-translation-update-requests.md), [`table:sources.registry`](table-sources-registry.md), [`table:sources.registry_events`](table-sources-registry-events.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:cards.elements(jsonb,integer)`](routine-cards-elements-7875d88ecd.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.coverage(uuid,uuid,uuid[])`](routine-catalogue-coverage-486cb13057.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md), [`routine:catalogue.refresh_requests(uuid)`](routine-catalogue-refresh-requests-3e1608131c.md)
- Reads (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.taxonomy_adoptions`](table-catalogue-taxonomy-adoptions.md)
- Writes (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.configurations`](table-catalogue-configurations.md), [`table:catalogue.language_priorities`](table-catalogue-language-priorities.md), [`table:catalogue.taxonomy_adoptions`](table-catalogue-taxonomy-adoptions.md)
