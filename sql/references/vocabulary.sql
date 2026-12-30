CREATE FUNCTION api.vocabulary_release(p_code text,p_version text,p_body jsonb,p_base uuid DEFAULT NULL)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.machine(); vocab uuid; edition uuid; axis uuid; axis_body jsonb;
    prior taxonomy.releases; parent taxonomy.releases; mapping jsonb; child record;
BEGIN
    PERFORM access.require_write();
    PERFORM access.check_input(access.has_text(p_code) AND access.has_text(p_version),'invalid_vocabulary');
    PERFORM pg_advisory_xact_lock(hashtextextended(p_code,705));
    INSERT INTO taxonomy.vocabularies(code) VALUES(p_code) ON CONFLICT DO NOTHING;
    SELECT vocabulary_id INTO vocab FROM taxonomy.vocabularies WHERE code=p_code;
    IF p_base IS NOT NULL THEN
        SELECT * INTO parent FROM taxonomy.releases WHERE release_id=p_base AND vocabulary_id=vocab;
        PERFORM access.check_input(FOUND,'unknown_parent');
        p_body:=coalesce(p_body,parent.body);
    END IF;
    SELECT * INTO prior FROM taxonomy.releases WHERE vocabulary_id=vocab AND version=p_version;
    IF FOUND THEN
        PERFORM access.check_version(prior.body=p_body AND prior.parent IS NOT DISTINCT FROM p_base);
        RETURN prior.release_id;
    END IF;
    PERFORM access.check_input(access.shape(p_body,ARRAY['name','axes'],ARRAY['original_language']) AND jsonb_typeof(p_body->'axes')='array'
        AND jsonb_array_length(p_body->'axes')>0,'missing_axes');
    PERFORM access.check_input(NOT p_body?'original_language' OR EXISTS(
        SELECT FROM i18n.languages WHERE code=p_body->>'original_language'),'unregistered_term_language');
    INSERT INTO taxonomy.releases(vocabulary_id,version,parent,name,body,actor_id)
        VALUES(vocab,p_version,p_base,p_body->>'name',p_body,who) RETURNING release_id INTO edition;
    FOR axis_body IN SELECT value FROM jsonb_array_elements(p_body->'axes') LOOP
        PERFORM access.check_input(access.shape(axis_body,ARRAY['code','label','terms'],ARRAY['mappings'])
            AND jsonb_typeof(axis_body->'terms')='array' AND jsonb_array_length(axis_body->'terms')>0
            AND NOT EXISTS(SELECT FROM jsonb_array_elements(axis_body->'terms') t WHERE NOT
                access.shape(t,ARRAY['code','label'],ARRAY['definition','from','until','broader'])
                OR (t?'broader' AND jsonb_typeof(t->'broader')<>'array')),'invalid_terms');
        INSERT INTO taxonomy.axes(vocabulary_id,code) VALUES(vocab,axis_body->>'code') ON CONFLICT DO NOTHING;
        SELECT axis_id INTO axis FROM taxonomy.axes WHERE vocabulary_id=vocab AND code=axis_body->>'code';
        INSERT INTO taxonomy.release_axes VALUES(edition,axis,axis_body->>'label');
        INSERT INTO taxonomy.terms(axis_id,code)
            SELECT axis,t->>'code' FROM jsonb_array_elements(axis_body->'terms') t ON CONFLICT DO NOTHING;
        INSERT INTO taxonomy.term_revisions(release_id,axis_id,term_id,label,label_content_id,definition,valid_from,valid_to)
            SELECT edition,axis,k.term_id,t->>'label',
                CASE WHEN p_body?'original_language' THEN
                    i18n.unit(k.term_id,'term_label',p_body->>'original_language',t->>'label') END,
                t->>'definition',(t->>'from')::date,(t->>'until')::date
            FROM jsonb_array_elements(axis_body->'terms') t
            JOIN taxonomy.terms k ON k.axis_id=axis AND k.code=t->>'code';
        FOR child IN
            SELECT t->>'code' AS code,ref.parent_code FROM jsonb_array_elements(axis_body->'terms') t
            CROSS JOIN LATERAL jsonb_array_elements_text(t->'broader') ref(parent_code)
        LOOP
            INSERT INTO taxonomy.broader_links
                SELECT edition,axis,c.term_id,p.term_id FROM taxonomy.terms c CROSS JOIN taxonomy.terms p
                WHERE c.axis_id=axis AND p.axis_id=axis AND c.code=child.code AND p.code=child.parent_code;
            PERFORM access.check_input(FOUND,'unknown_parent_term');
        END LOOP;
        PERFORM access.check_input(NOT EXISTS (
            WITH RECURSIVE ancestors(leaf,ancestor) AS (
                SELECT term_id,parent_id FROM taxonomy.broader_links WHERE release_id=edition AND axis_id=axis
                UNION
                SELECT a.leaf,b.parent_id FROM ancestors a JOIN taxonomy.broader_links b
                    ON b.term_id=a.ancestor WHERE b.release_id=edition AND b.axis_id=axis
            ) SELECT FROM ancestors WHERE leaf=ancestor),'cyclic_vocabulary');
        FOR mapping IN SELECT value FROM jsonb_array_elements(axis_body->'mappings') LOOP
            PERFORM access.check_input(access.shape(mapping,ARRAY['source_id','version','label','term']),
                'invalid_mapping');
            PERFORM access.need('source',(mapping->>'source_id')::uuid,'read');
            INSERT INTO taxonomy.source_mappings
                SELECT edition,axis,(mapping->>'source_id')::uuid,mapping->>'version',mapping->>'label',term_id
                FROM taxonomy.terms WHERE axis_id=axis AND code=mapping->>'term';
            PERFORM access.check_input(FOUND,'unknown_mapped_term');
        END LOOP;
    END LOOP;
    RETURN edition;
END $$;

CREATE FUNCTION api.vocabulary_axes(p_release uuid DEFAULT NULL)
RETURNS TABLE(release_id uuid,vocabulary text,version text,axis_id uuid,axis_code text,label text)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.actor();
    RETURN QUERY SELECT r.release_id,v.code,r.version,a.axis_id,a.code,l.label
        FROM taxonomy.releases r JOIN taxonomy.vocabularies v USING(vocabulary_id)
        JOIN taxonomy.release_axes l ON l.release_id=r.release_id JOIN taxonomy.axes a ON a.axis_id=l.axis_id
        WHERE p_release IS NULL OR p_release=r.release_id ORDER BY v.code,r.version,a.code;
END $$;

CREATE FUNCTION api.vocabulary_terms(p_release uuid,p_axis uuid,p_search text DEFAULT '',
    p_date date DEFAULT current_date,p_limit integer DEFAULT 50,p_offset integer DEFAULT 0)
RETURNS TABLE(term_id uuid,code text,label text,definition text,broader uuid[],valid_from date,valid_to date)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.actor();
    PERFORM access.check_input(p_limit BETWEEN 1 AND 100 AND p_offset BETWEEN 0 AND 100000
        AND length(p_search)<=500 AND p_date IS NOT NULL,'invalid_page');
    RETURN QUERY SELECT k.term_id,k.code,t.label,t.definition,
        ARRAY(SELECT b.parent_id FROM taxonomy.broader_links b
            WHERE (b.release_id,b.axis_id,b.term_id)=(t.release_id,t.axis_id,t.term_id) ORDER BY b.parent_id),
        t.valid_from,t.valid_to FROM taxonomy.term_revisions t JOIN taxonomy.terms k ON k.term_id=t.term_id
        WHERE t.release_id=p_release AND t.axis_id=p_axis AND daterange(t.valid_from,t.valid_to,'[)') @> p_date
        AND strpos(lower(t.label),lower(p_search))>0 ORDER BY t.label,k.code LIMIT p_limit OFFSET p_offset;
END $$;

CREATE FUNCTION api.vocabulary_mapping(p_release uuid,p_axis uuid,p_source uuid)
RETURNS TABLE(source_label text,mapping_version text,term_id uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.need('source',p_source,'read',false);
    RETURN QUERY SELECT m.source_label,m.mapping_version,m.term_id FROM taxonomy.source_mappings m
        WHERE m.release_id=p_release AND m.axis_id=p_axis AND m.source_id=p_source ORDER BY m.source_label;
END $$;
