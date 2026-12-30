CREATE FUNCTION sources.recovery_actor() RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid;
BEGIN
    PERFORM access.require_write();
    SELECT a.actor_id INTO who FROM access.actors a
    WHERE a.enabled AND a.database_role=session_user AND a.database_group='egi_evidence_backup'
        AND access.login_group(session_user,a.role_oid)=a.database_group;
    PERFORM access.authorize(FOUND);
    RETURN who;
END $$;

CREATE FUNCTION api.restore_close(p_backup uuid,p_nonce uuid,p_digest text,p_expires timestamptz)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=sources.recovery_actor();
BEGIN
    PERFORM pg_advisory_xact_lock(704,1);
    PERFORM access.check_input(p_nonce IS NOT NULL AND p_digest ~ '^[0-9a-f]{64}$'
        AND isfinite(p_expires) AND p_expires>clock_timestamp()
        AND p_expires<=clock_timestamp()+interval '1 hour','invalid_lease');
    PERFORM access.check_version(EXISTS(SELECT FROM sources.backup_sets WHERE backup_id=p_backup
        AND expires_at>clock_timestamp()) AND NOT EXISTS(SELECT FROM sources.restore_attempts WHERE nonce=p_nonce));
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

CREATE FUNCTION api.restore_open(p_nonce uuid,p_manifest jsonb,p_receipt text,p_registry jsonb,p_copies jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=sources.recovery_actor(); lease sources.restore_attempts; backup sources.backup_sets;
    high bigint; copy jsonb; receipt_result jsonb; removed bigint; disabled bigint; blocked bigint;
    local_high bigint; n bigint;
BEGIN
    PERFORM pg_advisory_xact_lock(704,1);
    SELECT t.* INTO lease FROM sources.restore_attempts t JOIN access.restore_gate g USING(nonce,backup_id)
        WHERE t.nonce=p_nonce AND g.opened_at IS NULL AND t.actor_id=who FOR UPDATE OF t,g;
    PERFORM access.check_version(FOUND AND lease.origin_xid<>pg_current_xact_id() AND lease.completed_at IS NULL
        AND lease.expires_at>clock_timestamp());
    SELECT * INTO STRICT backup FROM sources.backup_sets WHERE backup_id=lease.backup_id FOR UPDATE;
    PERFORM access.check_version(backup.expires_at>clock_timestamp() AND access.has_text(p_receipt)
        AND (backup.secondary_receipt IS NULL OR backup.secondary_receipt=p_receipt)
        AND (backup.manifest IS NULL OR backup.manifest=p_manifest)
        AND p_manifest->>'backup_id'=backup.backup_id::text
        AND p_manifest->'contents'=sources.content_manifest());
    PERFORM access.check_input(access.shape(p_registry,ARRAY['format','high','grants','enabled','suppressed','policy'])
        AND p_registry->>'format'='egi-registry/3' AND jsonb_typeof(p_registry->'grants')='array'
        AND jsonb_typeof(p_registry->'enabled')='array' AND jsonb_typeof(p_registry->'suppressed')='array'
        AND jsonb_typeof(p_registry#>'{policy,catalogues}')='object'
        AND jsonb_typeof(p_registry#>'{policy,preparations}')='object'
        AND jsonb_typeof(p_copies)='array','invalid_registry');
    high:=(p_registry->>'high')::bigint;
    SELECT coalesce(max(event_id),0) INTO local_high FROM sources.registry_events;
    PERFORM access.check_version(access.digest(p_registry)=lease.expected_digest AND high>=local_high
        AND (p_manifest->>'registry_high')::bigint=local_high AND high<9223372036854775806
        AND p_registry->'enabled'?who::text);
    PERFORM access.check_input(jsonb_array_length(p_copies)=(SELECT count(*) FROM sources.contents)
        AND (SELECT count(DISTINCT (x->>'content_id')::uuid) FROM jsonb_array_elements(p_copies) x)
            =jsonb_array_length(p_copies)
        AND NOT EXISTS(SELECT FROM jsonb_array_elements(p_copies) x WHERE NOT EXISTS(
            SELECT FROM sources.contents c WHERE c.content_id=(x->>'content_id')::uuid)),'incomplete_recovery');
    FOR copy IN SELECT * FROM jsonb_array_elements(p_copies) LOOP
        PERFORM sources.add_location((copy->>'content_id')::uuid,copy-'content_id',true);
    END LOOP;
    INSERT INTO sources.backup_contents SELECT backup.backup_id,content_id FROM sources.contents ON CONFLICT DO NOTHING;
    UPDATE sources.backup_sets SET manifest=p_manifest,completed_at=coalesce(completed_at,clock_timestamp()),
        secondary_receipt=p_receipt WHERE backup_id=backup.backup_id;

    -- Rights are intersected. Secondary data cannot grant new access.
    WITH allowed AS MATERIALIZED (
        SELECT * FROM jsonb_to_recordset(p_registry->'grants')
            AS a(actor_id uuid,kind text,resource_id uuid,capability text)
    )
    DELETE FROM access.grants g WHERE NOT EXISTS(SELECT FROM allowed a
        WHERE (a.actor_id,a.kind,a.resource_id,a.capability)=(g.actor_id,g.kind,g.resource_id,g.capability))
        OR (g.kind='catalogue' AND g.capability IN ('approve','publish') AND EXISTS(
            SELECT FROM access.actors a WHERE a.actor_id=g.actor_id AND a.database_role IS NOT NULL));
    GET DIAGNOSTICS removed=ROW_COUNT;
    UPDATE access.actors SET enabled=false WHERE enabled AND NOT p_registry->'enabled'?actor_id::text;
    GET DIAGNOSTICS disabled=ROW_COUNT;
    UPDATE access.accounts a SET state='deactivated' WHERE state<>'deactivated' AND EXISTS(
        SELECT FROM access.actors u WHERE a.actor_id=u.actor_id AND NOT u.enabled);
    INSERT INTO sources.suppressions(acquisition_id,actor_id,reason)
        SELECT acquisition_id,who,'Retained secondary suppression' FROM sources.acquisitions
        WHERE p_registry->'suppressed'?acquisition_id::text ON CONFLICT DO NOTHING;
    GET DIAGNOSTICS n=ROW_COUNT;
    UPDATE preparation.preparations SET trashed_at=clock_timestamp()
        WHERE intake_for IS NULL AND trashed_at IS NULL AND
            NOT (p_registry#>'{policy,preparations}')?preparation_id::text;

    -- A newer restriction may refer to a target that the dump predates.
    -- Quarantine the whole catalogue instead of guessing at equivalence.
    DELETE FROM catalogue.active_targets;
    UPDATE catalogue.catalogues SET enabled=false WHERE enabled
        AND ((p_registry#>'{policy,catalogues}')->>catalogue_id::text)::bigint IS DISTINCT FROM policy_version;
    GET DIAGNOSTICS blocked=ROW_COUNT;
    UPDATE catalogue.catalogues SET active_release=NULL,revision=revision+1,public_sequence=public_sequence+1;
    INSERT INTO catalogue.public_state VALUES(true,1) ON CONFLICT(singleton)
        DO UPDATE SET generation=catalogue.public_state.generation+1;

    -- An exported snapshot can contain a still unacknowledged fence.
    -- Preserve the high-water mark, including events newer than the dump.
    UPDATE sources.registry_fences SET acknowledged_at=clock_timestamp(),digest=lease.expected_digest
        WHERE acknowledged_at IS NULL;
    EXECUTE format('ALTER SEQUENCE sources.registry_events_event_id_seq RESTART WITH %s',high+1);
    INSERT INTO sources.registry_fences(nonce,actor_id) VALUES(p_nonce,who);
    INSERT INTO sources.registry_events(nonce,action,details)
        VALUES(p_nonce,'recovered',jsonb_build_object('prior_high',high,'backup_id',lease.backup_id));
    receipt_result:=jsonb_build_object('revoked',removed,'disabled',disabled,'suppressed',n,'quarantined',blocked,
        'verified_copies',jsonb_array_length(p_copies),'registry_high',high+1,'pending_nonce',p_nonce);
    UPDATE sources.restore_attempts SET completed_at=clock_timestamp(),result=receipt_result
        WHERE nonce=p_nonce AND expires_at>clock_timestamp();
    PERFORM access.check_version(FOUND);
    UPDATE access.restore_gate SET opened_at=clock_timestamp(),registry_digest=lease.expected_digest
        WHERE nonce=p_nonce;
    INSERT INTO access.events(actor_id,action,details) VALUES(who,'restored',receipt_result);
    RETURN receipt_result;
END $$;
