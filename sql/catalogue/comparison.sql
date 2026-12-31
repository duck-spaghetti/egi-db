-- Compute the entire proposed set. Removed inputs remain visible to the
-- resolver until it has decided the future of their former listing.
CREATE FUNCTION catalogue.proposed(aid uuid)
RETURNS TABLE(item_id uuid,item_version uuid,preparation_id uuid,revision_id uuid,listing_id uuid,
    active boolean,changed boolean,autonomous boolean,old_revision uuid)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH candidate AS (
        SELECT * FROM catalogue.adoptions WHERE adoption_id=aid
    ), incoming AS (
        SELECT m.item_id,m.item_version,m.preparation_id,v.revision_id FROM candidate a
        JOIN catalogue.adoptions x ON x.catalogue_id=a.catalogue_id AND (x.adoption_id=a.adoption_id
            OR (x.status='applied' AND x.preparation_id<>a.preparation_id))
        JOIN catalogue.adoption_members m ON m.adoption_id=x.adoption_id
        JOIN preparation.item_versions v ON v.item_version=m.item_version
        JOIN cards.service_revisions r ON r.revision_id=v.revision_id
        LEFT JOIN catalogue.exclusions e ON e.catalogue_id=a.catalogue_id AND e.item_id=m.item_id
        WHERE e.item_id IS NULL
    ), existing AS (
        SELECT s.item_id,s.item_version,s.preparation_id,v.revision_id,l.listing_id,l.anchor IS NULL AS independent
        FROM candidate a JOIN catalogue.listings l ON l.catalogue_id=a.catalogue_id AND l.state='current'
        JOIN catalogue.support s ON s.listing_version=l.head
        JOIN preparation.item_versions v ON v.item_version=s.item_version
    )
    SELECT coalesce(i.item_id,e.item_id),coalesce(i.item_version,e.item_version),
        coalesce(i.preparation_id,e.preparation_id),coalesce(i.revision_id,e.revision_id),e.listing_id,
        i.item_id IS NOT NULL,i.item_version IS DISTINCT FROM e.item_version,coalesce(e.independent,false),
        e.revision_id FROM incoming i FULL JOIN existing e ON i.item_id=e.item_id
$$;

CREATE FUNCTION catalogue.pairable(items uuid[]) RETURNS uuid[]
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.check_input(cardinality(items)<=500,'narrow_ambiguous_selection');
    RETURN items;
END $$;

CREATE FUNCTION catalogue.compare(aid uuid,pairs jsonb) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE cid uuid; pair jsonb; n bigint;
BEGIN
    SELECT catalogue_id INTO cid FROM catalogue.adoptions WHERE adoption_id=aid;
    INSERT INTO catalogue.match_candidates(adoption_id,kind,left_item,left_version,listing_id,fingerprint,basis)
    SELECT aid,CASE WHEN NOT p.active THEN 'missing' WHEN p.autonomous THEN 'changed' ELSE 'disputed' END,
        p.item_id,p.item_version,p.listing_id,access.digest(jsonb_build_array(p.item_version,p.listing_id)),
        CASE WHEN NOT p.active THEN 'lost_support' WHEN p.autonomous THEN 'autonomous_revision' ELSE 'lost_site' END
    FROM catalogue.proposed(aid) p WHERE p.changed AND p.listing_id IS NOT NULL
        AND (NOT p.active OR p.autonomous OR EXISTS (
            SELECT binding_id FROM cards.service_at_location WHERE revision_id=p.old_revision
            EXCEPT SELECT binding_id FROM cards.service_at_location WHERE revision_id=p.revision_id));

    -- Compare incoming facts with all eligible source cards and with
    -- the current editorial description, even after its last support
    -- disappears. A listing is never fabricated as a preparation item.
    FOR pair IN SELECT * FROM cards.elements(pairs,1000) LOOP
        PERFORM access.check_input(jsonb_typeof(pair)='array' AND jsonb_array_length(pair)=2
            AND jsonb_typeof(pair->0)='string' AND jsonb_typeof(pair->1)='string'
            AND (pair->>0)::uuid<>(pair->>1)::uuid,'invalid_pair');
    END LOOP;
    WITH current_set AS MATERIALIZED (
        SELECT p.item_id AS id,p.item_version AS pin,p.revision_id,p.listing_id,p.changed,false AS editorial
            FROM catalogue.proposed(aid) p WHERE p.active
        UNION ALL
        SELECT l.listing_id,l.head,v.revision_id,l.listing_id,false,true FROM catalogue.listings l
            JOIN catalogue.listing_versions v ON v.listing_version=l.head
            WHERE l.catalogue_id=cid AND l.state='current' AND l.anchor IS NULL
    ), signals AS (
        SELECT p.id,p.changed,'name/'||geo.search_key(r.name) AS signal FROM current_set p
            JOIN cards.entity_revisions r USING(revision_id) WHERE geo.search_key(r.name)<>''
        UNION ALL
        SELECT p.id,p.changed,'contact/'||c.channel||'/'||
            CASE WHEN c.channel IN ('phone','sms','fax','whatsapp') THEN access.protection_phone_key(c.value)
                ELSE lower(trim(c.value)) END
            FROM current_set p JOIN cards.contact_entries c USING(revision_id)
            WHERE c.is_public AND c.channel IN ('phone','sms','fax','email','whatsapp')
    ), clusters AS (
        SELECT signal,catalogue.pairable(array_agg(DISTINCT id)) AS items FROM signals WHERE signal IS NOT NULL
        GROUP BY signal HAVING count(DISTINCT id)>1 AND bool_or(changed)
    ), hints AS (
        SELECT DISTINCT ON (left_item,right_item) left_item,right_item,relation
        FROM preparation.subject_links ORDER BY left_item,right_item,revision DESC
    ), specified AS (
        SELECT least((p->>0)::uuid,(p->>1)::uuid) AS x,greatest((p->>0)::uuid,(p->>1)::uuid) AS y
        FROM jsonb_array_elements(pairs) p
    ), matches AS (
        SELECT l AS x,r AS y,split_part(signal,'/',1) AS reason FROM clusters
            CROSS JOIN LATERAL unnest(items) l CROSS JOIN LATERAL unnest(items) r WHERE l<r
        UNION ALL
        SELECT left_item,right_item,'link' FROM hints WHERE relation='same'
        UNION ALL
        SELECT x,y,'explicit' FROM specified
    ), grouped AS (
        SELECT x,y,CASE WHEN bool_or(reason='explicit') THEN 'explicit' ELSE min(reason) END AS reason
        FROM matches GROUP BY x,y
    ), conflicts AS MATERIALIZED (
        SELECT x,y,a.pin AS left_pin,b.pin AS right_pin,
            a.listing_id AS left_listing,b.listing_id AS right_listing,
            a.editorial AS left_editorial,b.editorial AS right_editorial,reason
        FROM grouped JOIN current_set a ON a.id=x JOIN current_set b ON b.id=y
        WHERE (a.changed OR b.changed OR reason='explicit')
            AND NOT (a.editorial AND b.editorial)
            AND (a.listing_id IS NULL OR b.listing_id IS DISTINCT FROM a.listing_id)
    ), ordinary AS (
        SELECT * FROM conflicts WHERE NOT left_editorial AND NOT right_editorial
    ), identities AS (
        SELECT CASE WHEN left_editorial THEN y ELSE x END AS item,
            CASE WHEN left_editorial THEN right_pin ELSE left_pin END AS pin,
            CASE WHEN left_editorial THEN x ELSE y END AS lid,CASE WHEN left_editorial THEN left_pin ELSE right_pin END AS head,reason
        FROM conflicts WHERE left_editorial OR right_editorial
    ), cases AS (
        SELECT 'duplicate' AS kind,x,left_pin,y,right_pin,NULL::uuid AS lid,NULL::uuid AS head,
            access.digest(jsonb_build_array(left_pin,right_pin)) AS key,reason FROM ordinary
        UNION ALL
        SELECT 'identity',i.item,i.pin,NULL,NULL,i.lid,i.head,
            access.digest(jsonb_build_array('identity',i.pin,i.head)),i.reason FROM identities i
        -- An item pair with a supporter already puts this identity
        -- under review. Do not double the number of cases for that pair.
        WHERE i.reason='explicit' OR NOT EXISTS(SELECT FROM ordinary o
            WHERE (o.x=i.item AND o.right_listing=i.lid) OR (o.y=i.item AND o.left_listing=i.lid))
    ), opened AS (
        INSERT INTO catalogue.match_candidates(adoption_id,kind,left_item,left_version,right_item,right_version,
            listing_id,target_version,fingerprint,basis)
        SELECT aid,c.kind,c.x,c.left_pin,c.y,c.right_pin,c.lid,c.head,c.key,c.reason
        FROM cases c WHERE NOT EXISTS(
            SELECT FROM catalogue.match_candidates h JOIN catalogue.adoptions old USING(adoption_id)
            JOIN catalogue.resolution_decisions d USING(decision_id)
            WHERE old.catalogue_id=cid AND old.status IN ('applied','superseded')
                AND h.fingerprint=c.key AND d.action='distinct')
    )
    SELECT count(*) INTO n FROM specified s WHERE NOT EXISTS(
        SELECT FROM conflicts c WHERE c.x=s.x AND c.y=s.y);
    PERFORM access.check_input(n=0,'invalid_pair');
END $$;
