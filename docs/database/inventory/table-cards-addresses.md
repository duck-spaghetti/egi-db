# cards.addresses

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

One structured location address and optional reference match.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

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

## Connections

- Target of reads (inferred) · [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.visibility_set(uuid,text,uuid,boolean,bigint,text)`](routine-api-visibility-set-2d9d6ad222.md), [`routine:catalogue.addresses(jsonb,uuid,uuid,uuid,uuid)`](routine-catalogue-addresses-c8fdcaf661.md), [`routine:catalogue.matching(jsonb,uuid,uuid,uuid,jsonb)`](routine-catalogue-matching-bacb72be6f.md), [`routine:geo.current_target(text,uuid,uuid,uuid,uuid,uuid,boolean)`](routine-geo-current-target-7f48b1b633.md), [`routine:hsds.graph(jsonb)`](routine-hsds-graph-f640ecc1dd.md), [`routine:hsds.project(jsonb,text,uuid,uuid,uuid,uuid)`](routine-hsds-project-16f1207555.md)
- Target of references (catalogue) · [`constraint:geo.position_jobs.position_jobs_location_revision_address_id_fkey`](table-geo-position-jobs.md)
- Target of writes (inferred) · [`routine:cards.save_addresses(uuid,jsonb)`](routine-cards-save-addresses-926b959028.md)
