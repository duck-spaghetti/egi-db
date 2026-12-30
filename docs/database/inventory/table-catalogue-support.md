# catalogue.support

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

One contributing item version for a listing version. Sources have equal standing.

**table** · internal · `009_catalogue`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `listing_version` | `uuid` | no |  | Exact listing revision identifier. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `item_id` | `uuid` | no |  | Stable identity of the related preparation item. |
| `item_version` | `uuid` | no |  | Immutable exact version of a source item. |

## Keys and rules

- `support_listing_version_fkey` · `FOREIGN KEY (listing_version) REFERENCES catalogue.listing_versions(listing_version)`
  - 0..many children to 1 parent · [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md)
- `support_pkey` · `PRIMARY KEY (listing_version, item_id)`
- `support_preparation_id_item_id_item_version_fkey` · `FOREIGN KEY (preparation_id, item_id, item_version) REFERENCES preparation.item_versions(preparation_id, item_id, item_version)`
  - 0..many children to 1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `support_item` · `CREATE INDEX support_item ON catalogue.support USING btree (item_id, listing_version)`
- `support_pkey` · `CREATE UNIQUE INDEX support_pkey ON catalogue.support USING btree (listing_version, item_id)`
- `supported_item` · `CREATE INDEX supported_item ON catalogue.support USING btree (item_version, listing_version)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON catalogue.support FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.contributions(uuid,uuid,uuid,integer,integer)`](routine-api-contributions-d596488500.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.reinstate_listing(uuid,uuid,text)`](routine-api-reinstate-listing-2959fe6530.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.withdraw_listing(uuid,uuid,uuid,text)`](routine-api-withdraw-listing-a4955ce5e8.md)
- Write · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.withdraw_listing(uuid,uuid,uuid,text)`](routine-api-withdraw-listing-a4955ce5e8.md)

## Connections

- Target of reads (inferred) · [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.contributions(uuid,uuid,uuid,integer,integer)`](routine-api-contributions-d596488500.md), [`routine:api.reinstate_listing(uuid,uuid,text)`](routine-api-reinstate-listing-2959fe6530.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:catalogue.advance_simple(catalogue.adoptions,uuid,text)`](routine-catalogue-advance-simple-f0e2d2cc38.md), [`routine:catalogue.assert_releasable(catalogue.releases,uuid)`](routine-catalogue-assert-releasable-52dbd4fb25.md), [`routine:catalogue.attribution(jsonb,uuid)`](routine-catalogue-attribution-7deb47a5ae.md), [`routine:catalogue.check_visitor_release()`](routine-catalogue-check-visitor-release-98e5c40a5c.md), [`routine:catalogue.install_group(uuid,uuid,uuid,uuid,uuid[],uuid[],text)`](routine-catalogue-install-group-1f2b69d619.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md), [`routine:catalogue.proposed(uuid)`](routine-catalogue-proposed-039e4d4933.md), [`routine:catalogue.release_origins(uuid)`](routine-catalogue-release-origins-78af6e0918.md), [`routine:catalogue.trial_allowed(uuid,uuid,text,text,text)`](routine-catalogue-trial-allowed-fd3e6760b5.md)
- Target of writes (inferred) · [`routine:catalogue.advance_simple(catalogue.adoptions,uuid,text)`](routine-catalogue-advance-simple-f0e2d2cc38.md), [`routine:catalogue.install_group(uuid,uuid,uuid,uuid,uuid[],uuid[],text)`](routine-catalogue-install-group-1f2b69d619.md)
