# i18n.translation_reviews

[Home](../../README.md) · [Domain](../../domains/i18n.md) · [Contract](../../contracts/references.md) · [Index](inventory-i18n.md)

One accountable review per translation proposal.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Retain the original text. Obsolete translations cannot silently replace a new source.

A candidate text remains private until reviewed, published and selected for the destination.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `review_id` | `uuid` | no | gen_random_uuid() | Decision identifier binding a review to an exact candidate. |
| `translation_id` | `uuid` | no |  | Exact proposed wording in the target language. |
| `approved` | `boolean` | no |  | Whether the candidate passed this review. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `translation_reviews_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `translation_reviews_pkey` · `PRIMARY KEY (review_id)`
- `translation_reviews_reason_check` · `CHECK (access.has_text(reason))`
- `translation_reviews_review_id_translation_id_key` · `UNIQUE (review_id, translation_id)`
- `translation_reviews_translation_id_fkey` · `FOREIGN KEY (translation_id) REFERENCES i18n.translations(translation_id)`
  - 0..1 children to 1 parent · [`table:i18n.translations`](table-i18n-translations.md)
- `translation_reviews_translation_id_key` · `UNIQUE (translation_id)`
- `translation_reviews_pkey` · `CREATE UNIQUE INDEX translation_reviews_pkey ON i18n.translation_reviews USING btree (review_id)`
- `translation_reviews_review_id_translation_id_key` · `CREATE UNIQUE INDEX translation_reviews_review_id_translation_id_key ON i18n.translation_reviews USING btree (review_id, translation_id)`
- `translation_reviews_translation_id_key` · `CREATE UNIQUE INDEX translation_reviews_translation_id_key ON i18n.translation_reviews USING btree (translation_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON i18n.translation_reviews FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.translation_publish(uuid,uuid,uuid,uuid)`](routine-api-translation-publish-27420a46c9.md), [`routine:api.translation_worklist(uuid,text,integer,integer)`](routine-api-translation-worklist-7582d229b7.md)
- Write · [`routine:api.translation_review(uuid,uuid,boolean,text)`](routine-api-translation-review-e5cb9bb2ca.md)

## Connections

- Target of reads (inferred) · [`routine:api.translation_publish(uuid,uuid,uuid,uuid)`](routine-api-translation-publish-27420a46c9.md), [`routine:api.translation_worklist(uuid,text,integer,integer)`](routine-api-translation-worklist-7582d229b7.md)
- Target of references (catalogue) · [`constraint:i18n.translation_publications.translation_publications_review_id_translation_id_fkey`](table-i18n-translation-publications.md)
- Target of writes (inferred) · [`routine:api.translation_review(uuid,uuid,boolean,text)`](routine-api-translation-review-e5cb9bb2ca.md)
