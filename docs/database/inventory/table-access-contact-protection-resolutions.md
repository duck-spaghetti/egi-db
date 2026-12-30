# access.contact_protection_resolutions

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

An accountable release of one protection application only.

**table** · internal · `002_access`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Protect credentials and identities. Retain decision history separately from expired request state.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `scope_id` | `uuid` | no |  | Individual application of one restriction. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `resolved_at` | `timestamp with time zone` | no | clock_timestamp() | Instant of the decision closing this case. |

## Keys and rules

- `contact_protection_resolutions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `contact_protection_resolutions_pkey` · `PRIMARY KEY (scope_id)`
- `contact_protection_resolutions_reason_check` · `CHECK (access.has_text(reason))`
- `contact_protection_resolutions_scope_id_fkey` · `FOREIGN KEY (scope_id) REFERENCES access.contact_protection_scopes(scope_id)`
  - 0..1 children to 1 parent · [`table:access.contact_protection_scopes`](table-access-contact-protection-scopes.md)
- `contact_protection_resolutions_pkey` · `CREATE UNIQUE INDEX contact_protection_resolutions_pkey ON access.contact_protection_resolutions USING btree (scope_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON access.contact_protection_resolutions FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of reads (inferred) · [`routine:access.contact_allowed(uuid,uuid,text,text,text)`](routine-access-contact-allowed-a413e106d0.md)
- Target of writes (inferred) · [`routine:api.contact_resolve(uuid,uuid,bigint,text)`](routine-api-contact-resolve-5df165da48.md)
