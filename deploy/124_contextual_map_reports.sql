-- One immutable report submission, with reviewable entries in the existing queue.
BEGIN;
CREATE TABLE editorial.private_report_bundles (
 report_id uuid PRIMARY KEY REFERENCES editorial.private_item_reports,
 submission jsonb NOT NULL CHECK(jsonb_typeof(submission)='object' AND pg_column_size(submission)<=262144),
 fingerprint text NOT NULL
);
CREATE TABLE editorial.private_report_entry_events (
 event_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),report_id uuid NOT NULL REFERENCES editorial.private_report_bundles,
 entry_index integer NOT NULL CHECK(entry_index BETWEEN 0 AND 31),event_seq integer NOT NULL CHECK(event_seq>0),
 outcome text NOT NULL CHECK(outcome IN ('pending','accepted','rejected','needs_information')),
 reason text NOT NULL CHECK(length(reason) BETWEEN 1 AND 1000 AND reason !~ '^[[:space:]]*$'),
 actor_id uuid NOT NULL REFERENCES governance.actors,created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 request_key uuid NOT NULL,fingerprint text NOT NULL,
 UNIQUE(report_id,entry_index,event_seq),UNIQUE(actor_id,request_key)
);
CREATE TRIGGER private_report_bundles_immutable BEFORE UPDATE OR DELETE ON editorial.private_report_bundles
 FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();
CREATE TRIGGER private_report_entry_events_immutable BEFORE UPDATE OR DELETE ON editorial.private_report_entry_events
 FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();
REVOKE ALL ON editorial.private_report_bundles,editorial.private_report_entry_events FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

-- Keep an independent server value, without carrying the history reader's private evidence.
CREATE FUNCTION editorial.map_report_value(field text,value jsonb) RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE allowed text[];result jsonb;row_value jsonb;projection jsonb;
BEGIN
 IF field='geography' THEN
  SELECT coalesce(jsonb_object_agg(k,v),'{}') INTO result FROM jsonb_each(coalesce(value,'{}')) t(k,v)
   WHERE k IN ('state','valid','latitude','longitude','precision','method','directions','banner');RETURN result;
 END IF;
 IF jsonb_typeof(value) IS DISTINCT FROM 'array' THEN RETURN value; END IF;
 allowed:=CASE field WHEN 'contacts' THEN ARRAY['channel','value','display','owner','purpose','scope_ref']
  WHEN 'conditions' THEN ARRAY['type','text','scope','scope_ref','combination','scope_uncertain']
  WHEN 'costs' THEN ARRAY['state','amount','currency','scope','scope_ref','text']
  WHEN 'prestations' THEN ARRAY['label','category','code','prestation_id']
  WHEN 'schedules' THEN ARRAY['timezone','scope','text','scope_ref','prestation_refs','calendar_state','intervals','appointment_required','all_day','valid_from','valid_to','review_state']
  ELSE ARRAY[]::text[] END;
 result:='[]';
 FOR row_value IN SELECT v FROM jsonb_array_elements(value) t(v) LOOP
  SELECT coalesce(jsonb_object_agg(k,v),'{}') INTO projection FROM jsonb_each(row_value) t(k,v) WHERE k=ANY(allowed);
  IF projection ? 'intervals' THEN
   SELECT coalesce(jsonb_agg(p),'[]') INTO row_value FROM(SELECT (SELECT coalesce(jsonb_object_agg(k,v),'{}') FROM jsonb_each(x) t(k,v)
    WHERE k IN ('weekday','start','end','overnight')) p FROM jsonb_array_elements(coalesce(projection->'intervals','[]')) x) q;
   projection:=jsonb_set(projection,'{intervals}',row_value);
  END IF;
  result:=result||jsonb_build_array(projection);
 END LOOP;
 RETURN result;
END $$;
REVOKE ALL ON FUNCTION editorial.map_report_value(text,jsonb) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE FUNCTION editorial.map_report_targets(pid uuid,item uuid,viewed uuid,binding uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.private_report_context(pid,item,false);snapshot jsonb;sites jsonb;site jsonb;all_fields jsonb;
 fields jsonb:='{}';pair record;field text;display jsonb;selected boolean;
BEGIN
 snapshot:=editorial.read_preparation_item(pid,item);
 IF viewed IS NULL OR snapshot->>'item_version_id' IS DISTINCT FROM viewed::text THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='report_viewed_version_changed'; END IF;
 sites:=editorial.read_preparation_sites(pid,item,viewed);
 IF binding IS NULL AND jsonb_array_length(sites->'sites')>0 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='report_binding_required'; END IF;
 IF binding IS NOT NULL THEN
  SELECT v INTO site FROM jsonb_array_elements(sites->'sites') v WHERE v->>'binding_id'=binding::text;
  IF site IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='report_binding_not_found'; END IF;
 END IF;
 all_fields:=editorial.preparation_version_fields(pid,item,viewed)->'fields';
 FOR pair IN SELECT * FROM jsonb_each(all_fields) LOOP
  field:=split_part(pair.key,'/',CASE WHEN pair.key LIKE 'site/%' THEN 3 ELSE 2 END);
  selected:=false;
  IF pair.key LIKE 'common/%' THEN
   selected:=field IN ('name','description','operational_status','contacts','schedules','conditions','costs','prestations')
    AND NOT coalesce(site->'specific','{}') ? field;
  ELSIF binding IS NOT NULL AND pair.key LIKE 'site/'||binding::text||'/%' THEN
   selected:=field IN ('label','address','geography') OR (field IN ('contacts','schedules','conditions','costs','prestations','directions') AND coalesce(site->'specific','{}') ? field);
  END IF;
  IF selected THEN fields:=fields||jsonb_build_object(pair.key,(pair.value-ARRAY['dependencies','recoverable'])||jsonb_build_object('value',editorial.map_report_value(field,pair.value->'value'))); END IF;
 END LOOP;
 display:=editorial.catalogue_display_fields(jsonb_build_object('item_id',item,'item_version_id',viewed,'service_revision_id',snapshot->'canonical_revision_id'));
 fields:=fields||jsonb_build_object('card/provider',jsonb_build_object('key','card/provider','label','Ente','scope','card',
  'present',nullif(display->>'organization','') IS NOT NULL,'value',display->'organization'));
 IF binding IS NULL AND jsonb_array_length(sites->'sites')=0 THEN
  fields:=fields||jsonb_build_object('card/site',jsonb_build_object('key','card/site','label','Sede mancante','scope','card','present',false,'value',NULL));
 END IF;
 fields:=fields||jsonb_build_object('item',jsonb_build_object('key','item','label','Scheda o problema della mappa','scope','card','present',true,'value',NULL));
 RETURN jsonb_build_object('schema_version',1,'preparation_id',pid,'context_key','trial/'||pid::text,'item_id',item,
  'item_version_id',viewed,'binding_id',binding,'site',CASE WHEN binding IS NOT NULL THEN jsonb_build_object('label',site->'label','address',site->'address') END,
  'fields',fields);
END $$;
REVOKE ALL ON FUNCTION editorial.map_report_targets(uuid,uuid,uuid,uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.map_report_targets(uuid,uuid,uuid,uuid) TO egi_writer;

CREATE FUNCTION editorial.submit_contextual_private_report(pid uuid,item uuid,viewed uuid,payload jsonb,rkey uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid;digest text;existing uuid;prior editorial.private_report_bundles;binding uuid;target jsonb;entry jsonb;field jsonb;
 entries jsonb:='[]';submitted jsonb;classification jsonb;receipt jsonb;key text;report uuid;kind text;
BEGIN
 -- Match the B101 canonical-operation-before-preparation lock order.
 PERFORM governance.lock_operation();actor:=editorial.private_report_context(pid,item,true);
 IF viewed IS NULL OR rkey IS NULL OR jsonb_typeof(payload) IS DISTINCT FROM 'object' OR pg_column_size(payload)>131072
  OR NOT payload ?& ARRAY['kind','binding_id','entries'] OR EXISTS(SELECT FROM jsonb_object_keys(payload) k WHERE k NOT IN ('kind','binding_id','entries'))
  OR jsonb_typeof(payload->'kind') IS DISTINCT FROM 'string' OR payload->>'kind' NOT IN ('card_error','ceased','moved','duplicate','wrong_site','technical')
  OR jsonb_typeof(payload->'entries') IS DISTINCT FROM 'array' OR jsonb_array_length(payload->'entries') NOT BETWEEN 1 AND 32 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_contextual_report'; END IF;
 digest:=preparation.digest(jsonb_build_array(pid,item,viewed,payload));
 PERFORM pg_advisory_xact_lock(hashtextextended(actor::text||':contextual-report:'||rkey::text,0));
 SELECT report_id INTO existing FROM editorial.private_item_reports WHERE submitted_by=actor AND request_key=rkey;
 IF existing IS NOT NULL THEN
  SELECT * INTO prior FROM editorial.private_report_bundles WHERE report_id=existing;
  IF prior.fingerprint IS DISTINCT FROM digest THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='private_report_request_reused'; END IF;
  -- Current authority was rechecked above; a durable receipt is not a new stale submission.
  RETURN prior.submission->'receipt';
 END IF;
 binding:=(payload->>'binding_id')::uuid;kind:=payload->>'kind';
 target:=editorial.map_report_targets(pid,item,viewed,binding);
 IF (SELECT count(DISTINCT v->>'field_key') FROM jsonb_array_elements(payload->'entries') v)<>jsonb_array_length(payload->'entries') THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='duplicate_report_field'; END IF;
 FOR entry IN SELECT v FROM jsonb_array_elements(payload->'entries') v LOOP
  IF jsonb_typeof(entry) IS DISTINCT FROM 'object' OR NOT entry ?& ARRAY['field_key','displayed_value','explanation','correction']
   OR EXISTS(SELECT FROM jsonb_object_keys(entry) k WHERE k NOT IN ('field_key','displayed_value','explanation','correction','source_url','source_text'))
   OR jsonb_typeof(entry->'field_key') IS DISTINCT FROM 'string' OR jsonb_typeof(entry->'displayed_value') IS DISTINCT FROM 'string'
   OR length(entry->>'displayed_value')>4000 OR jsonb_typeof(entry->'explanation') IS DISTINCT FROM 'string' OR length(entry->>'explanation')>2000
   OR jsonb_typeof(entry->'correction') IS DISTINCT FROM 'string' OR length(entry->>'correction')>2000
   OR coalesce(entry->>'explanation','')||coalesce(entry->>'correction','') ~ '^[[:space:]]*$'
   OR (entry ? 'source_url' AND (jsonb_typeof(entry->'source_url') IS DISTINCT FROM 'string' OR length(entry->>'source_url')>2000
      OR (entry->>'source_url'<>'' AND entry->>'source_url' !~ '^https?://')))
   OR (entry ? 'source_text' AND (jsonb_typeof(entry->'source_text') IS DISTINCT FROM 'string' OR length(entry->>'source_text')>4000)) THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_contextual_entry'; END IF;
  key:=entry->>'field_key';field:=target#>ARRAY['fields',key];
  IF field IS NULL THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='report_field_not_offered'; END IF;
  entries:=entries||jsonb_build_array(entry||jsonb_build_object('field_label',field->'label','scope',field->'scope',
   'field_binding_id',field->'binding_id','present',field->'present','snapshot_value',field->'value'));
 END LOOP;
 classification:=jsonb_build_object('field_key','item','binding_id',binding,'kind',CASE WHEN kind IN ('moved','wrong_site') THEN 'location' ELSE 'data' END,'priority','normal');
 receipt:=editorial.submit_classified_private_report(pid,item,viewed,
  'Map report: '||kind||' ('||jsonb_array_length(entries)::text||' fields)',classification,rkey);
 report:=(receipt->>'report_id')::uuid;
 receipt:=receipt||jsonb_build_object('context_key','trial/'||pid::text,'binding_id',binding,'kind',kind,'entry_count',jsonb_array_length(entries));
 submitted:=jsonb_build_object('schema_version',1,'kind',kind,'binding_id',binding,'context_key','trial/'||pid::text,
  'site',target->'site','entries',entries,'receipt',receipt);
 INSERT INTO editorial.private_report_bundles VALUES(report,submitted,digest);
 RETURN receipt;
END $$;
REVOKE ALL ON FUNCTION editorial.submit_contextual_private_report(uuid,uuid,uuid,jsonb,uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.submit_contextual_private_report(uuid,uuid,uuid,jsonb,uuid) TO egi_writer;

-- One bounded history projection is shared by the report overview and lazy entry pages.
CREATE FUNCTION editorial.private_report_entry_history(id uuid,entry integer,skip integer,lim integer) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
 SELECT jsonb_build_object('items',coalesce((SELECT jsonb_agg(jsonb_build_object('event_id',e.event_id,'event_seq',e.event_seq,
  'outcome',e.outcome,'reason',e.reason,'actor_id',e.actor_id,'created_at',e.created_at) ORDER BY e.event_seq DESC)
 FROM(SELECT * FROM editorial.private_report_entry_events WHERE report_id=id AND entry_index=entry ORDER BY event_seq DESC LIMIT lim OFFSET skip)e),'[]'::jsonb),
 'total',(SELECT count(*) FROM editorial.private_report_entry_events WHERE report_id=id AND entry_index=entry),'offset',skip,'limit',lim)
$$;
REVOKE ALL ON FUNCTION editorial.private_report_entry_history(uuid,integer,integer,integer) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE FUNCTION editorial.list_private_report_entry_events(pid uuid,id uuid,entry integer,skip integer DEFAULT 0,lim integer DEFAULT 50) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM editorial.read_private_report_management(pid,id,0,1);
 IF entry IS NULL OR skip IS NULL OR skip<0 OR lim IS NULL OR lim NOT BETWEEN 1 AND 100 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_entry_history_page'; END IF;
 IF NOT EXISTS(SELECT FROM editorial.private_report_bundles b WHERE b.report_id=id AND entry>=0 AND entry<jsonb_array_length(b.submission->'entries')) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='report_entry_not_found'; END IF;
 RETURN jsonb_build_object('schema_version',1,'preparation_id',pid,'report_id',id,'entry_index',entry)||editorial.private_report_entry_history(id,entry,skip,lim);
END $$;
REVOKE ALL ON FUNCTION editorial.list_private_report_entry_events(uuid,uuid,integer,integer,integer) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.list_private_report_entry_events(uuid,uuid,integer,integer,integer) TO egi_writer;

CREATE FUNCTION editorial.read_contextual_private_report(pid uuid,id uuid,skip integer DEFAULT 0,lim integer DEFAULT 50) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;bundle jsonb;entries jsonb;
BEGIN
 result:=editorial.read_private_report_management(pid,id,skip,lim);
 SELECT submission INTO bundle FROM editorial.private_report_bundles WHERE report_id=id;
 IF bundle IS NULL THEN RETURN result||jsonb_build_object('contextual',NULL); END IF;
 SELECT jsonb_agg(v||jsonb_build_object('entry_index',n-1,'current',coalesce(h#>'{items,0}',jsonb_build_object('event_seq',0,'outcome','pending')),
  'history',h->'items','total_entry_events',h->'total') ORDER BY n) INTO entries
 FROM jsonb_array_elements(bundle->'entries') WITH ORDINALITY t(v,n)
 CROSS JOIN LATERAL(SELECT editorial.private_report_entry_history(id,(n-1)::integer,0,5) h) history;
 RETURN result||jsonb_build_object('contextual',(bundle-'receipt')||jsonb_build_object('entries',entries));
END $$;
REVOKE ALL ON FUNCTION editorial.read_contextual_private_report(uuid,uuid,integer,integer) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.read_contextual_private_report(uuid,uuid,integer,integer) TO egi_writer;

CREATE FUNCTION editorial.list_contextual_private_reports(pid uuid,item uuid DEFAULT NULL,skip integer DEFAULT 0,lim integer DEFAULT 50) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;items jsonb;
BEGIN
 result:=editorial.list_managed_private_reports(pid,item,skip,lim);
 SELECT coalesce(jsonb_agg(v||jsonb_build_object('contextual',CASE WHEN b.report_id IS NOT NULL THEN
  jsonb_build_object('kind',b.submission->'kind','binding_id',b.submission->'binding_id','entry_count',jsonb_array_length(b.submission->'entries')) END) ORDER BY n),'[]') INTO items
 FROM jsonb_array_elements(result->'items') WITH ORDINALITY t(v,n)
 LEFT JOIN editorial.private_report_bundles b ON b.report_id=(v->>'report_id')::uuid;
 RETURN jsonb_set(result,'{items}',items);
END $$;
REVOKE ALL ON FUNCTION editorial.list_contextual_private_reports(uuid,uuid,integer,integer) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.list_contextual_private_reports(uuid,uuid,integer,integer) TO egi_writer;

CREATE FUNCTION editorial.decide_private_report_entry(pid uuid,id uuid,entry integer,expected integer,outcome text,note text,rkey uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE actor uuid;report editorial.private_item_reports;bundle jsonb;prior editorial.private_report_entry_events;
 event editorial.private_report_entry_events;sequence integer;digest text;clean text:=regexp_replace(note,'^[[:space:]]+|[[:space:]]+$','','g');
BEGIN
 PERFORM governance.lock_operation();actor:=editorial.private_report_management_context(pid,NULL,true);
 IF entry IS NULL OR expected IS NULL OR expected<0 OR rkey IS NULL OR outcome IS NULL OR outcome NOT IN ('pending','accepted','rejected','needs_information')
  OR clean IS NULL OR length(clean) NOT BETWEEN 1 AND 1000 THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_entry_decision'; END IF;
 SELECT * INTO report FROM editorial.private_item_reports WHERE report_id=id AND preparation_id=pid FOR UPDATE;
 IF report.report_id IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='private_report_not_found'; END IF;
 PERFORM editorial.private_report_management_context(pid,report.item_id,true);
 PERFORM editorial.read_preparation_item(pid,report.item_id,report.viewed_version_id);
 SELECT submission INTO bundle FROM editorial.private_report_bundles WHERE report_id=id;
 IF bundle IS NULL OR entry<0 OR entry>=jsonb_array_length(bundle->'entries') THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='report_entry_not_found'; END IF;
 digest:=preparation.digest(jsonb_build_array(pid,id,entry,expected,outcome,clean));
 SELECT * INTO prior FROM editorial.private_report_entry_events WHERE actor_id=actor AND request_key=rkey;
 IF prior.event_id IS NOT NULL THEN
  IF prior.fingerprint<>digest THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='entry_decision_request_reused'; END IF;
  event:=prior;
 ELSE
  SELECT coalesce(max(event_seq),0) INTO sequence FROM editorial.private_report_entry_events WHERE report_id=id AND entry_index=entry;
  IF sequence<>expected THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='report_entry_event_conflict'; END IF;
  INSERT INTO editorial.private_report_entry_events(report_id,entry_index,event_seq,outcome,reason,actor_id,request_key,fingerprint)
   VALUES(id,entry,expected+1,outcome,clean,actor,rkey,digest) RETURNING * INTO event;
 END IF;
 RETURN jsonb_build_object('schema_version',1,'preparation_id',pid,'report_id',id,'entry_index',entry,
  'event_id',event.event_id,'receipt',event.event_id,'event_seq',event.event_seq,'outcome',event.outcome,'actor_id',event.actor_id,'created_at',event.created_at);
END $$;
REVOKE ALL ON FUNCTION editorial.decide_private_report_entry(uuid,uuid,integer,integer,text,text,uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.decide_private_report_entry(uuid,uuid,integer,integer,text,text,uuid) TO egi_writer;
COMMIT;
