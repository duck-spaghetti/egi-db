# preparation.items

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Stable item and its working head. An item can precede a typed description.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep frozen members and their evidence while referenced. Recovery creates new work.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `item_id` | `uuid` | no | gen_random_uuid() | Stable item within its preparation. May be absent for a whole-resource request. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `item_key` | `text` | no |  | Stable record key in this workspace. Preserve case and leading zeroes. |
| `kind` | `text` | no |  | Discriminator constrained to the supported kinds in this domain. |
| `head` | `uuid` | no |  | Currently selected immutable revision. |
| `source_id` | `uuid` | yes |  | Registered origin of the material. |
| `manual` | `boolean` | no |  | True after a human or recovery change. A reload cannot replace it automatically. |

## Keys and rules

- `item_head` · `FOREIGN KEY (preparation_id, item_id, head) REFERENCES preparation.item_versions(preparation_id, item_id, item_version) DEFERRABLE INITIALLY DEFERRED`
  - 0..1 children to 1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `items_item_key_check` · `CHECK ((access.has_text(item_key) AND (length(item_key) <= 500)))`
- `items_kind_check` · `CHECK ((kind = ANY (ARRAY['organization'::text, 'location'::text, 'service'::text, 'record'::text])))`
- `items_pkey` · `PRIMARY KEY (item_id)`
- `items_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES preparation.preparations(preparation_id)`
  - 0..many children to 1 parent · [`table:preparation.preparations`](table-preparation-preparations.md)
- `items_preparation_id_item_id_key` · `UNIQUE (preparation_id, item_id)`
- `items_preparation_id_item_key_key` · `UNIQUE (preparation_id, item_key)`
- `items_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)`
  - 0..many children to 0..1 parent · [`table:sources.registry`](table-sources-registry.md)
- `items_pkey` · `CREATE UNIQUE INDEX items_pkey ON preparation.items USING btree (item_id)`
- `items_preparation_id_item_id_key` · `CREATE UNIQUE INDEX items_preparation_id_item_id_key ON preparation.items USING btree (preparation_id, item_id)`
- `items_preparation_id_item_key_key` · `CREATE UNIQUE INDEX items_preparation_id_item_key_key ON preparation.items USING btree (preparation_id, item_key)`

## Connections

- Target of mentions (inferred) · [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
- Target of reads (inferred) · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid)`](routine-api-adoption-resolve-5ddf10c61d.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.contributions(uuid,uuid,uuid,integer,integer)`](routine-api-contributions-d596488500.md), [`routine:api.preparation_read(uuid,uuid,integer,integer)`](routine-api-preparation-read-a4d542bdbc.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_recovery_preview(uuid,uuid,uuid,text[])`](routine-api-preparation-recovery-preview-d8ad69ca05.md), [`routine:api.preparation_relate(uuid,uuid,uuid,text,bigint,text)`](routine-api-preparation-relate-48ec87c0e7.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.sync_stage(uuid,uuid,jsonb)`](routine-api-sync-stage-9beab0fda4.md), [`routine:api.withdrawal_status(uuid,uuid,text[])`](routine-api-withdrawal-status-af1901b63f.md), [`routine:catalogue."position"(jsonb,uuid,uuid,uuid,uuid,uuid)`](routine-catalogue-position-acc0ec283d.md), [`routine:catalogue.attribution(jsonb,uuid)`](routine-catalogue-attribution-7deb47a5ae.md), [`routine:catalogue.check_machine(catalogue.adoptions,uuid,text)`](routine-catalogue-check-machine-cee818641b.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md), [`routine:catalogue.signal_gap()`](routine-catalogue-signal-gap-af1d18cdfd.md), [`routine:geo.current_target(text,uuid,uuid,uuid,uuid,uuid,boolean)`](routine-geo-current-target-7f48b1b633.md), [`routine:preparation."freeze"(uuid,uuid,text,uuid[])`](routine-preparation-freeze-5dc6572950.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
- Target of references (catalogue) · [`constraint:catalogue.exclusions.exclusions_item_id_fkey`](table-catalogue-exclusions.md), [`constraint:catalogue.listings.listings_anchor_fkey`](table-catalogue-listings.md), [`constraint:catalogue.match_candidates.match_candidates_left_item_fkey`](table-catalogue-match-candidates.md), [`constraint:catalogue.match_candidates.match_candidates_right_item_fkey`](table-catalogue-match-candidates.md), [`constraint:catalogue.offer_assignments.offer_assignments_item_id_fkey`](table-catalogue-offer-assignments.md), [`constraint:catalogue.reports.reports_item_id_fkey`](table-catalogue-reports.md), [`constraint:catalogue.resolution_members.resolution_members_item_id_fkey`](table-catalogue-resolution-members.md), [`constraint:preparation.item_versions.item_versions_preparation_id_item_id_fkey`](table-preparation-item-versions.md), [`constraint:preparation.subject_links.subject_links_preparation_id_left_item_fkey`](table-preparation-subject-links.md), [`constraint:preparation.subject_links.subject_links_preparation_id_right_item_fkey`](table-preparation-subject-links.md)
- Target of writes (inferred) · [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
