BEGIN;
CREATE FUNCTION preparation.verified_input_bytes(inp preparation.inputs) RETURNS bytea
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE supplied text; bytes bytea;
BEGIN
 IF inp.original_bytes IS NOT NULL THEN RETURN inp.original_bytes; END IF;
 supplied:=nullif(current_setting('egi.archived_inputs',true),'')::jsonb->>inp.id::text;
 IF supplied IS NULL THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='archive_input_required'; END IF;
 bytes:=decode(supplied,'base64');
 IF encode(sha256(bytes),'hex') IS DISTINCT FROM inp.sha256 THEN
  RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='archive_intent_digest_mismatch'; END IF;
 RETURN bytes;
END $$;
CREATE OR REPLACE FUNCTION preparation.validate_payload_v1(wid uuid,payload jsonb) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE v jsonb; loc jsonb:=payload->'location'; k text; inp preparation.inputs; decoded text; start_at integer; end_at integer;
BEGIN
 PERFORM preparation.closed(payload,ARRAY['schema_version','service','location','target','field_origins','evidence','outcome'],
  ARRAY['schema_version','service','location','target','field_origins','evidence','outcome']);
 IF payload->'schema_version'<>'1'::jsonb OR payload->>'outcome' NOT IN ('review','confirmed','trash') OR
  jsonb_typeof(payload->'outcome')<>'string' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_item_envelope'; END IF;
 PERFORM preparation.validate_body(payload->'service','service');
 v:=payload->'target';
 IF v->>'kind'='new' THEN PERFORM preparation.closed(v,ARRAY['kind']);
 ELSIF v->>'kind'='existing' THEN
  PERFORM preparation.closed(v,ARRAY['kind','service_id','expected_work','expected_public'],ARRAY['kind','service_id','expected_work','expected_public']);
  IF NOT EXISTS(SELECT FROM governance.entity_revisions r JOIN data.services s ON s.entity_id=r.entity_id
   WHERE r.entity_id=(v->>'service_id')::uuid AND r.revision_id=(v->>'expected_work')::uuid) OR
   (v->>'expected_public' IS NOT NULL AND NOT EXISTS(SELECT FROM governance.entity_revisions r
     WHERE r.entity_id=(v->>'service_id')::uuid AND r.revision_id=(v->>'expected_public')::uuid)) THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_preparation_target'; END IF;
 ELSE RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_preparation_target'; END IF;
 IF loc->>'kind'='none' THEN PERFORM preparation.closed(loc,ARRAY['kind']);
 ELSIF loc->>'kind'='new' THEN
  PERFORM preparation.closed(loc,ARRAY['kind','body'],ARRAY['kind','body']);
  PERFORM preparation.validate_body(loc->'body','location');
 ELSIF loc->>'kind'='existing' THEN
  PERFORM preparation.closed(loc,ARRAY['kind','location_id','expected_work','expected_public','action','body'],
   ARRAY['kind','location_id','expected_work','expected_public','action']);
  IF jsonb_typeof(loc->'action') IS DISTINCT FROM 'string' OR loc->>'action' NOT IN ('reuse','revise') OR
   (loc->>'action'='reuse' AND loc ? 'body') OR (loc->>'action'='revise' AND NOT loc ? 'body') OR
   NOT EXISTS(SELECT FROM governance.entity_revisions r JOIN data.locations l ON l.entity_id=r.entity_id
    WHERE r.entity_id=(loc->>'location_id')::uuid AND r.revision_id=(loc->>'expected_work')::uuid) OR
   (loc->>'expected_public' IS NOT NULL AND NOT EXISTS(SELECT FROM governance.entity_revisions r
    WHERE r.entity_id=(loc->>'location_id')::uuid AND r.revision_id=(loc->>'expected_public')::uuid)) THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_preparation_location'; END IF;
  IF loc ? 'body' THEN PERFORM preparation.validate_body(loc->'body','location'); END IF;
 ELSE RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_preparation_location'; END IF;
 IF jsonb_typeof(payload->'field_origins')<>'object' OR jsonb_typeof(payload->'evidence')<>'array' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_item_metadata'; END IF;
 FOR k,v IN SELECT * FROM jsonb_each(payload->'field_origins') LOOP
  IF k !~ '^/(service|location)/' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_field_path'; END IF;
  PERFORM preparation.closed(v,ARRAY['state','input_id','job_id'],ARRAY['state']);
  IF jsonb_typeof(v->'state') IS DISTINCT FROM 'string' OR v->>'state' NOT IN ('input','generated','manual','cleared') THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_field_origin'; END IF;
  IF v ? 'job_id' THEN
   IF jsonb_typeof(v->'job_id') IS DISTINCT FROM 'string' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_job_origin'; END IF;
   PERFORM (v->>'job_id')::uuid;
  END IF;
  IF v ? 'input_id' AND NOT EXISTS(SELECT FROM preparation.inputs WHERE id=(v->>'input_id')::uuid AND workspace_id=wid) THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='input_not_in_preparation'; END IF;
 END LOOP;
 IF EXISTS(SELECT FROM jsonb_array_elements(payload->'evidence') e GROUP BY e->>'id' HAVING count(*)>1) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='duplicate_evidence_id'; END IF;
 FOR v IN SELECT * FROM jsonb_array_elements(payload->'evidence') LOOP
  PERFORM preparation.closed(v,ARRAY['id','path','input_id','input_hash','kind','span','cell','quote','note'],
   ARRAY['id','path','input_id','input_hash','kind']);
  IF jsonb_typeof(v->'id') IS DISTINCT FROM 'string' OR jsonb_typeof(v->'path') IS DISTINCT FROM 'string' OR jsonb_typeof(v->'kind') IS DISTINCT FROM 'string' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_evidence_locator'; END IF;
  PERFORM (v->>'id')::uuid;
  IF v->>'kind' NOT IN ('stated','interpreted','manual') OR v->>'path' !~ '^/(service|location)/' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_evidence_locator'; END IF;
  SELECT * INTO inp FROM preparation.inputs WHERE id=(v->>'input_id')::uuid AND workspace_id=wid;
  IF inp.id IS NULL OR inp.sha256 IS DISTINCT FROM v->>'input_hash' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_evidence_input'; END IF;
  IF v ? 'cell' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='csv_evidence_not_available'; END IF;
  IF v ? 'span' THEN
   PERFORM preparation.closed(v->'span',ARRAY['start','end'],ARRAY['start','end']);
   IF jsonb_typeof(v->'span'->'start') IS DISTINCT FROM 'number' OR jsonb_typeof(v->'span'->'end') IS DISTINCT FROM 'number' OR (v->'span'->>'start') !~ '^[0-9]+$' OR (v->'span'->>'end') !~ '^[0-9]+$' THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_evidence_span'; END IF;
   start_at:=(v->'span'->>'start')::integer; end_at:=(v->'span'->>'end')::integer;
   decoded:=convert_from(preparation.verified_input_bytes(inp),'UTF8');
   IF left(decoded,1)=chr(65279) THEN decoded:=substr(decoded,2); END IF;
   IF end_at<=start_at OR end_at>length(decoded) OR jsonb_typeof(v->'quote') IS DISTINCT FROM 'string' OR
    v->>'quote' IS DISTINCT FROM substr(decoded,start_at+1,end_at-start_at) THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='evidence_quote_mismatch'; END IF;
  ELSIF v->>'kind'='stated' OR v ? 'quote' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='evidence_span_required';
  END IF;
 END LOOP;
END $$;

CREATE FUNCTION preparation.save_archived_items(wid uuid,changes jsonb,key uuid,originals jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM preparation.authorize(wid,true);
 IF jsonb_typeof(originals) IS DISTINCT FROM 'object' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_archive_inputs'; END IF;
 PERFORM set_config('egi.archived_inputs',originals::text,true);
 RETURN preparation.save_items(wid,changes,key);
END $$;
REVOKE ALL ON FUNCTION preparation.verified_input_bytes(preparation.inputs),
 preparation.save_archived_items(uuid,jsonb,uuid,jsonb) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION preparation.save_archived_items(uuid,jsonb,uuid,jsonb) TO egi_editorial;
COMMIT;
