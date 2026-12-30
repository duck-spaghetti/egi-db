# catalogue.entries

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

One proposed change and its review status. Raw entries never become public fields.

**table** · internal · `010_moderation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep historical selection and decisions. Recheck current visibility on every outward read.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `entry_id` | `uuid` | no | gen_random_uuid() | One independently reviewable entry in a report. |
| `report_id` | `uuid` | no |  | Stable receipt shared by all routed copies of a report. |
| `ordinal` | `integer` | no |  | One-based position in the ordered collection. |
| `body` | `jsonb` | no |  | Original validated request for exact replay comparison. |
| `state` | `text` | no | 'open'::text | Current review state, independent of publication. |
| `accepted_version` | `uuid` | yes |  | Exact reviewed new service, null before acceptance or after reopening. |

## Keys and rules

- `entries_accepted_version_fkey` · `FOREIGN KEY (accepted_version) REFERENCES preparation.item_versions(item_version)`
  - 0..many children to 0..1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `entries_body_check` · `CHECK (((jsonb_typeof(body) = 'object'::text) AND (octet_length((body)::text) <= 131072)))`
- `entries_ordinal_check` · `CHECK ((ordinal > 0))`
- `entries_pkey` · `PRIMARY KEY (entry_id)`
- `entries_report_id_fkey` · `FOREIGN KEY (report_id) REFERENCES catalogue.reports(report_id)`
  - 0..many children to 1 parent · [`table:catalogue.reports`](table-catalogue-reports.md)
- `entries_report_id_ordinal_key` · `UNIQUE (report_id, ordinal)`
- `entries_state_check` · `CHECK ((state = ANY (ARRAY['open'::text, 'deferred'::text, 'dismissed'::text, 'accepted'::text, 'resolved'::text])))`
- `entries_pkey` · `CREATE UNIQUE INDEX entries_pkey ON catalogue.entries USING btree (entry_id)`
- `entries_report_id_ordinal_key` · `CREATE UNIQUE INDEX entries_report_id_ordinal_key ON catalogue.entries USING btree (report_id, ordinal)`
- `review_by_version` · `CREATE INDEX review_by_version ON catalogue.entries USING btree (accepted_version) WHERE (accepted_version IS NOT NULL)`

## Connections

- Target of mentions (inferred) · [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:catalogue.settle_comparison()`](routine-catalogue-settle-comparison-ed6f224118.md)
- Target of reads (inferred) · [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_inbox(uuid,boolean,uuid,boolean,integer,integer)`](routine-api-report-inbox-c2925d8379.md), [`routine:catalogue.assert_releasable(catalogue.releases,uuid)`](routine-catalogue-assert-releasable-52dbd4fb25.md), [`routine:catalogue.intake_ready(uuid,uuid)`](routine-catalogue-intake-ready-b0f2a29599.md), [`routine:catalogue.settle_comparison()`](routine-catalogue-settle-comparison-ed6f224118.md)
- Target of references (catalogue) · [`constraint:catalogue.decisions.decisions_entry_id_fkey`](table-catalogue-decisions.md)
- Target of writes (inferred) · [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:catalogue.settle_comparison()`](routine-catalogue-settle-comparison-ed6f224118.md), [`routine:catalogue.signal_candidate()`](routine-catalogue-signal-candidate-13e8db23bc.md), [`routine:catalogue.signal_change()`](routine-catalogue-signal-change-ebcaff1d78.md), [`routine:catalogue.signal_gap()`](routine-catalogue-signal-gap-af1d18cdfd.md)
