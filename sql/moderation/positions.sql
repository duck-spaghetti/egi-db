CREATE FUNCTION geo.current_target(domain text,scope uuid,target uuid,version uuid,binding uuid,
    addr uuid,writing boolean) RETURNS TABLE(location_revision uuid,binding_version uuid,address jsonb)
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE rev uuid;
BEGIN
    IF domain='catalogue' THEN
        PERFORM catalogue.authorize(scope,'verify',writing,target,true);
        SELECT v.revision_id INTO rev FROM catalogue.listings l JOIN catalogue.listing_versions v
            ON v.listing_version=l.head WHERE l.catalogue_id=scope AND l.listing_id=target AND l.state='current'
            AND l.head=version;
    ELSIF domain='preparation' THEN
        PERFORM preparation.authorize(scope,'verify',writing,target,true);
        SELECT v.revision_id INTO rev FROM preparation.items i JOIN preparation.item_versions v ON v.item_version=i.head
            WHERE i.preparation_id=scope AND i.item_id=target AND i.head=version AND v.state<>'trash';
    ELSE
        PERFORM access.authorize(false);
    END IF;
    PERFORM access.check_version(rev IS NOT NULL);
    IF binding IS NULL THEN
        location_revision:=rev;
    ELSE
        SELECT b.location_revision,b.binding_version INTO location_revision,binding_version
            FROM cards.service_at_location b WHERE b.revision_id=rev AND b.binding_id=binding;
    END IF;
    SELECT to_jsonb(a)-'revision_id' INTO address FROM cards.addresses a
        WHERE a.revision_id=location_revision AND a.address_id=addr AND a.address_type='physical';
    PERFORM access.check_version(FOUND);
    RETURN NEXT;
END $$;

CREATE FUNCTION api.position_request(p_domain text,p_scope uuid,p_target uuid,p_version uuid,p_binding uuid,
    p_address uuid,p_method text,p_build uuid,p_request uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(true,p_scope,p_target,true); current_site record; job geo.position_jobs;
    fingerprint text; cached jsonb;
BEGIN
    SELECT * INTO STRICT current_site FROM geo.current_target(p_domain,p_scope,p_target,p_version,p_binding,p_address,true);
    IF p_build IS NOT NULL THEN PERFORM geo.pin(p_build); END IF;
    fingerprint:=access.digest(jsonb_build_array(current_site.address,p_method,p_build));
    INSERT INTO geo.position_jobs(domain,resource_id,target_id,target_version,binding_id,binding_version,
        location_revision,address_id,method,snapshot_id,input_digest,request_key,actor_id)
        VALUES(p_domain,p_scope,p_target,p_version,p_binding,current_site.binding_version,
            current_site.location_revision,p_address,p_method,p_build,fingerprint,p_request,who)
        ON CONFLICT(actor_id,request_key) DO NOTHING RETURNING * INTO job;
    IF NOT FOUND THEN
        SELECT * INTO STRICT job FROM geo.position_jobs WHERE actor_id=who AND request_key=p_request;
        PERFORM access.check_version((job.domain,job.resource_id,job.target_id,job.target_version,
            job.binding_id,job.input_digest) IS NOT DISTINCT FROM
            (p_domain,p_scope,p_target,p_version,p_binding,fingerprint));
    END IF;
    SELECT jsonb_build_object('longitude',public.ST_X(o.point),'latitude',public.ST_Y(o.point),
        'accuracy',o.accuracy,'attribution',o.attribution,'confidence',o.confidence)
        INTO cached FROM geo.geocoding_cache g JOIN geo.observations o USING(observation_id)
        WHERE g.domain=p_domain AND g.resource_id=p_scope AND g.input_digest=fingerprint
        AND g.expires_at>clock_timestamp();
    RETURN jsonb_build_object('job_id',job.job_id,'address',current_site.address,'cached',cached,
        'expires_at',job.expires_at,'input_digest',fingerprint);
END $$;

CREATE FUNCTION geo.require_job(scope uuid,target uuid,key uuid) RETURNS geo.position_jobs
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE job geo.position_jobs;
BEGIN
    SELECT * INTO job FROM geo.position_jobs WHERE job_id=key AND resource_id=scope AND target_id=target;
    PERFORM access.authorize(FOUND);
    PERFORM FROM geo.current_target(job.domain,scope,target,job.target_version,job.binding_id,job.address_id,true);
    PERFORM access.check_version(job.expires_at>clock_timestamp());
    IF job.snapshot_id IS NOT NULL THEN PERFORM geo.pin(job.snapshot_id); END IF;
    RETURN job;
END $$;

CREATE FUNCTION api.position_observe(p_scope uuid,p_target uuid,p_job uuid,p_lon double precision,
    p_lat double precision,p_accuracy text,p_attribution text,p_confidence numeric DEFAULT NULL) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(true,p_scope,p_target,true); job geo.position_jobs:=geo.require_job(p_scope,p_target,p_job);
    observation geo.observations; pt public.geometry:=geo.point(p_lon,p_lat);
BEGIN
    PERFORM access.authorize(job.actor_id=who);
    INSERT INTO geo.observations(job_id,point,accuracy,attribution,confidence,actor_id)
        VALUES(p_job,pt,p_accuracy,p_attribution,p_confidence,who)
        ON CONFLICT(job_id) DO NOTHING RETURNING * INTO observation;
    IF NOT FOUND THEN
        SELECT * INTO STRICT observation FROM geo.observations WHERE job_id=p_job;
        PERFORM access.check_version((public.ST_X(observation.point),public.ST_Y(observation.point),
            observation.accuracy,observation.attribution,observation.confidence)
            IS NOT DISTINCT FROM (p_lon,p_lat,p_accuracy,p_attribution,p_confidence));
    END IF;
    RETURN observation.observation_id;
END $$;

CREATE FUNCTION api.position_review(p_scope uuid,p_target uuid,p_job uuid,p_observation uuid,
    p_approve boolean,p_reason text) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(true,p_scope); job geo.position_jobs:=geo.require_job(p_scope,p_target,p_job); id uuid;
BEGIN
    PERFORM access.authorize(access.member('egi_app_editor'));
    PERFORM access.check_version(EXISTS(SELECT FROM geo.observations
        WHERE observation_id=p_observation AND job_id=p_job));
    INSERT INTO geo.reviews(observation_id,actor_id,approved,reason)
        VALUES(p_observation,who,p_approve,p_reason) RETURNING review_id INTO id;
    IF p_approve THEN
        INSERT INTO geo.geocoding_cache VALUES(job.domain,p_scope,job.input_digest,p_observation,
            clock_timestamp()+interval '30 days')
            ON CONFLICT(domain,resource_id,input_digest) DO UPDATE SET observation_id=p_observation,
                expires_at=excluded.expires_at;
    END IF;
    IF job.domain='catalogue' THEN
        PERFORM catalogue.log(p_scope,who,'position',p_reason,jsonb_build_object('review_id',id));
    ELSE
        PERFORM preparation.note(p_scope,who,'position',p_reason,jsonb_build_object('review_id',id));
    END IF;
    RETURN id;
END $$;
