-- Deploy egi_catalogue:013_operations
-- requires: 003_transports
-- requires: 012_readers
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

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

CREATE FUNCTION sources.recovery_actor() RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid;
BEGIN
    PERFORM access.require_write();
    SELECT a.actor_id INTO who FROM access.actors a JOIN pg_roles u ON u.oid=a.role_oid
        JOIN pg_auth_members m ON m.member=u.oid JOIN pg_roles g ON g.oid=m.roleid
    WHERE a.enabled AND a.database_role=session_user AND u.rolname=session_user
        AND g.rolname='egi_evidence_backup' AND m.inherit_option AND u.rolcanlogin
        AND NOT (u.rolsuper OR u.rolcreaterole OR u.rolcreatedb OR u.rolreplication OR u.rolbypassrls)
        AND NOT EXISTS(SELECT FROM pg_roles x WHERE x.rolname LIKE 'egi\_%' ESCAPE '\'
            AND x.rolname NOT IN ('egi_evidence_backup',session_user)
            AND pg_has_role(u.oid,x.oid,'MEMBER'));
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

GRANT EXECUTE ON FUNCTION api.restore_close,api.restore_open TO egi_evidence_backup;

CREATE FUNCTION api.maintenance_sweep(p_limit int DEFAULT 500,p_apply boolean DEFAULT false)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.machine(); cutoff timestamptz:=statement_timestamp(); result jsonb;
    bindings xid8[]; contacts uuid[]; payloads uuid[]; expired uuid[]; caches tid[];
BEGIN
    PERFORM access.require_write();
    PERFORM access.check_input(p_limit BETWEEN 1 AND 10000 AND p_apply IS NOT NULL,'invalid_batch');
    bindings:=ARRAY(SELECT transaction_id FROM access.request_actors WHERE created_at<cutoff-interval '1 day'
        ORDER BY created_at,transaction_id LIMIT p_limit FOR UPDATE SKIP LOCKED);
    contacts:=ARRAY(SELECT report_id FROM catalogue.submissions WHERE expires_at<=cutoff
        ORDER BY expires_at,report_id LIMIT p_limit FOR UPDATE SKIP LOCKED);
    caches:=ARRAY(SELECT ctid FROM geo.geocoding_cache WHERE expires_at<=cutoff
        ORDER BY expires_at,input_digest LIMIT p_limit FOR UPDATE SKIP LOCKED);
    payloads:=ARRAY(SELECT job_id FROM ai.jobs WHERE status IN ('succeeded','cancelled','failed')
        AND input_text IS NOT NULL AND coalesce(completed_at,cancelled_at,created_at)<cutoff-interval '30 days'
        ORDER BY created_at,job_id LIMIT p_limit FOR UPDATE SKIP LOCKED);
    expired:=ARRAY(SELECT job_id FROM ai.jobs WHERE status='dispatched' AND lease_expires<=cutoff
        ORDER BY lease_expires,job_id LIMIT p_limit FOR UPDATE SKIP LOCKED);
    result:=jsonb_build_object('applied',p_apply,'bindings',cardinality(bindings),'contacts',cardinality(contacts),
        'geocoding',cardinality(caches),'payloads',cardinality(payloads),'uncertain',cardinality(expired));
    IF p_apply THEN
        DELETE FROM access.request_actors WHERE transaction_id=ANY(bindings);
        DELETE FROM catalogue.submissions WHERE report_id=ANY(contacts);
        DELETE FROM geo.geocoding_cache WHERE ctid=ANY(caches);
        UPDATE ai.jobs SET input_text=NULL,redactions=NULL WHERE job_id=ANY(payloads);
        UPDATE ai.jobs SET status='uncertain',failure='expired' WHERE job_id=ANY(expired);
        INSERT INTO ai.events(job_id,actor_id,action,configuration_id)
            SELECT job_id,who,'expired_after_dispatch',configuration_id FROM ai.jobs WHERE job_id=ANY(expired);
        INSERT INTO access.events(actor_id,action,details) VALUES(who,'maintenance',result);
    END IF;
    RETURN result;
END $$;

CREATE FUNCTION api.operations_queue(p_limit int DEFAULT 100,p_offset int DEFAULT 0) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.machine();
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0,'invalid_page');
    RETURN QUERY WITH work AS (
        SELECT 'intent' AS kind,operation_id AS id,status AS state,created_at FROM sources.intents
            WHERE status IN ('pending','running','failed')
        UNION ALL SELECT 'backup',backup_id,'pending',created_at FROM sources.backup_sets WHERE completed_at IS NULL
        UNION ALL SELECT 'registry',nonce,'pending',requested_at FROM sources.registry_fences f
            WHERE acknowledged_at IS NULL AND EXISTS(SELECT FROM sources.registry_events e WHERE e.nonce=f.nonce)
        UNION ALL SELECT 'budget',j.job_id,j.status,j.created_at FROM ai.jobs j
            JOIN ai.budget_reservations r USING(job_id) LEFT JOIN ai.charges c USING(job_id)
            WHERE c.job_id IS NULL AND (j.status IN ('uncertain','cancelled') OR j.lease_expires<=clock_timestamp())
        UNION ALL SELECT 'catalogue',catalogue_id,'quarantined',created_at FROM catalogue.catalogues WHERE NOT enabled
    ) SELECT to_jsonb(w) FROM work w ORDER BY created_at,kind,id LIMIT p_limit OFFSET p_offset;
END $$;

CREATE FUNCTION access.audit_roles() RETURNS TABLE(principal name,issue text)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH roles AS (
        SELECT oid,rolname,rolcanlogin,rolsuper,rolcreaterole,rolcreatedb,rolreplication,rolbypassrls FROM pg_roles
        WHERE rolname=ANY(ARRAY['egi_core_owner',
            'egi_app_editor',
            'egi_session_broker',
            'egi_map_reader',
            'egi_intake',
            'egi_importer',
            'egi_reference_writer',
            'egi_evidence_writer',
            'egi_evidence_backup',
            'egi_ai_worker',
            'egi_maintenance',
            'egi_transport_loader',
            'egi_transport_reader']::name[])
    ), users AS (
        SELECT u.*,ARRAY(SELECT g.rolname FROM roles g WHERE pg_has_role(u.oid,g.oid,'MEMBER')
            ORDER BY g.rolname) AS memberships FROM pg_roles u WHERE u.rolcanlogin AND NOT u.rolsuper
    )
    SELECT rolname,'unsafe_group' FROM roles r WHERE rolcanlogin OR rolsuper OR rolcreaterole OR rolcreatedb
        OR rolreplication OR rolbypassrls OR EXISTS(SELECT FROM pg_auth_members m WHERE m.member=r.oid)
        OR (rolname='egi_core_owner' AND EXISTS(SELECT FROM pg_auth_members m WHERE m.roleid=r.oid))
    UNION ALL SELECT rolname,'mixed_or_privileged_login' FROM users
        WHERE cardinality(memberships)>1 OR (cardinality(memberships)>0
            AND (rolcreaterole OR rolcreatedb OR rolreplication OR rolbypassrls))
    UNION ALL SELECT u.rolname,'indirect_grant' FROM users u WHERE cardinality(u.memberships)>0 AND NOT EXISTS(
        SELECT FROM pg_auth_members m JOIN roles g ON g.oid=m.roleid WHERE m.member=u.oid
            AND m.inherit_option AND NOT m.admin_option)
    UNION ALL SELECT a.database_role,'unbound_actor' FROM access.actors a LEFT JOIN users u ON u.oid=a.role_oid
        WHERE a.database_role IS NOT NULL AND a.enabled AND (u.rolname IS DISTINCT FROM a.database_role
            OR cardinality(u.memberships)<>1)
    UNION ALL SELECT u.rolname,'direct_relation_access' FROM users u WHERE cardinality(u.memberships)>0
        AND EXISTS(SELECT FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
            WHERE n.nspname IN ('api','access','sources','cards','preparation','catalogue','transports',
                'taxonomy','i18n','ai','geo','hsds') AND c.relkind IN ('v','m','r','p')
            AND has_table_privilege(u.oid,c.oid,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER'))
$$;

CREATE FUNCTION api.role_audit() RETURNS TABLE(principal name,issue text)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.machine();
    RETURN QUERY SELECT * FROM access.audit_roles() ORDER BY 1,2;
END $$;
GRANT EXECUTE ON FUNCTION api.operations_queue,api.role_audit,api.maintenance_sweep TO egi_maintenance;

COMMENT ON FUNCTION api.restore_close IS 'Close all normal entrypoints against a trusted secondary digest and retire outstanding sessions.';
COMMENT ON FUNCTION api.restore_open IS 'Validate the leased registry, manifest and copies, then reduce recovered authority and invalidate releases.';
COMMENT ON FUNCTION api.maintenance_sweep IS 'Inspect or retire bounded batches of expired private data and uncertain work.';
COMMENT ON FUNCTION api.operations_queue IS 'List identifiers of outstanding operations without evidence, contacts or inputs.';
COMMENT ON FUNCTION api.role_audit IS 'Identify indirect mixed or privileged logins and unintended relation grants.';
COMMENT ON TABLE sources.restore_attempts IS 'One-use lease authorizing controlled recovery of a previously exported backup.';
COMMENT ON COLUMN sources.restore_attempts.nonce IS 'Unique coordination key also recorded on the secondary.';
COMMENT ON COLUMN sources.restore_attempts.backup_id IS 'Private backup snapshot identifier.';
COMMENT ON COLUMN sources.restore_attempts.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN sources.restore_attempts.origin_xid IS 'Full PostgreSQL transaction identifier of the creating operation.';
COMMENT ON COLUMN sources.restore_attempts.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN sources.restore_attempts.expires_at IS 'Absolute expiry, exclusive.';
COMMENT ON COLUMN sources.restore_attempts.expected_digest IS 'Expected digest obtained from the independently leased secondary registry.';
COMMENT ON COLUMN sources.restore_attempts.completed_at IS 'Time work finished. Absent while incomplete.';
COMMENT ON COLUMN sources.restore_attempts.result IS 'Counts recorded on a successful recovery or null while closed.';

COMMENT ON FUNCTION access.audit_roles IS 'Identify unexpected memberships, unbound actors and direct private relation access.';
COMMENT ON FUNCTION sources.policy_loss IS 'Record a recoverable restriction change when a live backup could predate it.';
COMMENT ON FUNCTION sources.recovery_actor IS 'Resolve the dedicated unprivileged backup login even while normal access is closed.';

COMMIT;
