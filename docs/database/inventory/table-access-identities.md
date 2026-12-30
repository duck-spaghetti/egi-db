# access.identities

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Password material or OIDC identity and optional second factor. Broker only.

**table** · internal · `002_access`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Protect credentials and identities. Retain decision history separately from expired request state.

Operator and identity data. Never forward hashes, invitations, session bindings or raw grants to the public.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `identity_id` | `uuid` | no | gen_random_uuid() | Credential binding identifier. |
| `account_id` | `uuid` | no |  | Editorial sign-in account. Omitted on system events without an account. |
| `kind` | `text` | no |  | Discriminator constrained to the supported kinds in this domain. |
| `secret` | `text` | yes |  | Password verifier or TOTP material. Never returned to editorial roles. |
| `issuer` | `text` | yes |  | Exact OIDC provider. Null for local factors. |
| `subject` | `text` | yes |  | Issuer-local OIDC subject. Null for local factors. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `identities_account_id_fkey` · `FOREIGN KEY (account_id) REFERENCES access.accounts(account_id)`
  - 0..many children to 1 parent · [`table:access.accounts`](table-access-accounts.md)
- `identities_account_id_kind_key` · `UNIQUE (account_id, kind)`
- `identities_check` · `CHECK (((kind = 'oidc'::text) = ((issuer IS NOT NULL) AND (subject IS NOT NULL))))`
- `identities_check1` · `CHECK (((kind = 'oidc'::text) = (secret IS NULL)))`
- `identities_issuer_check` · `CHECK ((btrim(issuer) <> ''::text))`
- `identities_kind_check` · `CHECK ((kind = ANY (ARRAY['password'::text, 'oidc'::text, 'totp'::text])))`
- `identities_pkey` · `PRIMARY KEY (identity_id)`
- `identities_secret_check` · `CHECK ((btrim(secret) <> ''::text))`
- `identities_subject_check` · `CHECK ((btrim(subject) <> ''::text))`
- `identities_account_id_kind_key` · `CREATE UNIQUE INDEX identities_account_id_kind_key ON access.identities USING btree (account_id, kind)`
- `identities_oidc` · `CREATE UNIQUE INDEX identities_oidc ON access.identities USING btree (issuer, subject) WHERE (kind = 'oidc'::text)`
- `identities_pkey` · `CREATE UNIQUE INDEX identities_pkey ON access.identities USING btree (identity_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.oidc_account(text,text)`](routine-api-oidc-account-543bfb239f.md), [`routine:api.open_session(uuid,text,text,boolean)`](routine-api-open-session-580b5e3c2e.md), [`routine:api.password_material(text)`](routine-api-password-material-1967e066c7.md)
- Write · [`routine:api.accept_invitation(text,text,text,text,text,text)`](routine-api-accept-invitation-f6c0f9ddf4.md)

## Connections

- Target of reads (inferred) · [`routine:api.oidc_account(text,text)`](routine-api-oidc-account-543bfb239f.md), [`routine:api.open_session(uuid,text,text,boolean)`](routine-api-open-session-580b5e3c2e.md), [`routine:api.password_material(text)`](routine-api-password-material-1967e066c7.md)
- Target of writes (inferred) · [`routine:api.accept_invitation(text,text,text,text,text,text)`](routine-api-accept-invitation-f6c0f9ddf4.md)
