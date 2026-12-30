-- Ordinary evidence writers may extract an admitted original but cannot
-- originate content in the reserved source via the generic upload API.
CREATE FUNCTION sources.check_visitor_origin() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF NEW.operation='original' AND NEW.status<>'complete' THEN
        PERFORM access.authorize(NOT EXISTS(SELECT FROM catalogue.visitor_settings WHERE source_id=NEW.source_id));
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER reserved_origin BEFORE INSERT ON sources.intents
    FOR EACH ROW EXECUTE FUNCTION sources.check_visitor_origin();

CREATE FUNCTION sources.check_visitor_key() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF NEW.object_key LIKE 'visitor/%' THEN
        PERFORM access.authorize(EXISTS(SELECT FROM sources.visitor_uploads u
            JOIN sources.acquisitions a USING(acquisition_id)
            WHERE u.state='admitted' AND a.content_id=NEW.content_id
              AND u.descriptor->>'key'=NEW.object_key AND u.descriptor->>'bucket'=NEW.bucket
              AND u.descriptor->>'region'=NEW.region));
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER reserved_key BEFORE INSERT ON sources.storage_locations
    FOR EACH ROW EXECUTE FUNCTION sources.check_visitor_key();

CREATE FUNCTION sources.visitor_writer(cid uuid) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE origin uuid;
BEGIN
    SELECT source_id INTO origin FROM catalogue.visitor_settings WHERE catalogue_id=cid;
    PERFORM access.need('source',origin,'edit');
    RETURN access.need('source',origin,'evidence');
END $$;

CREATE FUNCTION api.visitor_upload_begin(p_catalogue uuid,p_request uuid,p_slot integer,p_file jsonb)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=sources.visitor_writer(p_catalogue); u sources.visitor_uploads; cfg jsonb;
BEGIN
    PERFORM access.check_input(p_request IS NOT NULL AND p_slot BETWEEN 1 AND 5
        AND access.shape(p_file,ARRAY['sha256','size','media_type'])
        AND jsonb_typeof(p_file->'sha256')='string' AND p_file->>'sha256' ~ '^[0-9a-f]{64}$'
        AND jsonb_typeof(p_file->'size')='number' AND p_file->>'size' ~ '^[1-9][0-9]{0,6}$'
        AND p_file->>'media_type' IN ('application/pdf','image/jpeg','image/png','image/webp'),'invalid_upload');
    PERFORM pg_advisory_xact_lock(hashtextextended(p_catalogue::text||p_request::text,716));
    SELECT * INTO u FROM sources.visitor_uploads
        WHERE catalogue_id=p_catalogue AND request_key=p_request AND slot=p_slot;
    IF FOUND THEN
        PERFORM access.authorize(u.writer=who);
        PERFORM access.check_version(u.report_id IS NOT NULL OR u.created_at>clock_timestamp()-interval '24 hours');
        PERFORM access.check_version(u.file_info=p_file AND u.state IN ('pending','clean','admitted'));
        RETURN u.upload_id;
    END IF;
    cfg:=catalogue.visitor_limits(p_catalogue,'attachments');
    PERFORM access.check_input(p_slot<=(cfg->>'max_files')::int AND (p_file->>'size')::int<=(cfg->>'max_bytes')::int
        AND (SELECT coalesce(sum((file_info->>'size')::int),0) FROM sources.visitor_uploads
            WHERE catalogue_id=p_catalogue AND request_key=p_request)+(p_file->>'size')::int
            <=(cfg->>'total_bytes')::int,'upload_limits');
    INSERT INTO sources.visitor_uploads(catalogue_id,writer,request_key,slot,file_info)
        VALUES(p_catalogue,who,p_request,p_slot,p_file) RETURNING upload_id INTO u.upload_id;
    RETURN u.upload_id;
END $$;

CREATE FUNCTION api.visitor_upload_finish(p_upload uuid,p_descriptor jsonb,p_verdict text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE u sources.visitor_uploads;
BEGIN
    SELECT * INTO u FROM sources.visitor_uploads WHERE upload_id=p_upload FOR UPDATE;
    PERFORM access.authorize(FOUND AND u.writer=sources.visitor_writer(u.catalogue_id));
    PERFORM access.check_input(u.origin_xid<>pg_current_xact_id() AND p_verdict IN ('clean','rejected'),
        'commit_intent_first');
    PERFORM sources.validate_descriptor(p_descriptor);
    PERFORM access.check_input(p_descriptor->>'key'='visitor/'||p_upload::text,'invalid_visitor_key');
    IF u.state='pending' THEN
        PERFORM access.check_version(u.created_at>clock_timestamp()-interval '24 hours');
        IF (p_descriptor-ARRAY['region','bucket','key']) IS DISTINCT FROM u.file_info THEN
            RAISE EXCEPTION 'capture_mismatch' USING ERRCODE='22000';
        END IF;
        PERFORM access.check_version(NOT EXISTS(SELECT FROM sources.storage_locations
            WHERE region=p_descriptor->>'region' AND bucket=p_descriptor->>'bucket'
                AND object_key=p_descriptor->>'key'));
        UPDATE sources.visitor_uploads SET state=p_verdict,descriptor=p_descriptor WHERE upload_id=p_upload;
    ELSE
        PERFORM access.check_version(u.descriptor=p_descriptor AND
            (u.state=p_verdict OR (u.state='admitted' AND p_verdict='clean')));
    END IF;
    RETURN jsonb_build_object('upload_id',p_upload,'state',p_verdict);
END $$;
