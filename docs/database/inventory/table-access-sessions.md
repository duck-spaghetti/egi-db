# access.sessions

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

One broker-authenticated sign-in, idle for at most 8 hours, hard expiry after 14 days.

**table** · internal · `002_access`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Protect credentials and identities. Retain decision history separately from expired request state.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `session_id` | `uuid` | no | gen_random_uuid() | Internal session identifier, never the bearer credential. |
| `account_id` | `uuid` | no |  | Editorial sign-in account. Omitted on system events without an account. |
| `token_hash` | `text` | no |  | Hexadecimal SHA-256 digest of the opaque client token. Store no bearer token. |
| `method` | `text` | no |  | Authentication method attested by the broker. |
| `second_factor` | `boolean` | no |  | Whether the broker verified a second factor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `last_seen_at` | `timestamp with time zone` | no | clock_timestamp() | Most recent successful session verification, for idle expiry. |
| `expires_at` | `timestamp with time zone` | no |  | Absolute expiry, exclusive. |
| `revoked_at` | `timestamp with time zone` | yes |  | Time access ended, null until explicit revocation. |

## Keys and rules

- `sessions_account_id_fkey` · `FOREIGN KEY (account_id) REFERENCES access.accounts(account_id)`
  - 0..many children to 1 parent · [`table:access.accounts`](table-access-accounts.md)
- `sessions_check` · `CHECK ((expires_at > created_at))`
- `sessions_method_check` · `CHECK ((method = ANY (ARRAY['password'::text, 'oidc'::text])))`
- `sessions_pkey` · `PRIMARY KEY (session_id)`
- `sessions_token_hash_check` · `CHECK ((token_hash ~ '^[0-9a-f]{64}$'::text))`
- `sessions_token_hash_key` · `UNIQUE (token_hash)`
- `sessions_open` · `CREATE INDEX sessions_open ON access.sessions USING btree (account_id) WHERE (revoked_at IS NULL)`
- `sessions_pkey` · `CREATE UNIQUE INDEX sessions_pkey ON access.sessions USING btree (session_id)`
- `sessions_token_hash_key` · `CREATE UNIQUE INDEX sessions_token_hash_key ON access.sessions USING btree (token_hash)`

## Connections

- Target of mentions (inferred) · [`routine:api.close_session(text)`](routine-api-close-session-7431813bf1.md), [`routine:api.revoke_session(uuid)`](routine-api-revoke-session-96c12d608e.md), [`routine:api.verify_session(text,text,uuid,uuid)`](routine-api-verify-session-75b24ba8f7.md)
- Target of reads (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:api.list_accounts()`](routine-api-list-accounts-bdafcdf52a.md), [`routine:api.list_sessions(uuid)`](routine-api-list-sessions-f9670e9faa.md), [`routine:api.verify_session(text,text,uuid,uuid)`](routine-api-verify-session-75b24ba8f7.md)
- Target of references (catalogue) · [`constraint:access.request_actors.request_actors_session_id_fkey`](table-access-request-actors.md)
- Target of writes (inferred) · [`routine:api.accept_invitation(text,text,text,text,text,text)`](routine-api-accept-invitation-f6c0f9ddf4.md), [`routine:api.close_session(text)`](routine-api-close-session-7431813bf1.md), [`routine:api.deactivate_account(uuid)`](routine-api-deactivate-account-1908033d3f.md), [`routine:api.open_session(uuid,text,text,boolean)`](routine-api-open-session-580b5e3c2e.md), [`routine:api.restore_close(uuid,uuid,text,timestamp with time zone)`](routine-api-restore-close-8436556ce6.md), [`routine:api.revoke_session(uuid)`](routine-api-revoke-session-96c12d608e.md), [`routine:api.verify_session(text,text,uuid,uuid)`](routine-api-verify-session-75b24ba8f7.md)
