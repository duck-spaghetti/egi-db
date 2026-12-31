# api.vocabulary_terms(uuid,uuid,text,date,integer,integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Find effective concepts and their broader terms in a single release.

**routine** · installed, consumer migration planned · `005_references`

`(p_release uuid, p_axis uuid, p_search text DEFAULT ''::text, p_date date DEFAULT CURRENT_DATE, p_limit integer DEFAULT 50, p_offset integer DEFAULT 0) → TABLE(term_id uuid, code text, label text, definition text, broader uuid[], valid_from date, valid_to date)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE · egi_reference_writer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_importer` or `egi_reference_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Read terms and hierarchy from one release. An empty search result does not imply a failed vocabulary load.

### Example

```sql
SELECT * FROM api.vocabulary_terms(:release,:axis,'past');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/05-references.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:taxonomy.broader_links`](table-taxonomy-broader-links.md), [`table:taxonomy.term_revisions`](table-taxonomy-term-revisions.md), [`table:taxonomy.terms`](table-taxonomy-terms.md)

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md)
- Reads (inferred) · [`table:taxonomy.broader_links`](table-taxonomy-broader-links.md), [`table:taxonomy.term_revisions`](table-taxonomy-term-revisions.md), [`table:taxonomy.terms`](table-taxonomy-terms.md)
