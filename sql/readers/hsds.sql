-- Constrain a related identifier to its parent without overloading an
-- address or binding UUID reused by different feeds. UUID version 8.
CREATE FUNCTION hsds.related_id(owner_id uuid,local_id uuid) RETURNS uuid
LANGUAGE sql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp AS $$
    SELECT overlay(overlay(left(access.digest(jsonb_build_array(owner_id,local_id)),32)
        PLACING '8' FROM 13 FOR 1) PLACING '8' FROM 17 FOR 1)::uuid
$$;

-- Freeze the graph first, enforce current visibility, then distinguish
-- missing HSDS fields from a missing canonical record.
CREATE FUNCTION hsds.graph(ctx jsonb)
RETURNS TABLE(kind text,id uuid,rev uuid,parent uuid,child uuid,reason text)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH selected AS MATERIALIZED (
        SELECT p.id,p.rev,s.delivery_mode,s.operational_status FROM catalogue.pick(ctx,NULL,'{}',NULL,0) p
            JOIN cards.service_revisions s ON s.revision_id=p.rev
    ), usable AS (
        SELECT * FROM selected WHERE operational_status<>'unknown'
    ), independent AS (
        SELECT v.revision_id FROM catalogue.release_inputs i JOIN catalogue.adoption_members m USING(adoption_id)
            JOIN preparation.item_versions v ON v.item_version=m.item_version
            JOIN cards.entity_revisions e ON e.revision_id=v.revision_id WHERE i.release_id=(ctx->>'release_id')::uuid
            AND e.kind<>'service' AND ctx->>'territory_id' IS NULL
            AND (ctx->>'preparation_id' IS NULL OR i.preparation_id=(ctx->>'preparation_id')::uuid)
    ), associations AS (
        SELECT s.id,b.binding_id,b.location_revision FROM usable s
            JOIN cards.service_at_location b ON b.revision_id=s.rev
            WHERE s.delivery_mode NOT IN ('telephone','online')
    ), places AS (
        SELECT l.revision_id,l.location_type IN ('physical','postal','virtual') AS eligible
        FROM cards.location_revisions l JOIN cards.entity_revisions e ON e.revision_id=l.revision_id
        WHERE l.revision_id IN (SELECT location_revision FROM associations UNION SELECT revision_id FROM independent)
            AND NOT access.hidden((ctx->>'catalogue_id')::uuid,'location',e.entity_id)
    ), organizations AS (
        SELECT e.revision_id,access.has_text(e.description) AS eligible FROM cards.entity_revisions e
        WHERE e.kind='organization' AND e.revision_id IN (
            SELECT revision_id FROM independent UNION SELECT organization_revision FROM cards.organization_links
            WHERE revision_id IN (SELECT rev FROM usable UNION SELECT revision_id FROM places WHERE eligible))
    )
    SELECT 'service',s.id,s.rev,NULL::uuid,NULL::uuid,
        CASE WHEN s.operational_status='unknown' THEN 'missing_status' END FROM selected s
    UNION ALL SELECT 'organization',o.revision_id,o.revision_id,NULL,NULL,
        CASE WHEN NOT o.eligible THEN 'missing_description' END FROM organizations o
    UNION ALL SELECT 'location',p.revision_id,p.revision_id,NULL,NULL,
        CASE WHEN p.eligible IS NOT TRUE THEN 'missing_location_type' END FROM places p
    UNION ALL SELECT 'service_at_location',hsds.related_id(b.id,b.binding_id),b.binding_id,b.id,p.revision_id,
        CASE WHEN p.eligible IS NOT TRUE THEN 'excluded_location' END
        FROM associations b JOIN places p ON p.revision_id=b.location_revision
    UNION ALL SELECT 'address',hsds.related_id(a.revision_id,a.address_id),a.address_id,p.revision_id,NULL,
        CASE WHEN NOT (access.has_text(a.city) AND access.has_text(a.province) AND access.has_text(a.postal_code)
            AND access.has_text(a.country)) THEN 'incomplete_address' END FROM places p
        JOIN cards.addresses a USING(revision_id) WHERE p.eligible
        AND NOT access.hidden((ctx->>'catalogue_id')::uuid,'address',a.address_id)
    UNION ALL SELECT 'service_provider',hsds.related_id(s.id,o.revision_id),o.revision_id,s.id,o.revision_id,
        CASE WHEN NOT o.eligible THEN 'excluded_organization' END FROM usable s
        JOIN cards.organization_links l ON l.revision_id=s.rev AND l.role='provider'
        JOIN organizations o ON o.revision_id=l.organization_revision
$$;

CREATE FUNCTION hsds.project(ctx jsonb,k text,item uuid,rev uuid,parent uuid,child uuid) RETURNS jsonb
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE words jsonb; result jsonb;
BEGIN
    IF k IN ('service','organization','location') THEN
        words:=catalogue.wording(ctx,rev);
        result:=jsonb_build_object('id',item,'name',words#>>'{name,text}','description',words#>>'{description,text}');
    ELSE
        result:=jsonb_build_object('id',item);
    END IF;
    CASE k WHEN 'service' THEN
        result:=result||(SELECT jsonb_build_object('status',CASE WHEN s.operational_status='temporarily_closed'
            THEN 'temporarily closed' ELSE s.operational_status END,'url',s.website,
            'phones',coalesce((SELECT jsonb_agg(jsonb_build_object('id',hsds.related_id(item,
                (c->>'component_id')::uuid),'number',c->>'value') ORDER BY c->>'component_id')
                FROM jsonb_array_elements(catalogue.contacts(ctx,item,rev,NULL)) c
                WHERE c->>'channel'='phone'),'[]')) FROM cards.service_revisions s WHERE s.revision_id=rev);
    WHEN 'organization' THEN
        result:=result||jsonb_build_object('url',(SELECT website FROM cards.organization_revisions WHERE revision_id=rev));
    WHEN 'location' THEN
        result:=result||jsonb_build_object('location_type',(SELECT location_type FROM cards.location_revisions
            WHERE revision_id=rev));
    WHEN 'address' THEN
        result:=result||(SELECT jsonb_build_object('location_id',parent,'address_1',a.line1,'address_2',a.line2,
            'city',a.city,'state_province',a.province,'postal_code',a.postal_code,
            'country',a.country,'address_type',a.address_type) FROM cards.addresses a
            WHERE a.revision_id=parent AND a.address_id=rev);
    WHEN 'service_at_location' THEN
        result:=result||jsonb_build_object('service_id',parent,'location_id',child);
    WHEN 'service_provider' THEN
        result:=result||jsonb_build_object('service_id',parent,'organization_id',child);
    END CASE;
    RETURN jsonb_strip_nulls(result);
END $$;

CREATE FUNCTION api.hsds_rows(p_snapshot jsonb,p_kind text,p_limit int DEFAULT 100,p_offset int DEFAULT 0)
RETURNS SETOF jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    PERFORM access.authorize(p_snapshot->>'mode' IN ('public','history','preview'));
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0 AND p_kind IN ('service','location',
        'organization','address','service_at_location','service_provider','exclusion'),'invalid_projection');
    RETURN QUERY SELECT CASE WHEN p_kind='exclusion'
        THEN jsonb_build_object('kind',g.kind,'id',g.id,'reason',g.reason)
        ELSE hsds.project(p_snapshot,g.kind,g.id,g.rev,g.parent,g.child) END FROM hsds.graph(p_snapshot) g
        WHERE CASE WHEN p_kind='exclusion' THEN g.reason IS NOT NULL ELSE g.kind=p_kind AND g.reason IS NULL END
        ORDER BY g.kind,g.id LIMIT p_limit OFFSET p_offset;
END $$;
