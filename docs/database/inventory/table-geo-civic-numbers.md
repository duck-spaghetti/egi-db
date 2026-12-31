# geo.civic_numbers

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Source civic entry including incomplete and unlocated addresses.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep referenced builds and past decisions. Re-evaluate positions after address changes.

Keep requests, raw observations and attribution private. Project only authorized reference data or eligible positions.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `snapshot_id` | `uuid` | no |  | Pinned ANNCSU build identity. |
| `access_id` | `text` | no |  | Opaque ANNCSU entry key in this snapshot. |
| `street_id` | `text` | no |  | Opaque ANNCSU street identifier inside the build. |
| `civic` | `text` | no |  | Original street number or empty string when unavailable. |
| `exponent` | `text` | no | ''::text | Source suffix or empty string. |
| `specificity` | `text` | no | ''::text | Source civic qualifier or empty string. |
| `metric` | `text` | no | ''::text | Original metric distance token or empty string. |
| `snc` | `text` | no | ''::text | Original unnumbered civic marker or empty string. |
| `longitude` | `double precision` | yes |  | Source EPSG:6706 X in degrees east. Null without coordinates. |
| `latitude` | `double precision` | yes |  | Source EPSG:6706 Y in degrees north. Null without coordinates. |
| `method` | `text` | no | ''::text | ANNCSU coordinate method code, empty when unknown. |
| `source_fields` | `jsonb` | no | '{}'::jsonb | Original administrative fields retained for attribution. |
| `point_m` | `public.geometry(Point,7792)` | yes |  | Metric source point in EPSG:7792, in metres. Null without a source pair. |
| `match_key` | `text` | yes | generated geo.civic_key(geo.civic_label(civic, exponent, specificity, metric, snc)) | Conservative case and slash folding for exact civic matches. |
| `civic_number` | `bigint` | yes | generated  CASE     WHEN ((civic ~ '^[0-9]{1,5}$'::text) AND (exponent = ''::text) AND (specificity = ''::text) AND (metric = ''::text) AND (snc = ''::text)) THEN (civic)::bigint     ELSE NULL::bigint END | Plain integer when unqualified. Null for entries ineligible for interpolation. |

## Keys and rules

- `civic_numbers_access_id_check` · `CHECK ((access_id ~ '^[0-9]{1,15}$'::text))`
- `civic_numbers_check` · `CHECK (((civic <> ''::text) OR (metric <> ''::text) OR (snc <> ''::text)))`
- `civic_numbers_check1` · `CHECK ((((longitude IS NULL) AND (latitude IS NULL)) OR ((longitude IS NOT NULL) AND (latitude IS NOT NULL) AND ((longitude >= (11.9)::double precision) AND (longitude <= (13)::double precision)) AND ((latitude >= (41.5)::double precision) AND (latitude <= (42.3)::double precision)) AND (method <> ''::text))))`
- `civic_numbers_civic_check` · `CHECK ((length(civic) <= 5))`
- `civic_numbers_exponent_check` · `CHECK ((length(exponent) <= 15))`
- `civic_numbers_method_check` · `CHECK ((method = ANY (ARRAY[''::text, '1'::text, '2'::text, '3'::text, '4'::text, '5'::text])))`
- `civic_numbers_metric_check` · `CHECK ((length(metric) <= 6))`
- `civic_numbers_pkey` · `PRIMARY KEY (snapshot_id, access_id)`
- `civic_numbers_snapshot_id_street_id_civic_exponent_specific_key` · `UNIQUE (snapshot_id, street_id, civic, exponent, specificity, metric, snc)`
- `civic_numbers_snapshot_id_street_id_fkey` · `FOREIGN KEY (snapshot_id, street_id) REFERENCES geo.streets(snapshot_id, street_id)`
  - 0..many children to 1 parent · [`table:geo.streets`](table-geo-streets.md)
- `civic_numbers_snc_check` · `CHECK ((length(snc) <= 5))`
- `civic_numbers_source_fields_check` · `CHECK ((jsonb_typeof(source_fields) = 'object'::text))`
- `civic_numbers_specificity_check` · `CHECK ((length(specificity) <= 5))`
- `catalog_access_point` · `CREATE INDEX catalog_access_point ON geo.civic_numbers USING gist (point_m) WHERE (point_m IS NOT NULL)`
- `catalog_access_street` · `CREATE INDEX catalog_access_street ON geo.civic_numbers USING btree (snapshot_id, street_id)`
- `catalog_civic_anchor` · `CREATE INDEX catalog_civic_anchor ON geo.civic_numbers USING btree (snapshot_id, street_id, ((civic_number % (2)::bigint)), civic_number) WHERE ((point_m IS NOT NULL) AND (civic_number IS NOT NULL))`
- `catalog_civic_match` · `CREATE INDEX catalog_civic_match ON geo.civic_numbers USING btree (snapshot_id, street_id, match_key text_pattern_ops)`
- `civic_numbers_pkey` · `CREATE UNIQUE INDEX civic_numbers_pkey ON geo.civic_numbers USING btree (snapshot_id, access_id)`
- `civic_numbers_snapshot_id_street_id_civic_exponent_specific_key` · `CREATE UNIQUE INDEX civic_numbers_snapshot_id_street_id_civic_exponent_specific_key ON geo.civic_numbers USING btree (snapshot_id, street_id, civic, exponent, specificity, metric, snc)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.address_activate(uuid,uuid)`](routine-api-address-activate-2b8d67cadc.md), [`routine:api.address_lookup(text,text,uuid,boolean)`](routine-api-address-lookup-c45ea1bb1c.md), [`routine:api.address_suggest(text,text,uuid,boolean,text)`](routine-api-address-suggest-5f46ee2f23.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)
- Write · [`routine:api.address_activate(uuid,uuid)`](routine-api-address-activate-2b8d67cadc.md), [`routine:api.address_load_civics(uuid,jsonb)`](routine-api-address-load-civics-eba2b839f3.md)

## Connections

- Target of mentions (inferred) · [`routine:geo.address_source(text,text,uuid,boolean)`](routine-geo-address-source-a7056f890f.md)
- Target of reads (inferred) · [`routine:cards.save_addresses(uuid,jsonb)`](routine-cards-save-addresses-926b959028.md), [`routine:geo.activate(uuid,uuid)`](routine-geo-activate-a0c1418ed6.md), [`routine:geo.address_source(text,text,uuid,boolean)`](routine-geo-address-source-a7056f890f.md), [`routine:geo.suggest(text,text,uuid,boolean,text)`](routine-geo-suggest-61579bb3ac.md)
- Target of references (catalogue) · [`constraint:cards.addresses.addresses_snapshot_id_access_id_fkey`](table-cards-addresses.md), [`constraint:geo.streets.representative_access_fk`](table-geo-streets.md)
- Target of writes (inferred) · [`routine:geo.activate(uuid,uuid)`](routine-geo-activate-a0c1418ed6.md), [`routine:geo.load_accesses(uuid,jsonb)`](routine-geo-load-accesses-90484ea0a5.md)
