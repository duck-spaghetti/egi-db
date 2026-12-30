# geo.territory_revisions

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

One name and optional boundary at an exact version.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep referenced builds and past decisions. Re-evaluate positions after address changes.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `territory_id` | `uuid` | no |  | Geographic scope. Null leaves this rule independent of territory. |
| `revision_id` | `uuid` | no | gen_random_uuid() | Identifier of an exact immutable revision. |
| `name` | `text` | no |  | Display name preserved as entered. |
| `boundary` | `public.geometry(MultiPolygon,4326)` | yes |  | Optional reviewed area in EPSG:4326. Absence implies no polygon inference. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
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

## Connections

- Target of reads (inferred) · [`routine:api.catalogues(boolean)`](routine-api-catalogues-e00ed06cc9.md), [`routine:api.territories()`](routine-api-territories-e44a44b156.md), [`routine:catalogue.route(catalogue.reports)`](routine-catalogue-route-dbf2a1f2be.md)
- Target of references (catalogue) · [`constraint:catalogue.assignments.assignments_territory_id_revision_id_fkey`](table-catalogue-assignments.md), [`constraint:catalogue.territories.territories_territory_id_revision_id_fkey`](table-catalogue-territories.md), [`constraint:geo.service_coverage.service_coverage_territory_id_revision_id_fkey`](table-geo-service-coverage.md), [`constraint:geo.territories.territory_head`](table-geo-territories.md)
- Target of writes (inferred) · [`routine:api.territory_save(text,uuid,text,jsonb)`](routine-api-territory-save-1a49991a5e.md)
