# catalogue.public_changes

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

One committed cache invalidation for publication, withdrawal, intake or privacy.

**table** · internal · `011_publication`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep historical selection and decisions. Recheck current visibility on every outward read.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `change_id` | `bigint` | no | identity always | Change sequence for diagnostics. Use public_sequence as the local cache generation. |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `public_sequence` | `bigint` | no |  | Monotonic catalogue cache generation, including late restrictions. |
| `policy_version` | `bigint` | no |  | Local policy counter for consumer cache keys. |
| `active_release` | `uuid` | yes |  | Currently visible immutable release, null before the first activation. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `public_changes_active_release_fkey` · `FOREIGN KEY (active_release) REFERENCES catalogue.releases(release_id)`
  - 0..many children to 0..1 parent · [`table:catalogue.releases`](table-catalogue-releases.md)
- `public_changes_catalogue_id_fkey` · `FOREIGN KEY (catalogue_id) REFERENCES catalogue.catalogues(catalogue_id)`
  - 0..many children to 1 parent · [`table:catalogue.catalogues`](table-catalogue-catalogues.md)
- `public_changes_catalogue_id_public_sequence_key` · `UNIQUE (catalogue_id, public_sequence)`
- `public_changes_pkey` · `PRIMARY KEY (change_id)`
- `public_changes_catalogue_id_public_sequence_key` · `CREATE UNIQUE INDEX public_changes_catalogue_id_public_sequence_key ON catalogue.public_changes USING btree (catalogue_id, public_sequence)`
- `public_changes_pkey` · `CREATE UNIQUE INDEX public_changes_pkey ON catalogue.public_changes USING btree (change_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON catalogue.public_changes FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of owned by (catalogue) · [`sequence:catalogue.public_changes_change_id_seq`](sequence-catalogue-public-changes-change-id-seq.md)
- Target of writes (inferred) · [`routine:catalogue.track_public_change()`](routine-catalogue-track-public-change-ab503b2c17.md)
