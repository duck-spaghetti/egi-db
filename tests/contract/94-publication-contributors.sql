-- Real canonical synthetic publications; explicit source records are fixture-owned.
BEGIN;
\ir catalogue-preview-data.sql
DO $$ DECLARE
 pid uuid:='99000000-0000-0000-0000-000000000001'; other uuid:='99000000-0000-0000-0000-000000000002';
 item uuid:='99100000-0000-0000-0000-000000000001';
 version uuid; publication uuid; other_publication uuid; before jsonb; current_context jsonb; page jsonb;
 result jsonb; key uuid:=gen_random_uuid(); attempt jsonb; child uuid; own record; contribution uuid;
 future_revision uuid;
 actor uuid:='10000000-0000-0000-0000-000000000001'; counts jsonb;
BEGIN
 PERFORM set_config('egi.test.initial_public_count',
  (SELECT count(*)::text FROM editorial.catalogue_rows('published',NULL)),true);
 PERFORM pg_temp.publish(revision_id) FROM governance.working_heads JOIN data.location_revisions USING(revision_id);
 PERFORM pg_temp.publish(revision_id) FROM governance.working_heads JOIN data.service_revisions USING(revision_id)
  WHERE data.service_revisions.entity_id IN(SELECT service_id FROM editorial.catalogue_cards
   WHERE source_key IN('preview-placed','preview-shared','preview-remote'));
 SELECT h.revision_id,h.publication_id INTO version,publication FROM governance.published_heads h
  JOIN editorial.catalogue_cards c ON c.service_id=h.entity_id WHERE c.source_key='preview-placed';
 SELECT h.publication_id INTO other_publication FROM governance.published_heads h
  JOIN editorial.catalogue_cards c ON c.service_id=h.entity_id WHERE c.source_key='preview-shared';
 -- Writes stay RC. RR reads are performed in the transaction's following statements.
 result:=editorial.record_publication_contributor(pid,item,version,publication,NULL,key);
 PERFORM pg_temp.assert_true(result=editorial.record_publication_contributor(pid,item,version,publication,NULL,key),'lineage exact replay');
 PERFORM pg_temp.expect_error(format('SELECT editorial.record_publication_contributor(%L,%L,%L,%L,NULL,%L)',pid,item,version,other_publication,key),'22023','lineage_request_key_reused');
 PERFORM pg_temp.expect_error(format('SELECT editorial.record_publication_contributor(%L,%L,%L,%L,NULL,gen_random_uuid())',pid,item,version,other_publication),'55000','publication_contributor_proof_required');
 PERFORM pg_temp.expect_error(format('SELECT editorial.record_publication_contributor(%L,%L,gen_random_uuid(),%L,NULL,gen_random_uuid())',pid,item,publication),'P0002','preparation_version_not_found');
 attempt:=editorial.prepare_preparation_union(jsonb_build_array(
  jsonb_build_object('preparation_id',pid,'expected_metadata_revision',7),
  jsonb_build_object('preparation_id',other,'expected_metadata_revision',2)),'Contributor C',gen_random_uuid());
 PERFORM editorial.confirm_preparation_union((attempt->>'attempt_id')::uuid,attempt->>'digest',gen_random_uuid());
 child:=(attempt->>'preparation_id')::uuid;
 PERFORM set_config('egi.test.lineage_child',child::text,true);
 PERFORM set_config('egi.test.lineage_publication',publication::text,true);
 -- No inferred ancestry contribution: C has no records before explicit accepted snapshots.
 PERFORM pg_temp.assert_true(NOT EXISTS(SELECT FROM editorial.publication_contributors WHERE preparation_id=child),'union does not create public lineage');
 FOR own IN SELECT m.item_id,h.version_id FROM editorial.preparation_members m
  JOIN editorial.preparation_work_heads h USING(item_id) WHERE m.preparation_id=child ORDER BY m.item_id LIMIT 2 LOOP
  PERFORM pg_temp.expect_error(format('SELECT editorial.record_publication_contributor(%L,%L,%L,%L,NULL,gen_random_uuid())',child,own.item_id,own.version_id,publication),'55000','publication_contributor_proof_required');
  -- Isolate the consumer with explicit existing acceptance facts, not a new bridge.
  contribution:=gen_random_uuid();
  INSERT INTO editorial.contributions(contribution_id,kind,author_kind) VALUES(contribution,'new_service','community');
  INSERT INTO editorial.community_snapshots(contribution_id,submitted_by,preparation_id,item_id,item_version_id,source_id,
   submission_key,values,evidence,source_metadata)
  VALUES(contribution,actor,child,own.item_id,own.version_id,'50000000-0000-0000-0000-000000000001',gen_random_uuid(),'{"schema_version":1}','{}','{}');
  INSERT INTO editorial.community_resolutions(contribution_id,service_id,initial_revision_id,accepted_by,request_key,decision_digest)
   SELECT contribution,entity_id,revision_id,actor,gen_random_uuid(),'synthetic-existing-resolution'
   FROM governance.publications WHERE publication_id=publication;
  PERFORM editorial.record_publication_contributor(child,own.item_id,own.version_id,publication,contribution,gen_random_uuid());
 END LOOP;
 SELECT m.item_id,h.version_id INTO own FROM editorial.preparation_members m
  JOIN editorial.preparation_work_heads h USING(item_id) WHERE m.preparation_id=child ORDER BY m.item_id OFFSET 2 LIMIT 1;
 SELECT pg_temp.save('service','{"name":"Unpublished subsequent draft","description":"Not yet part of public baseline","delivery_mode":"telephone","contacts":[{"channel_type":"phone","value":"+39065555555"}]}',entity_id,revision_id,revision_id)
 INTO future_revision FROM governance.publications WHERE publication_id=publication;
 contribution:=gen_random_uuid();
 INSERT INTO editorial.contributions(contribution_id,kind,author_kind) VALUES(contribution,'new_service','community');
 INSERT INTO editorial.community_snapshots(contribution_id,submitted_by,preparation_id,item_id,item_version_id,source_id,submission_key,values,evidence,source_metadata)
 VALUES(contribution,actor,child,own.item_id,own.version_id,'50000000-0000-0000-0000-000000000001',gen_random_uuid(),'{"schema_version":1}','{}','{}');
 INSERT INTO editorial.community_resolutions(contribution_id,service_id,initial_revision_id,accepted_by,request_key,decision_digest)
 SELECT contribution,entity_id,future_revision,actor,gen_random_uuid(),'synthetic-unpublished-resolution'
 FROM governance.publications WHERE publication_id=publication;
 PERFORM pg_temp.expect_error(format('SELECT editorial.record_publication_contributor(%L,%L,%L,%L,%L,gen_random_uuid())',child,own.item_id,own.version_id,publication,contribution),'55000','publication_contributor_proof_required');
 PERFORM pg_temp.assert_true((SELECT count(*) FROM editorial.publication_contributors WHERE preparation_id=child)=2,'multiple exact contributors for one service');
 PERFORM pg_temp.expect_error('UPDATE editorial.publication_contributors SET original_digest=''changed''','55000');
 PERFORM pg_temp.expect_error('DELETE FROM editorial.publication_contributors','55000');
END $$;
-- Enter RR only after the RC fixture transaction, by savepoint-independent setup
-- in native stateful tests. Here the SQL contract checks private primitives directly.
DO $$ DECLARE child uuid:=current_setting('egi.test.lineage_child')::uuid; BEGIN
 PERFORM pg_temp.assert_true((SELECT count(*) FROM editorial.catalogue_rows('published',child))=1,'EXISTS deduplicates two contributors');
 PERFORM pg_temp.assert_true((SELECT count(*) FROM editorial.catalogue_rows('published',NULL))=current_setting('egi.test.initial_public_count')::bigint+3,'exactly three additional services in the global public catalogue');
 PERFORM pg_temp.assert_true((SELECT count(*) FROM editorial.catalogue_rows('published','99000000-0000-0000-0000-000000000001'))=1,'root historical CM contributor');
 PERFORM pg_temp.assert_true((SELECT count(*) FROM editorial.catalogue_rows('published','99000000-0000-0000-0000-000000000002'))=0,'unrelated preparation excluded');
END $$;
SET LOCAL SESSION AUTHORIZATION egi_lane_b_preview_reader;
SELECT pg_temp.expect_error('SELECT * FROM editorial.publication_contributors','42501');
SELECT pg_temp.expect_error('SELECT editorial.record_publication_contributor(NULL,NULL,NULL,NULL,NULL,NULL)','42501');
RESET SESSION AUTHORIZATION;
ROLLBACK;
