# api.translation_worklist(uuid,text,integer,integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Inspect current original fields, proposals and fallback by catalogue and language.

**routine** · installed, consumer migration planned · `005_references`

`(p_catalogue uuid, p_language text, p_limit integer DEFAULT 100, p_offset integer DEFAULT 0) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_reference_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Page outstanding work for the selected destination language. Refresh after source edits, review or publication.

### Example

```sql
SELECT * FROM api.translation_worklist(:catalogue,'ar',50,0);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/05-translations.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:i18n.content_units`](table-i18n-content-units.md), [`table:i18n.languages`](table-i18n-languages.md), [`table:i18n.translation_heads`](table-i18n-translation-heads.md), [`table:i18n.translation_publications`](table-i18n-translation-publications.md), [`table:i18n.translation_reviews`](table-i18n-translation-reviews.md), [`table:i18n.translation_update_requests`](table-i18n-translation-update-requests.md), [`table:i18n.translations`](table-i18n-translations.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:i18n.resolve(uuid,uuid,text,uuid)`](routine-i18n-resolve-0544ae124f.md)
- Reads (inferred) · [`table:i18n.content_units`](table-i18n-content-units.md), [`table:i18n.languages`](table-i18n-languages.md), [`table:i18n.translation_heads`](table-i18n-translation-heads.md), [`table:i18n.translation_reviews`](table-i18n-translation-reviews.md), [`table:i18n.translation_update_requests`](table-i18n-translation-update-requests.md), [`table:i18n.translations`](table-i18n-translations.md)
