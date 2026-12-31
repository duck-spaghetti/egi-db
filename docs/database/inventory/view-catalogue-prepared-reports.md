# catalogue.prepared_reports

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/editorial.md) · [Index](inventory-catalogue.md)

Single private working item linked to a submitted service by the preparation decision.

**view** · internal · `018_editorial_safeguards`

View options · `security_barrier=true`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `report_id` | `uuid` | yes |  | Immutable report of origin. |
| `catalogue_id` | `uuid` | yes |  | Only catalogue allowed to review and adopt the working item. |
| `preparation_id` | `uuid` | yes |  | Private workspace created by the moderator. |
| `item_id` | `uuid` | yes |  | Stable working service, distinct from the original intake draft. |
| `accepted_version` | `uuid` | yes |  | Exact reviewed pin or null until final acceptance. |

```sql
 SELECT d.report_id,
    r.catalogue_id,
    v.preparation_id,
    v.item_id,
    e.accepted_version
   FROM ((((catalogue.decisions d
     JOIN catalogue.reports r USING (report_id))
     JOIN catalogue.entries e USING (report_id, entry_id))
     JOIN catalogue.corrections k USING (decision_id))
     JOIN preparation.item_versions v ON ((v.item_version = k.item_version)))
  WHERE (d.action = 'prepare'::text);
```

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)

## Connections

- Reads (catalogue) · [`table:catalogue.corrections`](table-catalogue-corrections.md), [`table:catalogue.decisions`](table-catalogue-decisions.md), [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.reports`](table-catalogue-reports.md), [`table:preparation.item_versions`](table-preparation-item-versions.md)
- Target of reads (inferred) · [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:catalogue.check_visitor_release()`](routine-catalogue-check-visitor-release-98e5c40a5c.md), [`routine:catalogue.intake_guard()`](routine-catalogue-intake-guard-792cc804c7.md), [`routine:catalogue.trace_release(uuid,boolean)`](routine-catalogue-trace-release-e34d6ca1b3.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
