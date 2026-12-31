# catalogue.moderation_withdrawals

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Explicit withdrawal of a version and any separately authorized reinstatement.

**table** · internal · `010_moderation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `withdrawal_id` | `uuid` | no | gen_random_uuid() | Explicit moderation action authorizing an exclusion. |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `listing_id` | `uuid` | no |  | Catalogue-local identity with its own selection history. |
| `listing_version` | `uuid` | no |  | Exact listing revision identifier. |
| `actor_id` | `uuid` | no |  | Human or registered service actor responsible for this action. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `reinstated_by` | `uuid` | yes |  | Reviewer authorizing the reversal. Absent for a current exclusion. |
| `reinstated_at` | `timestamp with time zone` | yes |  | Time of explicit reinstatement, otherwise null. |
| `reinstatement_reason` | `text` | yes |  | Required rationale if the withdrawal is reversed. |

## Keys and rules

- `moderation_withdrawals_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `moderation_withdrawals_catalogue_id_listing_id_fkey` · `FOREIGN KEY (catalogue_id, listing_id) REFERENCES catalogue.listings(catalogue_id, listing_id)`
  - 0..many children to 1 parent · [`table:catalogue.listings`](table-catalogue-listings.md)
- `moderation_withdrawals_check` · `CHECK ((((reinstated_at IS NULL) AND (reinstated_by IS NULL) AND (reinstatement_reason IS NULL)) OR ((reinstated_at IS NOT NULL) AND (reinstated_by IS NOT NULL) AND access.has_text(reinstatement_reason))))`
- `moderation_withdrawals_listing_id_listing_version_fkey` · `FOREIGN KEY (listing_id, listing_version) REFERENCES catalogue.listing_versions(listing_id, listing_version)`
  - 0..many children to 1 parent · [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md)
- `moderation_withdrawals_pkey` · `PRIMARY KEY (withdrawal_id)`
- `moderation_withdrawals_reason_check` · `CHECK (access.has_text(reason))`
- `moderation_withdrawals_reinstated_by_fkey` · `FOREIGN KEY (reinstated_by) REFERENCES access.actors(actor_id)`
  - 0..many children to 0..1 parent · [`table:access.actors`](table-access-actors.md)
- `active_withdrawal` · `CREATE UNIQUE INDEX active_withdrawal ON catalogue.moderation_withdrawals USING btree (listing_id) WHERE (reinstated_at IS NULL)`
- `moderation_withdrawals_pkey` · `CREATE UNIQUE INDEX moderation_withdrawals_pkey ON catalogue.moderation_withdrawals USING btree (withdrawal_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.contributions(uuid,uuid,uuid,integer,integer)`](routine-api-contributions-d596488500.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.reinstate_listing(uuid,uuid,text)`](routine-api-reinstate-listing-2959fe6530.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md), [`routine:api.withdraw_listing(uuid,uuid,uuid,text)`](routine-api-withdraw-listing-a4955ce5e8.md), [`routine:api.withdrawal_status(uuid,uuid,text[])`](routine-api-withdrawal-status-af1901b63f.md)
- Write · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.reinstate_listing(uuid,uuid,text)`](routine-api-reinstate-listing-2959fe6530.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.withdraw_listing(uuid,uuid,uuid,text)`](routine-api-withdraw-listing-a4955ce5e8.md)

## Connections

- Target of mentions (inferred) · [`routine:api.reinstate_listing(uuid,uuid,text)`](routine-api-reinstate-listing-2959fe6530.md)
- Target of reads (inferred) · [`routine:api.reinstate_listing(uuid,uuid,text)`](routine-api-reinstate-listing-2959fe6530.md), [`routine:api.withdraw_listing(uuid,uuid,uuid,text)`](routine-api-withdraw-listing-a4955ce5e8.md), [`routine:api.withdrawal_status(uuid,uuid,text[])`](routine-api-withdrawal-status-af1901b63f.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md), [`routine:catalogue.visible(uuid,uuid)`](routine-catalogue-visible-b68977b35b.md)
- Target of writes (inferred) · [`routine:api.reinstate_listing(uuid,uuid,text)`](routine-api-reinstate-listing-2959fe6530.md), [`routine:catalogue.record_withdrawal()`](routine-catalogue-record-withdrawal-2651de1870.md)
