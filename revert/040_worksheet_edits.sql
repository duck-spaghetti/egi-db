BEGIN;
DO $$ BEGIN IF EXISTS(SELECT FROM preparation.worksheet_rows) OR EXISTS(SELECT FROM preparation.mapping_versions) THEN
 RAISE EXCEPTION 'worksheet_data_exist'; END IF; END $$;
DROP FUNCTION preparation.list_worksheet_analyses(uuid,uuid),preparation.enqueue_worksheet_analysis(uuid,uuid,jsonb),preparation.read_worksheet_analysis(uuid,uuid,jsonb),
 preparation.claim_worksheet_analysis(),preparation.finish_worksheet_analysis_job(uuid,uuid,jsonb);
DROP TABLE preparation.worksheet_analysis;
DROP TRIGGER seed_new_worksheet ON preparation.edition_work;
DROP FUNCTION preparation.read_worksheet(uuid,integer,integer),preparation.add_worksheet_row(uuid,uuid,integer,uuid),
 preparation.save_worksheet_rows(uuid,jsonb,uuid),preparation.preview_remap(uuid,jsonb,jsonb),preparation.apply_remap(uuid,uuid,jsonb,jsonb,uuid),
 preparation.read_worksheet_draft_source(uuid,uuid,uuid,text),preparation.record_worksheet_proposals(uuid,uuid,jsonb),
 preparation.apply_worksheet_proposal(uuid,uuid,uuid),preparation.worksheet_proposal_current(uuid,preparation.worksheet_proposals),
 preparation.remap_worksheet(uuid,uuid,jsonb,jsonb,uuid,boolean),preparation.worksheet_result(uuid,jsonb),
 preparation.worksheet_row(uuid,uuid),preparation.worksheet_version(preparation.worksheet_rows,jsonb,boolean,text),
 preparation.worksheet_valid_quote(text,jsonb),preparation.worksheet_cell(jsonb,jsonb,jsonb,boolean,text),preparation.worksheet_summary(uuid),
 preparation.seed_new_worksheet(),preparation.seed_worksheet(uuid);
DROP TABLE preparation.worksheet_proposals,preparation.mapping_versions,preparation.worksheet_versions,preparation.worksheet_rows;
COMMIT;
