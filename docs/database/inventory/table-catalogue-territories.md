# catalogue.territories

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

One exact coverage boundary for a catalogue configuration.

**table** · internal · `009_catalogue`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep historical selection and decisions. Recheck current visibility on every outward read.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `configuration_id` | `uuid` | no |  | Exact immutable model and cost configuration. |
| `territory_id` | `uuid` | no |  | Geographic scope. Null leaves this rule independent of territory. |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |

## Keys and rules

- `territories_configuration_id_fkey` · `FOREIGN KEY (configuration_id) REFERENCES catalogue.configurations(configuration_id)`
  - 0..many children to 1 parent · [`table:catalogue.configurations`](table-catalogue-configurations.md)
- `territories_pkey` · `PRIMARY KEY (configuration_id, territory_id)`
- `territories_territory_id_revision_id_fkey` · `FOREIGN KEY (territory_id, revision_id) REFERENCES geo.territory_revisions(territory_id, revision_id)`
  - 0..many children to 1 parent · [`table:geo.territory_revisions`](table-geo-territory-revisions.md)
- `territories_pkey` · `CREATE UNIQUE INDEX territories_pkey ON catalogue.territories USING btree (configuration_id, territory_id)`

## Connections

- Target of reads (inferred) · [`routine:api.catalogue_overview(uuid)`](routine-api-catalogue-overview-487dbca362.md), [`routine:api.catalogue_snapshot(uuid,text,uuid,uuid,uuid,text,timestamp with time zone,uuid)`](routine-api-catalogue-snapshot-7483e7b875.md), [`routine:api.catalogues(boolean)`](routine-api-catalogues-e00ed06cc9.md), [`routine:api.service_area(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-service-area-dbe6e8dde1.md), [`routine:catalogue.area_allowed(jsonb,uuid,uuid,uuid)`](routine-catalogue-area-allowed-1a78a5af1e.md), [`routine:catalogue.automated(uuid,uuid,uuid,text)`](routine-catalogue-automated-5e424dc598.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md), [`routine:catalogue.route(catalogue.reports)`](routine-catalogue-route-dbf2a1f2be.md)
- Target of writes (inferred) · [`routine:catalogue.coverage(uuid,uuid,uuid[])`](routine-catalogue-coverage-486cb13057.md)
