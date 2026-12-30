# cards.addresses

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

One structured location address and optional reference match.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Immutable revisions preserve explicit clears, sites and evidence for older releases.

The complete body is private. Public output requires an authorized projection, field filtering and current restrictions.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `address_id` | `uuid` | no |  | Stable address identity inside a location. |
| `ordinal` | `integer` | no |  | One-based position in the ordered collection. |
| `address_type` | `text` | no |  | Physical, postal or virtual address classification. |
| `line1` | `text` | no |  | First structured street line. |
| `line2` | `text` | yes |  | Optional further address detail. |
| `city` | `text` | yes |  | Municipality or locality as supplied. |
| `province` | `text` | yes |  | Optional administrative subdivision. |
| `postal_code` | `text` | yes |  | Original postal code including leading zeroes. |
| `country` | `text` | yes |  | Two-letter uppercase country code when supplied. |
| `original` | `text` | yes |  | Private source spelling independent of standardized fields. |
| `snapshot_id` | `uuid` | yes |  | Pinned ANNCSU build identity. |
| `street_id` | `text` | yes |  | Opaque ANNCSU street identifier inside the build. |
| `access_id` | `text` | yes |  | Optional exact ANNCSU entrance belonging to the selected street. |

## Keys and rules

- `addresses_address_type_check` · `CHECK ((address_type = ANY (ARRAY['physical'::text, 'postal'::text, 'virtual'::text])))`
- `addresses_check` · `CHECK ((((snapshot_id IS NULL) = (street_id IS NULL)) AND ((snapshot_id IS NOT NULL) OR (access_id IS NULL))))`
- `addresses_country_check` · `CHECK ((country ~ '^[A-Z]{2}$'::text))`
- `addresses_line1_check` · `CHECK (access.has_text(line1))`
- `addresses_ordinal_check` · `CHECK ((ordinal > 0))`
- `addresses_pkey` · `PRIMARY KEY (revision_id, address_id)`
- `addresses_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES cards.location_revisions(revision_id)`
  - 0..many children to 1 parent · [`table:cards.location_revisions`](table-cards-location-revisions.md)
- `addresses_revision_id_ordinal_key` · `UNIQUE (revision_id, ordinal)`
- `addresses_snapshot_id_access_id_fkey` · `FOREIGN KEY (snapshot_id, access_id) REFERENCES geo.civic_numbers(snapshot_id, access_id)`
  - 0..many children to 0..1 parent · [`table:geo.civic_numbers`](table-geo-civic-numbers.md)
- `addresses_snapshot_id_street_id_fkey` · `FOREIGN KEY (snapshot_id, street_id) REFERENCES geo.streets(snapshot_id, street_id)`
  - 0..many children to 0..1 parent · [`table:geo.streets`](table-geo-streets.md)
- `addresses_pkey` · `CREATE UNIQUE INDEX addresses_pkey ON cards.addresses USING btree (revision_id, address_id)`
- `addresses_revision_id_ordinal_key` · `CREATE UNIQUE INDEX addresses_revision_id_ordinal_key ON cards.addresses USING btree (revision_id, ordinal)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.position_observe(uuid,uuid,uuid,double precision,double precision,text,text,numeric)`](routine-api-position-observe-8bedb523e8.md), [`routine:api.position_request(text,uuid,uuid,uuid,uuid,uuid,text,uuid,uuid)`](routine-api-position-request-5705967ce8.md), [`routine:api.position_review(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-position-review-d346eb7c72.md), [`routine:api.visibility_set(uuid,text,uuid,boolean,bigint,text)`](routine-api-visibility-set-2d9d6ad222.md)
- Write · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)

## Connections

- Target of reads (inferred) · [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.visibility_set(uuid,text,uuid,boolean,bigint,text)`](routine-api-visibility-set-2d9d6ad222.md), [`routine:catalogue.addresses(jsonb,uuid,uuid,uuid,uuid)`](routine-catalogue-addresses-c8fdcaf661.md), [`routine:catalogue.matching(jsonb,uuid,uuid,uuid,jsonb)`](routine-catalogue-matching-bacb72be6f.md), [`routine:geo.current_target(text,uuid,uuid,uuid,uuid,uuid,boolean)`](routine-geo-current-target-7f48b1b633.md), [`routine:hsds.graph(jsonb)`](routine-hsds-graph-f640ecc1dd.md), [`routine:hsds.project(jsonb,text,uuid,uuid,uuid,uuid)`](routine-hsds-project-16f1207555.md)
- Target of references (catalogue) · [`constraint:geo.position_jobs.position_jobs_location_revision_address_id_fkey`](table-geo-position-jobs.md)
- Target of writes (inferred) · [`routine:cards.save_addresses(uuid,jsonb)`](routine-cards-save-addresses-926b959028.md)
