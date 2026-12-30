COMMENT ON FUNCTION access.authorize IS 'Raise 42501 for any condition other than true, including missing targets.';
COMMENT ON FUNCTION access.check_input IS 'Raise 22023 with a bounded reason when a command violates its input contract.';
COMMENT ON FUNCTION access.check_version IS 'Require a matching expected state. False and unknown results both raise 40001.';
COMMENT ON FUNCTION access.digest IS 'Compute the receipt digest of normalized JSONB. It is not a bearer credential.';
COMMENT ON FUNCTION access.guard_revert IS 'Stop a structural revert if the application has retained rows.';
COMMENT ON FUNCTION access.has_text IS 'Check for nonempty text after trimming whitespace.';
COMMENT ON FUNCTION access.immutable IS 'Reject direct updates and deletes of retained historical rows.';
COMMENT ON FUNCTION access.require_write IS 'Reject unsuitable isolation levels for a state-changing command.';
COMMENT ON FUNCTION access.shape IS 'Check the required and optional keys of a JSON object and reject unexpected members.';
