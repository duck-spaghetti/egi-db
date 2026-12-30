# cards.entity_revisions

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

One immutable description in its owning scope, with exact prior and attributed reason.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Immutable revisions preserve explicit clears, sites and evidence for older releases.

The complete body is private. Public output requires an authorized projection, field filtering and current restrictions.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no | gen_random_uuid() | Identifier of an exact immutable revision. |
| `entity_id` | `uuid` | no |  | Stable typed entity, independent of the selected revision. |
| `kind` | `text` | no |  | Type of the exact entity. The revision must agree with the permanent entity type. |
| `prior` | `uuid` | yes |  | Preceding version, absent for a new identity. |
| `domain` | `text` | no |  | Registered scope type that owns the revision. |
| `resource_id` | `uuid` | no |  | Preparation or catalogue in which this revision was recorded. |
| `actor_id` | `uuid` | no |  | Human or registered service actor responsible for this action. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `name` | `text` | no |  | Display name preserved as entered. |
| `description` | `text` | yes |  | Optional descriptive text in the original language. |
| `original_language` | `text` | no |  | Registered language of the original description. |
| `body` | `jsonb` | no |  | Full private input including extensions. Public reads use an allowlist. |
| `digest` | `text` | no |  | SHA-256 of canonical JSONB text in UTF-8. |

## Keys and rules

- `entity_revisions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `entity_revisions_body_check` · `CHECK (((jsonb_typeof(body) = 'object'::text) AND (octet_length((body)::text) <= 2097152)))`
- `entity_revisions_domain_check` · `CHECK ((domain = ANY (ARRAY['preparation'::text, 'catalogue'::text])))`
- `entity_revisions_domain_resource_id_fkey` · `FOREIGN KEY (domain, resource_id) REFERENCES access.scopes(kind, id)`
  - 0..many children to 1 parent · [`table:access.scopes`](table-access-scopes.md)
- `entity_revisions_entity_id_kind_fkey` · `FOREIGN KEY (entity_id, kind) REFERENCES cards.entities(entity_id, kind)`
  - 0..many children to 1 parent · [`table:cards.entities`](table-cards-entities.md)
- `entity_revisions_entity_id_prior_fkey` · `FOREIGN KEY (entity_id, prior) REFERENCES cards.entity_revisions(entity_id, revision_id)`
  - 0..many children to 0..1 parent · [`table:cards.entity_revisions`](table-cards-entity-revisions.md)
- `entity_revisions_entity_id_revision_id_key` · `UNIQUE (entity_id, revision_id)`
- `entity_revisions_name_check` · `CHECK ((access.has_text(name) AND (length(name) <= 1000)))`
- `entity_revisions_original_language_fkey` · `FOREIGN KEY (original_language) REFERENCES i18n.languages(code)`
  - 0..many children to 1 parent · [`table:i18n.languages`](table-i18n-languages.md)
- `entity_revisions_pkey` · `PRIMARY KEY (revision_id)`
- `entity_revisions_reason_check` · `CHECK (access.has_text(reason))`
- `entity_revisions_revision_id_kind_key` · `UNIQUE (revision_id, kind)`
- `one_subtype` · `TRIGGER DEFERRABLE INITIALLY DEFERRED`
- `entity_history` · `CREATE INDEX entity_history ON cards.entity_revisions USING btree (entity_id, created_at DESC)`
- `entity_revisions_entity_id_revision_id_key` · `CREATE UNIQUE INDEX entity_revisions_entity_id_revision_id_key ON cards.entity_revisions USING btree (entity_id, revision_id)`
- `entity_revisions_pkey` · `CREATE UNIQUE INDEX entity_revisions_pkey ON cards.entity_revisions USING btree (revision_id)`
- `entity_revisions_revision_id_kind_key` · `CREATE UNIQUE INDEX entity_revisions_revision_id_kind_key ON cards.entity_revisions USING btree (revision_id, kind)`
- `revision_owner` · `CREATE INDEX revision_owner ON cards.entity_revisions USING btree (domain, resource_id, kind)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON cards.entity_revisions FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)
- `one_subtype` · `CREATE CONSTRAINT TRIGGER one_subtype AFTER INSERT ON cards.entity_revisions DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION cards.one_subtype()`
  - [`routine:cards.one_subtype()`](routine-cards-one-subtype-694809c311.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.preparation_history(uuid,uuid,integer,integer)`](routine-api-preparation-history-32fbdcbc17.md), [`routine:api.preparation_read(uuid,uuid,integer,integer)`](routine-api-preparation-read-a4d542bdbc.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_recovery_preview(uuid,uuid,uuid,text[])`](routine-api-preparation-recovery-preview-d8ad69ca05.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.sync_stage(uuid,uuid,jsonb)`](routine-api-sync-stage-9beab0fda4.md), [`routine:api.visibility_set(uuid,text,uuid,boolean,bigint,text)`](routine-api-visibility-set-2d9d6ad222.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)
- Write · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)

## Connections

- Target of mentions (inferred) · [`routine:cards.decide(uuid,uuid,uuid,text,jsonb,uuid[],uuid,text[])`](routine-cards-decide-fdfd12113e.md), [`routine:cards.require_reference(uuid,text,uuid,uuid,text)`](routine-cards-require-reference-76099f5a89.md), [`routine:catalogue.present(jsonb,uuid,uuid,uuid,uuid,uuid[],text)`](routine-catalogue-present-1058ad23a2.md)
- Target of reads (catalogue) · [`view:catalogue.shared_entities`](view-catalogue-shared-entities.md)
- Target of reads (inferred) · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.preparation_read(uuid,uuid,integer,integer)`](routine-api-preparation-read-a4d542bdbc.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_stage(uuid,uuid,jsonb)`](routine-api-sync-stage-9beab0fda4.md), [`routine:api.visibility_set(uuid,text,uuid,boolean,bigint,text)`](routine-api-visibility-set-2d9d6ad222.md), [`routine:cards.decide(uuid,uuid,uuid,text,jsonb,uuid[],uuid,text[])`](routine-cards-decide-fdfd12113e.md), [`routine:cards.eligible(uuid)`](routine-cards-eligible-3fa6831200.md), [`routine:cards.require_reference(uuid,text,uuid,uuid,text)`](routine-cards-require-reference-76099f5a89.md), [`routine:catalogue.compare(uuid,jsonb)`](routine-catalogue-compare-01ee8a08ae.md), [`routine:catalogue.corrected(uuid,uuid,uuid,jsonb,jsonb,uuid[],text)`](routine-catalogue-corrected-fec44733b7.md), [`routine:catalogue.field_history(uuid[],boolean)`](routine-catalogue-field-history-cbb9144550.md), [`routine:catalogue.matching(jsonb,uuid,uuid,uuid,jsonb)`](routine-catalogue-matching-bacb72be6f.md), [`routine:catalogue.organizations(jsonb,uuid)`](routine-catalogue-organizations-98c68d567b.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md), [`routine:catalogue.places(jsonb,uuid,uuid,boolean)`](routine-catalogue-places-f78287aa35.md), [`routine:catalogue.present(jsonb,uuid,uuid,uuid,uuid,uuid[],text)`](routine-catalogue-present-1058ad23a2.md), [`routine:catalogue.trace_release(uuid,boolean)`](routine-catalogue-trace-release-e34d6ca1b3.md), [`routine:hsds.graph(jsonb)`](routine-hsds-graph-f640ecc1dd.md), [`routine:preparation.body(uuid)`](routine-preparation-body-06dcf5dcb1.md)
- Target of references (catalogue) · [`constraint:cards.components.components_revision_id_fkey`](table-cards-components.md), [`constraint:cards.entity_revisions.entity_revisions_entity_id_prior_fkey`](table-cards-entity-revisions.md), [`constraint:cards.location_revisions.location_revisions_revision_id_kind_fkey`](table-cards-location-revisions.md), [`constraint:cards.organization_links.organization_links_revision_id_fkey`](table-cards-organization-links.md), [`constraint:cards.organization_revisions.organization_revisions_revision_id_kind_fkey`](table-cards-organization-revisions.md), [`constraint:cards.revision_territories.revision_territories_revision_id_fkey`](table-cards-revision-territories.md), [`constraint:cards.service_revisions.service_revisions_revision_id_kind_fkey`](table-cards-service-revisions.md), [`constraint:cards.value_decisions.value_decisions_revision_id_fkey`](table-cards-value-decisions.md), [`constraint:catalogue.release_dependencies.release_dependencies_revision_id_fkey`](table-catalogue-release-dependencies.md), [`constraint:i18n.revision_content_links.revision_content_links_revision_id_fkey`](table-i18n-revision-content-links.md), [`constraint:preparation.item_versions.item_versions_revision_id_fkey`](table-preparation-item-versions.md)
- Target of writes (inferred) · [`routine:cards.save(text,uuid,uuid,text,uuid,jsonb,text)`](routine-cards-save-8f2f06b62b.md)
