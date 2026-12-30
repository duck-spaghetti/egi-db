# access

[Inventory](README.md) · [access](../../contracts/access.md)

Indexes, constraints and triggers support their parent unless explicitly classified otherwise.
See [object index](objects.md) for all classifications.

<a id="obj-f8fcfcd88fe14916"></a>

### routine `access.accept_invitation(text,text,text,text,text,text)`

**active** · app call `app/backend/api/moderation/router.py:108`

[010_access](../../../deploy/010_access.sql)

`(token_hash text, method text, secret text, issuer text, subject text, totp_secret text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:access.require_editorial_login()`](access.md#obj-ec55be5a717bdc25)

Mentions (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:access.invitations`](access.md#obj-146c4a00f7758a98)

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:access.invitations`](access.md#obj-146c4a00f7758a98)

Writes (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:access.events`](access.md#obj-150c4a859b665804), [`table:access.identities`](access.md#obj-946110ed9bdb5afd), [`table:access.invitations`](access.md#obj-146c4a00f7758a98), [`table:access.sessions`](access.md#obj-9f759436634bbf14)

<a id="obj-16edad18f6a421a4"></a>

### routine `access.bootstrap_admin(text,text,text)`

**active** · app call `app/backend/api/moderation/bootstrap.py:33`

[010_access](../../../deploy/010_access.sql)

`(login text, display text, token_hash text) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:access.create_person(text,text,text,text,uuid)`](access.md#obj-f52701bf29ea6bce)

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e)

<a id="obj-d653687f9c5d54b6"></a>

### routine `access.close_session(text)`

**active** · app call `app/backend/api/moderation/router.py:77`

[010_access](../../../deploy/010_access.sql)

`(token_hash text) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:access.require_editorial_login()`](access.md#obj-ec55be5a717bdc25)

Mentions (inferred) · [`table:access.sessions`](access.md#obj-9f759436634bbf14)

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e)

Writes (inferred) · [`table:access.events`](access.md#obj-150c4a859b665804), [`table:access.sessions`](access.md#obj-9f759436634bbf14)

<a id="obj-9fb6657c3817b0d2"></a>

### routine `access.create_account(text,text,text,text)`

**active** · app call `app/backend/api/moderation/router.py:213`

[010_access](../../../deploy/010_access.sql)

`(login text, display text, role text, token_hash text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:access.create_person(text,text,text,text,uuid)`](access.md#obj-f52701bf29ea6bce), [`routine:access.require_admin()`](access.md#obj-195cb18206d1f8b2)

<a id="obj-6d7dbd2558841dff"></a>

### routine `access.create_invitation(uuid,text,uuid)`

**internal** · routine:access.reissue_invitation(uuid,text) calls this object (inferred)

[010_access](../../../deploy/010_access.sql)

`(account uuid, token_hash text, creator uuid) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Writes (inferred) · [`table:access.events`](access.md#obj-150c4a859b665804), [`table:access.invitations`](access.md#obj-146c4a00f7758a98)

<a id="obj-f52701bf29ea6bce"></a>

### routine `access.create_person(text,text,text,text,uuid)`

**internal** · routine:access.bootstrap_admin(text,text,text) calls this object (inferred)

[010_access](../../../deploy/010_access.sql)

`(login text, display text, role text, token_hash text, creator uuid) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:access.create_invitation(uuid,text,uuid)`](access.md#obj-6d7dbd2558841dff)

Writes (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:access.events`](access.md#obj-150c4a859b665804), [`table:governance.actor_grants`](governance.md#obj-a89bc8f4411bc8b1), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-cd33dfc8ddfa61cd"></a>

### routine `access.deactivate_account(uuid)`

**active** · app call `app/backend/api/moderation/router.py:249`

[010_access](../../../deploy/010_access.sql)

`(account uuid) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:access.require_admin()`](access.md#obj-195cb18206d1f8b2)

Mentions (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e)

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e)

Writes (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:access.events`](access.md#obj-150c4a859b665804), [`table:access.invitations`](access.md#obj-146c4a00f7758a98), [`table:access.sessions`](access.md#obj-9f759436634bbf14), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-7e36a89793f03e7c"></a>

### routine `access.editorial_login()`

**internal** · routine:access.oidc_account(text,text) calls this object (inferred)

[010_access](../../../deploy/010_access.sql)

`() → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-42a116d546d30dfc"></a>

### routine `access.list_accounts()`

**active** · app call `app/backend/api/moderation/router.py:178`

[010_access](../../../deploy/010_access.sql)

`() → TABLE(account_id uuid, login_name text, display_name text, role text, state text, created_at timestamp with time zone, open_sessions bigint, invitation_expires_at timestamp with time zone)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:access.require_admin()`](access.md#obj-195cb18206d1f8b2)

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:access.invitations`](access.md#obj-146c4a00f7758a98), [`table:access.sessions`](access.md#obj-9f759436634bbf14), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-a67ae53b32a5438c"></a>

### routine `access.list_sessions(uuid)`

**active** · app call `app/backend/api/moderation/router.py:180`

[010_access](../../../deploy/010_access.sql)

`(account uuid) → TABLE(session_id uuid, method text, second_factor boolean, created_at timestamp with time zone, last_seen_at timestamp with time zone, expires_at timestamp with time zone)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:access.require_admin()`](access.md#obj-195cb18206d1f8b2)

Reads (inferred) · [`table:access.sessions`](access.md#obj-9f759436634bbf14)

<a id="obj-148ac97d9a482d20"></a>

### routine `access.oidc_account(text,text)`

**active** · app call `app/backend/api/moderation/router.py:112`

[010_access](../../../deploy/010_access.sql)

`(issuer text, subject text) → TABLE(account_id uuid, role text)`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:access.editorial_login()`](access.md#obj-7e36a89793f03e7c)

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:access.identities`](access.md#obj-946110ed9bdb5afd)

<a id="obj-f6e1d1de3999a7c3"></a>

### routine `access.open_session(uuid,text,text,boolean)`

**active** · app call `app/backend/api/moderation/router.py:65`

[010_access](../../../deploy/010_access.sql)

`(account uuid, token_hash text, method text, second_factor boolean) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:access.require_editorial_login()`](access.md#obj-ec55be5a717bdc25)

Mentions (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e)

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:access.identities`](access.md#obj-946110ed9bdb5afd)

Writes (inferred) · [`table:access.events`](access.md#obj-150c4a859b665804), [`table:access.sessions`](access.md#obj-9f759436634bbf14)

<a id="obj-458e1ec4b16bb82b"></a>

### routine `access.password_material(text)`

**active** · app call `app/backend/api/moderation/router.py:57`

[010_access](../../../deploy/010_access.sql)

`(login text) → TABLE(account_id uuid, role text, password_hash text, totp_secret text)`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:access.editorial_login()`](access.md#obj-7e36a89793f03e7c)

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:access.identities`](access.md#obj-946110ed9bdb5afd)

<a id="obj-48ba915f284ebe42"></a>

### routine `access.read_invitation(text)`

**active** · app call `app/backend/api/moderation/router.py:131`

[010_access](../../../deploy/010_access.sql)

`(token_hash text) → TABLE(account_id uuid, login_name text, display_name text, role text)`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:access.editorial_login()`](access.md#obj-7e36a89793f03e7c)

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:access.invitations`](access.md#obj-146c4a00f7758a98), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-a962313024c1688e"></a>

### routine `access.reissue_invitation(uuid,text)`

**active** · app call `app/backend/api/moderation/router.py:232`

[010_access](../../../deploy/010_access.sql)

`(account uuid, token_hash text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:access.create_invitation(uuid,text,uuid)`](access.md#obj-6d7dbd2558841dff), [`routine:access.require_admin()`](access.md#obj-195cb18206d1f8b2)

Mentions (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e)

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e)

<a id="obj-195cb18206d1f8b2"></a>

### routine `access.require_admin()`

**internal** · routine:access.create_account(text,text,text,text) calls this object (inferred)

[010_access](../../../deploy/010_access.sql)

`() → access.accounts`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:access.require_editorial_login()`](access.md#obj-ec55be5a717bdc25), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226)

Mentions (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e)

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e)

<a id="obj-ec55be5a717bdc25"></a>

### routine `access.require_editorial_login()`

**internal** · routine:access.accept_invitation(text,text,text,text,text,text) calls this object (inferred)

[010_access](../../../deploy/010_access.sql)

`() → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:access.editorial_login()`](access.md#obj-7e36a89793f03e7c)

<a id="obj-356a4ecdbe00fa33"></a>

### routine `access.revoke_session(uuid)`

**active** · app call `app/backend/api/moderation/router.py:265`

[010_access](../../../deploy/010_access.sql)

`(target uuid) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:access.require_admin()`](access.md#obj-195cb18206d1f8b2)

Mentions (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:access.sessions`](access.md#obj-9f759436634bbf14)

Writes (inferred) · [`table:access.events`](access.md#obj-150c4a859b665804), [`table:access.sessions`](access.md#obj-9f759436634bbf14)

<a id="obj-85346331b8b6b1bd"></a>

### routine `access.verify_session(text)`

**active** · app call `app/backend/api/moderation/desk.py:47`

[010_access](../../../deploy/010_access.sql)

`(token_hash text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:access.require_editorial_login()`](access.md#obj-ec55be5a717bdc25)

Mentions (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:access.sessions`](access.md#obj-9f759436634bbf14)

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:access.request_actors`](access.md#obj-7e18a0d3cfa106e6), [`table:access.sessions`](access.md#obj-9f759436634bbf14), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

Writes (inferred) · [`table:access.request_actors`](access.md#obj-7e18a0d3cfa106e6), [`table:access.sessions`](access.md#obj-9f759436634bbf14)

<a id="obj-f1a89de6a4600346"></a>

### schema `access`

**internal** · Namespace for its listed objects

[010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial USAGE

<a id="obj-6b4a627ac15bc1ea"></a>

### sequence `access.events_event_id_seq`

**internal** · Structural support for access.events

[010_access](../../../deploy/010_access.sql)

Owner `OWNER` · No additional grants

Owned by (catalogue) · [`table:access.events`](access.md#obj-150c4a859b665804)

<a id="obj-d808156c59fd035e"></a>

### table `access.accounts`

**internal** · routine:access.accept_invitation(text,text,text,text,text,text) reads this object (inferred)

[010_access](../../../deploy/010_access.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `account_id` | `uuid` | no | gen_random_uuid() |
| `actor_id` | `uuid` | no |  |
| `login_name` | `text` | no |  |
| `role` | `text` | no |  |
| `state` | `text` | no | 'pending'::text |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `created_by` | `uuid` | yes |  |

<a id="obj-9fdcaa6f239627a9"></a>

- `accounts_account_id_not_null` · `NOT NULL account_id` · [010_access](../../../deploy/010_access.sql)

<a id="obj-95f05b27bfff5a4b"></a>

- `accounts_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [010_access](../../../deploy/010_access.sql)
  - 0..1 children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-dc9353dfd2495909"></a>

- `accounts_actor_id_key` · `UNIQUE (actor_id)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-61ae11364f167001"></a>

- `accounts_actor_id_not_null` · `NOT NULL actor_id` · [010_access](../../../deploy/010_access.sql)

<a id="obj-945c254ad4376e06"></a>

- `accounts_created_at_not_null` · `NOT NULL created_at` · [010_access](../../../deploy/010_access.sql)

<a id="obj-fa2fc5b0bde9a15c"></a>

- `accounts_created_by_fkey` · `FOREIGN KEY (created_by) REFERENCES governance.actors(actor_id)` · [010_access](../../../deploy/010_access.sql)
  - 0..many children to 0..1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-bb677947ef60fed9"></a>

- `accounts_login_name_check` · `CHECK ((login_name ~ '^[a-z0-9][a-z0-9._-]{2,39}$'::text))` · [010_access](../../../deploy/010_access.sql)

<a id="obj-d41e44ac73f9733d"></a>

- `accounts_login_name_key` · `UNIQUE (login_name)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-bb6f45e05572b622"></a>

- `accounts_login_name_not_null` · `NOT NULL login_name` · [010_access](../../../deploy/010_access.sql)

<a id="obj-290ca09551ae3cef"></a>

- `accounts_pkey` · `PRIMARY KEY (account_id)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-6ec844be59400996"></a>

- `accounts_role_check` · `CHECK ((role = ANY (ARRAY['admin'::text, 'moderator'::text])))` · [010_access](../../../deploy/010_access.sql)

<a id="obj-79fb714537c6f1e0"></a>

- `accounts_role_not_null` · `NOT NULL role` · [010_access](../../../deploy/010_access.sql)

<a id="obj-820a31ad561f0825"></a>

- `accounts_state_check` · `CHECK ((state = ANY (ARRAY['pending'::text, 'active'::text, 'deactivated'::text])))` · [010_access](../../../deploy/010_access.sql)

<a id="obj-93e57750bcafdc29"></a>

- `accounts_state_not_null` · `NOT NULL state` · [010_access](../../../deploy/010_access.sql)

<a id="obj-9daeeb5dddac16f7"></a>

- `accounts_actor_id_key` · `CREATE UNIQUE INDEX accounts_actor_id_key ON access.accounts USING btree (actor_id)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-3c26980e9aee7ac1"></a>

- `accounts_login_name_key` · `CREATE UNIQUE INDEX accounts_login_name_key ON access.accounts USING btree (login_name)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-c4d2d8833a7571c3"></a>

- `accounts_pkey` · `CREATE UNIQUE INDEX accounts_pkey ON access.accounts USING btree (account_id)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-150c4a859b665804"></a>

### table `access.events`

**internal** · routine:access.accept_invitation(text,text,text,text,text,text) writes this object (inferred)

[010_access](../../../deploy/010_access.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `event_id` | `bigint` | no | identity always |
| `account_id` | `uuid` | no |  |
| `actor_id` | `uuid` | yes |  |
| `action` | `text` | no |  |
| `details` | `jsonb` | no | '{}'::jsonb |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-ba8748a966aa8c9b"></a>

- `events_account_id_fkey` · `FOREIGN KEY (account_id) REFERENCES access.accounts(account_id)` · [010_access](../../../deploy/010_access.sql)
  - 0..many children to 1 parent · [`table:access.accounts`](access.md#obj-d808156c59fd035e)

<a id="obj-22f4bf243165c27b"></a>

- `events_account_id_not_null` · `NOT NULL account_id` · [010_access](../../../deploy/010_access.sql)

<a id="obj-2d6b19e0ad1bce17"></a>

- `events_action_check` · `CHECK ((action = ANY (ARRAY['account_created'::text, 'invitation_created'::text, 'invitation_accepted'::text, 'session_opened'::text, 'session_closed'::text, 'session_revoked'::text, 'account_deactivated'::text])))` · [010_access](../../../deploy/010_access.sql)

<a id="obj-26e6b8fe543fa5e4"></a>

- `events_action_not_null` · `NOT NULL action` · [010_access](../../../deploy/010_access.sql)

<a id="obj-5a7c0759af17fbe7"></a>

- `events_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [010_access](../../../deploy/010_access.sql)
  - 0..many children to 0..1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-553780d8f0b5974f"></a>

- `events_created_at_not_null` · `NOT NULL created_at` · [010_access](../../../deploy/010_access.sql)

<a id="obj-f8bdf41c643aff47"></a>

- `events_details_not_null` · `NOT NULL details` · [010_access](../../../deploy/010_access.sql)

<a id="obj-5f913236adf1fe7b"></a>

- `events_event_id_not_null` · `NOT NULL event_id` · [010_access](../../../deploy/010_access.sql)

<a id="obj-99ebd52761009add"></a>

- `events_pkey` · `PRIMARY KEY (event_id)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-bfe4239ca804933e"></a>

- `events_pkey` · `CREATE UNIQUE INDEX events_pkey ON access.events USING btree (event_id)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-946110ed9bdb5afd"></a>

### table `access.identities`

**internal** · routine:access.accept_invitation(text,text,text,text,text,text) writes this object (inferred)

[010_access](../../../deploy/010_access.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `identity_id` | `uuid` | no | gen_random_uuid() |
| `account_id` | `uuid` | no |  |
| `kind` | `text` | no |  |
| `secret` | `text` | yes |  |
| `issuer` | `text` | yes |  |
| `subject` | `text` | yes |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-50398f3cf3f71468"></a>

- `identities_account_id_fkey` · `FOREIGN KEY (account_id) REFERENCES access.accounts(account_id)` · [010_access](../../../deploy/010_access.sql)
  - 0..many children to 1 parent · [`table:access.accounts`](access.md#obj-d808156c59fd035e)

<a id="obj-89e44035a648cee2"></a>

- `identities_account_id_kind_key` · `UNIQUE (account_id, kind)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-45c8518979c5aba9"></a>

- `identities_account_id_not_null` · `NOT NULL account_id` · [010_access](../../../deploy/010_access.sql)

<a id="obj-4879cfef51075f85"></a>

- `identities_check` · `CHECK (((kind = 'oidc'::text) = ((issuer IS NOT NULL) AND (subject IS NOT NULL))))` · [010_access](../../../deploy/010_access.sql)

<a id="obj-1654e6893f914282"></a>

- `identities_check1` · `CHECK (((kind = 'oidc'::text) = (secret IS NULL)))` · [010_access](../../../deploy/010_access.sql)

<a id="obj-49a0a20e1a7da137"></a>

- `identities_created_at_not_null` · `NOT NULL created_at` · [010_access](../../../deploy/010_access.sql)

<a id="obj-11d2f6af9225aa04"></a>

- `identities_identity_id_not_null` · `NOT NULL identity_id` · [010_access](../../../deploy/010_access.sql)

<a id="obj-b9bac88c0b63d166"></a>

- `identities_issuer_check` · `CHECK ((btrim(issuer) <> ''::text))` · [010_access](../../../deploy/010_access.sql)

<a id="obj-2f517d9d223bf719"></a>

- `identities_kind_check` · `CHECK ((kind = ANY (ARRAY['password'::text, 'oidc'::text, 'totp'::text])))` · [010_access](../../../deploy/010_access.sql)

<a id="obj-3c03bf77c1d5b659"></a>

- `identities_kind_not_null` · `NOT NULL kind` · [010_access](../../../deploy/010_access.sql)

<a id="obj-b490467005035ad3"></a>

- `identities_pkey` · `PRIMARY KEY (identity_id)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-9519da88dbc710e4"></a>

- `identities_secret_check` · `CHECK ((btrim(secret) <> ''::text))` · [010_access](../../../deploy/010_access.sql)

<a id="obj-2d1c1926ba17e113"></a>

- `identities_subject_check` · `CHECK ((btrim(subject) <> ''::text))` · [010_access](../../../deploy/010_access.sql)

<a id="obj-e30c7c56801353f0"></a>

- `identities_account_id_kind_key` · `CREATE UNIQUE INDEX identities_account_id_kind_key ON access.identities USING btree (account_id, kind)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-7d4ce550c2918691"></a>

- `identities_oidc` · `CREATE UNIQUE INDEX identities_oidc ON access.identities USING btree (issuer, subject) WHERE (kind = 'oidc'::text)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-fccd0be67c02ae39"></a>

- `identities_pkey` · `CREATE UNIQUE INDEX identities_pkey ON access.identities USING btree (identity_id)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-146c4a00f7758a98"></a>

### table `access.invitations`

**internal** · routine:access.accept_invitation(text,text,text,text,text,text) reads this object (inferred)

[010_access](../../../deploy/010_access.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `invitation_id` | `uuid` | no | gen_random_uuid() |
| `account_id` | `uuid` | no |  |
| `token_hash` | `text` | no |  |
| `created_by` | `uuid` | yes |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `expires_at` | `timestamp with time zone` | no |  |
| `used_at` | `timestamp with time zone` | yes |  |
| `revoked_at` | `timestamp with time zone` | yes |  |

<a id="obj-bd5388147e1a17b4"></a>

- `invitations_account_id_fkey` · `FOREIGN KEY (account_id) REFERENCES access.accounts(account_id)` · [010_access](../../../deploy/010_access.sql)
  - 0..many children to 1 parent · [`table:access.accounts`](access.md#obj-d808156c59fd035e)

<a id="obj-bba2de01fb5fec4e"></a>

- `invitations_account_id_not_null` · `NOT NULL account_id` · [010_access](../../../deploy/010_access.sql)

<a id="obj-1838b9246c5bc956"></a>

- `invitations_check` · `CHECK ((expires_at > created_at))` · [010_access](../../../deploy/010_access.sql)

<a id="obj-1b0ce4799731cfd3"></a>

- `invitations_created_at_not_null` · `NOT NULL created_at` · [010_access](../../../deploy/010_access.sql)

<a id="obj-9e567c8887ef5656"></a>

- `invitations_created_by_fkey` · `FOREIGN KEY (created_by) REFERENCES governance.actors(actor_id)` · [010_access](../../../deploy/010_access.sql)
  - 0..many children to 0..1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-718e59b2f5870ab4"></a>

- `invitations_expires_at_not_null` · `NOT NULL expires_at` · [010_access](../../../deploy/010_access.sql)

<a id="obj-3d557f0d738a43c1"></a>

- `invitations_invitation_id_not_null` · `NOT NULL invitation_id` · [010_access](../../../deploy/010_access.sql)

<a id="obj-c5b3b74b684a5141"></a>

- `invitations_pkey` · `PRIMARY KEY (invitation_id)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-006eb62eb2e7d7f9"></a>

- `invitations_token_hash_check` · `CHECK ((token_hash ~ '^[0-9a-f]{64}$'::text))` · [010_access](../../../deploy/010_access.sql)

<a id="obj-fda46a0b1ec1fd9f"></a>

- `invitations_token_hash_key` · `UNIQUE (token_hash)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-cd7caf817ba384c0"></a>

- `invitations_token_hash_not_null` · `NOT NULL token_hash` · [010_access](../../../deploy/010_access.sql)

<a id="obj-a9089331634cd463"></a>

- `invitations_pkey` · `CREATE UNIQUE INDEX invitations_pkey ON access.invitations USING btree (invitation_id)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-edd00882360658e7"></a>

- `invitations_token_hash_key` · `CREATE UNIQUE INDEX invitations_token_hash_key ON access.invitations USING btree (token_hash)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-7e18a0d3cfa106e6"></a>

### table `access.request_actors`

**internal** · routine:access.verify_session(text) reads this object (inferred)

[010_access](../../../deploy/010_access.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `transaction_id` | `xid8` | no |  |
| `session_id` | `uuid` | no |  |
| `actor_id` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-e64bde702141fe67"></a>

- `request_actors_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [010_access](../../../deploy/010_access.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-083291f010809df5"></a>

- `request_actors_actor_id_not_null` · `NOT NULL actor_id` · [010_access](../../../deploy/010_access.sql)

<a id="obj-f3a5b4278fea82da"></a>

- `request_actors_created_at_not_null` · `NOT NULL created_at` · [010_access](../../../deploy/010_access.sql)

<a id="obj-1698c9dec51dc751"></a>

- `request_actors_pkey` · `PRIMARY KEY (transaction_id)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-b6856854e8f719af"></a>

- `request_actors_session_id_fkey` · `FOREIGN KEY (session_id) REFERENCES access.sessions(session_id)` · [010_access](../../../deploy/010_access.sql)
  - 0..many children to 1 parent · [`table:access.sessions`](access.md#obj-9f759436634bbf14)

<a id="obj-ebe281b370b8ded2"></a>

- `request_actors_session_id_not_null` · `NOT NULL session_id` · [010_access](../../../deploy/010_access.sql)

<a id="obj-0cec7dda9f01821e"></a>

- `request_actors_transaction_id_not_null` · `NOT NULL transaction_id` · [010_access](../../../deploy/010_access.sql)

<a id="obj-04bb9244332ca582"></a>

- `request_actors_age` · `CREATE INDEX request_actors_age ON access.request_actors USING btree (created_at)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-8a6fe20d4b97ba25"></a>

- `request_actors_pkey` · `CREATE UNIQUE INDEX request_actors_pkey ON access.request_actors USING btree (transaction_id)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-9f759436634bbf14"></a>

### table `access.sessions`

**active** · importer-dev write `sync/archive_backup.py:156`

[010_access](../../../deploy/010_access.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `session_id` | `uuid` | no | gen_random_uuid() |
| `account_id` | `uuid` | no |  |
| `token_hash` | `text` | no |  |
| `method` | `text` | no |  |
| `second_factor` | `boolean` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `last_seen_at` | `timestamp with time zone` | no | clock_timestamp() |
| `expires_at` | `timestamp with time zone` | no |  |
| `revoked_at` | `timestamp with time zone` | yes |  |

<a id="obj-2c833509d0b86bff"></a>

- `sessions_account_id_fkey` · `FOREIGN KEY (account_id) REFERENCES access.accounts(account_id)` · [010_access](../../../deploy/010_access.sql)
  - 0..many children to 1 parent · [`table:access.accounts`](access.md#obj-d808156c59fd035e)

<a id="obj-699393d649f5fdc0"></a>

- `sessions_account_id_not_null` · `NOT NULL account_id` · [010_access](../../../deploy/010_access.sql)

<a id="obj-5939187981380469"></a>

- `sessions_check` · `CHECK ((expires_at > created_at))` · [010_access](../../../deploy/010_access.sql)

<a id="obj-0217dd0231c6cf00"></a>

- `sessions_created_at_not_null` · `NOT NULL created_at` · [010_access](../../../deploy/010_access.sql)

<a id="obj-83099fe36a1cdd35"></a>

- `sessions_expires_at_not_null` · `NOT NULL expires_at` · [010_access](../../../deploy/010_access.sql)

<a id="obj-c15e624f0f900e1f"></a>

- `sessions_last_seen_at_not_null` · `NOT NULL last_seen_at` · [010_access](../../../deploy/010_access.sql)

<a id="obj-3b7fe5f8dbb516a5"></a>

- `sessions_method_check` · `CHECK ((method = ANY (ARRAY['password'::text, 'oidc'::text])))` · [010_access](../../../deploy/010_access.sql)

<a id="obj-0393809e296524d7"></a>

- `sessions_method_not_null` · `NOT NULL method` · [010_access](../../../deploy/010_access.sql)

<a id="obj-8301281953a2360c"></a>

- `sessions_pkey` · `PRIMARY KEY (session_id)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-0d948dd5e3c747ef"></a>

- `sessions_second_factor_not_null` · `NOT NULL second_factor` · [010_access](../../../deploy/010_access.sql)

<a id="obj-fdbcc0a14c3c4961"></a>

- `sessions_session_id_not_null` · `NOT NULL session_id` · [010_access](../../../deploy/010_access.sql)

<a id="obj-f3869e06af9dafff"></a>

- `sessions_token_hash_check` · `CHECK ((token_hash ~ '^[0-9a-f]{64}$'::text))` · [010_access](../../../deploy/010_access.sql)

<a id="obj-dbd49fb4d1ee8295"></a>

- `sessions_token_hash_key` · `UNIQUE (token_hash)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-53230728a89608e8"></a>

- `sessions_token_hash_not_null` · `NOT NULL token_hash` · [010_access](../../../deploy/010_access.sql)

<a id="obj-1b30410262717539"></a>

- `sessions_open` · `CREATE INDEX sessions_open ON access.sessions USING btree (account_id) WHERE (revoked_at IS NULL)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-e06ea20ddea7d6ed"></a>

- `sessions_pkey` · `CREATE UNIQUE INDEX sessions_pkey ON access.sessions USING btree (session_id)` · [010_access](../../../deploy/010_access.sql)

<a id="obj-95cfbd95c23432c1"></a>

- `sessions_token_hash_key` · `CREATE UNIQUE INDEX sessions_token_hash_key ON access.sessions USING btree (token_hash)` · [010_access](../../../deploy/010_access.sql)
