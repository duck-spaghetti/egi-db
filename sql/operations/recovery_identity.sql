CREATE FUNCTION sources.recovery_identity() RETURNS uuid
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid;
BEGIN
    SELECT a.actor_id INTO who FROM access.actors a
    WHERE a.enabled AND a.database_role=session_user AND a.database_group='egi_evidence_backup'
        AND access.login_group(session_user,a.role_oid)=a.database_group;
    PERFORM access.authorize(FOUND);
    RETURN who;
END $$;

COMMENT ON FUNCTION sources.recovery_identity() IS 'Validate the original registered backup login independently of transaction mode and restore state.';

CREATE OR REPLACE FUNCTION sources.recovery_actor() RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.require_write();
    RETURN sources.recovery_identity();
END $$;
