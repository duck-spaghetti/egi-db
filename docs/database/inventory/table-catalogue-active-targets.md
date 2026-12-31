# catalogue.active_targets

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Current release targets used to validate incoming listing reports.

**table** · internal · `010_moderation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `listing_id` | `uuid` | no |  | Catalogue-local identity with its own selection history. |
| `listing_version` | `uuid` | no |  | Exact listing revision identifier. |

## Keys and rules

- `active_targets_catalogue_id_listing_id_fkey` · `FOREIGN KEY (catalogue_id, listing_id) REFERENCES catalogue.listings(catalogue_id, listing_id)`
  - 0..1 children to 1 parent · [`table:catalogue.listings`](table-catalogue-listings.md)
- `active_targets_listing_id_listing_version_fkey` · `FOREIGN KEY (listing_id, listing_version) REFERENCES catalogue.listing_versions(listing_id, listing_version)`
  - 0..many children to 1 parent · [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md)
- `active_targets_pkey` · `PRIMARY KEY (catalogue_id, listing_id)`
- `active_targets_pkey` · `CREATE UNIQUE INDEX active_targets_pkey ON catalogue.active_targets USING btree (catalogue_id, listing_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)
- Write · [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md)

## Connections

- Target of reads (inferred) · [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md)
- Target of writes (inferred) · [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md)
