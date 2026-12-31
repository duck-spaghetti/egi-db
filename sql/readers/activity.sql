CREATE FUNCTION api.contributions(p_catalogue uuid,p_preparation uuid,p_release uuid,p_limit int DEFAULT 100,
    p_offset int DEFAULT 0) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'read',false);
BEGIN
    PERFORM catalogue.input_access(p_preparation,who,false);
    PERFORM access.authorize(EXISTS(SELECT FROM catalogue.releases WHERE catalogue_id=p_catalogue
        AND release_id=p_release));
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0,'invalid_page');
    RETURN QUERY SELECT jsonb_build_object('adoption_id',a.adoption_id,'version_id',a.version_id,'item_id',m.item_id,
        'item_version',m.item_version,'key',i.item_key,'kind',i.kind,'listing_id',selected.listing_id,
        'listing_version',selected.listing_version)
        FROM catalogue.release_inputs a0 JOIN catalogue.adoptions a USING(adoption_id)
        JOIN catalogue.adoption_members m USING(adoption_id) JOIN preparation.items i ON i.item_id=m.item_id
        LEFT JOIN LATERAL (SELECT e.listing_id,e.listing_version FROM catalogue.support s
            JOIN catalogue.release_entries e USING(listing_version) WHERE e.release_id=p_release
            AND s.item_version=m.item_version AND catalogue.visible(p_catalogue,e.listing_id)) selected ON true
        WHERE a0.release_id=p_release AND a0.preparation_id=p_preparation ORDER BY i.item_key COLLATE "C"
        LIMIT p_limit OFFSET p_offset;
END $$;

CREATE FUNCTION api.activity(p_since timestamptz,p_limit int DEFAULT 100,p_offset int DEFAULT 0)
RETURNS SETOF jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(false);
BEGIN
    PERFORM access.authorize(EXISTS(SELECT FROM access.accounts WHERE actor_id=who AND role='admin' AND state='active'));
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0 AND p_since IS NOT NULL,'invalid_page');
    RETURN QUERY WITH events AS (
        SELECT 'access' AS domain,event_id::text AS id,actor_id,action,created_at FROM access.events
        UNION ALL SELECT 'preparation',event_id::text,actor_id,action,created_at FROM preparation.history
        UNION ALL SELECT 'catalogue',event_id::text,actor_id,action,created_at FROM catalogue.events
        UNION ALL SELECT 'reports',decision_id::text,actor_id,action,created_at FROM catalogue.decisions
        UNION ALL SELECT 'registry',e.event_id::text,f.actor_id,e.action,e.created_at
            FROM sources.registry_events e JOIN sources.registry_fences f USING(nonce)
        UNION ALL SELECT 'ai',event_id::text,actor_id,action,created_at FROM ai.events
        UNION ALL SELECT 'position',review_id::text,actor_id,'review',created_at FROM geo.reviews
    )
    SELECT to_jsonb(e) FROM events e WHERE e.created_at>=p_since
        ORDER BY e.created_at DESC,e.domain,e.id LIMIT p_limit OFFSET p_offset;
END $$;
