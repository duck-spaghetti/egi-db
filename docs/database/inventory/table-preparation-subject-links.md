# preparation.subject_links

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Attributed source link, separation or removal of a link between two service items.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep frozen members and their evidence while referenced. Recovery creates new work.

Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `link_id` | `uuid` | no | gen_random_uuid() | Identity of this source-pair decision. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `left_item` | `uuid` | no |  | First item in UUID order. |
| `right_item` | `uuid` | no |  | Second item in UUID order. |
| `relation` | `text` | no |  | Current assertion on the pair, independent of catalogue reconciliation. |
| `revision` | `bigint` | no |  | Monotone workspace revision guarding confirmation. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `subject_links_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `subject_links_check` · `CHECK ((left_item < right_item))`
- `subject_links_pkey` · `PRIMARY KEY (link_id)`
- `subject_links_preparation_id_left_item_fkey` · `FOREIGN KEY (preparation_id, left_item) REFERENCES preparation.items(preparation_id, item_id)`
  - 0..many children to 1 parent · [`table:preparation.items`](table-preparation-items.md)
- `subject_links_preparation_id_left_item_right_item_revision_key` · `UNIQUE (preparation_id, left_item, right_item, revision)`
- `subject_links_preparation_id_right_item_fkey` · `FOREIGN KEY (preparation_id, right_item) REFERENCES preparation.items(preparation_id, item_id)`
  - 0..many children to 1 parent · [`table:preparation.items`](table-preparation-items.md)
- `subject_links_reason_check` · `CHECK (access.has_text(reason))`
- `subject_links_relation_check` · `CHECK ((relation = ANY (ARRAY['same'::text, 'distinct'::text, 'unlinked'::text])))`
- `subject_links_pkey` · `CREATE UNIQUE INDEX subject_links_pkey ON preparation.subject_links USING btree (link_id)`
- `subject_links_preparation_id_left_item_right_item_revision_key` · `CREATE UNIQUE INDEX subject_links_preparation_id_left_item_right_item_revision_key ON preparation.subject_links USING btree (preparation_id, left_item, right_item, revision)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON preparation.subject_links FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.preparation_relations(uuid)`](routine-api-preparation-relations-c6122ffb3c.md)
- Write · [`routine:api.preparation_relate(uuid,uuid,uuid,text,bigint,text)`](routine-api-preparation-relate-48ec87c0e7.md)

## Connections

- Target of reads (inferred) · [`routine:api.preparation_relations(uuid)`](routine-api-preparation-relations-c6122ffb3c.md), [`routine:catalogue.compare(uuid,jsonb)`](routine-catalogue-compare-01ee8a08ae.md)
- Target of writes (inferred) · [`routine:api.preparation_relate(uuid,uuid,uuid,text,bigint,text)`](routine-api-preparation-relate-48ec87c0e7.md)
