CREATE OR REPLACE FUNCTION api.evidence_begin(p_source uuid,p_request uuid,p_body jsonb) RETURNS uuid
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
    -- Reject coercion of JSON objects, numbers and booleans to text on new
    -- requests. Exact retries above still recover their original operation.
    IF op='original' AND edition IS NOT NULL THEN
        PERFORM access.check_input(jsonb_typeof(edition->'delivery')='string'
            AND jsonb_typeof(edition->'member')='string' AND access.visible_text(edition->>'member'),
            'invalid_edition');
    ELSIF op='extraction' THEN
        PERFORM access.check_input(jsonb_typeof(p_body->'method')='string'
            AND jsonb_typeof(p_body->'version')='string' AND access.visible_text(p_body->>'method')
            AND access.visible_text(p_body->>'version'),'invalid_extraction');
    END IF;
    INSERT INTO sources.intents(source_id,actor_id,request_key,operation,body)
        VALUES(p_source,who,p_request,op,p_body) RETURNING operation_id INTO operation_key;
    RETURN operation_key;
END $$;
