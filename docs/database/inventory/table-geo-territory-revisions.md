# geo.territory_revisions

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

One name and optional boundary at an exact version.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep referenced builds and past decisions. Re-evaluate positions after address changes.

Keep requests, raw observations and attribution private. Project only authorized reference data or eligible positions.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `territory_id` | `uuid` | no |  | Stable geographic area. Its boundary is versioned independently. |
| `revision_id` | `uuid` | no | gen_random_uuid() | Identifier of an exact immutable revision. |
| `name` | `text` | no |  | Display name preserved as entered. |
| `boundary` | `public.geometry(MultiPolygon,4326)` | yes |  | Optional reviewed area in EPSG:4326. Absence implies no polygon inference. |
| `actor_id` | `uuid` | no |  | Human or registered service actor responsible for this action. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `territory_revisions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `territory_revisions_boundary_check` · `CHECK (((boundary IS NULL) OR (public.st_isvalid(boundary) AND (NOT public.st_isempty(boundary)) AND public.st_coveredby(boundary, public.st_makeenvelope(('-180'::integer)::double precision, ('-90'::integer)::double precision, (180)::double precision, (90)::double precision, 4326)))))`
- `territory_revisions_name_check` · `CHECK (access.has_text(name))`
- `territory_revisions_pkey` · `PRIMARY KEY (revision_id)`
- `territory_revisions_territory_id_fkey` · `FOREIGN KEY (territory_id) REFERENCES geo.territories(territory_id)`
  - 0..many children to 1 parent · [`table:geo.territories`](table-geo-territories.md)
- `territory_revisions_territory_id_revision_id_key` · `UNIQUE (territory_id, revision_id)`
- `territory_revisions_pkey` · `CREATE UNIQUE INDEX territory_revisions_pkey ON geo.territory_revisions USING btree (revision_id)`
- `territory_revisions_territory_id_revision_id_key` · `CREATE UNIQUE INDEX territory_revisions_territory_id_revision_id_key ON geo.territory_revisions USING btree (territory_id, revision_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON geo.territory_revisions FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_cancel(uuid,uuid,uuid,text)`](routine-api-adoption-cancel-269379db83.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.catalogues(boolean)`](routine-api-catalogues-e00ed06cc9.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_relocate(uuid,uuid,bigint,double precision,double precision,text)`](routine-api-report-relocate-41820fbe0e.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.territories()`](routine-api-territories-e44a44b156.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)
- Write · [`routine:api.territory_save(text,uuid,text,jsonb)`](routine-api-territory-save-1a49991a5e.md)

## Connections

- Target of reads (inferred) · [`routine:api.catalogues(boolean)`](routine-api-catalogues-e00ed06cc9.md), [`routine:api.territories()`](routine-api-territories-e44a44b156.md), [`routine:catalogue.route(catalogue.reports)`](routine-catalogue-route-dbf2a1f2be.md)
- Target of references (catalogue) · [`constraint:catalogue.assignments.assignments_territory_id_revision_id_fkey`](table-catalogue-assignments.md), [`constraint:catalogue.territories.territories_territory_id_revision_id_fkey`](table-catalogue-territories.md), [`constraint:geo.service_coverage.service_coverage_territory_id_revision_id_fkey`](table-geo-service-coverage.md), [`constraint:geo.territories.territory_head`](table-geo-territories.md)
- Target of writes (inferred) · [`routine:api.territory_save(text,uuid,text,jsonb)`](routine-api-territory-save-1a49991a5e.md)
