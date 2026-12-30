COMMENT ON FUNCTION api.restore_close IS 'Close all normal entrypoints against a trusted secondary digest and retire outstanding sessions.';
COMMENT ON FUNCTION api.restore_open IS 'Validate the leased registry, manifest and copies, then reduce recovered authority and invalidate releases.';
COMMENT ON FUNCTION api.maintenance_sweep IS 'Inspect or retire bounded batches of expired private data and uncertain work.';
COMMENT ON FUNCTION api.operations_queue IS 'List identifiers of outstanding operations without evidence, contacts or inputs.';
COMMENT ON FUNCTION api.role_audit IS 'Identify indirect mixed or privileged logins and unintended relation grants.';
COMMENT ON TABLE sources.restore_attempts IS 'One-use lease authorizing controlled recovery of a previously exported backup.';
COMMENT ON COLUMN sources.restore_attempts.nonce IS 'Unique coordination key also recorded on the secondary.';
COMMENT ON COLUMN sources.restore_attempts.backup_id IS 'Private backup snapshot identifier.';
COMMENT ON COLUMN sources.restore_attempts.actor_id IS 'Registered operator who closed the restored database and owns this lease.';
COMMENT ON COLUMN sources.restore_attempts.origin_xid IS 'Full PostgreSQL transaction identifier of the creating operation.';
COMMENT ON COLUMN sources.restore_attempts.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN sources.restore_attempts.expires_at IS 'End of the independent recovery lease. Maximum duration is one hour.';
COMMENT ON COLUMN sources.restore_attempts.expected_digest IS 'Expected digest obtained from the independently leased secondary registry.';
COMMENT ON COLUMN sources.restore_attempts.completed_at IS 'Time work finished. Absent while incomplete.';
COMMENT ON COLUMN sources.restore_attempts.result IS 'Counts recorded on a successful recovery or null while closed.';

COMMENT ON FUNCTION access.audit_roles IS 'Identify unexpected memberships, unbound actors and direct private relation access.';
COMMENT ON FUNCTION sources.policy_loss IS 'Record a recoverable restriction change when a live backup could predate it.';
COMMENT ON FUNCTION sources.recovery_actor IS 'Resolve the dedicated unprivileged backup login even while normal access is closed.';
