# geo.streets

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

One official street and its optional representative entrance.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep referenced builds and past decisions. Re-evaluate positions after address changes.

Keep requests, raw observations and attribution private. Project only authorized reference data or eligible positions.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `snapshot_id` | `uuid` | no |  | Pinned ANNCSU build identity. |
| `street_id` | `text` | no |  | Opaque ANNCSU street identifier inside the build. |
| `municipality_code` | `text` | no |  | ISTAT code 058091 for Roma. |
| `name` | `text` | no |  | Original street name, independent of typography. |
| `display_name` | `text` | yes |  | Importer-prepared spelling. Null on source-only builds. |
| `declared_accesses` | `bigint` | no |  | Expected number of civic rows on this street. |
| `source_fields` | `jsonb` | no | '{}'::jsonb | Original administrative fields retained for attribution. |
| `representative_access_id` | `text` | yes |  | Existing access nearest the metric centroid. Null without located accesses. |
| `search_name` | `text` | yes | generated geo.search_key(name) | Normalized street name for prefix and trigram lookup. |
| `search_body` | `text` | yes | generated regexp_replace(geo.search_key(name), '^[^ ]+ +'::text, ''::text) | Normalized street name after the street type. |

## Keys and rules

- `representative_access_fk` · `FOREIGN KEY (snapshot_id, representative_access_id) REFERENCES geo.civic_numbers(snapshot_id, access_id)`
  - 0..many children to 0..1 parent · [`table:geo.civic_numbers`](table-geo-civic-numbers.md)
- `streets_declared_accesses_check` · `CHECK ((declared_accesses >= 0))`
- `streets_display_name_check` · `CHECK (((display_name IS NULL) OR ((length(btrim(display_name)) >= 1) AND (length(btrim(display_name)) <= 200))))`
- `streets_municipality_code_check` · `CHECK ((municipality_code = '058091'::text))`
- `streets_name_check` · `CHECK (((length(btrim(name)) >= 1) AND (length(btrim(name)) <= 150)))`
- `streets_pkey` · `PRIMARY KEY (snapshot_id, street_id)`
- `streets_snapshot_id_fkey` · `FOREIGN KEY (snapshot_id) REFERENCES geo.address_builds(snapshot_id)`
  - 0..many children to 1 parent · [`table:geo.address_builds`](table-geo-address-builds.md)
- `streets_source_fields_check` · `CHECK ((jsonb_typeof(source_fields) = 'object'::text))`
- `streets_street_id_check` · `CHECK ((street_id ~ '^[0-9]{1,10}$'::text))`
- `catalog_street_body` · `CREATE INDEX catalog_street_body ON geo.streets USING btree (snapshot_id, search_body text_pattern_ops)`
- `catalog_street_body_trgm` · `CREATE INDEX catalog_street_body_trgm ON geo.streets USING gin (search_body public.gin_trgm_ops) WITH (fastupdate=off)`
- `catalog_street_name` · `CREATE INDEX catalog_street_name ON geo.streets USING btree (snapshot_id, search_name text_pattern_ops)`
- `catalog_street_name_trgm` · `CREATE INDEX catalog_street_name_trgm ON geo.streets USING gin (search_name public.gin_trgm_ops) WITH (fastupdate=off)`
- `streets_pkey` · `CREATE UNIQUE INDEX streets_pkey ON geo.streets USING btree (snapshot_id, street_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.address_activate(uuid,uuid)`](routine-api-address-activate-2b8d67cadc.md), [`routine:api.address_lookup(text,text,uuid,boolean)`](routine-api-address-lookup-c45ea1bb1c.md), [`routine:api.address_suggest(text,text,uuid,boolean,text)`](routine-api-address-suggest-5f46ee2f23.md)
- Write · [`routine:api.address_activate(uuid,uuid)`](routine-api-address-activate-2b8d67cadc.md), [`routine:api.address_load_streets(uuid,jsonb)`](routine-api-address-load-streets-1e50ab3b66.md)

## Connections

- Target of mentions (inferred) · [`routine:geo.address_source(text,text,uuid,boolean)`](routine-geo-address-source-a7056f890f.md), [`routine:geo.suggest(text,text,uuid,boolean,text)`](routine-geo-suggest-61579bb3ac.md)
- Target of reads (inferred) · [`routine:geo.activate(uuid,uuid)`](routine-geo-activate-a0c1418ed6.md), [`routine:geo.address(text,text,uuid,boolean)`](routine-geo-address-6d29135c65.md), [`routine:geo.address_source(text,text,uuid,boolean)`](routine-geo-address-source-a7056f890f.md), [`routine:geo.street_candidates(uuid,text)`](routine-geo-street-candidates-45610f03c1.md), [`routine:geo.suggest(text,text,uuid,boolean,text)`](routine-geo-suggest-61579bb3ac.md)
- Target of references (catalogue) · [`constraint:cards.addresses.addresses_snapshot_id_street_id_fkey`](table-cards-addresses.md), [`constraint:geo.civic_numbers.civic_numbers_snapshot_id_street_id_fkey`](table-geo-civic-numbers.md)
- Target of writes (inferred) · [`routine:geo.activate(uuid,uuid)`](routine-geo-activate-a0c1418ed6.md), [`routine:geo.load_streets(uuid,jsonb)`](routine-geo-load-streets-fd1d5a8dd4.md)
