-- Consumers may already hold actor, grant, catalogue or intent rows.
-- Never queue on the registry while retaining one of those locks.
CREATE FUNCTION sources.try_registry(exclusive boolean) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF NOT (CASE WHEN exclusive THEN pg_try_advisory_xact_lock(704,1)
                ELSE pg_try_advisory_xact_lock_shared(704,1) END) THEN
        RAISE EXCEPTION 'registry_busy' USING ERRCODE='40001';
    END IF;
END $$;
COMMENT ON FUNCTION sources.try_registry IS 'Acquire the registry fence without waiting behind a holder of resource locks.';

CREATE OR REPLACE FUNCTION api.evidence_finish(p_operation uuid,p_descriptor jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE intent sources.intents:=sources.own_intent(p_operation,true);
    d jsonb:=intent.body; content uuid; resource uuid; acquired uuid; extracted uuid; result jsonb;
BEGIN
    IF intent.status='complete' THEN
        PERFORM access.check_version(intent.descriptor=p_descriptor);
        RETURN intent.receipt;
    END IF;
    PERFORM access.check_version((intent.operation='original' AND intent.status='pending')
        OR (intent.operation='extraction' AND intent.status='running'));
    PERFORM sources.validate_descriptor(p_descriptor);
    IF intent.operation='original' AND (d->'sha256',d->'byte_length',d->'media_type')
        IS DISTINCT FROM (p_descriptor->'sha256',p_descriptor->'size',p_descriptor->'media_type') THEN
        RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='capture_mismatch';
    END IF;
    PERFORM sources.try_registry(false);
    INSERT INTO sources.contents(source_id,sha256,byte_length)
        VALUES(intent.source_id,p_descriptor->>'sha256',(p_descriptor->>'size')::bigint)
        ON CONFLICT DO NOTHING;
    SELECT content_id INTO content FROM sources.contents
        WHERE source_id=intent.source_id AND sha256=p_descriptor->>'sha256';
    PERFORM sources.add_location(content,p_descriptor,false);
    IF intent.operation='original' THEN
        INSERT INTO sources.resources(source_id,resource_key)
            VALUES(intent.source_id,d->>'resource') ON CONFLICT DO NOTHING;
        SELECT resource_id INTO resource FROM sources.resources
            WHERE source_id=intent.source_id AND resource_key=d->>'resource';
        INSERT INTO sources.acquisitions(source_id,resource_id,operation_id,content_id,media_type,
            acquired_at,provenance,edition)
        VALUES(intent.source_id,resource,p_operation,content,d->>'media_type',
            (d->>'acquired_at')::timestamptz,d->'provenance',d->'edition')
        RETURNING acquisition_id INTO acquired;
    ELSE
        acquired:=(d->>'acquisition_id')::uuid;
        INSERT INTO sources.extractions(source_id,acquisition_id,operation_id,content_id,media_type,
            method,version,configuration)
        VALUES(intent.source_id,acquired,p_operation,content,p_descriptor->>'media_type',
            d->>'method',d->>'version',d->'configuration') RETURNING extraction_id INTO extracted;
    END IF;
    result:=jsonb_build_object('operation_id',p_operation,'acquisition_id',acquired,'content_id',content,
        'extraction_id',extracted,'sha256',p_descriptor->'sha256','byte_length',p_descriptor->'size',
        'media_type',p_descriptor->'media_type','status','complete','edition',d->'edition');
    IF extracted IS NOT NULL THEN result:=result||(d-'operation'-'acquisition_id'); END IF;
    UPDATE sources.intents SET status='complete',descriptor=p_descriptor,receipt=result
        WHERE operation_id=p_operation;
    RETURN result;
END $$;

CREATE OR REPLACE FUNCTION api.registry_begin(p_nonce uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(true);
BEGIN
    PERFORM sources.try_registry(true);
    IF EXISTS (SELECT FROM sources.registry_fences f WHERE acknowledged_at IS NULL
        AND EXISTS(SELECT FROM sources.registry_events e WHERE e.nonce=f.nonce)) THEN
        RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='registry_pending';
    END IF;
    INSERT INTO sources.registry_fences(nonce,actor_id) VALUES(p_nonce,who);
END $$;

CREATE OR REPLACE FUNCTION sources.record_revocation() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE fence uuid; event text; payload jsonb;
BEGIN
    IF EXISTS (SELECT FROM access.restore_gate WHERE opened_at IS NULL) THEN
        -- Only the recovery contract may mutate rights while closed.
        PERFORM access.authorize(pg_has_role(session_user,'egi_evidence_backup','USAGE'));
        RETURN NULL;
    END IF;
    PERFORM sources.try_registry(true);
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

CREATE OR REPLACE FUNCTION sources.policy_loss() RETURNS trigger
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
    PERFORM sources.try_registry(true);
    IF NOT EXISTS(SELECT FROM sources.backup_sets WHERE expires_at>clock_timestamp() AND
        (manifest IS NULL OR manifest->'policy'->domain?target::text)) THEN RETURN NULL; END IF;
    SELECT nonce INTO fence FROM sources.registry_fences
        WHERE origin_xid=pg_current_xact_id() AND acknowledged_at IS NULL;
    IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='registry_fence_required'; END IF;
    INSERT INTO sources.registry_events(nonce,action,details)
        VALUES(fence,'restrict',jsonb_build_object('domain',domain,'target',target));
    RETURN NULL;
END $$;

CREATE OR REPLACE FUNCTION api.registry_export() RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
    PERFORM access.machine();
    PERFORM sources.try_registry(false);
    result:=sources.registry_snapshot();
    RETURN jsonb_build_object('registry',result,'digest',access.digest(result),
        'nonce',(SELECT f.nonce FROM sources.registry_fences f WHERE f.acknowledged_at IS NULL
        AND EXISTS(SELECT FROM sources.registry_events e WHERE e.nonce=f.nonce)));
END $$;

CREATE OR REPLACE FUNCTION api.registry_ack(p_nonce uuid,p_digest text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.require_write();
    PERFORM access.machine();
    PERFORM sources.try_registry(true);
    IF EXISTS(SELECT FROM sources.registry_fences WHERE nonce=p_nonce AND digest=p_digest) THEN RETURN; END IF;
    PERFORM access.check_version(p_digest=access.digest(sources.registry_snapshot()));
    UPDATE sources.registry_fences SET acknowledged_at=clock_timestamp(),digest=p_digest
        WHERE nonce=p_nonce AND acknowledged_at IS NULL AND origin_xid<>pg_current_xact_id();
    PERFORM access.check_input(FOUND,'unknown_fence');
END $$;

CREATE OR REPLACE FUNCTION api.backup_begin(p_expires timestamptz) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.machine(); result uuid;
BEGIN
    PERFORM access.require_write();
    PERFORM access.check_input(p_expires>clock_timestamp() AND isfinite(p_expires),'invalid_expiry');
    PERFORM sources.try_registry(true);
    INSERT INTO sources.backup_sets(created_by,expires_at)
        VALUES(who,p_expires) RETURNING backup_id INTO result;
    RETURN result;
END $$;

CREATE OR REPLACE FUNCTION api.retention_plan() RETURNS TABLE(acquisition_id uuid,eligible boolean,holds text[])
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.machine();
    PERFORM sources.try_registry(false);
    RETURN QUERY WITH membership AS (
        SELECT a.acquisition_id aid,a.content_id cid FROM sources.acquisitions a
        UNION SELECT e.acquisition_id,e.content_id FROM sources.extractions e
    ), protected AS (
        SELECT a.acquisition_id AS key,array_remove(ARRAY[
            CASE WHEN a.acquired_at IS NULL THEN 'unknown_time' END,
            CASE WHEN a.provenance->'uses_classified' IS DISTINCT FROM 'true'::jsonb THEN 'unclassified' END,
            CASE WHEN EXISTS(SELECT FROM sources.uses u WHERE u.acquisition_id=a.acquisition_id
                AND u.released_at IS NULL) THEN 'in_use' END,
            CASE WHEN greatest(a.acquired_at,(SELECT max(greatest(u.created_at,u.released_at))
                FROM sources.uses u WHERE u.acquisition_id=a.acquisition_id))
                >statement_timestamp()-interval '90 days' THEN 'recent' END,
            CASE WHEN EXISTS(SELECT FROM sources.backup_sets WHERE completed_at IS NULL)
                OR EXISTS(SELECT FROM sources.backup_sets b JOIN sources.backup_contents c USING(backup_id)
                    JOIN membership m ON m.cid=c.content_id WHERE m.aid=a.acquisition_id
                    AND b.expires_at>statement_timestamp()) THEN 'backup' END,
            CASE WHEN EXISTS(SELECT FROM membership m JOIN membership n USING(cid)
                WHERE m.aid=a.acquisition_id AND n.aid<>m.aid) THEN 'shared_content' END,
            CASE WHEN NOT sources.available(a.acquisition_id) THEN 'suppressed' END
        ],NULL) AS blockers FROM sources.acquisitions a
    ) SELECT key,cardinality(blockers)=0,blockers FROM protected ORDER BY key;
END $$;

CREATE OR REPLACE FUNCTION api.restore_close(p_backup uuid,p_nonce uuid,p_digest text,p_expires timestamptz)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=sources.recovery_actor();
BEGIN
    PERFORM sources.try_registry(true);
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

CREATE OR REPLACE FUNCTION api.restore_open(p_nonce uuid,p_manifest jsonb,p_receipt text,p_registry jsonb,p_copies jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=sources.recovery_actor(); lease sources.restore_attempts; backup sources.backup_sets;
    high bigint; copy jsonb; receipt_result jsonb; removed bigint; disabled bigint; blocked bigint;
    local_high bigint; n bigint;
BEGIN
    PERFORM sources.try_registry(true);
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
