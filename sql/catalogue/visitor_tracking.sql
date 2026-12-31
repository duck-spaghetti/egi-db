CREATE FUNCTION catalogue.visitor_closed() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE v catalogue.visitor_receipts; ended boolean;
BEGIN
    SELECT * INTO v FROM catalogue.visitor_receipts WHERE report_id=NEW.report_id OR linked_report=NEW.report_id
        FOR UPDATE;
    IF NOT FOUND THEN RETURN NULL; END IF;
    SELECT bool_and(state NOT IN ('open','deferred')) INTO ended
        FROM catalogue.entries WHERE report_id IN (v.report_id,v.linked_report);
    IF NOT ended AND v.closed_at IS NOT NULL THEN
        UPDATE sources.visitor_uploads SET state='disposal' WHERE report_id=v.report_id
            AND state='clean' AND v.closed_at<=clock_timestamp()-interval '30 days';
    END IF;
    UPDATE catalogue.visitor_receipts SET
        code_hash=CASE WHEN closed_at<=clock_timestamp()-interval '90 days' THEN NULL ELSE code_hash END,
        closed_at=CASE WHEN ended THEN coalesce(closed_at,clock_timestamp()) END
        WHERE report_id=v.report_id;
    RETURN NULL;
END $$;
CREATE TRIGGER visitor_closure AFTER UPDATE OF state ON catalogue.entries
    FOR EACH ROW EXECUTE FUNCTION catalogue.visitor_closed();

CREATE FUNCTION api.visitor_status(p_code_digest text) RETURNS text
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE v catalogue.visitor_receipts;
BEGIN
    PERFORM access.machine();
    SELECT * INTO v FROM catalogue.visitor_receipts WHERE code_hash=access.digest(jsonb_build_array(p_code_digest))
        AND (closed_at IS NULL OR closed_at>clock_timestamp()-interval '90 days');
    PERFORM access.authorize(FOUND);
    IF v.closed_at IS NOT NULL THEN
        IF EXISTS(SELECT FROM catalogue.entries WHERE report_id=coalesce(v.linked_report,v.report_id)
            AND state IN ('accepted','resolved')) THEN RETURN 'accepted'; END IF;
        RETURN 'archived';
    END IF;
    IF EXISTS(SELECT FROM catalogue.decisions WHERE report_id=v.report_id AND entry_id IS NOT NULL)
        THEN RETURN 'reviewing'; END IF;
    RETURN 'received';
END $$;

CREATE FUNCTION api.visitor_route(p_catalogue uuid,p_report uuid,p_expected bigint,p_request uuid,
    p_target jsonb,p_reason text) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE r catalogue.reports:=catalogue.report_access(p_catalogue,p_report,true);
    v catalogue.visitor_receipts; child uuid; entry uuid;
    fp text:=access.digest(jsonb_build_array(p_target,p_reason));
BEGIN
    SELECT * INTO v FROM catalogue.visitor_receipts WHERE report_id=p_report FOR UPDATE;
    PERFORM access.check_input(FOUND AND r.kind='general' AND p_request IS NOT NULL
        AND access.shape(p_target,ARRAY['kind','entries'],ARRAY['version','binding'])
        AND p_target->>'kind' IN ('listing','new_service'),'invalid_destination');
    IF v.linked_report IS NOT NULL THEN
        PERFORM access.check_version(v.route_key=p_request AND v.route_digest=fp);
        RETURN v.linked_report;
    END IF;
    SELECT entry_id INTO entry FROM catalogue.entries WHERE report_id=p_report AND state='open';
    PERFORM access.check_version(FOUND AND r.revision=p_expected);
    child:=api.report_submit(p_catalogue,gen_random_uuid(),p_target->>'kind',p_target->'entries',
        (p_target->>'version')::uuid,(p_target->>'binding')::uuid,public.ST_X(r.point),public.ST_Y(r.point));
    UPDATE catalogue.visitor_receipts SET linked_report=child,route_key=p_request,route_digest=fp
        WHERE report_id=p_report;
    PERFORM api.report_action(p_catalogue,p_report,entry,p_expected,'resolve',p_reason);
    RETURN child;
END $$;
