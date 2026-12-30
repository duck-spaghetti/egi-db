# catalogue.release_inputs

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

One adopted preparation and exact selection per release.

**table** · internal · `011_publication`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep historical selection and decisions. Recheck current visibility on every outward read.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `release_id` | `uuid` | no |  | Immutable vocabulary edition. |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `adoption_id` | `uuid` | no |  | Immutable identity of a particular version and subset selection. |

## Keys and rules

- `release_inputs_catalogue_id_preparation_id_adoption_id_fkey` · `FOREIGN KEY (catalogue_id, preparation_id, adoption_id) REFERENCES catalogue.adoptions(catalogue_id, preparation_id, adoption_id)`
  - 0..many children to 1 parent · [`table:catalogue.adoptions`](table-catalogue-adoptions.md)
- `release_inputs_catalogue_id_release_id_fkey` · `FOREIGN KEY (catalogue_id, release_id) REFERENCES catalogue.releases(catalogue_id, release_id)`
  - 0..many children to 1 parent · [`table:catalogue.releases`](table-catalogue-releases.md)
- `release_inputs_pkey` · `PRIMARY KEY (release_id, preparation_id)`
- `release_adoption` · `CREATE INDEX release_adoption ON catalogue.release_inputs USING btree (adoption_id)`
- `release_inputs_pkey` · `CREATE UNIQUE INDEX release_inputs_pkey ON catalogue.release_inputs USING btree (release_id, preparation_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON catalogue.release_inputs FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of reads (inferred) · [`routine:api.contributions(uuid,uuid,uuid,integer,integer)`](routine-api-contributions-d596488500.md), [`routine:catalogue.assert_releasable(catalogue.releases,uuid)`](routine-catalogue-assert-releasable-52dbd4fb25.md), [`routine:catalogue.copy_release(catalogue.releases)`](routine-catalogue-copy-release-11e10d4961.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md), [`routine:hsds.graph(jsonb)`](routine-hsds-graph-f640ecc1dd.md)
- Target of writes (inferred) · [`routine:catalogue.copy_release(catalogue.releases)`](routine-catalogue-copy-release-11e10d4961.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md)
