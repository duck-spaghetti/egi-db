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
-- Start with one generated field and a manual field citing the same original.
SAVEPOINT withdrawal_cases;
SELECT preparation.save_worksheet_rows(:'ws',jsonb_build_array(jsonb_build_object(
 'row_id',:'jr','expected_head',:'jmapped'::jsonb#>>'{rows,0,head}','cells',jsonb_build_object(
 'note',jsonb_build_object('value','checked by editor','reason','confirmed','locator_id',:'jmapped'::jsonb#>>'{rows,0,cells,schedules,locator_id}')))),gen_random_uuid()) AS edited \gset
SELECT jsonb_build_object(:'jr',:'edited'::jsonb#>>'{rows,0,head}') AS jselection,
 :'edited'::jsonb#>'{rows,0,cells,note}' AS manual_note,gen_random_uuid() AS removal_key \gset
SAVEPOINT mapped_before_withdrawal;
-- A missing path withdraws the generated assertion. A JSON null is still a source assertion.
SELECT jsonb_set(:'jmapp','{fields}','{"schedules":{"relative_path":["missing"]},"note":{"relative_path":["missing"]},"present_null":{"relative_path":["extra"]}}') AS missing_map \gset
SELECT preparation.preview_remap(:'ws',:'missing_map',:'jselection')#>'{rows,0,cells}' AS missing_preview \gset
SELECT pg_temp.assert_true(NOT (:'missing_preview'::jsonb ? 'schedules') AND :'missing_preview'::jsonb->'note'=:'manual_note'::jsonb
 AND :'missing_preview'::jsonb#>'{present_null,value}'='null'::jsonb,'missing path withdraws only generated value; explicit null remains');
SELECT pg_temp.assert_true(preparation.read_worksheet(:'ed')#>>'{rows,1,head}'=:'edited'::jsonb#>>'{rows,0,head}','preview keeps prior head');
SELECT preparation.apply_remap(:'ws',(:'jmapped'::jsonb->>'mapping_version')::uuid,:'jselection',:'missing_map',:'removal_key') AS withdrawn \gset
SELECT pg_temp.assert_true(:'withdrawn'::jsonb#>'{rows,0,cells}'=:'missing_preview'::jsonb
 AND preparation.read_worksheet(:'ed')#>'{rows,1,cells}'=:'missing_preview'::jsonb,'apply and reopen match missing-path preview');
SELECT pg_temp.assert_true(preparation.apply_remap(:'ws',(:'jmapped'::jsonb->>'mapping_version')::uuid,:'jselection',:'missing_map',:'removal_key')=:'withdrawn'::jsonb,'withdrawal replays exact receipt');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true((SELECT cells FROM preparation.worksheet_versions WHERE id=(:'edited'::jsonb#>>'{rows,0,head}')::uuid)
 =:'edited'::jsonb#>'{rows,0,cells}','previous revision keeps original assertion and evidence');
ROLLBACK TO SAVEPOINT mapped_before_withdrawal;
-- Disable a single field, then disable all columns. Only the selected row changes.
SELECT jsonb_set(:'jmapp','{fields}','{"present_null":{"relative_path":["extra"]}}') AS reduced_map \gset
SELECT preparation.preview_remap(:'ws',:'reduced_map',:'jselection')#>'{rows,0,cells}' AS reduced_preview \gset
SELECT preparation.apply_remap(:'ws',(:'jmapped'::jsonb->>'mapping_version')::uuid,:'jselection',:'reduced_map',gen_random_uuid()) AS reduced \gset
SELECT pg_temp.assert_true(NOT (:'reduced_preview'::jsonb ? 'schedules') AND :'reduced_preview'::jsonb->'note'=:'manual_note'::jsonb
 AND :'reduced'::jsonb#>'{rows,0,cells}'=:'reduced_preview'::jsonb AND preparation.read_worksheet(:'ed')#>'{rows,1,cells}'=:'reduced_preview'::jsonb,'removed mapping withdraws generated field');
SELECT jsonb_build_object(:'jr',:'reduced'::jsonb#>>'{rows,0,head}') AS reduced_sel,jsonb_set(:'jmapp','{fields}','{}') AS empty_map \gset
SELECT preparation.preview_remap(:'ws',:'empty_map',:'reduced_sel')#>'{rows,0,cells}' AS empty_preview \gset
SELECT preparation.apply_remap(:'ws',(:'reduced'::jsonb->>'mapping_version')::uuid,:'reduced_sel',:'empty_map',gen_random_uuid()) AS emptied \gset
SELECT pg_temp.assert_true(:'empty_preview'::jsonb=jsonb_build_object('note',:'manual_note'::jsonb) AND :'emptied'::jsonb#>'{rows,0,cells}'=:'empty_preview'::jsonb
 AND preparation.read_worksheet(:'ed')#>'{rows,1,cells}'=:'empty_preview'::jsonb AND preparation.read_worksheet(:'ed')#>>'{rows,0,head}'=:'conflict'::jsonb#>>'{rows,0,head}',
 'empty mapping keeps only manual values on selected rows');
ROLLBACK TO SAVEPOINT withdrawal_cases;
SELECT preparation.save_worksheet_rows(:'ws',jsonb_build_array(jsonb_build_object('row_id',:'jr','expected_head',:'jmapped'::jsonb#>>'{rows,0,head}','selected',true)),gen_random_uuid()) AS checked \gset
SELECT preparation.read_worksheet_draft_source(:'ws',:'jr',(:'checked'::jsonb#>>'{rows,0,head}')::uuid,'schedules') AS slot \gset
SELECT pg_temp.assert_true(:'slot'::jsonb->>'text'='10','eligible projected original');
SELECT jsonb_build_array(jsonb_build_object('row_id',:'cr','head',:'conflict'::jsonb#>>'{rows,0,head}','field','name')) AS simple_targets,gen_random_uuid() AS simple_key \gset
SELECT preparation.enqueue_worksheet_analysis(:'ws',:'simple_key',:'simple_targets');
RESET SESSION AUTHORIZATION;
SET LOCAL SESSION AUTHORIZATION egi_m1_worker;
SELECT preparation.claim_worksheet_analysis() AS single_claim \gset
SELECT pg_temp.assert_true(:'single_claim'::jsonb#>>'{sources,0,text}'='1' AND NOT (:'single_claim'::jsonb#>'{sources,0}' ? 'course'),'generic source without course');
SELECT preparation.finish_worksheet_analysis_job((:'single_claim'::jsonb->>'job_id')::uuid,(:'single_claim'::jsonb->>'lease')::uuid,'{"diagnostics":[],"candidates":[]}');
RESET SESSION AUTHORIZATION;
SET LOCAL SESSION AUTHORIZATION egi_m1_editor;
SELECT preparation.read_worksheet_analysis(:'ws',:'simple_key',:'simple_targets');
SELECT jsonb_build_array(jsonb_build_object('row_id',:'jr','head',:'slot'::jsonb->'head','field','schedules')) AS targets,gen_random_uuid() AS qkey \gset
SELECT pg_temp.assert_true(preparation.enqueue_worksheet_analysis(:'ws',:'qkey',:'targets')->>'status'='queued','durable enqueue');
SELECT pg_temp.assert_true(preparation.list_worksheet_analyses(:'ws',:'ed')#>>'{jobs,0,request_key}'=:'qkey','can resume without key');
RESET SESSION AUTHORIZATION;
SET LOCAL SESSION AUTHORIZATION egi_m1_worker;
SELECT preparation.claim_worksheet_analysis() AS first_claim \gset
SELECT pg_temp.assert_true(:'first_claim'::jsonb#>>'{sources,0,text}'='10' AND NOT ((:'first_claim'::jsonb#>'{sources,0}') ? 'row_id'),'private binding stays in DB');
RESET SESSION AUTHORIZATION;
UPDATE preparation.worksheet_analysis SET lease_until=clock_timestamp() WHERE id=(:'first_claim'::jsonb->>'job_id')::uuid;
SET LOCAL SESSION AUTHORIZATION egi_m1_worker;
SELECT preparation.claim_worksheet_analysis() AS second_claim \gset
SELECT '{"diagnostics":[],"candidates":[{"field":"schedules","slot":0,"value":{"passage":"10","scope":"service"},"start":0,"end":2,"quote":"10"}]}' AS worker_result \gset
SELECT pg_temp.assert_true(preparation.finish_worksheet_analysis_job((:'first_claim'::jsonb->>'job_id')::uuid,(:'first_claim'::jsonb->>'lease')::uuid,:'worker_result')->>'status'='superseded','old lease rejected');
SELECT pg_temp.assert_true(preparation.finish_worksheet_analysis_job((:'second_claim'::jsonb->>'job_id')::uuid,(:'second_claim'::jsonb->>'lease')::uuid,:'worker_result')->>'status'='completed','reclaimed and finished');
RESET SESSION AUTHORIZATION;
SET LOCAL SESSION AUTHORIZATION egi_m1_editor;
SELECT preparation.read_worksheet_analysis(:'ws',:'qkey',:'targets') AS recovered \gset
SELECT pg_temp.assert_true(:'recovered'::jsonb#>>'{proposals,0,status}'='pending' AND preparation.list_worksheet_analyses(:'ws',:'ed')->'jobs'='[]','collected exactly once');
SELECT pg_temp.assert_true(preparation.enqueue_worksheet_analysis(:'ws',:'qkey',:'targets')=:'recovered'::jsonb,'whole-request replay');
SAVEPOINT policy_changed;
SELECT :'targets'::jsonb||:'simple_targets'::jsonb AS mixed_targets,gen_random_uuid() AS mixed_key \gset
SELECT preparation.enqueue_worksheet_analysis(:'ws',:'mixed_key',:'mixed_targets');
RESET SESSION AUTHORIZATION;
SET LOCAL SESSION AUTHORIZATION egi_m1_worker;
SELECT preparation.claim_worksheet_analysis() AS mixed_job \gset
SELECT preparation.finish_worksheet_analysis_job((:'mixed_job'::jsonb->>'job_id')::uuid,(:'mixed_job'::jsonb->>'lease')::uuid,
 jsonb_set(:'worker_result','{candidates}',(:'worker_result'::jsonb->'candidates')||'{"slot":1,"field":"name","value":"1","quote":"1","start":0,"end":1}'::jsonb));
RESET SESSION AUTHORIZATION;
\ir fixtures.sql
SELECT pg_temp.save('organization','{"name":"Private after worker","contacts":[{"channel_type":"other","value":"10","is_public":false}]}');
SET LOCAL SESSION AUTHORIZATION egi_m1_editor;
SELECT preparation.read_worksheet_analysis(:'ws',:'mixed_key',:'mixed_targets') AS mixed_response \gset
SELECT pg_temp.assert_true(:'mixed_response'::jsonb#>>'{proposals,0,field}'='name' AND :'mixed_response'::jsonb->>'abstained'='1'
 AND :'mixed_response'::jsonb#>>'{diagnostics,0}'='invalid_candidate' AND
 preparation.read_worksheet_analysis(:'ws',:'mixed_key',:'mixed_targets')=:'mixed_response'::jsonb,'protection changed after finish, sibling and replay retained');
ROLLBACK TO SAVEPOINT policy_changed;
SELECT pg_temp.assert_true(preparation.enqueue_worksheet_analysis(:'ws',gen_random_uuid(),jsonb_set(:'targets','{0,field}','"absent"'))->>'abstained'='1','all slots abstained receipt');
SELECT jsonb_build_array(jsonb_build_object('row_id',:'jr','expected_head',:'slot'::jsonb->'head','field','schedules','value',jsonb_build_object('passage','10','scope','service'),'quote','10','start',0,'end',2,
 'locator_id',:'slot'::jsonb->'locator_id','context_heads',:'slot'::jsonb->'context_heads')) AS props,gen_random_uuid() AS pkey \gset
SELECT preparation.record_worksheet_proposals(:'ws',:'pkey',:'props') AS received \gset
SELECT :'received'::jsonb#>>'{proposals,0,proposal_id}' AS pid \gset
SELECT preparation.save_worksheet_rows(:'ws',jsonb_build_array(jsonb_build_object('row_id',:'jr','expected_head',:'slot'::jsonb->'head','cells','{"note":{"value":"unrelated"}}'::jsonb)),gen_random_uuid());
SELECT pg_temp.assert_true(preparation.apply_worksheet_proposal(:'ws',:'pid',gen_random_uuid())->>'status'='applied','unrelated field permits application');
SELECT pg_temp.assert_true(preparation.read_worksheet(:'ed')#>>'{rows,1,cells,schedules,conflict}'='false' AND
 preparation.read_worksheet(:'ed')#>>'{rows,1,cells,schedules,evidence,0,citation,quote}'='10','accepted interpretation retains exact supporting passage');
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
-- Two different courses can cite separate passages of a single source cell.
SAVEPOINT course_offers;
SELECT 'Pre-A1 mar/gio 18-20' AS pre_a1,'A1 lun/mer 18-20' AS a1 \gset
SELECT :'pre_a1'||' | '||:'a1' AS course_text \gset
SELECT preparation.register_edition(:'ws',gen_random_uuid(),
 jsonb_build_object('members',jsonb_build_array(jsonb_build_object('key','courses','encoding','UTF8','format','csv',
 'sha256',encode(sha256(convert_to(:'course_text','UTF8')),'hex'))),'scope','{}'::jsonb),ARRAY[convert_to(:'course_text','UTF8')],
 jsonb_build_array(jsonb_build_object('parser_version','courses','settings','{"delimiter":";","header":false}'::jsonb,
 'records',jsonb_build_array(jsonb_build_object('start',0,'end',octet_length(:'course_text')))))) AS courses_receipt \gset
SELECT :'courses_receipt'::jsonb->>'edition_id' AS course_ed \gset
SELECT preparation.read_worksheet(:'course_ed')#>'{rows,0}' AS course_row \gset
SELECT jsonb_build_object('edition_id',:'course_ed','index_id',:'course_row'::jsonb->'index_id','fields','{"schedules":{"column":0}}'::jsonb) AS course_map,
 :'course_row'::jsonb->>'row_id' AS rid \gset
SELECT preparation.apply_remap(:'ws',NULL,jsonb_build_object(:'rid',:'course_row'::jsonb->'head'),:'course_map',gen_random_uuid()) AS course_mapped \gset
SELECT preparation.save_worksheet_rows(:'ws',jsonb_build_array(jsonb_build_object('row_id',:'rid','expected_head',:'course_mapped'::jsonb#>'{rows,0,head}','selected',true)),gen_random_uuid()) AS sel \gset
SELECT preparation.read_worksheet_draft_source(:'ws',:'rid',(:'sel'::jsonb#>>'{rows,0,head}')::uuid,'schedules') AS source \gset
SELECT jsonb_agg(jsonb_build_object('row_id',:'rid','expected_head',:'source'::jsonb->'head','field','schedules',
 'context_heads',:'source'::jsonb->'context_heads','locator_id',:'source'::jsonb->'locator_id',
 'value',jsonb_build_object('course',course,'scope','course','passage',passage),'quote',passage,'start',start_at,'end',start_at+length(passage)) ORDER BY start_at) AS course_props
 FROM (VALUES ('Pre-A1',:'pre_a1',0),('A1',:'a1',length(:'pre_a1')+3)) t(course,passage,start_at) \gset
SELECT preparation.record_worksheet_proposals(:'ws',gen_random_uuid(),:'course_props') AS offer_props \gset
SELECT :'offer_props'::jsonb#>>'{proposals,0,proposal_id}' AS p1,:'offer_props'::jsonb#>>'{proposals,1,proposal_id}' AS p2,
 gen_random_uuid() AS key1,gen_random_uuid() AS key2 \gset
SELECT preparation.apply_worksheet_proposal(:'ws',:'p1',:'key1') AS one_course \gset
SELECT pg_temp.assert_true(:'one_course'::jsonb#>>'{rows,0,cells,schedules,value,course}'='Pre-A1','first acceptance keeps single schedule shape');
SAVEPOINT one_accepted;
SELECT preparation.apply_remap(:'ws',(:'course_mapped'::jsonb->>'mapping_version')::uuid,jsonb_build_object(:'rid',:'one_course'::jsonb#>'{rows,0,head}'),
 jsonb_set(:'course_map','{fields}','{}'),gen_random_uuid()) AS detached \gset
SELECT pg_temp.assert_true(:'detached'::jsonb#>'{rows,0,cells,schedules,value}'=:'one_course'::jsonb#>'{rows,0,cells,schedules,value}'
 AND :'detached'::jsonb#>'{rows,0,cells,schedules,evidence}'=:'one_course'::jsonb#>'{rows,0,cells,schedules,evidence}'
 AND preparation.read_worksheet_draft_source(:'ws',:'rid',(:'detached'::jsonb#>>'{rows,0,head}')::uuid,'schedules') IS NULL
 AND preparation.apply_worksheet_proposal(:'ws',:'p2',gen_random_uuid())->>'status'='stale','unmapping retains accepted excerpt and retires worker binding');
ROLLBACK TO SAVEPOINT one_accepted;
SELECT preparation.save_worksheet_rows(:'ws',jsonb_build_array(jsonb_build_object('row_id',:'rid','expected_head',:'one_course'::jsonb#>'{rows,0,head}',
 'cells','{"schedules":{"value":"Human schedule","reason":"new confirmation"}}'::jsonb)),gen_random_uuid());
SELECT pg_temp.assert_true(preparation.apply_worksheet_proposal(:'ws',:'p2',gen_random_uuid())->>'status'='stale','manual schedule edit supersedes sibling');
ROLLBACK TO SAVEPOINT one_accepted;
SELECT preparation.save_worksheet_rows(:'ws',jsonb_build_array(jsonb_build_object('row_id',:'rid','expected_head',:'one_course'::jsonb#>'{rows,0,head}',
 'cells','{"course":{"value":"another course"}}'::jsonb)),gen_random_uuid());
SELECT pg_temp.assert_true(preparation.apply_worksheet_proposal(:'ws',:'p2',gen_random_uuid())->>'status'='stale','course change supersedes sibling');
ROLLBACK TO SAVEPOINT one_accepted;
SELECT preparation.apply_worksheet_proposal(:'ws',:'p2',:'key2') AS both_courses \gset
SELECT preparation.read_worksheet(:'course_ed')#>'{rows,0,cells,schedules}' AS combined \gset
SELECT pg_temp.assert_true(:'both_courses'::jsonb->>'status'='applied' AND :'combined'::jsonb#>>'{value,0,course}'='Pre-A1'
 AND :'combined'::jsonb#>>'{value,1,course}'='A1' AND :'combined'::jsonb->>'conflict'='false','both course intervals survive reopening');
SELECT pg_temp.assert_true(jsonb_array_length(:'combined'::jsonb->'evidence')=2 AND bool_and(
 entry->'accepted_value'=proposal->'value' AND entry->>'proposal_id'=id AND entry->>'role'='supporting'
 AND entry->'locator_id'=proposal->'locator_id' AND entry->'citation'=jsonb_build_object('quote',proposal->'quote','start',proposal->'start','end',proposal->'end')),
 'each course keeps its own cited span on the shared locator') FROM (VALUES
 (:'combined'::jsonb#>'{evidence,0}',:'course_props'::jsonb->0,:'p1'),(:'combined'::jsonb#>'{evidence,1}',:'course_props'::jsonb->1,:'p2')) t(entry,proposal,id);
SELECT pg_temp.assert_true(preparation.apply_worksheet_proposal(:'ws',:'p1',:'key1')=:'one_course'::jsonb
 AND preparation.apply_worksheet_proposal(:'ws',:'p2',:'key2')=:'both_courses'::jsonb AND
 preparation.read_worksheet(:'course_ed')#>'{rows,0,cells,schedules}'=:'combined'::jsonb,'replay neither duplicates nor reverts an acceptance');
SELECT pg_temp.assert_true(preparation.apply_remap(:'ws',(:'course_mapped'::jsonb->>'mapping_version')::uuid,
 jsonb_build_object(:'rid',:'both_courses'::jsonb#>'{rows,0,head}'),:'course_map',gen_random_uuid())#>'{rows,0,head}'=:'both_courses'::jsonb#>'{rows,0,head}',
 'identical source and mapping keep both cited schedules unchanged');
SELECT preparation.record_worksheet_proposals(:'ws',gen_random_uuid(),jsonb_build_array(:'course_props'::jsonb->0)) AS repeated_span \gset
SELECT pg_temp.assert_true(preparation.apply_worksheet_proposal(:'ws',(:'repeated_span'::jsonb#>>'{proposals,0,proposal_id}')::uuid,gen_random_uuid())->>'status'='conflict'
 AND preparation.read_worksheet(:'course_ed')#>'{rows,0,cells,schedules}'=:'combined'::jsonb,'new interpretation of an accepted span requires reconciliation');
ROLLBACK TO SAVEPOINT course_offers;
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
