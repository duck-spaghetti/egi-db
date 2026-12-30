-- A registry is an externally attested ceiling. Restore never adds an
-- actor, a grant, a catalogue, a source or a public activation.
CREATE OR REPLACE FUNCTION sources.registry_policy() RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT jsonb_build_object('catalogues',coalesce((
        SELECT jsonb_object_agg(catalogue_id::text,policy_version) FROM catalogue.catalogues WHERE enabled),'{}'),
        'preparations',coalesce((SELECT jsonb_object_agg(preparation_id::text,true)
            FROM preparation.preparations WHERE trashed_at IS NULL AND purged_at IS NULL
            AND (expires_at IS NULL OR expires_at>statement_timestamp())),'{}'))
$$;

-- If a saved copy could contain the resource, fence changes to its
-- disclosure policy or removal just like revoking an evidence grant.
CREATE FUNCTION sources.policy_loss() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE fence uuid; domain text; target uuid;
BEGIN
    IF EXISTS(SELECT FROM access.restore_gate WHERE opened_at IS NULL) THEN
        PERFORM access.authorize(pg_has_role(session_user,'egi_evidence_backup','USAGE'));
        RETURN NULL;
    END IF;
    IF TG_TABLE_NAME='catalogues' THEN
        domain:='catalogues'; target:=NEW.catalogue_id;
    ELSE
        domain:='preparations'; target:=NEW.preparation_id;
    END IF;
    PERFORM pg_advisory_xact_lock(704,1);
    IF NOT EXISTS(SELECT FROM sources.backup_sets WHERE expires_at>clock_timestamp() AND
        (manifest IS NULL OR manifest->'policy'->domain?target::text)) THEN RETURN NULL; END IF;
    SELECT nonce INTO fence FROM sources.registry_fences
        WHERE origin_xid=pg_current_xact_id() AND acknowledged_at IS NULL;
    IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='registry_fence_required'; END IF;
    INSERT INTO sources.registry_events(nonce,action,details)
        VALUES(fence,'restrict',jsonb_build_object('domain',domain,'target',target));
    RETURN NULL;
END $$;
CREATE TRIGGER fence_policy AFTER UPDATE OF policy_version ON catalogue.catalogues
    FOR EACH ROW WHEN(NEW.policy_version<>OLD.policy_version) EXECUTE FUNCTION sources.policy_loss();
CREATE TRIGGER fence_trash AFTER UPDATE OF trashed_at ON preparation.preparations
    FOR EACH ROW WHEN(NEW.trashed_at IS NOT NULL AND OLD.trashed_at IS NULL) EXECUTE FUNCTION sources.policy_loss();
