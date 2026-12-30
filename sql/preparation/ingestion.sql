CREATE FUNCTION api.preparation_ingest(p_preparation uuid,p_request uuid,p_run uuid,p_acquisition uuid,
    p_extraction uuid,p_bytes bytea,p_records jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'run'); n bigint; result jsonb;
    origin uuid:=preparation.require_acquisition(p_preparation,p_acquisition,true);
    object jsonb:=sources.describe_object(p_acquisition,p_extraction); payload jsonb;
    parsed jsonb; encoding text:='UTF8'; fmt text:='text'; sep text; captured jsonb;
BEGIN
    IF length(p_bytes) IS DISTINCT FROM (object->>'size')::bigint
        OR encode(sha256(p_bytes),'hex') IS DISTINCT FROM object->>'sha256' THEN
        RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='observation_digest_mismatch';
    END IF;
    payload:=jsonb_build_array(p_run,p_acquisition,p_extraction,object->'sha256',p_records);
    result:=preparation.replayed(p_preparation,who,p_request,'ingest',payload);
    IF result IS NOT NULL THEN RETURN result; END IF;
    PERFORM access.check_version(NOT EXISTS(SELECT FROM preparation.edition_members
        WHERE run_id=p_run AND acquisition_id=p_acquisition));
    SELECT coalesce(parameters->>'delimiter',',') INTO sep FROM preparation.processing_runs
        WHERE preparation_id=p_preparation AND run_id=p_run;
    PERFORM access.authorize(FOUND);
    IF p_extraction IS NULL AND object->>'edition' IS NOT NULL THEN
        fmt:=object#>>'{edition,format}';
        encoding:=object#>>'{edition,encoding}';
    END IF;
    IF fmt='json' THEN parsed:=convert_from(p_bytes,encoding::name)::jsonb; END IF;
    SELECT jsonb_agg(preparation.observe(p_preparation,who,p_run,origin,p_acquisition,p_extraction,
            ord::integer,rec,p_bytes,encoding,fmt,parsed,sep) ORDER BY ord)
        INTO captured FROM cards.elements(p_records,10000) WITH ORDINALITY AS rows(rec,ord);
    PERFORM access.check_input(captured IS NOT NULL,'no_records');
    n:=preparation.note(p_preparation,who,'observe','verified record passages',jsonb_build_object('run_id',p_run,
        'acquisition_id',p_acquisition,'extraction_id',p_extraction,'count',jsonb_array_length(captured)));
    RETURN preparation.remember(p_preparation,who,p_request,'ingest',payload,
        jsonb_build_object('run_id',p_run,'records',captured,'revision',n));
END $$;

CREATE FUNCTION api.preparation_passage(p_preparation uuid,p_assertion uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
    PERFORM preparation.authorize(p_preparation,'read',false);
    SELECT jsonb_build_object('assertion',to_jsonb(a),'locator',to_jsonb(l),'record',to_jsonb(r),
        'acquisition_id',l.acquisition_id,'extraction_id',x.extraction_id,'source_id',s.source_id,
        'key',s.record_key,'recipe_version',v.recipe_version,'rules',v.rules,'parameters',p.parameters)
        INTO result FROM preparation.assertions a JOIN preparation.locators l USING(locator_id)
        JOIN preparation.acquisition_records x USING(record_version,acquisition_id)
        JOIN preparation.record_versions r USING(record_version)
        JOIN preparation.records s ON s.record_id=r.record_id
        JOIN preparation.processing_runs p ON p.run_id=r.run_id
        JOIN preparation.recipe_versions v USING(recipe_version)
        WHERE r.preparation_id=p_preparation AND a.assertion_id=p_assertion;
    PERFORM access.authorize(FOUND);
    PERFORM preparation.require_acquisition(p_preparation,(result->>'acquisition_id')::uuid,false);
    RETURN result;
END $$;
