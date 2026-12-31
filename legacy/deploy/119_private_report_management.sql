-- Approved private report management; the original114 submission is immutable.
BEGIN;
CREATE TABLE editorial.private_report_classifications (
 report_id uuid PRIMARY KEY REFERENCES editorial.private_item_reports,
 classification jsonb NOT NULL CHECK(jsonb_typeof(classification)='object'),
 submitted_by uuid NOT NULL REFERENCES governance.actors,
 submitted_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 fingerprint text NOT NULL
);
CREATE TABLE editorial.private_report_events (
 event_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),report_id uuid NOT NULL REFERENCES editorial.private_item_reports,
 event_seq integer NOT NULL CHECK(event_seq>0),action text NOT NULL CHECK(action IN ('classify','take','release','resolve','dismiss','reopen')),
 state text NOT NULL CHECK(state IN ('open','in_progress','resolved','dismissed')),
 classification jsonb NOT NULL CHECK(jsonb_typeof(classification)='object'),
 assigned_to uuid REFERENCES governance.actors,resolution_version_id uuid,resolution_source_key text,
 resolution_cm_revision_id uuid,resolution_private_version_id uuid,resolution_item_id uuid,
 reason text NOT NULL CHECK(length(reason) BETWEEN 1 AND 1000 AND reason !~ '^[[:space:]]*$'),
 actor_id uuid NOT NULL REFERENCES governance.actors,created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 request_key uuid NOT NULL,fingerprint text NOT NULL,
 UNIQUE(report_id,event_seq),UNIQUE(actor_id,request_key),
 FOREIGN KEY(resolution_source_key,resolution_cm_revision_id) REFERENCES editorial.catalogue_versions(source_key,revision_id),
 FOREIGN KEY(resolution_private_version_id,resolution_item_id) REFERENCES editorial.preparation_work_versions(version_id,item_id),
 CHECK((state='resolved')=(resolution_version_id IS NOT NULL)),
 CHECK((resolution_version_id IS NULL AND resolution_cm_revision_id IS NULL AND resolution_private_version_id IS NULL)
  OR (resolution_source_key IS NOT NULL AND resolution_version_id=resolution_cm_revision_id AND resolution_private_version_id IS NULL)
  OR (resolution_source_key IS NULL AND resolution_version_id=resolution_private_version_id AND resolution_cm_revision_id IS NULL AND resolution_item_id IS NOT NULL))
);
CREATE INDEX private_report_event_history ON editorial.private_report_events(report_id,event_seq DESC);
CREATE TRIGGER private_report_classifications_immutable BEFORE UPDATE OR DELETE ON editorial.private_report_classifications FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();
CREATE TRIGGER private_report_events_immutable BEFORE UPDATE OR DELETE ON editorial.private_report_events FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();
REVOKE ALL ON editorial.private_report_classifications,editorial.private_report_events FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE FUNCTION editorial.private_report_management_context(pid uuid,item uuid,writing boolean) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.library_actor();bound editorial.local_request_context;
BEGIN
 SELECT * INTO bound FROM editorial.local_request_context WHERE transaction_id=pg_current_xact_id_if_assigned();
 IF writing IS NULL OR bound.transaction_id IS NULL OR bound.purpose<>'library' OR bound.preparation_id IS DISTINCT FROM pid
  OR(bound.item_id IS NOT NULL AND item IS NOT NULL AND bound.item_id IS DISTINCT FROM item) OR(writing AND NOT bound.mutation) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='private_report_scope_required'; END IF;
 PERFORM editorial.library_authorize(pid,CASE WHEN writing THEN 'moderate' ELSE 'read' END,writing);
 RETURN actor;
END $$;
REVOKE ALL ON FUNCTION editorial.private_report_management_context(uuid,uuid,boolean) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE FUNCTION editorial.private_report_classification(pid uuid,item uuid,viewed uuid,value jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE fields jsonb;field jsonb;sites jsonb;site jsonb;binding uuid;key text;label text;
BEGIN
 IF jsonb_typeof(value) IS DISTINCT FROM 'object' OR NOT value ?& ARRAY['field_key','kind','priority']
  OR EXISTS(SELECT FROM jsonb_object_keys(value) k WHERE k NOT IN ('field_key','binding_id','kind','priority'))
  OR jsonb_typeof(value->'field_key') IS DISTINCT FROM 'string' OR value->>'kind' IS NULL
  OR value->>'kind' NOT IN ('data','location','hours','contacts','other') OR value->>'priority' IS NULL
  OR value->>'priority' NOT IN ('low','normal','high') THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_report_classification'; END IF;
 key:=value->>'field_key';binding:=(value->>'binding_id')::uuid;
 fields:=editorial.preparation_version_fields(pid,item,viewed)->'fields';
 sites:=editorial.read_preparation_sites(pid,item,viewed)->'sites';
 IF key='item' THEN label:='Scheda';
 ELSE
  field:=fields->key;
  IF field IS NULL THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='report_field_not_offered'; END IF;
  label:=field->>'label';
  IF field->>'binding_id' IS DISTINCT FROM binding::text THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='report_field_binding_mismatch'; END IF;
 END IF;
 IF binding IS NOT NULL THEN
  SELECT v INTO site FROM jsonb_array_elements(sites) t(v) WHERE v->>'binding_id'=binding::text;
  IF site IS NULL THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='report_binding_not_in_viewed_version'; END IF;
 END IF;
 RETURN jsonb_build_object('field_key',key,'field_label',label,'binding_id',binding,
  'site_label',CASE WHEN binding IS NOT NULL THEN coalesce(nullif(site->>'label',''),site->>'address') END,
  'site_address',CASE WHEN binding IS NOT NULL THEN site->>'address' END,'kind',value->'kind','priority',value->'priority');
END $$;
REVOKE ALL ON FUNCTION editorial.private_report_classification(uuid,uuid,uuid,jsonb) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE FUNCTION editorial.submit_classified_private_report(pid uuid,item uuid,viewed uuid,body text,classification jsonb,rkey uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.private_report_context(pid,item,true);normal jsonb;result jsonb;prior editorial.private_report_classifications;digest text;existing uuid;
BEGIN
 normal:=editorial.private_report_classification(pid,item,viewed,classification);
 digest:=preparation.digest(jsonb_build_array(pid,item,viewed,regexp_replace(body,'^[[:space:]]+|[[:space:]]+$','','g'),normal));
 SELECT report_id INTO existing FROM editorial.private_item_reports WHERE submitted_by=actor AND request_key=rkey;
 IF existing IS NOT NULL THEN
  SELECT * INTO prior FROM editorial.private_report_classifications WHERE report_id=existing;
  IF prior.report_id IS NULL OR prior.fingerprint IS DISTINCT FROM digest THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='private_report_request_reused'; END IF;
 END IF;
 result:=editorial.submit_private_item_report(pid,item,viewed,body,rkey);
 IF existing IS NULL THEN
  INSERT INTO editorial.private_report_classifications(report_id,classification,submitted_by,fingerprint)
   VALUES((result->>'report_id')::uuid,normal,actor,digest);
 END IF;
 RETURN result||jsonb_build_object('state','open','event_seq',0,'classification',normal);
END $$;
REVOKE ALL ON FUNCTION editorial.submit_classified_private_report(uuid,uuid,uuid,text,jsonb,uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.submit_classified_private_report(uuid,uuid,uuid,text,jsonb,uuid) TO egi_writer;

CREATE FUNCTION editorial.private_report_current(id uuid) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE event editorial.private_report_events;submission editorial.private_report_classifications;
BEGIN
 SELECT * INTO event FROM editorial.private_report_events WHERE report_id=id ORDER BY event_seq DESC LIMIT 1;
 IF event.event_id IS NOT NULL THEN RETURN jsonb_build_object('event_seq',event.event_seq,'state',event.state,'classification',event.classification,
  'assigned_to',event.assigned_to,'resolution_version_id',event.resolution_version_id,'updated_at',event.created_at); END IF;
 SELECT * INTO submission FROM editorial.private_report_classifications WHERE report_id=id;
 RETURN jsonb_build_object('event_seq',0,'state',CASE WHEN submission.report_id IS NULL THEN 'received' ELSE 'open' END,
  'classification',submission.classification,'classification_required',submission.report_id IS NULL,'assigned_to',NULL,'resolution_version_id',NULL);
END $$;
REVOKE ALL ON FUNCTION editorial.private_report_current(uuid) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE FUNCTION editorial.read_private_report_management(pid uuid,id uuid,skip integer DEFAULT 0,lim integer DEFAULT 50) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.private_report_management_context(pid,NULL,false);report editorial.private_item_reports;events jsonb;total bigint;
BEGIN
 IF skip IS NULL OR skip<0 OR lim IS NULL OR lim NOT BETWEEN 1 AND 200 THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_report_page'; END IF;
 SELECT * INTO report FROM editorial.private_item_reports WHERE report_id=id AND preparation_id=pid;
 IF report.report_id IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='private_report_not_found'; END IF;
 PERFORM editorial.private_report_management_context(pid,report.item_id,false);
 PERFORM editorial.read_preparation_item(pid,report.item_id,report.viewed_version_id);
 SELECT count(*) INTO total FROM editorial.private_report_events WHERE report_id=id;
 SELECT coalesce(jsonb_agg(jsonb_build_object('event_id',e.event_id,'event_seq',e.event_seq,'action',e.action,'state',e.state,
  'classification',e.classification,'assigned_to',e.assigned_to,'resolution_version_id',e.resolution_version_id,'reason',e.reason,
  'actor_id',e.actor_id,'created_at',e.created_at) ORDER BY e.event_seq),'[]') INTO events
 FROM(SELECT * FROM editorial.private_report_events WHERE report_id=id ORDER BY event_seq LIMIT lim OFFSET skip)e;
 RETURN jsonb_build_object('schema_version',1,'preparation_id',pid,'report_id',id,'item_id',report.item_id,
  'viewed_version_id',report.viewed_version_id,'message',report.message,'submitted_by',report.submitted_by,'submitted_at',report.submitted_at,
  'submitted_classification',(SELECT classification FROM editorial.private_report_classifications WHERE report_id=id),
  'current',editorial.private_report_current(id),'events',events,'total_events',total,'offset',skip,'limit',lim);
END $$;
REVOKE ALL ON FUNCTION editorial.read_private_report_management(uuid,uuid,integer,integer) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.read_private_report_management(uuid,uuid,integer,integer) TO egi_writer;

CREATE FUNCTION editorial.manage_private_report(pid uuid,id uuid,expected integer,action text,classification jsonb,resolution uuid,note text,rkey uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.private_report_management_context(pid,NULL,true);report editorial.private_item_reports;
 prior editorial.private_report_events;event editorial.private_report_events;current jsonb;normal jsonb;request jsonb;digest text;
 state text;assigned uuid;source_key text;clean text:=regexp_replace(note,'^[[:space:]]+|[[:space:]]+$','','g');
BEGIN
 IF id IS NULL OR expected IS NULL OR expected<0 OR rkey IS NULL OR action IS NULL
  OR action NOT IN ('classify','take','release','resolve','dismiss','reopen') OR note IS NULL OR length(clean) NOT BETWEEN 1 AND 1000 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_report_action'; END IF;
 SELECT * INTO report FROM editorial.private_item_reports WHERE report_id=id AND preparation_id=pid FOR UPDATE;
 IF report.report_id IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='private_report_not_found'; END IF;
 PERFORM editorial.private_report_management_context(pid,report.item_id,true);
 normal:=editorial.private_report_classification(pid,report.item_id,report.viewed_version_id,classification);
 request:=jsonb_build_array(pid,id,expected,action,normal,resolution,clean);digest:=preparation.digest(request);
 PERFORM pg_advisory_xact_lock(hashtextextended(actor::text||':private-report-management:'||rkey::text,0));
 SELECT * INTO prior FROM editorial.private_report_events WHERE actor_id=actor AND request_key=rkey;
 IF prior.event_id IS NOT NULL THEN
  IF prior.fingerprint IS DISTINCT FROM digest THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='report_request_reused'; END IF;
  event:=prior;
 ELSE
  current:=editorial.private_report_current(id);
  IF (current->>'event_seq')::integer IS DISTINCT FROM expected THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='report_event_conflict'; END IF;
  state:=current->>'state';assigned:=(current->>'assigned_to')::uuid;
  IF action='reopen' THEN
   IF state NOT IN ('resolved','dismissed') THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='report_state_conflict'; END IF;
   state:='open';assigned:=NULL;
  ELSE
   IF state IN ('resolved','dismissed') THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='report_state_conflict'; END IF;
   CASE action
    WHEN 'classify' THEN state:=CASE WHEN state='received' THEN 'open' ELSE state END;
    WHEN 'take' THEN
     IF assigned IS NOT NULL AND assigned<>actor THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='report_already_assigned'; END IF;
     state:='in_progress';assigned:=actor;
    WHEN 'release' THEN state:='open';assigned:=NULL;
    WHEN 'resolve' THEN state:='resolved';
    WHEN 'dismiss' THEN state:='dismissed';
   END CASE;
  END IF;
  IF (state='resolved') IS DISTINCT FROM (resolution IS NOT NULL) THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='report_resolution_required'; END IF;
  IF resolution IS NOT NULL THEN
   PERFORM editorial.read_preparation_item(pid,report.item_id,resolution);
   SELECT m.source_key INTO source_key FROM editorial.preparation_members m WHERE m.preparation_id=pid AND m.item_id=report.item_id;
  END IF;
  INSERT INTO editorial.private_report_events(report_id,event_seq,action,state,classification,assigned_to,resolution_version_id,
   resolution_source_key,resolution_cm_revision_id,resolution_private_version_id,resolution_item_id,reason,actor_id,request_key,fingerprint)
  VALUES(id,expected+1,action,state,normal,assigned,resolution,source_key,
   CASE WHEN source_key IS NOT NULL THEN resolution END,CASE WHEN source_key IS NULL THEN resolution END,
   CASE WHEN resolution IS NOT NULL THEN report.item_id END,clean,actor,rkey,digest) RETURNING * INTO event;
 END IF;
 RETURN jsonb_build_object('schema_version',1,'preparation_id',pid,'report_id',id,'receipt',event.event_id,
  'event_id',event.event_id,'event_seq',event.event_seq,'state',event.state,'classification',event.classification,
  'assigned_to',event.assigned_to,'resolution_version_id',event.resolution_version_id,'created_at',event.created_at);
END $$;
REVOKE ALL ON FUNCTION editorial.manage_private_report(uuid,uuid,integer,text,jsonb,uuid,text,uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.manage_private_report(uuid,uuid,integer,text,jsonb,uuid,text,uuid) TO egi_writer;
CREATE FUNCTION editorial.list_managed_private_reports(pid uuid,item uuid DEFAULT NULL,skip integer DEFAULT 0,lim integer DEFAULT 50) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE value jsonb;items jsonb;
BEGIN
 value:=editorial.list_private_item_reports(pid,item,skip,lim);
 SELECT coalesce(jsonb_agg(v||jsonb_build_object('current',editorial.private_report_current((v->>'report_id')::uuid)) ORDER BY n),'[]') INTO items
 FROM jsonb_array_elements(value->'items') WITH ORDINALITY t(v,n);
 RETURN jsonb_set(value,'{items}',items);
END $$;
REVOKE ALL ON FUNCTION editorial.list_managed_private_reports(uuid,uuid,integer,integer) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.list_managed_private_reports(uuid,uuid,integer,integer) TO egi_writer;
COMMENT ON TABLE editorial.private_report_events IS 'Immutable report management acts; never updates a service or publication.';
COMMIT;
