-- EGI-159. Immutable edition-local originals and record indexes.
BEGIN;
CREATE TABLE preparation.editions (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 workspace_id uuid NOT NULL REFERENCES preparation.workspaces,
 source_id uuid NOT NULL REFERENCES sources.registry,
 producer uuid NOT NULL REFERENCES governance.actors,
 delivery_id uuid NOT NULL, receipt_id uuid NOT NULL UNIQUE DEFAULT gen_random_uuid(),
 fingerprint text NOT NULL, received_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 acquired_at timestamptz, expires_at timestamptz, manifest jsonb NOT NULL,
 UNIQUE(workspace_id,producer,delivery_id)
);
CREATE TABLE preparation.edition_members (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 edition_id uuid NOT NULL REFERENCES preparation.editions ON DELETE CASCADE,
 ordinal integer NOT NULL, member_key text NOT NULL,
 format text NOT NULL CHECK(format IN ('csv','json')),
 encoding text NOT NULL CHECK(encoding IN ('UTF8','LATIN1')),
 digest text NOT NULL, original bytea NOT NULL,
 UNIQUE(edition_id,ordinal), UNIQUE(edition_id,member_key)
);
CREATE TABLE preparation.record_indexes (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 member_id uuid NOT NULL REFERENCES preparation.edition_members ON DELETE CASCADE,
 parser_version text NOT NULL, settings jsonb NOT NULL,
 UNIQUE(member_id,parser_version,settings)
);
CREATE TABLE preparation.edition_records (
 index_id uuid NOT NULL REFERENCES preparation.record_indexes ON DELETE CASCADE,
 record_no integer NOT NULL, start_byte integer NOT NULL CHECK(start_byte>=0),
 end_byte integer NOT NULL CHECK(end_byte>=start_byte), path jsonb,
 PRIMARY KEY(index_id,record_no), UNIQUE(index_id,path)
);
CREATE TABLE preparation.fact_locators (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), index_id uuid NOT NULL,
 record_no integer NOT NULL, selector jsonb NOT NULL,
 FOREIGN KEY(index_id,record_no) REFERENCES preparation.edition_records ON DELETE CASCADE,
 UNIQUE(index_id,record_no,selector)
);
CREATE TABLE preparation.edition_work (
 edition_id uuid PRIMARY KEY REFERENCES preparation.editions ON DELETE CASCADE,
 state text NOT NULL DEFAULT 'pending' CHECK(state IN ('pending','done'))
);
CREATE FUNCTION preparation.authorize_edition(eid uuid, writing boolean DEFAULT false)
RETURNS preparation.editions LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE e preparation.editions; w preparation.workspaces;
BEGIN
 SELECT * INTO e FROM preparation.editions WHERE id=eid;
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='edition_unavailable'; END IF;
 w:=preparation.authorize(e.workspace_id,writing);
 IF e.expires_at<=clock_timestamp() OR w.trashed_at<=clock_timestamp()-interval '30 days' THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='edition_unavailable';
 END IF;
 RETURN e;
EXCEPTION WHEN no_data_found THEN
 RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='edition_unavailable';
END $$;

CREATE FUNCTION preparation.edition_receipt(e preparation.editions) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT jsonb_build_object('edition_id',e.id,'delivery_id',e.delivery_id,'receipt_id',e.receipt_id,
  'received_at',e.received_at,'members',(SELECT jsonb_agg(jsonb_build_object(
     'member_id',m.id,'member_key',m.member_key,'index_id',i.id) ORDER BY m.ordinal)
   FROM preparation.edition_members m JOIN preparation.record_indexes i ON i.member_id=m.id
   WHERE m.edition_id=e.id))
$$;

-- Follow typed JSON path components; JSON null is distinct from a missing path.
CREATE FUNCTION preparation.json_at(doc jsonb,path jsonb) RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp AS $$
DECLARE part jsonb; v jsonb:=doc;
BEGIN
 IF jsonb_typeof(path)<>'array' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_json_path'; END IF;
 FOR part IN SELECT value FROM jsonb_array_elements(path) LOOP
  IF jsonb_typeof(part)='string' AND jsonb_typeof(v)='object' THEN v:=v->(part#>>'{}');
  ELSIF jsonb_typeof(part)='number' AND part::text~'^(0|[1-9][0-9]{0,8})$' AND jsonb_typeof(v)='array' THEN v:=v->(part::text::integer);
  ELSE RETURN NULL; END IF;
 END LOOP;
 RETURN v;
END $$;

-- Decode just one logical CSV record. Preserve quoted line breaks and doubled quotes.
CREATE FUNCTION preparation.csv_values(record text, delimiter text) RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp AS $$
DECLARE parts text[]:='{}'; field text:=''; pos int:=1; c text; quoted boolean:=false; closed boolean:=false;
BEGIN
 IF char_length(delimiter)<>1 OR delimiter IN ('"',chr(10),chr(13)) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_csv_delimiter'; END IF;
 record:=regexp_replace(record,E'(\r\n|\r|\n)$','');
 WHILE pos<=length(record) LOOP
  c:=substr(record,pos,1);
  IF quoted THEN
   IF c='"' AND substr(record,pos+1,1)='"' THEN field:=field||c; pos:=pos+1;
   ELSIF c='"' THEN quoted:=false; closed:=true;
   ELSE field:=field||c; END IF;
  ELSIF c=delimiter THEN parts:=array_append(parts,field); field:=''; closed:=false;
  ELSIF c='"' AND field='' AND NOT closed THEN quoted:=true;
  ELSIF closed OR c IN ('"',chr(10),chr(13)) THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_csv_record';
  ELSE field:=field||c; END IF;
  pos:=pos+1;
 END LOOP;
 IF quoted THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_csv_record'; END IF;
 RETURN to_jsonb(array_append(parts,field));
END $$;

CREATE FUNCTION preparation.register_edition(wid uuid,delivery_id uuid,manifest jsonb,bodies bytea[],indexes jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE w preparation.workspaces:=preparation.authorize(wid,true); e preparation.editions; actor uuid:=preparation.actor();
 fp text; part jsonb; ix jsonb; rec jsonb; n int:=0; rn int; prev int; lo int; hi int; mid uuid; iid uuid;
 bytes bytea; decoded text; whole jsonb; fragment text; hashes jsonb; record_path jsonb; collection jsonb; tagged_text text;
 tags jsonb; tag_prefix text;
BEGIN
 PERFORM preparation.closed(manifest,ARRAY['members','scope','source_version','source_date','acquired_at','complete','expires_at','scope_version'],ARRAY['members','scope']);
 IF delivery_id IS NULL OR jsonb_typeof(manifest->'members')<>'array' OR jsonb_typeof(manifest->'scope')<>'object'
 OR jsonb_typeof(indexes) IS DISTINCT FROM 'array' OR coalesce(cardinality(bodies),0)<1
 OR cardinality(bodies)<>jsonb_array_length(manifest->'members') OR cardinality(bodies)<>jsonb_array_length(indexes)
 OR array_position(bodies,NULL::bytea) IS NOT NULL OR array_lower(bodies,1)<>1
 OR (manifest ? 'complete' AND jsonb_typeof(manifest->'complete')<>'boolean')
 OR (manifest->'complete'='true'::jsonb AND manifest->'scope'='{}'::jsonb) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_edition_manifest'; END IF;
 SELECT jsonb_agg(encode(sha256(b),'hex') ORDER BY ord) INTO hashes FROM unnest(bodies) WITH ORDINALITY AS t(b,ord);
 fp:=preparation.digest(jsonb_build_array(manifest,hashes,indexes));
 SELECT * INTO e FROM preparation.editions x WHERE x.workspace_id=wid AND x.producer=actor AND x.delivery_id=register_edition.delivery_id;
 IF FOUND THEN
  PERFORM preparation.authorize_edition(e.id);
  IF e.fingerprint<>fp THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='delivery_conflict'; END IF;
  RETURN preparation.edition_receipt(e);
 END IF;
 IF EXISTS(SELECT FROM preparation.requests r WHERE r.workspace_id=wid AND r.actor_id=actor AND r.request_key=delivery_id) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='edition_unavailable'; END IF;
 IF (manifest->>'expires_at')::timestamptz<=clock_timestamp() THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='edition_expired'; END IF;
 INSERT INTO preparation.editions(workspace_id,source_id,producer,delivery_id,fingerprint,manifest,acquired_at,expires_at)
 VALUES(wid,w.source_id,actor,delivery_id,fp,manifest,(manifest->>'acquired_at')::timestamptz,(manifest->>'expires_at')::timestamptz) RETURNING * INTO e;
 FOR part IN SELECT value FROM jsonb_array_elements(manifest->'members') LOOP
  ix:=indexes->n; bytes:=bodies[n+1];
  PERFORM preparation.closed(part,ARRAY['key','format','encoding','sha256'],ARRAY['key','format','encoding','sha256']);
  PERFORM preparation.closed(ix,ARRAY['parser_version','settings','records'],ARRAY['parser_version','settings','records']);
  IF length(btrim(part->>'key')) NOT BETWEEN 1 AND 1000 OR part->>'sha256' IS DISTINCT FROM hashes->>n
   OR jsonb_typeof(ix->'records') IS DISTINCT FROM 'array' OR jsonb_typeof(ix->'settings') IS DISTINCT FROM 'object'
   OR coalesce(length(ix->>'parser_version'),0)=0 THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_edition_member'; END IF;
  decoded:=convert_from(bytes,part->>'encoding');
  IF part->>'format'='json' THEN
   IF NOT (ltrim(decoded,chr(65279)) IS JSON WITH UNIQUE KEYS) THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_json_member'; END IF;
   whole:=ltrim(decoded,chr(65279))::jsonb;
   record_path:=coalesce(ix#>'{settings,record_path}','[]');
   collection:=preparation.json_at(whole,record_path);
   IF jsonb_typeof(collection) NOT IN ('object','array') OR collection IS NULL OR
      jsonb_array_length(ix->'records')<>(CASE WHEN jsonb_typeof(collection)='array' THEN jsonb_array_length(collection) ELSE 1 END) THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='incomplete_json_index'; END IF;
   tag_prefix:=gen_random_uuid()::text;
  END IF;
  INSERT INTO preparation.edition_members(edition_id,ordinal,member_key,format,encoding,digest,original)
   VALUES(e.id,n,part->>'key',part->>'format',part->>'encoding',part->>'sha256',bytes) RETURNING id INTO mid;
  INSERT INTO preparation.record_indexes(member_id,parser_version,settings) VALUES(mid,ix->>'parser_version',ix->'settings') RETURNING id INTO iid;
  rn:=0; prev:=0;
  FOR rec IN SELECT value FROM jsonb_array_elements(ix->'records') LOOP
   lo:=(rec->>'start')::int; hi:=(rec->>'end')::int;
   IF lo IS NULL OR hi IS NULL OR lo<prev OR hi<lo OR hi>octet_length(bytes) THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_record_range'; END IF;
   fragment:=convert_from(substr(bytes,lo+1,hi-lo),part->>'encoding');
   IF rn=0 AND lo=0 THEN fragment:=ltrim(fragment,chr(65279)); END IF;
   IF part->>'format'='json' THEN
    IF rec->'path' IS DISTINCT FROM (CASE WHEN jsonb_typeof(collection)='array' THEN record_path||to_jsonb(rn) ELSE record_path END)
     OR jsonb_typeof(fragment::jsonb) IS DISTINCT FROM 'object' THEN
     RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_record_path'; END IF;
   ELSE
    IF rec ? 'path' OR lo<>prev OR (hi<octet_length(bytes) AND right(fragment,1) NOT IN (chr(10),chr(13))) THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_csv_range'; END IF;
    PERFORM preparation.csv_values(fragment,coalesce(ix#>>'{settings,delimiter}',','));
   END IF;
   INSERT INTO preparation.edition_records VALUES(iid,rn,lo,hi,rec->'path');
   prev:=hi; rn:=rn+1;
  END LOOP;
  IF part->>'format'='json' THEN
   -- Replace each indexed byte span once by a fresh numbered token. Resolving those tokens
   -- in the document proves physical positions even when two objects have identical values.
   SELECT string_agg(convert_from(substr(bytes,previous_end+1,start_byte-previous_end),part->>'encoding')
           ||to_jsonb(tag_prefix||record_no)::text,'' ORDER BY record_no),jsonb_agg(tag_prefix||record_no ORDER BY record_no)
   INTO tagged_text,tags FROM (SELECT r.*,lag(end_byte,1,0) OVER(ORDER BY record_no) AS previous_end
                              FROM preparation.edition_records r WHERE index_id=iid) positions;
   tagged_text:=coalesce(tagged_text,'')||convert_from(substr(bytes,prev+1),part->>'encoding');
   IF preparation.json_at(ltrim(tagged_text,chr(65279))::jsonb,record_path) IS DISTINCT FROM
      (CASE WHEN jsonb_typeof(collection)='array' THEN coalesce(tags,'[]'::jsonb) ELSE tags->0 END) THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_record_path'; END IF;
  END IF;
  IF part->>'format'='csv' AND prev<>octet_length(bytes) THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='incomplete_csv_index'; END IF;
  n:=n+1;
 END LOOP;
 INSERT INTO preparation.edition_work(edition_id) VALUES(e.id);
 PERFORM preparation.receipt(wid,'edition',to_jsonb(fp),delivery_id,jsonb_build_object('edition_id',e.id));
 RETURN preparation.edition_receipt(e);
END $$;

CREATE FUNCTION preparation.read_edition_receipt(wid uuid,delivery uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE e preparation.editions;
BEGIN
 PERFORM preparation.authorize(wid);
 SELECT * INTO e FROM preparation.editions WHERE workspace_id=wid AND delivery_id=delivery AND producer=preparation.actor();
 PERFORM preparation.authorize_edition(e.id);
 RETURN preparation.edition_receipt(e);
END $$;
CREATE FUNCTION preparation.list_workspace_editions(wid uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE w preparation.workspaces:=preparation.authorize(wid);
BEGIN
 IF w.trashed_at<=clock_timestamp()-interval '30 days' THEN RETURN '{"editions":[]}'; END IF;
 RETURN jsonb_build_object('editions',coalesce((SELECT jsonb_agg(preparation.edition_receipt(e) ORDER BY received_at DESC,e.id)
  FROM preparation.editions e WHERE workspace_id=wid AND (expires_at IS NULL OR expires_at>clock_timestamp())),'[]'::jsonb));
END $$;
CREATE FUNCTION preparation.read_edition_member(eid uuid,mid uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
 PERFORM preparation.authorize_edition(eid);
 SELECT jsonb_build_object('edition_id',eid,'member_id',mid,'index_id',i.id,'member_key',m.member_key,
  'original_base64',encode(m.original,'base64'),'format',m.format,'encoding',m.encoding,'sha256',m.digest,
  'settings',i.settings,'parser_version',i.parser_version)
 INTO result FROM preparation.edition_members m JOIN preparation.record_indexes i ON i.member_id=m.id
 WHERE m.id=mid AND m.edition_id=eid;
 IF result IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='edition_unavailable'; END IF;
 RETURN result;
END $$;
CREATE FUNCTION preparation.resolve_edition_fact(eid uuid,iid uuid,rn integer,sel jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE rec preparation.edition_records; m preparation.edition_members; ix preparation.record_indexes;
 fragment text; v jsonb; lid uuid; relative_path jsonb; path jsonb; col integer;
BEGIN
 PERFORM preparation.authorize_edition(eid);
 SELECT * INTO ix FROM preparation.record_indexes WHERE id=iid;
 SELECT * INTO m FROM preparation.edition_members WHERE id=ix.member_id AND edition_id=eid;
 SELECT * INTO rec FROM preparation.edition_records WHERE index_id=iid AND record_no=rn;
 IF m.id IS NULL OR rec.index_id IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='edition_unavailable'; END IF;
 fragment:=convert_from(substr(m.original,rec.start_byte+1,rec.end_byte-rec.start_byte),m.encoding);
 IF rec.start_byte=0 AND left(fragment,1)=chr(65279) THEN fragment:=substr(fragment,2); END IF;
 IF m.format='csv' THEN
  PERFORM preparation.closed(sel,ARRAY['column'],ARRAY['column']);
  IF jsonb_typeof(sel->'column') IS DISTINCT FROM 'number' OR (sel->>'column') !~ '^(0|[1-9][0-9]{0,8})$' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_csv_column'; END IF;
  col:=(sel->>'column')::int;
  v:=preparation.csv_values(fragment,coalesce(ix.settings->>'delimiter',','))->col;
 ELSE
  PERFORM preparation.closed(sel,ARRAY['path'],ARRAY['path']); path:=sel->'path';
  IF jsonb_typeof(path) IS DISTINCT FROM 'array' OR jsonb_array_length(path)<jsonb_array_length(rec.path)
   OR EXISTS(SELECT FROM jsonb_array_elements(rec.path) WITH ORDINALITY p(k,n) WHERE k IS DISTINCT FROM path->(n::int-1)) THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_json_path'; END IF;
  SELECT coalesce(jsonb_agg(k ORDER BY n),'[]'::jsonb) INTO relative_path FROM jsonb_array_elements(path) WITH ORDINALITY p(k,n) WHERE n>jsonb_array_length(rec.path);
  v:=preparation.json_at(fragment::jsonb,relative_path);
 END IF;
 IF v IS NULL THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='fact_not_found'; END IF;
 INSERT INTO preparation.fact_locators(index_id,record_no,selector) VALUES(iid,rn,sel)
 ON CONFLICT(index_id,record_no,selector) DO NOTHING RETURNING id INTO lid;
 IF lid IS NULL THEN SELECT id INTO lid FROM preparation.fact_locators WHERE index_id=iid AND record_no=rn AND selector=sel; END IF;
 RETURN jsonb_build_object('edition_id',eid,'member_id',m.id,'index_id',iid,'record_no',rn,'selector',sel,
 'start',rec.start_byte,'end',rec.end_byte,'locator_id',lid,'original_value',v);
END $$;
CREATE FUNCTION preparation.read_edition_fact(lid uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE f preparation.fact_locators; eid uuid;
BEGIN
 SELECT * INTO f FROM preparation.fact_locators WHERE id=lid;
 SELECT m.edition_id INTO eid FROM preparation.record_indexes i JOIN preparation.edition_members m ON m.id=i.member_id WHERE i.id=f.index_id;
 RETURN preparation.resolve_edition_fact(eid,f.index_id,f.record_no,f.selector);
END $$;

-- Drop expired blobs during the same retention transaction as the legacy cleanup.
ALTER FUNCTION preparation.purge_trash() RENAME TO purge_trash_before_editions;
CREATE FUNCTION preparation.purge_trash() RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb; removed bigint;
BEGIN
 result:=preparation.purge_trash_before_editions();
 DELETE FROM preparation.editions e USING preparation.workspaces w WHERE e.workspace_id=w.id
  AND (w.state='purged' OR e.expires_at<=clock_timestamp());
 GET DIAGNOSTICS removed=ROW_COUNT;
 RETURN result||jsonb_build_object('editions',removed);
END $$;
REVOKE ALL ON FUNCTION preparation.purge_trash_before_editions() FROM egi_retention;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA preparation FROM PUBLIC;
GRANT EXECUTE ON FUNCTION preparation.purge_trash() TO egi_retention;
GRANT EXECUTE ON FUNCTION preparation.list_workspace_editions(uuid),preparation.register_edition(uuid,uuid,jsonb,bytea[],jsonb),preparation.read_edition_receipt(uuid,uuid),
 preparation.read_edition_member(uuid,uuid),preparation.resolve_edition_fact(uuid,uuid,integer,jsonb),preparation.read_edition_fact(uuid) TO egi_editorial;
COMMIT;
