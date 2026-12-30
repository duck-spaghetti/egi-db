# community

[Inventory](README.md) · [community-workspace](../../contracts/community-workspace.md)

Indexes, constraints and triggers support their parent unless explicitly classified otherwise.
See [object index](objects.md) for all classifications.

<a id="obj-1f011159aaca9ab9"></a>

### routine `community.new_inbox()`

**internal** · Trigger target of trigger:community.catalogues.new_inbox

[166_community_workspace](../../../deploy/166_community_workspace.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog`

Owner `OWNER` · PUBLIC EXECUTE

Writes (inferred) · [`table:community.inboxes`](community.md#obj-37faf94222e04317)

<a id="obj-66a578aa0f83c3ef"></a>

### routine `community.route_report()`

**internal** · Trigger target of trigger:community.reports.route_report

[166_community_workspace](../../../deploy/166_community_workspace.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog`

Owner `OWNER` · PUBLIC EXECUTE

Reads (inferred) · [`table:community.catalogues`](community.md#obj-20cb0bec049aa333), [`table:community.inboxes`](community.md#obj-37faf94222e04317)

Writes (inferred) · [`table:community.assignments`](community.md#obj-3d3fa7a78fb5ff79)

<a id="obj-08925cab965be1cb"></a>

### schema `community`

**internal** · Namespace for its listed objects

[166_community_workspace](../../../deploy/166_community_workspace.sql)

Owner `OWNER` · No additional grants

<a id="obj-0e51cf069b7a15c0"></a>

### sequence `community.history_ordinal_seq`

**internal** · Structural support for community.history

[166_community_workspace](../../../deploy/166_community_workspace.sql)

Owner `OWNER` · No additional grants

Owned by (catalogue) · [`table:community.history`](community.md#obj-a8be5819d622aa0d)

<a id="obj-97d711e31d0e217c"></a>

### sequence `community.preparations_ordinal_seq`

**internal** · Structural support for community.preparations

[166_community_workspace](../../../deploy/166_community_workspace.sql)

Owner `OWNER` · No additional grants

Owned by (catalogue) · [`table:community.preparations`](community.md#obj-e7cbe9cf19c5e7e1)

<a id="obj-3d3fa7a78fb5ff79"></a>

### table `community.assignments`

**active** · standalone read `community/moderation.py:87`

[166_community_workspace](../../../deploy/166_community_workspace.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `report` | `uuid` | no |  |
| `inbox` | `text` | no |  |

<a id="obj-f5b246e725734ea3"></a>

- `assignments_inbox_fkey` · `FOREIGN KEY (inbox) REFERENCES community.inboxes(id)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)
  - 0..many children to 1 parent · [`table:community.inboxes`](community.md#obj-37faf94222e04317)

<a id="obj-fa9b363e2cfee4a3"></a>

- `assignments_inbox_not_null` · `NOT NULL inbox` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-e08784251ee83e43"></a>

- `assignments_pkey` · `PRIMARY KEY (report, inbox)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-f5cd601ea960a8e2"></a>

- `assignments_report_fkey` · `FOREIGN KEY (report) REFERENCES community.reports(id)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)
  - 0..many children to 1 parent · [`table:community.reports`](community.md#obj-681841c5ddfb3a7c)

<a id="obj-34d34de6480a1868"></a>

- `assignments_report_not_null` · `NOT NULL report` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-09435ee6ba54da11"></a>

- `assignments_pkey` · `CREATE UNIQUE INDEX assignments_pkey ON community.assignments USING btree (report, inbox)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-20cb0bec049aa333"></a>

### table `community.catalogues`

**active** · standalone read `community/catalogues.py:22` · standalone write `community/sheets/api.py:242`

[166_community_workspace](../../../deploy/166_community_workspace.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `text` | no |  |
| `name` | `text` | no |  |
| `active` | `boolean` | no | false |
| `public_version` | `integer` | yes |  |
| `area` | `public.geometry(MultiPolygon,4326)` | yes |  |

<a id="obj-1b67a3f55d4b7f81"></a>

- `catalogues_active_not_null` · `NOT NULL active` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-da47115f5e5af57e"></a>

- `catalogues_id_not_null` · `NOT NULL id` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-3aecfdebc022dd3c"></a>

- `catalogues_id_public_version_fkey` · `FOREIGN KEY (id, public_version) REFERENCES community.releases(id, version)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)
  - 0..1 children to 0..1 parent · [`table:community.releases`](community.md#obj-02143e1916ea5290)

<a id="obj-50d0c30383e7694c"></a>

- `catalogues_name_not_null` · `NOT NULL name` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-4eb2930f683db3f7"></a>

- `catalogues_pkey` · `PRIMARY KEY (id)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-1a8d4af4cbde0488"></a>

- `catalogues_pkey` · `CREATE UNIQUE INDEX catalogues_pkey ON community.catalogues USING btree (id)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-46d11d125e8a9f86"></a>

- `new_inbox` · `CREATE TRIGGER new_inbox AFTER INSERT ON community.catalogues FOR EACH ROW EXECUTE FUNCTION community.new_inbox()` · [166_community_workspace](../../../deploy/166_community_workspace.sql)
  - [`routine:community.new_inbox()`](community.md#obj-1f011159aaca9ab9)

<a id="obj-fe4faf507bac21bc"></a>

### table `community.corrections`

**active** · standalone read `community/catalogues.py:48` · standalone write `community/moderation.py:201`

[166_community_workspace](../../../deploy/166_community_workspace.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `service` | `text` | no |  |
| `changes` | `jsonb` | no |  |

<a id="obj-46ac55af46c43fff"></a>

- `corrections_changes_not_null` · `NOT NULL changes` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-2d6f3ed4aa2f834f"></a>

- `corrections_pkey` · `PRIMARY KEY (service)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-f4fcf28d770bc342"></a>

- `corrections_service_not_null` · `NOT NULL service` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-45e15e792b3ecead"></a>

- `corrections_pkey` · `CREATE UNIQUE INDEX corrections_pkey ON community.corrections USING btree (service)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-aaa4c1a1ba8136b5"></a>

### table `community.decisions`

**active** · standalone read `community/moderation.py:97` · standalone write `community/moderation.py:220`

[166_community_workspace](../../../deploy/166_community_workspace.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `finding` | `text` | no |  |
| `service` | `text` | no |  |
| `outcome` | `text` | no |  |
| `actor` | `text` | no |  |
| `at` | `timestamp with time zone` | no | now() |
| `previous` | `jsonb` | no |  |
| `changes` | `jsonb` | no |  |

<a id="obj-44f5dde62a702abc"></a>

- `decisions_actor_not_null` · `NOT NULL actor` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-f2fb8aad0bb020f6"></a>

- `decisions_at_not_null` · `NOT NULL at` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-bd73c75a4e472dc4"></a>

- `decisions_changes_not_null` · `NOT NULL changes` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-f356633d76cb9e1f"></a>

- `decisions_finding_not_null` · `NOT NULL finding` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-b7c58cc6793c8943"></a>

- `decisions_outcome_check` · `CHECK ((outcome = ANY (ARRAY['accepted'::text, 'rejected'::text])))` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-33140e408e57db3c"></a>

- `decisions_outcome_not_null` · `NOT NULL outcome` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-4f6431ebbe6fa4b2"></a>

- `decisions_pkey` · `PRIMARY KEY (finding)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-08652c17541d4f7f"></a>

- `decisions_previous_not_null` · `NOT NULL previous` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-57cb8b5a371ec291"></a>

- `decisions_service_not_null` · `NOT NULL service` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-e4436f1e61824c1f"></a>

- `decisions_pkey` · `CREATE UNIQUE INDEX decisions_pkey ON community.decisions USING btree (finding)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-24309012c3280b8a"></a>

### table `community.deferrals`

**active** · standalone read `community/moderation.py:95` · standalone write `community/moderation.py:174`

[167_community_deferrals](../../../deploy/167_community_deferrals.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `finding` | `text` | no |  |
| `actor` | `text` | no |  |
| `deferred_at` | `timestamp with time zone` | no | now() |

<a id="obj-cea2b9e72f2a41d8"></a>

- `deferrals_actor_not_null` · `NOT NULL actor` · [167_community_deferrals](../../../deploy/167_community_deferrals.sql)

<a id="obj-6d947709856c9ff7"></a>

- `deferrals_deferred_at_not_null` · `NOT NULL deferred_at` · [167_community_deferrals](../../../deploy/167_community_deferrals.sql)

<a id="obj-436404f89556e7e4"></a>

- `deferrals_finding_not_null` · `NOT NULL finding` · [167_community_deferrals](../../../deploy/167_community_deferrals.sql)

<a id="obj-9e9df5db6f6e55f3"></a>

- `deferrals_pkey` · `PRIMARY KEY (finding)` · [167_community_deferrals](../../../deploy/167_community_deferrals.sql)

<a id="obj-88240b828037e2ae"></a>

- `deferrals_pkey` · `CREATE UNIQUE INDEX deferrals_pkey ON community.deferrals USING btree (finding)` · [167_community_deferrals](../../../deploy/167_community_deferrals.sql)

<a id="obj-a8be5819d622aa0d"></a>

### table `community.history`

**active** · standalone read `community/sheets/api.py:239` · standalone write `community/sheets/repository.py:42`

[166_community_workspace](../../../deploy/166_community_workspace.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `text` | yes |  |
| `rev` | `integer` | yes |  |
| `at` | `text` | no |  |
| `body` | `text` | no |  |
| `ordinal` | `bigint` | no | identity by default |

<a id="obj-d4eee262084f754b"></a>

- `history_at_not_null` · `NOT NULL at` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-ca42445b7a22b692"></a>

- `history_body_not_null` · `NOT NULL body` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-af7d995ca52f1d17"></a>

- `history_id_fkey` · `FOREIGN KEY (id) REFERENCES community.preparations(id)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)
  - 0..many children to 0..1 parent · [`table:community.preparations`](community.md#obj-e7cbe9cf19c5e7e1)

<a id="obj-b9fbedf4f78e5a94"></a>

- `history_ordinal_not_null` · `NOT NULL ordinal` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-5110f8180ba0570a"></a>

- `history_pkey` · `PRIMARY KEY (ordinal)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-b55481191dfdd504"></a>

- `history_pkey` · `CREATE UNIQUE INDEX history_pkey ON community.history USING btree (ordinal)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-37faf94222e04317"></a>

### table `community.inboxes`

**active** · standalone read `community/main.py:127`

[166_community_workspace](../../../deploy/166_community_workspace.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `text` | no |  |
| `catalogue` | `text` | yes |  |
| `label` | `text` | no |  |

<a id="obj-11ef4fe42d661954"></a>

- `inboxes_catalogue_fkey` · `FOREIGN KEY (catalogue) REFERENCES community.catalogues(id)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)
  - 0..1 children to 0..1 parent · [`table:community.catalogues`](community.md#obj-20cb0bec049aa333)

<a id="obj-d84ab4162b65beab"></a>

- `inboxes_catalogue_key` · `UNIQUE (catalogue)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-f252382aebd19520"></a>

- `inboxes_check` · `CHECK (((id = 'general'::text) = (catalogue IS NULL)))` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-68634afc4cc36c88"></a>

- `inboxes_id_not_null` · `NOT NULL id` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-8942572ffe4a6560"></a>

- `inboxes_label_not_null` · `NOT NULL label` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-50c591796d95ae90"></a>

- `inboxes_pkey` · `PRIMARY KEY (id)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-60598e9e98ab5dfc"></a>

- `inboxes_catalogue_key` · `CREATE UNIQUE INDEX inboxes_catalogue_key ON community.inboxes USING btree (catalogue)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-3cc0e0787fae9c1b"></a>

- `inboxes_pkey` · `CREATE UNIQUE INDEX inboxes_pkey ON community.inboxes USING btree (id)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-f696f80c21b709db"></a>

### table `community.ledger`

**active** · standalone read `community/sheets/budget.py:21`

[166_community_workspace](../../../deploy/166_community_workspace.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `month` | `text` | yes |  |
| `job` | `text` | no |  |
| `prep` | `text` | yes |  |
| `operation` | `text` | yes |  |
| `model` | `text` | yes |  |
| `reserved` | `bigint` | yes |  |
| `actual` | `bigint` | yes |  |
| `tokens` | `bigint` | yes |  |
| `state` | `text` | yes |  |

<a id="obj-85e6f43aef54ca81"></a>

- `ledger_job_not_null` · `NOT NULL job` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-96ca39d576fb1f0f"></a>

- `ledger_pkey` · `PRIMARY KEY (job)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-f82005ab88806e72"></a>

- `ledger_pkey` · `CREATE UNIQUE INDEX ledger_pkey ON community.ledger USING btree (job)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-4121ae938f0f238e"></a>

### table `community.originals`

**active** · standalone write `community/moderation.py:137` · standalone read `community/sheets/api.py:29`

[166_community_workspace](../../../deploy/166_community_workspace.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `sha` | `text` | no |  |
| `filename` | `text` | no |  |
| `bytes` | `bytea` | no |  |

<a id="obj-6f979912d57865bb"></a>

- `originals_bytes_not_null` · `NOT NULL bytes` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-b219489bcb2a1273"></a>

- `originals_check` · `CHECK ((sha = encode(sha256(bytes), 'hex'::text)))` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-b1c111a63e431263"></a>

- `originals_filename_not_null` · `NOT NULL filename` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-86827e0a951b59ee"></a>

- `originals_pkey` · `PRIMARY KEY (sha)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-20554fae00285e1d"></a>

- `originals_sha_not_null` · `NOT NULL sha` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-d8168d4408c24ff9"></a>

- `originals_pkey` · `CREATE UNIQUE INDEX originals_pkey ON community.originals USING btree (sha)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-879f2163331dd144"></a>

### table `community.pins`

**active** · standalone write `community/sheets/api.py:239` · standalone read `community/sheets/provenance.py:406`

[166_community_workspace](../../../deploy/166_community_workspace.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `text` | no |  |
| `version` | `integer` | no |  |
| `high` | `bigint` | yes |  |

<a id="obj-a66235facf3c8bad"></a>

- `pins_id_not_null` · `NOT NULL id` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-e51d67a2504eb5d6"></a>

- `pins_id_version_fkey` · `FOREIGN KEY (id, version) REFERENCES community.releases(id, version)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)
  - 0..1 children to 1 parent · [`table:community.releases`](community.md#obj-02143e1916ea5290)

<a id="obj-df86cb3ab4a0bb75"></a>

- `pins_pkey` · `PRIMARY KEY (id, version)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-7fbd37329dbb82be"></a>

- `pins_version_not_null` · `NOT NULL version` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-52658ae0f6c8576b"></a>

- `pins_pkey` · `CREATE UNIQUE INDEX pins_pkey ON community.pins USING btree (id, version)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-e7cbe9cf19c5e7e1"></a>

### table `community.preparations`

**active** · standalone read `community/sheets/api.py:57` · standalone write `community/sheets/repository.py:39`

[166_community_workspace](../../../deploy/166_community_workspace.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `text` | no |  |
| `body` | `text` | no |  |
| `ordinal` | `bigint` | no | identity by default |

<a id="obj-bbfd7cabbc5a92c0"></a>

- `preparations_body_not_null` · `NOT NULL body` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-eb3eb70d0ac70852"></a>

- `preparations_check` · `CHECK ((((body)::jsonb ->> 'id'::text) = id))` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-2c1048e6582a4d12"></a>

- `preparations_id_not_null` · `NOT NULL id` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-b46cad865fe716a2"></a>

- `preparations_ordinal_not_null` · `NOT NULL ordinal` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-8f0071487d095bda"></a>

- `preparations_pkey` · `PRIMARY KEY (id)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-afbcf8201e0aa879"></a>

- `preparations_pkey` · `CREATE UNIQUE INDEX preparations_pkey ON community.preparations USING btree (id)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-02143e1916ea5290"></a>

### table `community.releases`

**active** · standalone write `community/sheets/api.py:235` · standalone read `community/sheets/provenance.py:395`

[166_community_workspace](../../../deploy/166_community_workspace.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `text` | no |  |
| `version` | `integer` | no |  |
| `name` | `text` | no |  |
| `items` | `text` | no |  |
| `at` | `text` | no |  |
| `actor` | `text` | no |  |

<a id="obj-dc7523ae1302a46e"></a>

- `releases_actor_not_null` · `NOT NULL actor` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-b64937ff401c18f9"></a>

- `releases_at_not_null` · `NOT NULL at` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-4f17729de465ba78"></a>

- `releases_id_not_null` · `NOT NULL id` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-2435e38dfd7a7a93"></a>

- `releases_items_check` · `CHECK ((jsonb_typeof((items)::jsonb) = 'array'::text))` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-1a4a6bdfe8fb50ac"></a>

- `releases_items_not_null` · `NOT NULL items` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-a7d98a5822d09979"></a>

- `releases_name_not_null` · `NOT NULL name` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-262c02a40eda055e"></a>

- `releases_pkey` · `PRIMARY KEY (id, version)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-9f674ce6b69b31ae"></a>

- `releases_version_not_null` · `NOT NULL version` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-15e0557262808e7d"></a>

- `releases_pkey` · `CREATE UNIQUE INDEX releases_pkey ON community.releases USING btree (id, version)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-681841c5ddfb3a7c"></a>

### table `community.reports`

**active** · standalone read `community/moderation.py:40` · standalone write `community/moderation.py:44`

[166_community_workspace](../../../deploy/166_community_workspace.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no | gen_random_uuid() |
| `receipt` | `uuid` | no |  |
| `body` | `jsonb` | no |  |
| `created` | `timestamp with time zone` | no | now() |
| `point` | `public.geometry(Point,4326)` | yes |  |
| `revision` | `integer` | no | 1 |
| `state` | `text` | no | 'pending'::text |
| `preparation` | `text` | yes |  |

<a id="obj-10fd0d1f340c50e1"></a>

- `reports_body_not_null` · `NOT NULL body` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-8f38c3153cfeaa03"></a>

- `reports_created_not_null` · `NOT NULL created` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-a28cabe7f3435c8b"></a>

- `reports_id_not_null` · `NOT NULL id` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-9fd91bc2841b8b1b"></a>

- `reports_pkey` · `PRIMARY KEY (id)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-a093d3b5a1854780"></a>

- `reports_preparation_fkey` · `FOREIGN KEY (preparation) REFERENCES community.preparations(id)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)
  - 0..many children to 0..1 parent · [`table:community.preparations`](community.md#obj-e7cbe9cf19c5e7e1)

<a id="obj-d87242d0c907bdb4"></a>

- `reports_receipt_key` · `UNIQUE (receipt)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-b286f293e919a0b3"></a>

- `reports_receipt_not_null` · `NOT NULL receipt` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-77debf5e7767aab3"></a>

- `reports_revision_not_null` · `NOT NULL revision` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-d571bd55053f951e"></a>

- `reports_state_check` · `CHECK ((state = ANY (ARRAY['pending'::text, 'accepted'::text, 'rejected'::text])))` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-f82f4dde9c95dcdb"></a>

- `reports_state_not_null` · `NOT NULL state` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-6ac2163e101ce639"></a>

- `reports_pkey` · `CREATE UNIQUE INDEX reports_pkey ON community.reports USING btree (id)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-763db45233f6ab81"></a>

- `reports_receipt_key` · `CREATE UNIQUE INDEX reports_receipt_key ON community.reports USING btree (receipt)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-f4a1b989a4c3f971"></a>

- `route_report` · `CREATE TRIGGER route_report AFTER INSERT OR UPDATE OF point ON community.reports FOR EACH ROW EXECUTE FUNCTION community.route_report()` · [166_community_workspace](../../../deploy/166_community_workspace.sql)
  - [`routine:community.route_report()`](community.md#obj-66a578aa0f83c3ef)

<a id="obj-15788dc16990a699"></a>

### table `community.rules`

**unknown** · No direct call confirmed. community/sheets/intake.py:9 loads recipe rules from a file. Check database-backed revisions and retention separately.

[166_community_workspace](../../../deploy/166_community_workspace.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision` | `text` | no |  |
| `body` | `text` | no |  |

<a id="obj-f8d3eab570a7d112"></a>

- `rules_body_not_null` · `NOT NULL body` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-8d99705b9af5d754"></a>

- `rules_pkey` · `PRIMARY KEY (revision)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-7391e502cfdbe6dd"></a>

- `rules_revision_not_null` · `NOT NULL revision` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-01929f71c627f78a"></a>

- `rules_pkey` · `CREATE UNIQUE INDEX rules_pkey ON community.rules USING btree (revision)` · [166_community_workspace](../../../deploy/166_community_workspace.sql)

<a id="obj-aad6108c08339107"></a>

### view `community.visible_releases`

**active** · standalone read `community/catalogues.py:14`

[166_community_workspace](../../../deploy/166_community_workspace.sql)

```sql
 SELECT r.id,
    r.name,
    r.version,
    r.items
   FROM (community.releases r
     JOIN community.catalogues c ON (((c.id = r.id) AND (c.public_version = r.version))))
  WHERE c.active;
```

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `text` | yes |  |
| `name` | `text` | yes |  |
| `version` | `integer` | yes |  |
| `items` | `text` | yes |  |

Reads (catalogue) · [`table:community.catalogues`](community.md#obj-20cb0bec049aa333), [`table:community.releases`](community.md#obj-02143e1916ea5290)
