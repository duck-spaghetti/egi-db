CREATE FUNCTION preparation.require_acquisition(pid uuid,acquisition uuid,writing boolean) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE origin uuid;
BEGIN
    PERFORM access.need('preparation',pid,'evidence',writing);
    SELECT a.source_id INTO origin FROM preparation.acquisition_links l JOIN sources.acquisitions a USING(acquisition_id)
        WHERE l.preparation_id=pid AND l.acquisition_id=acquisition;
    PERFORM access.authorize(FOUND);
    PERFORM sources.assert_evidence(origin,acquisition,writing);
    RETURN origin;
END $$;

CREATE FUNCTION api.preparation_original(p_preparation uuid,p_acquisition uuid,p_extraction uuid DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM preparation.authorize(p_preparation,'read',false);
    PERFORM preparation.require_acquisition(p_preparation,p_acquisition,false);
    RETURN sources.describe_object(p_acquisition,p_extraction);
END $$;

CREATE FUNCTION api.preparation_run(p_preparation uuid,p_request uuid,p_code text,p_version text,
    p_rules jsonb,p_parameters jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'run'); recipe uuid; pin uuid; run uuid; n bigint;
    payload jsonb:=jsonb_build_array(p_code,p_version,p_rules,p_parameters); result jsonb;
BEGIN
    result:=preparation.replayed(p_preparation,who,p_request,'run',payload);
    IF result IS NOT NULL THEN RETURN result; END IF;
    INSERT INTO preparation.recipes(preparation_id,code) VALUES(p_preparation,p_code) ON CONFLICT DO NOTHING;
    SELECT recipe_id INTO recipe FROM preparation.recipes WHERE preparation_id=p_preparation AND code=p_code;
    INSERT INTO preparation.recipe_versions(recipe_id,version,rules,actor_id)
        VALUES(recipe,p_version,p_rules,who) ON CONFLICT DO NOTHING;
    SELECT recipe_version INTO pin FROM preparation.recipe_versions
        WHERE recipe_id=recipe AND version=p_version AND rules=p_rules;
    PERFORM access.check_version(FOUND);
    INSERT INTO preparation.processing_runs(preparation_id,recipe_version,parameters,actor_id)
        VALUES(p_preparation,pin,p_parameters,who) RETURNING run_id INTO run;
    n:=preparation.note(p_preparation,who,'run','frozen recipe',jsonb_build_object('run_id',run,'recipe_version',pin));
    RETURN preparation.remember(p_preparation,who,p_request,'run',payload,
        jsonb_build_object('run_id',run,'recipe_version',pin,'revision',n));
END $$;
