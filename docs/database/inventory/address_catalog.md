# address_catalog

[Inventory](README.md) · [address-catalogue](../../contracts/address-catalogue.md)

Indexes, constraints and triggers support their parent unless explicitly classified otherwise.
See [object index](objects.md) for all classifications.

<a id="obj-8661195fd2c2e9cb"></a>

### routine `address_catalog.activate(uuid,uuid)`

**active** · importer-dev call `sync/catalogue.py:77`

[080_address_catalogue](../../../deploy/080_address_catalogue.sql) → [081_address_search](../../../deploy/081_address_search.sql) → [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

`(identifier uuid, expected_active uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_catalog_writer EXECUTE

Calls (inferred) · [`routine:address_catalog.require_staging(uuid)`](address_catalog.md#obj-84c3ec83825d4a66), [`routine:address_catalog.status()`](address_catalog.md#obj-ab1ef3ca2c62be28)

Mentions (inferred) · [`table:address_catalog.snapshots`](address_catalog.md#obj-3fb8ec4c3c850c91)

Reads (inferred) · [`table:address_catalog.accesses`](address_catalog.md#obj-a661e127e8ba0ddb), [`table:address_catalog.active`](address_catalog.md#obj-77cc01aad33c3049), [`table:address_catalog.snapshots`](address_catalog.md#obj-3fb8ec4c3c850c91), [`table:address_catalog.streets`](address_catalog.md#obj-4613bd9bb97bb42a)

Writes (inferred) · [`table:address_catalog.accesses`](address_catalog.md#obj-a661e127e8ba0ddb), [`table:address_catalog.active`](address_catalog.md#obj-77cc01aad33c3049), [`table:address_catalog.snapshots`](address_catalog.md#obj-3fb8ec4c3c850c91), [`table:address_catalog.streets`](address_catalog.md#obj-4613bd9bb97bb42a)

<a id="obj-1e9951508d45a6f5"></a>

### routine `address_catalog.address(text,text,uuid,boolean)`

**active** · map call `app/backend/address_catalog.py:27`

[082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

`(street text, civic text DEFAULT NULL::text, snapshot uuid DEFAULT NULL::uuid, allow_approximate_coordinates boolean DEFAULT false) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_catalog_reader EXECUTE

Calls (inferred) · [`routine:address_catalog.address_source(text,text,uuid,boolean)`](address_catalog.md#obj-8708b739abd643a6)

Reads (inferred) · [`table:address_catalog.streets`](address_catalog.md#obj-4613bd9bb97bb42a)

<a id="obj-8708b739abd643a6"></a>

### routine `address_catalog.address_source(text,text,uuid,boolean)`

**internal** · routine:address_catalog.address(text,text,uuid,boolean) calls this object (inferred)

[081_address_search](../../../deploy/081_address_search.sql) → [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

`(street text, civic text DEFAULT NULL::text, snapshot uuid DEFAULT NULL::uuid, allow_approximate_coordinates boolean DEFAULT false) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:address_catalog.civic_key(text)`](address_catalog.md#obj-5ab2c69be8c6f3b6), [`routine:address_catalog.civic_label(text,text,text,text,text)`](address_catalog.md#obj-d5a9e3fa96182443), [`routine:address_catalog.pin(uuid)`](address_catalog.md#obj-feee0690fd4e7889), [`routine:address_catalog.status()`](address_catalog.md#obj-ab1ef3ca2c62be28)

Mentions (inferred) · [`table:address_catalog.accesses`](address_catalog.md#obj-a661e127e8ba0ddb), [`table:address_catalog.streets`](address_catalog.md#obj-4613bd9bb97bb42a)

Reads (inferred) · [`table:address_catalog.accesses`](address_catalog.md#obj-a661e127e8ba0ddb), [`table:address_catalog.streets`](address_catalog.md#obj-4613bd9bb97bb42a)

<a id="obj-0da30374ea5c1c6e"></a>

### routine `address_catalog.begin_build(date,jsonb,jsonb,bigint,bigint,text,text,jsonb)`

**active** · importer-dev call `sync/catalogue.py:60`

[082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

`(publication date, street_source jsonb, access_source jsonb, street_count bigint, access_count bigint, mapping text, normalization text, outputs jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_catalog_writer EXECUTE

Calls (inferred) · [`routine:address_catalog.build_key(date,text,text,text,text)`](address_catalog.md#obj-c5e969a423089023), [`routine:address_catalog.check_receipt(jsonb,date)`](address_catalog.md#obj-8388363392c49d60)

Mentions (inferred) · [`table:address_catalog.snapshots`](address_catalog.md#obj-3fb8ec4c3c850c91)

Reads (inferred) · [`table:address_catalog.snapshots`](address_catalog.md#obj-3fb8ec4c3c850c91)

Writes (inferred) · [`table:address_catalog.snapshots`](address_catalog.md#obj-3fb8ec4c3c850c91)

<a id="obj-d1c524b94a41389e"></a>

### routine `address_catalog.begin_snapshot(date,jsonb,jsonb,bigint,bigint)`

**active** · importer-dev call `sync/catalogue.py:63`

[082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

`(publication date, street_source jsonb, access_source jsonb, street_count bigint, access_count bigint) → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_catalog_writer EXECUTE

Calls (inferred) · [`routine:address_catalog.begin_build(date,jsonb,jsonb,bigint,bigint,text,text,jsonb)`](address_catalog.md#obj-0da30374ea5c1c6e)

<a id="obj-18444e35fbf22c08"></a>

### routine `address_catalog.begin_snapshot_legacy(date,jsonb,jsonb,bigint,bigint)`

**legacy** · revert/082_catalogue_builds.sql restores the earlier function name.

[080_address_catalogue](../../../deploy/080_address_catalogue.sql) → [081_address_search](../../../deploy/081_address_search.sql) → [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

`(publication date, street_source jsonb, access_source jsonb, street_count bigint, access_count bigint) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:address_catalog.check_receipt(jsonb,date)`](address_catalog.md#obj-8388363392c49d60)

Mentions (inferred) · [`table:address_catalog.snapshots`](address_catalog.md#obj-3fb8ec4c3c850c91)

Reads (inferred) · [`table:address_catalog.snapshots`](address_catalog.md#obj-3fb8ec4c3c850c91)

Writes (inferred) · [`table:address_catalog.snapshots`](address_catalog.md#obj-3fb8ec4c3c850c91)

<a id="obj-c5e969a423089023"></a>

### routine `address_catalog.build_key(date,text,text,text,text)`

**internal** · routine:address_catalog.begin_build(date,jsonb,jsonb,bigint,bigint,text,text,jsonb) calls this object (inferred)

[082_catalogue_builds](../../../deploy/082_catalogue_builds.sql) → [085_catalogue_iso_identity](../../../deploy/085_catalogue_iso_identity.sql)

`(publication date, street_hash text, access_hash text, mapping text, normalization text) → text`

sql · invoker · `search_path=pg_catalog, pg_temp, DateStyle=ISO, YMD`

Owner `OWNER` · No additional grants

<a id="obj-8388363392c49d60"></a>

### routine `address_catalog.check_receipt(jsonb,date)`

**internal** · routine:address_catalog.begin_build(date,jsonb,jsonb,bigint,bigint,text,text,jsonb) calls this object (inferred)

[080_address_catalogue](../../../deploy/080_address_catalogue.sql) → [081_address_search](../../../deploy/081_address_search.sql) → [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

`(receipt jsonb, publication date) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-5ab2c69be8c6f3b6"></a>

### routine `address_catalog.civic_key(text)`

**internal** · routine:address_catalog.address_source(text,text,uuid,boolean) calls this object (inferred)

[081_address_search](../../../deploy/081_address_search.sql) → [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

`(value text) → text`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.civic_key(text,text)`](editorial.md#obj-765f88d362466184)

<a id="obj-d5a9e3fa96182443"></a>

### routine `address_catalog.civic_label(text,text,text,text,text)`

**internal** · routine:address_catalog.address_source(text,text,uuid,boolean) calls this object (inferred)

[081_address_search](../../../deploy/081_address_search.sql) → [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

`(number text, exponent text, specificity text, metric text, snc text) → text`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-66e54930b171f983"></a>

### routine `address_catalog.load_accesses(uuid,jsonb)`

**active** · importer-dev call `sync/catalogue.py:74`

[080_address_catalogue](../../../deploy/080_address_catalogue.sql) → [081_address_search](../../../deploy/081_address_search.sql) → [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

`(identifier uuid, rows jsonb) → bigint`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_catalog_writer EXECUTE

Calls (inferred) · [`routine:address_catalog.require_staging(uuid)`](address_catalog.md#obj-84c3ec83825d4a66)

Writes (inferred) · [`table:address_catalog.accesses`](address_catalog.md#obj-a661e127e8ba0ddb)

<a id="obj-cd1fac5af04b6029"></a>

### routine `address_catalog.load_streets(uuid,jsonb)`

**active** · importer-dev call `sync/catalogue.py:73`

[082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

`(identifier uuid, rows jsonb) → bigint`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_catalog_writer EXECUTE

Calls (inferred) · [`routine:address_catalog.load_streets_legacy(uuid,jsonb)`](address_catalog.md#obj-94c24429c7c2b79b), [`routine:address_catalog.require_staging(uuid)`](address_catalog.md#obj-84c3ec83825d4a66)

Reads (inferred) · [`table:address_catalog.snapshots`](address_catalog.md#obj-3fb8ec4c3c850c91)

Writes (inferred) · [`table:address_catalog.streets`](address_catalog.md#obj-4613bd9bb97bb42a)

<a id="obj-94c24429c7c2b79b"></a>

### routine `address_catalog.load_streets_legacy(uuid,jsonb)`

**internal** · routine:address_catalog.load_streets(uuid,jsonb) calls this object (inferred)

[080_address_catalogue](../../../deploy/080_address_catalogue.sql) → [081_address_search](../../../deploy/081_address_search.sql) → [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

`(identifier uuid, rows jsonb) → bigint`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:address_catalog.require_staging(uuid)`](address_catalog.md#obj-84c3ec83825d4a66)

Writes (inferred) · [`table:address_catalog.streets`](address_catalog.md#obj-4613bd9bb97bb42a)

<a id="obj-9be9c395478972e7"></a>

### routine `address_catalog.map_address(text,text,uuid,boolean)`

**active** · map call `app/backend/address_catalog.py:34`

[083_catalogue_map_point](../../../deploy/083_catalogue_map_point.sql)

`(street text, civic text DEFAULT NULL::text, snapshot uuid DEFAULT NULL::uuid, allow_approximate_coordinates boolean DEFAULT false) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_catalog_reader EXECUTE

Calls (inferred) · [`routine:address_catalog.address(text,text,uuid,boolean)`](address_catalog.md#obj-1e9951508d45a6f5)

<a id="obj-feee0690fd4e7889"></a>

### routine `address_catalog.pin(uuid)`

**internal** · routine:address_catalog.address_source(text,text,uuid,boolean) calls this object (inferred)

[081_address_search](../../../deploy/081_address_search.sql) → [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

`(expected uuid DEFAULT NULL::uuid) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:address_catalog.active`](address_catalog.md#obj-77cc01aad33c3049)

<a id="obj-84c3ec83825d4a66"></a>

### routine `address_catalog.require_staging(uuid)`

**internal** · routine:address_catalog.activate(uuid,uuid) calls this object (inferred)

[080_address_catalogue](../../../deploy/080_address_catalogue.sql) → [081_address_search](../../../deploy/081_address_search.sql) → [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

`(identifier uuid) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:address_catalog.snapshots`](address_catalog.md#obj-3fb8ec4c3c850c91)

<a id="obj-8a8cac76b451accc"></a>

### routine `address_catalog.search_key(text)`

**internal** · routine:address_catalog.suggest_source(text,text,uuid,boolean,text) calls this object (inferred)

[081_address_search](../../../deploy/081_address_search.sql) → [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

`(value text) → text`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-6629970d9e012147"></a>

### routine `address_catalog.split_civic(text)`

**internal** · routine:address_catalog.suggest_source(text,text,uuid,boolean,text) calls this object (inferred)

[081_address_search](../../../deploy/081_address_search.sql) → [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

`(value text) → text[]`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-ab1ef3ca2c62be28"></a>

### routine `address_catalog.status()`

**active** · importer-dev call `sync/catalogue.py:56`

[082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

`() → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_catalog_reader EXECUTE · egi_catalog_writer EXECUTE

Calls (inferred) · [`routine:address_catalog.status_legacy()`](address_catalog.md#obj-7ed3dc82090fce47)

Reads (inferred) · [`table:address_catalog.active`](address_catalog.md#obj-77cc01aad33c3049), [`table:address_catalog.snapshots`](address_catalog.md#obj-3fb8ec4c3c850c91)

<a id="obj-7ed3dc82090fce47"></a>

### routine `address_catalog.status_legacy()`

**internal** · routine:address_catalog.status() calls this object (inferred)

[080_address_catalogue](../../../deploy/080_address_catalogue.sql) → [081_address_search](../../../deploy/081_address_search.sql) → [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

`() → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:address_catalog.active`](address_catalog.md#obj-77cc01aad33c3049), [`table:address_catalog.snapshots`](address_catalog.md#obj-3fb8ec4c3c850c91)

<a id="obj-b1f872691c50b5d8"></a>

### routine `address_catalog.street_candidates(uuid,text)`

**internal** · routine:address_catalog.suggest_source(text,text,uuid,boolean,text) calls this object (inferred)

[081_address_search](../../../deploy/081_address_search.sql) → [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

`(identifier uuid, query text) → TABLE(street_id text, tier integer, score real)`

sql · invoker · `search_path=pg_catalog, pg_temp, pg_trgm.word_similarity_threshold=0.5`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:address_catalog.search_key(text)`](address_catalog.md#obj-8a8cac76b451accc), [`routine:address_catalog.split_civic(text)`](address_catalog.md#obj-6629970d9e012147)

Reads (inferred) · [`table:address_catalog.streets`](address_catalog.md#obj-4613bd9bb97bb42a)

<a id="obj-e55e974d31982398"></a>

### routine `address_catalog.suggest(text,text,uuid,boolean,text)`

**active** · map call `app/backend/address_catalog.py:21`

[084_catalogue_type_display](../../../deploy/084_catalogue_type_display.sql)

`(query text, street text DEFAULT NULL::text, snapshot uuid DEFAULT NULL::uuid, allow_approximate_coordinates boolean DEFAULT false, input_revision text DEFAULT NULL::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_catalog_reader EXECUTE

Calls (inferred) · [`routine:address_catalog.suggest_source(text,text,uuid,boolean,text)`](address_catalog.md#obj-a77ce476d47921bc)

Reads (inferred) · [`table:address_catalog.streets`](address_catalog.md#obj-4613bd9bb97bb42a)

<a id="obj-a77ce476d47921bc"></a>

### routine `address_catalog.suggest_source(text,text,uuid,boolean,text)`

**internal** · routine:address_catalog.suggest(text,text,uuid,boolean,text) calls this object (inferred)

[081_address_search](../../../deploy/081_address_search.sql) → [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql) → [084_catalogue_type_display](../../../deploy/084_catalogue_type_display.sql)

`(query text, street text DEFAULT NULL::text, snapshot uuid DEFAULT NULL::uuid, allow_approximate_coordinates boolean DEFAULT false, input_revision text DEFAULT NULL::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:address_catalog.address(text,text,uuid,boolean)`](address_catalog.md#obj-1e9951508d45a6f5), [`routine:address_catalog.civic_key(text)`](address_catalog.md#obj-5ab2c69be8c6f3b6), [`routine:address_catalog.civic_label(text,text,text,text,text)`](address_catalog.md#obj-d5a9e3fa96182443), [`routine:address_catalog.pin(uuid)`](address_catalog.md#obj-feee0690fd4e7889), [`routine:address_catalog.search_key(text)`](address_catalog.md#obj-8a8cac76b451accc), [`routine:address_catalog.split_civic(text)`](address_catalog.md#obj-6629970d9e012147), [`routine:address_catalog.status()`](address_catalog.md#obj-ab1ef3ca2c62be28), [`routine:address_catalog.street_candidates(uuid,text)`](address_catalog.md#obj-b1f872691c50b5d8)

Mentions (inferred) · [`table:address_catalog.streets`](address_catalog.md#obj-4613bd9bb97bb42a)

Reads (inferred) · [`table:address_catalog.accesses`](address_catalog.md#obj-a661e127e8ba0ddb), [`table:address_catalog.streets`](address_catalog.md#obj-4613bd9bb97bb42a)

<a id="obj-ac2aff225aec32e5"></a>

### schema `address_catalog`

**internal** · Namespace for its listed objects

[080_address_catalogue](../../../deploy/080_address_catalogue.sql)

Owner `OWNER` · egi_catalog_reader USAGE · egi_catalog_writer USAGE

<a id="obj-a661e127e8ba0ddb"></a>

### table `address_catalog.accesses`

**internal** · routine:address_catalog.activate(uuid,uuid) reads this object (inferred)

[080_address_catalogue](../../../deploy/080_address_catalogue.sql) → [081_address_search](../../../deploy/081_address_search.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `snapshot_id` | `uuid` | no |  |
| `access_id` | `text` | no |  |
| `street_id` | `text` | no |  |
| `civic` | `text` | no |  |
| `exponent` | `text` | no | ''::text |
| `specificity` | `text` | no | ''::text |
| `metric` | `text` | no | ''::text |
| `snc` | `text` | no | ''::text |
| `longitude` | `double precision` | yes |  |
| `latitude` | `double precision` | yes |  |
| `method` | `text` | no | ''::text |
| `source_fields` | `jsonb` | no | '{}'::jsonb |
| `point_m` | `public.geometry(Point,7792)` | yes |  |
| `match_key` | `text` | yes | generated address_catalog.civic_key(address_catalog.civic_label(civic, exponent, specificity, metric, snc)) |
| `civic_number` | `bigint` | yes | generated  CASE     WHEN ((civic ~ '^[0-9]{1,5}$'::text) AND (exponent = ''::text) AND (specificity = ''::text) AND (metric = ''::text) AND (snc = ''::text)) THEN (civic)::bigint     ELSE NULL::bigint END |

<a id="obj-e04b121019b51ecb"></a>

- `accesses_access_id_check` · `CHECK ((access_id ~ '^[0-9]{1,15}$'::text))` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-f40967faf2bcb43c"></a>

- `accesses_access_id_not_null` · `NOT NULL access_id` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-60ebd1c03c0a4a51"></a>

- `accesses_check` · `CHECK (((civic <> ''::text) OR (metric <> ''::text) OR (snc <> ''::text)))` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-7d22de905ea01ffb"></a>

- `accesses_check1` · `CHECK ((((longitude IS NULL) AND (latitude IS NULL)) OR ((longitude IS NOT NULL) AND (latitude IS NOT NULL) AND ((longitude >= (11.9)::double precision) AND (longitude <= (13)::double precision)) AND ((latitude >= (41.5)::double precision) AND (latitude <= (42.3)::double precision)) AND (method <> ''::text))))` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-35745240deee7d4e"></a>

- `accesses_civic_check` · `CHECK ((length(civic) <= 5))` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-0a3e6d27af0dc4ae"></a>

- `accesses_civic_not_null` · `NOT NULL civic` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-2c6c9968af35b9cb"></a>

- `accesses_exponent_check` · `CHECK ((length(exponent) <= 15))` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-a33b6c3161a6fae4"></a>

- `accesses_exponent_not_null` · `NOT NULL exponent` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-b1c9a2d9265f89d4"></a>

- `accesses_method_check` · `CHECK ((method = ANY (ARRAY[''::text, '1'::text, '2'::text, '3'::text, '4'::text, '5'::text])))` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-0c113d372a204567"></a>

- `accesses_method_not_null` · `NOT NULL method` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-2310762f485ac88d"></a>

- `accesses_metric_check` · `CHECK ((length(metric) <= 6))` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-1ffdc527a90691fe"></a>

- `accesses_metric_not_null` · `NOT NULL metric` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-99871f3555c80053"></a>

- `accesses_pkey` · `PRIMARY KEY (snapshot_id, access_id)` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-c75949e0794953ef"></a>

- `accesses_snapshot_id_not_null` · `NOT NULL snapshot_id` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-26d58b4b52e3d53e"></a>

- `accesses_snapshot_id_street_id_civic_exponent_specificity_m_key` · `UNIQUE (snapshot_id, street_id, civic, exponent, specificity, metric, snc)` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-932dd379c400e0d2"></a>

- `accesses_snapshot_id_street_id_fkey` · `FOREIGN KEY (snapshot_id, street_id) REFERENCES address_catalog.streets(snapshot_id, street_id)` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)
  - 0..many children to 1 parent · [`table:address_catalog.streets`](address_catalog.md#obj-4613bd9bb97bb42a)

<a id="obj-4cb41454b37b617e"></a>

- `accesses_snc_check` · `CHECK ((length(snc) <= 5))` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-d72d508a8d546dff"></a>

- `accesses_snc_not_null` · `NOT NULL snc` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-333ef8921facbb87"></a>

- `accesses_source_fields_check` · `CHECK ((jsonb_typeof(source_fields) = 'object'::text))` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-a2d9857ccb4dc0a6"></a>

- `accesses_source_fields_not_null` · `NOT NULL source_fields` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-92e0341af0538190"></a>

- `accesses_specificity_check` · `CHECK ((length(specificity) <= 5))` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-5eb0295385d00df1"></a>

- `accesses_specificity_not_null` · `NOT NULL specificity` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-8eb9cfb077ce47b6"></a>

- `accesses_street_id_not_null` · `NOT NULL street_id` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-e5e0cb40efd97129"></a>

- `accesses_pkey` · `CREATE UNIQUE INDEX accesses_pkey ON address_catalog.accesses USING btree (snapshot_id, access_id)` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql) → [081_address_search](../../../deploy/081_address_search.sql)

<a id="obj-a3a7ac5bb8200e76"></a>

- `accesses_snapshot_id_street_id_civic_exponent_specificity_m_key` · `CREATE UNIQUE INDEX accesses_snapshot_id_street_id_civic_exponent_specificity_m_key ON address_catalog.accesses USING btree (snapshot_id, street_id, civic, exponent, specificity, metric, snc)` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql) → [081_address_search](../../../deploy/081_address_search.sql)

<a id="obj-4f616a5283a27477"></a>

- `catalog_access_point` · `CREATE INDEX catalog_access_point ON address_catalog.accesses USING gist (point_m) WHERE (point_m IS NOT NULL)` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql) → [081_address_search](../../../deploy/081_address_search.sql)

<a id="obj-c8777e271b72ccad"></a>

- `catalog_access_street` · `CREATE INDEX catalog_access_street ON address_catalog.accesses USING btree (snapshot_id, street_id)` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql) → [081_address_search](../../../deploy/081_address_search.sql)

<a id="obj-0250f4c4b9db5f4f"></a>

- `catalog_civic_anchor` · `CREATE INDEX catalog_civic_anchor ON address_catalog.accesses USING btree (snapshot_id, street_id, ((civic_number % (2)::bigint)), civic_number) WHERE ((point_m IS NOT NULL) AND (civic_number IS NOT NULL))` · [081_address_search](../../../deploy/081_address_search.sql)

<a id="obj-62de67897f9def33"></a>

- `catalog_civic_match` · `CREATE INDEX catalog_civic_match ON address_catalog.accesses USING btree (snapshot_id, street_id, match_key text_pattern_ops)` · [081_address_search](../../../deploy/081_address_search.sql)

<a id="obj-77cc01aad33c3049"></a>

### table `address_catalog.active`

**internal** · routine:address_catalog.activate(uuid,uuid) reads this object (inferred)

[080_address_catalogue](../../../deploy/080_address_catalogue.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `singleton` | `boolean` | no | true |
| `snapshot_id` | `uuid` | no |  |

<a id="obj-6453dfe892d309bd"></a>

- `active_pkey` · `PRIMARY KEY (singleton)` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-ec3d08c0ca63c491"></a>

- `active_singleton_check` · `CHECK (singleton)` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-2c154168b158e1a5"></a>

- `active_singleton_not_null` · `NOT NULL singleton` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-6c3a388377a7336a"></a>

- `active_snapshot_id_fkey` · `FOREIGN KEY (snapshot_id) REFERENCES address_catalog.snapshots(snapshot_id)` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)
  - 0..many children to 1 parent · [`table:address_catalog.snapshots`](address_catalog.md#obj-3fb8ec4c3c850c91)

<a id="obj-f6610b39a3318b0c"></a>

- `active_snapshot_id_not_null` · `NOT NULL snapshot_id` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-e3c6fc74fdba9ec5"></a>

- `active_pkey` · `CREATE UNIQUE INDEX active_pkey ON address_catalog.active USING btree (singleton)` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-3fb8ec4c3c850c91"></a>

### table `address_catalog.snapshots`

**internal** · routine:address_catalog.activate(uuid,uuid) reads this object (inferred)

[080_address_catalogue](../../../deploy/080_address_catalogue.sql) → [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `snapshot_id` | `uuid` | no | gen_random_uuid() |
| `release_date` | `date` | no |  |
| `street_receipt` | `jsonb` | no |  |
| `access_receipt` | `jsonb` | no |  |
| `expected_streets` | `bigint` | no |  |
| `expected_accesses` | `bigint` | no |  |
| `sealed` | `boolean` | no | false |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `sealed_at` | `timestamp with time zone` | yes |  |
| `mapping_version` | `text` | no | 'legacy/1'::text |
| `normalization_version` | `text` | no | 'source/0'::text |
| `build_key` | `text` | yes |  |
| `output_hashes` | `jsonb` | no | '{}'::jsonb |

<a id="obj-a326e9ec338102af"></a>

- `catalogue_build_unique` · `UNIQUE (build_key)` · [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

<a id="obj-2ae71ea5e74a61df"></a>

- `snapshots_access_receipt_not_null` · `NOT NULL access_receipt` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-2ee527a6abe2860b"></a>

- `snapshots_created_at_not_null` · `NOT NULL created_at` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-83dd58e4f41a45b1"></a>

- `snapshots_expected_accesses_check` · `CHECK ((expected_accesses >= 0))` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-85b532a113124448"></a>

- `snapshots_expected_accesses_not_null` · `NOT NULL expected_accesses` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-98e789a1ac532e42"></a>

- `snapshots_expected_streets_check` · `CHECK ((expected_streets > 0))` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-44dacd6bc9367c55"></a>

- `snapshots_expected_streets_not_null` · `NOT NULL expected_streets` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-12db7761efbde058"></a>

- `snapshots_mapping_version_not_null` · `NOT NULL mapping_version` · [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

<a id="obj-9dcfabb5ec16219d"></a>

- `snapshots_normalization_version_not_null` · `NOT NULL normalization_version` · [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

<a id="obj-a9f57c8c2bd72dd1"></a>

- `snapshots_output_hashes_not_null` · `NOT NULL output_hashes` · [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

<a id="obj-3d2346d91a1a3d7d"></a>

- `snapshots_pkey` · `PRIMARY KEY (snapshot_id)` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-eb411a96e2c8529b"></a>

- `snapshots_release_date_not_null` · `NOT NULL release_date` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-d92a1481e4448976"></a>

- `snapshots_sealed_not_null` · `NOT NULL sealed` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-4f996553627a6e3f"></a>

- `snapshots_snapshot_id_not_null` · `NOT NULL snapshot_id` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-543cec793b934126"></a>

- `snapshots_street_receipt_not_null` · `NOT NULL street_receipt` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-cc4bae3412cd253b"></a>

- `catalogue_build_unique` · `CREATE UNIQUE INDEX catalogue_build_unique ON address_catalog.snapshots USING btree (build_key)` · [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

<a id="obj-23857b335f95d4e6"></a>

- `catalogue_legacy_release` · `CREATE UNIQUE INDEX catalogue_legacy_release ON address_catalog.snapshots USING btree (release_date) WHERE (mapping_version = 'legacy/1'::text)` · [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

<a id="obj-6f58906fee98f37e"></a>

- `snapshots_pkey` · `CREATE UNIQUE INDEX snapshots_pkey ON address_catalog.snapshots USING btree (snapshot_id)` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-4613bd9bb97bb42a"></a>

### table `address_catalog.streets`

**internal** · routine:address_catalog.activate(uuid,uuid) reads this object (inferred)

[080_address_catalogue](../../../deploy/080_address_catalogue.sql) → [081_address_search](../../../deploy/081_address_search.sql) → [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `snapshot_id` | `uuid` | no |  |
| `street_id` | `text` | no |  |
| `municipality_code` | `text` | no |  |
| `name` | `text` | no |  |
| `declared_accesses` | `bigint` | no |  |
| `source_fields` | `jsonb` | no | '{}'::jsonb |
| `representative_access_id` | `text` | yes |  |
| `search_name` | `text` | yes | generated address_catalog.search_key(name) |
| `search_body` | `text` | yes | generated regexp_replace(address_catalog.search_key(name), '^[^ ]+ +'::text, ''::text) |
| `display_name` | `text` | yes |  |

<a id="obj-4a3920103d891322"></a>

- `representative_access_fk` · `FOREIGN KEY (snapshot_id, representative_access_id) REFERENCES address_catalog.accesses(snapshot_id, access_id)` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)
  - 0..many children to 0..1 parent · [`table:address_catalog.accesses`](address_catalog.md#obj-a661e127e8ba0ddb)

<a id="obj-c3e8313a6c383fe3"></a>

- `streets_declared_accesses_check` · `CHECK ((declared_accesses >= 0))` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-92a615677559de61"></a>

- `streets_declared_accesses_not_null` · `NOT NULL declared_accesses` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-f24da5a07a457ea3"></a>

- `streets_display_name_check` · `CHECK (((display_name IS NULL) OR ((length(btrim(display_name)) >= 1) AND (length(btrim(display_name)) <= 200))))` · [082_catalogue_builds](../../../deploy/082_catalogue_builds.sql)

<a id="obj-b887937f4a3b83e6"></a>

- `streets_municipality_code_check` · `CHECK ((municipality_code = '058091'::text))` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-d3a8760df26748fd"></a>

- `streets_municipality_code_not_null` · `NOT NULL municipality_code` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-a5de900c353d1bb2"></a>

- `streets_name_check` · `CHECK (((length(btrim(name)) >= 1) AND (length(btrim(name)) <= 150)))` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-b9cb1e2e49c76428"></a>

- `streets_name_not_null` · `NOT NULL name` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-c8e425f16d7633ce"></a>

- `streets_pkey` · `PRIMARY KEY (snapshot_id, street_id)` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-06ee09a518a9c7a3"></a>

- `streets_snapshot_id_fkey` · `FOREIGN KEY (snapshot_id) REFERENCES address_catalog.snapshots(snapshot_id)` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)
  - 0..many children to 1 parent · [`table:address_catalog.snapshots`](address_catalog.md#obj-3fb8ec4c3c850c91)

<a id="obj-afe80f2be92a8ebf"></a>

- `streets_snapshot_id_not_null` · `NOT NULL snapshot_id` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-e0e4b3a1bb81e414"></a>

- `streets_source_fields_check` · `CHECK ((jsonb_typeof(source_fields) = 'object'::text))` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-4b80921094dc7cae"></a>

- `streets_source_fields_not_null` · `NOT NULL source_fields` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-e4db0aa9f3f27fa8"></a>

- `streets_street_id_check` · `CHECK ((street_id ~ '^[0-9]{1,10}$'::text))` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-8b787af439408d18"></a>

- `streets_street_id_not_null` · `NOT NULL street_id` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql)

<a id="obj-3ccf679d6ea81c62"></a>

- `catalog_street_body` · `CREATE INDEX catalog_street_body ON address_catalog.streets USING btree (snapshot_id, search_body text_pattern_ops)` · [081_address_search](../../../deploy/081_address_search.sql)

<a id="obj-50b9358bf9f95cac"></a>

- `catalog_street_body_trgm` · `CREATE INDEX catalog_street_body_trgm ON address_catalog.streets USING gin (search_body public.gin_trgm_ops) WITH (fastupdate=off)` · [081_address_search](../../../deploy/081_address_search.sql)

<a id="obj-73c519182922279a"></a>

- `catalog_street_name` · `CREATE INDEX catalog_street_name ON address_catalog.streets USING btree (snapshot_id, search_name text_pattern_ops)` · [081_address_search](../../../deploy/081_address_search.sql)

<a id="obj-fe710eda44d50141"></a>

- `catalog_street_name_trgm` · `CREATE INDEX catalog_street_name_trgm ON address_catalog.streets USING gin (search_name public.gin_trgm_ops) WITH (fastupdate=off)` · [081_address_search](../../../deploy/081_address_search.sql)

<a id="obj-0ea62dc22fccfd53"></a>

- `streets_pkey` · `CREATE UNIQUE INDEX streets_pkey ON address_catalog.streets USING btree (snapshot_id, street_id)` · [080_address_catalogue](../../../deploy/080_address_catalogue.sql) → [081_address_search](../../../deploy/081_address_search.sql)
