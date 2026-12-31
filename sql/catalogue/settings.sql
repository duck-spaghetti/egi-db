CREATE FUNCTION catalogue.authorize(cid uuid,cap text,writing boolean DEFAULT true,
    item uuid DEFAULT NULL,geographic boolean DEFAULT false) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.need('catalogue',cid,cap,writing,item,geographic);
BEGIN
    IF writing THEN
        PERFORM FROM catalogue.catalogues WHERE catalogue_id=cid AND enabled FOR UPDATE;
    ELSE
        PERFORM FROM catalogue.catalogues WHERE catalogue_id=cid AND enabled;
    END IF;
    PERFORM access.authorize(FOUND);
    RETURN who;
END $$;

CREATE FUNCTION catalogue.log(cid uuid,who uuid,op text,note text,payload jsonb,
    advance boolean DEFAULT true) RETURNS bigint LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE n bigint;
BEGIN
    IF advance THEN
        UPDATE catalogue.catalogues SET revision=revision+1 WHERE catalogue_id=cid RETURNING revision INTO n;
    ELSE
        SELECT revision INTO n FROM catalogue.catalogues WHERE catalogue_id=cid;
    END IF;
    INSERT INTO catalogue.events(catalogue_id,actor_id,action,revision,reason,details)
        VALUES(cid,who,op,n,note,payload);
    RETURN n;
END $$;

CREATE FUNCTION catalogue.coverage(config uuid,who uuid,areas uuid[]) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE n bigint;
BEGIN
    INSERT INTO catalogue.territories(configuration_id,territory_id,revision_id)
        SELECT config,t.territory_id,t.head FROM geo.territories t
        JOIN access.grants g ON g.kind='territory' AND g.resource_id=t.territory_id
            AND g.actor_id=who AND g.capability='read'
        WHERE t.territory_id=ANY(areas) FOR SHARE OF t,g;
    GET DIAGNOSTICS n=ROW_COUNT;
    PERFORM access.authorize(n=cardinality(areas));
END $$;

CREATE FUNCTION api.catalogue_create(p_key uuid,p_slug text,p_title text,p_territories uuid[] DEFAULT '{}')
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=(access.require_admin()).actor_id; cid uuid:=gen_random_uuid(); pid uuid;
    config uuid:=gen_random_uuid(); earlier catalogue.catalogues; version uuid;
    digest text:=access.digest(jsonb_build_array(p_slug,p_title,p_territories));
BEGIN
    PERFORM access.check_input(p_key IS NOT NULL AND access.has_text(p_title),'catalogue_key_required');
    PERFORM pg_advisory_xact_lock(hashtextextended(who::text||p_key::text,709));
    SELECT * INTO earlier FROM catalogue.catalogues WHERE created_by=who AND request_key=p_key;
    IF FOUND THEN
        PERFORM catalogue.authorize(earlier.catalogue_id,'read',false);
        PERFORM access.check_version(earlier.request_digest=digest);
        RETURN earlier.catalogue_id;
    END IF;
    pid:=preparation.create_private(who,gen_random_uuid(),'Segnalazioni',NULL,cid);
    version:=preparation.freeze(pid,who,'Initial empty intake');
    INSERT INTO catalogue.catalogues(catalogue_id,slug,title,created_by,request_key,request_digest,
        intake_id,configuration_id) VALUES(cid,p_slug,p_title,who,p_key,digest,pid,config);
    INSERT INTO catalogue.configurations(configuration_id,catalogue_id,actor_id,reason)
        VALUES(config,cid,who,'Initial selection');
    PERFORM catalogue.coverage(config,who,p_territories);
    PERFORM access.open_scope('catalogue',cid,who,
        ARRAY['read','edit','manage','adopt','moderate','approve','publish','verify','evidence']);
    INSERT INTO catalogue.adoptions(catalogue_id,preparation_id,version_id,status,revision,request_key,
        request_digest,actor_id,applied_at)
        VALUES(cid,pid,version,'applied',0,p_key,digest,who,clock_timestamp());
    PERFORM catalogue.log(cid,who,'create','Catalogue opened',jsonb_build_object('intake_id',pid),false);
    RETURN cid;
END $$;

CREATE FUNCTION api.catalogue_settings(p_catalogue uuid,p_expected bigint,p_languages text[],
    p_axes jsonb,p_territories uuid[],p_reason text) RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'manage'); config uuid:=gen_random_uuid();
BEGIN
    PERFORM access.check_version((SELECT revision=p_expected FROM catalogue.catalogues
        WHERE catalogue_id=p_catalogue));
    PERFORM access.check_input(access.has_text(p_reason) AND p_languages IS NOT NULL
        AND jsonb_typeof(p_axes)='array','invalid_configuration');
    INSERT INTO catalogue.configurations(configuration_id,catalogue_id,actor_id,reason)
        VALUES(config,p_catalogue,who,p_reason);
    PERFORM catalogue.coverage(config,who,p_territories);
    INSERT INTO catalogue.language_priorities SELECT config,x,i FROM unnest(p_languages) WITH ORDINALITY a(x,i);
    INSERT INTO catalogue.taxonomy_adoptions
        SELECT config,(x->>'axis_id')::uuid,(x->>'release_id')::uuid,
            coalesce((x->>'valid_from')::date,'-infinity'),coalesce((x->>'valid_to')::date,'infinity')
        FROM cards.elements(p_axes) x;
    PERFORM access.check_input(NOT EXISTS(SELECT FROM catalogue.taxonomy_adoptions a
        JOIN catalogue.taxonomy_adoptions b USING(configuration_id,axis_id)
        WHERE configuration_id=config AND a.valid_from<b.valid_from AND a.valid_to>b.valid_from),
        'overlapping_axis_releases');
    UPDATE catalogue.catalogues SET configuration_id=config WHERE catalogue_id=p_catalogue;
    PERFORM catalogue.refresh_requests(p_catalogue);
    RETURN catalogue.log(p_catalogue,who,'settings',p_reason,jsonb_build_object('configuration_id',config));
END $$;
