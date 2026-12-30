CREATE FUNCTION api.release_history(p_catalogue uuid,p_limit int DEFAULT 50,p_offset int DEFAULT 0)
RETURNS SETOF jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM catalogue.authorize(p_catalogue,'read',false);
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0,'invalid_page');
    RETURN QUERY SELECT (to_jsonb(r)-'request_key'-'request_digest')||jsonb_build_object('approval',to_jsonb(x),
        'activation',to_jsonb(a),'listings',(SELECT count(*) FROM catalogue.release_entries e
            WHERE e.release_id=r.release_id))
        FROM catalogue.releases r LEFT JOIN catalogue.activations a USING(release_id)
        LEFT JOIN LATERAL (SELECT * FROM catalogue.release_approvals WHERE release_id=r.release_id
            ORDER BY sequence DESC LIMIT 1) x ON true
        WHERE r.catalogue_id=p_catalogue ORDER BY r.created_at DESC,r.release_id LIMIT p_limit OFFSET p_offset;
END $$;

CREATE FUNCTION api.release_compare(p_catalogue uuid,p_left uuid,p_right uuid,p_limit int DEFAULT 100,
    p_offset int DEFAULT 0) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM catalogue.authorize(p_catalogue,'read',false);
    PERFORM access.authorize(EXISTS(SELECT FROM catalogue.releases WHERE release_id=p_right
        AND catalogue_id=p_catalogue) AND (p_left IS NULL OR EXISTS(
            SELECT FROM catalogue.releases WHERE release_id=p_left AND catalogue_id=p_catalogue)));
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0,'invalid_page');
    RETURN QUERY WITH before AS (
        SELECT * FROM catalogue.release_entries WHERE release_id=p_left
    ), after AS (
        SELECT * FROM catalogue.release_entries WHERE release_id=p_right
    )
    SELECT jsonb_build_object('listing_id',listing_id,'before',b.listing_version,'after',a.listing_version,
        'status',CASE WHEN b.listing_id IS NULL THEN 'added' WHEN a.listing_id IS NULL THEN 'removed'
            WHEN (a.listing_version,a.verification_id) IS DISTINCT FROM (b.listing_version,b.verification_id)
            THEN 'changed' ELSE 'unchanged' END)
        FROM before b FULL JOIN after a USING(listing_id) ORDER BY listing_id LIMIT p_limit OFFSET p_offset;
END $$;
