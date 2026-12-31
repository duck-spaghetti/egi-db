CREATE FUNCTION api.visitor_cleanup(p_batch integer,p_apply boolean) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE ids uuid[]; codes uuid[]; contacts uuid[];
BEGIN
    PERFORM access.machine();
    PERFORM access.require_write();
    PERFORM access.check_input(p_batch BETWEEN 1 AND 10000 AND p_apply IS NOT NULL,'invalid_batch');
    codes:=ARRAY(SELECT report_id FROM catalogue.visitor_receipts
        WHERE code_hash IS NOT NULL AND closed_at<=statement_timestamp()-interval '90 days'
        ORDER BY closed_at LIMIT p_batch FOR UPDATE SKIP LOCKED);
    contacts:=ARRAY(SELECT report_id FROM catalogue.submissions WHERE expires_at<=statement_timestamp()
        ORDER BY expires_at LIMIT p_batch FOR UPDATE SKIP LOCKED);
    ids:=ARRAY(SELECT u.upload_id FROM sources.visitor_uploads u
        LEFT JOIN catalogue.visitor_receipts v USING(report_id)
        WHERE u.state IN ('pending','clean','rejected') AND
            ((u.report_id IS NULL AND u.created_at<=statement_timestamp()-interval '24 hours')
             OR v.closed_at<=statement_timestamp()-interval '30 days')
        ORDER BY u.created_at LIMIT p_batch FOR UPDATE OF u SKIP LOCKED);
    IF p_apply THEN
        UPDATE catalogue.visitor_receipts SET code_hash=NULL WHERE report_id=ANY(codes);
        DELETE FROM catalogue.submissions WHERE report_id=ANY(contacts);
        UPDATE sources.visitor_uploads SET state='disposal' WHERE upload_id=ANY(ids);
    END IF;
    RETURN jsonb_build_object('applied',p_apply,'codes',cardinality(codes),
        'contacts',cardinality(contacts),'uploads',cardinality(ids));
END $$;

CREATE FUNCTION api.visitor_disposal(p_batch integer) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.machine();
BEGIN
    PERFORM access.check_input(p_batch BETWEEN 1 AND 10000,'invalid_batch');
    RETURN QUERY SELECT jsonb_build_object('upload_id',u.upload_id,'key','visitor/'||u.upload_id::text,
        'region',u.descriptor->'region','bucket',u.descriptor->'bucket')
        FROM sources.visitor_uploads u JOIN catalogue.visitor_settings s USING(catalogue_id)
        WHERE u.state='disposal' AND u.writer=who AND access.allowed(who,'source',s.source_id,'edit')
          AND access.allowed(who,'source',s.source_id,'evidence')
          AND NOT EXISTS(SELECT FROM sources.storage_locations WHERE object_key='visitor/'||u.upload_id::text)
        ORDER BY u.created_at,u.upload_id LIMIT p_batch;
END $$;

CREATE FUNCTION api.visitor_disposed(p_upload uuid,p_receipt jsonb) RETURNS boolean
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE u sources.visitor_uploads;
BEGIN
    SELECT * INTO u FROM sources.visitor_uploads WHERE upload_id=p_upload FOR UPDATE;
    PERFORM access.authorize(FOUND AND u.writer=sources.visitor_writer(u.catalogue_id));
    PERFORM access.check_input(access.shape(p_receipt,ARRAY['key','verified_absent'])
        AND p_receipt->>'key'='visitor/'||p_upload::text AND p_receipt->'verified_absent'='true','invalid_disposal');
    IF u.state='disposed' THEN
        PERFORM access.check_version(u.disposal_digest=access.digest(p_receipt));
        RETURN true;
    END IF;
    PERFORM access.check_version(u.state='disposal' AND NOT EXISTS(
        SELECT FROM sources.storage_locations WHERE object_key=p_receipt->>'key'));
    UPDATE sources.visitor_uploads SET state='disposed',descriptor=NULL,file_info=NULL,
        disposal_digest=access.digest(p_receipt) WHERE upload_id=p_upload;
    RETURN true;
END $$;

-- A restored snapshot is not independent proof that a temporary object
-- still exists or that the visitor retains the tracking capability.
CREATE FUNCTION catalogue.isolate_visitor_restore() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    UPDATE catalogue.visitor_receipts SET code_hash=NULL WHERE code_hash IS NOT NULL;
    UPDATE sources.visitor_uploads SET state='quarantined'
        WHERE state NOT IN ('admitted','disposed','quarantined');
    RETURN NULL;
END $$;
CREATE TRIGGER isolate_visitors AFTER UPDATE OF opened_at ON access.restore_gate
    FOR EACH ROW WHEN (NEW.opened_at IS NOT NULL AND OLD.opened_at IS NULL)
    EXECUTE FUNCTION catalogue.isolate_visitor_restore();
