-- Serialize archival permission losses with the coordinator's durable
-- secondary pending marker. No event means no registry publication is due.
CREATE FUNCTION api.registry_begin(p_nonce uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(true);
BEGIN
    PERFORM pg_advisory_xact_lock(704,1);
    IF EXISTS (SELECT FROM sources.registry_fences f WHERE acknowledged_at IS NULL
        AND EXISTS(SELECT FROM sources.registry_events e WHERE e.nonce=f.nonce)) THEN
        RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='registry_pending';
    END IF;
    INSERT INTO sources.registry_fences(nonce,actor_id) VALUES(p_nonce,who);
END $$;

CREATE FUNCTION sources.record_revocation() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE fence uuid; event text; payload jsonb;
BEGIN
    IF EXISTS (SELECT FROM access.restore_gate WHERE opened_at IS NULL) THEN
        -- Only the recovery contract may mutate rights while closed.
        PERFORM access.authorize(pg_has_role(session_user,'egi_evidence_backup','USAGE'));
        RETURN NULL;
    END IF;
    PERFORM pg_advisory_xact_lock(704,1);
    IF NOT EXISTS(SELECT FROM sources.acquisitions) AND NOT EXISTS(SELECT FROM sources.backup_sets) THEN
        RETURN NULL;
    END IF;
    SELECT nonce INTO fence FROM sources.registry_fences
        WHERE origin_xid=pg_current_xact_id() AND acknowledged_at IS NULL;
    IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='registry_fence_required'; END IF;
    IF TG_TABLE_NAME='grants' THEN
        event:='revoke';
        payload:=jsonb_build_object('actor_id',OLD.actor_id,'kind',OLD.kind,
            'resource_id',OLD.resource_id,'capability',OLD.capability);
    ELSIF TG_TABLE_NAME='actors' THEN
        event:='disable';
        payload:=jsonb_build_object('actor_id',NEW.actor_id);
    ELSE
        event:='suppress';
        payload:=to_jsonb(NEW);
    END IF;
    INSERT INTO sources.registry_events(nonce,action,details) VALUES(fence,event,payload);
    RETURN NULL;
END $$;
CREATE TRIGGER record_revoke AFTER DELETE ON access.grants
    FOR EACH ROW EXECUTE FUNCTION sources.record_revocation();
CREATE TRIGGER record_disable AFTER UPDATE OF enabled ON access.actors
    FOR EACH ROW WHEN (OLD.enabled AND NOT NEW.enabled) EXECUTE FUNCTION sources.record_revocation();
CREATE TRIGGER record_suppression AFTER INSERT ON sources.suppressions
    FOR EACH ROW EXECUTE FUNCTION sources.record_revocation();
