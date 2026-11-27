-- Actual worksheet calls with one multiline CSV record and one nested JSON object.
\set keep_m1_transaction 1
\ir 46-edition-receipts.sql
SET LOCAL SESSION AUTHORIZATION egi_m1_editor;
SELECT preparation.register_edition(:'ws',gen_random_uuid(),:'manifest',ARRAY[convert_to(:'csv','UTF8'),convert_to(:'js','UTF8')],:'ix') AS fresh \gset
SELECT :'fresh'::jsonb->>'edition_id' AS ed, :'fresh'::jsonb#>>'{members,0,index_id}' AS csv_index,
 :'fresh'::jsonb#>>'{members,1,index_id}' AS json_index \gset
SELECT preparation.read_worksheet(:'ed') AS page \gset
SELECT pg_temp.assert_true(:'page'::jsonb->>'total'='2' AND :'page'::jsonb#>>'{rows,0,record_no}'='1','header excluded with ordinals intact');
SELECT :'page'::jsonb#>>'{rows,0,row_id}' AS cr, :'page'::jsonb#>>'{rows,0,head}' AS ch,
 :'page'::jsonb#>>'{rows,1,row_id}' AS jr, :'page'::jsonb#>>'{rows,1,head}' AS jh \gset
SELECT jsonb_build_object('edition_id',:'ed','index_id',:'csv_index','fields','{"name":{"column":0}}'::jsonb) AS cm,
 jsonb_build_object(:'cr',:'ch') AS csel,gen_random_uuid() AS key \gset
SELECT preparation.preview_remap(:'ws',:'cm',:'csel') AS preview \gset
SELECT pg_temp.assert_true(:'preview'::jsonb#>>'{rows,0,cells,name,value}'='1' AND (preparation.read_worksheet(:'ed')#>'{rows,0,cells}')='{}','preview leaves row unchanged');
SELECT preparation.apply_remap(:'ws',NULL,:'csel',:'cm',:'key') AS mapped \gset
SELECT pg_temp.assert_true(preparation.apply_remap(:'ws',NULL,:'csel',:'cm',:'key')=:'mapped'::jsonb,'replay original mapping');
SELECT :'mapped'::jsonb->>'mapping_version' AS mv, :'mapped'::jsonb#>>'{rows,0,head}' AS ch, :'mapped'::jsonb#>>'{rows,0,cells,name,original_locator_id}' AS cl \gset
SELECT jsonb_build_array(jsonb_build_object('row_id',:'cr','expected_head',:'ch','selected',true,'cells',
 jsonb_build_object('name',jsonb_build_object('value',E'a\n"b"','reason','readable name')))) AS fix, gen_random_uuid() AS fixkey \gset
SELECT preparation.save_worksheet_rows(:'ws',:'fix',:'fixkey') AS saved \gset
SELECT :'saved'::jsonb#>>'{rows,0,head}' AS ch \gset
SELECT jsonb_set(:'cm','{fields,name,column}','1') AS cm2 \gset
SELECT preparation.apply_remap(:'ws',:'mv',jsonb_build_object(:'cr',:'ch'),:'cm2',gen_random_uuid()) AS agreement \gset
SELECT pg_temp.assert_true(:'agreement'::jsonb#>>'{rows,0,cells,name,original_locator_id}'=:'cl' AND :'agreement'::jsonb#>>'{rows,0,cells,name,conflict}'='false','corroboration preserves original');
SELECT preparation.apply_remap(:'ws',(:'agreement'::jsonb->>'mapping_version')::uuid,jsonb_build_object(:'cr',:'agreement'::jsonb#>>'{rows,0,head}'),:'cm',gen_random_uuid()) AS conflict \gset
SELECT pg_temp.assert_true(:'conflict'::jsonb#>>'{rows,0,cells,name,value}'=E'a\n"b"' AND :'conflict'::jsonb#>>'{rows,0,cells,name,conflict}'='true','discordance preserves manual edit');
SELECT pg_temp.assert_true(preparation.save_worksheet_rows(:'ws',:'fix',:'fixkey')=:'saved'::jsonb,'receipt replays exact row');
SELECT pg_temp.expect_error(format('SELECT preparation.save_worksheet_rows(%L,%L,gen_random_uuid())',:'ws',:'fix'),'40001','worksheet_head_conflict');
SELECT jsonb_build_object('edition_id',:'ed','index_id',:'json_index','fields','{"schedules":{"relative_path":["courses",0,"hours"]}}'::jsonb) AS jmapp \gset
SELECT preparation.apply_remap(:'ws',(:'conflict'::jsonb->>'mapping_version')::uuid,jsonb_build_object(:'jr',:'jh'),:'jmapp',gen_random_uuid()) AS jmapped \gset
SELECT pg_temp.assert_true(:'jmapped'::jsonb#>>'{rows,0,cells,schedules,value}'='10','nested mapping');
SELECT preparation.save_worksheet_rows(:'ws',jsonb_build_array(jsonb_build_object('row_id',:'jr','expected_head',:'jmapped'::jsonb#>>'{rows,0,head}','selected',true)),gen_random_uuid()) AS checked \gset
SELECT preparation.read_worksheet_draft_source(:'ws',:'jr',(:'checked'::jsonb#>>'{rows,0,head}')::uuid,'schedules') AS slot \gset
SELECT pg_temp.assert_true(:'slot'::jsonb->>'text'='10','eligible projected original');
SELECT jsonb_build_array(jsonb_build_object('row_id',:'jr','expected_head',:'slot'::jsonb->'head','field','schedules','value','10',
 'locator_id',:'slot'::jsonb->'locator_id','context_heads',:'slot'::jsonb->'context_heads')) AS props,gen_random_uuid() AS pkey \gset
SELECT preparation.record_worksheet_proposals(:'ws',:'pkey',:'props') AS received \gset
SELECT :'received'::jsonb#>>'{proposals,0,proposal_id}' AS pid \gset
SELECT preparation.save_worksheet_rows(:'ws',jsonb_build_array(jsonb_build_object('row_id',:'jr','expected_head',:'slot'::jsonb->'head','cells','{"note":{"value":"unrelated"}}'::jsonb)),gen_random_uuid());
SELECT pg_temp.assert_true(preparation.apply_worksheet_proposal(:'ws',:'pid',gen_random_uuid())->>'status'='applied','unrelated field permits application');
SELECT pg_temp.assert_true(preparation.record_worksheet_proposals(:'ws',:'pkey',:'props')=:'received'::jsonb,'proposal recording replay before stale check');
SELECT preparation.read_worksheet(:'ed') AS page \gset
SELECT preparation.read_worksheet_draft_source(:'ws',:'jr',(:'page'::jsonb#>>'{rows,1,head}')::uuid,'schedules') AS later \gset
SELECT preparation.save_worksheet_rows(:'ws',jsonb_build_array(jsonb_build_object('row_id',:'jr','expected_head',:'later'::jsonb->'head','cells','{"course":{"value":"Pre-A1"}}'::jsonb)),gen_random_uuid());
SELECT pg_temp.assert_true(preparation.record_worksheet_proposals(:'ws',gen_random_uuid(),
 jsonb_set(jsonb_set(:'props','{0,expected_head}',:'later'::jsonb->'head'),'{0,context_heads}',:'later'::jsonb->'context_heads'))#>>'{proposals,0,status}'='stale','context change scopes staleness');
SELECT preparation.add_worksheet_row(:'ed',:'json_index',0,gen_random_uuid()) AS added \gset
SELECT preparation.save_worksheet_rows(:'ws',jsonb_build_array(jsonb_build_object('row_id',:'cr','expected_head',:'conflict'::jsonb#>>'{rows,0,head}','state','abandoned')),gen_random_uuid());
SELECT preparation.save_worksheet_rows(:'ws',jsonb_build_array(jsonb_build_object('row_id',:'added'::jsonb->'row_id','expected_head',:'added'::jsonb->'head',
 'cells',jsonb_build_object('name',jsonb_build_object('value','1','locator_id',:'cl')))),gen_random_uuid()) AS supported \gset
SELECT pg_temp.assert_true(:'supported'::jsonb#>>'{rows,0,cells,name,original_locator_id}'=:'cl','fact from abandoned row supports omitted offer');
SELECT preparation.read_worksheet(:'ed') AS final_page \gset
SELECT pg_temp.expect_error(format('SELECT preparation.save_worksheet_rows(%L,%L,gen_random_uuid())',:'ws',jsonb_build_array(
 jsonb_build_object('row_id',:'cr','expected_head',:'final_page'::jsonb#>>'{rows,0,head}','selected',false),
 jsonb_build_object('row_id',:'jr','expected_head',:'jh','selected',false))),'40001','worksheet_head_conflict');
SELECT pg_temp.assert_true(preparation.read_worksheet(:'ed')=:'final_page'::jsonb,'stale sibling rolls back complete selection');
RESET SESSION AUTHORIZATION;
UPDATE preparation.editions SET expires_at=clock_timestamp() WHERE id=:'ed';
SET LOCAL SESSION AUTHORIZATION egi_m1_editor;
SELECT pg_temp.expect_error(format('SELECT preparation.save_worksheet_rows(%L,%L,%L)',:'ws',:'fix',:'fixkey'),'P0002');
RESET SESSION AUTHORIZATION;
SET LOCAL SESSION AUTHORIZATION egi_m1_retention;
SELECT preparation.purge_trash();
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM preparation.worksheet_rows WHERE edition_id=:'ed') AND NOT EXISTS(
 SELECT FROM preparation.worksheet_versions WHERE row_id=:'jr'),'purge cascades to revisions and evidence');
ROLLBACK;
