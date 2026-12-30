-- Deploy egi_catalogue:004_sources
-- requires: 002_access
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
CREATE SCHEMA sources AUTHORIZATION egi_core_owner;
SET LOCAL ROLE egi_core_owner;

COMMENT ON SCHEMA sources IS 'Private acquisition receipts, retained content, use and recovery fences.';

CREATE TABLE sources.registry (
    source_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    request_key uuid NOT NULL,
    created_by uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    name text NOT NULL CHECK (access.has_text(name) AND length(name)<=200),
    source_kind text NOT NULL CHECK (access.has_text(source_kind) AND length(source_kind)<=80),
    publisher text CHECK (length(publisher)<=500),
    homepage text CHECK (length(homepage)<=2048),
    license text CHECK (length(license)<=2000),
    attribution text CHECK (length(attribution)<=4000),
    UNIQUE (created_by,request_key)
);
ALTER TABLE access.source_admissions ADD CONSTRAINT admitted_origin
    FOREIGN KEY (source_id) REFERENCES sources.registry;
ALTER TABLE access.automation_policies ADD CONSTRAINT automated_origin
    FOREIGN KEY (source_id) REFERENCES sources.registry;

CREATE TABLE sources.resources (
    resource_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    source_id uuid NOT NULL REFERENCES sources.registry,
    resource_key text NOT NULL CHECK (access.has_text(resource_key)),
    UNIQUE (source_id,resource_key),
    UNIQUE (source_id,resource_id)
);
-- The sharing boundary is the registered source. Permission to another
-- source is never implied by supplying a matching digest.
CREATE TABLE sources.contents (
    content_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    source_id uuid NOT NULL REFERENCES sources.registry,
    sha256 text NOT NULL CHECK (sha256 ~ '^[0-9a-f]{64}$'),
    byte_length bigint NOT NULL CHECK (byte_length>=0),
    UNIQUE (source_id,sha256),
    UNIQUE (source_id,content_id)
);
CREATE TABLE sources.storage_locations (
    location_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    content_id uuid NOT NULL REFERENCES sources.contents,
    region text NOT NULL,
    bucket text NOT NULL,
    object_key text NOT NULL,
    recovered boolean NOT NULL DEFAULT false,
    verified_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (region,bucket,object_key)
);
CREATE INDEX storage_by_content ON sources.storage_locations(content_id,recovered DESC,verified_at DESC);

CREATE TABLE sources.intents (
    operation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    source_id uuid NOT NULL REFERENCES sources.registry,
    actor_id uuid NOT NULL REFERENCES access.actors,
    request_key uuid NOT NULL,
    operation text NOT NULL CHECK (operation IN ('original','extraction')),
    body jsonb NOT NULL,
    status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','running','complete','failed')),
    origin_xid xid8 NOT NULL DEFAULT pg_current_xact_id(),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    descriptor jsonb,
    receipt jsonb,
    failure text CHECK (failure IN ('storage','integrity','authorization','parsing')),
    UNIQUE (actor_id,source_id,request_key),
    CHECK ((status='complete')=(descriptor IS NOT NULL) AND (status='complete')=(receipt IS NOT NULL)),
    CHECK ((status='failed')=(failure IS NOT NULL))
);
CREATE TABLE sources.acquisitions (
    acquisition_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    source_id uuid NOT NULL,
    resource_id uuid NOT NULL,
    operation_id uuid UNIQUE NOT NULL REFERENCES sources.intents,
    content_id uuid NOT NULL,
    media_type text NOT NULL CHECK (access.has_text(media_type)),
    acquired_at timestamptz,
    provenance jsonb NOT NULL,
    edition jsonb,
    received_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    FOREIGN KEY (source_id,content_id) REFERENCES sources.contents(source_id,content_id),
    FOREIGN KEY (source_id,resource_id) REFERENCES sources.resources(source_id,resource_id),
    UNIQUE (source_id,acquisition_id)
);
CREATE INDEX acquisitions_of_content ON sources.acquisitions(content_id);
CREATE TABLE sources.extractions (
    extraction_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    source_id uuid NOT NULL,
    acquisition_id uuid NOT NULL,
    operation_id uuid UNIQUE NOT NULL REFERENCES sources.intents,
    content_id uuid NOT NULL,
    media_type text NOT NULL CHECK (access.has_text(media_type)),
    method text NOT NULL CHECK (access.has_text(method)),
    version text NOT NULL CHECK (access.has_text(version)),
    configuration jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    FOREIGN KEY (source_id,acquisition_id) REFERENCES sources.acquisitions(source_id,acquisition_id),
    FOREIGN KEY (source_id,content_id) REFERENCES sources.contents(source_id,content_id),
    UNIQUE (acquisition_id,extraction_id)
);
CREATE INDEX extractions_of_content ON sources.extractions(content_id);
CREATE TABLE sources.cm_aliases (
    archive text NOT NULL CHECK (access.has_text(archive)),
    source_key text NOT NULL CHECK (access.has_text(source_key)),
    acquisition_id uuid NOT NULL REFERENCES sources.acquisitions,
    extraction_id uuid,
    PRIMARY KEY (archive,source_key),
    FOREIGN KEY (acquisition_id,extraction_id) REFERENCES sources.extractions(acquisition_id,extraction_id)
);
CREATE TABLE sources.uses (
    use_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    acquisition_id uuid NOT NULL REFERENCES sources.acquisitions,
    kind text NOT NULL CHECK (kind IN ('citation','decision','conflict','derivation','publication',
        'operation','hold','membership')),
    reference text NOT NULL CHECK (access.has_text(reference)),
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    released_at timestamptz,
    released_by uuid REFERENCES access.actors,
    CHECK ((released_by IS NULL)=(released_at IS NULL))
);
CREATE UNIQUE INDEX one_active_use ON sources.uses(acquisition_id,kind,reference) WHERE released_at IS NULL;
CREATE TABLE sources.suppressions (
    acquisition_id uuid PRIMARY KEY REFERENCES sources.acquisitions,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK (access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TABLE sources.backup_sets (
    backup_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    created_by uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    expires_at timestamptz NOT NULL,
    origin_xid xid8 NOT NULL DEFAULT pg_current_xact_id(),
    manifest jsonb,
    secondary_receipt text CHECK (secondary_receipt IS NULL OR access.has_text(secondary_receipt)),
    completed_at timestamptz,
    CHECK (expires_at>created_at),
    CHECK ((completed_at IS NULL)=(secondary_receipt IS NULL)),
    CHECK (completed_at IS NULL OR manifest IS NOT NULL)
);
CREATE TABLE sources.backup_contents (
    backup_id uuid NOT NULL REFERENCES sources.backup_sets,
    content_id uuid NOT NULL REFERENCES sources.contents,
    PRIMARY KEY (backup_id,content_id)
);
CREATE INDEX backup_dependencies ON sources.backup_contents(content_id,backup_id);
CREATE TABLE sources.registry_fences (
    nonce uuid PRIMARY KEY,
    actor_id uuid NOT NULL REFERENCES access.actors,
    origin_xid xid8 UNIQUE NOT NULL DEFAULT pg_current_xact_id(),
    requested_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    acknowledged_at timestamptz,
    digest text,
    CHECK ((acknowledged_at IS NULL)=(digest IS NULL))
);
CREATE TABLE sources.registry_events (
    event_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nonce uuid NOT NULL REFERENCES sources.registry_fences,
    action text NOT NULL,
    details jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE INDEX registry_by_fence ON sources.registry_events(nonce);
ALTER TABLE access.restore_gate ADD CONSTRAINT restored_set FOREIGN KEY (backup_id) REFERENCES sources.backup_sets;

CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON sources.registry FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON sources.acquisitions FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON sources.extractions FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON sources.cm_aliases FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON sources.suppressions FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON sources.registry_events FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON access.source_admissions FOR EACH ROW EXECUTE FUNCTION access.immutable();

CREATE FUNCTION api.source_register(p_request uuid,p_metadata jsonb) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(true); origin uuid; existing sources.registry;
BEGIN
    PERFORM access.check_input(p_request IS NOT NULL AND access.shape(p_metadata,
        ARRAY['name','source_kind'],ARRAY['publisher','homepage','license','attribution'])
        AND NOT EXISTS(SELECT FROM jsonb_each(p_metadata) WHERE jsonb_typeof(value) NOT IN ('string','null'))
        AND access.has_text(p_metadata->>'name') AND access.has_text(p_metadata->>'source_kind'),'invalid_source');
    PERFORM pg_advisory_xact_lock(hashtextextended(who::text||p_request::text,704));
    SELECT * INTO existing FROM sources.registry WHERE created_by=who AND request_key=p_request;
    IF FOUND THEN
        PERFORM access.check_version((existing.name,existing.source_kind,existing.publisher,existing.homepage,
            existing.license,existing.attribution) IS NOT DISTINCT FROM
            (p_metadata->>'name',p_metadata->>'source_kind',p_metadata->>'publisher',p_metadata->>'homepage',
             p_metadata->>'license',p_metadata->>'attribution'));
        PERFORM access.need('source',existing.source_id,'read');
        RETURN existing.source_id;
    END IF;
    INSERT INTO sources.registry(request_key,created_by,name,source_kind,publisher,homepage,license,attribution)
    VALUES(p_request,who,p_metadata->>'name',p_metadata->>'source_kind',p_metadata->>'publisher',
        p_metadata->>'homepage',p_metadata->>'license',p_metadata->>'attribution') RETURNING source_id INTO origin;
    PERFORM access.open_scope('source',origin,who,ARRAY['read','edit','evidence','manage','backup']);
    RETURN origin;
END $$;

CREATE FUNCTION api.source_admit(p_source uuid,p_reason text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=(access.require_admin()).actor_id;
BEGIN
    PERFORM access.check_input(access.has_text(p_reason) AND length(p_reason)<=2000
        AND EXISTS(SELECT FROM sources.registry WHERE source_id=p_source),'invalid_admission');
    INSERT INTO access.source_admissions(source_id,approved,actor_id,reason)
    VALUES(p_source,true,who,p_reason) ON CONFLICT DO NOTHING;
    RETURN (SELECT to_jsonb(d) FROM access.source_admissions d WHERE d.source_id=p_source);
END $$;

CREATE FUNCTION api.source_list() RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor();
BEGIN
    RETURN QUERY SELECT (to_jsonb(r)-'request_key')||jsonb_build_object('admission',to_jsonb(d))
        FROM sources.registry r LEFT JOIN access.source_admissions d USING(source_id)
        WHERE access.allowed(who,'source',r.source_id,'read')
           OR EXISTS(SELECT FROM access.accounts WHERE actor_id=who AND role='admin' AND state='active')
        ORDER BY r.name,r.source_id;
END $$;

CREATE FUNCTION sources.available(acquisition uuid) RETURNS boolean
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT EXISTS(SELECT FROM sources.acquisitions a WHERE a.acquisition_id=acquisition
        AND NOT EXISTS (SELECT FROM sources.suppressions s WHERE s.acquisition_id=acquisition))
$$;

CREATE FUNCTION sources.assert_evidence(origin uuid,acquisition uuid,writing boolean) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.need('source',origin,'evidence',writing);
BEGIN
    IF writing THEN
        PERFORM FROM sources.acquisitions WHERE acquisition_id=acquisition AND source_id=origin FOR SHARE;
    END IF;
    PERFORM access.authorize(sources.available(acquisition) AND
        EXISTS(SELECT FROM sources.acquisitions WHERE source_id=origin AND acquisition_id=acquisition));
    RETURN who;
END $$;

CREATE FUNCTION api.evidence_begin(p_source uuid,p_request uuid,p_body jsonb) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.need('source',p_source,'edit'); prior sources.intents;
    operation_key uuid; op text:=p_body->>'operation'; edition jsonb:=p_body->'edition';
BEGIN
    PERFORM access.need('source',p_source,'evidence');
    PERFORM access.check_input(p_request IS NOT NULL AND op IN ('original','extraction'),'invalid_operation');
    IF op='original' THEN
        PERFORM access.check_input(access.shape(p_body,ARRAY['operation','resource','sha256','byte_length',
            'media_type','acquired_at','provenance'],ARRAY['edition'])
            AND jsonb_typeof(p_body->'resource')='string' AND access.has_text(p_body->>'resource')
            AND jsonb_typeof(p_body->'sha256')='string' AND p_body->>'sha256' ~ '^[0-9a-f]{64}$'
            AND jsonb_typeof(p_body->'byte_length')='number' AND p_body->>'byte_length' ~ '^[0-9]+$'
            AND jsonb_typeof(p_body->'media_type')='string' AND access.has_text(p_body->>'media_type')
            AND jsonb_typeof(p_body->'provenance')='object'
            AND (p_body->'acquired_at'='null' OR (jsonb_typeof(p_body->'acquired_at')='string'
                AND isfinite((p_body->>'acquired_at')::timestamptz)
                AND p_body->>'acquired_at' ~ '(Z|[+-][0-9][0-9]:[0-9][0-9])$')),'invalid_capture');
        IF edition IS NOT NULL THEN
            PERFORM access.check_input(access.shape(edition,ARRAY['delivery','member','format','encoding'])
                AND edition->>'format' IN ('csv','json') AND edition->>'encoding' IN ('UTF8','LATIN1')
                AND access.has_text(edition->>'member') AND (edition->>'delivery')::uuid IS NOT NULL,
                'invalid_edition');
        END IF;
    ELSE
        PERFORM access.check_input(access.shape(p_body,ARRAY['operation','acquisition_id','method','version','configuration'])
            AND jsonb_typeof(p_body->'configuration')='object' AND access.has_text(p_body->>'method')
            AND access.has_text(p_body->>'version'),'invalid_extraction');
        PERFORM sources.assert_evidence(p_source,(p_body->>'acquisition_id')::uuid,true);
    END IF;
    PERFORM pg_advisory_xact_lock(hashtextextended(p_source::text||who::text||p_request::text,704));
    SELECT * INTO prior FROM sources.intents WHERE source_id=p_source AND actor_id=who AND request_key=p_request;
    IF FOUND THEN
        PERFORM access.check_version(prior.body=p_body);
        IF prior.receipt IS NOT NULL THEN
            PERFORM sources.assert_evidence(p_source,(prior.receipt->>'acquisition_id')::uuid,true);
        END IF;
        RETURN prior.operation_id;
    END IF;
    INSERT INTO sources.intents(source_id,actor_id,request_key,operation,body)
        VALUES(p_source,who,p_request,op,p_body) RETURNING operation_id INTO operation_key;
    RETURN operation_key;
END $$;

CREATE FUNCTION sources.own_intent(op uuid,writing boolean) RETURNS sources.intents
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE intent sources.intents;
BEGIN
    SELECT * INTO intent FROM sources.intents WHERE operation_id=op;
    PERFORM access.authorize(FOUND);
    PERFORM access.authorize(intent.actor_id=access.need('source',intent.source_id,'edit',writing));
    PERFORM access.need('source',intent.source_id,'evidence',writing);
    IF writing THEN
        SELECT * INTO intent FROM sources.intents WHERE operation_id=op FOR UPDATE;
        PERFORM access.check_input(intent.origin_xid<>pg_current_xact_id(),'commit_intent_first');
    END IF;
    IF intent.operation='extraction' OR intent.receipt IS NOT NULL THEN
        PERFORM sources.assert_evidence(intent.source_id,
            coalesce(intent.body->>'acquisition_id',intent.receipt->>'acquisition_id')::uuid,writing);
    END IF;
    RETURN intent;
END $$;

CREATE FUNCTION api.evidence_status(p_operation uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE intent sources.intents:=sources.own_intent(p_operation,false);
BEGIN
    RETURN jsonb_build_object('operation_id',p_operation,'status',intent.status,'receipt',intent.receipt,
        'failure',intent.failure,'body',intent.body);
END $$;

CREATE FUNCTION api.evidence_step(p_operation uuid,p_state text,p_code text DEFAULT NULL) RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE intent sources.intents:=sources.own_intent(p_operation,true);
BEGIN
    PERFORM access.check_input((p_state='running' AND intent.operation='extraction' AND p_code IS NULL)
        OR (p_state='failed' AND p_code IN ('storage','integrity','authorization','parsing')),'invalid_transition');
    IF intent.status=p_state AND p_code IS NOT DISTINCT FROM intent.failure THEN RETURN p_state; END IF;
    PERFORM access.check_version(intent.status IN ('pending','running'));
    UPDATE sources.intents SET status=p_state,failure=p_code WHERE operation_id=p_operation;
    RETURN p_state;
END $$;

CREATE FUNCTION sources.validate_descriptor(descriptor jsonb) RETURNS void
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.check_input(access.shape(descriptor,ARRAY['region','bucket','key','sha256','size','media_type'])
        AND NOT EXISTS(SELECT FROM jsonb_each(descriptor-'size') WHERE jsonb_typeof(value)<>'string')
        AND descriptor->>'region' ~ '^[A-Za-z0-9._-]{1,100}$'
        AND descriptor->>'bucket' ~ '^[A-Za-z0-9._-]{1,255}$'
        AND descriptor->>'key' ~ '^[A-Za-z0-9_-][A-Za-z0-9._/-]*$' AND length(descriptor->>'key')<=1024
        AND descriptor->>'key' !~ '(^|/)\.\.?(/|$)|//'
        AND descriptor->>'sha256' ~ '^[0-9a-f]{64}$'
        AND jsonb_typeof(descriptor->'size')='number' AND descriptor->>'size' ~ '^[0-9]+$'
        AND access.has_text(descriptor->>'media_type'),'invalid_descriptor');
END $$;

CREATE FUNCTION sources.add_location(content uuid,descriptor jsonb,restored boolean) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM sources.validate_descriptor(descriptor);
    IF NOT EXISTS(SELECT FROM sources.contents WHERE content_id=content
        AND sha256=descriptor->>'sha256' AND byte_length=(descriptor->>'size')::bigint) THEN
        RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='content_mismatch';
    END IF;
    INSERT INTO sources.storage_locations(content_id,region,bucket,object_key,recovered)
        VALUES(content,descriptor->>'region',descriptor->>'bucket',descriptor->>'key',restored)
        ON CONFLICT DO NOTHING;
    IF NOT EXISTS(SELECT FROM sources.storage_locations WHERE region=descriptor->>'region'
        AND bucket=descriptor->>'bucket' AND object_key=descriptor->>'key'
        AND content_id=content AND recovered=restored) THEN
        RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='location_conflict';
    END IF;
END $$;

CREATE FUNCTION api.evidence_finish(p_operation uuid,p_descriptor jsonb) RETURNS jsonb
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
    PERFORM pg_advisory_xact_lock_shared(704,1);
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

CREATE FUNCTION sources.describe_object(acquisition uuid,extraction uuid) RETURNS jsonb
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE a sources.acquisitions; e sources.extractions; result jsonb;
BEGIN
    PERFORM access.authorize(sources.available(acquisition));
    SELECT * INTO a FROM sources.acquisitions WHERE acquisition_id=acquisition;
    IF extraction IS NOT NULL THEN
        SELECT * INTO e FROM sources.extractions WHERE extraction_id=extraction AND acquisition_id=acquisition;
        PERFORM access.authorize(FOUND);
    END IF;
    SELECT jsonb_build_object('region',s.region,'bucket',s.bucket,'key',s.object_key,'sha256',c.sha256,
        'size',c.byte_length,'media_type',coalesce(e.media_type,a.media_type),'source_id',a.source_id,
        'acquisition_id',acquisition,'extraction_id',extraction,'provenance',a.provenance,
        'acquired_at',a.acquired_at,'edition',a.edition,'recipe',CASE WHEN extraction IS NOT NULL THEN
        jsonb_build_object('method',e.method,'version',e.version,'configuration',e.configuration) END)
        INTO result FROM sources.contents c JOIN sources.storage_locations s USING(content_id)
        WHERE c.content_id=coalesce(e.content_id,a.content_id)
        ORDER BY s.recovered DESC,s.verified_at DESC,s.location_id LIMIT 1;
    IF result IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='content_unavailable'; END IF;
    RETURN result;
END $$;

CREATE FUNCTION api.evidence_read(p_source uuid,p_acquisition uuid,p_extraction uuid DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM sources.assert_evidence(p_source,p_acquisition,false);
    RETURN sources.describe_object(p_acquisition,p_extraction);
END $$;

CREATE FUNCTION api.evidence_alias(p_source uuid,p_archive text,p_key text,
    p_acquisition uuid DEFAULT NULL,p_extraction uuid DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE pinned sources.cm_aliases;
BEGIN
    PERFORM access.need('source',p_source,'evidence',p_acquisition IS NOT NULL);
    IF p_acquisition IS NOT NULL THEN
        PERFORM access.need('source',p_source,'manage');
        PERFORM sources.assert_evidence(p_source,p_acquisition,true);
        INSERT INTO sources.cm_aliases VALUES(p_archive,p_key,p_acquisition,p_extraction) ON CONFLICT DO NOTHING;
    ELSE
        PERFORM access.check_input(p_extraction IS NULL,'invalid_alias');
    END IF;
    SELECT * INTO pinned FROM sources.cm_aliases WHERE archive=p_archive AND source_key=p_key;
    IF NOT FOUND THEN RETURN NULL; END IF;
    PERFORM sources.assert_evidence(p_source,pinned.acquisition_id,false);
    IF p_acquisition IS NOT NULL THEN
        PERFORM access.check_version((pinned.acquisition_id,pinned.extraction_id)
            IS NOT DISTINCT FROM (p_acquisition,p_extraction));
    END IF;
    RETURN to_jsonb(pinned);
END $$;

CREATE FUNCTION api.evidence_use(p_source uuid,p_acquisition uuid,p_kind text,p_ref text,
    p_release boolean DEFAULT false) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=sources.assert_evidence(p_source,p_acquisition,true);
BEGIN
    PERFORM access.need('source',p_source,'edit');
    PERFORM access.check_input(p_kind IN ('citation','decision','conflict','derivation','publication',
        'operation','hold') AND p_release IS NOT NULL AND access.has_text(p_ref),'invalid_use');
    PERFORM pg_advisory_xact_lock(hashtextextended(p_acquisition::text||p_kind||p_ref,704));
    IF p_release THEN
        PERFORM access.need('source',p_source,'manage');
        UPDATE sources.uses SET released_at=clock_timestamp(),released_by=who
        WHERE acquisition_id=p_acquisition AND kind=p_kind AND reference=p_ref AND released_at IS NULL;
    ELSE
        INSERT INTO sources.uses(acquisition_id,kind,reference,actor_id)
            VALUES(p_acquisition,p_kind,p_ref,who) ON CONFLICT DO NOTHING;
    END IF;
END $$;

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

CREATE FUNCTION api.evidence_suppress(p_source uuid,p_acquisition uuid,p_reason text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.need('source',p_source,'manage');
BEGIN
    PERFORM access.check_input(access.has_text(p_reason),'reason_required');
    PERFORM FROM sources.acquisitions WHERE acquisition_id=p_acquisition AND source_id=p_source FOR UPDATE;
    PERFORM access.authorize(FOUND);
    INSERT INTO sources.suppressions(acquisition_id,actor_id,reason)
        VALUES(p_acquisition,who,p_reason) ON CONFLICT DO NOTHING;
END $$;

-- Extended by operations after the catalogue contracts are installed.
CREATE FUNCTION sources.registry_policy() RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT '{"catalogues":{},"preparations":{}}'::jsonb
$$;

-- Snapshot is an allow-list, not a series of instructions to grant access.
-- Recovery may remove rights present in an older dump but never add them.
CREATE FUNCTION sources.registry_snapshot() RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT jsonb_build_object('format','egi-registry/3','policy',sources.registry_policy(),'high',
        (SELECT coalesce(max(event_id),0) FROM sources.registry_events),
        'grants',(SELECT coalesce(jsonb_agg(to_jsonb(g)-'granted_by'-'granted_at'
            ORDER BY kind,resource_id,actor_id,capability),'[]') FROM access.grants g),
        'enabled',(SELECT coalesce(jsonb_agg(actor_id ORDER BY actor_id),'[]') FROM access.actors WHERE enabled),
        'suppressed',(SELECT coalesce(jsonb_agg(acquisition_id ORDER BY acquisition_id),'[]')
            FROM sources.suppressions))
$$;

CREATE FUNCTION api.registry_export() RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
    PERFORM access.machine();
    PERFORM pg_advisory_xact_lock_shared(704,1);
    result:=sources.registry_snapshot();
    RETURN jsonb_build_object('registry',result,'digest',access.digest(result),
        'nonce',(SELECT f.nonce FROM sources.registry_fences f WHERE f.acknowledged_at IS NULL
        AND EXISTS(SELECT FROM sources.registry_events e WHERE e.nonce=f.nonce)));
END $$;

CREATE FUNCTION api.registry_ack(p_nonce uuid,p_digest text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.require_write();
    PERFORM access.machine();
    PERFORM pg_advisory_xact_lock(704,1);
    IF EXISTS(SELECT FROM sources.registry_fences WHERE nonce=p_nonce AND digest=p_digest) THEN RETURN; END IF;
    PERFORM access.check_version(p_digest=access.digest(sources.registry_snapshot()));
    UPDATE sources.registry_fences SET acknowledged_at=clock_timestamp(),digest=p_digest
        WHERE nonce=p_nonce AND acknowledged_at IS NULL AND origin_xid<>pg_current_xact_id();
    PERFORM access.check_input(FOUND,'unknown_fence');
END $$;

CREATE FUNCTION api.backup_begin(p_expires timestamptz) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.machine(); result uuid;
BEGIN
    PERFORM access.require_write();
    PERFORM access.check_input(p_expires>clock_timestamp() AND isfinite(p_expires),'invalid_expiry');
    PERFORM pg_advisory_xact_lock(704,1);
    INSERT INTO sources.backup_sets(created_by,expires_at)
        VALUES(who,p_expires) RETURNING backup_id INTO result;
    RETURN result;
END $$;

CREATE FUNCTION sources.content_manifest() RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce(jsonb_agg(jsonb_build_object('content_id',c.content_id,'sha256',c.sha256,'size',c.byte_length,
        'region',s.region,'bucket',s.bucket,'key',s.object_key) ORDER BY c.content_id),'[]'::jsonb)
    FROM sources.contents c JOIN LATERAL (
        SELECT * FROM sources.storage_locations l WHERE l.content_id=c.content_id
        ORDER BY l.recovered DESC,l.verified_at DESC,l.location_id LIMIT 1) s ON true
$$;

CREATE FUNCTION api.backup_manifest(p_backup uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.machine(); frozen sources.backup_sets;
BEGIN
    PERFORM access.check_input(current_setting('transaction_isolation')='repeatable read','snapshot_required');
    SELECT * INTO frozen FROM sources.backup_sets
        WHERE backup_id=p_backup AND created_by=who AND expires_at>clock_timestamp() FOR UPDATE;
    PERFORM access.authorize(FOUND);
    IF frozen.manifest IS NOT NULL THEN RETURN frozen.manifest; END IF;
    INSERT INTO sources.backup_contents SELECT p_backup,content_id FROM sources.contents;
    UPDATE sources.backup_sets SET manifest=jsonb_build_object('backup_id',p_backup,
        'contents',sources.content_manifest(),'policy',sources.registry_policy(),'registry_high',
        (SELECT coalesce(max(event_id),0) FROM sources.registry_events)) WHERE backup_id=p_backup
        RETURNING manifest INTO frozen.manifest;
    RETURN frozen.manifest;
END $$;

CREATE FUNCTION api.backup_finish(p_backup uuid,p_manifest jsonb,p_receipt text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.machine(); frozen sources.backup_sets;
BEGIN
    PERFORM access.require_write();
    SELECT * INTO frozen FROM sources.backup_sets
        WHERE backup_id=p_backup AND created_by=who AND expires_at>clock_timestamp() FOR UPDATE;
    PERFORM access.authorize(FOUND);
    PERFORM access.check_input(access.has_text(p_receipt),'secondary_receipt_required');
    PERFORM access.check_version(frozen.manifest=p_manifest AND frozen.origin_xid<>pg_current_xact_id()
        AND (frozen.secondary_receipt IS NULL OR frozen.secondary_receipt=p_receipt));
    UPDATE sources.backup_sets SET completed_at=clock_timestamp(),secondary_receipt=p_receipt
        WHERE backup_id=p_backup AND completed_at IS NULL;
END $$;

CREATE FUNCTION api.retention_plan() RETURNS TABLE(acquisition_id uuid,eligible boolean,holds text[])
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.machine();
    PERFORM pg_advisory_xact_lock_shared(704,1);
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

GRANT EXECUTE ON FUNCTION api.source_register,api.source_list TO egi_app_editor,egi_importer,egi_evidence_writer;
GRANT EXECUTE ON FUNCTION api.source_admit TO egi_app_editor;
GRANT EXECUTE ON FUNCTION api.evidence_begin,api.evidence_step,api.evidence_finish,api.evidence_alias,
    api.evidence_status,api.evidence_use TO egi_evidence_writer;
GRANT EXECUTE ON FUNCTION api.evidence_read TO egi_evidence_writer,egi_app_editor,egi_importer;
GRANT EXECUTE ON FUNCTION api.registry_begin TO egi_app_editor,egi_maintenance,egi_evidence_writer;
GRANT EXECUTE ON FUNCTION api.evidence_suppress TO egi_app_editor,egi_evidence_writer;
GRANT EXECUTE ON FUNCTION api.registry_export,api.registry_ack,api.backup_begin,
    api.backup_manifest,api.backup_finish TO egi_evidence_backup;
GRANT EXECUTE ON FUNCTION api.retention_plan TO egi_evidence_backup,egi_maintenance;

COMMENT ON FUNCTION api.source_register IS 'Register descriptive metadata once per actor and request key, without admitting it.';
COMMENT ON FUNCTION api.source_admit IS 'Record the first authorized publication admission for this origin.';
COMMENT ON FUNCTION api.source_list IS 'List visible sources and current admission decisions.';
COMMENT ON FUNCTION api.evidence_begin IS 'Reserve a retryable acquisition or extraction intent before I/O.';
COMMENT ON FUNCTION api.evidence_status IS 'Read the initiating actor’s intent, state, safe failure and receipt.';
COMMENT ON FUNCTION api.evidence_step IS 'Record extraction start or an authorized safe failure.';
COMMENT ON FUNCTION api.evidence_finish IS 'Verify a committed intent against an object descriptor and seal its receipt.';
COMMENT ON FUNCTION api.evidence_read IS 'Resolve authorized private storage for the original or an exact extraction.';
COMMENT ON FUNCTION api.evidence_alias IS 'Resolve a historical reference or pin it exactly once.';
COMMENT ON FUNCTION api.evidence_use IS 'Place or release an operational use or retention hold.';
COMMENT ON FUNCTION api.registry_begin IS 'Bind the secondary pending marker to this permission transaction.';
COMMENT ON FUNCTION api.evidence_suppress IS 'Block use of an acquisition without erasing any retained bytes.';
COMMENT ON FUNCTION api.registry_export IS 'Export the effective rights ceiling and suppressions for encrypted storage.';
COMMENT ON FUNCTION api.registry_ack IS 'Confirm publication of the exact registry digest to the secondary.';
COMMENT ON FUNCTION api.backup_begin IS 'Establish a protective fence for a bounded backup.';
COMMENT ON FUNCTION api.backup_manifest IS 'Pin all content in the repeatable-read dump snapshot.';
COMMENT ON FUNCTION api.backup_finish IS 'Record evidence of secondary backup against the frozen manifest.';
COMMENT ON FUNCTION api.retention_plan IS 'Inspect conservative 90-day eligibility and blockers without deleting bytes.';
COMMENT ON TABLE sources.registry IS 'Registered source metadata, separate from publication consent and private documents.';
COMMENT ON COLUMN sources.registry.source_id IS 'Registered origin of the material.';
COMMENT ON COLUMN sources.registry.request_key IS 'Caller-assigned retry identifier within the actor and target.';
COMMENT ON COLUMN sources.registry.created_by IS 'Creating actor. The first invitation is issued by the administrator before an actor exists.';
COMMENT ON COLUMN sources.registry.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN sources.registry.name IS 'Display name preserved as entered.';
COMMENT ON COLUMN sources.registry.source_kind IS 'Origin classification supplied at registration.';
COMMENT ON COLUMN sources.registry.publisher IS 'Named producer when known.';
COMMENT ON COLUMN sources.registry.homepage IS 'Optional informational URL. The database never fetches it.';
COMMENT ON COLUMN sources.registry.license IS 'Known usage terms. Null conveys no permission.';
COMMENT ON COLUMN sources.registry.attribution IS 'Requested source credit when supplied.';
COMMENT ON TABLE sources.resources IS 'One monitored upstream document or stream belonging to a source.';
COMMENT ON COLUMN sources.resources.resource_id IS 'Stable monitored resource identity.';
COMMENT ON COLUMN sources.resources.source_id IS 'Registered origin of the material.';
COMMENT ON COLUMN sources.resources.resource_key IS 'Stable upstream identifier within this source.';
COMMENT ON TABLE sources.contents IS 'Verified bytes identified by source and digest with a fixed size.';
COMMENT ON COLUMN sources.contents.content_id IS 'Identity of verified bytes inside a sharing domain.';
COMMENT ON COLUMN sources.contents.source_id IS 'Registered origin of the material.';
COMMENT ON COLUMN sources.contents.sha256 IS 'Lowercase hexadecimal SHA-256 of exact bytes.';
COMMENT ON COLUMN sources.contents.byte_length IS 'File size in bytes.';
COMMENT ON TABLE sources.storage_locations IS 'Private location of verified bytes, including independent recovery locations.';
COMMENT ON COLUMN sources.storage_locations.location_id IS 'Verified private object location identifier.';
COMMENT ON COLUMN sources.storage_locations.content_id IS 'Identity of verified bytes inside a sharing domain.';
COMMENT ON COLUMN sources.storage_locations.region IS 'Private storage region.';
COMMENT ON COLUMN sources.storage_locations.bucket IS 'Private storage bucket within its region.';
COMMENT ON COLUMN sources.storage_locations.object_key IS 'Relative object identifier. Never expose it as a download URL.';
COMMENT ON COLUMN sources.storage_locations.recovered IS 'True only for a separately verified recovery location.';
COMMENT ON COLUMN sources.storage_locations.verified_at IS 'Time the trusted writer reported a successful check.';
COMMENT ON TABLE sources.intents IS 'Durable original or extraction request with lifecycle and replay receipt.';
COMMENT ON COLUMN sources.intents.operation_id IS 'Durable request identity, committed before external work.';
COMMENT ON COLUMN sources.intents.source_id IS 'Registered origin of the material.';
COMMENT ON COLUMN sources.intents.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN sources.intents.request_key IS 'Caller-assigned retry identifier within the actor and target.';
COMMENT ON COLUMN sources.intents.operation IS 'Original capture or an extraction of an existing capture.';
COMMENT ON COLUMN sources.intents.body IS 'Original validated request for exact replay comparison.';
COMMENT ON COLUMN sources.intents.status IS 'Current lifecycle state.';
COMMENT ON COLUMN sources.intents.origin_xid IS 'Full PostgreSQL transaction identifier of the creating operation.';
COMMENT ON COLUMN sources.intents.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN sources.intents.descriptor IS 'Verified storage reference, only after completion.';
COMMENT ON COLUMN sources.intents.receipt IS 'Immutable result for an accepted request. Absent before completion.';
COMMENT ON COLUMN sources.intents.failure IS 'Safe failure category. No raw exception or bytes.';
COMMENT ON TABLE sources.acquisitions IS 'One observed copy of a resource. Equal bytes can have independent histories.';
COMMENT ON COLUMN sources.acquisitions.acquisition_id IS 'Exact observation of an original, independent of byte identity.';
COMMENT ON COLUMN sources.acquisitions.source_id IS 'Registered origin of the material.';
COMMENT ON COLUMN sources.acquisitions.resource_id IS 'Monitored resource observed in this acquisition.';
COMMENT ON COLUMN sources.acquisitions.operation_id IS 'Durable request identity, committed before external work.';
COMMENT ON COLUMN sources.acquisitions.content_id IS 'Identity of verified bytes inside a sharing domain.';
COMMENT ON COLUMN sources.acquisitions.media_type IS 'Media type of the bytes at this observation.';
COMMENT ON COLUMN sources.acquisitions.acquired_at IS 'Source observation instant. Null retains unknown timing.';
COMMENT ON COLUMN sources.acquisitions.provenance IS 'Original attestations from the trusted producer.';
COMMENT ON COLUMN sources.acquisitions.edition IS 'Optional delivery UUID, member key, file format and character encoding.';
COMMENT ON COLUMN sources.acquisitions.received_at IS 'Instant the database accepted the observation.';
COMMENT ON TABLE sources.extractions IS 'One derived document version produced from an exact acquisition.';
COMMENT ON COLUMN sources.extractions.extraction_id IS 'One immutable derived output. Omission selects the original where supported.';
COMMENT ON COLUMN sources.extractions.source_id IS 'Registered origin of the material.';
COMMENT ON COLUMN sources.extractions.acquisition_id IS 'Exact observation of an original, independent of byte identity.';
COMMENT ON COLUMN sources.extractions.operation_id IS 'Durable request identity, committed before external work.';
COMMENT ON COLUMN sources.extractions.content_id IS 'Identity of verified bytes inside a sharing domain.';
COMMENT ON COLUMN sources.extractions.media_type IS 'Media type of the bytes at this observation.';
COMMENT ON COLUMN sources.extractions.method IS 'Algorithm or extraction method name.';
COMMENT ON COLUMN sources.extractions.version IS 'Producer version of the extraction method.';
COMMENT ON COLUMN sources.extractions.configuration IS 'Frozen parameters for this operation.';
COMMENT ON COLUMN sources.extractions.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE sources.cm_aliases IS 'Immutable historical archive mapping to an acquisition and optional extraction.';
COMMENT ON COLUMN sources.cm_aliases.archive IS 'Legacy archive identifier.';
COMMENT ON COLUMN sources.cm_aliases.source_key IS 'Producer identity preserved as opaque text.';
COMMENT ON COLUMN sources.cm_aliases.acquisition_id IS 'Exact observation of an original, independent of byte identity.';
COMMENT ON COLUMN sources.cm_aliases.extraction_id IS 'One immutable derived output. Omission selects the original where supported.';
COMMENT ON TABLE sources.uses IS 'Retention claim by a consumer or operator, with explicit release.';
COMMENT ON COLUMN sources.uses.use_id IS 'Individual claim on a retained original.';
COMMENT ON COLUMN sources.uses.acquisition_id IS 'Exact observation of an original, independent of byte identity.';
COMMENT ON COLUMN sources.uses.kind IS 'Discriminator constrained to the supported kinds in this domain.';
COMMENT ON COLUMN sources.uses.reference IS 'Consumer reference or hold identifier.';
COMMENT ON COLUMN sources.uses.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN sources.uses.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN sources.uses.released_at IS 'Time a use ended. Null while active.';
COMMENT ON COLUMN sources.uses.released_by IS 'Actor ending this use. Null while active.';
COMMENT ON TABLE sources.suppressions IS 'Permanent denial of ordinary access to a specific acquisition.';
COMMENT ON COLUMN sources.suppressions.acquisition_id IS 'Exact observation of an original, independent of byte identity.';
COMMENT ON COLUMN sources.suppressions.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN sources.suppressions.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN sources.suppressions.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE sources.backup_sets IS 'Protective fence before export and verified secondary receipt after completion.';
COMMENT ON COLUMN sources.backup_sets.backup_id IS 'Private backup snapshot identifier.';
COMMENT ON COLUMN sources.backup_sets.created_by IS 'Creating actor. The first invitation is issued by the administrator before an actor exists.';
COMMENT ON COLUMN sources.backup_sets.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN sources.backup_sets.expires_at IS 'Absolute expiry, exclusive.';
COMMENT ON COLUMN sources.backup_sets.origin_xid IS 'Full PostgreSQL transaction identifier of the creating operation.';
COMMENT ON COLUMN sources.backup_sets.manifest IS 'Frozen membership of a backup. Null until the export transaction.';
COMMENT ON COLUMN sources.backup_sets.secondary_receipt IS 'Verified encrypted secondary copy reference. Null until complete.';
COMMENT ON COLUMN sources.backup_sets.completed_at IS 'Time work finished. Absent while incomplete.';
COMMENT ON TABLE sources.backup_contents IS 'Content membership frozen with the dump snapshot.';
COMMENT ON COLUMN sources.backup_contents.backup_id IS 'Private backup snapshot identifier.';
COMMENT ON COLUMN sources.backup_contents.content_id IS 'Identity of verified bytes inside a sharing domain.';
COMMENT ON TABLE sources.registry_fences IS 'One secondary-first permission transaction and acknowledgement.';
COMMENT ON COLUMN sources.registry_fences.nonce IS 'Unique coordination key also recorded on the secondary.';
COMMENT ON COLUMN sources.registry_fences.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN sources.registry_fences.origin_xid IS 'Full PostgreSQL transaction identifier of the creating operation.';
COMMENT ON COLUMN sources.registry_fences.requested_at IS 'Time the coordinator registered the pending secondary change.';
COMMENT ON COLUMN sources.registry_fences.acknowledged_at IS 'Time the coordinator verified secondary publication. Null while unconfirmed.';
COMMENT ON COLUMN sources.registry_fences.digest IS 'Confirmed secondary registry digest. Null until acknowledged.';
COMMENT ON TABLE sources.registry_events IS 'Irreversible history of revoked grants, disabled principals and suppressions.';
COMMENT ON COLUMN sources.registry_events.event_id IS 'Local sequence for ordering. Gaps are allowed.';
COMMENT ON COLUMN sources.registry_events.nonce IS 'Unique coordination key also recorded on the secondary.';
COMMENT ON COLUMN sources.registry_events.action IS 'Recorded operation on the subject.';
COMMENT ON COLUMN sources.registry_events.details IS 'Additional event facts. Never store credentials.';
COMMENT ON COLUMN sources.registry_events.created_at IS 'Time the row was recorded, as an absolute instant.';

COMMENT ON FUNCTION sources.add_location IS 'Verify the content identity and retain a storage descriptor, preserving physical recovery history.';
COMMENT ON FUNCTION sources.assert_evidence IS 'Require current source authority for the requested acquisition and operation.';
COMMENT ON FUNCTION sources.available IS 'Test whether a retained acquisition is present and unsuppressed.';
COMMENT ON FUNCTION sources.content_manifest IS 'List the frozen object identities, sizes and descriptors required for backup and restoration.';
COMMENT ON FUNCTION sources.describe_object IS 'Resolve a verified descriptor for the exact original or extraction.';
COMMENT ON FUNCTION sources.own_intent IS 'Require the appropriate actor and lifecycle for an existing storage request.';
COMMENT ON FUNCTION sources.record_revocation IS 'Require a registry marker for protected losses of authority and append the event.';
COMMENT ON FUNCTION sources.registry_policy IS 'Describe enabled catalogue policy versions and recoverable preparations for the independent registry.';
COMMENT ON FUNCTION sources.registry_snapshot IS 'Produce the allowlist and suppression ceiling at the current registry high-water mark.';
COMMENT ON FUNCTION sources.validate_descriptor IS 'Check the required fields, size, digest and safe object key of an external storage receipt.';

COMMIT;
