CREATE OR REPLACE FUNCTION api.sync_stage(p_preparation uuid,p_request uuid,p_batch jsonb) RETURNS jsonb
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
        -- A committed preview remains replayable across the upgrade.
        PERFORM access.check_input(NOT EXISTS(SELECT FROM jsonb_array_elements(p_batch->'items') x
            WHERE length(x->>'key')>500 OR NOT access.visible_text(x->>'key')),'invalid_sync_keys');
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
