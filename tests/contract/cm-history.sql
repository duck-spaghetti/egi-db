BEGIN;
\ir helpers.sql
\ir fixtures.sql
DO $$
DECLARE r uuid; s uuid; a text;
BEGIN
 r:=pg_temp.save('service','{"name":"Scuola","delivery_mode":"in_person"}');
 SELECT entity_id INTO s FROM data.service_revisions WHERE revision_id=r;
 INSERT INTO editorial.catalogue_cards VALUES('school',s,'57000000-0000-0000-0000-000000000001','working','{"id":"school"}','{}');
 FOREACH a IN ARRAY ARRAY['runtime','reviewer-tools-pilot/runtime'] LOOP
  INSERT INTO editorial.catalogue_archives VALUES(a,'test','{}',DEFAULT);
  INSERT INTO editorial.catalogue_findings VALUES(a,'reviewer-tools-pilot','shared','school','{"options":[1],"decision":{"action":"pending"}}');
 END LOOP;
 PERFORM pg_temp.assert_true((SELECT count(*)=1 FROM editorial.catalogue_queue),'scope');
 PERFORM editorial.catalogue_record('school',-1,r,'{}',gen_random_uuid(),'test','{"shared":{"action":"accepted"}}');
 BEGIN
  PERFORM editorial.catalogue_record('school',-1,r,'{}',gen_random_uuid(),'test','{}');
  RAISE EXCEPTION 'expected version conflict';
 EXCEPTION WHEN serialization_failure THEN NULL;
 END;
 PERFORM pg_temp.assert_true(NOT EXISTS(SELECT FROM editorial.catalogue_queue),'closed');
 PERFORM pg_temp.assert_true((SELECT count(*)=2 FROM editorial.catalogue_findings),'retained');
 PERFORM pg_temp.assert_true((SELECT count(*)=1 FROM editorial.catalogue_events),'one decision');
END $$;
ROLLBACK;
