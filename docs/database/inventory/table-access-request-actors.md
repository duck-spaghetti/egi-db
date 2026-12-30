# access.request_actors

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

One verified session binding per transaction. A request cannot switch user, purpose or target.

**table** · internal · `002_access`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Protect credentials and identities. Retain decision history separately from expired request state.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `transaction_id` | `xid8` | no |  | Full PostgreSQL transaction identifier, including epoch. |
| `principal` | `name` | no | SESSION_USER | Actual client login that verified the session. |
| `purpose` | `text` | no |  | Verified operation class valid for this transaction alone. |
| `resource_id` | `uuid` | yes |  | Scoped object key. If omitted on a request, check each operation independently. |
| `item_id` | `uuid` | yes |  | Stable item within its preparation. May be absent for a whole-resource request. |
| `session_id` | `uuid` | no |  | Internal session identifier, never the bearer credential. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `request_actors_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `request_actors_pkey` · `PRIMARY KEY (transaction_id)`
- `request_actors_purpose_check` · `CHECK ((purpose = ANY (ARRAY['read'::text, 'write'::text, 'geography'::text])))`
- `request_actors_session_id_fkey` · `FOREIGN KEY (session_id) REFERENCES access.sessions(session_id)`
  - 0..many children to 1 parent · [`table:access.sessions`](table-access-sessions.md)
- `request_actors_age` · `CREATE INDEX request_actors_age ON access.request_actors USING btree (created_at)`
- `request_actors_pkey` · `CREATE UNIQUE INDEX request_actors_pkey ON access.request_actors USING btree (transaction_id)`

## Connections

- Target of mentions (inferred) · [`routine:api.verify_session(text,text,uuid,uuid)`](routine-api-verify-session-75b24ba8f7.md)
- Target of reads (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:api.maintenance_sweep(integer,boolean)`](routine-api-maintenance-sweep-dccf7570d0.md), [`routine:api.verify_session(text,text,uuid,uuid)`](routine-api-verify-session-75b24ba8f7.md)
- Target of writes (inferred) · [`routine:api.maintenance_sweep(integer,boolean)`](routine-api-maintenance-sweep-dccf7570d0.md), [`routine:api.restore_close(uuid,uuid,text,timestamp with time zone)`](routine-api-restore-close-8436556ce6.md), [`routine:api.verify_session(text,text,uuid,uuid)`](routine-api-verify-session-75b24ba8f7.md)
