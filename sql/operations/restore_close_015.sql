CREATE OR REPLACE FUNCTION api.restore_close(p_backup uuid,p_nonce uuid,p_digest text,p_expires timestamptz)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=sources.recovery_actor();
BEGIN
    PERFORM pg_advisory_xact_lock(704,1);
    PERFORM access.check_input(p_nonce IS NOT NULL AND p_digest ~ '^[0-9a-f]{64}$'
        AND isfinite(p_expires) AND p_expires>clock_timestamp()
        AND p_expires<=clock_timestamp()+interval '1 hour','invalid_lease');
    PERFORM access.check_version(EXISTS(SELECT FROM sources.backup_sets WHERE backup_id=p_backup
        AND expires_at>clock_timestamp()) AND NOT EXISTS(SELECT FROM sources.restore_attempts WHERE nonce=p_nonce));
    -- The advisory lock above serializes closure, renewal and reopening.
    IF EXISTS(SELECT FROM access.restore_gate WHERE opened_at IS NULL) THEN
        PERFORM access.authorize(EXISTS(
            SELECT FROM access.restore_gate g JOIN sources.restore_attempts t USING(nonce,backup_id)
            WHERE g.opened_at IS NULL AND t.completed_at IS NULL AND t.actor_id=who
                AND t.backup_id=p_backup));
        PERFORM access.check_version(EXISTS(
            SELECT FROM access.restore_gate g JOIN sources.restore_attempts t USING(nonce,backup_id)
            WHERE g.opened_at IS NULL AND t.expires_at<=clock_timestamp()));
    END IF;
    INSERT INTO sources.restore_attempts(nonce,backup_id,actor_id,expires_at,expected_digest)
        VALUES(p_nonce,p_backup,who,p_expires,p_digest);
    INSERT INTO access.restore_gate(singleton,nonce,backup_id) VALUES(true,p_nonce,p_backup)
        ON CONFLICT(singleton) DO UPDATE SET nonce=p_nonce,backup_id=p_backup,
            closed_at=clock_timestamp(),opened_at=NULL,registry_digest=NULL;
    DELETE FROM access.request_actors;
    UPDATE access.sessions SET revoked_at=clock_timestamp() WHERE revoked_at IS NULL;
    UPDATE access.invitations SET revoked_at=clock_timestamp() WHERE used_at IS NULL AND revoked_at IS NULL;
    UPDATE ai.jobs SET status='cancelled',cancelled_at=clock_timestamp()
        WHERE status IN ('queued','leased','dispatched','uncertain');
    INSERT INTO access.events(actor_id,action,details)
        VALUES(who,'restore_closed',jsonb_build_object('backup_id',p_backup,'nonce',p_nonce));
END $$;
