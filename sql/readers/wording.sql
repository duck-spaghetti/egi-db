CREATE FUNCTION catalogue.wording(ctx jsonb,rev uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce(jsonb_object_agg(u.field,i18n.resolve((ctx->>'catalogue_id')::uuid,u.content_id,
        ctx->>'language',CASE WHEN ctx->>'release_id' IS NULL THEN h.publication_id ELSE p.publication_id END)),'{}')
        FROM i18n.revision_content_links u
        LEFT JOIN catalogue.release_translations p ON p.release_id=(ctx->>'release_id')::uuid
            AND p.content_id=u.content_id AND p.language=ctx->>'language'
        LEFT JOIN i18n.translation_heads h ON ctx->>'release_id' IS NULL
            AND h.catalogue_id=(ctx->>'catalogue_id')::uuid AND h.content_id=u.content_id AND h.language=ctx->>'language'
        WHERE u.revision_id=rev
$$;

CREATE FUNCTION catalogue.label(ctx jsonb,rev uuid,original text) RETURNS text
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT CASE WHEN ctx->>'language' IS NULL THEN original ELSE
        coalesce(catalogue.wording(ctx,rev)#>>'{name,text}',original) END
$$;

CREATE FUNCTION catalogue.subject(ctx jsonb,id uuid) RETURNS uuid
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT CASE WHEN ctx->>'release_id' IS NULL THEN id ELSE coalesce((SELECT listing_id
        FROM catalogue.release_aliases WHERE release_id=(ctx->>'release_id')::uuid AND old_id=id),id) END
$$;

CREATE FUNCTION catalogue.position(ctx jsonb,lid uuid,bid uuid,bver uuid,loc uuid,addr uuid)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE cid uuid:=(ctx->>'catalogue_id')::uuid; selection uuid:=(ctx->>'release_id')::uuid;
    chosen uuid; ok boolean;
BEGIN
    IF access.hidden(cid,'address',addr) OR access.hidden(cid,'point',addr) THEN RETURN NULL; END IF;
    IF selection IS NOT NULL THEN
        SELECT review_id INTO chosen FROM catalogue.release_positions
            WHERE release_id=selection AND listing_id=lid AND binding_id=bid AND binding_version=bver AND address_id=addr;
    ELSE
        SELECT v.review_id,v.approved INTO chosen,ok FROM geo.position_jobs j
            JOIN geo.observations o USING(job_id) JOIN geo.reviews v USING(observation_id)
            WHERE j.location_revision=loc AND j.address_id=addr AND
                ((ctx->>'mode'='working' AND j.domain='catalogue' AND j.resource_id=cid AND j.target_id=lid
                    AND j.binding_version=bver)
                OR (j.domain='preparation' AND (j.binding_version IS NULL OR j.binding_version=bver) AND
                    ((ctx->>'mode'='trial' AND j.resource_id=(ctx->>'preparation_id')::uuid AND
                        CASE WHEN ctx->>'version_id' IS NULL THEN EXISTS(SELECT FROM preparation.items i
                            WHERE i.item_id=j.target_id AND i.head=j.target_version)
                        ELSE EXISTS(SELECT FROM preparation.members m WHERE m.version_id=(ctx->>'version_id')::uuid
                            AND m.item_version=j.target_version) END)
                    OR (ctx->>'mode'='working' AND EXISTS(SELECT FROM catalogue.adoptions a
                        JOIN catalogue.adoption_members m USING(adoption_id) WHERE a.catalogue_id=cid
                        AND a.status='applied' AND m.item_version=j.target_version)))))
            ORDER BY (j.domain='catalogue') DESC,v.sequence DESC LIMIT 1;
        IF NOT ok THEN RETURN NULL; END IF;
    END IF;
    IF chosen IS NULL THEN RETURN NULL; END IF;
    RETURN (SELECT jsonb_build_object('longitude',public.ST_X(o.point),'latitude',public.ST_Y(o.point),
        'accuracy',o.accuracy,'attribution',o.attribution,'confidence',o.confidence)
        FROM geo.reviews v JOIN geo.observations o USING(observation_id)
        WHERE v.review_id=chosen AND v.approved AND o.point IS NOT NULL);
END $$;
