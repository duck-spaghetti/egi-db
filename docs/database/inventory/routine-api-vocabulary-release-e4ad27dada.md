# api.vocabulary_release(text,text,jsonb,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Install a complete vocabulary version or fork one earlier release.

**routine** · installed, consumer migration planned · `005_references`

`(p_code text, p_version text, p_body jsonb, p_base uuid DEFAULT NULL::uuid) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Caller contract

Connect through `egi_reference_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

A child can reuse the parent body. Cycles or incompatible mappings invalidate the version. Resolve the version before a retry.

### Example

```sql
SELECT * FROM api.vocabulary_release('needs','2',NULL,:parent_release);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/05-references.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:i18n.content_units`](table-i18n-content-units.md), [`table:i18n.languages`](table-i18n-languages.md), [`table:taxonomy.axes`](table-taxonomy-axes.md), [`table:taxonomy.broader_links`](table-taxonomy-broader-links.md), [`table:taxonomy.releases`](table-taxonomy-releases.md), [`table:taxonomy.terms`](table-taxonomy-terms.md), [`table:taxonomy.vocabularies`](table-taxonomy-vocabularies.md)
- Write · [`table:i18n.content_units`](table-i18n-content-units.md), [`table:taxonomy.axes`](table-taxonomy-axes.md), [`table:taxonomy.broader_links`](table-taxonomy-broader-links.md), [`table:taxonomy.release_axes`](table-taxonomy-release-axes.md), [`table:taxonomy.releases`](table-taxonomy-releases.md), [`table:taxonomy.source_mappings`](table-taxonomy-source-mappings.md), [`table:taxonomy.term_revisions`](table-taxonomy-term-revisions.md), [`table:taxonomy.terms`](table-taxonomy-terms.md), [`table:taxonomy.vocabularies`](table-taxonomy-vocabularies.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:i18n.unit(uuid,text,text,text)`](routine-i18n-unit-a9682aeeed.md)
- Mentions (inferred) · [`table:taxonomy.releases`](table-taxonomy-releases.md)
- Reads (inferred) · [`table:i18n.languages`](table-i18n-languages.md), [`table:taxonomy.axes`](table-taxonomy-axes.md), [`table:taxonomy.broader_links`](table-taxonomy-broader-links.md), [`table:taxonomy.releases`](table-taxonomy-releases.md), [`table:taxonomy.terms`](table-taxonomy-terms.md), [`table:taxonomy.vocabularies`](table-taxonomy-vocabularies.md)
- Writes (inferred) · [`table:taxonomy.axes`](table-taxonomy-axes.md), [`table:taxonomy.broader_links`](table-taxonomy-broader-links.md), [`table:taxonomy.release_axes`](table-taxonomy-release-axes.md), [`table:taxonomy.releases`](table-taxonomy-releases.md), [`table:taxonomy.source_mappings`](table-taxonomy-source-mappings.md), [`table:taxonomy.term_revisions`](table-taxonomy-term-revisions.md), [`table:taxonomy.terms`](table-taxonomy-terms.md), [`table:taxonomy.vocabularies`](table-taxonomy-vocabularies.md)
