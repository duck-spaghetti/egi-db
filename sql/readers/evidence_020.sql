CREATE OR REPLACE FUNCTION api.catalogue_field_evidence(p_snapshot jsonb,p_listing uuid,p_version uuid,
    p_binding uuid DEFAULT NULL,p_reference text DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE cid uuid:=(p_snapshot->>'catalogue_id')::uuid; who uuid; x record; overrides jsonb:='{}';
    hit record; result jsonb:='[]'; private_view boolean:=p_snapshot->>'mode'='trial'; allow_quote boolean;
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    who:=catalogue.authorize(cid,'evidence',false);
    PERFORM access.check_input(p_listing IS NOT NULL AND p_version IS NOT NULL,'exact_view_required');
    SELECT * INTO x FROM catalogue.pick(p_snapshot,p_listing,'{}',1,0);
    PERFORM access.check_version(FOUND AND x.pin=p_version);
    IF p_binding IS NOT NULL THEN
        SELECT b.specific INTO overrides FROM cards.service_at_location b
            JOIN cards.entity_revisions e ON e.revision_id=b.location_revision
            JOIN cards.service_revisions s ON s.revision_id=b.revision_id
            WHERE b.revision_id=x.rev AND b.binding_id=p_binding AND s.delivery_mode NOT IN ('online','telephone')
                AND NOT access.hidden(cid,'location',e.entity_id);
        PERFORM access.authorize(FOUND);
    END IF;
    -- The public, historical and release-preview projections never expose
    -- raw assertions. Source and preparation rights are independent.
    allow_quote:=private_view AND NOT EXISTS(SELECT FROM access.contact_protections WHERE catalogue_id=cid)
        AND NOT EXISTS(SELECT FROM access.visibility_policies WHERE catalogue_id=cid AND hidden);
    FOR hit IN
        WITH selected AS (
            SELECT d.field,h.decision_id FROM catalogue.field_history(ARRAY[x.rev],false) h
            JOIN cards.value_decisions d ON d.decision_id=h.root
            WHERE d.revision_id=x.rev AND d.present AND d.field NOT IN ('contacts','places','linked_contacts')
                AND d.field NOT LIKE '%.contacts' AND d.field NOT LIKE '%.location_revision'
                AND ((d.binding_id IS NULL AND NOT overrides?split_part(d.field,'.',1))
                    OR d.binding_id=p_binding)
        )
        SELECT z.field,s.name,s.source_id,a.acquired_at,l.start_byte,l.end_byte,
            CASE WHEN s.homepage ~ '^https?://' THEN s.homepage END AS url,e.relationship,
            access.digest(jsonb_build_array(cid,x.id,x.pin,p_binding,z.field,e.assertion_id,e.relationship)) AS ref,
            CASE WHEN allow_quote THEN left(l.quote,4000) END AS quote
        FROM selected z JOIN cards.value_evidence e USING(decision_id)
        JOIN preparation.assertions f USING(assertion_id) JOIN preparation.locators l USING(locator_id)
        JOIN preparation.record_versions v ON v.record_version=l.record_version
        JOIN sources.acquisitions a ON a.acquisition_id=l.acquisition_id JOIN sources.registry s USING(source_id)
        WHERE sources.available(l.acquisition_id) AND preparation.live(v.preparation_id)
            AND access.allowed(who,'preparation',v.preparation_id,'read')
            AND access.allowed(who,'preparation',v.preparation_id,'evidence')
            AND access.allowed(who,'source',s.source_id,'evidence')
            AND EXISTS(SELECT FROM preparation.acquisition_links k
                WHERE k.preparation_id=v.preparation_id AND k.acquisition_id=l.acquisition_id)
        ORDER BY z.field,e.assertion_id,e.relationship LIMIT 301
    LOOP
        IF p_reference IS NOT NULL AND p_reference=hit.ref THEN
            RETURN jsonb_build_object('ref',hit.ref,'available',hit.quote IS NOT NULL,'quote',hit.quote);
        END IF;
        result:=result||jsonb_build_array((to_jsonb(hit)-'quote')||jsonb_build_object('available',hit.quote IS NOT NULL));
        IF jsonb_array_length(result)>300 OR octet_length(result::text)>131072 THEN
            RAISE EXCEPTION USING ERRCODE='54000',MESSAGE='evidence_limit';
        END IF;
    END LOOP;
    PERFORM access.authorize(p_reference IS NULL);
    RETURN result;
END $$;

CREATE OR REPLACE FUNCTION api.catalogue_lineage(p_snapshot jsonb,p_listing uuid,p_version uuid) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE cid uuid:=(p_snapshot->>'catalogue_id')::uuid; who uuid; x record;
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    who:=catalogue.authorize(cid,'moderate',false);
    PERFORM access.check_input(p_listing IS NOT NULL AND p_snapshot->>'mode'<>'trial','listing_required');
    SELECT * INTO x FROM catalogue.pick(p_snapshot,p_listing,'{}',1,0);
    PERFORM access.check_version(FOUND AND x.pin=p_version);
    RETURN jsonb_build_object('id',x.id,'version',x.pin,'support',coalesce((
        SELECT jsonb_agg(to_jsonb(s) ORDER BY s.item_id) FROM catalogue.support s WHERE s.listing_version=x.pin
            AND preparation.live(s.preparation_id) AND access.allowed(who,'preparation',s.preparation_id,'read')),'[]'),
        'choices',coalesce((
            -- A carried value can refer to a field decision several
            -- listings back. Expose authorized item pins, never raw values,
            -- assertions, reasons or abandoned preparations here.
            WITH chain AS MATERIALIZED (
                SELECT * FROM catalogue.field_history(ARRAY[x.rev],true)
            ), references_by_field AS (
                SELECT c.root,e.relationship,e.item_version FROM chain c
                    JOIN cards.value_evidence e USING(decision_id) WHERE e.item_version IS NOT NULL
                UNION
                -- Retaining a simple listing may never have written an
                -- explicit evidence row. Infer only the preparation pin
                -- entering the catalogue, never its earlier revisions.
                SELECT c.root,'supports',v.item_version FROM chain c
                    JOIN cards.entity_revisions r ON r.revision_id=c.consumer AND r.domain='catalogue'
                    JOIN preparation.item_versions v ON v.revision_id=c.revision_id
                    JOIN cards.value_decisions d ON d.decision_id=c.root AND d.present
            ), inputs AS (
                SELECT e.root,jsonb_agg(jsonb_build_object('relationship',e.relationship,
                    'item_version',e.item_version,'item_id',v.item_id,'preparation_id',v.preparation_id)
                    ORDER BY e.relationship,e.item_version) AS pins
                FROM references_by_field e JOIN preparation.item_versions v USING(item_version)
                WHERE preparation.live(v.preparation_id)
                    AND access.allowed(who,'preparation',v.preparation_id,'read')
                GROUP BY e.root
            )
            SELECT jsonb_agg(jsonb_build_object('field',d.field,'decision_id',d.decision_id,
                'mode',d.mode,'basis',d.basis,'present',d.present,'binding_id',d.binding_id,
                'inputs',coalesce(i.pins,'[]')) ORDER BY d.field)
            FROM cards.value_decisions d LEFT JOIN inputs i ON i.root=d.decision_id
                WHERE d.revision_id=x.rev),'[]'),
        'revision_id',x.rev,'autonomous',(SELECT anchor IS NULL FROM catalogue.listings WHERE listing_id=x.id));
END $$;
