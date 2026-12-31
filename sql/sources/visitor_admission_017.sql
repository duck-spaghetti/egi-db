CREATE OR REPLACE FUNCTION api.visitor_evidence(p_catalogue uuid,p_report uuid) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid;
BEGIN
    PERFORM catalogue.report_access(p_catalogue,p_report,false);
    who:=catalogue.authorize(p_catalogue,'evidence',false);
    RETURN QUERY SELECT jsonb_build_object('upload_id',u.upload_id,'state',u.state,'descriptor',
        CASE WHEN u.state='admitted' THEN sources.describe_object(u.acquisition_id,NULL) ELSE u.descriptor END)
        FROM sources.visitor_uploads u JOIN catalogue.visitor_receipts v USING(report_id)
        JOIN catalogue.visitor_settings s USING(catalogue_id)
        WHERE u.catalogue_id=p_catalogue AND p_report IN (v.report_id,v.linked_report)
          AND ((u.state='clean' AND (v.closed_at IS NULL OR v.closed_at>clock_timestamp()-interval '30 days'))
            OR (u.state='admitted' AND sources.available(u.acquisition_id)
                AND access.allowed(who,'source',s.source_id,'evidence')))
        ORDER BY u.slot;
END $$;

CREATE OR REPLACE FUNCTION api.visitor_admit(p_catalogue uuid,p_report uuid,p_upload uuid,p_expected bigint,
    p_policy jsonb,p_reason text) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE r catalogue.reports;
    who uuid; origin uuid; u sources.visitor_uploads;
    fp text:=access.digest(jsonb_build_array(p_policy,p_reason)); content uuid; resource uuid;
    acquisition uuid:=gen_random_uuid(); provenance jsonb; intent jsonb; receipt jsonb;
BEGIN
    r:=catalogue.report_access(p_catalogue,p_report,true);
    who:=catalogue.authorize(p_catalogue,'evidence');
    SELECT source_id INTO origin FROM catalogue.visitor_settings WHERE catalogue_id=p_catalogue;
    -- Keep the verified session bound to the report's catalogue. Lock
    -- the additional source grant for that same actor, as in access.need.
    PERFORM FROM access.grants g JOIN access.actors a USING(actor_id)
        WHERE g.actor_id=who AND g.kind='source' AND g.resource_id=origin
            AND g.capability='evidence' AND a.enabled FOR SHARE OF g,a;
    PERFORM access.authorize(FOUND);
    PERFORM access.check_input(access.has_text(p_reason) AND access.shape(p_policy,ARRAY['public','ai_allowed'])
        AND jsonb_typeof(p_policy->'public')='boolean' AND jsonb_typeof(p_policy->'ai_allowed')='boolean'
        AND (p_policy->'public'='true' OR p_policy->'ai_allowed'='false'),'invalid_evidence_policy');
    -- Policy changes may lock the catalogue before the registry. A
    -- coordinator may already own the registry and be waiting for our
    -- grant locks. Never wait for the registry while holding either.
    IF NOT pg_try_advisory_xact_lock_shared(704,1) THEN
        RAISE EXCEPTION 'registry_busy' USING ERRCODE='40001';
    END IF;
    SELECT * INTO u FROM sources.visitor_uploads WHERE upload_id=p_upload AND catalogue_id=p_catalogue
        AND report_id=p_report FOR UPDATE;
    PERFORM access.authorize(FOUND);
    IF u.state='admitted' THEN
        -- A replay must still belong to this origin and remain available.
        PERFORM FROM sources.acquisitions WHERE acquisition_id=u.acquisition_id AND source_id=origin FOR SHARE;
        PERFORM access.authorize(FOUND AND sources.available(u.acquisition_id));
        PERFORM access.check_version(u.admission_digest=fp);
        RETURN u.acquisition_id;
    END IF;
    PERFORM access.check_version(r.revision=p_expected AND u.state='clean'
        AND EXISTS(SELECT FROM catalogue.visitor_receipts WHERE report_id=p_report
            AND (closed_at IS NULL OR closed_at>clock_timestamp()-interval '30 days')));
    provenance:=p_policy||jsonb_build_object('visitor_upload',p_upload,'report',p_report,'reviewer',who);
    INSERT INTO sources.contents(source_id,sha256,byte_length)
        VALUES(origin,u.file_info->>'sha256',(u.file_info->>'size')::bigint) ON CONFLICT DO NOTHING;
    SELECT content_id INTO content FROM sources.contents WHERE source_id=origin AND sha256=u.file_info->>'sha256';
    IF NOT EXISTS(SELECT FROM sources.contents WHERE content_id=content
        AND byte_length=(u.file_info->>'size')::bigint) THEN
        RAISE EXCEPTION 'inconsistent_size' USING ERRCODE='22000';
    END IF;
    INSERT INTO sources.resources(source_id,resource_key) VALUES(origin,p_upload::text) RETURNING resource_id INTO resource;
    intent:=jsonb_build_object('operation','original','resource',p_upload,'sha256',u.file_info->'sha256',
        'byte_length',u.file_info->'size','media_type',u.file_info->'media_type','acquired_at',u.created_at,
        'provenance',provenance);
    receipt:=jsonb_build_object('operation_id',p_upload,'acquisition_id',acquisition,'content_id',content,
        'extraction_id',NULL,'sha256',u.file_info->'sha256','byte_length',u.file_info->'size',
        'media_type',u.file_info->'media_type','status','complete','edition',NULL);
    INSERT INTO sources.intents(operation_id,source_id,actor_id,request_key,operation,body,status,descriptor,receipt)
        VALUES(p_upload,origin,u.writer,p_upload,'original',intent,'complete',u.descriptor,receipt);
    INSERT INTO sources.acquisitions(acquisition_id,source_id,resource_id,operation_id,content_id,media_type,
        acquired_at,provenance) VALUES(acquisition,origin,resource,p_upload,content,u.file_info->>'media_type',
        u.created_at,provenance);
    UPDATE sources.visitor_uploads SET state='admitted',acquisition_id=acquisition,admission_digest=fp
        WHERE upload_id=p_upload;
    PERFORM sources.add_location(content,u.descriptor,false);
    PERFORM catalogue.report_log(r,NULL,who,'applied',p_reason,jsonb_build_object('visitor_admission',true));
    RETURN acquisition;
END $$;
