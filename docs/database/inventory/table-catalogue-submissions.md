# catalogue.submissions

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Separately expiring personal data for a receipt.

**table** · internal · `010_moderation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Contact access expires after 90 days. The maintenance sweep removes expired details and retains the receipt.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `report_id` | `uuid` | no |  | Report to which the private submission details belong. |
| `details` | `jsonb` | no |  | Private submitter contact metadata, accessible only with additional evidence permission. |
| `expires_at` | `timestamp with time zone` | no | (clock_timestamp() + '90 days'::interval) | Exclusive deadline for access to private submission details, 90 days after receipt. |

## Keys and rules

- `submissions_details_check` · `CHECK (((jsonb_typeof(details) = 'object'::text) AND (octet_length((details)::text) <= 8192)))`
- `submissions_pkey` · `PRIMARY KEY (report_id)`
- `submissions_report_id_fkey` · `FOREIGN KEY (report_id) REFERENCES catalogue.reports(report_id)`
  - 0..1 children to 1 parent · [`table:catalogue.reports`](table-catalogue-reports.md)
- `submissions_pkey` · `CREATE UNIQUE INDEX submissions_pkey ON catalogue.submissions USING btree (report_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.maintenance_sweep(integer,boolean)`](routine-api-maintenance-sweep-dccf7570d0.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.visitor_cleanup(integer,boolean)`](routine-api-visitor-cleanup-9af357da41.md)
- Write · [`routine:api.maintenance_sweep(integer,boolean)`](routine-api-maintenance-sweep-dccf7570d0.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.visitor_cleanup(integer,boolean)`](routine-api-visitor-cleanup-9af357da41.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)

## Connections

- Target of reads (inferred) · [`routine:api.maintenance_sweep(integer,boolean)`](routine-api-maintenance-sweep-dccf7570d0.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.visitor_cleanup(integer,boolean)`](routine-api-visitor-cleanup-9af357da41.md)
- Target of writes (inferred) · [`routine:api.maintenance_sweep(integer,boolean)`](routine-api-maintenance-sweep-dccf7570d0.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.visitor_cleanup(integer,boolean)`](routine-api-visitor-cleanup-9af357da41.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)
