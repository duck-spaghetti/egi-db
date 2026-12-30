# taxonomy.term_revisions

[Home](../../README.md) · [Domain](../../domains/taxonomy.md) · [Contract](../../contracts/references.md) · [Index](inventory-taxonomy.md)

One term definition and effective interval in a release.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep adopted vocabulary versions and referenced assignments.

Review source mappings privately. Expose eligible labels through selected releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `release_id` | `uuid` | no |  | Immutable vocabulary edition. |
| `axis_id` | `uuid` | no |  | Exact classification dimension within a vocabulary. |
| `term_id` | `uuid` | no |  | Stable term identifier within an axis. |
| `label` | `text` | no |  | Human-readable label as supplied. |
| `label_content_id` | `uuid` | yes |  | Exact original term label. Null for a bundle without a declared source language. |
| `definition` | `text` | yes |  | Optional definition of the term in this edition. |
| `valid_from` | `date` | yes |  | Inclusive first effective date. Null for an open start. |
| `valid_to` | `date` | yes |  | Exclusive upper date. Null for an open end. |

## Keys and rules

- `term_revisions_axis_id_term_id_fkey` · `FOREIGN KEY (axis_id, term_id) REFERENCES taxonomy.terms(axis_id, term_id)`
  - 0..many children to 1 parent · [`table:taxonomy.terms`](table-taxonomy-terms.md)
- `term_revisions_check` · `CHECK (((valid_to IS NULL) OR (valid_from IS NULL) OR (valid_from < valid_to)))`
- `term_revisions_label_check` · `CHECK (access.has_text(label))`
- `term_revisions_label_content_id_fkey` · `FOREIGN KEY (label_content_id) REFERENCES i18n.content_units(content_id)`
  - 0..many children to 0..1 parent · [`table:i18n.content_units`](table-i18n-content-units.md)
- `term_revisions_pkey` · `PRIMARY KEY (release_id, axis_id, term_id)`
- `term_revisions_release_id_axis_id_fkey` · `FOREIGN KEY (release_id, axis_id) REFERENCES taxonomy.release_axes(release_id, axis_id)`
  - 0..many children to 1 parent · [`table:taxonomy.release_axes`](table-taxonomy-release-axes.md)
- `term_revisions_pkey` · `CREATE UNIQUE INDEX term_revisions_pkey ON taxonomy.term_revisions USING btree (release_id, axis_id, term_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON taxonomy.term_revisions FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_settings(uuid,bigint,text[],jsonb,uuid[],text)`](routine-api-catalogue-settings-717dbf8f9b.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.reinstate_listing(uuid,uuid,text)`](routine-api-reinstate-listing-2959fe6530.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.vocabulary_terms(uuid,uuid,text,date,integer,integer)`](routine-api-vocabulary-terms-7f1d98451b.md), [`routine:api.withdraw_listing(uuid,uuid,uuid,text)`](routine-api-withdraw-listing-a4955ce5e8.md)
- Write · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)

## Connections

- Target of reads (inferred) · [`routine:api.vocabulary_terms(uuid,uuid,text,date,integer,integer)`](routine-api-vocabulary-terms-7f1d98451b.md), [`routine:catalogue.refresh_requests(uuid)`](routine-catalogue-refresh-requests-3e1608131c.md), [`routine:catalogue.taxonomy(jsonb,uuid)`](routine-catalogue-taxonomy-e81e7a8d28.md)
- Target of references (catalogue) · [`constraint:taxonomy.assignments.assignments_release_id_axis_id_term_id_fkey`](table-taxonomy-assignments.md), [`constraint:taxonomy.broader_links.broader_links_release_id_axis_id_parent_id_fkey`](table-taxonomy-broader-links.md), [`constraint:taxonomy.broader_links.broader_links_release_id_axis_id_term_id_fkey`](table-taxonomy-broader-links.md), [`constraint:taxonomy.source_mappings.source_mappings_release_id_axis_id_term_id_fkey`](table-taxonomy-source-mappings.md)
- Target of writes (inferred) · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)
