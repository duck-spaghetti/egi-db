# data

[Inventory](README.md) · [operations](../../contracts/operations.md) · [directory](../../contracts/directory.md) · [preparation-sites](../../contracts/preparation-sites.md)

Indexes, constraints and triggers support their parent unless explicitly classified otherwise.
See [object index](objects.md) for all classifications.

<a id="obj-733c7321478a7849"></a>

### schema `data`

**internal** · Namespace for its listed objects

[001_foundation](../../../deploy/001_foundation.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial USAGE · egi_sync USAGE

<a id="obj-581fccd44cb2b5b7"></a>

### table `data.access_conditions`

**internal** · routine:api.linked_service_supplements(uuid,text) reads this object (inferred)

[002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `component_id` | `uuid` | no |  |
| `component_kind` | `text` | no | 'condition'::text |
| `condition_kind` | `text` | no |  |
| `requirement_state` | `text` | no |  |
| `details_content_id` | `uuid` | yes |  |
| `value_decision_id` | `uuid` | no |  |

<a id="obj-92f9431444ae781f"></a>

- `access_conditions_component_id_entity_id_component_kind_fkey` · `FOREIGN KEY (component_id, entity_id, component_kind) REFERENCES data.components(component_id, owner_entity_id, component_kind)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.components`](data.md#obj-88852667414105f6)

<a id="obj-7fe23533fc6b9bb0"></a>

- `access_conditions_component_id_not_null` · `NOT NULL component_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-6b095ec4a3a84ed2"></a>

- `access_conditions_component_kind_check` · `CHECK ((component_kind = 'condition'::text))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-b82893afbd9d2124"></a>

- `access_conditions_component_kind_not_null` · `NOT NULL component_kind` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-c6dc859b59817f27"></a>

- `access_conditions_condition_kind_check` · `CHECK ((condition_kind = ANY (ARRAY['appointment'::text, 'referral'::text, 'document'::text, 'eligibility'::text, 'other'::text])))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-f8cba673a125cc68"></a>

- `access_conditions_condition_kind_not_null` · `NOT NULL condition_kind` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-41b38f82ff677e86"></a>

- `access_conditions_details_content_id_entity_id_fkey` · `FOREIGN KEY (details_content_id, entity_id) REFERENCES i18n.content_units(content_id, owner_entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 0..1 parent · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-07ef43a17663b2b8"></a>

- `access_conditions_entity_id_not_null` · `NOT NULL entity_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-af293cbd8ca30932"></a>

- `access_conditions_pkey` · `PRIMARY KEY (revision_id, component_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-2da0828cf049b824"></a>

- `access_conditions_requirement_state_check` · `CHECK ((requirement_state = ANY (ARRAY['required'::text, 'not_required'::text, 'conditional'::text, 'unknown'::text])))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-fb0edd5c3a689eee"></a>

- `access_conditions_requirement_state_not_null` · `NOT NULL requirement_state` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-94534d823a40a49a"></a>

- `access_conditions_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-d33795e0e09e6410"></a>

- `access_conditions_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES data.service_revisions(revision_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec)

<a id="obj-dbdcf2ab3f3efeb0"></a>

- `access_conditions_revision_id_not_null` · `NOT NULL revision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-b8f801e9ae1aad24"></a>

- `access_conditions_value_decision_id_not_null` · `NOT NULL value_decision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-d8e39a91c427079e"></a>

- `access_conditions_value_decision_id_revision_id_entity_id_fkey` · `FOREIGN KEY (value_decision_id, revision_id, entity_id) REFERENCES governance.value_decisions(value_decision_id, revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

<a id="obj-824fc90f6179d072"></a>

- `access_conditions_pkey` · `CREATE UNIQUE INDEX access_conditions_pkey ON data.access_conditions USING btree (revision_id, component_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-fb79cb1b8af67774"></a>

- `content_binding` · `CREATE TRIGGER content_binding BEFORE INSERT ON data.access_conditions FOR EACH ROW EXECUTE FUNCTION governance.check_payload_content()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_payload_content()`](governance.md#obj-af0ee265b5d54e5d)

<a id="obj-2736f050a7691926"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.access_conditions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-7bef13e13e2dff99"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.access_conditions FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-dd7e1e8efe9b5bc0"></a>

### table `data.addresses`

**active** · app read `app/backend/api/moderation/places.py:25` · importer read `sync/db.py:179`

[002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `component_id` | `uuid` | no |  |
| `component_kind` | `text` | no | 'address'::text |
| `address_kind` | `text` | no |  |
| `formatted` | `text` | no |  |
| `line1` | `text` | yes |  |
| `locality` | `text` | yes |  |
| `postal_code` | `text` | yes |  |
| `administrative_area` | `text` | yes |  |
| `country_code` | `text` | yes |  |
| `normalization_state` | `text` | no |  |
| `value_decision_id` | `uuid` | no |  |

<a id="obj-38c16d6f6bcfb56a"></a>

- `addresses_address_kind_not_null` · `NOT NULL address_kind` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-671f8fae00904312"></a>

- `addresses_component_id_entity_id_component_kind_fkey` · `FOREIGN KEY (component_id, entity_id, component_kind) REFERENCES data.components(component_id, owner_entity_id, component_kind)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.components`](data.md#obj-88852667414105f6)

<a id="obj-521e29c60eead404"></a>

- `addresses_component_id_not_null` · `NOT NULL component_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-ab907982cfd7a45e"></a>

- `addresses_component_kind_check` · `CHECK ((component_kind = 'address'::text))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-8f7d1d2fe8a79942"></a>

- `addresses_component_kind_not_null` · `NOT NULL component_kind` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-2c365c12dc445de8"></a>

- `addresses_entity_id_not_null` · `NOT NULL entity_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-f2380ecebc546c92"></a>

- `addresses_formatted_check` · `CHECK ((btrim(formatted) <> ''::text))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-b18cdf89c595ebf8"></a>

- `addresses_formatted_not_null` · `NOT NULL formatted` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-ceaf0a5c61282990"></a>

- `addresses_normalization_state_check` · `CHECK ((normalization_state = ANY (ARRAY['raw'::text, 'normalized'::text, 'uncertain'::text])))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-f358b3ed17192ec9"></a>

- `addresses_normalization_state_not_null` · `NOT NULL normalization_state` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-9a563df89a51eef3"></a>

- `addresses_pkey` · `PRIMARY KEY (revision_id, component_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-af545b28e2e90f37"></a>

- `addresses_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-e4691ae8991205c4"></a>

- `addresses_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES data.location_revisions(revision_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f)

<a id="obj-24a38bce94b09701"></a>

- `addresses_revision_id_not_null` · `NOT NULL revision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-99f2d05ee8c85e71"></a>

- `addresses_value_decision_id_not_null` · `NOT NULL value_decision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-dd4f2d8ff46921ab"></a>

- `addresses_value_decision_id_revision_id_entity_id_fkey` · `FOREIGN KEY (value_decision_id, revision_id, entity_id) REFERENCES governance.value_decisions(value_decision_id, revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

<a id="obj-3d3d4c91d69e2174"></a>

- `addresses_pkey` · `CREATE UNIQUE INDEX addresses_pkey ON data.addresses USING btree (revision_id, component_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-12b7601186ce64c5"></a>

- `content_binding` · `CREATE TRIGGER content_binding BEFORE INSERT ON data.addresses FOR EACH ROW EXECUTE FUNCTION governance.check_payload_content()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_payload_content()`](governance.md#obj-af0ee265b5d54e5d)

<a id="obj-ce320f2b120ac072"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.addresses FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-eab41eb3a9f43cd4"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.addresses FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-88852667414105f6"></a>

### table `data.components`

**internal** · routine:editorial.write_preparation_site_geography(uuid,uuid,uuid,uuid,uuid,uuid,text,jsonb,jsonb,uuid) reads this object (inferred)

[001_foundation](../../../deploy/001_foundation.sql) → [002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `component_id` | `uuid` | no | gen_random_uuid() |
| `owner_entity_id` | `uuid` | no |  |
| `component_kind` | `text` | no |  |

<a id="obj-f2dc6d040bd92323"></a>

- `components_component_id_not_null` · `NOT NULL component_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-500e7c7004d719d4"></a>

- `components_component_id_owner_entity_id_component_kind_key` · `UNIQUE (component_id, owner_entity_id, component_kind)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-d8ec5b7c2c7d7213"></a>

- `components_component_id_owner_entity_id_key` · `UNIQUE (component_id, owner_entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-ff9f81f1871d1522"></a>

- `components_component_kind_check` · `CHECK ((component_kind = ANY (ARRAY['contact'::text, 'contact_link'::text, 'address'::text, 'condition'::text, 'place'::text, 'organization_role'::text, 'coverage'::text, 'schedule'::text, 'interval'::text, 'exception_effect'::text])))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-774b82c7a7e3f123"></a>

- `components_component_kind_not_null` · `NOT NULL component_kind` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-144747f06b55e0b9"></a>

- `components_owner_entity_id_fkey` · `FOREIGN KEY (owner_entity_id) REFERENCES data.entities(entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:data.entities`](data.md#obj-b5b87aa5648d610e)

<a id="obj-c7968a35f9fe7d12"></a>

- `components_owner_entity_id_not_null` · `NOT NULL owner_entity_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-c3b4598fd43c8308"></a>

- `components_pkey` · `PRIMARY KEY (component_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-1e064f81cc84be28"></a>

- `components_component_id_owner_entity_id_component_kind_key` · `CREATE UNIQUE INDEX components_component_id_owner_entity_id_component_kind_key ON data.components USING btree (component_id, owner_entity_id, component_kind)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-f4c76d5772253f44"></a>

- `components_component_id_owner_entity_id_key` · `CREATE UNIQUE INDEX components_component_id_owner_entity_id_key ON data.components USING btree (component_id, owner_entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-178ffb5254654abe"></a>

- `components_pkey` · `CREATE UNIQUE INDEX components_pkey ON data.components USING btree (component_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-61e43f43467ba5e7"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.components FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-d54662c8752ab30f"></a>

### table `data.contact_entries`

**internal** · routine:api.linked_service_supplements(uuid,text) reads this object (inferred)

[002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `component_id` | `uuid` | no |  |
| `component_kind` | `text` | no | 'contact'::text |
| `channel_type` | `text` | no |  |
| `value` | `text` | no |  |
| `normalized_value` | `text` | yes |  |
| `purpose_code` | `text` | yes |  |
| `label_content_id` | `uuid` | yes |  |
| `sort_order` | `integer` | no | 0 |
| `is_public` | `boolean` | no | true |
| `value_decision_id` | `uuid` | no |  |

<a id="obj-68e4d679b5f48d07"></a>

- `contact_entries_channel_type_check` · `CHECK ((channel_type = ANY (ARRAY['phone'::text, 'email'::text, 'web'::text, 'whatsapp'::text, 'other'::text])))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-f6c0cec7671c4e98"></a>

- `contact_entries_channel_type_not_null` · `NOT NULL channel_type` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-5fa855ae9df63ea2"></a>

- `contact_entries_component_id_entity_id_component_kind_fkey` · `FOREIGN KEY (component_id, entity_id, component_kind) REFERENCES data.components(component_id, owner_entity_id, component_kind)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.components`](data.md#obj-88852667414105f6)

<a id="obj-454dc1cc7a047561"></a>

- `contact_entries_component_id_not_null` · `NOT NULL component_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-fa4888d8f8db6e88"></a>

- `contact_entries_component_kind_check` · `CHECK ((component_kind = 'contact'::text))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-663b43d151dcda2e"></a>

- `contact_entries_component_kind_not_null` · `NOT NULL component_kind` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-6ef2c5ffac54be33"></a>

- `contact_entries_entity_id_not_null` · `NOT NULL entity_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-20cbc6fa638bea7b"></a>

- `contact_entries_is_public_not_null` · `NOT NULL is_public` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-00f3d84e80c9c435"></a>

- `contact_entries_label_content_id_entity_id_fkey` · `FOREIGN KEY (label_content_id, entity_id) REFERENCES i18n.content_units(content_id, owner_entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 0..1 parent · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-fcc2d9e5c86e287f"></a>

- `contact_entries_pkey` · `PRIMARY KEY (revision_id, component_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-2818ad3046f8a598"></a>

- `contact_entries_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-538b666915ab1ae6"></a>

- `contact_entries_revision_id_not_null` · `NOT NULL revision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-c8b978fbb2bbba19"></a>

- `contact_entries_sort_order_not_null` · `NOT NULL sort_order` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-15615c491ec08b5c"></a>

- `contact_entries_value_check` · `CHECK ((btrim(value) <> ''::text))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-82b43cb3cbe3e8cb"></a>

- `contact_entries_value_decision_id_not_null` · `NOT NULL value_decision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-e64407f273e11f91"></a>

- `contact_entries_value_decision_id_revision_id_entity_id_fkey` · `FOREIGN KEY (value_decision_id, revision_id, entity_id) REFERENCES governance.value_decisions(value_decision_id, revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

<a id="obj-1c502516e07d26e1"></a>

- `contact_entries_value_not_null` · `NOT NULL value` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-8180099860b5deda"></a>

- `contact_entries_pkey` · `CREATE UNIQUE INDEX contact_entries_pkey ON data.contact_entries USING btree (revision_id, component_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-2edf86e466455423"></a>

- `content_binding` · `CREATE TRIGGER content_binding BEFORE INSERT ON data.contact_entries FOR EACH ROW EXECUTE FUNCTION governance.check_payload_content()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_payload_content()`](governance.md#obj-af0ee265b5d54e5d)

<a id="obj-64b28ddf8f63ff27"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.contact_entries FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-ac591a5777bfe6b2"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.contact_entries FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-b5b87aa5648d610e"></a>

### table `data.entities`

**internal** · routine:governance.publish_revision(uuid,uuid,uuid) reads this object (inferred)

[001_foundation](../../../deploy/001_foundation.sql) → [002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `entity_id` | `uuid` | no | gen_random_uuid() |
| `entity_kind` | `text` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-bf234a6f60e55009"></a>

- `entities_created_at_not_null` · `NOT NULL created_at` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-ec5636b0745622ce"></a>

- `entities_entity_id_entity_kind_key` · `UNIQUE (entity_id, entity_kind)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-faa299da0fab325c"></a>

- `entities_entity_id_not_null` · `NOT NULL entity_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-33126399b753ec6b"></a>

- `entities_entity_kind_check` · `CHECK ((entity_kind = ANY (ARRAY['organization'::text, 'location'::text, 'service'::text, 'territory'::text, 'taxonomy_vocabulary'::text, 'taxonomy_term'::text, 'calendar_event'::text])))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-db02a688daa8753e"></a>

- `entities_entity_kind_not_null` · `NOT NULL entity_kind` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-4a32b7dd4b112b69"></a>

- `entities_pkey` · `PRIMARY KEY (entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-489e8c51e6a1c9f1"></a>

- `entities_entity_id_entity_kind_key` · `CREATE UNIQUE INDEX entities_entity_id_entity_kind_key ON data.entities USING btree (entity_id, entity_kind)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-309a959ffcc1a4e8"></a>

- `entities_pkey` · `CREATE UNIQUE INDEX entities_pkey ON data.entities USING btree (entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-0c8e38393318673e"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.entities FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-1c056ddc5c229f3e"></a>

### table `data.exception_intervals`

**internal** · routine:governance.restore_revision(uuid,uuid,uuid,text) restores this object (registration)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `component_id` | `uuid` | no |  |
| `component_kind` | `text` | no | 'interval'::text |
| `effect_id` | `uuid` | no |  |
| `opens_at` | `time without time zone` | no |  |
| `closes_at` | `time without time zone` | no |  |
| `end_day_offset` | `smallint` | no | 0 |
| `value_decision_id` | `uuid` | no |  |

<a id="obj-1ebd0613adfded63"></a>

- `exception_intervals_check` · `CHECK ((((end_day_offset = 0) AND (closes_at > opens_at)) OR ((end_day_offset = 1) AND (closes_at <= opens_at))))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-6da26f87de297dfb"></a>

- `exception_intervals_closes_at_check` · `CHECK ((closes_at < '24:00:00'::time without time zone))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-049531a8108c3aed"></a>

- `exception_intervals_closes_at_not_null` · `NOT NULL closes_at` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-1e1e145b8a89643e"></a>

- `exception_intervals_component_id_entity_id_component_kind_fkey` · `FOREIGN KEY (component_id, entity_id, component_kind) REFERENCES data.components(component_id, owner_entity_id, component_kind)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:data.components`](data.md#obj-88852667414105f6)

<a id="obj-7da7aef295274530"></a>

- `exception_intervals_component_id_not_null` · `NOT NULL component_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-8e4e7beeb4027af1"></a>

- `exception_intervals_component_kind_check` · `CHECK ((component_kind = 'interval'::text))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-12b620ab80e30b64"></a>

- `exception_intervals_component_kind_not_null` · `NOT NULL component_kind` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-dcdb7be4551f7750"></a>

- `exception_intervals_effect_id_not_null` · `NOT NULL effect_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-6e506fd92d7e126e"></a>

- `exception_intervals_end_day_offset_check` · `CHECK ((end_day_offset = ANY (ARRAY[0, 1])))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-d3960e1be6e2a6cc"></a>

- `exception_intervals_end_day_offset_not_null` · `NOT NULL end_day_offset` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-46beabb5dfa6df90"></a>

- `exception_intervals_entity_id_not_null` · `NOT NULL entity_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-60663efed2b3eb6b"></a>

- `exception_intervals_opens_at_check` · `CHECK ((opens_at < '24:00:00'::time without time zone))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-78c9e7ed381f2ab8"></a>

- `exception_intervals_opens_at_not_null` · `NOT NULL opens_at` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-451097f8c5432c2b"></a>

- `exception_intervals_pkey` · `PRIMARY KEY (revision_id, component_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-08c66d9cec30efe1"></a>

- `exception_intervals_revision_id_effect_id_fkey` · `FOREIGN KEY (revision_id, effect_id) REFERENCES data.schedule_exception_effects(revision_id, component_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:data.schedule_exception_effects`](data.md#obj-0f1a0a934928c1c1)

<a id="obj-01e0fd373aa6a7a2"></a>

- `exception_intervals_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-8203c8d5c5427622"></a>

- `exception_intervals_revision_id_not_null` · `NOT NULL revision_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-011948cf9e714f43"></a>

- `exception_intervals_value_decision_id_not_null` · `NOT NULL value_decision_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-ffc30df7c2a2ea34"></a>

- `exception_intervals_value_decision_id_revision_id_entity_i_fkey` · `FOREIGN KEY (value_decision_id, revision_id, entity_id) REFERENCES governance.value_decisions(value_decision_id, revision_id, entity_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

<a id="obj-cf0596c5123b8ddc"></a>

- `exception_intervals_pkey` · `CREATE UNIQUE INDEX exception_intervals_pkey ON data.exception_intervals USING btree (revision_id, component_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-49999de9402c418b"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.exception_intervals FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-7dda599a19fa8d9b"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.exception_intervals FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-8f93247f87a43e38"></a>

### table `data.location_organizations`

**internal** · routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text) writes this object (inferred)

[002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `component_id` | `uuid` | no |  |
| `component_kind` | `text` | no | 'organization_role'::text |
| `organization_id` | `uuid` | no |  |
| `role_code` | `text` | no |  |
| `value_decision_id` | `uuid` | no |  |

<a id="obj-1c440a03be67cbaa"></a>

- `location_organizations_component_id_entity_id_component_ki_fkey` · `FOREIGN KEY (component_id, entity_id, component_kind) REFERENCES data.components(component_id, owner_entity_id, component_kind)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.components`](data.md#obj-88852667414105f6)

<a id="obj-6250f7c91c28d3ed"></a>

- `location_organizations_organization_id_fkey` · `FOREIGN KEY (organization_id) REFERENCES data.organizations(entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.organizations`](data.md#obj-dd45b14b89d1d13c)

<a id="obj-64f51800b2ec92a0"></a>

- `location_organizations_pkey` · `PRIMARY KEY (revision_id, component_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-6fdb962a7ed94f34"></a>

- `location_organizations_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-4ac49b3b0dae79e4"></a>

- `location_organizations_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES data.location_revisions(revision_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f)

<a id="obj-ddcc92ae4fd5aa54"></a>

- `location_organizations_value_decision_id_revision_id_entit_fkey` · `FOREIGN KEY (value_decision_id, revision_id, entity_id) REFERENCES governance.value_decisions(value_decision_id, revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

<a id="obj-094830530c99d516"></a>

- `service_organizations_component_id_not_null` · `NOT NULL component_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-6ca4be809826927d"></a>

- `service_organizations_component_kind_check` · `CHECK ((component_kind = 'organization_role'::text))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-74b724320cf0a474"></a>

- `service_organizations_component_kind_not_null` · `NOT NULL component_kind` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-a8d9b0b631bd7fbf"></a>

- `service_organizations_entity_id_not_null` · `NOT NULL entity_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-335878aef57e721b"></a>

- `service_organizations_organization_id_not_null` · `NOT NULL organization_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-d282d3667f613b7c"></a>

- `service_organizations_revision_id_not_null` · `NOT NULL revision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-2fafda2a4d6dd2d3"></a>

- `service_organizations_role_code_check` · `CHECK ((btrim(role_code) <> ''::text))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-6773454d4edd7f39"></a>

- `service_organizations_role_code_not_null` · `NOT NULL role_code` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-9ef0841e31fb61db"></a>

- `service_organizations_value_decision_id_not_null` · `NOT NULL value_decision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-859fe16c593445fa"></a>

- `location_organizations_pkey` · `CREATE UNIQUE INDEX location_organizations_pkey ON data.location_organizations USING btree (revision_id, component_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-0bd90835e5b53f74"></a>

- `content_binding` · `CREATE TRIGGER content_binding BEFORE INSERT ON data.location_organizations FOR EACH ROW EXECUTE FUNCTION governance.check_payload_content()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_payload_content()`](governance.md#obj-af0ee265b5d54e5d)

<a id="obj-03b953980fa9d0cc"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.location_organizations FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-55c59663b0b66ad2"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.location_organizations FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-2aaaa52b8937748f"></a>

### table `data.location_revisions`

**active** · app read `app/backend/api/community/local.py:70` · importer read `sync/db.py:181`

[002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `entity_kind` | `text` | no | 'location'::text |
| `name_content_id` | `uuid` | yes |  |
| `location_kind` | `text` | no |  |
| `latitude` | `double precision` | yes |  |
| `longitude` | `double precision` | yes |  |
| `coordinate_state` | `text` | no |  |
| `coordinate_decision_id` | `uuid` | yes |  |
| `selected_geocoding_result_id` | `uuid` | yes |  |
| `parent_location_id` | `uuid` | yes |  |
| `point` | `public.geometry(Point,4326)` | yes | generated  CASE     WHEN (longitude IS NOT NULL) THEN public.st_setsrid(public.st_makepoint(longitude, latitude), 4326)     ELSE NULL::public.geometry END |

<a id="obj-c58cd9cfd780194b"></a>

- `location_revisions_check` · `CHECK (((latitude IS NULL) = (longitude IS NULL)))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-c21844c5abf48d1c"></a>

- `location_revisions_check1` · `CHECK (((coordinate_state = 'unknown'::text) = (latitude IS NULL)))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-da90db1ceb9f1a4a"></a>

- `location_revisions_check2` · `CHECK ((parent_location_id IS DISTINCT FROM entity_id))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-5b9ac30beef84543"></a>

- `location_revisions_coordinate_decision_id_revision_id_enti_fkey` · `FOREIGN KEY (coordinate_decision_id, revision_id, entity_id) REFERENCES governance.value_decisions(value_decision_id, revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..1 children to 0..1 parent · [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

<a id="obj-a1145e2154cdbc69"></a>

- `location_revisions_coordinate_state_check` · `CHECK ((coordinate_state = ANY (ARRAY['known'::text, 'unknown'::text, 'uncertain'::text])))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-df6bd5641880ebac"></a>

- `location_revisions_coordinate_state_not_null` · `NOT NULL coordinate_state` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-8d2b561d1a72b718"></a>

- `location_revisions_entity_id_fkey` · `FOREIGN KEY (entity_id) REFERENCES data.locations(entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.locations`](data.md#obj-177aac8ba1b74225)

<a id="obj-4a10382ba404767e"></a>

- `location_revisions_entity_id_not_null` · `NOT NULL entity_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-b7ea1102bd061ca1"></a>

- `location_revisions_entity_kind_check` · `CHECK ((entity_kind = 'location'::text))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-af88e423097c100a"></a>

- `location_revisions_entity_kind_not_null` · `NOT NULL entity_kind` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-343238db4f76dcd0"></a>

- `location_revisions_latitude_check` · `CHECK (((latitude >= ('-90'::integer)::double precision) AND (latitude <= (90)::double precision)))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-dcd2e1b156a5a5a4"></a>

- `location_revisions_location_kind_not_null` · `NOT NULL location_kind` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-6ff23febef33ac56"></a>

- `location_revisions_longitude_check` · `CHECK (((longitude >= ('-180'::integer)::double precision) AND (longitude <= (180)::double precision)))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-354b7c37c1911a37"></a>

- `location_revisions_name_content_id_entity_id_fkey` · `FOREIGN KEY (name_content_id, entity_id) REFERENCES i18n.content_units(content_id, owner_entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 0..1 parent · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-9f79757d2935b6e7"></a>

- `location_revisions_parent_location_id_fkey` · `FOREIGN KEY (parent_location_id) REFERENCES data.locations(entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 0..1 parent · [`table:data.locations`](data.md#obj-177aac8ba1b74225)

<a id="obj-687effb916197569"></a>

- `location_revisions_pkey` · `PRIMARY KEY (revision_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-8fb62c655e609712"></a>

- `location_revisions_revision_id_entity_id_entity_kind_fkey` · `FOREIGN KEY (revision_id, entity_id, entity_kind) REFERENCES governance.entity_revisions(revision_id, entity_id, entity_kind)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..1 children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-1e32d88f4639483f"></a>

- `location_revisions_revision_id_not_null` · `NOT NULL revision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-8110450c734a2b2b"></a>

- `location_revisions_selected_geocoding_result_id_fkey` · `FOREIGN KEY (selected_geocoding_result_id) REFERENCES geo.geocoding_results(result_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 0..1 parent · [`table:geo.geocoding_results`](geo.md#obj-bae0e100edead7cb)

<a id="obj-e7b540f87cefb487"></a>

- `location_points` · `CREATE INDEX location_points ON data.location_revisions USING gist (point)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-796fa90345f07760"></a>

- `location_revisions_pkey` · `CREATE UNIQUE INDEX location_revisions_pkey ON data.location_revisions USING btree (revision_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-2a90f66fbcb0bba7"></a>

- `content_binding` · `CREATE TRIGGER content_binding BEFORE INSERT ON data.location_revisions FOR EACH ROW EXECUTE FUNCTION governance.check_payload_content()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_payload_content()`](governance.md#obj-af0ee265b5d54e5d)

<a id="obj-d001c83297e87a23"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.location_revisions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-371c2698a7618816"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.location_revisions FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-c0eb229b01001374"></a>

- `selected_coordinates` · `CREATE TRIGGER selected_coordinates BEFORE INSERT ON data.location_revisions FOR EACH ROW EXECUTE FUNCTION geo.check_selected_coordinates()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:geo.check_selected_coordinates()`](geo.md#obj-4cbf7df7cc5eaab8)

<a id="obj-177aac8ba1b74225"></a>

### table `data.locations`

**active** · app read `app/backend/api/moderation/places.py:22`

[001_foundation](../../../deploy/001_foundation.sql) → [002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `entity_id` | `uuid` | no |  |
| `entity_kind` | `text` | no | 'location'::text |

<a id="obj-05637d4ea15c23ec"></a>

- `locations_entity_id_entity_kind_fkey` · `FOREIGN KEY (entity_id, entity_kind) REFERENCES data.entities(entity_id, entity_kind)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..1 children to 1 parent · [`table:data.entities`](data.md#obj-b5b87aa5648d610e)

<a id="obj-4a86e58f27b9c00a"></a>

- `locations_entity_id_not_null` · `NOT NULL entity_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-6d27cc928aac0bf7"></a>

- `locations_entity_kind_check` · `CHECK ((entity_kind = 'location'::text))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-41d5813da34d4b88"></a>

- `locations_entity_kind_not_null` · `NOT NULL entity_kind` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-46fa136cc7ecb031"></a>

- `locations_pkey` · `PRIMARY KEY (entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-44586e81f19e6cdc"></a>

- `locations_pkey` · `CREATE UNIQUE INDEX locations_pkey ON data.locations USING btree (entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-10389ee1d59bf745"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.locations FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-922308535bb57df3"></a>

### table `data.offering_facts`

**internal** · routine:editorial.catalogue_field_evidence(text,uuid,uuid,uuid,uuid,jsonb,text,text) reads this object (inferred)

[042_offering_facts](../../../deploy/042_offering_facts.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `fact_id` | `uuid` | no |  |
| `kind` | `text` | no |  |
| `label` | `text` | no |  |
| `binding` | `text` | no |  |
| `relation` | `text` | no |  |
| `interval_id` | `uuid` | yes |  |
| `adoption_id` | `uuid` | yes |  |
| `term_id` | `uuid` | yes |  |
| `citation_id` | `uuid` | no |  |

<a id="obj-7717dc460918718a"></a>

- `offering_facts_binding_not_null` · `NOT NULL binding` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-b56cb5e54fe2d1b6"></a>

- `offering_facts_check` · `CHECK (((kind = 'interval'::text) = (interval_id IS NOT NULL)))` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-a894d92f8f1070a7"></a>

- `offering_facts_check1` · `CHECK ((((kind = 'contextual_category'::text) = (adoption_id IS NOT NULL)) AND ((adoption_id IS NULL) = (term_id IS NULL))))` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-e3ca35b468208d0c"></a>

- `offering_facts_check2` · `CHECK ((((kind = 'interval'::text) AND (binding = ANY (ARRAY['service'::text, 'course'::text, 'activity'::text, 'audience'::text, 'office'::text, 'unresolved'::text]))) OR ((kind = 'organization_mention'::text) AND (binding = 'unknown_role'::text)) OR ((kind = 'contextual_category'::text) AND (binding = 'reviewed_interpretation'::text))))` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-5edb95dfd804877d"></a>

- `offering_facts_citation_id_entity_id_fkey` · `FOREIGN KEY (citation_id, entity_id) REFERENCES editorial.offering_citations(citation_id, service_id)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)
  - 0..many children to 1 parent · [`table:editorial.offering_citations`](editorial.md#obj-d2398ccd9f1539ec)

<a id="obj-830f16c1f4748afd"></a>

- `offering_facts_citation_id_not_null` · `NOT NULL citation_id` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-3ec8c61cfe1cf7c5"></a>

- `offering_facts_entity_id_not_null` · `NOT NULL entity_id` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-4caa16abc17235de"></a>

- `offering_facts_fact_id_not_null` · `NOT NULL fact_id` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-422db0342bf69d96"></a>

- `offering_facts_kind_check` · `CHECK ((kind = ANY (ARRAY['interval'::text, 'organization_mention'::text, 'contextual_category'::text])))` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-725b2e793e8810fa"></a>

- `offering_facts_kind_not_null` · `NOT NULL kind` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-6a1c6712239562bd"></a>

- `offering_facts_label_check` · `CHECK (((length(btrim(label)) >= 1) AND (length(btrim(label)) <= 300)))` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-e266faa0c7a8368d"></a>

- `offering_facts_label_not_null` · `NOT NULL label` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-0e3652cb8c85680c"></a>

- `offering_facts_pkey` · `PRIMARY KEY (revision_id, fact_id)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-aee35e1e10308d33"></a>

- `offering_facts_relation_check` · `CHECK ((relation = ANY (ARRAY['supporting'::text, 'contextual'::text, 'contradicting'::text])))` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-55d6fb004c1bb750"></a>

- `offering_facts_relation_not_null` · `NOT NULL relation` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-0ee82d79163befe5"></a>

- `offering_facts_revision_id_adoption_id_term_id_fkey` · `FOREIGN KEY (revision_id, adoption_id, term_id) REFERENCES taxonomy.assignments(revision_id, adoption_id, term_id)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)
  - 0..many children to 0..1 parent · [`table:taxonomy.assignments`](taxonomy.md#obj-e96f0430435ae9c0)

<a id="obj-12e54226a8d50abd"></a>

- `offering_facts_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-7aad06878b260581"></a>

- `offering_facts_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES data.service_revisions(revision_id)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)
  - 0..many children to 1 parent · [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec)

<a id="obj-5ef73fda916a519f"></a>

- `offering_facts_revision_id_interval_id_fkey` · `FOREIGN KEY (revision_id, interval_id) REFERENCES data.schedule_intervals(revision_id, component_id)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)
  - 0..many children to 0..1 parent · [`table:data.schedule_intervals`](data.md#obj-29bc4769f87ca734)

<a id="obj-79f8678a3452582e"></a>

- `offering_facts_revision_id_not_null` · `NOT NULL revision_id` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-1ac0408f94561733"></a>

- `offering_facts_pkey` · `CREATE UNIQUE INDEX offering_facts_pkey ON data.offering_facts USING btree (revision_id, fact_id)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-307a2a9a8ec122c7"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.offering_facts FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [042_offering_facts](../../../deploy/042_offering_facts.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-0a0ec316e92c1b3b"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.offering_facts FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [042_offering_facts](../../../deploy/042_offering_facts.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-d741ff6450576cc2"></a>

### table `data.offering_matches`

**internal** · routine:governance.restore_revision(uuid,uuid,uuid,text) restores this object (registration)

[042_offering_facts](../../../deploy/042_offering_facts.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `other_service` | `uuid` | no |  |
| `decision` | `text` | no |  |
| `reason` | `text` | no |  |

<a id="obj-1a76d167e137e0c8"></a>

- `offering_matches_check` · `CHECK ((entity_id <> other_service))` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-4bea74d409b4c22b"></a>

- `offering_matches_decision_check` · `CHECK ((decision = ANY (ARRAY['merge_into'::text, 'keep_distinct'::text, 'defer'::text])))` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-a87c45e0b6f9be9e"></a>

- `offering_matches_decision_not_null` · `NOT NULL decision` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-fa39dd8bdac14a08"></a>

- `offering_matches_entity_id_not_null` · `NOT NULL entity_id` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-a5c7ca170875fc4b"></a>

- `offering_matches_other_service_fkey` · `FOREIGN KEY (other_service) REFERENCES data.services(entity_id)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)
  - 0..many children to 1 parent · [`table:data.services`](data.md#obj-39942f33aa814dd6)

<a id="obj-d3ea41459332d46a"></a>

- `offering_matches_other_service_not_null` · `NOT NULL other_service` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-e71bb7e7639c20a5"></a>

- `offering_matches_pkey` · `PRIMARY KEY (revision_id, other_service)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-8fc5591ebf1ba300"></a>

- `offering_matches_reason_check` · `CHECK (((length(btrim(reason)) >= 1) AND (length(btrim(reason)) <= 1000)))` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-0cb1c00f4acf647a"></a>

- `offering_matches_reason_not_null` · `NOT NULL reason` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-aa4f4979962901fb"></a>

- `offering_matches_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-48f29c5dcde90670"></a>

- `offering_matches_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES data.service_revisions(revision_id)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)
  - 0..many children to 1 parent · [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec)

<a id="obj-5efe565603d41898"></a>

- `offering_matches_revision_id_not_null` · `NOT NULL revision_id` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-483cd9caa218cb99"></a>

- `offering_matches_pkey` · `CREATE UNIQUE INDEX offering_matches_pkey ON data.offering_matches USING btree (revision_id, other_service)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-53a6200ccd59d701"></a>

- `offering_redirect_per_revision` · `CREATE UNIQUE INDEX offering_redirect_per_revision ON data.offering_matches USING btree (revision_id) WHERE (decision = 'merge_into'::text)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-cae4901402afd7ab"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.offering_matches FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [042_offering_facts](../../../deploy/042_offering_facts.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-ec51181130c587ba"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.offering_matches FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [042_offering_facts](../../../deploy/042_offering_facts.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-42a2cfe288941158"></a>

### table `data.organization_revisions`

**internal** · routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text) writes this object (inferred)

[002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `entity_kind` | `text` | no | 'organization'::text |
| `name_content_id` | `uuid` | yes |  |
| `description_content_id` | `uuid` | yes |  |
| `organization_type` | `text` | yes |  |
| `website` | `text` | yes |  |

<a id="obj-36156ac5b70fe782"></a>

- `organization_revisions_description_content_id_entity_id_fkey` · `FOREIGN KEY (description_content_id, entity_id) REFERENCES i18n.content_units(content_id, owner_entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 0..1 parent · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-41ba2bb14121af78"></a>

- `organization_revisions_entity_id_fkey` · `FOREIGN KEY (entity_id) REFERENCES data.organizations(entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.organizations`](data.md#obj-dd45b14b89d1d13c)

<a id="obj-f53cab47d634f39a"></a>

- `organization_revisions_entity_id_not_null` · `NOT NULL entity_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-cc0f939e4a58d796"></a>

- `organization_revisions_entity_kind_check` · `CHECK ((entity_kind = 'organization'::text))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-2a78728c4d87f228"></a>

- `organization_revisions_entity_kind_not_null` · `NOT NULL entity_kind` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-d8bf83bdc92e4deb"></a>

- `organization_revisions_name_content_id_entity_id_fkey` · `FOREIGN KEY (name_content_id, entity_id) REFERENCES i18n.content_units(content_id, owner_entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 0..1 parent · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-6de2fb42390a75f8"></a>

- `organization_revisions_pkey` · `PRIMARY KEY (revision_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-8f12d368698dee91"></a>

- `organization_revisions_revision_id_entity_id_entity_kind_fkey` · `FOREIGN KEY (revision_id, entity_id, entity_kind) REFERENCES governance.entity_revisions(revision_id, entity_id, entity_kind)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..1 children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-f45290914db3a8b5"></a>

- `organization_revisions_revision_id_not_null` · `NOT NULL revision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-ccb9ee676ed33d4a"></a>

- `organization_revisions_pkey` · `CREATE UNIQUE INDEX organization_revisions_pkey ON data.organization_revisions USING btree (revision_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-e2ae0617d5237a0f"></a>

- `content_binding` · `CREATE TRIGGER content_binding BEFORE INSERT ON data.organization_revisions FOR EACH ROW EXECUTE FUNCTION governance.check_payload_content()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_payload_content()`](governance.md#obj-af0ee265b5d54e5d)

<a id="obj-960265d2e17565c7"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.organization_revisions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-9be55b5a9d27efb0"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.organization_revisions FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-dd45b14b89d1d13c"></a>

### table `data.organizations`

**active** · app read `app/backend/api/preparations/organizations.py:12`

[001_foundation](../../../deploy/001_foundation.sql) → [002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `entity_id` | `uuid` | no |  |
| `entity_kind` | `text` | no | 'organization'::text |

<a id="obj-8e94fe582796845f"></a>

- `organizations_entity_id_entity_kind_fkey` · `FOREIGN KEY (entity_id, entity_kind) REFERENCES data.entities(entity_id, entity_kind)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..1 children to 1 parent · [`table:data.entities`](data.md#obj-b5b87aa5648d610e)

<a id="obj-5bb0cb0dac25d6ca"></a>

- `organizations_entity_id_not_null` · `NOT NULL entity_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-cffe9d77e1c2441f"></a>

- `organizations_entity_kind_check` · `CHECK ((entity_kind = 'organization'::text))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-75d7a22922a2312a"></a>

- `organizations_entity_kind_not_null` · `NOT NULL entity_kind` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-2567daadf16f939e"></a>

- `organizations_pkey` · `PRIMARY KEY (entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-58244616000ab892"></a>

- `organizations_pkey` · `CREATE UNIQUE INDEX organizations_pkey ON data.organizations USING btree (entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-6d4f936440e1e526"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.organizations FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-bf1a6abfac4dfb01"></a>

### table `data.schedule_calendar_links`

**internal** · routine:governance.restore_revision(uuid,uuid,uuid,text) restores this object (registration)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `schedule_id` | `uuid` | no |  |
| `calendar_id` | `uuid` | no |  |

<a id="obj-a97d71a5e855bfa1"></a>

- `schedule_calendar_links_calendar_id_fkey` · `FOREIGN KEY (calendar_id) REFERENCES governance.exception_calendars(calendar_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:governance.exception_calendars`](governance.md#obj-844287a05c4cc125)

<a id="obj-5c43814825b16014"></a>

- `schedule_calendar_links_calendar_id_not_null` · `NOT NULL calendar_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-96f743ec4139bcb2"></a>

- `schedule_calendar_links_pkey` · `PRIMARY KEY (revision_id, schedule_id, calendar_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-3e5bdd28f42c2ab9"></a>

- `schedule_calendar_links_revision_id_not_null` · `NOT NULL revision_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-cf757b70d00c2d67"></a>

- `schedule_calendar_links_revision_id_schedule_id_fkey` · `FOREIGN KEY (revision_id, schedule_id) REFERENCES data.schedules(revision_id, component_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:data.schedules`](data.md#obj-2c0bcf50e4ec29b5)

<a id="obj-6919d35b4e2446d9"></a>

- `schedule_calendar_links_schedule_id_not_null` · `NOT NULL schedule_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-325009f3d207d51e"></a>

- `schedule_calendar_links_pkey` · `CREATE UNIQUE INDEX schedule_calendar_links_pkey ON data.schedule_calendar_links USING btree (revision_id, schedule_id, calendar_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-a123219a8b741c0f"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.schedule_calendar_links FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-865385593842d26e"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.schedule_calendar_links FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-a821d66332b83fed"></a>

### table `data.schedule_days`

**internal** · routine:governance.restore_revision(uuid,uuid,uuid,text) restores this object (registration)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `schedule_id` | `uuid` | no |  |
| `iso_weekday` | `smallint` | no |  |
| `day_state` | `text` | no |  |
| `completeness` | `text` | no |  |

<a id="obj-abaef2f9c06ab443"></a>

- `schedule_days_completeness_check` · `CHECK ((completeness = ANY (ARRAY['complete'::text, 'partial'::text, 'unknown'::text])))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-db24042a7bd4dc39"></a>

- `schedule_days_completeness_not_null` · `NOT NULL completeness` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-a1131448be4f9f9c"></a>

- `schedule_days_day_state_check` · `CHECK ((day_state = ANY (ARRAY['intervals'::text, 'closed'::text, 'unknown'::text])))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-0e8ac16506ab1ee3"></a>

- `schedule_days_day_state_not_null` · `NOT NULL day_state` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-63a3e453752f86eb"></a>

- `schedule_days_iso_weekday_check` · `CHECK (((iso_weekday >= 1) AND (iso_weekday <= 7)))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-9ac259356b683970"></a>

- `schedule_days_iso_weekday_not_null` · `NOT NULL iso_weekday` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-93deb5a9561ed2dd"></a>

- `schedule_days_pkey` · `PRIMARY KEY (revision_id, schedule_id, iso_weekday)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-68575051fd2a8e81"></a>

- `schedule_days_revision_id_not_null` · `NOT NULL revision_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-fb88b39df17dcb57"></a>

- `schedule_days_revision_id_schedule_id_fkey` · `FOREIGN KEY (revision_id, schedule_id) REFERENCES data.schedules(revision_id, component_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:data.schedules`](data.md#obj-2c0bcf50e4ec29b5)

<a id="obj-6080c6bd2b9ce2b5"></a>

- `schedule_days_schedule_id_not_null` · `NOT NULL schedule_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-72d1f233e1cf25d9"></a>

- `schedule_days_pkey` · `CREATE UNIQUE INDEX schedule_days_pkey ON data.schedule_days USING btree (revision_id, schedule_id, iso_weekday)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-d5e8dbe21c8e4e98"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.schedule_days FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-7ebc2c4a748ecf98"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.schedule_days FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-0f1a0a934928c1c1"></a>

### table `data.schedule_exception_effects`

**internal** · routine:governance.restore_revision(uuid,uuid,uuid,text) restores this object (registration)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `component_id` | `uuid` | no |  |
| `component_kind` | `text` | no | 'exception_effect'::text |
| `schedule_id` | `uuid` | no |  |
| `calendar_id` | `uuid` | no |  |
| `event_version_id` | `uuid` | no |  |
| `effect_kind` | `text` | no |  |
| `value_decision_id` | `uuid` | no |  |

<a id="obj-d64b80a3a6abc0ca"></a>

- `schedule_exception_effects_calendar_id_not_null` · `NOT NULL calendar_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-669d9c74a0a544c9"></a>

- `schedule_exception_effects_component_id_entity_id_componen_fkey` · `FOREIGN KEY (component_id, entity_id, component_kind) REFERENCES data.components(component_id, owner_entity_id, component_kind)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:data.components`](data.md#obj-88852667414105f6)

<a id="obj-434c698275d46592"></a>

- `schedule_exception_effects_component_id_not_null` · `NOT NULL component_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-a3912dfaca1c1bb5"></a>

- `schedule_exception_effects_component_kind_check` · `CHECK ((component_kind = 'exception_effect'::text))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-6009222d0175f56d"></a>

- `schedule_exception_effects_component_kind_not_null` · `NOT NULL component_kind` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-85f17ae5e32fe6d5"></a>

- `schedule_exception_effects_effect_kind_check` · `CHECK ((effect_kind = ANY (ARRAY['closed'::text, 'replace'::text, 'add'::text])))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-07ca0b2334bf2641"></a>

- `schedule_exception_effects_effect_kind_not_null` · `NOT NULL effect_kind` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-eb815301fd23af44"></a>

- `schedule_exception_effects_entity_id_not_null` · `NOT NULL entity_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-8e4dd75d2bceaad5"></a>

- `schedule_exception_effects_event_version_id_calendar_id_fkey` · `FOREIGN KEY (event_version_id, calendar_id) REFERENCES governance.calendar_event_versions(revision_id, calendar_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:governance.calendar_event_versions`](governance.md#obj-deeca3ce760b4fff)

<a id="obj-3f6fbd9a805c34e8"></a>

- `schedule_exception_effects_event_version_id_not_null` · `NOT NULL event_version_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-194bf423dde46f5c"></a>

- `schedule_exception_effects_pkey` · `PRIMARY KEY (revision_id, component_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-48177274912a5c98"></a>

- `schedule_exception_effects_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-4a938026aa6b5852"></a>

- `schedule_exception_effects_revision_id_not_null` · `NOT NULL revision_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-b02e2e7de298fbdc"></a>

- `schedule_exception_effects_revision_id_schedule_id_calenda_fkey` · `FOREIGN KEY (revision_id, schedule_id, calendar_id) REFERENCES data.schedule_calendar_links(revision_id, schedule_id, calendar_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:data.schedule_calendar_links`](data.md#obj-bf1a6abfac4dfb01)

<a id="obj-abb52b66cce6ddf4"></a>

- `schedule_exception_effects_revision_id_schedule_id_event_ve_key` · `UNIQUE (revision_id, schedule_id, event_version_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-7ebeac4210e7d0a3"></a>

- `schedule_exception_effects_schedule_id_not_null` · `NOT NULL schedule_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-7fbdeaadb746beca"></a>

- `schedule_exception_effects_value_decision_id_not_null` · `NOT NULL value_decision_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-e47ea3f1f7254adb"></a>

- `schedule_exception_effects_value_decision_id_revision_id_e_fkey` · `FOREIGN KEY (value_decision_id, revision_id, entity_id) REFERENCES governance.value_decisions(value_decision_id, revision_id, entity_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

<a id="obj-2e57d7105df5e6bb"></a>

- `schedule_exception_effects_pkey` · `CREATE UNIQUE INDEX schedule_exception_effects_pkey ON data.schedule_exception_effects USING btree (revision_id, component_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-92a36c98f21234e4"></a>

- `schedule_exception_effects_revision_id_schedule_id_event_ve_key` · `CREATE UNIQUE INDEX schedule_exception_effects_revision_id_schedule_id_event_ve_key ON data.schedule_exception_effects USING btree (revision_id, schedule_id, event_version_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-66bee2de04b84939"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.schedule_exception_effects FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-4da0a847814491bf"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.schedule_exception_effects FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-29bc4769f87ca734"></a>

### table `data.schedule_intervals`

**internal** · routine:editorial.catalogue_field_evidence(text,uuid,uuid,uuid,uuid,jsonb,text,text) reads this object (inferred)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `component_id` | `uuid` | no |  |
| `component_kind` | `text` | no | 'interval'::text |
| `schedule_id` | `uuid` | no |  |
| `iso_weekday` | `smallint` | no |  |
| `opens_at` | `time without time zone` | no |  |
| `closes_at` | `time without time zone` | no |  |
| `end_day_offset` | `smallint` | no | 0 |
| `value_decision_id` | `uuid` | no |  |

<a id="obj-0e80ec127f22e898"></a>

- `schedule_intervals_check` · `CHECK ((((end_day_offset = 0) AND (closes_at > opens_at)) OR ((end_day_offset = 1) AND (closes_at <= opens_at))))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-e02bdaed9a937779"></a>

- `schedule_intervals_closes_at_check` · `CHECK ((closes_at < '24:00:00'::time without time zone))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-e69fe3d99a9da83a"></a>

- `schedule_intervals_closes_at_not_null` · `NOT NULL closes_at` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-ce3fe07274a23a77"></a>

- `schedule_intervals_component_id_entity_id_component_kind_fkey` · `FOREIGN KEY (component_id, entity_id, component_kind) REFERENCES data.components(component_id, owner_entity_id, component_kind)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:data.components`](data.md#obj-88852667414105f6)

<a id="obj-8fc9a75fd40f25d9"></a>

- `schedule_intervals_component_id_not_null` · `NOT NULL component_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-b203094ea387ff41"></a>

- `schedule_intervals_component_kind_check` · `CHECK ((component_kind = 'interval'::text))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-722213305a4cc88e"></a>

- `schedule_intervals_component_kind_not_null` · `NOT NULL component_kind` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-6d8f85baedcfbdcd"></a>

- `schedule_intervals_end_day_offset_check` · `CHECK ((end_day_offset = ANY (ARRAY[0, 1])))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-76604c2edb9b4c0e"></a>

- `schedule_intervals_end_day_offset_not_null` · `NOT NULL end_day_offset` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-74dfebc4f837fa35"></a>

- `schedule_intervals_entity_id_not_null` · `NOT NULL entity_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-c144f405a72c3384"></a>

- `schedule_intervals_iso_weekday_not_null` · `NOT NULL iso_weekday` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-073d641c2e759194"></a>

- `schedule_intervals_opens_at_check` · `CHECK ((opens_at < '24:00:00'::time without time zone))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-dd5d5d6e3e305683"></a>

- `schedule_intervals_opens_at_not_null` · `NOT NULL opens_at` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-22ba15434616a368"></a>

- `schedule_intervals_pkey` · `PRIMARY KEY (revision_id, component_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-7e52a3570052f64e"></a>

- `schedule_intervals_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-21c2a3f0b75aab1a"></a>

- `schedule_intervals_revision_id_not_null` · `NOT NULL revision_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-13dd0e9e3a1b788c"></a>

- `schedule_intervals_revision_id_schedule_id_iso_weekday_fkey` · `FOREIGN KEY (revision_id, schedule_id, iso_weekday) REFERENCES data.schedule_days(revision_id, schedule_id, iso_weekday)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:data.schedule_days`](data.md#obj-a821d66332b83fed)

<a id="obj-8024422ff20ff18d"></a>

- `schedule_intervals_schedule_id_not_null` · `NOT NULL schedule_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-295c8a4d1054aa84"></a>

- `schedule_intervals_value_decision_id_not_null` · `NOT NULL value_decision_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-e260adc64437528e"></a>

- `schedule_intervals_value_decision_id_revision_id_entity_id_fkey` · `FOREIGN KEY (value_decision_id, revision_id, entity_id) REFERENCES governance.value_decisions(value_decision_id, revision_id, entity_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

<a id="obj-3f30c4d51a224fb9"></a>

- `schedule_intervals_pkey` · `CREATE UNIQUE INDEX schedule_intervals_pkey ON data.schedule_intervals USING btree (revision_id, component_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-5ba1ab9426e495cb"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.schedule_intervals FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-396c9f569241d87e"></a>

- `interval_semantics` · `CREATE TRIGGER interval_semantics BEFORE INSERT ON data.schedule_intervals FOR EACH ROW EXECUTE FUNCTION governance.check_schedule_interval()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.check_schedule_interval()`](governance.md#obj-1006faa1465a4628)

<a id="obj-1c97656a0021efd6"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.schedule_intervals FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-2c0bcf50e4ec29b5"></a>

### table `data.schedules`

**internal** · routine:governance.restore_revision(uuid,uuid,uuid,text) restores this object (registration)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `component_id` | `uuid` | no |  |
| `component_kind` | `text` | no | 'schedule'::text |
| `scope_code` | `text` | no |  |
| `contact_component_id` | `uuid` | yes |  |
| `timezone_name` | `text` | no |  |
| `valid_from` | `date` | yes |  |
| `valid_until` | `date` | yes |  |
| `completeness` | `text` | no |  |
| `value_decision_id` | `uuid` | no |  |

<a id="obj-006fc7570f0f53ff"></a>

- `schedules_check` · `CHECK (((scope_code = 'contact'::text) = (contact_component_id IS NOT NULL)))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-3cbfe9e5d17b5a01"></a>

- `schedules_check1` · `CHECK (((valid_until IS NULL) OR (valid_from IS NULL) OR (valid_until >= valid_from)))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-08a63f3a3ee99331"></a>

- `schedules_completeness_check` · `CHECK ((completeness = ANY (ARRAY['complete'::text, 'partial'::text, 'unknown'::text])))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-9350ab06392a8de2"></a>

- `schedules_completeness_not_null` · `NOT NULL completeness` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-f499972bcd2f7851"></a>

- `schedules_component_id_entity_id_component_kind_fkey` · `FOREIGN KEY (component_id, entity_id, component_kind) REFERENCES data.components(component_id, owner_entity_id, component_kind)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:data.components`](data.md#obj-88852667414105f6)

<a id="obj-5f3674647b3e3c80"></a>

- `schedules_component_id_not_null` · `NOT NULL component_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-e55e339be5b62a2c"></a>

- `schedules_component_kind_check` · `CHECK ((component_kind = 'schedule'::text))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-e311bde86bf1291e"></a>

- `schedules_component_kind_not_null` · `NOT NULL component_kind` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-7440e0f4327d0f29"></a>

- `schedules_entity_id_not_null` · `NOT NULL entity_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-1126c0b1f2cc802b"></a>

- `schedules_pkey` · `PRIMARY KEY (revision_id, component_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-42661f2a37222af1"></a>

- `schedules_revision_id_contact_component_id_fkey` · `FOREIGN KEY (revision_id, contact_component_id) REFERENCES data.contact_entries(revision_id, component_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 0..1 parent · [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f)

<a id="obj-6eba94b5a4c76326"></a>

- `schedules_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-5205e0fc243c2ed9"></a>

- `schedules_revision_id_not_null` · `NOT NULL revision_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-512b1d144d11d5e6"></a>

- `schedules_scope_code_check` · `CHECK ((scope_code = ANY (ARRAY['service'::text, 'intake'::text, 'contact'::text])))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-432c84516868f36a"></a>

- `schedules_scope_code_not_null` · `NOT NULL scope_code` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-9a3c7bbce843a02c"></a>

- `schedules_timezone_name_not_null` · `NOT NULL timezone_name` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-927af69d77bf0043"></a>

- `schedules_value_decision_id_not_null` · `NOT NULL value_decision_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-92967737c9a61a67"></a>

- `schedules_value_decision_id_revision_id_entity_id_fkey` · `FOREIGN KEY (value_decision_id, revision_id, entity_id) REFERENCES governance.value_decisions(value_decision_id, revision_id, entity_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

<a id="obj-50601126ab3cf8d1"></a>

- `schedules_pkey` · `CREATE UNIQUE INDEX schedules_pkey ON data.schedules USING btree (revision_id, component_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-5135406c378c4a19"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.schedules FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-07f9bdea5634ebec"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.schedules FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-ac6fbd46b4aed89c"></a>

- `schedule_semantics` · `CREATE TRIGGER schedule_semantics BEFORE INSERT ON data.schedules FOR EACH ROW EXECUTE FUNCTION governance.check_schedule()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.check_schedule()`](governance.md#obj-41ef6789412cf431)

<a id="obj-c9980143a59fc6c1"></a>

### table `data.service_contact_links`

**active** · importer read `sync/db.py:184`

[002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `component_id` | `uuid` | no |  |
| `component_kind` | `text` | no | 'contact_link'::text |
| `target_entity_id` | `uuid` | no |  |
| `target_contact_component_id` | `uuid` | no |  |
| `target_component_kind` | `text` | no | 'contact'::text |
| `purpose_code` | `text` | yes |  |
| `label_content_id` | `uuid` | yes |  |
| `value_decision_id` | `uuid` | no |  |

<a id="obj-056f937f0610e4e7"></a>

- `service_contact_links_component_id_entity_id_component_kin_fkey` · `FOREIGN KEY (component_id, entity_id, component_kind) REFERENCES data.components(component_id, owner_entity_id, component_kind)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.components`](data.md#obj-88852667414105f6)

<a id="obj-8b6646db32bce723"></a>

- `service_contact_links_component_id_not_null` · `NOT NULL component_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-9da4ee98742fa409"></a>

- `service_contact_links_component_kind_check` · `CHECK ((component_kind = 'contact_link'::text))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-877a8d964ab0db89"></a>

- `service_contact_links_component_kind_not_null` · `NOT NULL component_kind` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-6da7365c72789802"></a>

- `service_contact_links_entity_id_not_null` · `NOT NULL entity_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-248b8d39c7353ff0"></a>

- `service_contact_links_label_content_id_entity_id_fkey` · `FOREIGN KEY (label_content_id, entity_id) REFERENCES i18n.content_units(content_id, owner_entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 0..1 parent · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-20ba8ecae4778dc5"></a>

- `service_contact_links_pkey` · `PRIMARY KEY (revision_id, component_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-632c2f1982b4023d"></a>

- `service_contact_links_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-a3b4dd6c54fab6cb"></a>

- `service_contact_links_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES data.service_revisions(revision_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec)

<a id="obj-2627dde4706885a0"></a>

- `service_contact_links_revision_id_not_null` · `NOT NULL revision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-a57368cb97432ae9"></a>

- `service_contact_links_target_component_kind_check` · `CHECK ((target_component_kind = 'contact'::text))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-e3d74afa4ebf48f2"></a>

- `service_contact_links_target_component_kind_not_null` · `NOT NULL target_component_kind` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-510f25f035d86522"></a>

- `service_contact_links_target_contact_component_id_not_null` · `NOT NULL target_contact_component_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-3f8fc0822503ba93"></a>

- `service_contact_links_target_contact_component_id_target_e_fkey` · `FOREIGN KEY (target_contact_component_id, target_entity_id, target_component_kind) REFERENCES data.components(component_id, owner_entity_id, component_kind)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.components`](data.md#obj-88852667414105f6)

<a id="obj-dcf4b8d348aecfe0"></a>

- `service_contact_links_target_entity_id_not_null` · `NOT NULL target_entity_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-b1b2f8c78723c6da"></a>

- `service_contact_links_value_decision_id_not_null` · `NOT NULL value_decision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-23dab843aab943ea"></a>

- `service_contact_links_value_decision_id_revision_id_entity_fkey` · `FOREIGN KEY (value_decision_id, revision_id, entity_id) REFERENCES governance.value_decisions(value_decision_id, revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

<a id="obj-a158a024862a1973"></a>

- `service_contact_links_pkey` · `CREATE UNIQUE INDEX service_contact_links_pkey ON data.service_contact_links USING btree (revision_id, component_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-a24bfc53a8dbf5a1"></a>

- `content_binding` · `CREATE TRIGGER content_binding BEFORE INSERT ON data.service_contact_links FOR EACH ROW EXECUTE FUNCTION governance.check_payload_content()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_payload_content()`](governance.md#obj-af0ee265b5d54e5d)

<a id="obj-a188c3e4e425108d"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.service_contact_links FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-cb347f89af0eb022"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.service_contact_links FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-65bad7e8c3b8caf9"></a>

### table `data.service_languages`

**internal** · routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text) writes this object (inferred)

[002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `language_code` | `text` | no |  |
| `availability_kind` | `text` | no |  |
| `note_content_id` | `uuid` | yes |  |
| `value_decision_id` | `uuid` | no |  |

<a id="obj-75a4f77cfe1e511c"></a>

- `service_languages_availability_kind_check` · `CHECK ((availability_kind = ANY (ARRAY['spoken'::text, 'interpreted'::text])))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-42f473b82552b493"></a>

- `service_languages_availability_kind_not_null` · `NOT NULL availability_kind` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-42e75832878828c8"></a>

- `service_languages_entity_id_not_null` · `NOT NULL entity_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-368bed601908a5aa"></a>

- `service_languages_language_code_not_null` · `NOT NULL language_code` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-846bcea12214c634"></a>

- `service_languages_note_content_id_entity_id_fkey` · `FOREIGN KEY (note_content_id, entity_id) REFERENCES i18n.content_units(content_id, owner_entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 0..1 parent · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-854818c5cbc604e8"></a>

- `service_languages_pkey` · `PRIMARY KEY (revision_id, language_code, availability_kind)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-e2dd7a8002747d1e"></a>

- `service_languages_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-0a9b81510b24782e"></a>

- `service_languages_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES data.service_revisions(revision_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec)

<a id="obj-8b2132b2c13e63da"></a>

- `service_languages_revision_id_not_null` · `NOT NULL revision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-8ba19ae0d53318d0"></a>

- `service_languages_value_decision_id_not_null` · `NOT NULL value_decision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-b5be406df1ca6f5c"></a>

- `service_languages_value_decision_id_revision_id_entity_id_fkey` · `FOREIGN KEY (value_decision_id, revision_id, entity_id) REFERENCES governance.value_decisions(value_decision_id, revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

<a id="obj-a9e72b3d1a980ef6"></a>

- `service_languages_pkey` · `CREATE UNIQUE INDEX service_languages_pkey ON data.service_languages USING btree (revision_id, language_code, availability_kind)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-4a19bf6e65020503"></a>

- `content_binding` · `CREATE TRIGGER content_binding BEFORE INSERT ON data.service_languages FOR EACH ROW EXECUTE FUNCTION governance.check_payload_content()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_payload_content()`](governance.md#obj-af0ee265b5d54e5d)

<a id="obj-6946c83b5674f9e7"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.service_languages FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-27cb2771ed8050cc"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.service_languages FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-ef045402313d3b0e"></a>

### table `data.service_organizations`

**active** · app read `app/backend/api/community/publication.py:24`

[002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `component_id` | `uuid` | no |  |
| `component_kind` | `text` | no | 'organization_role'::text |
| `organization_id` | `uuid` | no |  |
| `role_code` | `text` | no |  |
| `value_decision_id` | `uuid` | no |  |

<a id="obj-7f94c8b29230728d"></a>

- `service_organizations_component_id_entity_id_component_kin_fkey` · `FOREIGN KEY (component_id, entity_id, component_kind) REFERENCES data.components(component_id, owner_entity_id, component_kind)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.components`](data.md#obj-88852667414105f6)

<a id="obj-24ce26666d02d304"></a>

- `service_organizations_component_id_not_null` · `NOT NULL component_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-397bfd4731571ab7"></a>

- `service_organizations_component_kind_check` · `CHECK ((component_kind = 'organization_role'::text))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-3d169f6b2354ca89"></a>

- `service_organizations_component_kind_not_null` · `NOT NULL component_kind` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-fe18201effe8b599"></a>

- `service_organizations_entity_id_not_null` · `NOT NULL entity_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-171c203386ae477c"></a>

- `service_organizations_organization_id_fkey` · `FOREIGN KEY (organization_id) REFERENCES data.organizations(entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.organizations`](data.md#obj-dd45b14b89d1d13c)

<a id="obj-3420fcef2e5c03d0"></a>

- `service_organizations_organization_id_not_null` · `NOT NULL organization_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-6d9cc42b3fdc4944"></a>

- `service_organizations_pkey` · `PRIMARY KEY (revision_id, component_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-0585cc812b69763d"></a>

- `service_organizations_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-75f3fecdfe3fb2a6"></a>

- `service_organizations_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES data.service_revisions(revision_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec)

<a id="obj-919d962ef58ee3e5"></a>

- `service_organizations_revision_id_not_null` · `NOT NULL revision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-11545948e61af2bc"></a>

- `service_organizations_role_code_check` · `CHECK ((btrim(role_code) <> ''::text))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-d9c6e8c613855bc8"></a>

- `service_organizations_role_code_not_null` · `NOT NULL role_code` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-572a62322f3ab32c"></a>

- `service_organizations_value_decision_id_not_null` · `NOT NULL value_decision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-34b13d5c0498b57d"></a>

- `service_organizations_value_decision_id_revision_id_entity_fkey` · `FOREIGN KEY (value_decision_id, revision_id, entity_id) REFERENCES governance.value_decisions(value_decision_id, revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

<a id="obj-160d1799115b2160"></a>

- `service_organizations_pkey` · `CREATE UNIQUE INDEX service_organizations_pkey ON data.service_organizations USING btree (revision_id, component_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-30d9892d0b5b133f"></a>

- `content_binding` · `CREATE TRIGGER content_binding BEFORE INSERT ON data.service_organizations FOR EACH ROW EXECUTE FUNCTION governance.check_payload_content()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_payload_content()`](governance.md#obj-af0ee265b5d54e5d)

<a id="obj-ab36d7e35d562b4e"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.service_organizations FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-f12e2c32c3960858"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.service_organizations FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-3d3aa4863366ff99"></a>

### table `data.service_place_details`

**internal** · routine:editorial.catalogue_detail(text,uuid,uuid,jsonb,text) reads this object (inferred)

[115_preparation_sites](../../../deploy/115_preparation_sites.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `component_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `location_revision_id` | `uuid` | yes |  |
| `specific` | `jsonb` | no | '{}'::jsonb |

<a id="obj-e6b64acebf01120e"></a>

- `service_place_details_component_id_not_null` · `NOT NULL component_id` · [115_preparation_sites](../../../deploy/115_preparation_sites.sql)

<a id="obj-95d82574e9b51924"></a>

- `service_place_details_entity_id_not_null` · `NOT NULL entity_id` · [115_preparation_sites](../../../deploy/115_preparation_sites.sql)

<a id="obj-cec85e8a0d2699d7"></a>

- `service_place_details_location_revision_id_fkey` · `FOREIGN KEY (location_revision_id) REFERENCES data.location_revisions(revision_id)` · [115_preparation_sites](../../../deploy/115_preparation_sites.sql)
  - 0..many children to 0..1 parent · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f)

<a id="obj-579168c01eda65ef"></a>

- `service_place_details_pkey` · `PRIMARY KEY (revision_id, component_id)` · [115_preparation_sites](../../../deploy/115_preparation_sites.sql)

<a id="obj-4848f56cbb486335"></a>

- `service_place_details_revision_id_component_id_fkey` · `FOREIGN KEY (revision_id, component_id) REFERENCES data.service_places(revision_id, component_id)` · [115_preparation_sites](../../../deploy/115_preparation_sites.sql)
  - 0..1 children to 1 parent · [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a)

<a id="obj-43d1d8abc792bb8f"></a>

- `service_place_details_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [115_preparation_sites](../../../deploy/115_preparation_sites.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-60b9aefe3249840b"></a>

- `service_place_details_revision_id_not_null` · `NOT NULL revision_id` · [115_preparation_sites](../../../deploy/115_preparation_sites.sql)

<a id="obj-04c675f5f84763ed"></a>

- `service_place_details_specific_check` · `CHECK ((jsonb_typeof(specific) = 'object'::text))` · [115_preparation_sites](../../../deploy/115_preparation_sites.sql)

<a id="obj-0b78fe9e4c30a05f"></a>

- `service_place_details_specific_not_null` · `NOT NULL specific` · [115_preparation_sites](../../../deploy/115_preparation_sites.sql)

<a id="obj-2392ea453d02ae79"></a>

- `service_place_details_pkey` · `CREATE UNIQUE INDEX service_place_details_pkey ON data.service_place_details USING btree (revision_id, component_id)` · [115_preparation_sites](../../../deploy/115_preparation_sites.sql)

<a id="obj-256456821425fb48"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.service_place_details FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [115_preparation_sites](../../../deploy/115_preparation_sites.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-a9ead734ce22e165"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.service_place_details FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [115_preparation_sites](../../../deploy/115_preparation_sites.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-567f6b8d9b8e6a4a"></a>

### table `data.service_places`

**active** · app read `app/backend/api/community/catalogue.py:56` · importer read `sync/db.py:182`

[002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `component_id` | `uuid` | no |  |
| `component_kind` | `text` | no | 'place'::text |
| `location_id` | `uuid` | yes |  |
| `territory_id` | `uuid` | yes |  |
| `area_description_content_id` | `uuid` | yes |  |
| `value_decision_id` | `uuid` | no |  |

<a id="obj-c754e24c6034e4be"></a>

- `service_places_area_description_content_id_entity_id_fkey` · `FOREIGN KEY (area_description_content_id, entity_id) REFERENCES i18n.content_units(content_id, owner_entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 0..1 parent · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-238ea5a187dc6866"></a>

- `service_places_check` · `CHECK (((location_id IS NOT NULL) <> (area_description_content_id IS NOT NULL)))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-7fabc5a302c3b67e"></a>

- `service_places_component_id_entity_id_component_kind_fkey` · `FOREIGN KEY (component_id, entity_id, component_kind) REFERENCES data.components(component_id, owner_entity_id, component_kind)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.components`](data.md#obj-88852667414105f6)

<a id="obj-a285861fd3075e6c"></a>

- `service_places_component_id_not_null` · `NOT NULL component_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-9298b28115294552"></a>

- `service_places_component_kind_check` · `CHECK ((component_kind = 'place'::text))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-eebadf688b6c4dcf"></a>

- `service_places_component_kind_not_null` · `NOT NULL component_kind` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-b9585ffe22537b6a"></a>

- `service_places_entity_id_not_null` · `NOT NULL entity_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-b8ab68c936f2daf3"></a>

- `service_places_location_id_fkey` · `FOREIGN KEY (location_id) REFERENCES data.locations(entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 0..1 parent · [`table:data.locations`](data.md#obj-177aac8ba1b74225)

<a id="obj-3af1cc153bae15c0"></a>

- `service_places_pkey` · `PRIMARY KEY (revision_id, component_id)` · [115_preparation_sites](../../../deploy/115_preparation_sites.sql)

<a id="obj-95af7f19b1b0d62f"></a>

- `service_places_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-31011fd6a26a68eb"></a>

- `service_places_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES data.service_revisions(revision_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec)

<a id="obj-30046b0f391ef98b"></a>

- `service_places_revision_id_not_null` · `NOT NULL revision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-1bd4c046a77f200a"></a>

- `service_places_territory_id_fkey` · `FOREIGN KEY (territory_id) REFERENCES geo.territories(entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 0..1 parent · [`table:geo.territories`](geo.md#obj-c8a6078affd5e5db)

<a id="obj-c4dae1f31f58d996"></a>

- `service_places_value_decision_id_not_null` · `NOT NULL value_decision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-9e7efa13df803530"></a>

- `service_places_value_decision_id_revision_id_entity_id_fkey` · `FOREIGN KEY (value_decision_id, revision_id, entity_id) REFERENCES governance.value_decisions(value_decision_id, revision_id, entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

<a id="obj-2ea7cd0cad60ff57"></a>

- `service_places_pkey` · `CREATE UNIQUE INDEX service_places_pkey ON data.service_places USING btree (revision_id, component_id)` · [115_preparation_sites](../../../deploy/115_preparation_sites.sql)

<a id="obj-5723741eca369c75"></a>

- `content_binding` · `CREATE TRIGGER content_binding BEFORE INSERT ON data.service_places FOR EACH ROW EXECUTE FUNCTION governance.check_payload_content()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_payload_content()`](governance.md#obj-af0ee265b5d54e5d)

<a id="obj-1f92f9e59a52df8f"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.service_places FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-173a6795c03bbc0d"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.service_places FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-74dd2d7ef46c93ec"></a>

### table `data.service_revisions`

**active** · app read `app/backend/api/moderation/decisions.py:29` · operations read `scripts/community/repair_delivery_mode.sql:9`

[002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql) → [085_unknown_delivery_mode](../../../deploy/085_unknown_delivery_mode.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `entity_kind` | `text` | no | 'service'::text |
| `name_content_id` | `uuid` | yes |  |
| `description_content_id` | `uuid` | yes |  |
| `delivery_mode` | `text` | no |  |
| `operational_status` | `text` | no | 'unknown'::text |
| `cost_state` | `text` | no | 'unknown'::text |
| `cost_note_content_id` | `uuid` | yes |  |
| `closure_date` | `date` | yes |  |
| `closure_reason_content_id` | `uuid` | yes |  |
| `valid_from` | `date` | yes |  |
| `valid_until` | `date` | yes |  |

<a id="obj-27b9cf66b2839404"></a>

- `service_revisions_check` · `CHECK (((valid_until IS NULL) OR (valid_from IS NULL) OR (valid_until >= valid_from)))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-9bb5f39edb22d52d"></a>

- `service_revisions_closure_reason_content_id_entity_id_fkey` · `FOREIGN KEY (closure_reason_content_id, entity_id) REFERENCES i18n.content_units(content_id, owner_entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 0..1 parent · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-2c8ea6cf44f4323c"></a>

- `service_revisions_cost_note_content_id_entity_id_fkey` · `FOREIGN KEY (cost_note_content_id, entity_id) REFERENCES i18n.content_units(content_id, owner_entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 0..1 parent · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-8740ec3e8a2fef4d"></a>

- `service_revisions_cost_state_check` · `CHECK ((cost_state = ANY (ARRAY['free'::text, 'paid'::text, 'variable'::text, 'unknown'::text])))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-54914fc071d852a2"></a>

- `service_revisions_cost_state_not_null` · `NOT NULL cost_state` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-7ce1fd5494417bab"></a>

- `service_revisions_delivery_mode_check` · `CHECK ((delivery_mode = ANY (ARRAY['in_person'::text, 'telephone'::text, 'online'::text, 'itinerant'::text, 'unknown'::text])))` · [085_unknown_delivery_mode](../../../deploy/085_unknown_delivery_mode.sql)

<a id="obj-0555f569971facf7"></a>

- `service_revisions_delivery_mode_not_null` · `NOT NULL delivery_mode` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-10ce31dd6c7cdf58"></a>

- `service_revisions_description_content_id_entity_id_fkey` · `FOREIGN KEY (description_content_id, entity_id) REFERENCES i18n.content_units(content_id, owner_entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 0..1 parent · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-1d3010a9c7140553"></a>

- `service_revisions_entity_id_fkey` · `FOREIGN KEY (entity_id) REFERENCES data.services(entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 1 parent · [`table:data.services`](data.md#obj-39942f33aa814dd6)

<a id="obj-04db5e55486a83e0"></a>

- `service_revisions_entity_id_not_null` · `NOT NULL entity_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-db57971b726263a0"></a>

- `service_revisions_entity_kind_check` · `CHECK ((entity_kind = 'service'::text))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-c6e10adbdddb07ae"></a>

- `service_revisions_entity_kind_not_null` · `NOT NULL entity_kind` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-aa5ea8ed5dcbfcb7"></a>

- `service_revisions_name_content_id_entity_id_fkey` · `FOREIGN KEY (name_content_id, entity_id) REFERENCES i18n.content_units(content_id, owner_entity_id)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..many children to 0..1 parent · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-71cfb27e5bcde05e"></a>

- `service_revisions_operational_status_check` · `CHECK ((operational_status = ANY (ARRAY['active'::text, 'inactive'::text, 'temporarily_closed'::text, 'defunct'::text, 'unknown'::text])))` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-8f53773c91f6cdc8"></a>

- `service_revisions_operational_status_not_null` · `NOT NULL operational_status` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-dc821142a3e77228"></a>

- `service_revisions_pkey` · `PRIMARY KEY (revision_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-8082bbbf2281cded"></a>

- `service_revisions_revision_id_entity_id_entity_kind_fkey` · `FOREIGN KEY (revision_id, entity_id, entity_kind) REFERENCES governance.entity_revisions(revision_id, entity_id, entity_kind)` · [002_canonical](../../../deploy/002_canonical.sql)
  - 0..1 children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-624a63997ac8b79f"></a>

- `service_revisions_revision_id_not_null` · `NOT NULL revision_id` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-b3be29300a11c532"></a>

- `service_revisions_pkey` · `CREATE UNIQUE INDEX service_revisions_pkey ON data.service_revisions USING btree (revision_id)` · [002_canonical](../../../deploy/002_canonical.sql)

<a id="obj-8a4a8ac29ba93eca"></a>

- `content_binding` · `CREATE TRIGGER content_binding BEFORE INSERT ON data.service_revisions FOR EACH ROW EXECUTE FUNCTION governance.check_payload_content()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_payload_content()`](governance.md#obj-af0ee265b5d54e5d)

<a id="obj-6d3829bcbd0ebed3"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.service_revisions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-977f52203d04b46a"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON data.service_revisions FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [002_canonical](../../../deploy/002_canonical.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-39942f33aa814dd6"></a>

### table `data.services`

**active** · app read `app/backend/api/moderation/workspace.py:40`

[001_foundation](../../../deploy/001_foundation.sql) → [002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `entity_id` | `uuid` | no |  |
| `entity_kind` | `text` | no | 'service'::text |

<a id="obj-b8a8b1cc6796bf7c"></a>

- `services_entity_id_entity_kind_fkey` · `FOREIGN KEY (entity_id, entity_kind) REFERENCES data.entities(entity_id, entity_kind)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..1 children to 1 parent · [`table:data.entities`](data.md#obj-b5b87aa5648d610e)

<a id="obj-f3f7130f5e98ae25"></a>

- `services_entity_id_not_null` · `NOT NULL entity_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-c509b9264210473e"></a>

- `services_entity_kind_check` · `CHECK ((entity_kind = 'service'::text))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-167480f8542d1e70"></a>

- `services_entity_kind_not_null` · `NOT NULL entity_kind` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-48bafc43ab32775d"></a>

- `services_pkey` · `PRIMARY KEY (entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-b2c201b40b595677"></a>

- `services_pkey` · `CREATE UNIQUE INDEX services_pkey ON data.services USING btree (entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-9ce62ce937f0559f"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON data.services FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)
