CREATE FUNCTION api.territory_save(p_code text,p_expected uuid,p_name text,p_boundary jsonb DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(true); current_row geo.territories; revision uuid:=gen_random_uuid();
    geom public.geometry;
BEGIN
    IF access.member('egi_app_editor') THEN PERFORM access.require_admin(); END IF;
    PERFORM access.check_input(access.has_text(p_name) AND access.has_text(p_code),'invalid_territory');
    IF p_boundary IS NOT NULL THEN
        geom:=public.ST_Multi(public.ST_GeomFromGeoJSON(p_boundary));
        PERFORM access.check_input(public.ST_SRID(geom)=4326 AND public.ST_GeometryType(geom)='ST_MultiPolygon',
            'territory_polygon_required');
    END IF;
    PERFORM pg_advisory_xact_lock(hashtextextended(p_code,705));
    SELECT * INTO current_row FROM geo.territories WHERE code=p_code FOR UPDATE;
    PERFORM access.check_version(current_row.head IS NOT DISTINCT FROM p_expected);
    IF current_row.territory_id IS NULL THEN
        INSERT INTO geo.territories(code,head) VALUES(p_code,revision) RETURNING * INTO current_row;
        PERFORM access.open_scope('territory',current_row.territory_id,who,ARRAY['read','edit','manage','verify']);
    ELSE
        IF NOT access.member('egi_app_editor') THEN
            PERFORM access.need('territory',current_row.territory_id,'edit');
        END IF;
        UPDATE geo.territories SET head=revision WHERE territory_id=current_row.territory_id;
    END IF;
    INSERT INTO geo.territory_revisions(territory_id,revision_id,name,boundary,actor_id)
        VALUES(current_row.territory_id,revision,p_name,geom,who);
    RETURN jsonb_build_object('territory_id',current_row.territory_id,'revision_id',revision);
END $$;

CREATE FUNCTION api.territories() RETURNS TABLE(territory_id uuid,revision_id uuid,code text,name text)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.actor();
    RETURN QUERY SELECT t.territory_id,t.head,t.code,r.name FROM geo.territories t
        JOIN geo.territory_revisions r ON r.revision_id=t.head ORDER BY t.code;
END $$;
