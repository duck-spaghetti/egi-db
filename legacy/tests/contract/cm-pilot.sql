-- Only on an isolated imported copy. All editorial writes roll back.
BEGIN;
DO $$
DECLARE k text; v integer; loc uuid; h uuid; dep uuid; d uuid; token uuid; body jsonb; sid uuid; prior uuid;
BEGIN
 SELECT source_key,version INTO STRICT k,v FROM editorial.catalogue_heads WHERE source_key IN
 (SELECT source_key FROM editorial.catalogue_queue WHERE finding='rtp-schoolcivic');
 SELECT revision_id INTO h FROM editorial.catalogue_heads WHERE source_key=k;
 SELECT location_id INTO prior FROM data.service_places WHERE revision_id=h;
 loc:=editorial.fork_address(k,v,'Via Giovanni Giolitti, 241/g, Roma');
 IF loc=prior OR EXISTS(SELECT FROM data.location_revisions WHERE entity_id=loc AND latitude IS NOT NULL)
 THEN RAISE EXCEPTION 'inherited position'; END IF;
 SELECT job INTO STRICT token FROM editorial.catalogue_jobs WHERE location_id=loc;
 PERFORM editorial.fork_address(k,v,'Via prova, 2');
 BEGIN
  PERFORM editorial.resolve_catalogue_job(token,41,12,'test');
  RAISE EXCEPTION 'accepted stale job';
 EXCEPTION WHEN no_data_found THEN NULL; END;
 SELECT c.source_key,c.service_id,a.revision_id,a.version INTO STRICT k,sid,h,v FROM editorial.catalogue_cards c
 JOIN editorial.catalogue_heads a USING(source_key)
 WHERE c.summary->>'description_missing'='false' AND a.version=0 AND c.collection='working'
 AND EXISTS(SELECT FROM data.service_places WHERE revision_id=a.revision_id)
 AND NOT EXISTS(SELECT FROM editorial.catalogue_queue q WHERE q.source_key=c.source_key) ORDER BY c.source_key LIMIT 1;
 BEGIN
  PERFORM editorial.publish_card(k,v+1,h,NULL);
  RAISE EXCEPTION 'accepted stale version';
 EXCEPTION WHEN serialization_failure THEN NULL; END;
 FOR dep IN SELECT wh.revision_id FROM governance.working_heads wh WHERE wh.entity_id IN
  (SELECT location_id FROM data.service_places WHERE revision_id=h UNION SELECT organization_id FROM data.service_organizations WHERE revision_id=h)
 LOOP
  d:=governance.review_revision(dep,NULL,'approved','isolated test');
  PERFORM governance.publish_revision(dep,d,NULL);
 END LOOP;
 PERFORM editorial.publish_card(k,v,h,NULL);
 IF NOT EXISTS(SELECT FROM api.published_catalogue_versions WHERE service_id=sid AND revision_id=h) THEN RAISE EXCEPTION 'not visible'; END IF;
END $$;
ROLLBACK;
