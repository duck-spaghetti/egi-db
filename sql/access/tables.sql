-- Authentication is split between a trusted sign-in broker and the
-- transaction-bound editorial connection. Service logins never accept a
-- caller-supplied actor id. The owner provisions each machine separately.
CREATE TABLE access.actors (
    actor_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    database_role name UNIQUE,
    role_oid oid UNIQUE,
    database_group name,
    display_name text NOT NULL CHECK (access.has_text(display_name)),
    enabled boolean NOT NULL DEFAULT true,
    CHECK ((database_role IS NULL) = (role_oid IS NULL)),
    CHECK ((database_role IS NULL) = (database_group IS NULL))
);
COMMENT ON TABLE access.actors IS 'One human or service principal. A machine login must match its name, original role OID and registered group.';

CREATE TABLE access.accounts (
 account_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 actor_id uuid UNIQUE NOT NULL REFERENCES access.actors,
 login_name text UNIQUE NOT NULL CHECK(login_name ~ '^[a-z0-9][a-z0-9._-]{2,39}$'),
 role text NOT NULL CHECK(role IN ('admin','moderator')),
 state text NOT NULL DEFAULT 'pending' CHECK(state IN ('pending','active','deactivated')),
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 created_by uuid REFERENCES access.actors
);
-- `secret` is the app's argon2 password hash or the TOTP secret; OIDC is issuer + subject.
CREATE TABLE access.identities (
 identity_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 account_id uuid NOT NULL REFERENCES access.accounts,
 kind text NOT NULL CHECK(kind IN ('password','oidc','totp')),
 secret text CHECK(btrim(secret)<>''),
 issuer text CHECK(btrim(issuer)<>''),
 subject text CHECK(btrim(subject)<>''),
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 CHECK((kind='oidc')=(issuer IS NOT NULL AND subject IS NOT NULL)),
 CHECK((kind='oidc')=(secret IS NULL)),
 UNIQUE(account_id,kind)
);
CREATE UNIQUE INDEX identities_oidc ON access.identities(issuer,subject) WHERE kind='oidc';
CREATE TABLE access.invitations (
 invitation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 account_id uuid NOT NULL REFERENCES access.accounts,
 token_hash text UNIQUE NOT NULL CHECK(token_hash ~ '^[0-9a-f]{64}$'),
 created_by uuid REFERENCES access.actors,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 expires_at timestamptz NOT NULL,
 used_at timestamptz,
 revoked_at timestamptz,
 CHECK(expires_at>created_at)
);
CREATE UNIQUE INDEX invitations_one_outstanding ON access.invitations(account_id)
    WHERE used_at IS NULL AND revoked_at IS NULL;
CREATE TABLE access.sessions (
 session_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 account_id uuid NOT NULL REFERENCES access.accounts,
 token_hash text UNIQUE NOT NULL CHECK(token_hash ~ '^[0-9a-f]{64}$'),
 method text NOT NULL CHECK(method IN ('password','oidc')),
 second_factor boolean NOT NULL,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 last_seen_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 expires_at timestamptz NOT NULL,
 revoked_at timestamptz,
 CHECK(expires_at>created_at)
);
CREATE INDEX sessions_open ON access.sessions(account_id) WHERE revoked_at IS NULL;
-- The verified actor of one transaction. A rolled-back transaction leaves no row;
-- committed rows only matter for their own transaction id and are pruned after a day.
CREATE TABLE access.request_actors (
 transaction_id xid8 PRIMARY KEY,
 principal name NOT NULL DEFAULT session_user,
 purpose text NOT NULL CHECK (purpose IN ('read','write','geography')),
 resource_id uuid, item_id uuid,
 session_id uuid NOT NULL REFERENCES access.sessions,
 actor_id uuid NOT NULL REFERENCES access.actors,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE INDEX request_actors_age ON access.request_actors(created_at);
-- Every account step; actor NULL when the person acts before signing in or the owner bootstraps.
CREATE TABLE access.events (
 event_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 account_id uuid REFERENCES access.accounts,
 actor_id uuid REFERENCES access.actors,
 action text NOT NULL,
 details jsonb NOT NULL DEFAULT '{}'::jsonb,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

-- Installation has no rows. Once restored, never silently fall back to
-- the primary object location while the region may be unavailable.
CREATE TABLE access.restore_gate (
    singleton boolean PRIMARY KEY DEFAULT true CHECK (singleton),
    nonce uuid NOT NULL,
    backup_id uuid NOT NULL,
    closed_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    opened_at timestamptz,
    registry_digest text,
    CHECK ((opened_at IS NULL)=(registry_digest IS NULL))
);

COMMENT ON TABLE access.restore_gate IS 'Recovery interlock. Absence means a new installation. A closed gate denies normal callers.';
COMMENT ON COLUMN access.restore_gate.singleton IS 'Single row for the restored database.';
COMMENT ON COLUMN access.restore_gate.nonce IS 'Independent lease on the latest secondary registry.';
COMMENT ON COLUMN access.restore_gate.backup_id IS 'Backup on which recovery is based.';
COMMENT ON COLUMN access.restore_gate.closed_at IS 'Time ordinary requests stopped.';
COMMENT ON COLUMN access.restore_gate.opened_at IS 'Successful recovery commit time, absent while access is closed.';
COMMENT ON COLUMN access.restore_gate.registry_digest IS 'Verified secondary registry SHA-256, absent while closed.';
