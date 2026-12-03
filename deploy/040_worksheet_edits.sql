-- EGI-163. Edition-owned worksheet revisions share the access and expiry of their original.
BEGIN;
CREATE TABLE preparation.worksheet_rows (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), edition_id uuid NOT NULL REFERENCES preparation.editions ON DELETE CASCADE,
 index_id uuid NOT NULL, record_no integer NOT NULL, display_order bigint GENERATED ALWAYS AS IDENTITY,
 head uuid NOT NULL, FOREIGN KEY(index_id,record_no) REFERENCES preparation.edition_records ON DELETE CASCADE
);
CREATE INDEX worksheet_page ON preparation.worksheet_rows(edition_id,display_order);
CREATE TABLE preparation.worksheet_versions (
 id uuid PRIMARY KEY, row_id uuid NOT NULL REFERENCES preparation.worksheet_rows ON DELETE CASCADE,
 parent uuid, cells jsonb NOT NULL, selected boolean NOT NULL, state text NOT NULL CHECK(state IN ('review','abandoned')),
 actor uuid NOT NULL REFERENCES governance.actors, created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 UNIQUE(row_id,id), FOREIGN KEY(row_id,parent) REFERENCES preparation.worksheet_versions(row_id,id) DEFERRABLE INITIALLY DEFERRED
);
ALTER TABLE preparation.worksheet_rows ADD FOREIGN KEY(id,head) REFERENCES preparation.worksheet_versions(row_id,id) DEFERRABLE INITIALLY DEFERRED;
CREATE TABLE preparation.mapping_versions (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), edition_id uuid NOT NULL REFERENCES preparation.editions ON DELETE CASCADE,
 parent uuid, mapping jsonb NOT NULL, actor uuid NOT NULL REFERENCES governance.actors,
 sequence bigint GENERATED ALWAYS AS IDENTITY, UNIQUE(edition_id,id),
 FOREIGN KEY(edition_id,parent) REFERENCES preparation.mapping_versions(edition_id,id) DEFERRABLE INITIALLY DEFERRED
);
CREATE INDEX worksheet_mapping_latest ON preparation.mapping_versions(edition_id,sequence DESC);
CREATE TABLE preparation.worksheet_proposals (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), row_id uuid NOT NULL REFERENCES preparation.worksheet_rows ON DELETE CASCADE,
 expected_head uuid NOT NULL, field text NOT NULL, value jsonb NOT NULL, locator_id uuid NOT NULL REFERENCES preparation.fact_locators ON DELETE CASCADE,
 context_heads jsonb NOT NULL, citation jsonb, status text NOT NULL CHECK(status IN ('pending','stale','applied','conflict')),
 FOREIGN KEY(row_id,expected_head) REFERENCES preparation.worksheet_versions(row_id,id) ON DELETE CASCADE
);
CREATE INDEX worksheet_proposals_by_row ON preparation.worksheet_proposals(row_id);
CREATE FUNCTION preparation.seed_worksheet(eid uuid) RETURNS void
LANGUAGE sql SET search_path=pg_catalog,pg_temp AS $$
 WITH created AS (
  INSERT INTO preparation.worksheet_rows(edition_id,index_id,record_no,head)
  SELECT eid,i.id,r.record_no,gen_random_uuid() FROM preparation.edition_members m
  JOIN preparation.record_indexes i ON i.member_id=m.id JOIN preparation.edition_records r ON r.index_id=i.id
  WHERE m.edition_id=eid AND (m.format='json' OR (
    NOT (coalesce((i.settings->>'header')::boolean,false) AND r.record_no=coalesce((i.settings->>'header_record')::int,0))
    AND btrim(convert_from(substr(m.original,r.start_byte+1,r.end_byte-r.start_byte),m.encoding),chr(13)||chr(10)||chr(65279))<>''))
  ORDER BY m.ordinal,r.record_no RETURNING *
 )
 INSERT INTO preparation.worksheet_versions(id,row_id,cells,selected,state,actor)
 SELECT c.head,c.id,'{}',false,'review',e.producer FROM created c JOIN preparation.editions e ON e.id=c.edition_id;
$$;
CREATE FUNCTION preparation.seed_new_worksheet() RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN PERFORM preparation.seed_worksheet(NEW.edition_id); RETURN NEW; END $$;
CREATE TRIGGER seed_new_worksheet AFTER INSERT ON preparation.edition_work FOR EACH ROW EXECUTE FUNCTION preparation.seed_new_worksheet();
SELECT preparation.seed_worksheet(id) FROM preparation.editions;
CREATE FUNCTION preparation.worksheet_summary(vid uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT jsonb_build_object('row_id',r.id,'head',v.id,'edition_id',r.edition_id,'index_id',r.index_id,'record_no',r.record_no,
 'member_id',i.member_id,'cells',v.cells,'selected',v.selected,'state',v.state)
 FROM preparation.worksheet_versions v JOIN preparation.worksheet_rows r ON r.id=v.row_id
 JOIN preparation.record_indexes i ON i.id=r.index_id WHERE v.id=vid
$$;
CREATE FUNCTION preparation.read_worksheet(eid uuid,offset_rows integer DEFAULT 0,limit_rows integer DEFAULT 100)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE mapping preparation.mapping_versions; rows jsonb;
BEGIN
 PERFORM preparation.authorize_edition(eid);
 IF offset_rows IS NULL OR offset_rows<0 OR limit_rows IS NULL OR limit_rows NOT BETWEEN 1 AND 100 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_worksheet_page'; END IF;
 SELECT * INTO mapping FROM preparation.mapping_versions WHERE edition_id=eid ORDER BY sequence DESC LIMIT 1;
 SELECT coalesce(jsonb_agg(preparation.worksheet_summary(r.head)||jsonb_build_object('proposals',coalesce((
  SELECT jsonb_agg(jsonb_build_object('proposal_id',p.id,'field',p.field,'value',p.value,'status',p.status,'locator_id',p.locator_id,'citation',p.citation) ORDER BY p.id)
  FROM preparation.worksheet_proposals p WHERE p.row_id=r.id),'[]')) ORDER BY display_order),'[]') INTO rows
 FROM (SELECT * FROM preparation.worksheet_rows WHERE edition_id=eid ORDER BY display_order OFFSET offset_rows LIMIT limit_rows) r;
 RETURN jsonb_build_object('edition_id',eid,'rows',rows,'total',(SELECT count(*) FROM preparation.worksheet_rows WHERE edition_id=eid),
 'mapping_version',mapping.id,'mapping',mapping.mapping);
END $$;
-- A single workspace write lock serializes edits, receipts and grant checks.
CREATE FUNCTION preparation.worksheet_row(wid uuid,rid uuid) RETURNS preparation.worksheet_rows
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE r preparation.worksheet_rows; e preparation.editions;
BEGIN
 SELECT * INTO r FROM preparation.worksheet_rows WHERE id=rid;
 e:=preparation.authorize_edition(r.edition_id);
 IF e.workspace_id<>wid THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='worksheet_row_unavailable'; END IF;
 RETURN r;
END $$;
CREATE FUNCTION preparation.worksheet_version(r preparation.worksheet_rows,new_cells jsonb,new_selected boolean,new_state text)
RETURNS uuid LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE previous preparation.worksheet_versions; vid uuid:=gen_random_uuid();
BEGIN
 SELECT * INTO STRICT previous FROM preparation.worksheet_versions WHERE id=r.head;
 IF (previous.cells,previous.selected,previous.state) IS NOT DISTINCT FROM (new_cells,new_selected,new_state) THEN RETURN r.head; END IF;
 INSERT INTO preparation.worksheet_versions(id,row_id,parent,cells,selected,state,actor)
 VALUES(vid,r.id,r.head,new_cells,new_selected,new_state,preparation.actor());
 UPDATE preparation.worksheet_rows SET head=vid WHERE id=r.id;
 RETURN vid;
END $$;
-- Receipts retain only opaque IDs. Rebuild values from exact revisions after current access/expiry checks.
CREATE FUNCTION preparation.worksheet_result(wid uuid,receipt jsonb) RETURNS jsonb
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb:='[]'; ref jsonb; summary jsonb;
BEGIN
 FOR ref IN SELECT value FROM jsonb_array_elements(receipt->'versions') LOOP
  summary:=preparation.worksheet_summary((ref#>>'{}')::uuid);
  PERFORM preparation.worksheet_row(wid,(summary->>'row_id')::uuid);
  result:=result||jsonb_build_array(summary);
 END LOOP;
 RETURN receipt-'versions'||jsonb_build_object('rows',result);
END $$;
CREATE FUNCTION preparation.add_worksheet_row(eid uuid,iid uuid,rn integer,key uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE e preparation.editions:=preparation.authorize_edition(eid,true); body jsonb:=jsonb_build_array(eid,iid,rn);
 receipt jsonb; r preparation.worksheet_rows;
BEGIN
 receipt:=preparation.replay(e.workspace_id,'worksheet_add',body,key);
 IF receipt IS NULL THEN
  IF NOT EXISTS(SELECT FROM preparation.worksheet_rows WHERE edition_id=eid AND index_id=iid AND record_no=rn) THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_worksheet_origin'; END IF;
  INSERT INTO preparation.worksheet_rows(edition_id,index_id,record_no,head) VALUES(eid,iid,rn,gen_random_uuid()) RETURNING * INTO r;
  INSERT INTO preparation.worksheet_versions(id,row_id,cells,selected,state,actor) VALUES(r.head,r.id,'{}',false,'review',preparation.actor());
  receipt:=preparation.receipt(e.workspace_id,'worksheet_add',body,key,jsonb_build_object('versions',jsonb_build_array(r.head)));
 END IF;
 RETURN preparation.worksheet_result(e.workspace_id,receipt)#>'{rows,0}';
END $$;
-- Attach the source assertion independently of the editor's chosen value.
CREATE FUNCTION preparation.worksheet_cell(old_cell jsonb,new_value jsonb,fact jsonb,manual_edit boolean,reason text)
RETURNS jsonb LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE cell jsonb:=coalesce(old_cell,'{}'); evidence jsonb:=coalesce(cell->'evidence','[]');
 lid jsonb:=fact->'locator_id'; original jsonb:=fact->'original_value'; chosen jsonb; is_manual boolean;
BEGIN
 is_manual:=manual_edit OR coalesce((cell->>'manual')::boolean,false);
 chosen:=CASE WHEN manual_edit OR NOT is_manual THEN new_value ELSE cell->'value' END;
 IF fact IS NOT NULL THEN
  IF NOT cell ? 'original_locator_id' THEN cell:=cell||jsonb_build_object('original_locator_id',lid,'original_value',original); END IF;
  IF NOT EXISTS(SELECT FROM jsonb_array_elements(evidence) e WHERE e->'locator_id'=lid) THEN
   evidence:=evidence||jsonb_build_array(jsonb_build_object('locator_id',lid,'value',original)); END IF;
  cell:=cell||jsonb_build_object('locator_id',lid);
 END IF;
 SELECT coalesce(jsonb_agg(e||jsonb_build_object('role',CASE WHEN e->'value'=chosen OR (e ? 'accepted_value' AND (e->'accepted_value'=chosen OR
   (old_cell ? 'schedule_basis' AND EXISTS(SELECT FROM jsonb_array_elements(CASE WHEN jsonb_typeof(chosen)='array' THEN chosen ELSE '[]' END) member
                                    WHERE member=e->'accepted_value')))) THEN 'supporting' ELSE 'conflicting' END) ORDER BY n),'[]')
 INTO evidence FROM jsonb_array_elements(evidence) WITH ORDINALITY t(e,n);
 IF manual_edit AND (old_cell->'manual' IS DISTINCT FROM 'true'::jsonb OR old_cell->'value' IS DISTINCT FROM chosen
                      OR reason IS NOT NULL AND reason IS DISTINCT FROM old_cell->>'reason') THEN
  cell:=cell||jsonb_build_object('author',preparation.actor(),'reason',reason);
 END IF;
 cell:=cell||jsonb_build_object('value',chosen,'manual',is_manual,'evidence',evidence,'conflict',
    is_manual AND EXISTS(SELECT FROM jsonb_array_elements(evidence) e WHERE e->'locator_id'=cell->'locator_id' AND e->>'role'='conflicting'));
 -- Only accepted sibling schedules may extend the same frozen interpretation.
 IF cell IS DISTINCT FROM old_cell THEN cell:=cell-'schedule_basis'; END IF;
 RETURN cell;
END $$;
CREATE FUNCTION preparation.save_worksheet_rows(wid uuid,changes jsonb,key uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE receipt jsonb; revisions jsonb:='[]'; ch jsonb; r preparation.worksheet_rows; v preparation.worksheet_versions;
 cells jsonb; col record; fact jsonb; vid uuid;
BEGIN
 PERFORM preparation.authorize(wid,true);
 receipt:=preparation.replay(wid,'worksheet_save',changes,key);
 IF receipt IS NOT NULL THEN RETURN preparation.worksheet_result(wid,receipt); END IF;
 IF jsonb_typeof(changes) IS DISTINCT FROM 'array' OR jsonb_array_length(changes) NOT BETWEEN 1 AND 1000 OR EXISTS(
 SELECT FROM jsonb_array_elements(changes) c GROUP BY c->>'row_id' HAVING count(*)>1) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_worksheet_selection'; END IF;
 FOR ch IN SELECT value FROM jsonb_array_elements(changes) LOOP
  PERFORM preparation.closed(ch,ARRAY['row_id','expected_head','cells','selected','state'],ARRAY['row_id','expected_head']);
  r:=preparation.worksheet_row(wid,(ch->>'row_id')::uuid);
  IF r.head IS DISTINCT FROM (ch->>'expected_head')::uuid THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='worksheet_head_conflict'; END IF;
  SELECT * INTO STRICT v FROM preparation.worksheet_versions WHERE id=r.head;
  IF (ch ? 'selected' AND jsonb_typeof(ch->'selected')<>'boolean') OR
   (ch ? 'state' AND coalesce(ch->>'state','') NOT IN ('review','abandoned')) THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_worksheet_edit'; END IF;
  cells:=v.cells;
  FOR col IN SELECT * FROM jsonb_each(ch->'cells') LOOP
   IF col.key !~ '^[a-z][a-z0-9_]{0,63}$' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_worksheet_field'; END IF;
   PERFORM preparation.closed(col.value,ARRAY['value','locator_id','reason'],ARRAY['value']);
   fact:=NULL;
   IF col.value->>'locator_id' IS NOT NULL THEN
    fact:=preparation.read_edition_fact((col.value->>'locator_id')::uuid);
    IF (fact->>'edition_id')::uuid<>r.edition_id THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='worksheet_evidence_mismatch'; END IF;
   END IF;
   IF cells#>>ARRAY[col.key,'manual']='true' AND cells#>ARRAY[col.key,'value'] IS DISTINCT FROM col.value->'value'
   AND coalesce(btrim(col.value->>'reason'),'')='' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='worksheet_reason_required'; END IF;
   cells:=jsonb_set(cells,ARRAY[col.key],preparation.worksheet_cell(cells->col.key,col.value->'value',fact,true,col.value->>'reason'));
  END LOOP;
  vid:=preparation.worksheet_version(r,cells,coalesce((ch->>'selected')::boolean,v.selected),coalesce(ch->>'state',v.state));
  revisions:=revisions||to_jsonb(vid);
 END LOOP;
 receipt:=preparation.receipt(wid,'worksheet_save',changes,key,jsonb_build_object('versions',revisions));
 RETURN preparation.worksheet_result(wid,receipt);
END $$;
CREATE FUNCTION preparation.remap_worksheet(wid uuid,expected uuid,heads jsonb,mapping jsonb,key uuid,preview boolean)
RETURNS jsonb LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE e preparation.editions; current_map preparation.mapping_versions; mid uuid;
 body jsonb:=jsonb_build_array(expected,heads,mapping); receipt jsonb; rows jsonb:='[]'; versions jsonb:='[]';
 item record; col record; r preparation.worksheet_rows; v preparation.worksheet_versions;
 selector jsonb; rec preparation.edition_records; cells jsonb; fact jsonb; vid uuid;
BEGIN
 PERFORM preparation.authorize(wid,true);
 PERFORM preparation.closed(mapping,ARRAY['edition_id','index_id','fields'],ARRAY['edition_id','index_id','fields']);
 e:=preparation.authorize_edition((mapping->>'edition_id')::uuid);
 IF e.workspace_id<>wid THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='edition_unavailable'; END IF;
 IF NOT preview THEN
  receipt:=preparation.replay(wid,'worksheet_remap',body,key);
  IF receipt IS NOT NULL THEN RETURN preparation.worksheet_result(wid,receipt); END IF;
 END IF;
 SELECT * INTO current_map FROM preparation.mapping_versions WHERE edition_id=e.id ORDER BY sequence DESC LIMIT 1;
 IF NOT preview AND current_map.id IS DISTINCT FROM expected THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='worksheet_mapping_conflict'; END IF;
 IF jsonb_typeof(heads) IS DISTINCT FROM 'object' OR heads='{}' OR jsonb_typeof(mapping->'fields') IS DISTINCT FROM 'object'
 THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_worksheet_selection'; END IF;
 FOR item IN SELECT * FROM jsonb_each_text(heads) LOOP
  r:=preparation.worksheet_row(wid,item.key::uuid);
  IF r.edition_id<>e.id OR r.index_id IS DISTINCT FROM (mapping->>'index_id')::uuid THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='worksheet_origin_mismatch'; END IF;
  IF r.head IS DISTINCT FROM item.value::uuid THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='worksheet_head_conflict'; END IF;
  SELECT * INTO STRICT v FROM preparation.worksheet_versions WHERE id=r.head;
  SELECT * INTO STRICT rec FROM preparation.edition_records WHERE index_id=r.index_id AND record_no=r.record_no;
  -- Rebuild the selected projection. Manual decisions survive even when a selector disappears.
  -- Preserve editorial evidence but detach the worker binding until the new selector resolves.
  SELECT coalesce(jsonb_object_agg(existing.key,CASE WHEN existing.value ? 'mapping_locator_id'
    THEN (existing.value-'mapping_locator_id'-'schedule_basis')||jsonb_build_object('conflict',false) ELSE existing.value END),'{}')
  INTO cells FROM jsonb_each(v.cells) AS existing(key,value) WHERE existing.value->'manual'='true';
  FOR col IN SELECT * FROM jsonb_each(mapping->'fields') LOOP
   IF col.key !~ '^[a-z][a-z0-9_]{0,63}$' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_worksheet_field'; END IF;
   selector:=col.value;
   IF rec.path IS NOT NULL THEN
    PERFORM preparation.closed(selector,ARRAY['relative_path'],ARRAY['relative_path']);
    IF jsonb_typeof(selector->'relative_path') IS DISTINCT FROM 'array' OR EXISTS(
     SELECT FROM jsonb_array_elements(selector->'relative_path') component
     WHERE jsonb_typeof(component)<>'string' AND NOT (jsonb_typeof(component)='number' AND component::text ~ '^(0|[1-9][0-9]{0,8})$')) THEN
     RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_json_path'; END IF;
    selector:=jsonb_build_object('path',rec.path||(selector->'relative_path'));
   END IF;
   BEGIN
    fact:=preparation.resolve_edition_fact(e.id,r.index_id,r.record_no,selector);
   EXCEPTION WHEN invalid_parameter_value THEN
    -- Heterogeneous JSON records may omit a mapped property. Other selector errors abort.
    IF SQLERRM<>'fact_not_found' THEN RAISE; END IF;
    CONTINUE;
   END;
   cells:=jsonb_set(cells,ARRAY[col.key],preparation.worksheet_cell(v.cells->col.key,fact->'original_value',fact,false,NULL)
                    ||jsonb_build_object('mapping_locator_id',fact->'locator_id'));
  END LOOP;
  IF preview THEN rows:=rows||jsonb_build_array(preparation.worksheet_summary(r.head)||jsonb_build_object('cells',cells));
  ELSE vid:=preparation.worksheet_version(r,cells,v.selected,v.state); versions:=versions||to_jsonb(vid); END IF;
 END LOOP;
 IF preview THEN RETURN jsonb_build_object('mapping_version',current_map.id,'rows',rows); END IF;
 mid:=current_map.id;
 IF current_map.mapping IS DISTINCT FROM mapping THEN
  INSERT INTO preparation.mapping_versions(edition_id,parent,mapping,actor) VALUES(e.id,mid,mapping,preparation.actor()) RETURNING id INTO mid;
 END IF;
 receipt:=preparation.receipt(wid,'worksheet_remap',body,key,jsonb_build_object('mapping_version',mid,'versions',versions));
 RETURN preparation.worksheet_result(wid,receipt);
END $$;
CREATE FUNCTION preparation.preview_remap(wid uuid,mapping jsonb,selected_heads jsonb) RETURNS jsonb
LANGUAGE sql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
 SELECT preparation.remap_worksheet(wid,NULL,selected_heads,mapping,NULL,true)
$$;
CREATE FUNCTION preparation.apply_remap(wid uuid,expected_mapping_version uuid,selected_heads jsonb,mapping jsonb,key uuid) RETURNS jsonb
LANGUAGE sql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
 SELECT preparation.remap_worksheet(wid,expected_mapping_version,selected_heads,mapping,key,false)
$$;
-- Read only the evidence and same-row context used by this selected target.
CREATE FUNCTION preparation.read_worksheet_draft_source(wid uuid,rid uuid,expected_head uuid,field text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE r preparation.worksheet_rows; v preparation.worksheet_versions; cell jsonb; fact jsonb;
 course text; deps jsonb:='{}'; passage text;
BEGIN
 PERFORM preparation.authorize(wid,true); r:=preparation.worksheet_row(wid,rid);
 SELECT * INTO STRICT v FROM preparation.worksheet_versions WHERE id=r.head;
 IF r.head IS DISTINCT FROM expected_head OR NOT v.selected OR v.state='abandoned' THEN RETURN NULL; END IF;
 cell:=v.cells->field;
 IF cell->>'mapping_locator_id' IS NULL THEN RETURN NULL; END IF;
 fact:=preparation.read_edition_fact((cell->>'mapping_locator_id')::uuid);
 IF jsonb_typeof(fact->'original_value')<>'string' THEN RETURN NULL; END IF;
 passage:=preparation.redact_text(wid,fact->>'original_value')->>'text';
 IF btrim(passage)='' THEN RETURN NULL; END IF;
 IF field='schedules' THEN
  IF v.cells#>>'{course,value}' IS NOT NULL THEN
   course:=preparation.redact_text(wid,v.cells#>>'{course,value}')->>'text';
  END IF;
  deps:=jsonb_build_object(r.id,jsonb_build_object('head',v.id,'fields',jsonb_build_array('course')));
 END IF;
 RETURN jsonb_build_object('row_id',r.id,'head',r.head,'field',field,'locator_id',cell->'mapping_locator_id','text',passage,
 'course',course,'context_heads',deps);
END $$;
CREATE FUNCTION preparation.worksheet_proposal_current(wid uuid,p preparation.worksheet_proposals) RETURNS boolean
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE r preparation.worksheet_rows:=preparation.worksheet_row(wid,p.row_id); before preparation.worksheet_versions;
 now_v preparation.worksheet_versions; dep record; ctx preparation.worksheet_rows; old_ctx preparation.worksheet_versions;
 new_ctx preparation.worksheet_versions; name text;
BEGIN
 SELECT * INTO before FROM preparation.worksheet_versions WHERE id=p.expected_head AND row_id=r.id;
 SELECT * INTO STRICT now_v FROM preparation.worksheet_versions WHERE id=r.head;
 IF before.id IS NULL OR NOT now_v.selected OR now_v.state='abandoned' THEN RETURN false; END IF;
 IF before.cells->p.field IS DISTINCT FROM now_v.cells->p.field THEN
  IF p.field<>'schedules' OR NOT coalesce(now_v.cells->p.field ? 'schedule_basis',false)
   OR now_v.cells#>>'{schedules,schedule_basis}' IS DISTINCT FROM coalesce(before.cells#>>'{schedules,schedule_basis}',
                                                                          preparation.digest(before.cells->p.field))
  THEN RETURN false; END IF;
 END IF;
 FOR dep IN SELECT * FROM jsonb_each(p.context_heads) LOOP
  ctx:=preparation.worksheet_row(wid,dep.key::uuid);
  IF ctx.edition_id<>r.edition_id OR ctx.id<>r.id THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='worksheet_context_unbound'; END IF;
  IF jsonb_typeof(dep.value)='string' THEN
   IF (dep.value#>>'{}')::uuid<>ctx.head THEN RETURN false; END IF;
  ELSE
   PERFORM preparation.closed(dep.value,ARRAY['head','fields'],ARRAY['head','fields']);
   IF jsonb_typeof(dep.value->'fields') IS DISTINCT FROM 'array' OR dep.value->'fields'='[]' THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_worksheet_context'; END IF;
   SELECT * INTO old_ctx FROM preparation.worksheet_versions WHERE row_id=ctx.id AND id=(dep.value->>'head')::uuid;
   SELECT * INTO STRICT new_ctx FROM preparation.worksheet_versions WHERE id=ctx.head;
   IF old_ctx.id IS NULL THEN RETURN false; END IF;
   FOR name IN SELECT jsonb_array_elements_text(dep.value->'fields') LOOP
    IF old_ctx.cells->name IS DISTINCT FROM new_ctx.cells->name THEN RETURN false; END IF;
   END LOOP;
  END IF;
 END LOOP;
 RETURN true;
END $$;
CREATE FUNCTION preparation.worksheet_valid_quote(passage text,candidate jsonb) RETURNS boolean
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE a int; b int;
BEGIN
 IF passage IS NULL OR jsonb_typeof(candidate->'quote') IS DISTINCT FROM 'string' OR
  jsonb_typeof(candidate->'start') IS DISTINCT FROM 'number' OR jsonb_typeof(candidate->'end') IS DISTINCT FROM 'number'
  OR candidate->>'start' !~ '^[0-9]{1,8}$' OR candidate->>'end' !~ '^[0-9]{1,8}$' THEN RETURN false; END IF;
 a:=(candidate->>'start')::int; b:=(candidate->>'end')::int;
 RETURN b>a AND b<=length(passage) AND substr(passage,a+1,b-a)=candidate->>'quote';
END $$;
CREATE FUNCTION preparation.record_worksheet_proposals(wid uuid,key uuid,proposals jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE receipt jsonb; x jsonb; r preparation.worksheet_rows; p preparation.worksheet_proposals; ids jsonb:='[]';
 fact jsonb; baseline preparation.worksheet_versions; passage text;
BEGIN
 PERFORM preparation.authorize(wid,true);
 receipt:=preparation.replay(wid,'worksheet_proposals',proposals,key);
 IF receipt IS NOT NULL THEN
  FOR x IN SELECT value FROM jsonb_array_elements(receipt->'proposals') LOOP PERFORM preparation.worksheet_row(wid,(x->>'row_id')::uuid); END LOOP;
  RETURN receipt;
 END IF;
 IF jsonb_typeof(proposals) IS DISTINCT FROM 'array' OR jsonb_array_length(proposals) NOT BETWEEN 1 AND 500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_worksheet_proposals'; END IF;
 FOR x IN SELECT value FROM jsonb_array_elements(proposals) LOOP
  PERFORM preparation.closed(x,ARRAY['row_id','expected_head','field','value','locator_id','context_heads','quote','start','end'],
                               ARRAY['row_id','expected_head','field','value','locator_id','context_heads']);
  r:=preparation.worksheet_row(wid,(x->>'row_id')::uuid);
  p.id:=gen_random_uuid(); p.row_id:=r.id; p.expected_head:=(x->>'expected_head')::uuid; p.locator_id:=(x->>'locator_id')::uuid;
  p.field:=x->>'field'; p.value:=x->'value'; p.context_heads:=x->'context_heads';
  fact:=preparation.read_edition_fact(p.locator_id);
  p.citation:=NULL;
  IF x ?| ARRAY['quote','start','end'] THEN
   passage:=preparation.redact_text(wid,fact->>'original_value')->>'text';
   IF NOT preparation.worksheet_valid_quote(passage,x) THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='worksheet_citation_mismatch'; END IF;
   p.citation:=jsonb_build_object('quote',x->'quote','start',x->'start','end',x->'end');
  END IF;
  SELECT * INTO baseline FROM preparation.worksheet_versions WHERE id=p.expected_head AND row_id=p.row_id;
  IF baseline.id IS NULL OR NOT baseline.selected OR baseline.state='abandoned' OR p.field IS NULL OR p.field !~ '^[a-z][a-z0-9_]{0,63}$'
   OR jsonb_typeof(p.context_heads) IS DISTINCT FROM 'object' OR (fact->>'edition_id')::uuid<>r.edition_id
   OR baseline.cells#>>ARRAY[p.field,'mapping_locator_id'] IS DISTINCT FROM p.locator_id::text
   OR (p.field='schedules' AND NOT coalesce(p.context_heads#>ARRAY[r.id::text,'fields'] ? 'course',false)) THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='worksheet_proposal_origin_mismatch'; END IF;
  p.status:=CASE WHEN preparation.worksheet_proposal_current(wid,p) THEN 'pending' ELSE 'stale' END;
  INSERT INTO preparation.worksheet_proposals SELECT p.*;
  ids:=ids||jsonb_build_object('proposal_id',p.id,'row_id',r.id,'field',p.field,'status',p.status);
 END LOOP;
 RETURN preparation.receipt(wid,'worksheet_proposals',proposals,key,jsonb_build_object('proposals',ids));
END $$;
CREATE FUNCTION preparation.apply_worksheet_proposal(wid uuid,pid uuid,key uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE p preparation.worksheet_proposals; receipt jsonb; r preparation.worksheet_rows; v preparation.worksheet_versions;
 body jsonb:=to_jsonb(pid); cell jsonb; fact jsonb; outcome text; vid uuid;
 series text; appending boolean; interpreted jsonb; support jsonb;
BEGIN
 PERFORM preparation.authorize(wid,true);
 SELECT * INTO p FROM preparation.worksheet_proposals WHERE id=pid;
 r:=preparation.worksheet_row(wid,p.row_id);
 receipt:=preparation.replay(wid,'worksheet_apply',body,key);
 IF receipt IS NOT NULL THEN RETURN preparation.worksheet_result(wid,receipt); END IF;
 SELECT * INTO STRICT v FROM preparation.worksheet_versions WHERE id=r.head;
 vid:=r.head; outcome:=p.status;
 IF outcome='pending' THEN
  cell:=v.cells->p.field;
  series:=cell->>'schedule_basis';
  appending:=p.field='schedules' AND series IS NOT NULL;
  IF NOT preparation.worksheet_proposal_current(wid,p) THEN outcome:='stale';
  ELSIF appending AND (p.citation IS NULL OR jsonb_typeof(p.value)<>'object' OR EXISTS(
    SELECT FROM jsonb_array_elements(cell->'evidence') entry
    WHERE entry ? 'proposal_id' AND entry->>'locator_id'=p.locator_id::text AND
     (entry->'citation' IS NULL OR entry->'citation'='null'::jsonb OR
      (entry#>'{citation,start}'=p.citation->'start' AND entry#>'{citation,end}'=p.citation->'end')))) THEN outcome:='conflict';
  ELSIF NOT appending AND cell->'manual'='true' AND cell->'value' IS DISTINCT FROM p.value THEN outcome:='conflict';
  ELSE
   fact:=preparation.read_edition_fact(p.locator_id);
   interpreted:=p.value;
   IF appending THEN
    interpreted:=(CASE WHEN jsonb_typeof(cell->'value')='array' THEN cell->'value' ELSE jsonb_build_array(cell->'value') END)
                 ||jsonb_build_array(p.value);
   ELSIF p.field='schedules' AND p.citation IS NOT NULL AND jsonb_typeof(p.value)='object' AND cell->'manual'='false' THEN
    series:=preparation.digest(cell);
   END IF;
   cell:=preparation.worksheet_cell(cell,interpreted,fact,true,'accepted proposal')||jsonb_build_object('proposal_id',pid);
   IF series IS NOT NULL THEN cell:=cell||jsonb_build_object('schedule_basis',series); END IF;
   -- Several independent excerpts of one original can support different accepted schedules.
   support:=jsonb_build_object('locator_id',p.locator_id,'value',fact->'original_value','role','supporting',
                              'accepted_value',p.value,'proposal_id',pid,'citation',p.citation);
   cell:=cell||jsonb_build_object('conflict',false,'evidence',(SELECT coalesce(jsonb_agg(entry ORDER BY n),'[]')||jsonb_build_array(support)
    FROM jsonb_array_elements(cell->'evidence') WITH ORDINALITY ev(entry,n)
    WHERE entry->>'locator_id'<>p.locator_id::text OR (appending AND entry ? 'proposal_id')));
   vid:=preparation.worksheet_version(r,jsonb_set(v.cells,ARRAY[p.field],cell),v.selected,v.state);
   outcome:='applied';
  END IF;
  UPDATE preparation.worksheet_proposals SET status=outcome WHERE id=pid;
 END IF;
 receipt:=preparation.receipt(wid,'worksheet_apply',body,key,jsonb_build_object('proposal_id',pid,'status',outcome,'versions',jsonb_build_array(vid)));
 RETURN preparation.worksheet_result(wid,receipt);
END $$;
-- One durable request per editor and worksheet selection; frozen private input expires with the edition.
CREATE TABLE preparation.worksheet_analysis (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), edition_id uuid NOT NULL REFERENCES preparation.editions ON DELETE CASCADE,
 requester uuid NOT NULL REFERENCES governance.actors, request_key uuid NOT NULL, targets jsonb NOT NULL, bindings jsonb NOT NULL,
 state text NOT NULL CHECK(state IN ('queued','running','completed','failed')), result jsonb, response jsonb,
 lease uuid, lease_until timestamptz, created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE INDEX worksheet_analysis_queue ON preparation.worksheet_analysis(created_at) WHERE state IN ('queued','running');
CREATE FUNCTION preparation.read_worksheet_analysis(wid uuid,key uuid,targets jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE receipt jsonb; j preparation.worksheet_analysis; proposals jsonb:='[]'; answer jsonb; c jsonb; slot jsonb; item jsonb; saved jsonb;
 diagnostics jsonb; accepted_slots jsonb:='{}';
BEGIN
 PERFORM preparation.authorize(wid,true);
 receipt:=preparation.replay(wid,'worksheet_analysis',targets,key);
 IF receipt IS NULL THEN RETURN NULL; END IF;
 SELECT * INTO j FROM preparation.worksheet_analysis WHERE id=(receipt->>'job_id')::uuid FOR UPDATE;
 PERFORM preparation.authorize_edition(j.edition_id);
 IF j.response IS NOT NULL THEN RETURN j.response; END IF;
 IF j.state IN ('queued','running') THEN RETURN jsonb_build_object('status',j.state,'proposals','[]'::jsonb,'diagnostics','[]'::jsonb,'abstained',0); END IF;
 diagnostics:=j.result->'diagnostics';
 FOR c IN SELECT value FROM jsonb_array_elements(j.result->'candidates') LOOP
  slot:=j.bindings->(c->>'slot')::int;
  item:=jsonb_build_object('row_id',slot->'row_id','expected_head',slot->'head','locator_id',slot->'locator_id',
   'context_heads',slot->'context_heads','field',c->'field','value',c->'value','quote',c->'quote','start',c->'start','end',c->'end');
  BEGIN
   saved:=preparation.record_worksheet_proposals(wid,gen_random_uuid(),jsonb_build_array(item));
   proposals:=proposals||(saved->'proposals');
   accepted_slots:=accepted_slots||jsonb_build_object(c->>'slot',true);
  EXCEPTION WHEN invalid_parameter_value THEN
   IF SQLERRM<>'worksheet_citation_mismatch' THEN RAISE; END IF;
   diagnostics:=diagnostics||to_jsonb('invalid_candidate'::text);
  END;
 END LOOP;
 answer:=jsonb_build_object('proposals',proposals,'status',j.state,'diagnostics',diagnostics,
  'abstained',jsonb_array_length(targets)-(SELECT count(*) FROM jsonb_object_keys(accepted_slots)));
 UPDATE preparation.worksheet_analysis SET response=answer,bindings='[]',result=NULL WHERE id=j.id;
 RETURN answer;
END $$;
CREATE FUNCTION preparation.enqueue_worksheet_analysis(wid uuid,key uuid,targets jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE prior jsonb; t jsonb; r preparation.worksheet_rows; eid uuid; bindings jsonb:='[]'; slot jsonb; job uuid;
BEGIN
 prior:=preparation.read_worksheet_analysis(wid,key,targets);
 IF prior IS NOT NULL THEN RETURN prior; END IF;
 IF jsonb_typeof(targets) IS DISTINCT FROM 'array' OR jsonb_array_length(targets) NOT BETWEEN 1 AND 100 OR
 EXISTS(SELECT FROM jsonb_array_elements(targets) x GROUP BY x->>'row_id',x->>'field' HAVING count(*)>1) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_worksheet_selection'; END IF;
 FOR t IN SELECT value FROM jsonb_array_elements(targets) LOOP
  PERFORM preparation.closed(t,ARRAY['row_id','head','field'],ARRAY['row_id','head','field']);
  r:=preparation.worksheet_row(wid,(t->>'row_id')::uuid);
  IF eid IS NOT NULL AND eid<>r.edition_id THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='worksheet_origin_mismatch'; END IF;
  eid:=r.edition_id;
  slot:=preparation.read_worksheet_draft_source(wid,r.id,(t->>'head')::uuid,t->>'field');
  IF slot IS NOT NULL THEN bindings:=bindings||slot; END IF;
 END LOOP;
 INSERT INTO preparation.worksheet_analysis(edition_id,requester,request_key,targets,bindings,state,result)
 VALUES(eid,preparation.actor(),key,targets,bindings,CASE WHEN bindings='[]' THEN 'completed' ELSE 'queued' END,
 CASE WHEN bindings='[]' THEN '{"candidates":[],"diagnostics":[]}'::jsonb END) RETURNING id INTO job;
 PERFORM preparation.receipt(wid,'worksheet_analysis',targets,key,jsonb_build_object('job_id',job));
 RETURN preparation.read_worksheet_analysis(wid,key,targets);
END $$;
CREATE FUNCTION preparation.list_worksheet_analyses(wid uuid,eid uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE e preparation.editions:=preparation.authorize_edition(eid);
BEGIN
 IF e.workspace_id<>wid THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='edition_unavailable'; END IF;
 RETURN jsonb_build_object('jobs',coalesce((SELECT jsonb_agg(jsonb_build_object('request_key',a.request_key,'targets',a.targets,
  'status',a.state) ORDER BY a.created_at) FROM preparation.worksheet_analysis a
  WHERE a.edition_id=eid AND a.requester=preparation.actor() AND a.response IS NULL),'[]'));
END $$;
CREATE FUNCTION preparation.claim_worksheet_analysis() RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE j preparation.worksheet_analysis; sources jsonb; refreshed jsonb; wid uuid;
BEGIN
 PERFORM preparation.require_worker();
 SELECT a.* INTO j FROM preparation.worksheet_analysis a JOIN preparation.editions e ON e.id=a.edition_id
 WHERE (a.state='queued' OR a.state='running' AND a.lease_until<=clock_timestamp())
 AND (e.expires_at IS NULL OR e.expires_at>clock_timestamp()) AND preparation.requester_authorized(e.workspace_id,a.requester)
 ORDER BY a.created_at FOR UPDATE OF a SKIP LOCKED LIMIT 1;
 IF NOT FOUND THEN RETURN NULL; END IF;
 SELECT workspace_id INTO wid FROM preparation.editions WHERE id=j.edition_id;
 -- Protection may have changed since enqueue. Reapply it without shifting character offsets.
 SELECT jsonb_agg(b||jsonb_build_object('text',preparation.redact_text(wid,b->>'text')->'text',
  'course',CASE WHEN b->>'course' IS NOT NULL THEN preparation.redact_text(wid,b->>'course')->'text' END) ORDER BY n) INTO refreshed
 FROM jsonb_array_elements(j.bindings) WITH ORDINALITY t(b,n);
 SELECT jsonb_agg(jsonb_strip_nulls(jsonb_build_object('text',b->'text','fields',jsonb_build_array(b->'field'),'course',b->'course')) ORDER BY n)
 INTO sources FROM jsonb_array_elements(refreshed) WITH ORDINALITY t(b,n);
 UPDATE preparation.worksheet_analysis SET state='running',lease=gen_random_uuid(),lease_until=clock_timestamp()+interval '5 minutes',
 bindings=refreshed WHERE id=j.id RETURNING * INTO j;
 RETURN jsonb_build_object('job_id',j.id,'lease',j.lease,'sources',sources);
END $$;
CREATE FUNCTION preparation.finish_worksheet_analysis_job(job uuid,token uuid,result jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE j preparation.worksheet_analysis; c jsonb; slot jsonb; valid jsonb:='[]'; diagnostics jsonb; outcome text;
BEGIN
 PERFORM preparation.require_worker();
 SELECT a.* INTO j FROM preparation.worksheet_analysis a JOIN preparation.editions e ON e.id=a.edition_id
 WHERE a.id=job AND a.state='running' AND a.lease=token AND a.lease_until>clock_timestamp()
 AND (e.expires_at IS NULL OR e.expires_at>clock_timestamp()) AND preparation.requester_authorized(e.workspace_id,a.requester) FOR UPDATE OF a;
 IF NOT FOUND THEN RETURN '{"status":"superseded"}'; END IF;
 PERFORM preparation.closed(result,ARRAY['candidates','diagnostics'],ARRAY['candidates','diagnostics']);
 diagnostics:=result->'diagnostics';
 IF jsonb_typeof(result->'candidates') IS DISTINCT FROM 'array' OR jsonb_array_length(result->'candidates')>500 OR
 jsonb_typeof(diagnostics) IS DISTINCT FROM 'array' OR jsonb_array_length(diagnostics)>500 OR EXISTS(
 SELECT FROM jsonb_array_elements(diagnostics) d WHERE jsonb_typeof(d)<>'string' OR d#>>'{}' NOT IN ('invalid_candidate','provider_failure','too_many_candidates')) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_worksheet_result'; END IF;
 FOR c IN SELECT value FROM jsonb_array_elements(result->'candidates') LOOP
  slot:=NULL;
  IF jsonb_typeof(c->'slot')='number' AND c->>'slot' ~ '^[0-9]{1,3}$' THEN slot:=j.bindings->(c->>'slot')::int; END IF;
  IF slot IS NULL OR c->'field' IS DISTINCT FROM slot->'field' OR NOT c ? 'value' OR NOT preparation.worksheet_valid_quote(slot->>'text',c) THEN
   diagnostics:=diagnostics||to_jsonb('invalid_candidate'::text);
  ELSE valid:=valid||jsonb_build_object('slot',c->'slot','field',c->'field','value',c->'value','start',c->'start','end',c->'end','quote',c->'quote'); END IF;
 END LOOP;
 outcome:=CASE WHEN valid='[]' AND (diagnostics ?| ARRAY['provider_failure','too_many_candidates']) THEN 'failed' ELSE 'completed' END;
 UPDATE preparation.worksheet_analysis SET state=outcome,lease=NULL,lease_until=NULL,result=jsonb_build_object('candidates',valid,'diagnostics',diagnostics) WHERE id=j.id;
 RETURN jsonb_build_object('status',outcome);
END $$;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA preparation FROM PUBLIC;
GRANT EXECUTE ON FUNCTION preparation.read_worksheet(uuid,integer,integer),preparation.add_worksheet_row(uuid,uuid,integer,uuid),
 preparation.save_worksheet_rows(uuid,jsonb,uuid),preparation.preview_remap(uuid,jsonb,jsonb),preparation.apply_remap(uuid,uuid,jsonb,jsonb,uuid),
 preparation.read_worksheet_draft_source(uuid,uuid,uuid,text),preparation.record_worksheet_proposals(uuid,uuid,jsonb),
 preparation.apply_worksheet_proposal(uuid,uuid,uuid) TO egi_editorial;
GRANT EXECUTE ON FUNCTION preparation.list_worksheet_analyses(uuid,uuid),preparation.enqueue_worksheet_analysis(uuid,uuid,jsonb),preparation.read_worksheet_analysis(uuid,uuid,jsonb) TO egi_editorial;
GRANT EXECUTE ON FUNCTION preparation.claim_worksheet_analysis(),preparation.finish_worksheet_analysis_job(uuid,uuid,jsonb) TO egi_preparation_worker;
COMMIT;
