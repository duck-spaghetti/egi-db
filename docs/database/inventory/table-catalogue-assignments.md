# catalogue.assignments

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

One territorial destination or the general fallback during a routing interval.

**table** · internal · `010_moderation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `assignment_id` | `bigint` | no | identity always | Durable routing event, retained after relocation. |
| `report_id` | `uuid` | no |  | Report routed to this inbox. |
| `revision` | `bigint` | no |  | Report revision at the time of this inbox routing. |
| `territory_id` | `uuid` | yes |  | Destination territory of this inbox assignment. Null for the general inbox. |
| `revision_id` | `uuid` | yes |  | Territory revision used for routing. Null for the general inbox. |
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

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_inbox(uuid,boolean,uuid,boolean,integer,integer)`](routine-api-report-inbox-c2925d8379.md)
- Write · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_cancel(uuid,uuid,uuid,text)`](routine-api-adoption-cancel-269379db83.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_relocate(uuid,uuid,bigint,double precision,double precision,text)`](routine-api-report-relocate-41820fbe0e.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)

## Connections

- Target of owned by (catalogue) · [`sequence:catalogue.assignments_assignment_id_seq`](sequence-catalogue-assignments-assignment-id-seq.md)
- Target of reads (inferred) · [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_inbox(uuid,boolean,uuid,boolean,integer,integer)`](routine-api-report-inbox-c2925d8379.md)
- Target of writes (inferred) · [`routine:catalogue.route(catalogue.reports)`](routine-catalogue-route-dbf2a1f2be.md)
