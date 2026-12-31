-- One immutable decision links the original entry to its initial working
-- version. Follow the item identity across edits, trash and restoration.
ALTER TABLE catalogue.decisions DROP CONSTRAINT decisions_action_check;
ALTER TABLE catalogue.decisions ADD CONSTRAINT decisions_action_check CHECK(action IN
    ('defer','resume','dismiss','accept','resolve','reopen','relocate','correction','applied','cancelled','prepare'));
CREATE UNIQUE INDEX one_preparation_per_report ON catalogue.decisions(report_id) WHERE action='prepare';
CREATE VIEW catalogue.prepared_reports WITH (security_barrier=true) AS
    SELECT d.report_id,r.catalogue_id,v.preparation_id,v.item_id,e.accepted_version
    FROM catalogue.decisions d JOIN catalogue.reports r USING(report_id)
        JOIN catalogue.entries e USING(report_id,entry_id)
        JOIN catalogue.corrections k USING(decision_id)
        JOIN preparation.item_versions v ON v.item_version=k.item_version
    WHERE d.action='prepare';
COMMENT ON VIEW catalogue.prepared_reports IS 'Single private working item linked to a submitted service by the preparation decision.';
COMMENT ON COLUMN catalogue.prepared_reports.report_id IS 'Immutable report of origin.';
COMMENT ON COLUMN catalogue.prepared_reports.catalogue_id IS 'Only catalogue allowed to review and adopt the working item.';
COMMENT ON COLUMN catalogue.prepared_reports.preparation_id IS 'Private workspace created by the moderator.';
COMMENT ON COLUMN catalogue.prepared_reports.item_id IS 'Stable working service, distinct from the original intake draft.';
COMMENT ON COLUMN catalogue.prepared_reports.accepted_version IS 'Exact reviewed pin or null until final acceptance.';

CREATE FUNCTION api.report_prepare(p_catalogue uuid,p_report uuid,p_entry uuid,p_expected bigint,
    p_request uuid,p_reason text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE r catalogue.reports:=catalogue.report_access(p_catalogue,p_report,true);
    who uuid:=access.actor(true,p_catalogue); entry catalogue.entries; prior catalogue.decisions;
    pid uuid; item jsonb; receipt jsonb; decision uuid; name text; fingerprint text;
BEGIN
    PERFORM access.authorize(r.catalogue_id=p_catalogue AND r.kind='new_service');
    SELECT * INTO entry FROM catalogue.entries WHERE report_id=p_report AND entry_id=p_entry;
    PERFORM access.authorize(FOUND);
    PERFORM access.check_input(p_request IS NOT NULL AND access.has_text(p_reason),'invalid_preparation_request');
    fingerprint:=access.digest(jsonb_build_array(p_catalogue,p_report,p_entry,p_expected,p_request,p_reason));
    SELECT * INTO prior FROM catalogue.decisions WHERE report_id=p_report AND action='prepare';
    IF FOUND THEN
        pid:=(prior.details->>'preparation_id')::uuid;
        PERFORM access.authorize(prior.actor_id=who AND preparation.live(pid)
            AND access.allowed(who,'preparation',pid,'read'));
        PERFORM access.check_version(prior.details->>'request_digest'=fingerprint);
        RETURN prior.details-'request_digest';
    END IF;
    PERFORM access.check_version(r.revision=p_expected AND entry.state='open'
        AND NOT EXISTS(SELECT FROM catalogue.decisions WHERE report_id=p_report AND action='accept'));
    name:=left(coalesce(nullif(btrim(entry.body->>'name'),''),'Segnalazione '||p_report::text),200);
    pid:=preparation.create_private(who,gen_random_uuid(),name,NULL,NULL);
    item:=preparation.write_item(pid,who,jsonb_build_object('key',p_report::text,'kind','service',
        'state','partial','expected',NULL,'body',entry.body),p_reason,'intake');
    PERFORM preparation.note(pid,who,'intake',p_reason,
        item||jsonb_build_object('report_id',p_report,'original_version',r.item_version));
    receipt:=item||jsonb_build_object('preparation_id',pid,'revision',1,'report_revision',r.revision+1);
    decision:=catalogue.report_log(r,p_entry,who,'prepare',p_reason,
        receipt||jsonb_build_object('request_digest',fingerprint));
    INSERT INTO catalogue.corrections(decision_id,item_version) VALUES(decision,(item->>'item_version')::uuid);
    RETURN receipt;
END $$;
COMMENT ON FUNCTION api.report_prepare IS 'Open a single private workspace for a submitted service without accepting a version or publishing it.';
GRANT EXECUTE ON FUNCTION api.report_prepare TO egi_app_editor;
