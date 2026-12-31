-- Scoped Community intake reuses native preparation originals, versions and submissions.
BEGIN;
ALTER TABLE editorial.preparation_library ADD COLUMN created_by uuid REFERENCES governance.actors;
CREATE FUNCTION editorial.library_creator() RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN NEW.created_by:=editorial.library_actor(); RETURN NEW; END $$;
CREATE TRIGGER library_creator BEFORE INSERT ON editorial.preparation_library FOR EACH ROW EXECUTE FUNCTION editorial.library_creator();
CREATE TABLE editorial.library_workspaces (
 preparation_id uuid PRIMARY KEY REFERENCES editorial.preparation_library,
 workspace_id uuid UNIQUE NOT NULL REFERENCES preparation.workspaces,
 created_by uuid NOT NULL REFERENCES governance.actors,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TABLE editorial.library_intake_context (
 transaction_id xid8 PRIMARY KEY, preparation_id uuid NOT NULL REFERENCES editorial.preparation_library,
 workspace_id uuid NOT NULL REFERENCES preparation.workspaces, mutation boolean NOT NULL
);
REVOKE ALL ON editorial.library_workspaces,editorial.library_intake_context FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE FUNCTION editorial.intake_actor(wid uuid DEFAULT NULL,writing boolean DEFAULT false) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE c editorial.library_intake_context; b editorial.local_request_context; s editorial.local_sessions; o editorial.local_operator;
BEGIN
 SELECT * INTO c FROM editorial.library_intake_context WHERE transaction_id=pg_current_xact_id_if_assigned();
 SELECT * INTO b FROM editorial.local_request_context WHERE transaction_id=c.transaction_id;
 SELECT * INTO s FROM editorial.local_sessions WHERE token_hash=b.token_hash;
 SELECT * INTO o FROM editorial.local_operator;
 IF c.transaction_id IS NULL OR b.purpose<>'library' OR b.preparation_id IS DISTINCT FROM c.preparation_id
  OR o.database_role IS DISTINCT FROM session_user OR s.epoch IS DISTINCT FROM o.epoch
  OR s.instance_id IS DISTINCT FROM o.instance_id OR s.expires_at<=clock_timestamp()
  OR (wid IS NOT NULL AND wid<>c.workspace_id) OR (writing AND (NOT c.mutation OR NOT b.mutation))
  OR NOT EXISTS(SELECT FROM editorial.library_workspaces WHERE preparation_id=c.preparation_id AND workspace_id=c.workspace_id) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='intake_scope_required'; END IF;
 PERFORM editorial.library_authorize(c.preparation_id,CASE WHEN writing THEN 'edit' ELSE 'read' END,writing);
 RETURN editorial.local_operator_actor();
END $$;
ALTER FUNCTION preparation.actor() RENAME TO actor_before_library_intake;
CREATE FUNCTION preparation.actor() RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 IF EXISTS(SELECT FROM editorial.library_intake_context WHERE transaction_id=pg_current_xact_id_if_assigned()) THEN
  RETURN editorial.intake_actor(); END IF;
 RETURN preparation.actor_before_library_intake();
END $$;
ALTER FUNCTION preparation.authorize(uuid,boolean,boolean) RENAME TO authorize_before_library_intake;
CREATE FUNCTION preparation.authorize(wid uuid,writing boolean DEFAULT false,owner_only boolean DEFAULT false)
RETURNS preparation.workspaces LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE c editorial.library_intake_context; w preparation.workspaces; actor uuid;
BEGIN
 SELECT * INTO c FROM editorial.library_intake_context WHERE transaction_id=pg_current_xact_id_if_assigned();
 IF c.transaction_id IS NULL THEN RETURN preparation.authorize_before_library_intake(wid,writing,owner_only); END IF;
 actor:=editorial.intake_actor(wid,writing);
 IF writing THEN SELECT * INTO w FROM preparation.workspaces WHERE id=wid FOR UPDATE;
 ELSE SELECT * INTO w FROM preparation.workspaces WHERE id=wid; END IF;
 IF w.id IS NULL OR w.state<>'active' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='preparation_inactive'; END IF;
 IF owner_only AND NOT EXISTS(SELECT FROM editorial.preparation_library WHERE preparation_id=c.preparation_id AND owner_actor_id=actor) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='preparation_permission_denied'; END IF;
 RETURN w;
END $$;

ALTER FUNCTION editorial.preparation_descriptor(uuid) RENAME TO preparation_descriptor_before_intake;
CREATE FUNCTION editorial.preparation_descriptor(pid uuid) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE base jsonb:=editorial.preparation_descriptor_before_intake(pid); p editorial.preparation_library; pending bigint; retained bigint;
BEGIN
 SELECT * INTO p FROM editorial.preparation_library WHERE preparation_id=pid;
 SELECT count(*) FILTER(WHERE c.state IN ('new','waiting')),count(*) INTO pending,retained
 FROM editorial.library_workspaces l JOIN editorial.community_snapshots s ON s.preparation_id=l.workspace_id
 JOIN editorial.contributions c USING(contribution_id) WHERE l.preparation_id=pid;
 RETURN base||jsonb_build_object('created_at',p.created_at,'author',
  (SELECT jsonb_build_object('actor_id',a.actor_id,'name',a.display_name) FROM governance.actors a WHERE a.actor_id=p.created_by),
  'pipeline',jsonb_build_object('state',CASE WHEN pending>0 THEN 'awaiting_moderation'
   WHEN EXISTS(SELECT FROM editorial.library_workspaces WHERE preparation_id=pid) THEN 'preparing' ELSE NULL END,
   'pending',pending,'submitted',retained));
END $$;

CREATE FUNCTION editorial.library_intake(pid uuid,action text,body jsonb DEFAULT '{}',rkey uuid DEFAULT NULL,
 original bytea DEFAULT NULL,manifest jsonb DEFAULT NULL,indexes jsonb DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE p editorial.preparation_library; w preparation.workspaces; actor uuid:=editorial.library_actor(); writing boolean;
 replay jsonb; result jsonb; input jsonb; created jsonb; saved jsonb; item uuid; ver uuid; source uuid;
 fingerprint jsonb; selected uuid;
BEGIN
 IF action IS NULL OR action NOT IN ('single','queue','editions','rows','member','fact','upload','save_rows','preview_mapping','apply_mapping','add_row')
  OR jsonb_typeof(body) IS DISTINCT FROM 'object' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_intake_action'; END IF;
 writing:=action IN ('single','upload','save_rows','apply_mapping','add_row','preview_mapping');
 p:=editorial.library_authorize(pid,CASE WHEN writing THEN 'edit' ELSE 'read' END,writing);
 -- No unbound SQL/API call can enter the native preparation authority bridge.
 IF NOT EXISTS(SELECT FROM editorial.local_request_context b JOIN editorial.local_sessions s ON s.token_hash=b.token_hash
  JOIN editorial.local_operator o ON o.database_role=session_user AND o.instance_id=s.instance_id AND o.epoch=s.epoch
  WHERE b.transaction_id=pg_current_xact_id_if_assigned() AND b.purpose='library' AND b.preparation_id=pid
  AND (NOT writing OR b.mutation) AND s.expires_at>clock_timestamp()) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='intake_scope_required'; END IF;
 IF p.binding_kind='recovered_archive' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='preparation_read_only'; END IF;
 fingerprint:=jsonb_build_object('body',body,'original_hash',encode(sha256(original),'hex'),'manifest',manifest,'indexes',indexes);
 IF writing AND action<>'preview_mapping' THEN
  replay:=editorial.library_replay(pid,'intake_'||action,fingerprint,rkey); IF replay IS NOT NULL THEN RETURN replay; END IF;
 END IF;
 SELECT n.* INTO w FROM editorial.library_workspaces l JOIN preparation.workspaces n ON n.id=l.workspace_id WHERE l.preparation_id=pid;
 IF w.id IS NULL AND NOT writing THEN
  IF action='queue' THEN RETURN jsonb_build_object('items','[]'::jsonb,'total',0); END IF;
  IF action='editions' THEN RETURN jsonb_build_object('editions','[]'::jsonb); END IF;
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='preparation_not_found';
 END IF;
 IF w.id IS NULL THEN
  SELECT source_id INTO source FROM sources.registry WHERE code='community_r2';
  IF source IS NULL THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='manual_source_unavailable'; END IF;
  INSERT INTO preparation.workspaces(owner_actor_id,source_id,title) VALUES(actor,source,p.title) RETURNING * INTO w;
  INSERT INTO editorial.library_workspaces(preparation_id,workspace_id,created_by) VALUES(pid,w.id,actor);
 END IF;
 IF EXISTS(SELECT FROM editorial.library_intake_context WHERE transaction_id=pg_current_xact_id_if_assigned()) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='intake_scope_already_bound'; END IF;
 INSERT INTO editorial.library_intake_context VALUES(pg_current_xact_id(),pid,w.id,writing);
 IF action='single' THEN
  PERFORM preparation.closed(body,ARRAY['payload','fields'],ARRAY['payload','fields']);
  IF body#>>'{payload,target,kind}' IS DISTINCT FROM 'new' OR body#>>'{payload,outcome}' IS DISTINCT FROM 'confirmed'
   OR octet_length(original)>200003 OR original IS NULL THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_manual_submission'; END IF;
  PERFORM preparation.closed(body->'fields',ARRAY['name','category','organization','address','description','hours','access','contacts','source','original_text'],ARRAY['name','category','organization','address','description','hours','access','contacts','source','original_text']);
  IF EXISTS(SELECT FROM jsonb_each(body->'fields') e WHERE jsonb_typeof(e.value)<>'string' OR length(e.value#>>'{}')>CASE WHEN e.key='original_text' THEN 16000 ELSE 4000 END)
   OR nullif(btrim(body#>>'{fields,category}'),'') IS NULL OR nullif(btrim(body#>>'{fields,name}'),'') IS NULL OR nullif(btrim(body#>>'{fields,address}'),'') IS NULL THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_manual_fields'; END IF;
  IF convert_from(original,'UTF8')::jsonb IS DISTINCT FROM body->'fields'
   OR (body#>>'{payload,service,name}') IS DISTINCT FROM btrim(body#>>'{fields,name}')
   OR (body#>>'{payload,location,body,addresses,0,formatted}') IS DISTINCT FROM btrim(body#>>'{fields,address}')
   OR jsonb_typeof(body->'fields') IS DISTINCT FROM 'object' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='manual_original_mismatch'; END IF;
  input:=preparation.put_input(w.id,w.metadata_revision,'text',original,'false',gen_random_uuid());
  created:=preparation.create_items(w.id,(input->>'input_id')::uuid,NULL,jsonb_build_array(jsonb_build_object('creation_key',gen_random_uuid())),gen_random_uuid());
  -- The native creation receipt identifies the exact newly owned item/version.
  SELECT id,current_version_id INTO item,ver FROM preparation.items WHERE workspace_id=w.id AND origin_input_id=(input->>'input_id')::uuid;
  saved:=preparation.save_items(w.id,jsonb_build_array(jsonb_build_object('item_id',item,'expected_version',ver,'payload',body->'payload')),gen_random_uuid());
  SELECT current_version_id INTO ver FROM preparation.items WHERE id=item;
  result:=preparation.submit_item(w.id,item,ver,gen_random_uuid());
  result:=result||jsonb_build_object('preparation_id',pid,'fields',body->'fields');
 ELSIF action='queue' THEN
  result:=jsonb_build_object('items',coalesce((SELECT jsonb_agg(jsonb_build_object('contribution_id',s.contribution_id,
   'state',c.state,'values',s.values,'source',s.source_metadata,'submitted_at',s.submitted_at,'author',a.display_name,'fields',coalesce((SELECT convert_from(i.original_bytes,'UTF8')::jsonb FROM preparation.inputs i JOIN preparation.items n ON n.origin_input_id=i.id WHERE n.id=s.item_id),'{}'::jsonb)) ORDER BY s.submitted_at DESC)
   FROM (SELECT s.* FROM editorial.community_snapshots s WHERE s.preparation_id=w.id ORDER BY s.submitted_at DESC,s.contribution_id
    LIMIT least(100,greatest(1,coalesce((body->>'limit')::int,50))) OFFSET greatest(0,coalesce((body->>'offset')::int,0))) s JOIN editorial.contributions c USING(contribution_id)
   JOIN governance.actors a ON a.actor_id=s.submitted_by WHERE s.preparation_id=w.id),'[]'),'total',(SELECT count(*) FROM editorial.community_snapshots WHERE preparation_id=w.id));
 ELSIF action='editions' THEN result:=preparation.list_workspace_editions(w.id);
 ELSIF action='rows' THEN result:=preparation.read_worksheet((body->>'edition_id')::uuid,coalesce((body->>'offset')::integer,0),coalesce((body->>'limit')::integer,50));
 ELSIF action='member' THEN result:=preparation.read_edition_member((body->>'edition_id')::uuid,(body->>'member_id')::uuid);
 ELSIF action='fact' THEN result:=preparation.read_edition_fact((body->>'locator_id')::uuid);
 ELSIF action='upload' THEN result:=preparation.register_edition(w.id,rkey,manifest,ARRAY[original],indexes);
 ELSIF action='save_rows' THEN result:=preparation.save_worksheet_rows(w.id,body->'changes',rkey);
 ELSIF action='preview_mapping' THEN result:=preparation.preview_remap(w.id,body->'mapping',body->'selected_heads');
 ELSIF action='apply_mapping' THEN result:=preparation.apply_remap(w.id,(body->>'mapping_version')::uuid,body->'selected_heads',body->'mapping',rkey);
 ELSIF action='add_row' THEN result:=preparation.add_worksheet_row((body->>'edition_id')::uuid,(body->>'index_id')::uuid,(body->>'record_no')::integer,rkey);
 END IF;
 DELETE FROM editorial.library_intake_context WHERE transaction_id=pg_current_xact_id_if_assigned();
 IF writing AND action<>'preview_mapping' THEN
  UPDATE editorial.preparation_library SET updated_at=clock_timestamp() WHERE preparation_id=pid;
  RETURN editorial.library_receipt(pid,'intake_'||action,fingerprint,rkey,result);
 END IF;
 RETURN result;
END $$;
REVOKE ALL ON FUNCTION editorial.library_creator(),editorial.intake_actor(uuid,boolean),preparation.actor(),preparation.authorize(uuid,boolean,boolean),
 editorial.preparation_descriptor_before_intake(uuid),editorial.preparation_descriptor(uuid),
 editorial.library_intake(uuid,text,jsonb,uuid,bytea,jsonb,jsonb) FROM PUBLIC,egi_editorial,egi_writer,egi_library_operator;
GRANT EXECUTE ON FUNCTION editorial.preparation_descriptor(uuid) TO egi_writer;
GRANT EXECUTE ON FUNCTION editorial.library_intake(uuid,text,jsonb,uuid,bytea,jsonb,jsonb) TO egi_library_operator;
COMMIT;
