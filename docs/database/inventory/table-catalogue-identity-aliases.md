# catalogue.identity_aliases

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

One reviewed link from an earlier listing to its replacement in the same catalogue.

**table** · internal · `009_catalogue`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep historical selection and decisions. Recheck current visibility on every outward read.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `old_id` | `uuid` | no |  | Superseded local listing retained for existing links. |
| `listing_id` | `uuid` | no |  | Catalogue-local identity with its own selection history. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `identity_aliases_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `identity_aliases_catalogue_id_listing_id_fkey` · `FOREIGN KEY (catalogue_id, listing_id) REFERENCES catalogue.listings(catalogue_id, listing_id)`
  - 0..many children to 1 parent · [`table:catalogue.listings`](table-catalogue-listings.md)
- `identity_aliases_catalogue_id_old_id_fkey` · `FOREIGN KEY (catalogue_id, old_id) REFERENCES catalogue.listings(catalogue_id, listing_id)`
  - 0..1 children to 1 parent · [`table:catalogue.listings`](table-catalogue-listings.md)
- `identity_aliases_check` · `CHECK ((old_id <> listing_id))`
- `identity_aliases_pkey` · `PRIMARY KEY (catalogue_id, old_id)`
- `identity_aliases_reason_check` · `CHECK (access.has_text(reason))`
- `alias_destinations` · `CREATE INDEX alias_destinations ON catalogue.identity_aliases USING btree (catalogue_id, listing_id)`
- `identity_aliases_pkey` · `CREATE UNIQUE INDEX identity_aliases_pkey ON catalogue.identity_aliases USING btree (catalogue_id, old_id)`

## Connections

- Target of reads (inferred) · [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:catalogue.identity_group(uuid,uuid)`](routine-catalogue-identity-group-dda051f2c0.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md)
- Target of writes (inferred) · [`routine:catalogue.install_group(uuid,uuid,uuid,uuid,uuid[],uuid[],text)`](routine-catalogue-install-group-1f2b69d619.md)
