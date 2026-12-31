CREATE FUNCTION api.register_language(p_code text,p_native text,p_english text,p_direction text) RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(true);
BEGIN
    IF access.member('egi_app_editor') THEN PERFORM access.require_admin(); END IF;
    INSERT INTO i18n.languages VALUES(p_code,p_native,p_english,p_direction,who) ON CONFLICT DO NOTHING;
    PERFORM access.check_version(EXISTS(SELECT FROM i18n.languages WHERE code=p_code
        AND (native_name,english_name,direction)=(p_native,p_english,p_direction)));
    RETURN p_code;
END $$;

CREATE FUNCTION api.languages() RETURNS TABLE(code text,native_name text,english_name text,direction text)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.actor();
    RETURN QUERY SELECT l.code,l.native_name,l.english_name,l.direction FROM i18n.languages l ORDER BY l.code;
END $$;

CREATE FUNCTION i18n.unit(entity uuid,path text,lang text,value text) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE result uuid; fingerprint text:=access.digest(to_jsonb(value));
BEGIN
    INSERT INTO i18n.content_units(entity_id,term_id,field,language,original,digest)
        VALUES(CASE WHEN path<>'term_label' THEN entity END,CASE WHEN path='term_label' THEN entity END,
            path,lang,value,fingerprint) ON CONFLICT DO NOTHING;
    SELECT content_id INTO result FROM i18n.content_units
        WHERE coalesce(entity_id,term_id)=entity AND field=path AND language=lang AND digest=fingerprint AND original=value;
    PERFORM access.check_version(result IS NOT NULL);
    RETURN result;
END $$;

CREATE FUNCTION i18n.require_target(scope uuid,unit uuid) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM FROM i18n.translation_update_requests
        WHERE catalogue_id=scope AND content_id=unit FOR SHARE;
    PERFORM access.check_version(FOUND);
END $$;
