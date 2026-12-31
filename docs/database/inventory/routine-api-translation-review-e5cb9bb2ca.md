# api.translation_review(uuid,uuid,boolean,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Approve or refuse one exact candidate with attribution.

**routine** · installed, consumer migration planned · `005_references`

`(p_catalogue uuid, p_translation uuid, p_approved boolean, p_reason text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_reference_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Review the exact candidate. Check the existing review before repeating an uncertain decision. Publication remains separate.

### Example

```sql
SELECT * FROM api.translation_review(:catalogue,:translation,true,'Checked source text');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/05-translations.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:i18n.translation_update_requests`](table-i18n-translation-update-requests.md), [`table:i18n.translations`](table-i18n-translations.md)
- Write · [`table:i18n.translation_reviews`](table-i18n-translation-reviews.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:i18n.require_target(uuid,uuid)`](routine-i18n-require-target-453b73cc41.md)
- Reads (inferred) · [`table:i18n.translations`](table-i18n-translations.md)
- Writes (inferred) · [`table:i18n.translation_reviews`](table-i18n-translation-reviews.md)
