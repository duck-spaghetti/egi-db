# sources

[Inventory](README.md) · [sync](../../contracts/sync.md) · [operations](../../contracts/operations.md)

Indexes, constraints and triggers support their parent unless explicitly classified otherwise.
See [object index](objects.md) for all classifications.

<a id="obj-d0a9c36314622cce"></a>

### routine `sources.check_interpretation_capture()`

**internal** · Trigger target of trigger:sources.normalized_subjects.interpretation_capture

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:sources.capture_records`](sources.md#obj-2cef9aec7411b4e8), [`table:sources.processing_runs`](sources.md#obj-b841bca1c6051c8b)

<a id="obj-617381c20880539a"></a>

### schema `sources`

**internal** · Namespace for its listed objects

[001_foundation](../../../deploy/001_foundation.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial USAGE · egi_sync USAGE

<a id="obj-5ab4d7b38b826de4"></a>

### table `sources.assertions`

**active** · app read `app/backend/api/moderation/workspace.py:59` · importer write `sync/bootstrap.py:102` · importer-dev read `sync/catalogue_provenance.py:36`

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync INSERT, SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `assertion_id` | `uuid` | no | gen_random_uuid() |
| `subject_id` | `uuid` | no |  |
| `attribute_code` | `text` | no |  |
| `raw_value` | `jsonb` | yes |  |
| `normalized_value` | `jsonb` | no |  |
| `language_code` | `text` | yes |  |
| `scope` | `jsonb` | yes |  |
| `valid_from` | `date` | yes |  |
| `valid_until` | `date` | yes |  |
| `certainty` | `text` | no |  |
| `method` | `text` | no |  |

<a id="obj-ae2cfb20242a7bcc"></a>

- `assertions_assertion_id_not_null` · `NOT NULL assertion_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-510c85b6a1335b4d"></a>

- `assertions_attribute_code_not_null` · `NOT NULL attribute_code` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-36b5b63866375c11"></a>

- `assertions_certainty_check` · `CHECK ((certainty = ANY (ARRAY['stated'::text, 'uncertain'::text, 'unknown'::text, 'explicitly_absent'::text])))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-3304546741368945"></a>

- `assertions_certainty_not_null` · `NOT NULL certainty` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-f49d9cc367693919"></a>

- `assertions_check` · `CHECK (((valid_until IS NULL) OR (valid_from IS NULL) OR (valid_until >= valid_from)))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-cbcec7a2307c90ae"></a>

- `assertions_method_not_null` · `NOT NULL method` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-6595afe1b6d2abbe"></a>

- `assertions_normalized_value_not_null` · `NOT NULL normalized_value` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-715bb744a4e37984"></a>

- `assertions_pkey` · `PRIMARY KEY (assertion_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-8e5bfc6c83c6cf40"></a>

- `assertions_subject_id_fkey` · `FOREIGN KEY (subject_id) REFERENCES sources.normalized_subjects(subject_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:sources.normalized_subjects`](sources.md#obj-9d58c1269869cb7f)

<a id="obj-a0950fab0533aa7a"></a>

- `assertions_subject_id_not_null` · `NOT NULL subject_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-ba2f8f461a837eec"></a>

- `assertions_pkey` · `CREATE UNIQUE INDEX assertions_pkey ON sources.assertions USING btree (assertion_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-ba9686be330da8e5"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON sources.assertions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-2cef9aec7411b4e8"></a>

### table `sources.capture_records`

**active** · importer write `sync/bootstrap.py:95` · importer-dev read `sync/catalogue_provenance.py:47`

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync INSERT, SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `capture_id` | `uuid` | no |  |
| `record_version_id` | `uuid` | no |  |
| `dataset_id` | `uuid` | no |  |
| `observation_locator` | `text` | no |  |

<a id="obj-c4c98b2639bbd593"></a>

- `capture_records_capture_id_dataset_id_fkey` · `FOREIGN KEY (capture_id, dataset_id) REFERENCES sources.captures(capture_id, dataset_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:sources.captures`](sources.md#obj-f99f6bdfb6d82130)

<a id="obj-8e9e2f34822f4ce8"></a>

- `capture_records_capture_id_not_null` · `NOT NULL capture_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-e72c3b11dfc6f3c4"></a>

- `capture_records_dataset_id_not_null` · `NOT NULL dataset_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-33325b59b0c18bc6"></a>

- `capture_records_observation_locator_not_null` · `NOT NULL observation_locator` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-911784ca15331238"></a>

- `capture_records_pkey` · `PRIMARY KEY (capture_id, record_version_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-093136ba91087ed4"></a>

- `capture_records_record_version_id_dataset_id_fkey` · `FOREIGN KEY (record_version_id, dataset_id) REFERENCES sources.record_versions(record_version_id, dataset_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:sources.record_versions`](sources.md#obj-1483b3938a181cb1)

<a id="obj-565aff9e45f6f5ac"></a>

- `capture_records_record_version_id_not_null` · `NOT NULL record_version_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-7cfa2f8b7244cd70"></a>

- `capture_records_pkey` · `CREATE UNIQUE INDEX capture_records_pkey ON sources.capture_records USING btree (capture_id, record_version_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-1ae4af790d83e163"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON sources.capture_records FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-f99f6bdfb6d82130"></a>

### table `sources.captures`

**active** · app read `app/backend/api/preview/subjects.py:36` · importer write `sync/bootstrap.py:88` · importer read `sync/db.py:313`

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync INSERT, SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `capture_id` | `uuid` | no | gen_random_uuid() |
| `dataset_id` | `uuid` | no |  |
| `retrieved_at` | `timestamp with time zone` | no |  |
| `published_at` | `timestamp with time zone` | yes |  |
| `artifact_uri` | `text` | no |  |
| `content_hash` | `text` | no |  |
| `media_type` | `text` | no |  |
| `retrieval_status` | `text` | no |  |
| `source_metadata_snapshot` | `jsonb` | no |  |

<a id="obj-fbaa670d64594e13"></a>

- `captures_artifact_uri_not_null` · `NOT NULL artifact_uri` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-20ba41cdd05a373d"></a>

- `captures_capture_id_dataset_id_key` · `UNIQUE (capture_id, dataset_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-bfafd8901062da6a"></a>

- `captures_capture_id_not_null` · `NOT NULL capture_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-5f3100d2857927ab"></a>

- `captures_content_hash_not_null` · `NOT NULL content_hash` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-1895b79a73f02dcb"></a>

- `captures_dataset_id_fkey` · `FOREIGN KEY (dataset_id) REFERENCES sources.datasets(dataset_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:sources.datasets`](sources.md#obj-7101cdeb08ef4dec)

<a id="obj-080b811dca659658"></a>

- `captures_dataset_id_not_null` · `NOT NULL dataset_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-e86e36ed0f7d936b"></a>

- `captures_media_type_not_null` · `NOT NULL media_type` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-d07d4ab64aed8014"></a>

- `captures_pkey` · `PRIMARY KEY (capture_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-1ab97104ce1facb5"></a>

- `captures_retrieval_status_not_null` · `NOT NULL retrieval_status` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-da481425a48a0aa8"></a>

- `captures_retrieved_at_not_null` · `NOT NULL retrieved_at` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-ddaac276b5b91401"></a>

- `captures_source_metadata_snapshot_not_null` · `NOT NULL source_metadata_snapshot` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-155914f33ed7fea2"></a>

- `captures_capture_id_dataset_id_key` · `CREATE UNIQUE INDEX captures_capture_id_dataset_id_key ON sources.captures USING btree (capture_id, dataset_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-a152572ebd13d7cd"></a>

- `captures_pkey` · `CREATE UNIQUE INDEX captures_pkey ON sources.captures USING btree (capture_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-3679f06e6678bf82"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON sources.captures FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-7101cdeb08ef4dec"></a>

### table `sources.datasets`

**active** · app read `app/backend/api/moderation/workspace.py:62` · importer write `sync/bootstrap.py:72` · importer read `sync/bootstrap.py:85`

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `dataset_id` | `uuid` | no | gen_random_uuid() |
| `source_id` | `uuid` | no |  |
| `external_key` | `text` | yes |  |
| `name` | `text` | no |  |
| `resource_url` | `text` | yes |  |

<a id="obj-cb62552a78b2e3dd"></a>

- `datasets_dataset_id_not_null` · `NOT NULL dataset_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-2b0b011c673192b1"></a>

- `datasets_name_not_null` · `NOT NULL name` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-7b3bfe5f2d1a893a"></a>

- `datasets_pkey` · `PRIMARY KEY (dataset_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-f112e7df8ecd41b8"></a>

- `datasets_source_id_external_key_key` · `UNIQUE (source_id, external_key)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-56dc2708accd0def"></a>

- `datasets_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

<a id="obj-52444a0df1ef206d"></a>

- `datasets_source_id_not_null` · `NOT NULL source_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-ce5787921c5a5a35"></a>

- `datasets_pkey` · `CREATE UNIQUE INDEX datasets_pkey ON sources.datasets USING btree (dataset_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-5da913816bc78d65"></a>

- `datasets_source_id_external_key_key` · `CREATE UNIQUE INDEX datasets_source_id_external_key_key ON sources.datasets USING btree (source_id, external_key)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-d44b6368543cfb1f"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON sources.datasets FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-9d58c1269869cb7f"></a>

### table `sources.normalized_subjects`

**active** · app read `app/backend/api/moderation/workspace.py:60` · importer write `sync/bootstrap.py:99` · importer-dev read `sync/catalogue_provenance.py:37`

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync INSERT, SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `subject_id` | `uuid` | no | gen_random_uuid() |
| `record_version_id` | `uuid` | no |  |
| `run_id` | `uuid` | no |  |
| `subject_kind` | `text` | no |  |
| `subject_locator` | `text` | no |  |
| `normalized_payload` | `jsonb` | no |  |

<a id="obj-7111684bce0262e1"></a>

- `normalized_subjects_normalized_payload_not_null` · `NOT NULL normalized_payload` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-64698f570527a528"></a>

- `normalized_subjects_pkey` · `PRIMARY KEY (subject_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-07080cf311629d9b"></a>

- `normalized_subjects_record_version_id_fkey` · `FOREIGN KEY (record_version_id) REFERENCES sources.record_versions(record_version_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:sources.record_versions`](sources.md#obj-1483b3938a181cb1)

<a id="obj-7260deadfe1baec5"></a>

- `normalized_subjects_record_version_id_not_null` · `NOT NULL record_version_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-1ffcf9db2d58a609"></a>

- `normalized_subjects_run_id_fkey` · `FOREIGN KEY (run_id) REFERENCES sources.processing_runs(run_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:sources.processing_runs`](sources.md#obj-b841bca1c6051c8b)

<a id="obj-b850be0020cbd30f"></a>

- `normalized_subjects_run_id_not_null` · `NOT NULL run_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-b8b12974b5c5cb6c"></a>

- `normalized_subjects_run_id_record_version_id_subject_locato_key` · `UNIQUE (run_id, record_version_id, subject_locator)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-63799863f02eebf8"></a>

- `normalized_subjects_subject_id_not_null` · `NOT NULL subject_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-823c73b13a97e820"></a>

- `normalized_subjects_subject_id_subject_kind_key` · `UNIQUE (subject_id, subject_kind)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-2d2eaeb9bf4827e2"></a>

- `normalized_subjects_subject_kind_not_null` · `NOT NULL subject_kind` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-efdd8e9f72bf8b9e"></a>

- `normalized_subjects_subject_locator_not_null` · `NOT NULL subject_locator` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-7c70bbe631aa4947"></a>

- `normalized_subjects_pkey` · `CREATE UNIQUE INDEX normalized_subjects_pkey ON sources.normalized_subjects USING btree (subject_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-8e8ce17278f7ad57"></a>

- `normalized_subjects_run_id_record_version_id_subject_locato_key` · `CREATE UNIQUE INDEX normalized_subjects_run_id_record_version_id_subject_locato_key ON sources.normalized_subjects USING btree (run_id, record_version_id, subject_locator)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-e4caea58faa6e864"></a>

- `normalized_subjects_subject_id_subject_kind_key` · `CREATE UNIQUE INDEX normalized_subjects_subject_id_subject_kind_key ON sources.normalized_subjects USING btree (subject_id, subject_kind)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-433fd041ae6e7445"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON sources.normalized_subjects FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-0e487c7ddd240131"></a>

- `interpretation_capture` · `CREATE TRIGGER interpretation_capture BEFORE INSERT ON sources.normalized_subjects FOR EACH ROW EXECUTE FUNCTION sources.check_interpretation_capture()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:sources.check_interpretation_capture()`](sources.md#obj-d0a9c36314622cce)

<a id="obj-b841bca1c6051c8b"></a>

### table `sources.processing_runs`

**active** · app read `app/backend/api/preview/subjects.py:36` · importer write `sync/bootstrap.py:96` · importer-dev read `sync/catalogue_provenance.py:40`

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync INSERT, SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `run_id` | `uuid` | no | gen_random_uuid() |
| `run_kind` | `text` | no |  |
| `parent_run_id` | `uuid` | yes |  |
| `capture_id` | `uuid` | yes |  |
| `processor_version` | `text` | no |  |
| `config_hash` | `text` | no |  |
| `started_at` | `timestamp with time zone` | no | clock_timestamp() |
| `finished_at` | `timestamp with time zone` | yes |  |
| `status` | `text` | no |  |

<a id="obj-64bee3543e83c585"></a>

- `processing_runs_capture_id_fkey` · `FOREIGN KEY (capture_id) REFERENCES sources.captures(capture_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 0..1 parent · [`table:sources.captures`](sources.md#obj-f99f6bdfb6d82130)

<a id="obj-6074057939d782e7"></a>

- `processing_runs_check` · `CHECK (((finished_at IS NULL) OR (finished_at >= started_at)))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-b86414e64d62b951"></a>

- `processing_runs_config_hash_not_null` · `NOT NULL config_hash` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-7d3a2ae88015b2af"></a>

- `processing_runs_parent_run_id_fkey` · `FOREIGN KEY (parent_run_id) REFERENCES sources.processing_runs(run_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 0..1 parent · [`table:sources.processing_runs`](sources.md#obj-b841bca1c6051c8b)

<a id="obj-8ca627bde038e9eb"></a>

- `processing_runs_pkey` · `PRIMARY KEY (run_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-68509c1618c3d616"></a>

- `processing_runs_processor_version_not_null` · `NOT NULL processor_version` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-e445dc6145e65bf6"></a>

- `processing_runs_run_id_not_null` · `NOT NULL run_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-87fc99edf1425991"></a>

- `processing_runs_run_kind_check` · `CHECK ((run_kind = ANY (ARRAY['normalize'::text, 'match'::text, 'geocode'::text])))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-36c799dc92e8f942"></a>

- `processing_runs_run_kind_not_null` · `NOT NULL run_kind` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-f23011da7824d4c4"></a>

- `processing_runs_started_at_not_null` · `NOT NULL started_at` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-00fb2e86aece9b96"></a>

- `processing_runs_status_check` · `CHECK ((status = ANY (ARRAY['running'::text, 'succeeded'::text, 'failed'::text])))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-1422c88b2099544a"></a>

- `processing_runs_status_not_null` · `NOT NULL status` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-ba8059a9b1f2633a"></a>

- `processing_runs_pkey` · `CREATE UNIQUE INDEX processing_runs_pkey ON sources.processing_runs USING btree (run_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-d972b02085a7b9e8"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON sources.processing_runs FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-1483b3938a181cb1"></a>

### table `sources.record_versions`

**active** · app read `app/backend/api/moderation/workspace.py:61` · importer write `sync/bootstrap.py:93` · importer read `sync/db.py:329`

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync INSERT, SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `record_version_id` | `uuid` | no | gen_random_uuid() |
| `record_id` | `uuid` | no |  |
| `dataset_id` | `uuid` | no |  |
| `content_hash` | `text` | no |  |
| `raw_payload` | `jsonb` | yes |  |
| `artifact_locator` | `text` | yes |  |

<a id="obj-34862fc1d3b12ea9"></a>

- `record_versions_check` · `CHECK (((raw_payload IS NOT NULL) OR (artifact_locator IS NOT NULL)))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-6087441ebd7f34bd"></a>

- `record_versions_content_hash_not_null` · `NOT NULL content_hash` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-53949f53c093d678"></a>

- `record_versions_dataset_id_not_null` · `NOT NULL dataset_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-7585d89aa67c16d3"></a>

- `record_versions_pkey` · `PRIMARY KEY (record_version_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-3712cd7336a23315"></a>

- `record_versions_record_id_content_hash_key` · `UNIQUE (record_id, content_hash)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-d540f2058cfdacaf"></a>

- `record_versions_record_id_dataset_id_fkey` · `FOREIGN KEY (record_id, dataset_id) REFERENCES sources.records(record_id, dataset_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:sources.records`](sources.md#obj-0c253c9adce5f954)

<a id="obj-7d1581800e3b4214"></a>

- `record_versions_record_id_not_null` · `NOT NULL record_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-1d60a47fbdef97b0"></a>

- `record_versions_record_version_id_dataset_id_key` · `UNIQUE (record_version_id, dataset_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-90cc37de6e2ddf98"></a>

- `record_versions_record_version_id_not_null` · `NOT NULL record_version_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-902e2d9592c62caa"></a>

- `record_versions_pkey` · `CREATE UNIQUE INDEX record_versions_pkey ON sources.record_versions USING btree (record_version_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-2f4d45854491b143"></a>

- `record_versions_record_id_content_hash_key` · `CREATE UNIQUE INDEX record_versions_record_id_content_hash_key ON sources.record_versions USING btree (record_id, content_hash)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-87ae679cc1a5f8d1"></a>

- `record_versions_record_version_id_dataset_id_key` · `CREATE UNIQUE INDEX record_versions_record_version_id_dataset_id_key ON sources.record_versions USING btree (record_version_id, dataset_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-5b68ba05243b10e3"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON sources.record_versions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-0c253c9adce5f954"></a>

### table `sources.records`

**active** · importer write `sync/bootstrap.py:91` · importer read `sync/db.py:327`

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync INSERT, SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `record_id` | `uuid` | no | gen_random_uuid() |
| `dataset_id` | `uuid` | no |  |
| `external_key` | `text` | yes |  |
| `generated_locator` | `text` | yes |  |
| `identity_method` | `text` | no |  |

<a id="obj-92c7223107e1f824"></a>

- `records_check` · `CHECK (((external_key IS NOT NULL) <> (generated_locator IS NOT NULL)))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-07af519a164e7d9a"></a>

- `records_dataset_id_external_key_key` · `UNIQUE (dataset_id, external_key)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-c523da326940a84d"></a>

- `records_dataset_id_fkey` · `FOREIGN KEY (dataset_id) REFERENCES sources.datasets(dataset_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:sources.datasets`](sources.md#obj-7101cdeb08ef4dec)

<a id="obj-985ffe961adbcfd6"></a>

- `records_dataset_id_generated_locator_key` · `UNIQUE (dataset_id, generated_locator)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-2303a831d216a07f"></a>

- `records_dataset_id_not_null` · `NOT NULL dataset_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-dc4abe6790e9ea3f"></a>

- `records_identity_method_not_null` · `NOT NULL identity_method` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-1e984296902ef10c"></a>

- `records_pkey` · `PRIMARY KEY (record_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-260f403b46ca2207"></a>

- `records_record_id_dataset_id_key` · `UNIQUE (record_id, dataset_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-5ce8b5b94ba1e810"></a>

- `records_record_id_not_null` · `NOT NULL record_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-02a65673c5e14616"></a>

- `records_dataset_id_external_key_key` · `CREATE UNIQUE INDEX records_dataset_id_external_key_key ON sources.records USING btree (dataset_id, external_key)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-ec334e3da8cff09c"></a>

- `records_dataset_id_generated_locator_key` · `CREATE UNIQUE INDEX records_dataset_id_generated_locator_key ON sources.records USING btree (dataset_id, generated_locator)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-e1f738a996a2f5ae"></a>

- `records_pkey` · `CREATE UNIQUE INDEX records_pkey ON sources.records USING btree (record_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-ec484acdf44ac358"></a>

- `records_record_id_dataset_id_key` · `CREATE UNIQUE INDEX records_record_id_dataset_id_key ON sources.records USING btree (record_id, dataset_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-ad4f87ecda4944f4"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON sources.records FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-eff53128c3da564b"></a>

### table `sources.registry`

**active** · app read `app/backend/api/community/inbox.py:98` · importer read `sync/bootstrap.py:66` · importer write `sync/bootstrap.py:69`

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `source_id` | `uuid` | no | gen_random_uuid() |
| `code` | `text` | no |  |
| `name` | `text` | no |  |
| `publisher` | `text` | yes |  |
| `homepage` | `text` | yes |  |
| `source_kind` | `text` | no |  |
| `license` | `text` | yes |  |
| `attribution` | `text` | yes |  |

<a id="obj-be8adfc03e5fce42"></a>

- `registry_code_key` · `UNIQUE (code)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-5425ebe68ee7a114"></a>

- `registry_code_not_null` · `NOT NULL code` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-3f355254a5920054"></a>

- `registry_name_not_null` · `NOT NULL name` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-d863a6f2473e8f59"></a>

- `registry_pkey` · `PRIMARY KEY (source_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-0c439540e6dcd135"></a>

- `registry_source_id_not_null` · `NOT NULL source_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-7f2a1a7b58270009"></a>

- `registry_source_kind_not_null` · `NOT NULL source_kind` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-16c8d25a9e326a52"></a>

- `registry_code_key` · `CREATE UNIQUE INDEX registry_code_key ON sources.registry USING btree (code)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-7ab6e6ca897fd1c6"></a>

- `registry_pkey` · `CREATE UNIQUE INDEX registry_pkey ON sources.registry USING btree (source_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-d5b5a8458fc7f695"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON sources.registry FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)
