# catalogue.submissions

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Separately expiring personal data for a receipt.

**table** · internal · `010_moderation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep historical selection and decisions. Recheck current visibility on every outward read.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `report_id` | `uuid` | no |  | Stable receipt shared by all routed copies of a report. |
| `details` | `jsonb` | no |  | Private submitter contact metadata, accessible only with additional evidence permission. |
| `expires_at` | `timestamp with time zone` | no | (clock_timestamp() + '90 days'::interval) | Absolute expiry, exclusive. |

## Keys and rules

- `submissions_details_check` · `CHECK (((jsonb_typeof(details) = 'object'::text) AND (octet_length((details)::text) <= 8192)))`
- `submissions_pkey` · `PRIMARY KEY (report_id)`
- `submissions_report_id_fkey` · `FOREIGN KEY (report_id) REFERENCES catalogue.reports(report_id)`
  - 0..1 children to 1 parent · [`table:catalogue.reports`](table-catalogue-reports.md)
- `submissions_pkey` · `CREATE UNIQUE INDEX submissions_pkey ON catalogue.submissions USING btree (report_id)`

## Connections

- Target of reads (inferred) · [`routine:api.maintenance_sweep(integer,boolean)`](routine-api-maintenance-sweep-dccf7570d0.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md)
- Target of writes (inferred) · [`routine:api.maintenance_sweep(integer,boolean)`](routine-api-maintenance-sweep-dccf7570d0.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md)
