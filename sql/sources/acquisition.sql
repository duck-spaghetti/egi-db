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
