CREATE FUNCTION api.preparation_read(p_preparation uuid,p_version uuid DEFAULT NULL,
    p_limit integer DEFAULT 100,p_offset integer DEFAULT 0) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'read',false); result jsonb; rows jsonb;
BEGIN
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0,'invalid_page');
    IF p_version IS NOT NULL THEN PERFORM preparation.check_pin(p_preparation,p_version); END IF;
    SELECT to_jsonb(p)-'request_key' INTO result FROM preparation.preparations p WHERE p.preparation_id=p_preparation;
    SELECT coalesce(jsonb_agg(x.val ORDER BY x.key COLLATE "C"),'[]') INTO rows FROM (
        SELECT i.item_key AS key,jsonb_build_object('item_id',i.item_id,'key',i.item_key,'kind',i.kind,
            'item_version',v.item_version,'revision_id',v.revision_id,'state',v.state,'actor_id',v.actor_id,
            'source_id',i.source_id,'body',coalesce(v.draft,r.body),'entity_id',r.entity_id) AS val
        FROM preparation.items i LEFT JOIN preparation.members m ON m.version_id=p_version AND m.item_id=i.item_id
        JOIN preparation.item_versions v ON v.item_version=CASE WHEN p_version IS NULL THEN i.head ELSE m.item_version END
        LEFT JOIN cards.entity_revisions r USING(revision_id) WHERE i.preparation_id=p_preparation
        ORDER BY i.item_key COLLATE "C" LIMIT p_limit OFFSET p_offset
    ) x;
    RETURN result||jsonb_build_object('selected_version',p_version,'items',rows,
        'offset',p_offset,'limit',p_limit,'current_revision',result->'revision');
END $$;

CREATE FUNCTION api.preparation_history(p_preparation uuid,p_item uuid DEFAULT NULL,p_limit integer DEFAULT 100,
    p_offset integer DEFAULT 0) RETURNS SETOF jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM preparation.authorize(p_preparation,'read',false);
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0,'invalid_page');
    IF p_item IS NULL THEN
        RETURN QUERY SELECT to_jsonb(h) FROM preparation.history h WHERE preparation_id=p_preparation
            ORDER BY revision DESC LIMIT p_limit OFFSET p_offset;
    ELSE
        RETURN QUERY SELECT (to_jsonb(v)-'draft')||jsonb_build_object('body',preparation.body(v.item_version),
            'origins',coalesce((SELECT jsonb_object_agg(d.field,jsonb_build_object('mode',d.mode,
                'basis',d.basis,'actor',d.actor_id,'present',d.present,'decision_id',d.decision_id))
                FROM cards.value_decisions d WHERE d.revision_id=v.revision_id),'{}'))
            FROM preparation.item_versions v WHERE v.preparation_id=p_preparation AND v.item_id=p_item
            ORDER BY v.created_at DESC,v.item_version LIMIT p_limit OFFSET p_offset;
    END IF;
END $$;

CREATE FUNCTION api.preparation_compare(p_preparation uuid,p_old uuid,p_new uuid)
RETURNS TABLE(item_id uuid,before_version uuid,after_version uuid,outcome text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM preparation.authorize(p_preparation,'read',false);
    IF p_old IS NOT NULL THEN PERFORM preparation.check_pin(p_preparation,p_old); END IF;
    PERFORM preparation.check_pin(p_preparation,p_new);
    RETURN QUERY
        SELECT coalesce(a.item_id,b.item_id),a.item_version,b.item_version,CASE
            WHEN b.item_version IS NULL THEN 'missing'
            WHEN v.state IN ('partial','held','suspended') THEN v.state
            WHEN a.item_version IS NULL THEN 'added'
            WHEN a.item_version=b.item_version THEN 'unchanged' ELSE 'changed' END
        FROM (SELECT * FROM preparation.members WHERE version_id=p_old) a
        FULL JOIN (SELECT * FROM preparation.members WHERE version_id=p_new) b ON a.item_id=b.item_id
        LEFT JOIN preparation.item_versions v ON v.item_version=b.item_version
        ORDER BY coalesce(a.item_id,b.item_id);
END $$;

CREATE FUNCTION api.preparation_inputs(p_preparation uuid,p_run uuid DEFAULT NULL,p_limit integer DEFAULT 100,
    p_offset integer DEFAULT 0) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'read',false); result jsonb;
BEGIN
    PERFORM access.need('preparation',p_preparation,'evidence',false);
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0,'invalid_page');
    IF p_run IS NULL THEN
        SELECT jsonb_build_object('observations',coalesce((SELECT jsonb_agg(to_jsonb(x)) FROM (
            SELECT a.acquisition_id,a.source_id,a.acquired_at,a.edition,a.media_type,a.content_id,
                ARRAY(SELECT e.extraction_id FROM sources.extractions e WHERE e.acquisition_id=a.acquisition_id
                    ORDER BY e.created_at,e.extraction_id) AS extractions
            FROM preparation.acquisition_links l JOIN sources.acquisitions a USING(acquisition_id)
            WHERE l.preparation_id=p_preparation AND access.allowed(who,'source',a.source_id,'evidence')
                AND sources.available(a.acquisition_id)
            ORDER BY l.created_at DESC,l.acquisition_id LIMIT p_limit OFFSET p_offset) x),'[]'),
            'runs',coalesce((SELECT jsonb_agg(to_jsonb(x)) FROM (
                SELECT p.*,v.rules,v.version,r.code FROM preparation.processing_runs p
                JOIN preparation.recipe_versions v USING(recipe_version) JOIN preparation.recipes r USING(recipe_id)
                WHERE p.preparation_id=p_preparation ORDER BY p.created_at DESC,p.run_id LIMIT p_limit OFFSET p_offset
            ) x),'[]')) INTO result;
    ELSE
        PERFORM access.authorize(EXISTS(SELECT FROM preparation.processing_runs
            WHERE run_id=p_run AND preparation_id=p_preparation));
        SELECT jsonb_build_object('run_id',p_run,'records',coalesce(jsonb_agg(x.entry),'[]')) INTO result FROM (
            SELECT jsonb_build_object('record',to_jsonb(v),'key',r.record_key,'locator',to_jsonb(l),
                'subject',to_jsonb(n),'interpretation',to_jsonb(i),'proposal',to_jsonb(p),
                'assertions',coalesce((SELECT jsonb_agg(to_jsonb(a) ORDER BY a.field)
                    FROM preparation.assertions a WHERE a.locator_id=l.locator_id),'[]')) AS entry
            FROM preparation.record_versions v JOIN preparation.records r USING(record_id)
            JOIN preparation.locators l USING(record_version)
            JOIN preparation.normalized_subjects n USING(record_version)
            LEFT JOIN preparation.interpretations i USING(subject_id)
            LEFT JOIN preparation.proposals p USING(interpretation_id)
            WHERE v.run_id=p_run AND access.allowed(who,'source',r.source_id,'evidence')
                AND sources.available(l.acquisition_id)
            ORDER BY v.ordinal,v.record_id LIMIT p_limit OFFSET p_offset
        ) x;
    END IF;
    RETURN result;
END $$;
