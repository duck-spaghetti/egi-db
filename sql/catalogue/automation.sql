CREATE FUNCTION api.automation_grant(p_catalogue uuid,p_source uuid,p_actor uuid,p_area uuid,
    p_operation text,p_enabled boolean,p_reason text) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'manage'); policy uuid;
BEGIN
    PERFORM access.authorize(EXISTS(SELECT FROM access.source_admissions WHERE source_id=p_source AND approved)
        AND EXISTS(SELECT FROM access.actors WHERE actor_id=p_actor AND database_role IS NOT NULL AND enabled));
    INSERT INTO access.automation_policies(catalogue_id,source_id,actor_id,territory_id,operation,version,
        enabled,approved_by)
        SELECT p_catalogue,p_source,p_actor,p_area,p_operation,coalesce(max(version),0)+1,p_enabled,who
        FROM access.automation_policies WHERE catalogue_id=p_catalogue AND source_id=p_source AND actor_id=p_actor
        AND territory_id IS NOT DISTINCT FROM p_area AND operation=p_operation RETURNING policy_id INTO policy;
    PERFORM catalogue.log(p_catalogue,who,'automation',p_reason,jsonb_build_object('policy_id',policy));
    RETURN policy;
END $$;

CREATE FUNCTION catalogue.automated(cid uuid,who uuid,src uuid,op text) RETURNS boolean
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT EXISTS(SELECT FROM access.source_admissions WHERE source_id=src AND approved)
        AND access.allowed(who,'source',src,'read')
        AND NOT EXISTS (
            SELECT FROM catalogue.catalogues c LEFT JOIN catalogue.territories t USING(configuration_id)
            WHERE c.catalogue_id=cid AND NOT coalesce((SELECT p.enabled FROM access.automation_policies p
                WHERE p.catalogue_id=cid AND p.source_id=src AND p.actor_id=who AND p.operation=op
                AND p.territory_id IS NOT DISTINCT FROM t.territory_id ORDER BY version DESC LIMIT 1),false))
$$;
