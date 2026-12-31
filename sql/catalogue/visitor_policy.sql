CREATE FUNCTION catalogue.provision_visitor(cid uuid, creator uuid) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE origin uuid;
BEGIN
    INSERT INTO sources.registry(request_key,created_by,name,source_kind)
        VALUES(gen_random_uuid(),creator,'Segnalazioni dei visitatori','visitor')
        RETURNING source_id INTO origin;
    PERFORM access.open_scope('source',origin,creator,ARRAY['read','edit','evidence','manage','backup']);
    INSERT INTO catalogue.visitor_settings(catalogue_id,source_id) VALUES(cid,origin);
END $$;

CREATE FUNCTION catalogue.new_visitor_origin() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM catalogue.provision_visitor(NEW.catalogue_id,NEW.created_by);
    RETURN NULL;
END $$;
CREATE TRIGGER visitor_origin AFTER INSERT ON catalogue.catalogues
    FOR EACH ROW EXECUTE FUNCTION catalogue.new_visitor_origin();
SELECT catalogue.provision_visitor(catalogue_id,created_by) FROM catalogue.catalogues;

CREATE FUNCTION api.visitor_policy(p_catalogue uuid) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
    IF access.member('egi_intake') THEN
        PERFORM access.machine();
    ELSE
        PERFORM catalogue.authorize(p_catalogue,'read',false);
    END IF;
    SELECT v.settings||jsonb_build_object('revision',v.revision,'enabled',api.intake_setting(p_catalogue),
        'public_ai',false) || CASE WHEN access.member('egi_app_editor') THEN
        jsonb_build_object('source_id',v.source_id) ELSE '{}'::jsonb END INTO result
        FROM catalogue.visitor_settings v WHERE v.catalogue_id=p_catalogue;
    PERFORM access.authorize(FOUND);
    RETURN result;
END $$;

CREATE FUNCTION api.visitor_configure(p_catalogue uuid,p_expected bigint,p_settings jsonb,p_reason text)
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'manage'); cfg jsonb; rev bigint;
BEGIN
    SELECT settings||p_settings,revision INTO cfg,rev FROM catalogue.visitor_settings
        WHERE catalogue_id=p_catalogue FOR UPDATE;
    PERFORM access.check_version(rev=p_expected);
    PERFORM access.check_input(access.has_text(p_reason) AND jsonb_typeof(p_settings)='object'
        AND p_settings<>'{}' AND access.shape(cfg,ARRAY['new_service','general','attachments',
            'max_files','max_bytes','total_bytes','reports_hour','uploads_hour'])
        AND NOT EXISTS(SELECT FROM jsonb_each(cfg) x WHERE CASE
            WHEN x.key IN ('new_service','general','attachments') THEN jsonb_typeof(x.value)<>'boolean'
            ELSE jsonb_typeof(x.value)<>'number' OR x.value::text !~ '^[1-9][0-9]{0,7}$' END),'invalid_policy');
    PERFORM access.check_input((cfg->>'max_files')::int<=5 AND (cfg->>'max_bytes')::int<=5242880
        AND (cfg->>'total_bytes')::int<=15728640,'unsafe_limits');
    UPDATE catalogue.visitor_settings SET settings=cfg,revision=revision+1 WHERE catalogue_id=p_catalogue;
    PERFORM catalogue.log(p_catalogue,who,'visitor_policy',p_reason,cfg,false);
    PERFORM catalogue.invalidate(p_catalogue,false);
    RETURN rev+1;
END $$;

-- Lock the policy row before checking quotas, including the original report API.
CREATE FUNCTION catalogue.visitor_limits(cid uuid,kind text) RETURNS jsonb
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE cfg jsonb; used bigint;
BEGIN
    PERFORM FROM catalogue.catalogues WHERE catalogue_id=cid AND enabled FOR SHARE;
    PERFORM access.authorize(FOUND);
    PERFORM FROM catalogue.intake_settings WHERE catalogue_id=cid AND enabled FOR SHARE;
    PERFORM access.authorize(FOUND);
    SELECT settings INTO cfg FROM catalogue.visitor_settings WHERE catalogue_id=cid FOR UPDATE;
    PERFORM access.authorize(FOUND AND (kind='listing' OR (cfg->>kind)::boolean));
    IF kind='attachments' THEN
        SELECT count(*) INTO used FROM sources.visitor_uploads
            WHERE catalogue_id=cid AND created_at>clock_timestamp()-interval '1 hour';
        IF used>=(cfg->>'uploads_hour')::int THEN
            RAISE EXCEPTION 'upload_quota' USING ERRCODE='54000';
        END IF;
    ELSE
        SELECT count(*) INTO used FROM catalogue.reports r JOIN access.actors a USING(actor_id)
            WHERE r.catalogue_id=cid AND a.database_group='egi_intake'
            AND r.created_at>clock_timestamp()-interval '1 hour';
        IF used>=(cfg->>'reports_hour')::int THEN
            RAISE EXCEPTION 'report_quota' USING ERRCODE='54000';
        END IF;
    END IF;
    RETURN cfg;
END $$;

CREATE FUNCTION catalogue.check_visitor_report() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF access.member('egi_intake') THEN
        PERFORM catalogue.visitor_limits(NEW.catalogue_id,NEW.kind);
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER visitor_limits BEFORE INSERT ON catalogue.reports
    FOR EACH ROW EXECUTE FUNCTION catalogue.check_visitor_report();
