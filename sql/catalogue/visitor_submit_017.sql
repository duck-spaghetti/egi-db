CREATE OR REPLACE FUNCTION api.visitor_submit(p_catalogue uuid,p_request uuid,p_code_digest text,p_form jsonb,p_uploads uuid[])
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(true,p_catalogue); kind text:=p_form->>'kind'; rid uuid;
    hash text:=access.digest(jsonb_build_array(p_code_digest));
    fp text:=access.digest(jsonb_build_array(p_catalogue,p_form,hash,p_uploads));
    entries jsonb:=coalesce(p_form->'entries','[]'); urls jsonb:=coalesce(p_form->'urls','[]');
    contact jsonb:=coalesce(p_form->'private','{}'); msg text:=p_form->>'text';
    lon double precision; lat double precision; prior catalogue.visitor_receipts;
    cfg jsonb; files int:=cardinality(p_uploads); attached int; extra jsonb;
BEGIN
    PERFORM access.check_input(p_catalogue IS NOT NULL AND p_request IS NOT NULL
        AND p_code_digest ~ '^[0-9a-f]{64}$' AND files BETWEEN 0 AND 5
        AND access.shape(p_form,ARRAY['kind'],ARRAY['entries','text','urls','version','binding','lon','lat','private'])
        AND files=(SELECT count(DISTINCT key) FROM unnest(p_uploads) key)
        AND kind IN ('general','listing','new_service') AND (kind='listing' OR NOT p_form ?| ARRAY['version','binding'])
        AND jsonb_typeof(entries)='array' AND jsonb_typeof(urls)='array'
        AND (NOT p_form?'text' OR (jsonb_typeof(p_form->'text')='string' AND length(msg)<=4000))
        AND octet_length(p_form::text)<=131072,'invalid_visitor_form');
    PERFORM access.check_input(jsonb_array_length(urls)<=10 AND NOT EXISTS(
        SELECT FROM jsonb_array_elements(urls) x WHERE jsonb_typeof(x)<>'string' OR length(x#>>'{}')>2048
        OR x#>>'{}' !~* '^https?://[a-z0-9][a-z0-9.-]*(:[0-9]{1,5})?([/?#][^[:space:]]*)?$')
        AND (contact='{}' OR (access.shape(contact,ARRAY['consent'],ARRAY['email','phone','name'])
            AND contact->'consent'='true' AND NOT EXISTS(SELECT FROM jsonb_each(contact-'consent') c
                WHERE jsonb_typeof(c.value)<>'string' OR length(c.value#>>'{}')>320)))
        AND entries::text !~* '"(files?|attachments?|uploads?|base64|descriptor|provenance|public|admitted|ai_allowed|private|contact|visitor_input)"[[:space:]]*:'
        AND (access.has_text(msg) OR urls<>'[]' OR entries<>'[]' OR files>0)
        AND (kind='listing' OR jsonb_array_length(entries)<=1),'invalid_visitor_input');
    PERFORM pg_advisory_xact_lock(hashtextextended(who::text||p_request::text,710));
    SELECT report_id INTO rid FROM catalogue.reports WHERE actor_id=who AND request_key=p_request;
    IF FOUND THEN
        SELECT * INTO prior FROM catalogue.visitor_receipts WHERE report_id=rid;
        PERFORM access.check_version(FOUND AND prior.fingerprint=fp AND prior.code_hash=hash);
        RETURN rid;
    END IF;
    PERFORM pg_advisory_xact_lock(hashtextextended(p_catalogue::text||p_request::text,716));
    PERFORM pg_advisory_xact_lock(hashtextextended(hash,717));
    PERFORM access.check_version(NOT EXISTS(SELECT FROM catalogue.visitor_receipts WHERE code_hash=hash));
    BEGIN
        lon:=(p_form->>'lon')::double precision;
        lat:=(p_form->>'lat')::double precision;
        IF kind='listing' THEN
            PERFORM access.check_input(p_form->>'version' IS NOT NULL,'missing_version');
            PERFORM (p_form->>'version')::uuid,(p_form->>'binding')::uuid;
        END IF;
    EXCEPTION WHEN invalid_text_representation OR numeric_value_out_of_range THEN
        RAISE EXCEPTION 'invalid_visitor_input' USING ERRCODE='22023';
    END;
    extra:=jsonb_strip_nulls(jsonb_build_object('text',msg,'urls',NULLIF(urls,'[]'::jsonb)));
    IF entries='[]' THEN entries:='[{"visitor":true}]'; END IF;
    IF kind='general' THEN
        PERFORM access.check_input(jsonb_typeof(entries->0)='object' AND entries->0<>'{}','invalid_entry');
        INSERT INTO catalogue.reports(actor_id,request_key,request_digest,kind,catalogue_id,point)
            VALUES(who,p_request,fp,kind,p_catalogue,geo.point(lon,lat)) RETURNING report_id INTO rid;
        INSERT INTO catalogue.entries(report_id,ordinal,body) VALUES(rid,1,entries->0);
        IF contact<>'{}' THEN INSERT INTO catalogue.submissions(report_id,details) VALUES(rid,contact); END IF;
    ELSE
        rid:=api.report_submit(p_catalogue,p_request,kind,entries,(p_form->>'version')::uuid,
            (p_form->>'binding')::uuid,lon,lat,contact);
    END IF;
    IF extra<>'{}' THEN
        UPDATE catalogue.entries SET body=body||jsonb_build_object('visitor_input',extra)
            WHERE report_id=rid AND ordinal=1;
    END IF;
    INSERT INTO catalogue.visitor_receipts(report_id,code_hash,fingerprint) VALUES(rid,hash,fp);
    IF files>0 THEN
        SELECT settings INTO cfg FROM catalogue.visitor_settings WHERE catalogue_id=p_catalogue;
        PERFORM access.authorize((cfg->>'attachments')::boolean);
        PERFORM FROM sources.visitor_uploads WHERE catalogue_id=p_catalogue AND request_key=p_request
            AND upload_id=ANY(p_uploads) ORDER BY slot FOR UPDATE;
        PERFORM access.check_input(files<=(cfg->>'max_files')::int AND
            -- visitor_limits locked the current policy on report insertion.
            (SELECT max(slot)<=(cfg->>'max_files')::int
               AND sum((file_info->>'size')::bigint)<=(cfg->>'total_bytes')::int
               AND max((file_info->>'size')::bigint)<=(cfg->>'max_bytes')::int FROM sources.visitor_uploads
               WHERE catalogue_id=p_catalogue AND request_key=p_request AND upload_id=ANY(p_uploads)),
            'invalid_file_set');
        UPDATE sources.visitor_uploads SET report_id=rid WHERE upload_id=ANY(p_uploads)
            AND catalogue_id=p_catalogue AND request_key=p_request AND state='clean' AND report_id IS NULL
            AND created_at>clock_timestamp()-interval '24 hours';
        GET DIAGNOSTICS attached=ROW_COUNT;
        IF attached<>files THEN
            RAISE EXCEPTION 'incomplete_uploads' USING ERRCODE='55000';
        END IF;
    END IF;
    RETURN rid;
END $$;
