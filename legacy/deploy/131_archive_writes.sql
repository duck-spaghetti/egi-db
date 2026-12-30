BEGIN;
CREATE TABLE evidence_archive.intents (
 intent_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 actor_id uuid NOT NULL REFERENCES governance.actors,
 preparation_id uuid NOT NULL REFERENCES editorial.preparation_library,
 request_key uuid NOT NULL,
 fingerprint text NOT NULL,
 body jsonb NOT NULL,
 result jsonb,
 UNIQUE(actor_id,request_key)
);
CREATE FUNCTION evidence_archive.writer() RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 IF NOT pg_has_role(session_user,'egi_archive_writer','MEMBER') THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='archive_writer_required'; END IF;
 RETURN editorial.library_actor();
END $$;
CREATE FUNCTION evidence_archive.begin_write(pid uuid,rkey uuid,body jsonb) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=evidence_archive.writer(); old evidence_archive.intents; result uuid;
BEGIN
 PERFORM editorial.library_authorize(pid,'edit');
 IF rkey IS NULL OR jsonb_typeof(body) IS DISTINCT FROM 'object' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_archive_intent'; END IF;
 IF NOT body ?& ARRAY['domain','resource','original_expected','method','version','extracted_sha256']
  OR jsonb_typeof(body->'original_expected')<>'boolean'
  OR body->>'extracted_sha256' !~ '^[a-f0-9]{64}$'
  OR ((body->>'original_expected')::boolean AND coalesce(body->>'original_sha256','') !~ '^[a-f0-9]{64}$') THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_archive_intent'; END IF;
 PERFORM pg_advisory_xact_lock(hashtextextended(actor::text||rkey::text,130));
 SELECT * INTO old FROM evidence_archive.intents WHERE actor_id=actor AND request_key=rkey;
 IF FOUND THEN
  IF old.preparation_id<>pid OR old.fingerprint<>preparation.digest(body) THEN
   RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='archive_request_conflict'; END IF;
  RETURN old.intent_id;
 END IF;
 INSERT INTO evidence_archive.intents(actor_id,preparation_id,request_key,fingerprint,body)
 VALUES(actor,pid,rkey,preparation.digest(body),body) RETURNING intent_id INTO result;
 RETURN result;
END $$;
CREATE FUNCTION evidence_archive.register_content(domain text,digest text,size bigint,media text,
 region text,bucket text,key text) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE c evidence_archive.contents; existing uuid;
BEGIN
 -- Internal operation: only the trusted finalizer invokes it after byte verification.
 PERFORM pg_advisory_xact_lock(130,1);
 SELECT * INTO c FROM evidence_archive.contents WHERE contents.domain=register_content.domain AND sha256=digest;
 IF FOUND AND c.byte_length<>size THEN
  RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='archive_content_collision'; END IF;
 IF NOT FOUND THEN
  INSERT INTO evidence_archive.contents(domain,sha256,byte_length,media_type)
  VALUES(domain,digest,size,media) RETURNING * INTO c;
 END IF;
 SELECT content_id INTO existing FROM evidence_archive.locations l
 WHERE (l.region,l.bucket,l.object_key)=(register_content.region,register_content.bucket,key);
 IF FOUND AND existing<>c.content_id THEN
  RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='archive_location_collision'; END IF;
 INSERT INTO evidence_archive.locations(content_id,region,bucket,object_key)
 VALUES(c.content_id,region,bucket,key) ON CONFLICT ON CONSTRAINT locations_region_bucket_object_key_key DO NOTHING;
 RETURN c.content_id;
END $$;
CREATE FUNCTION evidence_archive.finish_write(iid uuid,original jsonb,extracted jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=evidence_archive.writer(); i evidence_archive.intents; cid uuid; tid uuid;
 aid uuid; eid uuid; receipt jsonb;
BEGIN
 PERFORM pg_advisory_xact_lock(130,1);
 SELECT * INTO STRICT i FROM evidence_archive.intents WHERE intent_id=iid FOR UPDATE;
 IF i.actor_id<>actor THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_intent_not_found'; END IF;
 PERFORM editorial.library_authorize(i.preparation_id,'edit');
 IF i.result IS NOT NULL THEN RETURN i.result; END IF;
 IF (i.body->>'original_expected')::boolean AND original IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='archive_original_missing'; END IF;
 IF NOT (i.body->>'original_expected')::boolean AND original IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='archive_original_not_expected'; END IF;
 IF extracted IS NULL THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='archive_extraction_missing'; END IF;
 IF extracted->>'sha256' IS DISTINCT FROM i.body->>'extracted_sha256'
  OR (original IS NOT NULL AND original->>'sha256' IS DISTINCT FROM i.body->>'original_sha256') THEN
  RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='archive_intent_digest_mismatch'; END IF;
 IF original IS NOT NULL THEN
  cid:=evidence_archive.register_content(i.body->>'domain',original->>'sha256',
    (original->>'size')::bigint,original->>'media_type',original->>'region',original->>'bucket',original->>'key');
 END IF;
 tid:=evidence_archive.register_content(i.body->>'domain',extracted->>'sha256',
   (extracted->>'size')::bigint,extracted->>'media_type',extracted->>'region',extracted->>'bucket',extracted->>'key');
 INSERT INTO evidence_archive.acquisitions(source_id,resource,acquired_at,original_expected,content_id,metadata)
 VALUES((i.body->>'source_id')::uuid,i.body->>'resource',(i.body->>'acquired_at')::timestamptz,
  (i.body->>'original_expected')::boolean,cid,coalesce(i.body->'metadata','{}')) RETURNING acquisition_id INTO aid;
 INSERT INTO evidence_archive.extractions(acquisition_id,content_id,method,version,configuration)
 VALUES(aid,tid,i.body->>'method',i.body->>'version',coalesce(i.body->'configuration','{}')) RETURNING extraction_id INTO eid;
 INSERT INTO evidence_archive.memberships VALUES(i.preparation_id,aid);
 IF i.body ? 'archive' THEN
  INSERT INTO evidence_archive.cm_aliases VALUES(i.body->>'archive',i.body->>'source_key',aid,eid);
 END IF;
 receipt:=jsonb_build_object('acquisition_id',aid,'extraction_id',eid);
 UPDATE evidence_archive.intents SET result=receipt WHERE intent_id=iid;
 RETURN receipt;
END $$;
CREATE FUNCTION evidence_archive.read_acquisition(pid uuid,aid uuid,eid uuid DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE a evidence_archive.acquisitions; e evidence_archive.extractions; result jsonb;
BEGIN
 PERFORM editorial.library_authorize(pid,'read');
 IF NOT EXISTS(SELECT FROM evidence_archive.memberships WHERE preparation_id=pid AND acquisition_id=aid) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_acquisition_not_found'; END IF;
 SELECT * INTO STRICT a FROM evidence_archive.acquisitions WHERE acquisition_id=aid;
 IF eid IS NOT NULL THEN
  SELECT * INTO e FROM evidence_archive.extractions WHERE acquisition_id=aid AND extraction_id=eid;
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_extraction_not_found'; END IF;
 ELSE
  SELECT * INTO e FROM evidence_archive.extractions WHERE acquisition_id=aid ORDER BY created_at DESC,extraction_id DESC LIMIT 1;
 END IF;
 SELECT jsonb_build_object('acquisition',to_jsonb(a),'extraction',to_jsonb(e),
 'contents',coalesce(jsonb_agg(to_jsonb(c)||jsonb_build_object('locations',
 (SELECT jsonb_agg(to_jsonb(l)) FROM evidence_archive.locations l WHERE l.content_id=c.content_id))),'[]'))
 INTO result FROM evidence_archive.contents c WHERE c.content_id IN (a.content_id,e.content_id);
 RETURN result;
END $$;
CREATE FUNCTION evidence_archive.resolve_cm(pid uuid,archive text,key text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE a evidence_archive.cm_aliases;
BEGIN
 PERFORM editorial.library_authorize(pid,'read');
 SELECT * INTO a FROM evidence_archive.cm_aliases c WHERE c.archive=resolve_cm.archive AND source_key=key;
 IF NOT FOUND THEN RETURN NULL; END IF;
 PERFORM evidence_archive.read_acquisition(pid,a.acquisition_id,a.extraction_id);
 RETURN jsonb_build_object('acquisition_id',a.acquisition_id,'extraction_id',a.extraction_id);
END $$;
CREATE FUNCTION evidence_archive.finish_extraction(iid uuid,extracted jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=evidence_archive.writer(); i evidence_archive.intents;
 aid uuid; eid uuid; cid uuid; receipt jsonb; domain text;
BEGIN
 PERFORM pg_advisory_xact_lock(130,1);
 SELECT * INTO STRICT i FROM evidence_archive.intents WHERE intent_id=iid FOR UPDATE;
 IF i.actor_id<>actor OR i.body->>'operation' IS DISTINCT FROM 'extraction' THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_intent_not_found'; END IF;
 aid:=(i.body->>'acquisition_id')::uuid;
 PERFORM evidence_archive.read_acquisition(i.preparation_id,aid);
 PERFORM editorial.library_authorize(i.preparation_id,'edit');
 IF i.result IS NOT NULL THEN RETURN i.result; END IF;
 SELECT c.domain INTO domain FROM evidence_archive.acquisitions a
 JOIN evidence_archive.extractions e USING(acquisition_id)
 JOIN evidence_archive.contents c ON c.content_id=e.content_id WHERE a.acquisition_id=aid LIMIT 1;
 IF domain IS DISTINCT FROM i.body->>'domain' OR extracted->>'sha256' IS DISTINCT FROM i.body->>'extracted_sha256' THEN
  RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='archive_extraction_input_mismatch'; END IF;
 cid:=evidence_archive.register_content(domain,extracted->>'sha256',(extracted->>'size')::bigint,
  extracted->>'media_type',extracted->>'region',extracted->>'bucket',extracted->>'key');
 INSERT INTO evidence_archive.extractions(acquisition_id,content_id,method,version,configuration)
 VALUES(aid,cid,i.body->>'method',i.body->>'version',coalesce(i.body->'configuration','{}')) RETURNING extraction_id INTO eid;
 receipt:=jsonb_build_object('acquisition_id',aid,'extraction_id',eid);
 UPDATE evidence_archive.intents SET result=receipt WHERE intent_id=iid;
 RETURN receipt;
END $$;
REVOKE ALL ON ALL TABLES IN SCHEMA evidence_archive FROM PUBLIC,egi_library_operator,egi_archive_writer;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA evidence_archive FROM PUBLIC;
GRANT EXECUTE ON FUNCTION evidence_archive.begin_write(uuid,uuid,jsonb),
 evidence_archive.finish_write(uuid,jsonb,jsonb) TO egi_archive_writer;
GRANT EXECUTE ON FUNCTION evidence_archive.finish_extraction(uuid,jsonb) TO egi_archive_writer;
GRANT EXECUTE ON FUNCTION evidence_archive.read_acquisition(uuid,uuid,uuid) TO egi_library_operator;
GRANT EXECUTE ON FUNCTION evidence_archive.resolve_cm(uuid,text,text) TO egi_library_operator;
COMMIT;
