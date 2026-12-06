BEGIN;
DO $$ BEGIN IF EXISTS(SELECT FROM editorial.visitor_drafts) OR EXISTS(SELECT FROM editorial.visitor_citations) OR EXISTS(SELECT FROM editorial.visitor_stage_keys) THEN RAISE EXCEPTION 'visitor_drafts_exist'; END IF; END $$;
CREATE OR REPLACE FUNCTION editorial.submit_contribution(kind text,service uuid,category text,message text,contact text,
 contact_consent boolean,proposals jsonb,trap text) RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE settings editorial.intake_settings; revision uuid; result uuid; item jsonb;
BEGIN
 -- One intake at a time, so the global counts are exact.
 PERFORM pg_advisory_xact_lock(1162303812,2);
 SELECT * INTO settings FROM editorial.intake_settings;
 IF NOT settings.open THEN RETURN 'closed'; END IF;
 IF COALESCE(btrim(trap),'')<>'' THEN RETURN 'trapped'; END IF;
 IF (SELECT count(*) FROM editorial.contributions c WHERE c.author_kind<>'community' AND c.created_at>clock_timestamp()-settings.window_length)>=settings.window_limit
  OR (SELECT count(*) FROM editorial.contributions c WHERE c.author_kind<>'community' AND c.created_at>clock_timestamp()-interval '1 day')>=settings.daily_limit THEN
  RETURN 'limited';
 END IF;
 IF contact IS NOT NULL AND NOT COALESCE(contact_consent,false) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='contact_requires_consent';
 END IF;
 proposals:=COALESCE(proposals,'[]'::jsonb);
 IF jsonb_typeof(proposals)<>'array' OR jsonb_array_length(proposals)>10
  OR EXISTS(SELECT FROM jsonb_array_elements(proposals) p WHERE jsonb_typeof(p)<>'object'
   OR jsonb_typeof(p->'field')<>'string' OR jsonb_typeof(p->'value')<>'string'
   OR char_length(p->>'value') NOT BETWEEN 1 AND 1000) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='proposals_invalid';
 END IF;
 IF kind='new_service' THEN
  IF service IS NOT NULL OR category IS NOT NULL
   OR NOT EXISTS(SELECT FROM jsonb_array_elements(proposals) p WHERE p->>'field'='name') THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='new_service_requires_name';
  END IF;
 ELSIF kind IN ('report','still_valid') THEN
  SELECT h.revision_id INTO revision FROM governance.published_heads h
   JOIN data.services s ON s.entity_id=h.entity_id WHERE h.entity_id=service;
  IF revision IS NULL THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='service_not_public'; END IF;
  IF kind='still_valid' AND (category IS NOT NULL OR message IS NOT NULL OR jsonb_array_length(proposals)>0) THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='still_valid_carries_nothing';
  END IF;
 ELSE
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='contribution_kind_invalid';
 END IF;
 INSERT INTO editorial.contributions(kind,category,service_id,public_revision_id,text,contact)
  VALUES(kind,category,service,revision,NULLIF(btrim(message),''),NULLIF(btrim(contact),''))
  RETURNING contribution_id INTO result;
 FOR item IN SELECT * FROM jsonb_array_elements(proposals) LOOP
  INSERT INTO editorial.proposals(contribution_id,field,value) VALUES(result,item->>'field',item->'value');
 END LOOP;
 INSERT INTO editorial.events(contribution_id,action,details)
  VALUES(result,'submitted',jsonb_build_object('kind',kind,'proposals',jsonb_array_length(proposals)));
 RETURN 'stored';
END $$;
DROP FUNCTION editorial.purge_expired_contributions();
ALTER FUNCTION editorial.purge_contributions_before_visitor_evidence() RENAME TO purge_expired_contributions;
GRANT EXECUTE ON FUNCTION editorial.purge_expired_contributions() TO egi_retention;
DROP FUNCTION editorial.read_visitor_evidence(uuid,uuid),editorial.read_contribution(uuid);
ALTER FUNCTION editorial.read_contribution_before_visitor_evidence(uuid) RENAME TO read_contribution;
GRANT EXECUTE ON FUNCTION editorial.read_contribution(uuid) TO egi_editorial;
DROP FUNCTION editorial.submit_visitor_draft(uuid,text,bigint,uuid,jsonb,jsonb),
 editorial.store_visitor_contribution(text,uuid,text,text,text,boolean,jsonb,text),
 editorial.claim_visitor_analysis(),editorial.finish_visitor_analysis(uuid,uuid,jsonb),
 editorial.request_visitor_draft_analysis(uuid,text,bigint,uuid),editorial.read_visitor_draft_result(uuid,text),
 editorial.stage_visitor_draft(text,uuid,jsonb,bytea,text),editorial.visitor_draft(uuid,text);
REVOKE USAGE ON SCHEMA editorial FROM egi_preparation_worker;
DROP TABLE editorial.visitor_citations,editorial.visitor_stage_keys,editorial.visitor_analysis,editorial.visitor_evidence,editorial.visitor_drafts;
COMMIT;
