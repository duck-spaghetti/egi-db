# api.translation_publish(uuid,uuid,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Advance the approved translation pointer after review and a version check.

**routine** · installed, consumer migration planned · `005_references`

`(p_catalogue uuid, p_translation uuid, p_review uuid, p_expected uuid) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_reference_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Requires a positive review and the expected publication head. Refresh after a conflicting publication. An active release stays pinned.

### Example

```sql
SELECT * FROM api.translation_publish(:catalogue,:translation,:review,:previous);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/05-translations.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:i18n.translation_heads`](table-i18n-translation-heads.md), [`table:i18n.translation_publications`](table-i18n-translation-publications.md), [`table:i18n.translation_reviews`](table-i18n-translation-reviews.md), [`table:i18n.translation_update_requests`](table-i18n-translation-update-requests.md), [`table:i18n.translations`](table-i18n-translations.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md)
- Write · [`table:access.events`](table-access-events.md), [`table:access.grants`](table-access-grants.md), [`table:access.scopes`](table-access-scopes.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.events`](table-catalogue-events.md), [`table:catalogue.public_changes`](table-catalogue-public-changes.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:i18n.translation_heads`](table-i18n-translation-heads.md), [`table:i18n.translation_publications`](table-i18n-translation-publications.md), [`table:sources.registry`](table-sources-registry.md), [`table:sources.registry_events`](table-sources-registry-events.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:i18n.require_target(uuid,uuid)`](routine-i18n-require-target-453b73cc41.md)
- Mentions (inferred) · [`table:i18n.translations`](table-i18n-translations.md)
- Reads (inferred) · [`table:i18n.translation_heads`](table-i18n-translation-heads.md), [`table:i18n.translation_reviews`](table-i18n-translation-reviews.md), [`table:i18n.translations`](table-i18n-translations.md)
- Writes (inferred) · [`table:i18n.translation_heads`](table-i18n-translation-heads.md), [`table:i18n.translation_publications`](table-i18n-translation-publications.md)
