# api.register_language(text,text,text,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Register a language name and writing direction without replacing an earlier definition.

**routine** · installed, consumer migration planned · `005_references`

`(p_code text, p_native text, p_english text, p_direction text) → text`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_reference_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Use the canonical code and writing direction. Keep descriptors consistent across loads. Re-read before correcting a conflict.

### Example

```sql
SELECT * FROM api.register_language('it','Italiano','Italian','ltr');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/10-moderation.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:i18n.languages`](table-i18n-languages.md)
- Write · [`table:i18n.languages`](table-i18n-languages.md)

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md)
- Reads (inferred) · [`table:i18n.languages`](table-i18n-languages.md)
- Writes (inferred) · [`table:i18n.languages`](table-i18n-languages.md)
