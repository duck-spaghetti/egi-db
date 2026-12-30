# access.events

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Append-only identity and permission change history without credentials.

**table** · internal · `002_access`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Protect credentials and identities. Retain decision history separately from expired request state.

Operator and identity data. Never forward hashes, invitations, session bindings or raw grants to the public.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `event_id` | `bigint` | no | identity always | Local account event sequence. Gaps do not denote deleted history. |
| `account_id` | `uuid` | yes |  | Editorial sign-in account. Omitted on system events without an account. |
| `actor_id` | `uuid` | yes |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `action` | `text` | no |  | Recorded operation on the subject. |
| `details` | `jsonb` | no | '{}'::jsonb | Additional event facts. Never store credentials. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `events_account_id_fkey` · `FOREIGN KEY (account_id) REFERENCES access.accounts(account_id)`
  - 0..many children to 0..1 parent · [`table:access.accounts`](table-access-accounts.md)
- `events_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 0..1 parent · [`table:access.actors`](table-access-actors.md)
- `events_pkey` · `PRIMARY KEY (event_id)`
- `events_pkey` · `CREATE UNIQUE INDEX events_pkey ON access.events USING btree (event_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON access.events FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.activity(timestamp with time zone,integer,integer)`](routine-api-activity-5662a8bfe1.md)
- Write · [`routine:api.accept_invitation(text,text,text,text,text,text)`](routine-api-accept-invitation-f6c0f9ddf4.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.close_session(text)`](routine-api-close-session-7431813bf1.md), [`routine:api.create_account(text,text,text,text)`](routine-api-create-account-eade0f8715.md), [`routine:api.deactivate_account(uuid)`](routine-api-deactivate-account-1908033d3f.md), [`routine:api.maintenance_sweep(integer,boolean)`](routine-api-maintenance-sweep-dccf7570d0.md), [`routine:api.open_session(uuid,text,text,boolean)`](routine-api-open-session-580b5e3c2e.md), [`routine:api.preparation_create(uuid,text,timestamp with time zone)`](routine-api-preparation-create-27eac0beb1.md), [`routine:api.reissue_invitation(uuid,text)`](routine-api-reissue-invitation-ade32f0830.md), [`routine:api.restore_close(uuid,uuid,text,timestamp with time zone)`](routine-api-restore-close-8436556ce6.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:api.revoke_session(uuid)`](routine-api-revoke-session-96c12d608e.md), [`routine:api.set_grants(text,uuid,uuid,text[])`](routine-api-set-grants-d36334733a.md), [`routine:api.source_register(uuid,jsonb)`](routine-api-source-register-03b4777eb6.md), [`routine:api.territory_save(text,uuid,text,jsonb)`](routine-api-territory-save-1a49991a5e.md)

## Connections

- Target of owned by (catalogue) · [`sequence:access.events_event_id_seq`](sequence-access-events-event-id-seq.md)
- Target of reads (inferred) · [`routine:api.activity(timestamp with time zone,integer,integer)`](routine-api-activity-5662a8bfe1.md)
- Target of writes (inferred) · [`routine:access.create_invitation(uuid,text,uuid)`](routine-access-create-invitation-6d7dbd2558.md), [`routine:access.create_person(text,text,text,text,uuid)`](routine-access-create-person-f52701bf29.md), [`routine:access.open_scope(text,uuid,uuid,text[])`](routine-access-open-scope-42e4d85b5a.md), [`routine:api.accept_invitation(text,text,text,text,text,text)`](routine-api-accept-invitation-f6c0f9ddf4.md), [`routine:api.close_session(text)`](routine-api-close-session-7431813bf1.md), [`routine:api.deactivate_account(uuid)`](routine-api-deactivate-account-1908033d3f.md), [`routine:api.maintenance_sweep(integer,boolean)`](routine-api-maintenance-sweep-dccf7570d0.md), [`routine:api.open_session(uuid,text,text,boolean)`](routine-api-open-session-580b5e3c2e.md), [`routine:api.restore_close(uuid,uuid,text,timestamp with time zone)`](routine-api-restore-close-8436556ce6.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:api.revoke_session(uuid)`](routine-api-revoke-session-96c12d608e.md), [`routine:api.set_grants(text,uuid,uuid,text[])`](routine-api-set-grants-d36334733a.md)
