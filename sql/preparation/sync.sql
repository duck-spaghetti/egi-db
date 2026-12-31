CREATE FUNCTION preparation.sync_result(sync uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT to_jsonb(v)||jsonb_build_object('entries',coalesce(
        (SELECT jsonb_agg(to_jsonb(e)-'sync_version' ORDER BY e.item_key COLLATE "C")
        FROM preparation.sync_entries e WHERE e.sync_version=sync),'[]')) FROM preparation.sync_versions v
        WHERE v.sync_version=sync
$$;

CREATE FUNCTION api.sync_stage(p_preparation uuid,p_request uuid,p_batch jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); origin uuid;
    previewed jsonb; plan preparation.sync_plans; n bigint;
BEGIN
    PERFORM access.check_input(access.shape(p_batch,ARRAY['acquisition_id','run_id','complete','items'])
        AND jsonb_typeof(p_batch->'complete')='boolean' AND jsonb_typeof(p_batch->'items')='array'
        AND jsonb_array_length(p_batch->'items')<=50000 AND p_request IS NOT NULL,'invalid_sync_batch');
    PERFORM access.check_input(NOT EXISTS(SELECT FROM jsonb_array_elements(p_batch->'items') x
        WHERE NOT access.shape(x,ARRAY['key','kind','state','body'],ARRAY['decisions','shared_revision'])
        OR jsonb_typeof(x->'key')<>'string' OR NOT access.has_text(x->>'key')
        OR x->>'state'='trash') AND NOT EXISTS(SELECT FROM jsonb_array_elements(p_batch->'items') x
            GROUP BY x->>'key' HAVING count(*)>1),'invalid_sync_keys');
    origin:=preparation.require_acquisition(p_preparation,(p_batch->>'acquisition_id')::uuid,true);
    PERFORM access.authorize(EXISTS(SELECT FROM preparation.processing_runs r
        WHERE r.preparation_id=p_preparation AND r.run_id=(p_batch->>'run_id')::uuid));
    SELECT revision INTO n FROM preparation.preparations
        WHERE preparation_id=p_preparation AND intake_for IS NULL;
    PERFORM access.authorize(FOUND);
    SELECT * INTO plan FROM preparation.sync_plans s WHERE s.preparation_id=p_preparation
        AND s.actor_id=who AND s.request_key=p_request;
    IF FOUND THEN
        PERFORM access.check_version(plan.body=p_batch);
    ELSE
        WITH incoming AS (
            SELECT v->>'key' AS key,v FROM jsonb_array_elements(p_batch->'items') v
        ), working AS (
            SELECT i.item_key AS key,i.head,i.kind,i.manual,i.source_id,v.state,coalesce(v.draft,r.body) AS body
            FROM preparation.items i JOIN preparation.item_versions v ON v.item_version=i.head
            LEFT JOIN cards.entity_revisions r USING(revision_id) WHERE i.preparation_id=p_preparation
        )
        SELECT coalesce(jsonb_agg(jsonb_build_object('key',key,'expected',w.head,'action',
            CASE WHEN v IS NULL THEN 'missing'
                WHEN w.head IS NULL THEN 'add'
                WHEN w.manual OR w.source_id IS DISTINCT FROM origin OR w.kind IS DISTINCT FROM v->>'kind' THEN 'conflict'
                WHEN w.body=v->'body' AND w.state=v->>'state' AND NOT v?'decisions' THEN 'unchanged'
                ELSE 'change' END) ORDER BY key COLLATE "C"),'[]')
            INTO previewed FROM incoming FULL JOIN working w USING(key)
            WHERE v IS NOT NULL OR ((p_batch->>'complete')::boolean AND w.source_id=origin);
        INSERT INTO preparation.sync_plans(preparation_id,source_id,actor_id,request_key,revision,body,preview)
            VALUES(p_preparation,origin,who,p_request,n,p_batch,previewed) RETURNING * INTO plan;
    END IF;
    RETURN jsonb_build_object('token',plan.token,'entries',plan.preview,'revision',plan.revision,
        'expires_at',plan.expires_at);
END $$;

CREATE FUNCTION api.sync_confirm(p_preparation uuid,p_token uuid,p_keys text[] DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); plan preparation.sync_plans;
    edition preparation.sync_versions; picked text[]; delta record; state text; failure_code text; pin uuid;
    result jsonb; n bigint;
BEGIN
    SELECT * INTO plan FROM preparation.sync_plans
        WHERE token=p_token AND preparation_id=p_preparation AND actor_id=who;
    PERFORM access.authorize(FOUND);
    PERFORM preparation.require_acquisition(p_preparation,(plan.body->>'acquisition_id')::uuid,true);
    IF p_keys IS NOT NULL THEN
        picked:=ARRAY(SELECT DISTINCT k FROM unnest(p_keys) k ORDER BY k);
        PERFORM access.check_input(cardinality(picked)>0 AND array_position(picked,NULL) IS NULL
            AND NOT EXISTS(SELECT unnest(picked) EXCEPT SELECT x->>'key' FROM jsonb_array_elements(plan.preview) x),
            'invalid_selection');
    END IF;
    SELECT * INTO edition FROM preparation.sync_versions WHERE token=p_token;
    IF FOUND THEN
        PERFORM access.check_version(edition.selection IS NOT DISTINCT FROM picked);
        RETURN preparation.sync_result(edition.sync_version);
    END IF;
    SELECT revision INTO n FROM preparation.preparations WHERE preparation_id=p_preparation;
    PERFORM access.check_version(n=plan.revision AND plan.expires_at>clock_timestamp());
    INSERT INTO preparation.sync_versions(token,preparation_id,source_id,revision,actor_id,selection)
        VALUES(p_token,p_preparation,plan.source_id,n+1,who,picked) RETURNING * INTO edition;
    FOR delta IN
        SELECT x->>'key' AS key,x->>'action' AS action,x->'expected' AS expected,y AS payload
        FROM jsonb_array_elements(plan.preview) x LEFT JOIN jsonb_array_elements(plan.body->'items') y
        ON x->>'key'=y->>'key' ORDER BY x->>'key' COLLATE "C"
    LOOP
        state:=delta.action;
        failure_code:=NULL;
        pin:=(delta.expected#>>'{}')::uuid;
        IF picked IS NOT NULL AND NOT delta.key=ANY(picked) THEN
            state:='skipped';
        ELSIF state IN ('add','change') THEN
            BEGIN
                result:=preparation.write_item(p_preparation,who,
                    delta.payload||jsonb_build_object('expected',delta.expected),'source synchronization','sync',
                    plan.source_id);
                pin:=(result->>'item_version')::uuid;
                state:='applied';
            EXCEPTION WHEN data_exception OR integrity_constraint_violation THEN
                -- Only per-record input errors are recoverable. Permission,
                -- serialization and storage errors abort the entire command.
                state:='rejected';
                failure_code:=SQLSTATE;
            END;
        ELSIF state='conflict' THEN
            failure_code:='manual_or_foreign';
        ELSIF state='missing' THEN
            failure_code:='not_observed';
        END IF;
        INSERT INTO preparation.sync_entries VALUES(edition.sync_version,delta.key,pin,state,failure_code);
    END LOOP;
    PERFORM preparation.note(p_preparation,who,'sync','confirmed source version',
        jsonb_build_object('sync_version',edition.sync_version,'source_id',plan.source_id));
    RETURN preparation.sync_result(edition.sync_version);
END $$;

CREATE FUNCTION api.sync_history(p_preparation uuid,p_version uuid DEFAULT NULL,p_limit integer DEFAULT 50)
RETURNS SETOF jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM preparation.authorize(p_preparation,'read',false);
    PERFORM access.check_input(p_limit BETWEEN 1 AND 100,'invalid_page');
    RETURN QUERY SELECT preparation.sync_result(s.sync_version) FROM preparation.sync_versions s
        WHERE s.preparation_id=p_preparation AND (p_version IS NULL OR s.sync_version=p_version)
        ORDER BY s.revision DESC LIMIT p_limit;
END $$;
