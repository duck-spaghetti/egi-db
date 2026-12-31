CREATE FUNCTION api.public_sequence(p_catalogue uuid DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE generation bigint; c catalogue.catalogues;
BEGIN
    IF access.member('egi_app_editor') THEN
        IF p_catalogue IS NOT NULL THEN PERFORM catalogue.authorize(p_catalogue,'read',false);
        ELSE PERFORM access.actor(false); END IF;
    ELSE
        PERFORM access.machine();
    END IF;
    SELECT coalesce((SELECT s.generation FROM catalogue.public_state s),0) INTO generation;
    IF p_catalogue IS NULL THEN RETURN jsonb_build_object('global',generation); END IF;
    SELECT * INTO c FROM catalogue.catalogues WHERE catalogue_id=p_catalogue AND enabled;
    PERFORM access.authorize(FOUND AND (c.active_release IS NOT NULL OR access.member('egi_app_editor')));
    RETURN jsonb_build_object('global',generation,'catalogue_id',p_catalogue,'release_id',c.active_release,
        'public_sequence',c.public_sequence,'policy_version',c.policy_version);
END $$;
