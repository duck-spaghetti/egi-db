# api

[Inventory](README.md) · [directory](../../contracts/directory.md) · [sync](../../contracts/sync.md)

Indexes, constraints and triggers support their parent unless explicitly classified otherwise.
See [object index](objects.md) for all classifications.

<a id="obj-35226ba02ee851b1"></a>

### routine `api.directory_snapshot(uuid,text,jsonb,timestamp with time zone,boolean)`

**active** · map call `app/backend/queries/public.yaml:7`

[004_directory](../../../deploy/004_directory.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(territory uuid, preferred text DEFAULT NULL::text, selections jsonb DEFAULT '{}'::jsonb, instant timestamp with time zone DEFAULT statement_timestamp(), only_open boolean DEFAULT false) → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_reader EXECUTE

Calls (inferred) · [`routine:api.opening(uuid,timestamp with time zone,text,uuid)`](api.md#obj-5151a9d8451074cd), [`routine:api.reference_closure(uuid)`](api.md#obj-e807276b3aa582f7), [`routine:api.resolve_text(uuid,text)`](api.md#obj-128b36cd27f07a2f), [`routine:api.service_detail(uuid,text,timestamp with time zone,interval)`](api.md#obj-11b0cab331e88caf), [`routine:api.taxonomy_search(uuid,jsonb,date)`](api.md#obj-8e0a797bc6ed265a)

Reads (inferred) · [`table:taxonomy.broader_links`](taxonomy.md#obj-9409191db406371b), [`table:taxonomy.territory_adoptions`](taxonomy.md#obj-0c24c53016af1ff0), [`view:api.public_sequence`](api.md#obj-f34fba034eb47834), [`view:api.public_taxonomy`](api.md#obj-85bb5f197bf71576), [`view:api.public_territories`](api.md#obj-dfd678e5b8d71a0d)

<a id="obj-bf1f73fbf1098af2"></a>

### routine `api.linked_service_supplements(uuid,text)`

**active** · map call `app/backend/queries/public.yaml:10`

[007_linked_supplements](../../../deploy/007_linked_supplements.sql) → [008_contact_aliases](../../../deploy/008_contact_aliases.sql) → [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`(principal uuid DEFAULT NULL::uuid, preferred text DEFAULT NULL::text) → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_reader EXECUTE

Calls (inferred) · [`routine:governance.contact_aliases(text,text)`](governance.md#obj-80d8f33ca2ec1ae5), [`routine:governance.contact_allowed_by_protection(jsonb,text,text,text,boolean)`](governance.md#obj-45fc3c7ddb50c759), [`routine:governance.effective_contact_protections(uuid)`](governance.md#obj-efc8d90739383a13), [`routine:governance.resolved_source_links()`](governance.md#obj-acb56eaf7969b211), [`routine:governance.supplement_provenance(uuid)`](governance.md#obj-2a01c3ee0439f796), [`routine:governance.supplement_text(uuid,uuid,text)`](governance.md#obj-e3ee272046661889)

Reads (inferred) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b), [`table:data.access_conditions`](data.md#obj-581fccd44cb2b5b7), [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f), [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.review_decisions`](governance.md#obj-c4e50ce45bc65e49), [`table:governance.sync_entries`](governance.md#obj-f7f0c239e2ef5986), [`table:governance.sync_versions`](governance.md#obj-c7c74c67f32d0840), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`table:sources.datasets`](sources.md#obj-7101cdeb08ef4dec), [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

<a id="obj-5151a9d8451074cd"></a>

### routine `api.opening(uuid,timestamp with time zone,text,uuid)`

**internal** · routine:api.directory_snapshot(uuid,text,jsonb,timestamp with time zone,boolean) calls this object (inferred)

[004_directory](../../../deploy/004_directory.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(entity uuid, instant timestamp with time zone, scope text DEFAULT 'service'::text, contact uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_reader EXECUTE

Calls (inferred) · [`routine:api.weekly_opening(uuid,timestamp with time zone,text,uuid)`](api.md#obj-435d34e40597e6b1), [`routine:governance.calendar_state(uuid,text,uuid,timestamp with time zone)`](governance.md#obj-4229171b9aa4d324), [`routine:governance.civil_occurrences(timestamp without time zone,text)`](governance.md#obj-82fc0aecdfd1f81e), [`routine:governance.clock_changes(text,timestamp with time zone,timestamp with time zone)`](governance.md#obj-943a847d3787ef65)

Mentions (inferred) · [`table:data.schedules`](data.md#obj-2c0bcf50e4ec29b5)

Reads (inferred) · [`table:data.exception_intervals`](data.md#obj-1c056ddc5c229f3e), [`table:data.schedule_calendar_links`](data.md#obj-bf1a6abfac4dfb01), [`table:data.schedule_exception_effects`](data.md#obj-0f1a0a934928c1c1), [`table:data.schedule_intervals`](data.md#obj-29bc4769f87ca734), [`table:data.schedules`](data.md#obj-2c0bcf50e4ec29b5), [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

<a id="obj-e807276b3aa582f7"></a>

### routine `api.reference_closure(uuid)`

**internal** · routine:api.directory_snapshot(uuid,text,jsonb,timestamp with time zone,boolean) calls this object (inferred)

[004_directory](../../../deploy/004_directory.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(territory uuid) → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_reader EXECUTE

Reads (inferred) · [`table:data.location_organizations`](data.md#obj-8f93247f87a43e38), [`table:data.service_contact_links`](data.md#obj-c9980143a59fc6c1), [`table:data.service_organizations`](data.md#obj-ef045402313d3b0e), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:geo.service_coverage`](geo.md#obj-7aee2a216ec6c0bd), [`table:geo.service_memberships`](geo.md#obj-e032a60af6a702ca), [`view:api.discoverable_services`](api.md#obj-deac59121b2e8574), [`view:api.public_locations`](api.md#obj-0214a1d6030c506c), [`view:api.public_organizations`](api.md#obj-50cf8bb682ac20dd), [`view:api.public_territories`](api.md#obj-dfd678e5b8d71a0d)

<a id="obj-128b36cd27f07a2f"></a>

### routine `api.resolve_text(uuid,text)`

**active** · map call `app/backend/api/community/catalogue_reads.py:237`

[004_directory](../../../deploy/004_directory.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(content uuid, preferred text DEFAULT NULL::text) → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_reader EXECUTE

Calls (inferred) · [`routine:governance.public_content(uuid)`](governance.md#obj-86140b1c658ebe81)

Reads (inferred) · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`table:i18n.languages`](i18n.md#obj-e40f5eb1001a6f94), [`table:i18n.translation_heads`](i18n.md#obj-43cc6fccfc55af33), [`table:i18n.translation_publications`](i18n.md#obj-4289cc72cf438d85), [`table:i18n.translations`](i18n.md#obj-1dbcbd46d3d1e9c1)

<a id="obj-117b164af64dcfa0"></a>

### routine `api.service_contact_visible(uuid,uuid,uuid,uuid)`

**internal** · routine:governance.public_content(uuid) calls this object (inferred)

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`(service uuid, subject uuid, component uuid, contact_link uuid) → boolean`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_reader EXECUTE

Calls (inferred) · [`routine:governance.contact_allowed_by_protection(jsonb,text,text,text,boolean)`](governance.md#obj-45fc3c7ddb50c759), [`routine:governance.effective_contact_protections(uuid)`](governance.md#obj-efc8d90739383a13)

Reads (inferred) · [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f), [`table:data.service_contact_links`](data.md#obj-c9980143a59fc6c1), [`table:data.services`](data.md#obj-39942f33aa814dd6), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-11b0cab331e88caf"></a>

### routine `api.service_detail(uuid,text,timestamp with time zone,interval)`

**internal** · routine:api.directory_snapshot(uuid,text,jsonb,timestamp with time zone,boolean) calls this object (inferred)

[004_directory](../../../deploy/004_directory.sql) → [006_hardening](../../../deploy/006_hardening.sql) → [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`(service uuid, preferred text DEFAULT NULL::text, instant timestamp with time zone DEFAULT statement_timestamp(), review_after interval DEFAULT NULL::interval) → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_reader EXECUTE

Calls (inferred) · [`routine:api.opening(uuid,timestamp with time zone,text,uuid)`](api.md#obj-5151a9d8451074cd), [`routine:api.resolve_text(uuid,text)`](api.md#obj-128b36cd27f07a2f), [`routine:governance.contact_allowed_by_protection(jsonb,text,text,text,boolean)`](governance.md#obj-45fc3c7ddb50c759), [`routine:governance.effective_contact_protections(uuid)`](governance.md#obj-efc8d90739383a13)

Reads (inferred) · [`table:data.access_conditions`](data.md#obj-581fccd44cb2b5b7), [`table:data.addresses`](data.md#obj-dd7e1e8efe9b5bc0), [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f), [`table:data.entities`](data.md#obj-b5b87aa5648d610e), [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:data.organization_revisions`](data.md#obj-42a2cfe288941158), [`table:data.service_contact_links`](data.md#obj-c9980143a59fc6c1), [`table:data.service_languages`](data.md#obj-65bad7e8c3b8caf9), [`table:data.service_organizations`](data.md#obj-ef045402313d3b0e), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:geo.service_coverage`](geo.md#obj-7aee2a216ec6c0bd), [`table:geo.service_memberships`](geo.md#obj-e032a60af6a702ca), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.verifications`](governance.md#obj-64c229afa04133cd), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`table:i18n.revision_content_links`](i18n.md#obj-36df0193105af99e), [`table:taxonomy.assignments`](taxonomy.md#obj-e96f0430435ae9c0), [`table:taxonomy.axes`](taxonomy.md#obj-14d5dcc492c71e1c), [`table:taxonomy.release_terms`](taxonomy.md#obj-8ecdc5c3d2e2660b), [`table:taxonomy.terms`](taxonomy.md#obj-8e10e4c2af50a193), [`view:api.public_sequence`](api.md#obj-f34fba034eb47834), [`view:api.source_attributions`](api.md#obj-818f3a037d065a30), [`view:api.weekly_hours`](api.md#obj-6c14e964adf64f2b)

<a id="obj-8e0a797bc6ed265a"></a>

### routine `api.taxonomy_search(uuid,jsonb,date)`

**internal** · routine:api.directory_snapshot(uuid,text,jsonb,timestamp with time zone,boolean) calls this object (inferred)

[004_directory](../../../deploy/004_directory.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(territory uuid, selections jsonb, at_date date DEFAULT CURRENT_DATE) → SETOF uuid`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_reader EXECUTE

Reads (inferred) · [`table:geo.service_memberships`](geo.md#obj-e032a60af6a702ca), [`table:taxonomy.assignments`](taxonomy.md#obj-e96f0430435ae9c0), [`table:taxonomy.axes`](taxonomy.md#obj-14d5dcc492c71e1c), [`table:taxonomy.broader_links`](taxonomy.md#obj-9409191db406371b), [`table:taxonomy.release_terms`](taxonomy.md#obj-8ecdc5c3d2e2660b), [`table:taxonomy.terms`](taxonomy.md#obj-8e10e4c2af50a193), [`table:taxonomy.territory_adoptions`](taxonomy.md#obj-0c24c53016af1ff0), [`view:api.discoverable_services`](api.md#obj-deac59121b2e8574)

<a id="obj-435d34e40597e6b1"></a>

### routine `api.weekly_opening(uuid,timestamp with time zone,text,uuid)`

**internal** · routine:api.opening(uuid,timestamp with time zone,text,uuid) calls this object (inferred)

[004_directory](../../../deploy/004_directory.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(entity uuid, instant timestamp with time zone, scope text DEFAULT 'service'::text, contact uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_reader EXECUTE

Calls (inferred) · [`routine:governance.civil_occurrences(timestamp without time zone,text)`](governance.md#obj-82fc0aecdfd1f81e), [`routine:governance.clock_changes(text,timestamp with time zone,timestamp with time zone)`](governance.md#obj-943a847d3787ef65), [`routine:governance.eligible_schedules(uuid,text,uuid,timestamp with time zone)`](governance.md#obj-ea3b1dedc4d31664), [`routine:governance.weekly_state(uuid,text,uuid,timestamp with time zone)`](governance.md#obj-d461394ef78e180e)

Reads (inferred) · [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f), [`table:data.schedule_intervals`](data.md#obj-29bc4769f87ca734), [`table:data.schedules`](data.md#obj-2c0bcf50e4ec29b5), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

<a id="obj-b61a3a296a2c5ef4"></a>

### schema `api`

**internal** · Namespace for its listed objects

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql)

Owner `OWNER` · egi_reader USAGE

<a id="obj-b0efd06cfa2ce0a6"></a>

### table `api.export_manifests`

**planned** · docs/contracts/directory.md and ADR 0001 reserve lineage for future derived exports.

[004_directory](../../../deploy/004_directory.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `export_id` | `uuid` | no | gen_random_uuid() |
| `format` | `text` | no |  |
| `snapshot_sequence` | `bigint` | no |  |
| `schema_version` | `text` | no |  |
| `policy_version` | `text` | no |  |
| `territories` | `uuid[]` | no |  |
| `languages` | `text[]` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `checksum` | `text` | yes |  |
| `status` | `text` | no |  |

<a id="obj-f8152789ebf331d3"></a>

- `export_manifests_created_at_not_null` · `NOT NULL created_at` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-16b2479892ab5381"></a>

- `export_manifests_export_id_not_null` · `NOT NULL export_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-f1c515b17d142e08"></a>

- `export_manifests_format_check` · `CHECK ((format = ANY (ARRAY['hsds'::text, 'sqlite'::text])))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-300b75a1aa86ba07"></a>

- `export_manifests_format_not_null` · `NOT NULL format` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-34d93ab02de4161e"></a>

- `export_manifests_languages_not_null` · `NOT NULL languages` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-99ca1d49b7efb6e8"></a>

- `export_manifests_pkey` · `PRIMARY KEY (export_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-b0a666be1337647c"></a>

- `export_manifests_policy_version_not_null` · `NOT NULL policy_version` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-4b6682ea7adf98d1"></a>

- `export_manifests_schema_version_not_null` · `NOT NULL schema_version` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-2c47612102ad754d"></a>

- `export_manifests_snapshot_sequence_not_null` · `NOT NULL snapshot_sequence` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-0e1ebd9e2eb80cc6"></a>

- `export_manifests_status_check` · `CHECK ((status = ANY (ARRAY['building'::text, 'ready'::text, 'failed'::text])))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-c0e03c897e80666e"></a>

- `export_manifests_status_not_null` · `NOT NULL status` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-049f4a5ca4e6d2e9"></a>

- `export_manifests_territories_not_null` · `NOT NULL territories` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-67e93686c74638d6"></a>

- `export_manifests_pkey` · `CREATE UNIQUE INDEX export_manifests_pkey ON api.export_manifests USING btree (export_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-deac59121b2e8574"></a>

### view `api.discoverable_services`

**internal** · routine:api.reference_closure(uuid) reads this object (inferred)

[003_governance](../../../deploy/003_governance.sql)

View options · `security_barrier=true`

```sql
 SELECT service_id,
    revision_id,
    name,
    description,
    delivery_mode,
    operational_status,
    cost_state,
    publication_id
   FROM api.published_services
  WHERE (operational_status <> 'defunct'::text);
```

Owner `OWNER` · egi_reader SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `service_id` | `uuid` | yes |  |
| `revision_id` | `uuid` | yes |  |
| `name` | `text` | yes |  |
| `description` | `text` | yes |  |
| `delivery_mode` | `text` | yes |  |
| `operational_status` | `text` | yes |  |
| `cost_state` | `text` | yes |  |
| `publication_id` | `uuid` | yes |  |

Reads (catalogue) · [`view:api.published_services`](api.md#obj-c201f50e6cde8b2f)

<a id="obj-0214a1d6030c506c"></a>

### view `api.public_locations`

**internal** · routine:api.reference_closure(uuid) reads this object (inferred)

[004_directory](../../../deploy/004_directory.sql)

View options · `security_barrier=true`

```sql
 SELECT l.entity_id AS location_id,
    l.revision_id,
    l.name_content_id,
    c.original_text AS name,
    l.location_kind,
    l.parent_location_id,
    l.latitude,
    l.longitude,
    l.coordinate_state,
    COALESCE(( SELECT jsonb_agg(jsonb_build_object('kind', a.address_kind, 'formatted', a.formatted, 'line1', a.line1, 'locality', a.locality, 'postal_code', a.postal_code, 'country_code', a.country_code)) AS jsonb_agg
           FROM data.addresses a
          WHERE (a.revision_id = l.revision_id)), '[]'::jsonb) AS addresses
   FROM ((governance.published_heads h
     JOIN data.location_revisions l USING (revision_id))
     LEFT JOIN i18n.content_units c ON ((c.content_id = l.name_content_id)));
```

Owner `OWNER` · egi_reader SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `location_id` | `uuid` | yes |  |
| `revision_id` | `uuid` | yes |  |
| `name_content_id` | `uuid` | yes |  |
| `name` | `text` | yes |  |
| `location_kind` | `text` | yes |  |
| `parent_location_id` | `uuid` | yes |  |
| `latitude` | `double precision` | yes |  |
| `longitude` | `double precision` | yes |  |
| `coordinate_state` | `text` | yes |  |
| `addresses` | `jsonb` | yes |  |

Reads (catalogue) · [`table:data.addresses`](data.md#obj-dd7e1e8efe9b5bc0), [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-50cf8bb682ac20dd"></a>

### view `api.public_organizations`

**internal** · routine:api.reference_closure(uuid) reads this object (inferred)

[004_directory](../../../deploy/004_directory.sql)

View options · `security_barrier=true`

```sql
 SELECT o.entity_id AS organization_id,
    o.revision_id,
    o.name_content_id,
    o.description_content_id,
    c.original_text AS name,
    o.organization_type,
    o.website
   FROM ((governance.published_heads h
     JOIN data.organization_revisions o USING (revision_id))
     LEFT JOIN i18n.content_units c ON ((c.content_id = o.name_content_id)));
```

Owner `OWNER` · egi_reader SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `organization_id` | `uuid` | yes |  |
| `revision_id` | `uuid` | yes |  |
| `name_content_id` | `uuid` | yes |  |
| `description_content_id` | `uuid` | yes |  |
| `name` | `text` | yes |  |
| `organization_type` | `text` | yes |  |
| `website` | `text` | yes |  |

Reads (catalogue) · [`table:data.organization_revisions`](data.md#obj-42a2cfe288941158), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-f34fba034eb47834"></a>

### view `api.public_sequence`

**active** · map read `app/backend/queries/public.yaml:4`

[004_directory](../../../deploy/004_directory.sql)

View options · `security_barrier=true`

```sql
 SELECT COALESCE(max(change_sequence), (0)::bigint) AS snapshot_sequence
   FROM audit.public_changes;
```

Owner `OWNER` · egi_reader SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `snapshot_sequence` | `bigint` | yes |  |

Reads (catalogue) · [`table:audit.public_changes`](audit.md#obj-941c2570bb11d2f0)

<a id="obj-85bb5f197bf71576"></a>

### view `api.public_taxonomy`

**active** · map read `app/backend/api/community/catalogue_reads.py:237`

[004_directory](../../../deploy/004_directory.sql)

View options · `security_barrier=true`

```sql
 SELECT a.territory_id,
    a.adoption_id,
    a.release_id,
    a.effective_from,
    a.effective_until,
    ra.axis_id,
    ax.code AS axis_code,
    ra.label AS axis_label,
    rt.term_id,
    rt.term_revision_id,
    l.content_id AS name_content_id,
    c.original_text AS name,
    tr.presentation_metadata
   FROM ((((((taxonomy.territory_adoptions a
     JOIN taxonomy.release_axes ra USING (release_id))
     JOIN taxonomy.axes ax USING (axis_id))
     JOIN taxonomy.release_terms rt ON (((rt.release_id = a.release_id) AND (rt.axis_id = ra.axis_id))))
     JOIN taxonomy.term_revisions tr ON ((tr.revision_id = rt.term_revision_id)))
     JOIN i18n.revision_content_links l ON (((l.revision_id = tr.revision_id) AND (l.field_code = 'name'::text))))
     LEFT JOIN i18n.content_units c USING (content_id));
```

Owner `OWNER` · egi_reader SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `territory_id` | `uuid` | yes |  |
| `adoption_id` | `uuid` | yes |  |
| `release_id` | `uuid` | yes |  |
| `effective_from` | `date` | yes |  |
| `effective_until` | `date` | yes |  |
| `axis_id` | `uuid` | yes |  |
| `axis_code` | `text` | yes |  |
| `axis_label` | `text` | yes |  |
| `term_id` | `uuid` | yes |  |
| `term_revision_id` | `uuid` | yes |  |
| `name_content_id` | `uuid` | yes |  |
| `name` | `text` | yes |  |
| `presentation_metadata` | `jsonb` | yes |  |

Reads (catalogue) · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`table:i18n.revision_content_links`](i18n.md#obj-36df0193105af99e), [`table:taxonomy.axes`](taxonomy.md#obj-14d5dcc492c71e1c), [`table:taxonomy.release_axes`](taxonomy.md#obj-70b6e586f47a145a), [`table:taxonomy.release_terms`](taxonomy.md#obj-8ecdc5c3d2e2660b), [`table:taxonomy.term_revisions`](taxonomy.md#obj-68ed48a4706e031b), [`table:taxonomy.territory_adoptions`](taxonomy.md#obj-0c24c53016af1ff0)

<a id="obj-dfd678e5b8d71a0d"></a>

### view `api.public_territories`

**active** · map read `app/backend/queries/public.yaml:8`

[004_directory](../../../deploy/004_directory.sql)

View options · `security_barrier=true`

```sql
 SELECT t.entity_id AS territory_id,
    t.code,
    r.revision_id,
    r.name_content_id,
    c.original_text AS name,
    r.timezone_name,
    r.country_code,
    (public.st_asgeojson(r.boundary))::jsonb AS boundary
   FROM (((geo.territories t
     JOIN governance.published_heads h USING (entity_id))
     JOIN geo.territory_revisions r USING (revision_id))
     LEFT JOIN i18n.content_units c ON ((c.content_id = r.name_content_id)));
```

Owner `OWNER` · egi_reader SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `territory_id` | `uuid` | yes |  |
| `code` | `text` | yes |  |
| `revision_id` | `uuid` | yes |  |
| `name_content_id` | `uuid` | yes |  |
| `name` | `text` | yes |  |
| `timezone_name` | `text` | yes |  |
| `country_code` | `text` | yes |  |
| `boundary` | `jsonb` | yes |  |

Calls (catalogue) · `routine:public.st_asgeojson(public.geometry,integer,integer)`

Reads (catalogue) · [`table:geo.territories`](geo.md#obj-c8a6078affd5e5db), [`table:geo.territory_revisions`](geo.md#obj-95f504e79ffc3595), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-cafa31b07e6d04f9"></a>

### view `api.published_catalogue_versions`

**active** · app read `app/backend/api/community/local.py:46`

[084_catalogue_publication](../../../deploy/084_catalogue_publication.sql)

```sql
 SELECT c.service_id,
    v.revision_id,
    v.version
   FROM ((editorial.catalogue_cards c
     JOIN editorial.catalogue_versions v USING (source_key))
     JOIN governance.published_heads h ON (((h.entity_id = c.service_id) AND (h.revision_id = v.revision_id))));
```

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `service_id` | `uuid` | yes |  |
| `revision_id` | `uuid` | yes |  |
| `version` | `integer` | yes |  |

Reads (catalogue) · [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.catalogue_versions`](editorial.md#obj-17eef0a4aa01ac13), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

<a id="obj-c201f50e6cde8b2f"></a>

### view `api.published_services`

**internal** · view:api.discoverable_services reads this object (catalogue)

[003_governance](../../../deploy/003_governance.sql)

View options · `security_barrier=true`

```sql
 SELECT s.entity_id AS service_id,
    s.revision_id,
    n.original_text AS name,
    d.original_text AS description,
    s.delivery_mode,
    s.operational_status,
    s.cost_state,
    h.publication_id
   FROM (((governance.published_heads h
     JOIN data.service_revisions s ON ((s.revision_id = h.revision_id)))
     LEFT JOIN i18n.content_units n ON ((n.content_id = s.name_content_id)))
     LEFT JOIN i18n.content_units d ON ((d.content_id = s.description_content_id)));
```

Owner `OWNER` · egi_reader SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `service_id` | `uuid` | yes |  |
| `revision_id` | `uuid` | yes |  |
| `name` | `text` | yes |  |
| `description` | `text` | yes |  |
| `delivery_mode` | `text` | yes |  |
| `operational_status` | `text` | yes |  |
| `cost_state` | `text` | yes |  |
| `publication_id` | `uuid` | yes |  |

Reads (catalogue) · [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-b244f309b6793c8a"></a>

### view `api.service_contacts`

**internal** · routine:editorial.catalogue_unfiltered_rows(text,uuid,text) reads this object (inferred)

[003_governance](../../../deploy/003_governance.sql) → [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

View options · `security_barrier=true`

```sql
 SELECT s.entity_id AS service_id,
    c.component_id,
    c.entity_id AS subject_entity_id,
    'service'::text AS subject_scope,
    c.channel_type,
    c.value,
    c.purpose_code,
    l.original_text AS label,
    c.sort_order
   FROM (((governance.published_heads h
     JOIN data.service_revisions s ON ((s.revision_id = h.revision_id)))
     JOIN data.contact_entries c ON ((c.revision_id = s.revision_id)))
     LEFT JOIN i18n.content_units l ON ((l.content_id = c.label_content_id)))
  WHERE (c.is_public AND api.service_contact_visible(s.entity_id, c.entity_id, c.component_id, NULL::uuid))
UNION ALL
 SELECT s.entity_id AS service_id,
    c.component_id,
    c.entity_id AS subject_entity_id,
    e.entity_kind AS subject_scope,
    c.channel_type,
    c.value,
    COALESCE(link.purpose_code, c.purpose_code) AS purpose_code,
    COALESCE(ll.original_text, cl.original_text) AS label,
    c.sort_order
   FROM (((((((governance.published_heads h
     JOIN data.service_revisions s ON ((s.revision_id = h.revision_id)))
     JOIN data.service_contact_links link ON ((link.revision_id = s.revision_id)))
     JOIN governance.published_heads target ON ((target.entity_id = link.target_entity_id)))
     JOIN data.contact_entries c ON (((c.revision_id = target.revision_id) AND (c.component_id = link.target_contact_component_id))))
     JOIN data.entities e ON ((e.entity_id = c.entity_id)))
     LEFT JOIN i18n.content_units ll ON ((ll.content_id = link.label_content_id)))
     LEFT JOIN i18n.content_units cl ON ((cl.content_id = c.label_content_id)))
  WHERE (c.is_public AND api.service_contact_visible(s.entity_id, c.entity_id, c.component_id, link.component_id));
```

Owner `OWNER` · egi_reader SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `service_id` | `uuid` | yes |  |
| `component_id` | `uuid` | yes |  |
| `subject_entity_id` | `uuid` | yes |  |
| `subject_scope` | `text` | yes |  |
| `channel_type` | `text` | yes |  |
| `value` | `text` | yes |  |
| `purpose_code` | `text` | yes |  |
| `label` | `text` | yes |  |
| `sort_order` | `integer` | yes |  |

Calls (catalogue) · [`routine:api.service_contact_visible(uuid,uuid,uuid,uuid)`](api.md#obj-117b164af64dcfa0)

Reads (catalogue) · [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f), [`table:data.entities`](data.md#obj-b5b87aa5648d610e), [`table:data.service_contact_links`](data.md#obj-c9980143a59fc6c1), [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-9ce4ce95f5742ac3"></a>

### view `api.service_verification`

**unknown** · No direct call confirmed. Check external egi_reader clients and the service verification contract.

[003_governance](../../../deploy/003_governance.sql)

View options · `security_barrier=true`

```sql
 SELECT s.service_id,
    s.revision_id,
    v.scope_kind,
    v.field_code,
    v.component_id,
    v.checked_at,
    v.outcome
   FROM (api.published_services s
     LEFT JOIN governance.verifications v ON ((v.revision_id = s.revision_id)));
```

Owner `OWNER` · egi_reader SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `service_id` | `uuid` | yes |  |
| `revision_id` | `uuid` | yes |  |
| `scope_kind` | `text` | yes |  |
| `field_code` | `text` | yes |  |
| `component_id` | `uuid` | yes |  |
| `checked_at` | `timestamp with time zone` | yes |  |
| `outcome` | `text` | yes |  |

Reads (catalogue) · [`table:governance.verifications`](governance.md#obj-64c229afa04133cd), [`view:api.published_services`](api.md#obj-c201f50e6cde8b2f)

<a id="obj-818f3a037d065a30"></a>

### view `api.source_attributions`

**internal** · routine:api.service_detail(uuid,text,timestamp with time zone,interval) reads this object (inferred)

[004_directory](../../../deploy/004_directory.sql)

View options · `security_barrier=true`

```sql
 SELECT DISTINCT h.entity_id,
    h.revision_id,
    r.source_id,
    r.name,
    r.homepage,
    r.license,
    c.retrieved_at,
    c.published_at
   FROM ((((((((governance.published_heads h
     JOIN governance.value_decisions d ON ((d.revision_id = h.revision_id)))
     JOIN governance.value_evidence e USING (value_decision_id))
     JOIN sources.assertions a USING (assertion_id))
     JOIN sources.normalized_subjects n USING (subject_id))
     JOIN sources.processing_runs p USING (run_id))
     JOIN sources.captures c ON ((c.capture_id = p.capture_id)))
     JOIN sources.datasets ds USING (dataset_id))
     JOIN sources.registry r USING (source_id))
  WHERE (e.evidence_role = 'supporting'::text);
```

Owner `OWNER` · egi_reader SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `entity_id` | `uuid` | yes |  |
| `revision_id` | `uuid` | yes |  |
| `source_id` | `uuid` | yes |  |
| `name` | `text` | yes |  |
| `homepage` | `text` | yes |  |
| `license` | `text` | yes |  |
| `retrieved_at` | `timestamp with time zone` | yes |  |
| `published_at` | `timestamp with time zone` | yes |  |

Reads (catalogue) · [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1), [`table:governance.value_evidence`](governance.md#obj-b3dee45a0e8fab8b), [`table:sources.assertions`](sources.md#obj-5ab4d7b38b826de4), [`table:sources.captures`](sources.md#obj-f99f6bdfb6d82130), [`table:sources.datasets`](sources.md#obj-7101cdeb08ef4dec), [`table:sources.normalized_subjects`](sources.md#obj-9d58c1269869cb7f), [`table:sources.processing_runs`](sources.md#obj-b841bca1c6051c8b), [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

<a id="obj-6c14e964adf64f2b"></a>

### view `api.weekly_hours`

**internal** · routine:api.service_detail(uuid,text,timestamp with time zone,interval) reads this object (inferred)

[004_directory](../../../deploy/004_directory.sql)

View options · `security_barrier=true`

```sql
 SELECT h.entity_id,
    h.revision_id,
    s.component_id AS schedule_id,
    s.scope_code,
    s.contact_component_id,
    s.timezone_name,
    s.valid_from,
    s.valid_until,
    s.completeness,
    d.iso_weekday,
    d.day_state,
    d.completeness AS day_completeness,
    i.component_id AS interval_id,
    i.opens_at,
    i.closes_at,
    i.end_day_offset
   FROM (((governance.published_heads h
     JOIN data.schedules s USING (revision_id))
     JOIN data.schedule_days d ON (((d.revision_id = s.revision_id) AND (d.schedule_id = s.component_id))))
     LEFT JOIN data.schedule_intervals i ON (((i.revision_id = d.revision_id) AND (i.schedule_id = d.schedule_id) AND (i.iso_weekday = d.iso_weekday))))
  WHERE ((s.scope_code <> 'contact'::text) OR (EXISTS ( SELECT
           FROM data.contact_entries c
          WHERE ((c.revision_id = s.revision_id) AND (c.component_id = s.contact_component_id) AND c.is_public))));
```

Owner `OWNER` · egi_reader SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `entity_id` | `uuid` | yes |  |
| `revision_id` | `uuid` | yes |  |
| `schedule_id` | `uuid` | yes |  |
| `scope_code` | `text` | yes |  |
| `contact_component_id` | `uuid` | yes |  |
| `timezone_name` | `text` | yes |  |
| `valid_from` | `date` | yes |  |
| `valid_until` | `date` | yes |  |
| `completeness` | `text` | yes |  |
| `iso_weekday` | `smallint` | yes |  |
| `day_state` | `text` | yes |  |
| `day_completeness` | `text` | yes |  |
| `interval_id` | `uuid` | yes |  |
| `opens_at` | `time without time zone` | yes |  |
| `closes_at` | `time without time zone` | yes |  |
| `end_day_offset` | `smallint` | yes |  |

Reads (catalogue) · [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f), [`table:data.schedule_days`](data.md#obj-a821d66332b83fed), [`table:data.schedule_intervals`](data.md#obj-29bc4769f87ca734), [`table:data.schedules`](data.md#obj-2c0bcf50e4ec29b5), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)
