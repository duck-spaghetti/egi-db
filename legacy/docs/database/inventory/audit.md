# audit

[Inventory](README.md) · [operations](../../contracts/operations.md)

Indexes, constraints and triggers support their parent unless explicitly classified otherwise.
See [object index](objects.md) for all classifications.

<a id="obj-edef0a74a655ca22"></a>

### schema `audit`

**internal** · Namespace for its listed objects

[001_foundation](../../../deploy/001_foundation.sql) → [005_sync](../../../deploy/005_sync.sql)

Owner `OWNER` · egi_sync USAGE

<a id="obj-c8c1b7e78476c925"></a>

### sequence `audit.events_event_id_seq`

**internal** · Structural support for audit.events

[001_foundation](../../../deploy/001_foundation.sql)

Owner `OWNER` · No additional grants

Owned by (catalogue) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b)

<a id="obj-419256c14270879d"></a>

### sequence `audit.public_changes_change_sequence_seq`

**internal** · Structural support for audit.public_changes

[003_governance](../../../deploy/003_governance.sql)

Owner `OWNER` · No additional grants

Owned by (catalogue) · [`table:audit.public_changes`](audit.md#obj-941c2570bb11d2f0)

<a id="obj-7741596d7d7cb94b"></a>

### table `audit.events`

**active** · importer read `sync/db.py:223`

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql)

Owner `OWNER` · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `event_id` | `bigint` | no | identity always |
| `actor_id` | `uuid` | no |  |
| `action` | `text` | no |  |
| `entity_id` | `uuid` | yes |  |
| `revision_id` | `uuid` | yes |  |
| `occurred_at` | `timestamp with time zone` | no | clock_timestamp() |
| `details` | `jsonb` | no | '{}'::jsonb |

<a id="obj-25bea2527f5c2d3b"></a>

- `events_action_not_null` · `NOT NULL action` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-86e7929ac8eaff72"></a>

- `events_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-bbdcbee3c3cbc45b"></a>

- `events_actor_id_not_null` · `NOT NULL actor_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-a7acbccd8d615b44"></a>

- `events_details_not_null` · `NOT NULL details` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-147705b38ddbad0d"></a>

- `events_entity_id_fkey` · `FOREIGN KEY (entity_id) REFERENCES data.entities(entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 0..1 parent · [`table:data.entities`](data.md#obj-b5b87aa5648d610e)

<a id="obj-5aa9930fc6cb73db"></a>

- `events_event_id_not_null` · `NOT NULL event_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-c5eece40b7c719e6"></a>

- `events_occurred_at_not_null` · `NOT NULL occurred_at` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-5df474c0672dae2f"></a>

- `events_pkey` · `PRIMARY KEY (event_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-f82290234552f61f"></a>

- `events_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 0..1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-7b8d80c66db05f69"></a>

- `events_pkey` · `CREATE UNIQUE INDEX events_pkey ON audit.events USING btree (event_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-3eab961e5cf611d6"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON audit.events FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-941c2570bb11d2f0"></a>

### table `audit.public_changes`

**internal** · routine:governance.adopt_taxonomy_release(uuid,uuid,date,date,text) writes this object (inferred)

[003_governance](../../../deploy/003_governance.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `change_sequence` | `bigint` | no | identity always |
| `entity_id` | `uuid` | no |  |
| `publication_id` | `uuid` | no |  |
| `resource_kind` | `text` | no |  |
| `changed_at` | `timestamp with time zone` | no | clock_timestamp() |
| `reason` | `text` | no |  |

<a id="obj-c3363f311fea8380"></a>

- `public_changes_change_sequence_not_null` · `NOT NULL change_sequence` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-4c4590e2cfbfbdde"></a>

- `public_changes_changed_at_not_null` · `NOT NULL changed_at` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-598c78dadf5874dc"></a>

- `public_changes_entity_id_fkey` · `FOREIGN KEY (entity_id) REFERENCES data.entities(entity_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..many children to 1 parent · [`table:data.entities`](data.md#obj-b5b87aa5648d610e)

<a id="obj-26df1a739984555f"></a>

- `public_changes_entity_id_not_null` · `NOT NULL entity_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-1a70be8f161c715d"></a>

- `public_changes_pkey` · `PRIMARY KEY (change_sequence)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-e884f42c83908e9b"></a>

- `public_changes_publication_id_fkey` · `FOREIGN KEY (publication_id) REFERENCES governance.publications(publication_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..many children to 1 parent · [`table:governance.publications`](governance.md#obj-c3d74ce6cff00a3f)

<a id="obj-58f4cf3221b533d0"></a>

- `public_changes_publication_id_not_null` · `NOT NULL publication_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-eca0db0e4e84262f"></a>

- `public_changes_reason_not_null` · `NOT NULL reason` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-6d00abd398c59a8d"></a>

- `public_changes_resource_kind_not_null` · `NOT NULL resource_kind` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-35b1e0d519197f42"></a>

- `public_changes_pkey` · `CREATE UNIQUE INDEX public_changes_pkey ON audit.public_changes USING btree (change_sequence)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-e4b21eb242ef849a"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON audit.public_changes FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [003_governance](../../../deploy/003_governance.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)
