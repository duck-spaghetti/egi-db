# catalogue.decisions

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Immutable relocation or entry decision with actor, reason and before and after context.

**table** · internal · `010_moderation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `decision_id` | `uuid` | no | gen_random_uuid() | Attributed field-level decision. |
| `report_id` | `uuid` | no |  | Stable receipt shared by all routed copies of a report. |
| `entry_id` | `uuid` | yes |  | Reviewed entry. Null for a routing change affecting every entry. |
| `revision` | `bigint` | no |  | Monotone workspace revision guarding confirmation. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `action` | `text` | no |  | Recorded operation on the subject. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `details` | `jsonb` | no |  | Additional event facts. Never store credentials. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `decisions_action_check` · `CHECK ((action = ANY (ARRAY['defer'::text, 'resume'::text, 'dismiss'::text, 'accept'::text, 'resolve'::text, 'reopen'::text, 'relocate'::text, 'correction'::text, 'applied'::text, 'cancelled'::text])))`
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
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON catalogue.decisions FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.activity(timestamp with time zone,integer,integer)`](routine-api-activity-5662a8bfe1.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md)
- Write · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_cancel(uuid,uuid,uuid,text)`](routine-api-adoption-cancel-269379db83.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid)`](routine-api-adoption-resolve-5ddf10c61d.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_relocate(uuid,uuid,bigint,double precision,double precision,text)`](routine-api-report-relocate-41820fbe0e.md)

## Connections

- Target of reads (inferred) · [`routine:api.activity(timestamp with time zone,integer,integer)`](routine-api-activity-5662a8bfe1.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md)
- Target of references (catalogue) · [`constraint:catalogue.corrections.corrections_decision_id_fkey`](table-catalogue-corrections.md)
- Target of writes (inferred) · [`routine:catalogue.report_log(catalogue.reports,uuid,uuid,text,text,jsonb)`](routine-catalogue-report-log-6e2a8e7c6e.md)
