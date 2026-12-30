# catalogue.assignments

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

One territorial destination or the general fallback during a routing interval.

**table** · internal · `010_moderation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep historical selection and decisions. Recheck current visibility on every outward read.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `assignment_id` | `bigint` | no | identity always | Durable routing event, retained after relocation. |
| `report_id` | `uuid` | no |  | Stable receipt shared by all routed copies of a report. |
| `revision` | `bigint` | no |  | Monotone workspace revision guarding confirmation. |
| `territory_id` | `uuid` | yes |  | Geographic scope. Null leaves this rule independent of territory. |
| `revision_id` | `uuid` | yes |  | Identifier of an exact immutable revision. |
| `assigned_at` | `timestamp with time zone` | no | clock_timestamp() | When this destination was assigned. |
| `retired_at` | `timestamp with time zone` | yes |  | Superseded route time or null for a current inbox. |

## Keys and rules

- `assignments_check` · `CHECK (((territory_id IS NULL) = (revision_id IS NULL)))`
- `assignments_pkey` · `PRIMARY KEY (assignment_id)`
- `assignments_report_id_fkey` · `FOREIGN KEY (report_id) REFERENCES catalogue.reports(report_id)`
  - 0..many children to 1 parent · [`table:catalogue.reports`](table-catalogue-reports.md)
- `assignments_territory_id_revision_id_fkey` · `FOREIGN KEY (territory_id, revision_id) REFERENCES geo.territory_revisions(territory_id, revision_id)`
  - 0..many children to 0..1 parent · [`table:geo.territory_revisions`](table-geo-territory-revisions.md)
- `assignments_pkey` · `CREATE UNIQUE INDEX assignments_pkey ON catalogue.assignments USING btree (assignment_id)`
- `current_inbox` · `CREATE INDEX current_inbox ON catalogue.assignments USING btree (territory_id, report_id) WHERE (retired_at IS NULL)`
- `one_route` · `CREATE UNIQUE INDEX one_route ON catalogue.assignments USING btree (report_id, territory_id) NULLS NOT DISTINCT WHERE (retired_at IS NULL)`

## Connections

- Target of owned by (catalogue) · [`sequence:catalogue.assignments_assignment_id_seq`](sequence-catalogue-assignments-assignment-id-seq.md)
- Target of reads (inferred) · [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_inbox(uuid,boolean,uuid,boolean,integer,integer)`](routine-api-report-inbox-c2925d8379.md)
- Target of writes (inferred) · [`routine:catalogue.route(catalogue.reports)`](routine-catalogue-route-dbf2a1f2be.md)
