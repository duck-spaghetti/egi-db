# catalogue.corrections

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Exact revision saved independently of the associated review decision.

**table** · internal · `010_moderation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `decision_id` | `uuid` | no |  | Moderation decision that produced the corrected item or listing version. |
| `listing_version` | `uuid` | yes |  | Exact listing revision identifier. |
| `item_version` | `uuid` | yes |  | Immutable exact version of a source item. |

## Keys and rules

- `corrections_check` · `CHECK ((num_nonnulls(listing_version, item_version) = 1))`
- `corrections_decision_id_fkey` · `FOREIGN KEY (decision_id) REFERENCES catalogue.decisions(decision_id)`
  - 0..1 children to 1 parent · [`table:catalogue.decisions`](table-catalogue-decisions.md)
- `corrections_item_version_fkey` · `FOREIGN KEY (item_version) REFERENCES preparation.item_versions(item_version)`
  - 0..many children to 0..1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `corrections_listing_version_fkey` · `FOREIGN KEY (listing_version) REFERENCES catalogue.listing_versions(listing_version)`
  - 0..many children to 0..1 parent · [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md)
- `corrections_pkey` · `PRIMARY KEY (decision_id)`
- `corrections_pkey` · `CREATE UNIQUE INDEX corrections_pkey ON catalogue.corrections USING btree (decision_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Write · [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md)

## Connections

- Target of reads (catalogue) · [`view:catalogue.prepared_reports`](view-catalogue-prepared-reports.md)
- Target of writes (inferred) · [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md)
