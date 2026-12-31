# catalogue.decisions

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Immutable relocation or entry decision with actor, reason and before and after context.

**table** · internal · `010_moderation` → `018_editorial_safeguards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `decision_id` | `uuid` | no | gen_random_uuid() | Moderation action at one report revision. |
| `report_id` | `uuid` | no |  | Report affected by the moderation action. |
| `entry_id` | `uuid` | yes |  | Reviewed entry. Null for a routing change affecting every entry. |
| `revision` | `bigint` | no |  | Report revision produced by the recorded moderation decision. |
| `actor_id` | `uuid` | no |  | Human or registered service actor responsible for this action. |
| `action` | `text` | no |  | Recorded operation on the subject. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `details` | `jsonb` | no |  | Additional event facts. Never store credentials. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `decisions_action_check` · `CHECK ((action = ANY (ARRAY['defer'::text, 'resume'::text, 'dismiss'::text, 'accept'::text, 'resolve'::text, 'reopen'::text, 'relocate'::text, 'correction'::text, 'applied'::text, 'cancelled'::text, 'prepare'::text])))`
- `decisions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `decisions_entry_id_fkey` · `FOREIGN KEY (entry_id) REFERENCES catalogue.entries(entry_id)`
  - 0..many children to 0..1 parent · [`table:catalogue.entries`](table-catalogue-entries.md)
- `decisions_pkey` · `PRIMARY KEY (decision_id)`
- `decisions_reason_check` · `CHECK (access.has_text(reason))`
- `decisions_report_id_fkey` · `FOREIGN KEY (report_id) REFERENCES catalogue.reports(report_id)`
  - 0..many children to 1 parent · [`table:catalogue.reports`](table-catalogue-reports.md)
- `decisions_report_id_revision_key` · `UNIQUE (report_id, revision)`
- `decisions_pkey` · `CREATE UNIQUE INDEX decisions_pkey ON catalogue.decisions USING btree (decision_id)`
- `decisions_report_id_revision_key` · `CREATE UNIQUE INDEX decisions_report_id_revision_key ON catalogue.decisions USING btree (report_id, revision)`
- `one_preparation_per_report` · `CREATE UNIQUE INDEX one_preparation_per_report ON catalogue.decisions USING btree (report_id) WHERE (action = 'prepare'::text)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON catalogue.decisions FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.activity(timestamp with time zone,integer,integer)`](routine-api-activity-5662a8bfe1.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.visitor_status(text)`](routine-api-visitor-status-6c6c65a71e.md)
- Write · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_cancel(uuid,uuid,uuid,text)`](routine-api-adoption-cancel-269379db83.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_relocate(uuid,uuid,bigint,double precision,double precision,text)`](routine-api-report-relocate-41820fbe0e.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md)

## Connections

- Target of mentions (inferred) · [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md)
- Target of reads (catalogue) · [`view:catalogue.prepared_reports`](view-catalogue-prepared-reports.md)
- Target of reads (inferred) · [`routine:api.activity(timestamp with time zone,integer,integer)`](routine-api-activity-5662a8bfe1.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.visitor_status(text)`](routine-api-visitor-status-6c6c65a71e.md)
- Target of references (catalogue) · [`constraint:catalogue.corrections.corrections_decision_id_fkey`](table-catalogue-corrections.md)
- Target of writes (inferred) · [`routine:catalogue.report_log(catalogue.reports,uuid,uuid,text,text,jsonb)`](routine-catalogue-report-log-6e2a8e7c6e.md)
