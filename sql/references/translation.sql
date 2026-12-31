CREATE FUNCTION api.translation_propose(p_catalogue uuid,p_content uuid,p_language text,p_text text,
    p_origin text,p_model text,p_reason text,p_previous uuid DEFAULT NULL) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.need('catalogue',p_catalogue,'edit'); result uuid;
BEGIN
    PERFORM i18n.require_target(p_catalogue,p_content);
    PERFORM access.check_input(EXISTS(SELECT FROM i18n.content_units WHERE content_id=p_content
        AND language<>p_language),'same_language');
    IF p_origin='ai_verified' THEN
        PERFORM access.need('catalogue',p_catalogue,'verify');
        PERFORM access.check_input(EXISTS(SELECT FROM i18n.translations t
            WHERE t.translation_id=p_previous AND t.catalogue_id=p_catalogue AND t.content_id=p_content
                AND t.language=p_language AND t.origin IN ('ai','ai_verified') AND t.model=p_model),
            'verified_ai_requires_origin');
    ELSIF p_previous IS NOT NULL THEN
        PERFORM access.check_version(EXISTS(SELECT FROM i18n.translations t
            WHERE t.translation_id=p_previous AND t.catalogue_id=p_catalogue AND t.content_id=p_content
                AND t.language=p_language));
    END IF;
    INSERT INTO i18n.translations(catalogue_id,content_id,language,translated,origin,model,previous_id,actor_id,reason)
        VALUES(p_catalogue,p_content,p_language,p_text,p_origin,p_model,p_previous,who,p_reason)
        RETURNING translation_id INTO result;
    RETURN result;
END $$;

CREATE FUNCTION api.translation_review(p_catalogue uuid,p_translation uuid,p_approved boolean,p_reason text)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.need('catalogue',p_catalogue,'approve'); result uuid; unit uuid;
BEGIN
    SELECT content_id INTO unit FROM i18n.translations
        WHERE translation_id=p_translation AND catalogue_id=p_catalogue;
    PERFORM access.authorize(FOUND);
    PERFORM i18n.require_target(p_catalogue,unit);
    INSERT INTO i18n.translation_reviews(translation_id,approved,reason,actor_id)
        VALUES(p_translation,p_approved,p_reason,who) RETURNING review_id INTO result;
    RETURN result;
END $$;

CREATE FUNCTION api.translation_publish(p_catalogue uuid,p_translation uuid,p_review uuid,p_expected uuid)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.need('catalogue',p_catalogue,'publish'); result uuid; candidate i18n.translations; prior uuid;
BEGIN
    SELECT t.* INTO candidate FROM i18n.translations t JOIN i18n.translation_reviews r USING(translation_id)
        WHERE t.translation_id=p_translation AND t.catalogue_id=p_catalogue AND r.approved AND r.review_id=p_review;
    PERFORM access.authorize(FOUND);
    PERFORM i18n.require_target(p_catalogue,candidate.content_id);
    PERFORM pg_advisory_xact_lock(hashtextextended(p_catalogue::text||candidate.content_id::text||candidate.language,705));
    SELECT publication_id INTO prior FROM i18n.translation_heads WHERE catalogue_id=p_catalogue
        AND content_id=candidate.content_id AND language=candidate.language;
    PERFORM access.check_version(prior IS NOT DISTINCT FROM p_expected);
    INSERT INTO i18n.translation_publications(catalogue_id,content_id,language,translation_id,review_id,actor_id)
        VALUES(p_catalogue,candidate.content_id,candidate.language,p_translation,p_review,who)
        RETURNING publication_id INTO result;
    INSERT INTO i18n.translation_heads VALUES(p_catalogue,candidate.content_id,candidate.language,result)
        ON CONFLICT (catalogue_id,content_id,language) DO UPDATE SET publication_id=excluded.publication_id;
    RETURN result;
END $$;

CREATE FUNCTION i18n.resolve(scope uuid,unit uuid,requested text,pin uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT jsonb_build_object('text',coalesce(t.translated,u.original),'language',l.code,
        'direction',l.direction,'translation_class',coalesce(t.origin,'original'),
        'fallback',t.translated IS NULL AND requested IS NOT NULL AND requested<>u.language)
    FROM i18n.content_units u
    LEFT JOIN i18n.translation_publications p ON p.publication_id=pin AND p.catalogue_id=scope
        AND p.content_id=u.content_id AND p.language=requested
    LEFT JOIN i18n.translations t USING(translation_id)
    JOIN i18n.languages l ON l.code=coalesce(t.language,u.language)
    WHERE u.content_id=unit
$$;

CREATE FUNCTION api.translation_worklist(p_catalogue uuid,p_language text,p_limit integer DEFAULT 100,
    p_offset integer DEFAULT 0) RETURNS SETOF jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.need('catalogue',p_catalogue,'edit',false);
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0 AND
        EXISTS(SELECT FROM i18n.languages WHERE code=p_language),'invalid_translation_page');
    RETURN QUERY
        SELECT jsonb_build_object('content_id',u.content_id,'entity_id',u.entity_id,'term_id',u.term_id,'field',u.field,
            'original',u.original,'language',u.language,'target',p_language,'published',h.publication_id,
            'value',i18n.resolve(p_catalogue,u.content_id,p_language,h.publication_id),
            'status',CASE WHEN h.publication_id IS NOT NULL THEN 'complete'
                WHEN EXISTS(SELECT FROM i18n.content_units v JOIN i18n.translation_heads prev USING(content_id)
                    WHERE coalesce(v.entity_id,v.term_id)=coalesce(u.entity_id,u.term_id)
                    AND v.field=u.field AND prev.language=p_language
                    AND prev.catalogue_id=p_catalogue) THEN 'stale' ELSE 'open' END,
            'proposals',coalesce((SELECT jsonb_agg(to_jsonb(t)||jsonb_build_object('review',to_jsonb(r))
                ORDER BY t.created_at,t.translation_id) FROM i18n.translations t
                LEFT JOIN i18n.translation_reviews r USING(translation_id)
                WHERE t.catalogue_id=p_catalogue AND t.content_id=u.content_id AND t.language=p_language),'[]'))
        FROM i18n.content_units u LEFT JOIN i18n.translation_heads h ON h.catalogue_id=p_catalogue
            AND h.language=p_language AND h.content_id=u.content_id
        WHERE u.language<>p_language AND EXISTS(SELECT FROM i18n.translation_update_requests q
            WHERE q.catalogue_id=p_catalogue AND q.content_id=u.content_id)
        ORDER BY coalesce(u.entity_id,u.term_id),u.field,u.content_id LIMIT p_limit OFFSET p_offset;
END $$;
