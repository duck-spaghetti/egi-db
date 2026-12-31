CREATE FUNCTION catalogue.pick(ctx jsonb,wanted uuid,f jsonb,maxrows int,start_at int)
RETURNS TABLE(id uuid,pin uuid,rev uuid,check_id uuid,matches uuid[])
LANGUAGE plpgsql STABLE SET plan_cache_mode=force_custom_plan SET search_path=pg_catalog,pg_temp AS $$
DECLARE cid uuid:=(ctx->>'catalogue_id')::uuid; selection uuid:=(ctx->>'release_id')::uuid;
    pid uuid:=(ctx->>'preparation_id')::uuid; frozen uuid:=(ctx->>'version_id')::uuid;
    needle text:=lower(btrim(coalesce(f->>'search','')));
    pattern text:='%'||replace(replace(replace(needle,'!','!!'),'%','!%'),'_','!_')||'%'; one_id uuid:=catalogue.subject(ctx,wanted);
    hides boolean; sites boolean; skip_match boolean;
BEGIN
    PERFORM catalogue.filters(f);
    hides:=EXISTS(SELECT FROM catalogue.moderation_withdrawals WHERE catalogue_id=cid AND reinstated_at IS NULL)
        OR EXISTS(SELECT FROM access.visibility_policies WHERE catalogue_id=cid AND kind='listing');
    sites:=EXISTS(SELECT FROM access.visibility_policies WHERE catalogue_id=cid AND kind='location');
    skip_match:=NOT sites AND (f-'search')='{}' AND ctx->>'territory_id' IS NULL;
    IF selection IS NOT NULL THEN
        RETURN QUERY SELECT e.listing_id,e.listing_version,e.revision_id,e.verification_id,m.found
        FROM catalogue.release_entries e JOIN cards.service_revisions s USING(revision_id)
        CROSS JOIN LATERAL (SELECT CASE WHEN skip_match THEN '{}'::uuid[] ELSE
            catalogue.matching(ctx,e.listing_id,e.listing_version,e.revision_id,f) END AS found OFFSET 0) m
        WHERE e.release_id=selection AND (one_id IS NULL OR e.listing_id=one_id)
            AND (one_id IS NOT NULL OR s.operational_status<>'defunct')
            AND (needle='' OR e.sort_name LIKE pattern ESCAPE '!' OR (ctx->>'language' IS NOT NULL
                AND position(needle IN lower(catalogue.label(ctx,e.revision_id,'')))>0))
            AND (pid IS NULL OR EXISTS(SELECT FROM catalogue.support x
                WHERE x.listing_version=e.listing_version AND x.preparation_id=pid))
            AND (NOT hides OR catalogue.visible(cid,e.listing_id)) AND m.found IS NOT NULL
        ORDER BY e.sort_name,e.listing_id LIMIT maxrows OFFSET start_at;
    ELSIF ctx->>'mode'='working' THEN
        RETURN QUERY SELECT l.listing_id,l.head,v.revision_id,
            (SELECT x.verification_id FROM catalogue.verifications x
             WHERE x.listing_version=l.head ORDER BY x.sequence DESC LIMIT 1),m.found
        FROM catalogue.listings l JOIN catalogue.listing_versions v ON v.listing_version=l.head
        JOIN cards.entity_revisions e ON e.revision_id=v.revision_id
        CROSS JOIN LATERAL (SELECT CASE WHEN skip_match THEN '{}'::uuid[] ELSE
            catalogue.matching(ctx,l.listing_id,l.head,v.revision_id,f) END AS found OFFSET 0) m
        WHERE l.catalogue_id=cid AND l.state='current' AND (one_id IS NULL OR l.listing_id=one_id)
            AND (needle='' OR position(needle IN lower(catalogue.label(ctx,v.revision_id,e.name)))>0)
            AND (pid IS NULL OR EXISTS(SELECT FROM catalogue.support x
                WHERE x.listing_version=l.head AND x.preparation_id=pid))
            AND (NOT hides OR catalogue.visible(cid,l.listing_id)) AND m.found IS NOT NULL
        ORDER BY lower(e.name) COLLATE "C",l.listing_id LIMIT maxrows OFFSET start_at;
    ELSE
        RETURN QUERY SELECT i.item_id,v.item_version,v.revision_id,NULL::uuid,m.found
        FROM preparation.items i LEFT JOIN preparation.members b ON b.item_id=i.item_id AND b.version_id=frozen
        JOIN preparation.item_versions v ON v.item_version=CASE WHEN frozen IS NULL THEN i.head ELSE b.item_version END
        JOIN cards.entity_revisions e ON e.revision_id=v.revision_id
        CROSS JOIN LATERAL (SELECT CASE WHEN skip_match THEN '{}'::uuid[] ELSE
            catalogue.matching(ctx,i.item_id,v.item_version,v.revision_id,f) END AS found OFFSET 0) m
        WHERE i.preparation_id=pid AND i.kind='service' AND v.state='ready'
            AND (one_id IS NULL OR i.item_id=one_id)
            AND (needle='' OR position(needle IN lower(catalogue.label(ctx,v.revision_id,e.name)))>0)
            AND (NOT hides OR catalogue.trial_allowed(cid,i.item_id)) AND m.found IS NOT NULL
        ORDER BY lower(e.name) COLLATE "C",i.item_id LIMIT maxrows OFFSET start_at;
    END IF;
END $$;
