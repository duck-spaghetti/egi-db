# access.accounts

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Editorial account invited by an administrator. The person behind a shared login is an actor.

**table** · internal · `002_access`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Protect credentials and identities. Retain decision history separately from expired request state.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `account_id` | `uuid` | no | gen_random_uuid() | Editorial sign-in account. Omitted on system events without an account. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `login_name` | `text` | no |  | Unique normalized account name. |
| `role` | `text` | no |  | Editorial account role. Resource rights are checked independently. |
| `state` | `text` | no | 'pending'::text | Current invitation and account lifecycle state. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `created_by` | `uuid` | yes |  | Creating actor. The first invitation is issued by the administrator before an actor exists. |

## Keys and rules

- `accounts_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..1 children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `accounts_actor_id_key` · `UNIQUE (actor_id)`
- `accounts_created_by_fkey` · `FOREIGN KEY (created_by) REFERENCES access.actors(actor_id)`
  - 0..many children to 0..1 parent · [`table:access.actors`](table-access-actors.md)
- `accounts_login_name_check` · `CHECK ((login_name ~ '^[a-z0-9][a-z0-9._-]{2,39}$'::text))`
- `accounts_login_name_key` · `UNIQUE (login_name)`
- `accounts_pkey` · `PRIMARY KEY (account_id)`
- `accounts_role_check` · `CHECK ((role = ANY (ARRAY['admin'::text, 'moderator'::text])))`
- `accounts_state_check` · `CHECK ((state = ANY (ARRAY['pending'::text, 'active'::text, 'deactivated'::text])))`
- `accounts_actor_id_key` · `CREATE UNIQUE INDEX accounts_actor_id_key ON access.accounts USING btree (actor_id)`
- `accounts_login_name_key` · `CREATE UNIQUE INDEX accounts_login_name_key ON access.accounts USING btree (login_name)`
- `accounts_pkey` · `CREATE UNIQUE INDEX accounts_pkey ON access.accounts USING btree (account_id)`

## Connections

- Target of mentions (inferred) · [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md), [`routine:api.accept_invitation(text,text,text,text,text,text)`](routine-api-accept-invitation-f6c0f9ddf4.md), [`routine:api.deactivate_account(uuid)`](routine-api-deactivate-account-1908033d3f.md), [`routine:api.open_session(uuid,text,text,boolean)`](routine-api-open-session-580b5e3c2e.md), [`routine:api.reissue_invitation(uuid,text)`](routine-api-reissue-invitation-ade32f0830.md), [`routine:api.revoke_session(uuid)`](routine-api-revoke-session-96c12d608e.md), [`routine:api.verify_session(text,text,uuid,uuid)`](routine-api-verify-session-75b24ba8f7.md)
- Target of reads (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.bootstrap_admin(text,text,text)`](routine-access-bootstrap-admin-16edad18f6.md), [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md), [`routine:api.accept_invitation(text,text,text,text,text,text)`](routine-api-accept-invitation-f6c0f9ddf4.md), [`routine:api.activity(timestamp with time zone,integer,integer)`](routine-api-activity-5662a8bfe1.md), [`routine:api.close_session(text)`](routine-api-close-session-7431813bf1.md), [`routine:api.deactivate_account(uuid)`](routine-api-deactivate-account-1908033d3f.md), [`routine:api.list_accounts()`](routine-api-list-accounts-bdafcdf52a.md), [`routine:api.oidc_account(text,text)`](routine-api-oidc-account-543bfb239f.md), [`routine:api.open_session(uuid,text,text,boolean)`](routine-api-open-session-580b5e3c2e.md), [`routine:api.password_material(text)`](routine-api-password-material-1967e066c7.md), [`routine:api.read_invitation(text)`](routine-api-read-invitation-f4ce07fa32.md), [`routine:api.reissue_invitation(uuid,text)`](routine-api-reissue-invitation-ade32f0830.md), [`routine:api.set_grants(text,uuid,uuid,text[])`](routine-api-set-grants-d36334733a.md), [`routine:api.source_list()`](routine-api-source-list-ae47ed6e9e.md), [`routine:api.verify_session(text,text,uuid,uuid)`](routine-api-verify-session-75b24ba8f7.md)
- Target of references (catalogue) · [`constraint:access.events.events_account_id_fkey`](table-access-events.md), [`constraint:access.identities.identities_account_id_fkey`](table-access-identities.md), [`constraint:access.invitations.invitations_account_id_fkey`](table-access-invitations.md), [`constraint:access.sessions.sessions_account_id_fkey`](table-access-sessions.md)
- Target of writes (inferred) · [`routine:access.create_person(text,text,text,text,uuid)`](routine-access-create-person-f52701bf29.md), [`routine:api.accept_invitation(text,text,text,text,text,text)`](routine-api-accept-invitation-f6c0f9ddf4.md), [`routine:api.deactivate_account(uuid)`](routine-api-deactivate-account-1908033d3f.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md)
