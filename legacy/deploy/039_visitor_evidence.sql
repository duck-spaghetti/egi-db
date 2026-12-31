-- EGI-159. Single-visitor private artifacts, independent of workspace identities.
BEGIN;
CREATE TABLE editorial.visitor_drafts (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), secret_hash bytea NOT NULL,
 stage_key uuid NOT NULL, stage_digest text NOT NULL,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 expires_at timestamptz NOT NULL DEFAULT clock_timestamp()+interval '24 hours',
 input jsonb, version bigint NOT NULL DEFAULT 1, submitted_at timestamptz,
 contribution_id uuid UNIQUE REFERENCES editorial.contributions, submit_key uuid, submit_digest text,
 UNIQUE(secret_hash,stage_key)
);
CREATE INDEX visitor_draft_expiry ON editorial.visitor_drafts(expires_at);
-- An opaque spent key prevents an expired stage retry from restoring erased private data.
CREATE TABLE editorial.visitor_stage_keys (fingerprint bytea PRIMARY KEY);
CREATE TABLE editorial.visitor_evidence (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), draft_id uuid NOT NULL UNIQUE REFERENCES editorial.visitor_drafts ON DELETE CASCADE,
 original bytea NOT NULL, digest text NOT NULL, media_type text NOT NULL, source text,
 fields jsonb NOT NULL DEFAULT '[]'
);
CREATE TABLE editorial.visitor_citations (
 contribution_id uuid NOT NULL REFERENCES editorial.contributions,
 candidate_no integer NOT NULL, citation jsonb NOT NULL, PRIMARY KEY(contribution_id,candidate_no)
);
CREATE TABLE editorial.visitor_analysis (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), draft_id uuid NOT NULL UNIQUE REFERENCES editorial.visitor_drafts ON DELETE CASCADE,
 request_id uuid NOT NULL, eligible_text text NOT NULL, state text NOT NULL CHECK(state IN ('queued','running','completed','failed')),
 lease uuid, lease_until timestamptz, result jsonb
);
CREATE FUNCTION editorial.visitor_draft(draft uuid,secret text) RETURNS editorial.visitor_drafts
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE d editorial.visitor_drafts;
BEGIN
 SELECT * INTO d FROM editorial.visitor_drafts WHERE id=draft
 AND secret_hash=sha256(convert_to(secret,'UTF8')) AND expires_at>clock_timestamp() FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='visitor_draft_unavailable'; END IF;
 RETURN d;
END $$;
CREATE FUNCTION editorial.stage_visitor_draft(secret text,key uuid,single_input jsonb,attachment bytea DEFAULT NULL,media_type text DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE d editorial.visitor_drafts; evidence uuid; settings editorial.intake_settings; fingerprint text;
BEGIN
 PERFORM preparation.closed(single_input,ARRAY['text','public_attestation','source','trap'],ARRAY['text']);
 IF key IS NULL OR secret IS NULL OR secret !~ '^[a-fA-F0-9]{64}$' OR jsonb_typeof(single_input->'text')<>'string'
  OR length(single_input->>'text')>4000 OR length(single_input->>'source')>2048
  OR (single_input ? 'public_attestation' AND jsonb_typeof(single_input->'public_attestation')<>'boolean')
  OR octet_length(attachment)>5242880 OR (attachment IS NULL)<>(media_type IS NULL)
  OR media_type IS NOT NULL AND length(media_type) NOT BETWEEN 1 AND 128 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_visitor_input'; END IF;
 IF coalesce(trim(single_input->>'trap'),'')<>'' THEN RETURN '{"status":"trapped"}'; END IF;
 fingerprint:=preparation.digest(jsonb_build_array(single_input,media_type,encode(sha256(attachment),'hex')));
 PERFORM pg_advisory_xact_lock(1162303812,2);
 SELECT * INTO d FROM editorial.visitor_drafts WHERE secret_hash=sha256(convert_to(secret,'UTF8')) AND stage_key=key;
 IF FOUND THEN
  IF d.expires_at<=clock_timestamp() OR d.submitted_at IS NOT NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='visitor_draft_unavailable'; END IF;
  IF d.stage_digest<>fingerprint THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='request_key_conflict'; END IF;
  SELECT id INTO evidence FROM editorial.visitor_evidence WHERE draft_id=d.id;
 ELSE
  SELECT * INTO settings FROM editorial.intake_settings;
  IF NOT settings.open THEN RETURN '{"status":"closed"}'; END IF;
  IF (SELECT count(*) FROM editorial.visitor_drafts WHERE created_at>clock_timestamp()-settings.window_length)>=settings.window_limit
    OR (SELECT count(*) FROM editorial.visitor_drafts WHERE created_at>clock_timestamp()-interval '1 day')>=settings.daily_limit THEN RETURN '{"status":"limited"}'; END IF;
  INSERT INTO editorial.visitor_stage_keys VALUES(sha256(convert_to(secret,'UTF8')||uuid_send(key))) ON CONFLICT DO NOTHING;
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='visitor_draft_unavailable'; END IF;
  INSERT INTO editorial.visitor_drafts(secret_hash,stage_key,stage_digest,input)
  VALUES(sha256(convert_to(secret,'UTF8')),key,fingerprint,single_input-'trap') RETURNING * INTO d;
  IF attachment IS NOT NULL THEN
   INSERT INTO editorial.visitor_evidence(draft_id,original,digest,media_type,source)
   VALUES(d.id,attachment,encode(sha256(attachment),'hex'),media_type,single_input->>'source') RETURNING id INTO evidence;
  END IF;
 END IF;
 RETURN jsonb_build_object('status','staged','draft_id',d.id,'version',d.version,'evidence_id',evidence,'expires_at',d.expires_at);
END $$;
CREATE FUNCTION editorial.request_visitor_draft_analysis(draft uuid,secret text,expected bigint,key uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE d editorial.visitor_drafts:=editorial.visitor_draft(draft,secret); job editorial.visitor_analysis;
 eligible text;
BEGIN
 IF d.submitted_at IS NOT NULL OR expected IS DISTINCT FROM d.version OR key IS NULL THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='visitor_version_conflict'; END IF;
 IF d.input->'public_attestation' IS DISTINCT FROM 'true'::jsonb THEN RETURN '{"status":"ineligible"}'; END IF;
 SELECT * INTO job FROM editorial.visitor_analysis WHERE draft_id=d.id;
 IF NOT FOUND THEN
  eligible:=preparation.redact_text(NULL,d.input->>'text')->>'text';
  IF coalesce(trim(eligible),'')='' THEN RETURN '{"status":"ineligible"}'; END IF;
  INSERT INTO editorial.visitor_analysis(draft_id,request_id,eligible_text,state) VALUES(d.id,key,eligible,'queued') RETURNING * INTO job;
 END IF;
 RETURN jsonb_build_object('status',job.state,'job_id',job.id);
END $$;
CREATE FUNCTION editorial.read_visitor_draft_result(draft uuid,secret text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE d editorial.visitor_drafts:=editorial.visitor_draft(draft,secret); job editorial.visitor_analysis;
BEGIN
 IF d.submitted_at IS NOT NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='visitor_draft_unavailable'; END IF;
 SELECT * INTO job FROM editorial.visitor_analysis WHERE draft_id=draft;
 RETURN jsonb_build_object('status',coalesce(job.state,'staged'),'version',d.version,'result',job.result);
END $$;
CREATE FUNCTION editorial.claim_visitor_analysis() RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE job editorial.visitor_analysis;
BEGIN
 PERFORM preparation.require_worker();
 SELECT j.* INTO job FROM editorial.visitor_analysis j JOIN editorial.visitor_drafts d ON d.id=j.draft_id
 WHERE d.submitted_at IS NULL AND d.expires_at>clock_timestamp() AND j.state='queued'
 ORDER BY d.created_at FOR UPDATE OF j SKIP LOCKED LIMIT 1;
 IF NOT FOUND THEN RETURN NULL; END IF;
 UPDATE editorial.visitor_analysis SET eligible_text=preparation.redact_text(NULL,job.eligible_text)->>'text',state='running',lease=gen_random_uuid(),lease_until=clock_timestamp()+interval '5 minutes'
 WHERE id=job.id RETURNING * INTO job;
 RETURN jsonb_build_object('job_id',job.id,'lease',job.lease,'text',job.eligible_text);
END $$;
CREATE FUNCTION editorial.finish_visitor_analysis(job uuid,token uuid,response jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE j editorial.visitor_analysis; c jsonb; a int; b int; result_state text;
BEGIN
 PERFORM preparation.require_worker();
 SELECT x.* INTO j FROM editorial.visitor_analysis x JOIN editorial.visitor_drafts d ON d.id=x.draft_id
 WHERE x.id=job AND x.lease=token AND x.state='running' AND x.lease_until>clock_timestamp()
  AND d.expires_at>clock_timestamp() AND d.submitted_at IS NULL FOR UPDATE OF x;
 IF NOT FOUND THEN RETURN '{"status":"superseded"}'; END IF;
 IF response='{"error":"failed"}' THEN result_state:='failed';
 ELSE
  PERFORM preparation.closed(response,ARRAY['candidates'],ARRAY['candidates']);
  IF jsonb_typeof(response->'candidates') IS DISTINCT FROM 'array' OR jsonb_array_length(response->'candidates')>10 THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_visitor_result'; END IF;
  FOR c IN SELECT value FROM jsonb_array_elements(response->'candidates') LOOP
   PERFORM preparation.closed(c,ARRAY['field','value','start','end','quote'],ARRAY['field','value','start','end','quote']);
   a:=(c->>'start')::int; b:=(c->>'end')::int;
   IF a IS NULL OR b IS NULL OR a<0 OR b<=a OR b>length(j.eligible_text) OR c->>'field' IS NULL OR c->>'field' !~ '^[a-z][a-z_]{1,39}$'
    OR jsonb_typeof(c->'value') IS DISTINCT FROM 'string' OR length(c->>'value') NOT BETWEEN 1 AND 1000
    OR substring(j.eligible_text FROM a+1 FOR b-a) IS DISTINCT FROM c->>'quote' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_visitor_evidence'; END IF;
  END LOOP;
  result_state:='completed';
 END IF;
 UPDATE editorial.visitor_analysis SET state=result_state,result=response,lease=NULL,lease_until=NULL WHERE id=j.id;
 RETURN jsonb_build_object('status',result_state);
END $$;
CREATE FUNCTION editorial.store_visitor_contribution(kind text,service uuid,category text,message text,contact text,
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
 RETURN result::text;
END $$;
CREATE OR REPLACE FUNCTION editorial.submit_contribution(kind text,service uuid,category text,message text,contact text,
 contact_consent boolean,proposals jsonb,trap text) RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result text;
BEGIN
 result:=editorial.store_visitor_contribution(kind,service,category,message,contact,contact_consent,proposals,trap);
 RETURN CASE WHEN result IN ('trapped','limited','closed') THEN result ELSE 'stored' END;
END $$;
CREATE FUNCTION editorial.submit_visitor_draft(draft uuid,secret text,expected bigint,key uuid,form jsonb,selected jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE d editorial.visitor_drafts; fingerprint text:=preparation.digest(jsonb_build_array(expected,form,selected)); result text; ev uuid; chosen_fields jsonb; chosen_citations jsonb;
BEGIN
 -- Keep the intake rate-limit lock ahead of the draft row across retries.
 PERFORM pg_advisory_xact_lock(1162303812,2);
 d:=editorial.visitor_draft(draft,secret);
 IF key IS NULL THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='request_key_required'; END IF;
 IF d.submitted_at IS NOT NULL THEN
  IF d.submit_key=key AND d.submit_digest=fingerprint THEN RETURN '{"status":"stored"}'; END IF;
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='visitor_submit_conflict';
 END IF;
 IF expected IS DISTINCT FROM d.version THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='visitor_version_conflict'; END IF;
 PERFORM preparation.closed(form,ARRAY['kind','service','category','message','contact','contact_consent','proposals','trap'],ARRAY['kind']);
 PERFORM preparation.closed(selected,ARRAY['evidence_id','fields']);
 ev:=(selected->>'evidence_id')::uuid; chosen_fields:=coalesce(selected->'fields','[]');
 IF jsonb_typeof(chosen_fields)<>'array' OR jsonb_array_length(chosen_fields)>10
 OR EXISTS(SELECT FROM jsonb_array_elements(chosen_fields) f WHERE jsonb_typeof(f)<>'string' OR f#>>'{}' !~ '^[a-z][a-z_]{1,39}$')
 OR (ev IS NOT NULL AND (form->>'kind'='still_valid' OR NOT EXISTS(
 SELECT FROM editorial.visitor_evidence WHERE id=ev AND draft_id=d.id))) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_visitor_binding'; END IF;
 -- Bind selections to the stored result and the values actually being submitted.
 SELECT coalesce(jsonb_agg(jsonb_build_object('n',n,'citation',cand) ORDER BY n),'[]') INTO chosen_citations
 FROM editorial.visitor_analysis j CROSS JOIN LATERAL jsonb_array_elements(j.result->'candidates') WITH ORDINALITY t(cand,n)
 WHERE j.draft_id=d.id AND j.state='completed' AND chosen_fields ? (cand->>'field')
 AND EXISTS(SELECT FROM jsonb_array_elements(form->'proposals') p
            WHERE p->'field'=cand->'field' AND p->'value'=cand->'value');
 IF ev IS NULL AND EXISTS(SELECT FROM jsonb_array_elements_text(chosen_fields) f WHERE NOT EXISTS(
 SELECT FROM jsonb_array_elements(chosen_citations) c WHERE c#>>'{citation,field}'=f)) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_visitor_binding'; END IF;
 result:=editorial.store_visitor_contribution(form->>'kind',(form->>'service')::uuid,form->>'category',form->>'message',
  form->>'contact',coalesce((form->>'contact_consent')::boolean,false),form->'proposals',form->>'trap');
 IF result IN ('closed','trapped','limited') THEN RETURN jsonb_build_object('status',result); END IF;
 INSERT INTO editorial.visitor_citations SELECT result::uuid,(c->>'n')::int,(c->'citation')||jsonb_strip_nulls(jsonb_build_object('source',d.input->'source')) FROM jsonb_array_elements(chosen_citations) c;
 DELETE FROM editorial.visitor_analysis WHERE draft_id=d.id;
 IF ev IS NULL THEN DELETE FROM editorial.visitor_evidence WHERE draft_id=d.id;
 ELSE UPDATE editorial.visitor_evidence SET fields=chosen_fields WHERE id=ev; END IF;
 UPDATE editorial.visitor_drafts SET input=NULL,contribution_id=result::uuid,submitted_at=clock_timestamp(),submit_key=key,submit_digest=fingerprint WHERE id=d.id;
 RETURN '{"status":"stored"}';
END $$;

ALTER FUNCTION editorial.read_contribution(uuid) RENAME TO read_contribution_before_visitor_evidence;
CREATE FUNCTION editorial.read_contribution(contribution uuid) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
 SELECT editorial.read_contribution_before_visitor_evidence(contribution)||jsonb_build_object('visitor_evidence',(
  SELECT jsonb_build_object('evidence_id',e.id,'media_type',e.media_type,'source',e.source,'fields',e.fields)
  FROM editorial.visitor_drafts d JOIN editorial.visitor_evidence e ON e.draft_id=d.id
  JOIN editorial.contributions c ON c.contribution_id=d.contribution_id
  WHERE d.contribution_id=contribution AND c.state<>'closed' AND d.submitted_at+interval '90 days'>clock_timestamp()),'visitor_citations',coalesce((
 SELECT jsonb_agg(v.citation ORDER BY v.candidate_no) FROM editorial.visitor_citations v JOIN editorial.contributions c USING(contribution_id)
 WHERE v.contribution_id=contribution AND c.text_deleted_at IS NULL AND (c.closed_at IS NULL OR c.closed_at+interval '30 days'>clock_timestamp())),'[]'))
$$;
CREATE FUNCTION editorial.read_visitor_evidence(contribution uuid,evidence uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE info jsonb; bytes bytea;
BEGIN
 PERFORM access.require_editorial_login(); PERFORM governance.current_actor();
 info:=editorial.read_contribution(contribution)->'visitor_evidence';
 IF (info->>'evidence_id')::uuid IS DISTINCT FROM evidence OR evidence IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='visitor_evidence_unavailable'; END IF;
 SELECT original INTO bytes FROM editorial.visitor_evidence WHERE id=evidence;
 RETURN info||jsonb_build_object('original_base64',encode(bytes,'base64'));
END $$;

ALTER FUNCTION editorial.purge_expired_contributions() RENAME TO purge_contributions_before_visitor_evidence;
CREATE FUNCTION editorial.purge_expired_contributions() RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
 result:=editorial.purge_contributions_before_visitor_evidence();
 DELETE FROM editorial.visitor_citations v USING editorial.contributions c
 WHERE v.contribution_id=c.contribution_id AND c.text_deleted_at IS NOT NULL;
 DELETE FROM editorial.visitor_evidence e USING editorial.visitor_drafts d,editorial.contributions c WHERE d.id=e.draft_id
 AND d.contribution_id=c.contribution_id AND (c.state='closed' OR d.submitted_at+interval '90 days'<=clock_timestamp());
 DELETE FROM editorial.visitor_drafts d WHERE d.expires_at<=clock_timestamp() AND
 (d.contribution_id IS NULL OR NOT EXISTS(SELECT FROM editorial.visitor_evidence e WHERE e.draft_id=d.id));
 -- Submitted evidence may outlive draft credentials. Erase the original session digest.
 UPDATE editorial.visitor_drafts SET secret_hash=sha256(uuid_send(gen_random_uuid())),stage_digest='',submit_digest=NULL
 WHERE contribution_id IS NOT NULL AND expires_at<=clock_timestamp() AND submit_digest IS NOT NULL;
 UPDATE editorial.visitor_analysis SET state='failed',lease=NULL,lease_until=NULL,result='{"error":"failed"}'
 WHERE state='running' AND lease_until<=clock_timestamp();
 RETURN result;
END $$;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA editorial FROM PUBLIC;
REVOKE ALL ON FUNCTION editorial.read_contribution_before_visitor_evidence(uuid) FROM egi_editorial;
REVOKE ALL ON FUNCTION editorial.purge_contributions_before_visitor_evidence() FROM egi_retention;
GRANT EXECUTE ON FUNCTION editorial.stage_visitor_draft(text,uuid,jsonb,bytea,text),editorial.request_visitor_draft_analysis(uuid,text,bigint,uuid),
 editorial.read_visitor_draft_result(uuid,text),editorial.submit_visitor_draft(uuid,text,bigint,uuid,jsonb,jsonb) TO egi_intake;
GRANT USAGE ON SCHEMA editorial TO egi_preparation_worker;
GRANT EXECUTE ON FUNCTION editorial.claim_visitor_analysis(),editorial.finish_visitor_analysis(uuid,uuid,jsonb) TO egi_preparation_worker;
GRANT EXECUTE ON FUNCTION editorial.read_contribution(uuid),editorial.read_visitor_evidence(uuid,uuid) TO egi_editorial;
GRANT EXECUTE ON FUNCTION editorial.purge_expired_contributions() TO egi_retention;
COMMIT;
