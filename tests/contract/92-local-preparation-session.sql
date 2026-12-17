BEGIN;
\ir helpers.sql
\ir fixtures.sql
CREATE ROLE egi_lane_b_local_operator LOGIN IN ROLE egi_library_operator;
CREATE ROLE egi_lane_b_local_foreign LOGIN IN ROLE egi_writer;
INSERT INTO governance.actors(actor_id,database_role,display_name) VALUES
 ('10000000-0000-0000-0000-000000000093','egi_lane_b_local_operator','Configured local operator'),
 ('10000000-0000-0000-0000-000000000094','egi_lane_b_local_foreign','Other writer');
INSERT INTO governance.actor_grants(actor_id,capability)
 SELECT '10000000-0000-0000-0000-000000000093',unnest(ARRAY['propose','verify']);
DO $$ DECLARE location uuid; other uuid; service uuid; revision uuid; BEGIN
 location:=pg_temp.save('location','{"name":"Local site","location_kind":"building","coordinate_state":"known","latitude":41.9,"longitude":12.5,
 "addresses":[{"address_kind":"physical","formatted":"Via esempio 12, Roma","line1":"Via esempio 12","locality":"Roma","country_code":"IT"}]}');
 other:=pg_temp.save('location','{"name":"Foreign site","location_kind":"building","coordinate_state":"known","latitude":42,"longitude":13}');
 revision:=pg_temp.save('service',jsonb_build_object('name','Local root','delivery_mode','in_person',
  'place',jsonb_build_object('location_id',(SELECT entity_id FROM data.location_revisions WHERE revision_id=location))));
 SELECT entity_id INTO service FROM data.service_revisions WHERE revision_id=revision;
 INSERT INTO editorial.catalogue_cards VALUES('local-root',service,'57000000-0000-0000-0000-000000000001','working',
  '{"id":"local-root","name":"Local root"}','{"name":"Local root"}');
 INSERT INTO editorial.catalogue_versions VALUES('local-root',0,revision,'{}',gen_random_uuid(),'fixture',DEFAULT);
 PERFORM set_config('egi.test.local',jsonb_build_object('site',(SELECT entity_id FROM data.location_revisions WHERE revision_id=location),
  'location_revision',location,'address',(SELECT component_id FROM data.addresses WHERE revision_id=location),
  'other_site',(SELECT entity_id FROM data.location_revisions WHERE revision_id=other))::text,false);
END $$;
SET SESSION AUTHORIZATION egi_lane_b_local_operator;
SELECT editorial.configure_local_operator('10000000-0000-0000-0000-000000000093');
SELECT editorial.register_preparation('93000000-0000-0000-0000-000000000093','Local prep','cm_catalogue','local-test',NULL,NULL,'{}',gen_random_uuid());
SELECT editorial.register_preparation_member('93000000-0000-0000-0000-000000000093',
 '94000000-0000-0000-0000-000000000093','local-root',1,gen_random_uuid());
SELECT editorial.start_local_instance('95000000-0000-0000-0000-000000000001');
SELECT editorial.open_local_session('95000000-0000-0000-0000-000000000001',repeat('a',64));
SELECT pg_temp.expect_error('SELECT preparation.actor()','42501');
SELECT pg_temp.expect_error($q$SELECT editorial.lookup_civic('IT','Roma','Via esempio 12')$q$,'42501','local_geographic_scope_required');
SAVEPOINT request_one;
SELECT editorial.verify_local_session('95000000-0000-0000-0000-000000000001',repeat('a',64),'library');
SELECT pg_temp.expect_error($q$SELECT editorial.lookup_civic('IT','Roma','Via esempio 12')$q$,'42501','local_geographic_scope_required');
SELECT pg_temp.expect_error($q$SELECT editorial.resolve_preparation_item('93000000-0000-0000-0000-000000000093',
 '94000000-0000-0000-0000-000000000093',NULL,'edit')$q$,'42501','local_mutation_scope_required');
SELECT pg_temp.expect_error($q$SELECT editorial.verify_local_session('95000000-0000-0000-0000-000000000001',repeat('a',64),'geography',
 '93000000-0000-0000-0000-000000000093','94000000-0000-0000-0000-000000000093',false)$q$,'42501','local_scope_already_bound');
ROLLBACK TO request_one;
SELECT editorial.verify_local_session('95000000-0000-0000-0000-000000000001',repeat('a',64),'geography',
 '93000000-0000-0000-0000-000000000093','94000000-0000-0000-0000-000000000093',false);
SELECT pg_temp.assert_true(editorial.lookup_civic('IT','Roma','Via esempio 12')->>'status'='missing','authorized local civic read');
SELECT pg_temp.assert_true(jsonb_array_length(editorial.site_impact((current_setting('egi.test.local')::jsonb->>'site')::uuid))=1,
 'impact scoped to current item location');
SELECT pg_temp.expect_error(format('SELECT editorial.site_impact(%L)',current_setting('egi.test.local')::jsonb->>'other_site'),
 '42501','local_geographic_target_denied');
SELECT pg_temp.expect_error(format('SELECT editorial.verify_position(%L,%L,%L,%L,%L)',
 current_setting('egi.test.local')::jsonb->>'location_revision',current_setting('egi.test.local')::jsonb->>'address',
 'civic','site visit','Explicit local proof'),'42501','local_geographic_scope_required');
SELECT pg_temp.expect_error('SELECT preparation.list_workspaces()','42501');
ROLLBACK TO request_one;
SELECT editorial.verify_local_session('95000000-0000-0000-0000-000000000001',repeat('a',64),'geography',
 '93000000-0000-0000-0000-000000000093','94000000-0000-0000-0000-000000000093',true);
SELECT editorial.verify_position((current_setting('egi.test.local')::jsonb->>'location_revision')::uuid,
 (current_setting('egi.test.local')::jsonb->>'address')::uuid,'civic','site visit','Explicit local proof');
SELECT pg_temp.assert_true(editorial.lookup_civic('IT','Roma','Via esempio 12')->>'status'='verified','local factual verification available');
ROLLBACK TO request_one;
RESET SESSION AUTHORIZATION;
UPDATE governance.actors SET enabled=false WHERE database_role='egi_lane_b_local_operator';
UPDATE governance.actors SET enabled=true WHERE database_role='egi_lane_b_local_operator';
SET SESSION AUTHORIZATION egi_lane_b_local_operator;
SELECT pg_temp.expect_error($q$SELECT editorial.verify_local_session('95000000-0000-0000-0000-000000000001',repeat('a',64),'library')$q$,
 '42501','local_session_invalid');
SELECT editorial.open_local_session('95000000-0000-0000-0000-000000000001',repeat('b',64));
SELECT editorial.start_local_instance('95000000-0000-0000-0000-000000000002');
SELECT pg_temp.expect_error($q$SELECT editorial.verify_local_session('95000000-0000-0000-0000-000000000001',repeat('b',64),'library')$q$,
 '42501','local_session_invalid');
SELECT editorial.open_local_session('95000000-0000-0000-0000-000000000002',repeat('c',64));
SELECT editorial.revoke_local_sessions();
SELECT pg_temp.expect_error($q$SELECT editorial.verify_local_session('95000000-0000-0000-0000-000000000002',repeat('c',64),'library')$q$,
 '42501','local_session_invalid');
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION egi_lane_b_local_foreign;
SELECT pg_temp.expect_error($q$SELECT editorial.verify_local_session('95000000-0000-0000-0000-000000000002',repeat('c',64),'library')$q$,
 '42501','local_session_invalid');
SELECT pg_temp.expect_error('SELECT * FROM editorial.local_sessions','42501');
SELECT pg_temp.expect_error('SELECT editorial.start_local_instance(gen_random_uuid())','42501');
RESET SESSION AUTHORIZATION;
ROLLBACK;
