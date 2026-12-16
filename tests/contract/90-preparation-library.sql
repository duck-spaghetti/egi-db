-- Synthetic M1-P01 fixture; never run on a retained catalogue.
BEGIN;
\ir helpers.sql
\ir fixtures.sql
CREATE ROLE egi_lane_b_reader LOGIN IN ROLE egi_writer;
CREATE ROLE egi_lane_b_foreign LOGIN IN ROLE egi_writer;
INSERT INTO governance.actors(actor_id,database_role,display_name) VALUES
 ('10000000-0000-0000-0000-000000000091','egi_lane_b_reader','Library reader'),
 ('10000000-0000-0000-0000-000000000092','egi_lane_b_foreign','Uninvited operator');
INSERT INTO editorial.catalogue_archives VALUES('library-archive','checked-digest','{"document":{"name":"Retained school"}}',DEFAULT);
DO $$
DECLARE revision uuid; service uuid;
BEGIN
 revision:=pg_temp.save('service','{"name":"Library service","delivery_mode":"telephone"}');
 SELECT entity_id INTO service FROM data.service_revisions WHERE revision_id=revision;
 INSERT INTO editorial.catalogue_cards VALUES('library-card',service,'57000000-0000-0000-0000-000000000001',
  'working','{"id":"library-card","name":"Original"}','{"name":"Library service"}');
 INSERT INTO editorial.catalogue_versions VALUES('library-card',0,revision,'{}',gen_random_uuid(),'fixture',DEFAULT);
END $$;
SELECT editorial.register_preparation('90000000-0000-0000-0000-000000000001','Roma','cm_catalogue','rome',NULL,NULL,'{}',
 '91000000-0000-0000-0000-000000000001');
SELECT editorial.register_preparation('90000000-0000-0000-0000-000000000002','School archive','recovered_archive',
 'school-archive','library-archive','checked-digest','{}','91000000-0000-0000-0000-000000000002');
SELECT pg_temp.expect_error($q$SELECT editorial.register_preparation('90000000-0000-0000-0000-000000000003',
 'Bad archive','recovered_archive','bad','library-archive','wrong','{}',gen_random_uuid())$q$,'40001','archive_digest_changed');
SELECT editorial.register_preparation_member('90000000-0000-0000-0000-000000000001',
 '92000000-0000-0000-0000-000000000001','library-card',1,'91000000-0000-0000-0000-000000000003');
-- Registration replay remains exact although the metadata head has advanced.
SELECT pg_temp.assert_true(editorial.register_preparation('90000000-0000-0000-0000-000000000001',
 'Roma','cm_catalogue','rome',NULL,NULL,'{}','91000000-0000-0000-0000-000000000001')->>'metadata_revision'='1','registration replay');
SELECT pg_temp.expect_error($q$SELECT editorial.register_preparation('90000000-0000-0000-0000-000000000001',
 'Changed','cm_catalogue','rome',NULL,NULL,'{}','91000000-0000-0000-0000-000000000001')$q$,'40001','library_request_conflict');
SELECT pg_temp.assert_true((editorial.list_preparation_items('90000000-0000-0000-0000-000000000001')->>'total')::int=1,'reference-only membership');
SELECT pg_temp.assert_true((SELECT count(*)=1 FROM editorial.catalogue_versions),'no copied CM revision');
SELECT pg_temp.assert_true(editorial.resolve_preparation_item('90000000-0000-0000-0000-000000000001',
 '92000000-0000-0000-0000-000000000001',
 (editorial.read_preparation_item('90000000-0000-0000-0000-000000000001','92000000-0000-0000-0000-000000000001')->>'item_version_id')::uuid,
 'edit')->>'source_key'='library-card','native authorized identity');
SELECT pg_temp.expect_error($q$SELECT editorial.resolve_preparation_item('90000000-0000-0000-0000-000000000001',
 '92000000-0000-0000-0000-000000000001',NULL,'edit')$q$,'22023','preparation_item_version_required');
SELECT pg_temp.expect_error($q$SELECT editorial.resolve_preparation_item('90000000-0000-0000-0000-000000000001',
 '92000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-000000000099','edit')$q$,'40001','preparation_item_version_conflict');
SELECT pg_temp.expect_error($q$SELECT editorial.read_preparation_item('90000000-0000-0000-0000-000000000002',
 '92000000-0000-0000-0000-000000000001')$q$,'P0002','preparation_item_not_found');
SELECT pg_temp.expect_error($q$SELECT editorial.read_preparation_item('90000000-0000-0000-0000-000000000001',
 '92000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-000000000099')$q$,'P0002','preparation_version_not_found');
SELECT pg_temp.expect_error($q$SELECT editorial.list_preparations(0,201)$q$,'22023','invalid_library_page');
SELECT pg_temp.expect_error($q$SELECT editorial.list_preparation_items('90000000-0000-0000-0000-000000000001',-1,50)$q$,'22023','invalid_library_page');
SELECT pg_temp.assert_true(editorial.read_preparation_archive('90000000-0000-0000-0000-000000000002')
 #>>'{archive,document,name}'='Retained school','archive exact document');
SELECT pg_temp.expect_error($q$SELECT editorial.register_preparation_member('90000000-0000-0000-0000-000000000002',
 gen_random_uuid(),'library-card',1,gen_random_uuid())$q$,'55000','preparation_read_only');
SELECT editorial.set_preparation_grants('90000000-0000-0000-0000-000000000001',
 '10000000-0000-0000-0000-000000000091',ARRAY['read'],2,'91000000-0000-0000-0000-000000000004');
SELECT pg_temp.expect_error($q$SELECT editorial.set_preparation_grants('90000000-0000-0000-0000-000000000001',
 '10000000-0000-0000-0000-000000000091',ARRAY['read','edit'],2,gen_random_uuid())$q$,'40001','library_metadata_conflict');
SET SESSION AUTHORIZATION egi_lane_b_reader;
SELECT pg_temp.assert_true((editorial.list_preparations()->>'total')::int=1,'only invited preparation');
SELECT pg_temp.assert_true(editorial.preparation_descriptor('90000000-0000-0000-0000-000000000001')
 #>>'{capabilities,edit,granted}'='false','read is not edit');
SELECT pg_temp.assert_true(editorial.read_preparation_item('90000000-0000-0000-0000-000000000001',
 '92000000-0000-0000-0000-000000000001')->>'source_key'='library-card','authorized original read');
SELECT pg_temp.expect_error($q$SELECT editorial.register_preparation_member('90000000-0000-0000-0000-000000000001',
 gen_random_uuid(),'library-card',3,gen_random_uuid())$q$,'42501');
SELECT pg_temp.expect_error($q$SELECT editorial.resolve_preparation_item('90000000-0000-0000-0000-000000000001',
 '92000000-0000-0000-0000-000000000001',NULL,'edit')$q$,'42501','preparation_permission_denied');
SELECT pg_temp.expect_error($q$SELECT editorial.preparation_descriptor('90000000-0000-0000-0000-000000000002')$q$,'P0002','preparation_not_found');
SELECT pg_temp.expect_error('SELECT * FROM editorial.preparation_library','42501');
SELECT pg_temp.expect_error('SELECT editorial.library_authorize(NULL)','42501');
RESET SESSION AUTHORIZATION;
SELECT editorial.set_preparation_grants('90000000-0000-0000-0000-000000000001',
 '10000000-0000-0000-0000-000000000091',ARRAY[]::text[],3,'91000000-0000-0000-0000-000000000005');
SET SESSION AUTHORIZATION egi_lane_b_reader;
SELECT pg_temp.expect_error($q$SELECT editorial.read_preparation_item('90000000-0000-0000-0000-000000000001',
 '92000000-0000-0000-0000-000000000001')$q$,'P0002','preparation_not_found');
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION egi_lane_b_foreign;
SELECT pg_temp.assert_true((editorial.list_preparations()->>'total')::int=0,'no implicit operator grant');
SELECT pg_temp.expect_error($q$SELECT editorial.register_preparation('90000000-0000-0000-0000-000000000003',
 'Stolen archive','recovered_archive','stolen','library-archive','checked-digest','{}',gen_random_uuid())$q$,'42501');
RESET SESSION AUTHORIZATION;
UPDATE governance.actors SET enabled=false WHERE database_role='egi_lane_b_reader';
SET SESSION AUTHORIZATION egi_lane_b_reader;
SELECT pg_temp.expect_error('SELECT editorial.list_preparations()','42501');
RESET SESSION AUTHORIZATION;
-- Immutable binding, ownership and receipts are enforced even for accidental owner SQL.
SELECT pg_temp.expect_error($q$UPDATE editorial.preparation_library SET binding_ref='replacement'
 WHERE preparation_id='90000000-0000-0000-0000-000000000001'$q$,'55000','library_identity_immutable');
SELECT pg_temp.expect_error('DELETE FROM editorial.preparation_members','55000');
SELECT pg_temp.expect_error('DELETE FROM editorial.preparation_library_requests','55000');
ROLLBACK;
