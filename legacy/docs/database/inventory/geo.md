# geo

[Inventory](README.md) · [operations](../../contracts/operations.md) · [geographic-reviews](../../contracts/geographic-reviews.md)

Indexes, constraints and triggers support their parent unless explicitly classified otherwise.
See [object index](objects.md) for all classifications.

<a id="obj-4cbf7df7cc5eaab8"></a>

### routine `geo.check_selected_coordinates()`

**internal** · Trigger target of trigger:data.location_revisions.selected_coordinates

[002_canonical](../../../deploy/002_canonical.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · PUBLIC EXECUTE

Reads (inferred) · [`table:geo.geocoding_results`](geo.md#obj-bae0e100edead7cb)

<a id="obj-4f73b7e02bbdc2c5"></a>

### schema `geo`

**internal** · Namespace for its listed objects

[001_foundation](../../../deploy/001_foundation.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial USAGE · egi_sync USAGE

<a id="obj-9cdb9018d62d7e0f"></a>

### table `geo.geocoding_cache`

**unknown** · No direct call confirmed. Check external geocoding writers and retention separately from stored review decisions.

[002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `cache_key` | `text` | no |  |
| `provider` | `text` | no |  |
| `request_hash` | `text` | no |  |
| `context_hash` | `text` | no |  |
| `result_id` | `uuid` | no |  |
| `expires_at` | `timestamp with time zone` | yes |  |

<a id="obj-e2b1f740c7f38cde"></a>

- `geocoding_cache_cache_key_not_null` · `NOT NULL cache_key` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-399bb4f153626843"></a>

- `geocoding_cache_context_hash_not_null` · `NOT NULL context_hash` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-a5323ff9f5375814"></a>

- `geocoding_cache_pkey` · `PRIMARY KEY (cache_key)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-1ee5af052bb1e05c"></a>

- `geocoding_cache_provider_not_null` · `NOT NULL provider` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-3625b836cf34c28f"></a>

- `geocoding_cache_provider_request_hash_context_hash_key` · `UNIQUE (provider, request_hash, context_hash)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-89eb0e2e5f812463"></a>

- `geocoding_cache_request_hash_not_null` · `NOT NULL request_hash` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-aac9e3b16f6d139e"></a>

- `geocoding_cache_result_id_fkey` · `FOREIGN KEY (result_id) REFERENCES geo.geocoding_results(result_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:geo.geocoding_results`](geo.md#obj-bae0e100edead7cb)

<a id="obj-046260efa6091e20"></a>

- `geocoding_cache_result_id_not_null` · `NOT NULL result_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-619624a9e3498c1b"></a>

- `geocoding_cache_pkey` · `CREATE UNIQUE INDEX geocoding_cache_pkey ON geo.geocoding_cache USING btree (cache_key)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-909ca6c78fd1fabc"></a>

- `geocoding_cache_provider_request_hash_context_hash_key` · `CREATE UNIQUE INDEX geocoding_cache_provider_request_hash_context_hash_key ON geo.geocoding_cache USING btree (provider, request_hash, context_hash)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-bae0e100edead7cb"></a>

### table `geo.geocoding_results`

**internal** · routine:geo.check_selected_coordinates() reads this object (inferred)

[002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `result_id` | `uuid` | no | gen_random_uuid() |
| `run_id` | `uuid` | no |  |
| `provider` | `text` | no |  |
| `provider_version` | `text` | yes |  |
| `request_hash` | `text` | no |  |
| `input_address` | `text` | no |  |
| `context` | `jsonb` | no |  |
| `latitude` | `double precision` | yes |  |
| `longitude` | `double precision` | yes |  |
| `precision` | `text` | no |  |
| `status` | `text` | no |  |
| `payload_ref` | `text` | no |  |
| `retrieved_at` | `timestamp with time zone` | no |  |

<a id="obj-fcffaec1a30f16c1"></a>

- `geocoding_results_check` · `CHECK (((latitude IS NULL) = (longitude IS NULL)))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-8da453699d494641"></a>

- `geocoding_results_check1` · `CHECK (((status <> 'succeeded'::text) OR (latitude IS NOT NULL)))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-17bc89984c5fe950"></a>

- `geocoding_results_context_not_null` · `NOT NULL context` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-3e8cac0803ff7a28"></a>

- `geocoding_results_input_address_not_null` · `NOT NULL input_address` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-f0129715cfcfc0b7"></a>

- `geocoding_results_latitude_check` · `CHECK (((latitude >= ('-90'::integer)::double precision) AND (latitude <= (90)::double precision)))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-6074d9f6b9b1b312"></a>

- `geocoding_results_longitude_check` · `CHECK (((longitude >= ('-180'::integer)::double precision) AND (longitude <= (180)::double precision)))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-0d50f21097d3085a"></a>

- `geocoding_results_payload_ref_not_null` · `NOT NULL payload_ref` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-441381ab02a6dd2b"></a>

- `geocoding_results_pkey` · `PRIMARY KEY (result_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-893c0133ebd847b8"></a>

- `geocoding_results_precision_not_null` · `NOT NULL "precision"` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-f7ee18825e607b94"></a>

- `geocoding_results_provider_not_null` · `NOT NULL provider` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-5aeb011b0d63dd56"></a>

- `geocoding_results_request_hash_not_null` · `NOT NULL request_hash` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-db2ef69818848e14"></a>

- `geocoding_results_result_id_not_null` · `NOT NULL result_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-b6999a5c6dcdb219"></a>

- `geocoding_results_retrieved_at_not_null` · `NOT NULL retrieved_at` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-b86f4384763dcaaf"></a>

- `geocoding_results_run_id_fkey` · `FOREIGN KEY (run_id) REFERENCES sources.processing_runs(run_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:sources.processing_runs`](sources.md#obj-b841bca1c6051c8b)

<a id="obj-2bdcefa0525ce73f"></a>

- `geocoding_results_run_id_not_null` · `NOT NULL run_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-6712984f2d0ccf91"></a>

- `geocoding_results_status_check` · `CHECK ((status = ANY (ARRAY['succeeded'::text, 'failed'::text, 'ambiguous'::text, 'no_match'::text])))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-6c348e3afb2d4b89"></a>

- `geocoding_results_status_not_null` · `NOT NULL status` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-d619f4d56efd3b13"></a>

- `geocoding_results_pkey` · `CREATE UNIQUE INDEX geocoding_results_pkey ON geo.geocoding_results USING btree (result_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-4077c4d072239793"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON geo.geocoding_results FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-7aee2a216ec6c0bd"></a>

### table `geo.service_coverage`

**active** · importer read `sync/db.py:242`

[002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `component_id` | `uuid` | no |  |
| `component_kind` | `text` | no | 'coverage'::text |
| `territory_id` | `uuid` | yes |  |
| `geometry` | `public.geometry(MultiPolygon,4326)` | yes |  |
| `description_content_id` | `uuid` | yes |  |
| `value_decision_id` | `uuid` | no |  |

<a id="obj-b66ca3ea51c2ff11"></a>

- `service_coverage_check` · `CHECK (((territory_id IS NOT NULL) OR (geometry IS NOT NULL) OR (description_content_id IS NOT NULL)))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-02ba374d710d3d89"></a>

- `service_coverage_component_id_entity_id_component_kind_fkey` · `FOREIGN KEY (component_id, entity_id, component_kind) REFERENCES data.components(component_id, owner_entity_id, component_kind)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.components`](data.md#obj-88852667414105f6)

<a id="obj-84b70bf58e884e49"></a>

- `service_coverage_component_id_not_null` · `NOT NULL component_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-cc55b7943da1d728"></a>

- `service_coverage_component_kind_check` · `CHECK ((component_kind = 'coverage'::text))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-c4eef58b1f2ed0dd"></a>

- `service_coverage_component_kind_not_null` · `NOT NULL component_kind` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-d7c41ee83b7b323c"></a>

- `service_coverage_description_content_id_entity_id_fkey` · `FOREIGN KEY (description_content_id, entity_id) REFERENCES i18n.content_units(content_id, owner_entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 0..1 parent · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-71bb798474b6ce84"></a>

- `service_coverage_entity_id_not_null` · `NOT NULL entity_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-da79caaced5e67b6"></a>

- `service_coverage_pkey` · `PRIMARY KEY (revision_id, component_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-f077996182b7fb99"></a>

- `service_coverage_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-7b79e999600b1e60"></a>

- `service_coverage_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES data.service_revisions(revision_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec)

<a id="obj-2d4f8ebbf6271b87"></a>

- `service_coverage_revision_id_not_null` · `NOT NULL revision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-1f09f3260e3a6083"></a>

- `service_coverage_territory_id_fkey` · `FOREIGN KEY (territory_id) REFERENCES geo.territories(entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 0..1 parent · [`table:geo.territories`](geo.md#obj-c8a6078affd5e5db)

<a id="obj-4bc8fdbc3c356b66"></a>

- `service_coverage_value_decision_id_not_null` · `NOT NULL value_decision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-a3e620fd411d1b5e"></a>

- `service_coverage_value_decision_id_revision_id_entity_id_fkey` · `FOREIGN KEY (value_decision_id, revision_id, entity_id) REFERENCES governance.value_decisions(value_decision_id, revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

<a id="obj-f7321ca4aea0262a"></a>

- `service_coverage_pkey` · `CREATE UNIQUE INDEX service_coverage_pkey ON geo.service_coverage USING btree (revision_id, component_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-c289acfc841ca7be"></a>

- `content_binding` · `CREATE TRIGGER content_binding BEFORE INSERT ON geo.service_coverage FOR EACH ROW EXECUTE FUNCTION governance.check_payload_content()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_payload_content()`](governance.md#obj-af0ee265b5d54e5d)

<a id="obj-6d20129a4f6f6422"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON geo.service_coverage FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-67c48a385db0ea42"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON geo.service_coverage FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-e032a60af6a702ca"></a>

### table `geo.service_memberships`

**internal** · routine:governance.adopt_taxonomy_release(uuid,uuid,date,date,text) reads this object (inferred)

[002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `territory_id` | `uuid` | no |  |
| `membership_reason` | `text` | no |  |
| `value_decision_id` | `uuid` | no |  |

<a id="obj-29dc49d21818bf22"></a>

- `service_memberships_entity_id_not_null` · `NOT NULL entity_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-388ed570655659c7"></a>

- `service_memberships_membership_reason_not_null` · `NOT NULL membership_reason` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-107e96e03cddc204"></a>

- `service_memberships_pkey` · `PRIMARY KEY (revision_id, territory_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-57abca5dd840c9a2"></a>

- `service_memberships_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-78fa7386782d19c9"></a>

- `service_memberships_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES data.service_revisions(revision_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec)

<a id="obj-f18c76a21493d7d8"></a>

- `service_memberships_revision_id_not_null` · `NOT NULL revision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-1d92f1b10dfc2745"></a>

- `service_memberships_territory_id_fkey` · `FOREIGN KEY (territory_id) REFERENCES geo.territories(entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:geo.territories`](geo.md#obj-c8a6078affd5e5db)

<a id="obj-6f0c4319f37b8536"></a>

- `service_memberships_territory_id_not_null` · `NOT NULL territory_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-91b9b5117cb12f13"></a>

- `service_memberships_value_decision_id_not_null` · `NOT NULL value_decision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-86fa850f131630dc"></a>

- `service_memberships_value_decision_id_revision_id_entity_i_fkey` · `FOREIGN KEY (value_decision_id, revision_id, entity_id) REFERENCES governance.value_decisions(value_decision_id, revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

<a id="obj-5ad6a84a93ef1cc9"></a>

- `service_memberships_pkey` · `CREATE UNIQUE INDEX service_memberships_pkey ON geo.service_memberships USING btree (revision_id, territory_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-3b2859f5777570ea"></a>

- `content_binding` · `CREATE TRIGGER content_binding BEFORE INSERT ON geo.service_memberships FOR EACH ROW EXECUTE FUNCTION governance.check_payload_content()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_payload_content()`](governance.md#obj-af0ee265b5d54e5d)

<a id="obj-8c33a79842afacf7"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON geo.service_memberships FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-4b2a1b7cb229616e"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON geo.service_memberships FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-c8a6078affd5e5db"></a>

### table `geo.territories`

**active** · importer read `sync/bootstrap.py:83`

[002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `entity_id` | `uuid` | no |  |
| `entity_kind` | `text` | no | 'territory'::text |
| `code` | `text` | no |  |

<a id="obj-62d52dcf9f041992"></a>

- `territories_code_key` · `UNIQUE (code)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-f663390d11143c81"></a>

- `territories_code_not_null` · `NOT NULL code` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-5b4b404fc6c4d959"></a>

- `territories_entity_id_entity_kind_fkey` · `FOREIGN KEY (entity_id, entity_kind) REFERENCES data.entities(entity_id, entity_kind)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..1 children to 1 parent · [`table:data.entities`](data.md#obj-b5b87aa5648d610e)

<a id="obj-631406a7d5428e21"></a>

- `territories_entity_id_not_null` · `NOT NULL entity_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-9c05b0533cfa9125"></a>

- `territories_entity_kind_check` · `CHECK ((entity_kind = 'territory'::text))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-d95ea86b4c8eb855"></a>

- `territories_entity_kind_not_null` · `NOT NULL entity_kind` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-58b4f163d6750a9b"></a>

- `territories_pkey` · `PRIMARY KEY (entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-b32a887752308fc4"></a>

- `territories_code_key` · `CREATE UNIQUE INDEX territories_code_key ON geo.territories USING btree (code)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-554ece368587cbe1"></a>

- `territories_pkey` · `CREATE UNIQUE INDEX territories_pkey ON geo.territories USING btree (entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-c1d63d0b435319bc"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON geo.territories FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-95f504e79ffc3595"></a>

### table `geo.territory_revisions`

**active** · app read `app/backend/api/moderation/places.py:30`

[002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `entity_kind` | `text` | no | 'territory'::text |
| `name_content_id` | `uuid` | no |  |
| `timezone_name` | `text` | no |  |
| `country_code` | `text` | yes |  |
| `boundary` | `public.geometry(MultiPolygon,4326)` | yes |  |

<a id="obj-6dda841f16465848"></a>

- `territory_revisions_entity_id_fkey` · `FOREIGN KEY (entity_id) REFERENCES geo.territories(entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:geo.territories`](geo.md#obj-c8a6078affd5e5db)

<a id="obj-f49bd6f5a3c43708"></a>

- `territory_revisions_entity_id_not_null` · `NOT NULL entity_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-58f759135e214277"></a>

- `territory_revisions_entity_kind_check` · `CHECK ((entity_kind = 'territory'::text))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-9d4f41e5b2cec244"></a>

- `territory_revisions_entity_kind_not_null` · `NOT NULL entity_kind` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-8823aee4c97b161c"></a>

- `territory_revisions_name_content_id_entity_id_fkey` · `FOREIGN KEY (name_content_id, entity_id) REFERENCES i18n.content_units(content_id, owner_entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-f9171c52aae3217c"></a>

- `territory_revisions_name_content_id_not_null` · `NOT NULL name_content_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-b951957056b418fb"></a>

- `territory_revisions_pkey` · `PRIMARY KEY (revision_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-172e8e05c695ac26"></a>

- `territory_revisions_revision_id_entity_id_entity_kind_fkey` · `FOREIGN KEY (revision_id, entity_id, entity_kind) REFERENCES governance.entity_revisions(revision_id, entity_id, entity_kind)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..1 children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-166a53b28f242808"></a>

- `territory_revisions_revision_id_not_null` · `NOT NULL revision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-950ccab741d7ff84"></a>

- `territory_revisions_timezone_name_not_null` · `NOT NULL timezone_name` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-0c709e10311eb608"></a>

- `territory_revisions_pkey` · `CREATE UNIQUE INDEX territory_revisions_pkey ON geo.territory_revisions USING btree (revision_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-f28aa610e3e19c67"></a>

- `content_binding` · `CREATE TRIGGER content_binding BEFORE INSERT ON geo.territory_revisions FOR EACH ROW EXECUTE FUNCTION governance.check_payload_content()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_payload_content()`](governance.md#obj-af0ee265b5d54e5d)

<a id="obj-e896863b94ca9d85"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON geo.territory_revisions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-392a08665b2e2ce3"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON geo.territory_revisions FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)
