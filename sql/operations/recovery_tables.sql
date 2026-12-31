CREATE TABLE sources.restore_attempts (
    nonce uuid PRIMARY KEY,
    backup_id uuid NOT NULL REFERENCES sources.backup_sets,
    actor_id uuid NOT NULL REFERENCES access.actors,
    origin_xid xid8 NOT NULL DEFAULT pg_current_xact_id(),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    expires_at timestamptz NOT NULL,
    expected_digest text NOT NULL CHECK(expected_digest ~ '^[0-9a-f]{64}$'),
    completed_at timestamptz,
    result jsonb,
    CHECK(expires_at>created_at AND (completed_at IS NULL)=(result IS NULL))
);
