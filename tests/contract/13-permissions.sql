-- Explicit allowlist. Keep changes to any actor's surface reviewable here.
BEGIN;
CREATE TEMP TABLE expected (group_name name PRIMARY KEY, login name UNIQUE, routines text[] NOT NULL);
INSERT INTO expected VALUES
    ('egi_app_editor','fixture_editor',ARRAY[
        'activity','address_lookup','address_status','address_suggest',
        'adoption_apply','adoption_cancel','adoption_preview','adoption_resolve',
        'adoption_stage','ai_budget','ai_cancel','ai_read',
        'ai_request','ai_select','automation_grant','calendar_publish',
        'calendars','catalogue_check','catalogue_create','catalogue_detail',
        'catalogue_export','catalogue_facets','catalogue_field_evidence','catalogue_header',
        'catalogue_history','catalogue_lineage','catalogue_opening','catalogue_overview',
        'catalogue_rows','catalogue_settings','catalogue_snapshot','catalogue_supplements',
        'catalogues','contact_protect','contact_resolve','contributions',
        'create_account','deactivate_account','edition_receipts','edition_seal',
        'edition_value','evidence_read','evidence_suppress','hsds_rows',
        'intake_setting','languages','list_accounts','list_sessions',
        'position_impacts','position_observe','position_request','position_review',
        'preparation_compare','preparation_create','preparation_freeze','preparation_history',
        'preparation_ingest','preparation_inputs','preparation_link','preparation_list',
        'preparation_original','preparation_passage','preparation_read','preparation_recover',
        'preparation_recovery_preview','preparation_relate','preparation_relations','preparation_run',
        'preparation_rename','preparation_save','preparation_trash','public_sequence','register_language',
        'registry_begin','reinstate_listing','reissue_invitation','release_activate',
        'release_compare','release_freeze','release_history','release_review',
        'report_action','report_detail','report_inbox','report_prepare','report_relocate',
        'report_submit','revise_listing','revoke_session','service_area',
        'set_grants','source_admit','source_list','source_register',
        'sync_history','territories','territory_save','translation_propose',
        'translation_publish','translation_review','translation_worklist','verify_listing',
        'verify_session','visibility_set','vocabulary_axes','vocabulary_mapping',
        'vocabulary_terms','withdraw_listing','withdrawal_status']),
    ('egi_session_broker','fixture_broker',ARRAY[
        'accept_invitation','close_session','oidc_account','open_session',
        'password_material','read_invitation']),
    ('egi_map_reader','fixture_map',ARRAY[
        'address_lookup','address_status','address_suggest','catalogue_check',
        'catalogue_detail','catalogue_export','catalogue_facets','catalogue_header',
        'catalogue_opening','catalogue_rows','catalogue_snapshot','catalogue_supplements',
        'catalogues','hsds_rows','languages','public_sequence',
        'territories']),
    ('egi_intake','fixture_submitter',ARRAY[
        'intake_setting','report_submit']),
    ('egi_importer','fixture_importer',ARRAY[
        'address_lookup','address_status','address_suggest','adoption_apply',
        'adoption_preview','adoption_stage','calendars','catalogue_overview',
        'contributions','edition_receipts','edition_seal','edition_value',
        'evidence_read','languages','position_observe','position_request',
        'preparation_compare','preparation_create','preparation_freeze','preparation_history',
        'preparation_ingest','preparation_inputs','preparation_link','preparation_list',
        'preparation_original','preparation_passage','preparation_read','preparation_relate',
        'preparation_relations','preparation_run','release_activate','release_compare',
        'release_freeze','release_history','release_review','source_list',
        'source_register','sync_confirm','sync_history','sync_stage',
        'territories','vocabulary_axes','vocabulary_mapping','vocabulary_terms',
        'withdrawal_status']),
    ('egi_reference_writer','fixture_reference',ARRAY[
        'address_activate','address_begin','address_load_civics','address_load_streets',
        'address_lookup','address_status','address_suggest','calendar_publish',
        'calendars','languages','register_language','territories',
        'territory_save','translation_propose','translation_publish','translation_review',
        'translation_worklist','vocabulary_axes','vocabulary_mapping','vocabulary_release',
        'vocabulary_terms']),
    ('egi_evidence_writer','fixture_evidence',ARRAY[
        'evidence_alias','evidence_begin','evidence_finish','evidence_read',
        'evidence_status','evidence_step','evidence_suppress','evidence_use',
        'registry_begin','source_list','source_register']),
    ('egi_evidence_backup','fixture_backup',ARRAY[
        'backup_begin','backup_finish','backup_manifest','registry_ack',
        'registry_export','restore_close','restore_open','retention_plan']),
    ('egi_ai_worker','fixture_worker',ARRAY[
        'ai_claim','ai_dispatch','ai_fail','ai_finish',
        'ai_heartbeat']),
    ('egi_maintenance','fixture_ops',ARRAY[
        'ai_budget','ai_configure','ai_reconcile','maintenance_sweep',
        'operations_queue','registry_begin','retention_plan','role_audit']),
    ('egi_transport_loader','fixture_load',ARRAY[
        'transport_append','transport_begin_load','transport_finish','transport_version']),
    ('egi_transport_reader','fixture_read',ARRAY[
        'transport_departures','transport_trip_patterns','transport_version']);
UPDATE expected SET routines=array_append(routines,'adapter_baseline');
UPDATE expected SET routines=routines||ARRAY['visitor_policy','visitor_submit','visitor_status'] WHERE group_name='egi_intake';
UPDATE expected SET routines=routines||ARRAY['visitor_policy','visitor_configure','visitor_route','visitor_evidence','visitor_admit'] WHERE group_name='egi_app_editor';
UPDATE expected SET routines=routines||ARRAY['visitor_upload_begin','visitor_upload_finish','visitor_disposal','visitor_disposed'] WHERE group_name='egi_evidence_writer';
UPDATE expected SET routines=routines||ARRAY['visitor_cleanup'] WHERE group_name='egi_maintenance';
DO $$
DECLARE m record; p record; visible boolean; applications text[]:=ARRAY[
    'api','access','transports','sources','cards','preparation','ai','geo','taxonomy','i18n','catalogue','hsds'];
BEGIN
    IF (SELECT count(*) FROM pg_proc WHERE pronamespace='api'::regnamespace)<>165 THEN
        RAISE EXCEPTION 'Unexpected routine count';
    END IF;
    FOR m IN SELECT * FROM expected LOOP
        IF NOT pg_has_role(m.login,m.group_name,'USAGE') OR NOT has_schema_privilege(m.login,'api','USAGE')
            OR EXISTS(SELECT FROM unnest(m.routines) r WHERE to_regproc('api.'||r) IS NULL) THEN
            RAISE EXCEPTION 'Missing login or interface for %',m.login;
        END IF;
        IF EXISTS(SELECT FROM pg_namespace n WHERE n.nspname=ANY(applications)
                AND (has_schema_privilege(m.login,n.oid,'CREATE')
                    OR (n.nspname<>'api' AND has_schema_privilege(m.login,n.oid,'USAGE'))))
            OR EXISTS(SELECT FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
                WHERE n.nspname=ANY(applications) AND c.relkind IN ('v','m','r','p')
                AND has_table_privilege(m.login,c.oid,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER'))
            OR EXISTS(SELECT FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
                WHERE n.nspname=ANY(applications) AND c.relkind='S'
                AND CASE WHEN c.relkind='S' THEN has_sequence_privilege(m.login,c.oid,'SELECT,UPDATE,USAGE') END) THEN
            RAISE EXCEPTION 'Direct private access for %',m.login;
        END IF;
        FOR p IN SELECT p1.oid,p1.proname,n.nspname FROM pg_proc p1 JOIN pg_namespace n ON n.oid=p1.pronamespace
            WHERE n.nspname=ANY(applications) LOOP
            visible:=p.nspname='api' AND p.proname=ANY(m.routines);
            IF has_function_privilege(m.login,p.oid,'EXECUTE')<>visible
                OR has_function_privilege(m.group_name,p.oid,'EXECUTE')<>visible THEN
                RAISE EXCEPTION 'Unexpected EXECUTE for % on %.%',m.login,p.nspname,p.proname;
            END IF;
        END LOOP;
    END LOOP;
END $$;
-- Also exercise denial through SQL resolution for every public signature.
SET LOCAL SESSION AUTHORIZATION fixture_denied;
DO $$
DECLARE proc record; denied int:=0;
BEGIN
    FOR proc IN SELECT proname,pronargs FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
        WHERE n.nspname='api' LOOP
        BEGIN
            EXECUTE format('SELECT api.%I(%s)',proc.proname,
                array_to_string(array_fill('NULL'::text,ARRAY[proc.pronargs]),','));
            RAISE EXCEPTION 'Unauthorized function %',proc.proname;
        EXCEPTION WHEN insufficient_privilege THEN denied:=denied+1;
        END;
    END LOOP;
    IF denied<>165 THEN RAISE EXCEPTION 'Missing denial coverage'; END IF;
END $$;
ROLLBACK;
