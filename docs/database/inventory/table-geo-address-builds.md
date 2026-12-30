# geo.address_builds

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

One Rome ANNCSU build, source receipts and transformation versions.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep referenced builds and past decisions. Re-evaluate positions after address changes.

Keep requests, raw observations and attribution private. Project only authorized reference data or eligible positions.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `snapshot_id` | `uuid` | no | gen_random_uuid() | Pinned ANNCSU build identity. |
| `dataset` | `text` | no | 'anncsu-058091'::text | Rome municipal ANNCSU reference set. |
| `release_date` | `date` | no |  | Publication date shared by the two original archives. |
| `mapping_version` | `text` | no |  | Version of the mapping applied to the source records. |
| `normalization_version` | `text` | no |  | Typography version supplied by the importer. |
| `build_key` | `text` | no |  | SHA-256 of the compact ISO date, street digest, civic digest and transformation versions. |
| `output_hashes` | `jsonb` | no |  | Street and civic output digests for a derived build. Empty for source-only imports. |
| `street_receipt` | `jsonb` | no |  | Attributed street archive receipt including URL, digest, byte count and dates. |
| `access_receipt` | `jsonb` | no |  | Attributed access archive receipt including URL, digest, byte count and dates. |
| `expected_streets` | `bigint` | no |  | Declared street row count before import. |
| `expected_accesses` | `bigint` | no |  | Declared civic record count before import. |
| `sealed` | `boolean` | no | false | True after validation and activation. Staging cannot survive commit. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `sealed_at` | `timestamp with time zone` | yes |  | Time of first successful activation, absent during load. |

## Keys and rules

- `address_builds_build_key_key` · `UNIQUE (build_key)`
- `address_builds_dataset_check` · `CHECK ((dataset = 'anncsu-058091'::text))`
- `address_builds_expected_accesses_check` · `CHECK ((expected_accesses >= 0))`
- `address_builds_expected_streets_check` · `CHECK ((expected_streets > 0))`
- `address_builds_pkey` · `PRIMARY KEY (snapshot_id)`
- `complete_build` · `TRIGGER DEFERRABLE INITIALLY DEFERRED`
- `address_builds_build_key_key` · `CREATE UNIQUE INDEX address_builds_build_key_key ON geo.address_builds USING btree (build_key)`
- `address_builds_pkey` · `CREATE UNIQUE INDEX address_builds_pkey ON geo.address_builds USING btree (snapshot_id)`
- `complete_build` · `CREATE CONSTRAINT TRIGGER complete_build AFTER INSERT ON geo.address_builds DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION geo.complete_build()`
  - [`routine:geo.complete_build()`](routine-geo-complete-build-bcfffd9893.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.address_activate(uuid,uuid)`](routine-api-address-activate-2b8d67cadc.md), [`routine:api.address_begin(date,jsonb,jsonb,bigint,bigint,text,text,jsonb)`](routine-api-address-begin-3eb39ddbc4.md), [`routine:api.address_load_civics(uuid,jsonb)`](routine-api-address-load-civics-eba2b839f3.md), [`routine:api.address_load_streets(uuid,jsonb)`](routine-api-address-load-streets-1e50ab3b66.md), [`routine:api.address_lookup(text,text,uuid,boolean)`](routine-api-address-lookup-c45ea1bb1c.md), [`routine:api.address_status()`](routine-api-address-status-e224ac887a.md), [`routine:api.address_suggest(text,text,uuid,boolean,text)`](routine-api-address-suggest-5f46ee2f23.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)
- Write · [`routine:api.address_activate(uuid,uuid)`](routine-api-address-activate-2b8d67cadc.md), [`routine:api.address_begin(date,jsonb,jsonb,bigint,bigint,text,text,jsonb)`](routine-api-address-begin-3eb39ddbc4.md)

## Connections

- Target of mentions (inferred) · [`routine:geo.activate(uuid,uuid)`](routine-geo-activate-a0c1418ed6.md), [`routine:geo.begin_build(date,jsonb,jsonb,bigint,bigint,text,text,jsonb)`](routine-geo-begin-build-6ef7af4c14.md)
- Target of reads (inferred) · [`routine:cards.save_addresses(uuid,jsonb)`](routine-cards-save-addresses-926b959028.md), [`routine:geo.activate(uuid,uuid)`](routine-geo-activate-a0c1418ed6.md), [`routine:geo.begin_build(date,jsonb,jsonb,bigint,bigint,text,text,jsonb)`](routine-geo-begin-build-6ef7af4c14.md), [`routine:geo.complete_build()`](routine-geo-complete-build-bcfffd9893.md), [`routine:geo.load_streets(uuid,jsonb)`](routine-geo-load-streets-fd1d5a8dd4.md), [`routine:geo.require_staging(uuid)`](routine-geo-require-staging-4b55644912.md), [`routine:geo.status()`](routine-geo-status-5aa2238e32.md)
- Target of references (catalogue) · [`constraint:geo.active_address_builds.active_address_builds_snapshot_id_fkey`](table-geo-active-address-builds.md), [`constraint:geo.position_jobs.position_jobs_snapshot_id_fkey`](table-geo-position-jobs.md), [`constraint:geo.streets.streets_snapshot_id_fkey`](table-geo-streets.md)
- Target of writes (inferred) · [`routine:geo.activate(uuid,uuid)`](routine-geo-activate-a0c1418ed6.md), [`routine:geo.begin_build(date,jsonb,jsonb,bigint,bigint,text,text,jsonb)`](routine-geo-begin-build-6ef7af4c14.md)
