# cards.service_at_location

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Versioned site relationship and override keys. No primary site is implied.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `binding_id` | `uuid` | no |  | Service-to-location binding key. Null on a common service fact. |
| `binding_version` | `uuid` | no |  | Exact binding and overrides, preserved across unrelated service edits. |
| `ordinal` | `integer` | no |  | One-based position in the ordered collection. |
| `location_revision` | `uuid` | no |  | Pinned location revision supplying the site. |
| `label` | `text` | yes |  | Human-readable label as supplied. |
| `specific` | `jsonb` | no |  | Explicit site replacements. Empty arrays clear and missing keys inherit. |

## Keys and rules

- `service_at_location_location_revision_fkey` · `FOREIGN KEY (location_revision) REFERENCES cards.location_revisions(revision_id)`
  - 0..many children to 1 parent · [`table:cards.location_revisions`](table-cards-location-revisions.md)
- `service_at_location_ordinal_check` · `CHECK (((ordinal >= 1) AND (ordinal <= 200)))`
- `service_at_location_pkey` · `PRIMARY KEY (revision_id, binding_id)`
- `service_at_location_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES cards.service_revisions(revision_id)`
  - 0..many children to 1 parent · [`table:cards.service_revisions`](table-cards-service-revisions.md)
- `service_at_location_revision_id_ordinal_key` · `UNIQUE (revision_id, ordinal)`
- `service_at_location_specific_check` · `CHECK (((jsonb_typeof(specific) = 'object'::text) AND (octet_length((specific)::text) <= 131072)))`
- `location_consumers` · `CREATE INDEX location_consumers ON cards.service_at_location USING btree (location_revision, revision_id)`
- `service_at_location_pkey` · `CREATE UNIQUE INDEX service_at_location_pkey ON cards.service_at_location USING btree (revision_id, binding_id)`
- `service_at_location_revision_id_ordinal_key` · `CREATE UNIQUE INDEX service_at_location_revision_id_ordinal_key ON cards.service_at_location USING btree (revision_id, ordinal)`

## Connections

- Target of reads (catalogue) · [`view:catalogue.shared_entities`](view-catalogue-shared-entities.md)
- Target of reads (inferred) · [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.position_impacts(uuid,uuid)`](routine-api-position-impacts-962975381f.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:cards.closure(uuid)`](routine-cards-closure-b1d343c260.md), [`routine:cards.eligible(uuid)`](routine-cards-eligible-3fa6831200.md), [`routine:cards.save_locations(uuid,uuid,uuid,text,uuid,jsonb)`](routine-cards-save-locations-b5381f87d9.md), [`routine:cards.schedule_set(uuid,uuid,text,uuid)`](routine-cards-schedule-set-9102281b0a.md), [`routine:catalogue.assert_releasable(catalogue.releases,uuid)`](routine-catalogue-assert-releasable-52dbd4fb25.md), [`routine:catalogue.compare(uuid,jsonb)`](routine-catalogue-compare-01ee8a08ae.md), [`routine:catalogue.matching(jsonb,uuid,uuid,uuid,jsonb)`](routine-catalogue-matching-bacb72be6f.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md), [`routine:catalogue.places(jsonb,uuid,uuid,boolean)`](routine-catalogue-places-f78287aa35.md), [`routine:geo.current_target(text,uuid,uuid,uuid,uuid,uuid,boolean)`](routine-geo-current-target-7f48b1b633.md), [`routine:hsds.graph(jsonb)`](routine-hsds-graph-f640ecc1dd.md)
- Target of references (catalogue) · [`constraint:cards.components.components_revision_id_binding_id_fkey`](table-cards-components.md)
- Target of writes (inferred) · [`routine:cards.save_locations(uuid,uuid,uuid,text,uuid,jsonb)`](routine-cards-save-locations-b5381f87d9.md)
