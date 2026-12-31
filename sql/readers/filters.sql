CREATE FUNCTION catalogue.filters(f jsonb) RETURNS void
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE entry record;
BEGIN
    PERFORM access.check_input(access.shape(f,'{}',ARRAY['search','prestations','conditions','access','languages',
        'terms','open_now','position','delivery_modes']) AND octet_length(f::text)<=32768
        AND (NOT f?'search' OR (jsonb_typeof(f->'search')='string' AND length(f->>'search')<=160))
        AND (NOT f?'terms' OR jsonb_typeof(f->'terms')='object')
        AND (NOT f?'open_now' OR jsonb_typeof(f->'open_now')='boolean')
        AND (NOT f?'position' OR jsonb_typeof(f->'position')='boolean'),'invalid_filter');
    FOR entry IN SELECT * FROM jsonb_each(f-'search'-'terms'-'open_now'-'position')
        UNION ALL SELECT * FROM jsonb_each(f->'terms')
    LOOP
        PERFORM access.check_input(jsonb_typeof(entry.value)='array' AND jsonb_array_length(entry.value)<=100
            AND NOT EXISTS(SELECT FROM jsonb_array_elements(entry.value) t
                WHERE jsonb_typeof(t)<>'string' OR NOT access.has_text(t#>>'{}')),'invalid_selection');
    END LOOP;
END $$;

CREATE FUNCTION catalogue.same_site(f jsonb,base jsonb,overrides jsonb) RETURNS boolean
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT NOT EXISTS(SELECT FROM jsonb_array_elements_text(f->'prestations') p WHERE NOT EXISTS(
        SELECT FROM jsonb_array_elements(coalesce(overrides->'prestations',base->'prestations')) x
        WHERE x->>'code'=p OR x->'original_codes'?p))
    AND NOT EXISTS(SELECT FROM jsonb_array_elements_text(f->'conditions') c WHERE NOT EXISTS(
        SELECT FROM jsonb_array_elements(coalesce(overrides->'conditions',base->'conditions')) x WHERE x->>'type'=c))
    AND NOT EXISTS(SELECT FROM jsonb_array_elements_text(f->'access') a WHERE NOT EXISTS(
        SELECT FROM jsonb_array_elements(coalesce(overrides->'conditions',base->'conditions')) x WHERE x->>'code'=a))
$$;

-- Null means excluded. An empty array identifies a matching remote or
-- unlocated service with no site bindings.
CREATE FUNCTION catalogue.matching(ctx jsonb,lid uuid,lv uuid,rev uuid,f jsonb) RETURNS uuid[]
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE original jsonb; area uuid:=(ctx->>'territory_id')::uuid; cid uuid:=(ctx->>'catalogue_id')::uuid;
    result uuid[]; terms jsonb; remote boolean; p record; used boolean:=false;
    need_time boolean:=coalesce((f->>'open_now')::boolean,false);
    need_point boolean:=coalesce((f->>'position')::boolean,false);
    need_facts boolean:=f?|ARRAY['prestations','conditions','access'];
BEGIN
    IF area IS NOT NULL AND NOT catalogue.area_allowed(ctx,lid,lv,rev) THEN RETURN NULL; END IF;
    IF f?'terms' THEN
        terms:=catalogue.taxonomy(ctx,rev);
        IF EXISTS(SELECT FROM jsonb_each(f->'terms') a WHERE NOT EXISTS(SELECT FROM jsonb_array_elements(terms) x
            WHERE x->>'axis'=a.key AND a.value?(x->>'term_id'))) THEN RETURN NULL; END IF;
    END IF;
    IF f?'languages' AND EXISTS(SELECT FROM jsonb_array_elements_text(f->'languages') l WHERE NOT EXISTS(
        SELECT FROM cards.service_languages x WHERE x.revision_id=rev AND x.language=l)) THEN RETURN NULL; END IF;
    SELECT s.delivery_mode IN ('online','telephone'),CASE WHEN need_facts THEN e.body END INTO remote,original
        FROM cards.service_revisions s JOIN cards.entity_revisions e USING(revision_id) WHERE s.revision_id=rev
        AND (NOT f?'delivery_modes' OR f->'delivery_modes'?s.delivery_mode);
    IF NOT FOUND THEN RETURN NULL; END IF;
    IF NOT remote THEN
        FOR p IN SELECT b.*,e.entity_id FROM cards.service_at_location b
            JOIN cards.entity_revisions e ON e.revision_id=b.location_revision
            WHERE b.revision_id=rev ORDER BY b.ordinal
        LOOP
            used:=true;
            IF access.hidden(cid,'location',p.entity_id) THEN CONTINUE; END IF;
            IF need_facts AND NOT catalogue.same_site(f,original,p.specific) THEN CONTINUE; END IF;
            IF need_time AND cards.open_state(rev,p.binding_id,(ctx->>'instant')::timestamptz,
                'service',NULL,false)->>'status' IS DISTINCT FROM 'open' THEN CONTINUE; END IF;
            IF need_point AND NOT EXISTS(SELECT FROM cards.addresses a WHERE a.revision_id=p.location_revision
                AND catalogue.position(ctx,lid,p.binding_id,p.binding_version,p.location_revision,a.address_id)
                IS NOT NULL) THEN CONTINUE; END IF;
            result:=array_append(result,p.binding_id);
        END LOOP;
    END IF;
    IF used THEN RETURN result; END IF;
    IF need_point OR (need_facts AND NOT catalogue.same_site(f,original,'{}')) OR
        (need_time AND cards.open_state(rev,NULL,(ctx->>'instant')::timestamptz,'service',NULL,false)->>'status'
            IS DISTINCT FROM 'open') THEN RETURN NULL; END IF;
    RETURN '{}';
END $$;
