# api.translation_propose(uuid,uuid,text,text,text,text,text,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Record a human or AI wording for the currently selected original.

**routine** · installed, consumer migration planned · `005_references`

`(p_catalogue uuid, p_content uuid, p_language text, p_text text, p_origin text, p_model text, p_reason text, p_previous uuid DEFAULT NULL::uuid) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_reference_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Use ai_verified with verify rights, the same model and an exact AI predecessor. A mismatch fails with 22023. This records a candidate only. Re-read the worklist before retrying.

### Example

```sql
SELECT * FROM api.translation_propose(:catalogue,:unit,'ar','اسم','ai','fixture','Reviewed input');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/05-translations.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:i18n.content_units`](table-i18n-content-units.md), [`table:i18n.translation_update_requests`](table-i18n-translation-update-requests.md), [`table:i18n.translations`](table-i18n-translations.md)
- Write · [`table:i18n.translations`](table-i18n-translations.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:i18n.require_target(uuid,uuid)`](routine-i18n-require-target-453b73cc41.md)
- Reads (inferred) · [`table:i18n.content_units`](table-i18n-content-units.md), [`table:i18n.translations`](table-i18n-translations.md)
- Writes (inferred) · [`table:i18n.translations`](table-i18n-translations.md)
