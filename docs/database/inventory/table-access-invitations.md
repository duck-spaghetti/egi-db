# access.invitations

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Single-use, 48-hour invitation with only a token hash. Reissue revokes earlier invitations.

**table** · internal · `002_access`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Protect credentials and identities. Retain decision history separately from expired request state.

Operator and identity data. Never forward hashes, invitations, session bindings or raw grants to the public.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `invitation_id` | `uuid` | no | gen_random_uuid() | Single-use invitation identity. |
| `account_id` | `uuid` | no |  | Editorial sign-in account. Omitted on system events without an account. |
| `token_hash` | `text` | no |  | Hexadecimal SHA-256 digest of the opaque client token. Store no bearer token. |
| `created_by` | `uuid` | yes |  | Creating actor. The first invitation is issued by the administrator before an actor exists. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `expires_at` | `timestamp with time zone` | no |  | Absolute expiry, exclusive. |
| `used_at` | `timestamp with time zone` | yes |  | Instant of acceptance. Null until redeemed. |
| `revoked_at` | `timestamp with time zone` | yes |  | Time access ended, null until explicit revocation. |

## Keys and rules

- `invitations_account_id_fkey` · `FOREIGN KEY (account_id) REFERENCES access.accounts(account_id)`
  - 0..many children to 1 parent · [`table:access.accounts`](table-access-accounts.md)
- `invitations_check` · `CHECK ((expires_at > created_at))`
- `invitations_created_by_fkey` · `FOREIGN KEY (created_by) REFERENCES access.actors(actor_id)`
  - 0..many children to 0..1 parent · [`table:access.actors`](table-access-actors.md)
- `invitations_pkey` · `PRIMARY KEY (invitation_id)`
- `invitations_token_hash_check` · `CHECK ((token_hash ~ '^[0-9a-f]{64}$'::text))`
- `invitations_token_hash_key` · `UNIQUE (token_hash)`
- `invitations_one_outstanding` · `CREATE UNIQUE INDEX invitations_one_outstanding ON access.invitations USING btree (account_id) WHERE ((used_at IS NULL) AND (revoked_at IS NULL))`
- `invitations_pkey` · `CREATE UNIQUE INDEX invitations_pkey ON access.invitations USING btree (invitation_id)`
- `invitations_token_hash_key` · `CREATE UNIQUE INDEX invitations_token_hash_key ON access.invitations USING btree (token_hash)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.accept_invitation(text,text,text,text,text,text)`](routine-api-accept-invitation-f6c0f9ddf4.md), [`routine:api.list_accounts()`](routine-api-list-accounts-bdafcdf52a.md), [`routine:api.read_invitation(text)`](routine-api-read-invitation-f4ce07fa32.md)
- Write · [`routine:api.accept_invitation(text,text,text,text,text,text)`](routine-api-accept-invitation-f6c0f9ddf4.md), [`routine:api.create_account(text,text,text,text)`](routine-api-create-account-eade0f8715.md), [`routine:api.deactivate_account(uuid)`](routine-api-deactivate-account-1908033d3f.md), [`routine:api.reissue_invitation(uuid,text)`](routine-api-reissue-invitation-ade32f0830.md), [`routine:api.restore_close(uuid,uuid,text,timestamp with time zone)`](routine-api-restore-close-8436556ce6.md)

## Connections

- Target of mentions (inferred) · [`routine:api.accept_invitation(text,text,text,text,text,text)`](routine-api-accept-invitation-f6c0f9ddf4.md)
- Target of reads (inferred) · [`routine:api.accept_invitation(text,text,text,text,text,text)`](routine-api-accept-invitation-f6c0f9ddf4.md), [`routine:api.list_accounts()`](routine-api-list-accounts-bdafcdf52a.md), [`routine:api.read_invitation(text)`](routine-api-read-invitation-f4ce07fa32.md)
- Target of writes (inferred) · [`routine:access.create_invitation(uuid,text,uuid)`](routine-access-create-invitation-6d7dbd2558.md), [`routine:api.accept_invitation(text,text,text,text,text,text)`](routine-api-accept-invitation-f6c0f9ddf4.md), [`routine:api.deactivate_account(uuid)`](routine-api-deactivate-account-1908033d3f.md), [`routine:api.restore_close(uuid,uuid,text,timestamp with time zone)`](routine-api-restore-close-8436556ce6.md)
