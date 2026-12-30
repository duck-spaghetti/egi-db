-- Revert egi_catalogue:001_platform
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();

DROP FUNCTION access.has_text, access.shape, access.digest, access.immutable,
    access.require_write, access.check_version, access.authorize, access.check_input, access.guard_revert;
DROP SCHEMA api, access;
-- Keep database hardening, extension installations and cluster roles. They
-- may also support other databases. No services get login credentials.

COMMIT;
