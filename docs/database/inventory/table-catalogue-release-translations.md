# catalogue.release_translations

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

Exact published translation per selected original and target language.

**table** · internal · `011_publication`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep historical selection and decisions. Recheck current visibility on every outward read.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `release_id` | `uuid` | no |  | Immutable vocabulary edition. |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `content_id` | `uuid` | no |  | Identity of verified bytes inside a sharing domain. |
| `language` | `text` | no |  | Registered language code for the wording. |
| `publication_id` | `uuid` | no |  | Approved translation publication, independent of catalogue activation. |

## Keys and rules

- `release_translations_catalogue_id_content_id_language_publ_fkey` · `FOREIGN KEY (catalogue_id, content_id, language, publication_id) REFERENCES i18n.translation_publications(catalogue_id, content_id, language, publication_id)`
  - 0..many children to 1 parent · [`table:i18n.translation_publications`](table-i18n-translation-publications.md)
- `release_translations_catalogue_id_release_id_fkey` · `FOREIGN KEY (catalogue_id, release_id) REFERENCES catalogue.releases(catalogue_id, release_id)`
  - 0..many children to 1 parent · [`table:catalogue.releases`](table-catalogue-releases.md)
- `release_translations_pkey` · `PRIMARY KEY (release_id, content_id, language)`
- `release_translations_pkey` · `CREATE UNIQUE INDEX release_translations_pkey ON catalogue.release_translations USING btree (release_id, content_id, language)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON catalogue.release_translations FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of reads (inferred) · [`routine:catalogue.copy_release(catalogue.releases)`](routine-catalogue-copy-release-11e10d4961.md), [`routine:catalogue.wording(jsonb,uuid)`](routine-catalogue-wording-2f9b14112b.md)
- Target of writes (inferred) · [`routine:catalogue.copy_release(catalogue.releases)`](routine-catalogue-copy-release-11e10d4961.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md)
