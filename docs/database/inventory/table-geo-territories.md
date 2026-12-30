# geo.territories

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Named area with a pointer to its currently selected shape.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep referenced builds and past decisions. Re-evaluate positions after address changes.

Keep requests, raw observations and attribution private. Project only authorized reference data or eligible positions.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `territory_id` | `uuid` | no | gen_random_uuid() | Geographic scope. Null leaves this rule independent of territory. |
| `code` | `text` | no |  | Stable machine-readable code in this scope. |
| `head` | `uuid` | no |  | Currently selected immutable revision. |

## Keys and rules

- `territories_code_check` · `CHECK (access.has_text(code))`
- `territories_code_key` · `UNIQUE (code)`
- `territories_pkey` · `PRIMARY KEY (territory_id)`
- `territory_head` · `FOREIGN KEY (territory_id, head) REFERENCES geo.territory_revisions(territory_id, revision_id) DEFERRABLE INITIALLY DEFERRED`
  - 0..1 children to 1 parent · [`table:geo.territory_revisions`](table-geo-territory-revisions.md)
- `territories_code_key` · `CREATE UNIQUE INDEX territories_code_key ON geo.territories USING btree (code)`
- `territories_pkey` · `CREATE UNIQUE INDEX territories_pkey ON geo.territories USING btree (territory_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.catalogue_settings(uuid,bigint,text[],jsonb,uuid[],text)`](routine-api-catalogue-settings-717dbf8f9b.md), [`routine:api.catalogues(boolean)`](routine-api-catalogues-e00ed06cc9.md), [`routine:api.territories()`](routine-api-territories-e44a44b156.md), [`routine:api.territory_save(text,uuid,text,jsonb)`](routine-api-territory-save-1a49991a5e.md)
- Write · [`routine:api.territory_save(text,uuid,text,jsonb)`](routine-api-territory-save-1a49991a5e.md)

## Connections

- Target of mentions (inferred) · [`routine:api.territory_save(text,uuid,text,jsonb)`](routine-api-territory-save-1a49991a5e.md)
- Target of reads (inferred) · [`routine:api.catalogues(boolean)`](routine-api-catalogues-e00ed06cc9.md), [`routine:api.territories()`](routine-api-territories-e44a44b156.md), [`routine:api.territory_save(text,uuid,text,jsonb)`](routine-api-territory-save-1a49991a5e.md), [`routine:catalogue.coverage(uuid,uuid,uuid[])`](routine-catalogue-coverage-486cb13057.md)
- Target of references (catalogue) · [`constraint:access.automation_policies.automated_area`](table-access-automation-policies.md), [`constraint:cards.exception_calendars.exception_calendars_territory_id_fkey`](table-cards-exception-calendars.md), [`constraint:cards.revision_territories.revision_territories_territory_id_fkey`](table-cards-revision-territories.md), [`constraint:catalogue.release_coverage.release_coverage_territory_id_fkey`](table-catalogue-release-coverage.md), [`constraint:geo.territory_revisions.territory_revisions_territory_id_fkey`](table-geo-territory-revisions.md)
- Target of writes (inferred) · [`routine:api.territory_save(text,uuid,text,jsonb)`](routine-api-territory-save-1a49991a5e.md)
