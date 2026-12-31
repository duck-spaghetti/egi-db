BEGIN;
ALTER TABLE preparation.archive_links ADD COLUMN edition_member_id uuid UNIQUE REFERENCES preparation.edition_members;
ALTER TABLE preparation.edition_records ADD COLUMN parsed_value jsonb;
CREATE FUNCTION preparation.register_archived_edition(wid uuid,delivery uuid,manifest jsonb,
 original bytea,idx jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE actor uuid:=preparation.archive_writer(); w preparation.workspaces:=preparation.authorize(wid,true);
 l preparation.archive_links; m jsonb; receipt jsonb; mid uuid; record_row record; fragment text; value jsonb;
BEGIN
 PERFORM evidence_archive.check_restore_gate();
 SELECT * INTO l FROM preparation.archive_links a WHERE a.workspace_id=wid AND a.delivery_id=delivery
  AND a.member_key=manifest#>>'{members,0,key}';
 IF NOT FOUND OR original IS NULL OR encode(sha256(original),'hex') IS DISTINCT FROM
  (SELECT c.sha256 FROM evidence_archive.acquisitions a JOIN evidence_archive.contents c USING(content_id)
   WHERE a.acquisition_id=l.acquisition_id) THEN
  RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='archive_intent_digest_mismatch'; END IF;
 PERFORM preparation.read_acquisition(wid,l.acquisition_id);
 IF NOT EXISTS(SELECT FROM evidence_archive.extractions e WHERE e.acquisition_id=l.acquisition_id
  AND e.method='community-records' AND e.version='1') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='extraction_not_ready'; END IF;
 m:=manifest#>'{members,0}';
 IF NOT EXISTS(SELECT FROM evidence_archive.acquisitions a JOIN evidence_archive.extractions e USING(acquisition_id)
  WHERE a.acquisition_id=l.acquisition_id AND a.metadata->>'format'=m->>'format'
   AND a.metadata->>'encoding'=m->>'encoding' AND e.configuration->>'format'=m->>'format'
   AND e.configuration->>'encoding'=m->>'encoding') THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_edition_member'; END IF;
 IF jsonb_array_length(manifest->'members')<>1 OR m->>'sha256' IS DISTINCT FROM encode(sha256(original),'hex') THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_edition_member'; END IF;
 IF l.edition_member_id IS NULL AND l.expected_revision IS DISTINCT FROM w.metadata_revision THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='metadata_conflict'; END IF;
 -- Reuse the complete legacy index validation in the same transaction.
 receipt:=preparation.register_edition(wid,delivery,manifest,ARRAY[original],jsonb_build_array(idx));
 mid:=(receipt#>>'{members,0,member_id}')::uuid;
 IF l.edition_member_id IS NOT NULL THEN
  IF l.edition_member_id<>mid THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='delivery_conflict'; END IF;
  RETURN receipt;
 END IF;
 FOR record_row IN SELECT r.* FROM preparation.edition_records r JOIN preparation.record_indexes i ON i.id=r.index_id
  WHERE i.member_id=mid LOOP
  fragment:=convert_from(substr(original,record_row.start_byte+1,record_row.end_byte-record_row.start_byte),m->>'encoding');
  IF record_row.start_byte=0 AND left(fragment,1)=chr(65279) THEN fragment:=substr(fragment,2); END IF;
  IF m->>'format'='csv' THEN value:=preparation.csv_values(fragment,coalesce(idx#>>'{settings,delimiter}',','));
  ELSE value:=fragment::jsonb; END IF;
  UPDATE preparation.edition_records SET parsed_value=value
   WHERE index_id=record_row.index_id AND record_no=record_row.record_no;
 END LOOP;
 UPDATE preparation.edition_members SET original=NULL WHERE id=mid;
 UPDATE preparation.archive_links SET edition_member_id=mid WHERE acquisition_id=l.acquisition_id;
 RETURN receipt;
END $$;
ALTER FUNCTION preparation.read_edition_member(uuid,uuid) RENAME TO read_edition_member_legacy;
CREATE FUNCTION preparation.read_edition_member(eid uuid,mid uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb; aid uuid;
BEGIN
 result:=preparation.read_edition_member_legacy(eid,mid);
 SELECT acquisition_id INTO aid FROM preparation.archive_links WHERE edition_member_id=mid;
 IF aid IS NOT NULL THEN
  PERFORM evidence_archive.check_restore_gate();
  IF EXISTS(SELECT FROM evidence_archive.suppressions WHERE acquisition_id=aid) THEN
   RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='edition_unavailable'; END IF;
  result:=result||jsonb_build_object('acquisition_id',aid,'workspace_id',
   (SELECT workspace_id FROM preparation.archive_links WHERE edition_member_id=mid));
 END IF;
 RETURN result;
END $$;
ALTER FUNCTION preparation.resolve_edition_fact(uuid,uuid,integer,jsonb) RENAME TO resolve_edition_fact_legacy;
CREATE FUNCTION preparation.resolve_edition_fact(eid uuid,iid uuid,rn integer,sel jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE rec preparation.edition_records; m preparation.edition_members; ix preparation.record_indexes;
 v jsonb; lid uuid; col integer; relative_path jsonb; path jsonb;
BEGIN
 PERFORM preparation.authorize_edition(eid);
 SELECT * INTO ix FROM preparation.record_indexes WHERE id=iid;
 SELECT * INTO m FROM preparation.edition_members WHERE id=ix.member_id AND edition_id=eid;
 SELECT * INTO rec FROM preparation.edition_records WHERE index_id=iid AND record_no=rn;
 IF m.id IS NULL OR rec.index_id IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='edition_unavailable'; END IF;
 IF m.original IS NOT NULL THEN RETURN preparation.resolve_edition_fact_legacy(eid,iid,rn,sel); END IF;
 PERFORM evidence_archive.check_restore_gate();
 IF EXISTS(SELECT FROM preparation.archive_links l JOIN evidence_archive.suppressions s USING(acquisition_id)
  WHERE l.edition_member_id=m.id) THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='edition_unavailable'; END IF;
 IF rec.parsed_value IS NULL OR NOT EXISTS(SELECT FROM preparation.archive_links WHERE edition_member_id=m.id) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='edition_unavailable'; END IF;
 IF m.format='csv' THEN
  PERFORM preparation.closed(sel,ARRAY['column'],ARRAY['column']);
  IF jsonb_typeof(sel->'column') IS DISTINCT FROM 'number' OR sel->>'column' !~ '^(0|[1-9][0-9]{0,8})$' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_csv_column'; END IF;
  col:=(sel->>'column')::int; v:=rec.parsed_value->col;
 ELSE
  PERFORM preparation.closed(sel,ARRAY['path'],ARRAY['path']); path:=sel->'path';
  IF jsonb_typeof(path) IS DISTINCT FROM 'array' OR jsonb_array_length(path)<jsonb_array_length(rec.path)
   OR EXISTS(SELECT FROM jsonb_array_elements(rec.path) WITH ORDINALITY p(k,n) WHERE k IS DISTINCT FROM path->(n::int-1)) THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_json_path'; END IF;
  SELECT coalesce(jsonb_agg(k ORDER BY n),'[]') INTO relative_path FROM jsonb_array_elements(path) WITH ORDINALITY p(k,n)
   WHERE n>jsonb_array_length(rec.path);
  v:=preparation.json_at(rec.parsed_value,relative_path);
 END IF;
 IF v IS NULL THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='fact_not_found'; END IF;
 INSERT INTO preparation.fact_locators(index_id,record_no,selector) VALUES(iid,rn,sel)
 ON CONFLICT(index_id,record_no,selector) DO NOTHING RETURNING id INTO lid;
 IF lid IS NULL THEN SELECT id INTO lid FROM preparation.fact_locators WHERE index_id=iid AND record_no=rn AND selector=sel; END IF;
 RETURN jsonb_build_object('edition_id',eid,'member_id',m.id,'index_id',iid,'record_no',rn,'selector',sel,
  'start',rec.start_byte,'end',rec.end_byte,'locator_id',lid,'original_value',v);
END $$;
REVOKE ALL ON FUNCTION preparation.register_archived_edition(uuid,uuid,jsonb,bytea,jsonb),
 preparation.read_edition_member(uuid,uuid),preparation.resolve_edition_fact(uuid,uuid,integer,jsonb) FROM PUBLIC;
REVOKE ALL ON FUNCTION preparation.read_edition_member_legacy(uuid,uuid),
 preparation.resolve_edition_fact_legacy(uuid,uuid,integer,jsonb) FROM egi_editorial;
GRANT EXECUTE ON FUNCTION preparation.register_archived_edition(uuid,uuid,jsonb,bytea,jsonb),
 preparation.read_edition_member(uuid,uuid),preparation.resolve_edition_fact(uuid,uuid,integer,jsonb) TO egi_editorial;
CREATE FUNCTION preparation.read_archived_delivery(wid uuid,delivery uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
 PERFORM preparation.authorize(wid);
 PERFORM evidence_archive.check_restore_gate();
 SELECT jsonb_build_object('acquisition_id',l.acquisition_id,'acquisition_status','complete',
  'extraction_status',coalesce(f.state,'pending'),'receipt',f.result,'edition_member_id',l.edition_member_id)
 INTO result FROM preparation.archive_links l LEFT JOIN LATERAL (
  SELECT i.state,i.result FROM evidence_archive.flow_intents i WHERE i.authority='workspace'
   AND i.scope_id=wid AND i.operation='extract' AND i.body->>'acquisition_id'=l.acquisition_id::text
  ORDER BY i.created_at DESC, i.intent_id DESC LIMIT 1
 ) f ON true WHERE l.workspace_id=wid AND l.delivery_id=delivery
  AND NOT EXISTS(SELECT FROM evidence_archive.suppressions s WHERE s.acquisition_id=l.acquisition_id)
  AND (l.edition_member_id IS NULL OR EXISTS(
   SELECT FROM preparation.edition_members m JOIN preparation.editions e ON e.id=m.edition_id
   WHERE m.id=l.edition_member_id AND (e.expires_at IS NULL OR e.expires_at>clock_timestamp())));
 RETURN result;
END $$;
REVOKE ALL ON FUNCTION preparation.read_archived_delivery(uuid,uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION preparation.read_archived_delivery(uuid,uuid) TO egi_editorial;
COMMIT;
