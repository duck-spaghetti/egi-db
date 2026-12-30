-- EGI-169. Concurrent private cases and explicit release of a revision to the admin.
BEGIN;
CREATE TABLE preparation.offering_reviews (
 row_id uuid PRIMARY KEY REFERENCES preparation.worksheet_rows ON DELETE CASCADE,
 service_id uuid NOT NULL REFERENCES data.services, revision_id uuid NOT NULL,
 row_head uuid NOT NULL, version uuid NOT NULL DEFAULT gen_random_uuid(),
 FOREIGN KEY(row_id,row_head) REFERENCES preparation.worksheet_versions(row_id,id) ON DELETE CASCADE,
 FOREIGN KEY(revision_id,service_id) REFERENCES governance.entity_revisions(revision_id,entity_id)
);
CREATE TABLE preparation.moderation_cases (
 row_id uuid NOT NULL REFERENCES preparation.offering_reviews ON DELETE CASCADE,
 stage text NOT NULL CHECK(stage IN ('identity','geography','classification','evidence','hours','conflict','missing')),
 field text NOT NULL CHECK(length(btrim(field)) BETWEEN 1 AND 100),
 decision text NOT NULL CHECK(decision IN ('open','defer','resolved','keep_distinct','accept_gap','corroborate','abandon','replace_human')),
 note text CHECK(length(note)<=1000), actor_id uuid NOT NULL REFERENCES governance.actors,
 PRIMARY KEY(row_id,stage,field)
);

-- A durable handoff deliberately holds only the approved projection, independently of private retention.
CREATE TABLE editorial.ready_handoffs (
 handoff_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 service_id uuid NOT NULL REFERENCES data.services, revision_id uuid NOT NULL,
 row_id uuid NOT NULL, row_head uuid NOT NULL, accepted_gaps jsonb NOT NULL,
 note text CHECK(length(note)<=1000), decided_by uuid NOT NULL REFERENCES governance.actors,
 decided_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 FOREIGN KEY(revision_id,service_id) REFERENCES governance.entity_revisions(revision_id,entity_id),
 UNIQUE(handoff_id,service_id,row_id)
);
CREATE TABLE editorial.current_ready (
 service_id uuid PRIMARY KEY, row_id uuid NOT NULL UNIQUE, handoff_id uuid NOT NULL UNIQUE,
 FOREIGN KEY(handoff_id,service_id,row_id) REFERENCES editorial.ready_handoffs(handoff_id,service_id,row_id)
);
CREATE TABLE editorial.handoff_reopenings (
 handoff_id uuid PRIMARY KEY REFERENCES editorial.ready_handoffs,
 actor_id uuid NOT NULL REFERENCES governance.actors, reason text NOT NULL CHECK(length(btrim(reason)) BETWEEN 1 AND 1000),
 reopened_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TRIGGER handoffs_immutable BEFORE UPDATE OR DELETE ON editorial.ready_handoffs FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();
CREATE TRIGGER reopenings_immutable BEFORE UPDATE OR DELETE ON editorial.handoff_reopenings FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();

CREATE FUNCTION preparation.lock_review_row(eid uuid,rid uuid,expected_head uuid)
RETURNS preparation.worksheet_rows LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE e preparation.editions; r preparation.worksheet_rows;
BEGIN
 e:=preparation.authorize_edition(eid,true);
 SELECT * INTO r FROM preparation.worksheet_rows WHERE id=rid AND edition_id=eid FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='worksheet_row_unavailable'; END IF;
 IF r.head IS DISTINCT FROM expected_head THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='worksheet_head_changed'; END IF;
 RETURN r;
END $$;

-- Multirow callers take every workspace lock before entering the canonical operation.
CREATE FUNCTION preparation.lock_review_selection(write_editions uuid[],read_editions uuid[]) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE chosen uuid[]:=array_cat(write_editions,read_editions); eid uuid; wid uuid; e preparation.editions;
BEGIN
 IF cardinality(chosen) NOT BETWEEN 1 AND 100 OR array_position(chosen,NULL) IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_moderation_page'; END IF;
 FOREACH eid IN ARRAY chosen LOOP PERFORM preparation.authorize_edition(eid); END LOOP;
 FOR wid IN SELECT DISTINCT workspace_id FROM preparation.editions WHERE id=ANY(chosen) ORDER BY workspace_id LOOP
  PERFORM 1 FROM preparation.workspaces WHERE id=wid FOR UPDATE;
 END LOOP;
 FOREACH eid IN ARRAY chosen LOOP e:=preparation.authorize_edition(eid,eid=ANY(write_editions)); END LOOP;
 PERFORM governance.lock_operation();
END $$;

CREATE FUNCTION preparation.check_review_version(rid uuid,expected uuid)
RETURNS preparation.offering_reviews LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE t preparation.offering_reviews;
BEGIN
 SELECT * INTO t FROM preparation.offering_reviews WHERE row_id=rid;
 IF t.version IS DISTINCT FROM expected THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='review_changed'; END IF;
 IF EXISTS(SELECT FROM editorial.current_ready WHERE row_id=rid OR service_id=t.service_id) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='reopen_required';
 END IF;
 RETURN t;
END $$;

CREATE FUNCTION preparation.bind_offering_review(eid uuid,rid uuid,expected_head uuid,expected_review uuid,
 service uuid,revision uuid) RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE t preparation.offering_reviews; result uuid;
BEGIN
 PERFORM preparation.lock_review_row(eid,rid,expected_head);
 PERFORM governance.lock_operation();
 t:=preparation.check_review_version(rid,expected_review);
 IF NOT EXISTS(SELECT FROM governance.working_heads h JOIN data.service_revisions s USING(revision_id)
  WHERE h.entity_id=service AND h.revision_id=revision) THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='offering_revision_changed'; END IF;
 IF EXISTS(SELECT FROM editorial.current_ready WHERE service_id=service) THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='reopen_required'; END IF;
 IF t.revision_id=revision AND t.row_head=expected_head THEN RETURN t.version; END IF;
 IF t.row_id IS NOT NULL THEN
  -- Earlier resolutions concerned the previous candidate. Require a fresh decision at the new target.
  UPDATE preparation.moderation_cases SET decision='open',note=NULL,actor_id=preparation.actor() WHERE row_id=rid;
 END IF;
 INSERT INTO preparation.offering_reviews VALUES(rid,service,revision,expected_head,gen_random_uuid())
 ON CONFLICT(row_id) DO UPDATE SET service_id=EXCLUDED.service_id,revision_id=EXCLUDED.revision_id,row_head=EXCLUDED.row_head,version=EXCLUDED.version
 RETURNING version INTO result;
 RETURN result;
END $$;

CREATE FUNCTION preparation.decide_moderation_case(eid uuid,rid uuid,expected_head uuid,expected_review uuid,
 area text,field_name text,action text,reason text) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE t preparation.offering_reviews; result uuid; actor uuid:=preparation.actor();
BEGIN
 PERFORM preparation.lock_review_row(eid,rid,expected_head);
 PERFORM governance.lock_operation();
 t:=preparation.check_review_version(rid,expected_review);
 IF t.row_id IS NULL THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='review_required'; END IF;
 IF NOT EXISTS(SELECT FROM governance.working_heads WHERE entity_id=t.service_id AND revision_id=t.revision_id)
  OR EXISTS(SELECT FROM preparation.worksheet_versions a,preparation.worksheet_versions b
   WHERE a.id=t.row_head AND b.id=expected_head AND (a.cells,a.state) IS DISTINCT FROM (b.cells,b.state)) THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='review_changed'; END IF;
 IF action IN ('abandon','replace_human') AND nullif(btrim(reason),'') IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='decision_reason_required';
 END IF;
 IF area='conflict' AND action NOT IN ('open','defer','abandon','replace_human','resolved') THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='resolve_blocker_first'; END IF;
 IF action='accept_gap' AND area NOT IN ('missing','hours','classification','geography') THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='resolve_blocker_first';
 END IF;
 IF area='hours' AND action IN ('corroborate','resolved','replace_human') AND
  NOT EXISTS(SELECT FROM data.offering_facts WHERE revision_id=t.revision_id AND kind='interval'
   AND interval_id::text=field_name AND binding<>'unresolved' AND relation='supporting') THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='hours_evidence_required';
 END IF;
 INSERT INTO preparation.moderation_cases VALUES(rid,area,field_name,action,nullif(btrim(reason),''),actor)
 ON CONFLICT(row_id,stage,field) DO UPDATE SET decision=EXCLUDED.decision,note=EXCLUDED.note,actor_id=EXCLUDED.actor_id;
 UPDATE preparation.offering_reviews SET version=gen_random_uuid() WHERE row_id=rid RETURNING version INTO result;
 RETURN result;
END $$;

CREATE FUNCTION preparation.mark_offering_ready(eid uuid,rid uuid,expected_head uuid,expected_review uuid,
 revision uuid,moderator_note text,key uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE e preparation.editions:=preparation.authorize_edition(eid,true); t preparation.offering_reviews;
 payload jsonb:=jsonb_build_array(eid,rid,expected_head,expected_review,revision,moderator_note);
 previous jsonb; gaps jsonb; hid uuid;
BEGIN
 previous:=preparation.replay(e.workspace_id,'mark_offering_ready',payload,key);
 IF previous IS NOT NULL THEN RETURN previous; END IF;
 PERFORM preparation.lock_review_row(eid,rid,expected_head);
 PERFORM governance.lock_operation();
 t:=preparation.check_review_version(rid,expected_review);
 IF t.row_id IS NULL OR t.revision_id IS DISTINCT FROM revision OR NOT EXISTS(SELECT FROM governance.working_heads
  WHERE entity_id=t.service_id AND revision_id=revision) THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='offering_revision_changed'; END IF;
 IF EXISTS(SELECT FROM preparation.worksheet_versions a,preparation.worksheet_versions b WHERE
  a.id=t.row_head AND b.id=expected_head AND (a.cells,a.state) IS DISTINCT FROM (b.cells,b.state)) THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='review_changed';
 END IF;
 IF EXISTS(SELECT FROM preparation.worksheet_versions v CROSS JOIN LATERAL jsonb_each(v.cells) c WHERE v.id=expected_head
  AND c.value->>'conflict'='true' AND NOT EXISTS(SELECT FROM preparation.moderation_cases mc WHERE mc.row_id=rid
   AND mc.stage='conflict' AND mc.field=c.key AND mc.decision IN ('resolved','replace_human'))) OR
    EXISTS(SELECT FROM data.offering_facts f WHERE f.revision_id=revision AND f.binding='unresolved'
      AND NOT EXISTS(SELECT FROM preparation.moderation_cases mc WHERE mc.row_id=rid AND mc.stage='hours'
       AND mc.field=f.interval_id::text AND mc.decision='accept_gap')) OR
    EXISTS(SELECT FROM preparation.worksheet_versions WHERE id=expected_head AND state='abandoned') OR
    EXISTS(SELECT FROM preparation.moderation_cases WHERE row_id=rid AND decision IN ('open','defer','abandon')) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='outstanding_moderation';
 END IF;
 IF EXISTS(SELECT FROM editorial.ready_handoffs prior
  JOIN preparation.worksheet_versions old ON old.id=prior.row_head
  JOIN preparation.worksheet_versions current ON current.id=expected_head
  WHERE prior.row_id=rid AND prior.revision_id=revision AND (old.cells,old.state) IS DISTINCT FROM (current.cells,current.state)) THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='updated_revision_required'; END IF;
 IF EXISTS(SELECT FROM governance.published_heads WHERE entity_id=t.service_id AND revision_id=revision) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='update_draft_required'; END IF;
 SELECT coalesce(jsonb_agg(to_jsonb(g) ORDER BY g.code,g.field),'[]') INTO gaps FROM (
  SELECT code,field FROM governance.publication_diagnostics(revision)
  UNION SELECT stage,field FROM preparation.moderation_cases WHERE row_id=rid AND decision='accept_gap'
 ) g;
 INSERT INTO editorial.ready_handoffs(service_id,revision_id,row_id,row_head,accepted_gaps,note,decided_by)
 VALUES(t.service_id,revision,rid,expected_head,gaps,nullif(btrim(moderator_note),''),preparation.actor())
 RETURNING handoff_id INTO hid;
 INSERT INTO editorial.current_ready VALUES(t.service_id,rid,hid);
 RETURN preparation.receipt(e.workspace_id,'mark_offering_ready',payload,key,jsonb_build_object('handoff_id',hid,'revision_id',revision));
END $$;

CREATE FUNCTION preparation.reopen_offering(eid uuid,rid uuid,expected_handoff uuid,reason text,key uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE e preparation.editions:=preparation.authorize_edition(eid,true);
 payload jsonb:=jsonb_build_array(eid,rid,expected_handoff,reason); previous jsonb; version uuid;
BEGIN
 previous:=preparation.replay(e.workspace_id,'reopen_offering',payload,key);
 IF previous IS NOT NULL THEN RETURN previous; END IF;
 PERFORM governance.lock_operation();
 IF NOT EXISTS(SELECT FROM preparation.worksheet_rows WHERE id=rid AND edition_id=eid) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='worksheet_row_unavailable'; END IF;
 DELETE FROM editorial.current_ready WHERE row_id=rid AND handoff_id=expected_handoff;
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='handoff_changed'; END IF;
 INSERT INTO editorial.handoff_reopenings(handoff_id,actor_id,reason) VALUES(expected_handoff,preparation.actor(),reason);
 UPDATE preparation.offering_reviews SET version=gen_random_uuid() WHERE row_id=rid RETURNING offering_reviews.version INTO version;
 RETURN preparation.receipt(e.workspace_id,'reopen_offering',payload,key,jsonb_build_object('handoff_id',expected_handoff,'review_version',version));
END $$;

-- The projection may outlive the private edition. An admin can release its freeze by exact ID.
CREATE FUNCTION editorial.reopen_ready_handoff(hid uuid,reason text) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=preparation.actor();
BEGIN
 PERFORM access.require_admin();
 PERFORM governance.lock_operation();
 IF EXISTS(SELECT FROM editorial.handoff_reopenings r WHERE r.handoff_id=hid AND r.actor_id=actor AND r.reason=$2) THEN
  RETURN hid; END IF;
 DELETE FROM editorial.current_ready WHERE handoff_id=hid;
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='handoff_changed'; END IF;
 INSERT INTO editorial.handoff_reopenings(handoff_id,actor_id,reason) VALUES(hid,actor,reason);
 UPDATE preparation.offering_reviews t SET version=gen_random_uuid() FROM editorial.ready_handoffs h
 WHERE h.handoff_id=hid AND h.row_id=t.row_id;
 RETURN hid;
END $$;

CREATE FUNCTION preparation.guard_ready_row() RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 IF EXISTS(SELECT FROM editorial.current_ready WHERE row_id=NEW.id) AND EXISTS(
  SELECT FROM preparation.worksheet_versions a,preparation.worksheet_versions b WHERE a.id=OLD.head AND b.id=NEW.head
   AND (a.cells,a.state) IS DISTINCT FROM (b.cells,b.state)) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='reopen_required';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER guard_ready_row BEFORE UPDATE OF head ON preparation.worksheet_rows FOR EACH ROW EXECUTE FUNCTION preparation.guard_ready_row();
CREATE FUNCTION preparation.guard_ready_revision() RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 IF NEW.revision_id<>OLD.revision_id AND EXISTS(SELECT FROM editorial.current_ready WHERE service_id=NEW.entity_id) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='reopen_required'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER guard_ready_revision BEFORE UPDATE ON governance.working_heads FOR EACH ROW EXECUTE FUNCTION preparation.guard_ready_revision();

CREATE TABLE preparation.moderation_decisions (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, row_id uuid NOT NULL REFERENCES preparation.worksheet_rows ON DELETE CASCADE,
 row_head uuid NOT NULL, review_version uuid NOT NULL, stage text NOT NULL, field text NOT NULL, decision text NOT NULL,
 note text, actor_id uuid NOT NULL REFERENCES governance.actors, decided_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE FUNCTION preparation.record_moderation_decision() RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 INSERT INTO preparation.moderation_decisions(row_id,row_head,review_version,stage,field,decision,note,actor_id)
 SELECT r.id,r.head,t.version,NEW.stage,NEW.field,NEW.decision,NEW.note,NEW.actor_id
 FROM preparation.worksheet_rows r JOIN preparation.offering_reviews t ON t.row_id=r.id WHERE r.id=NEW.row_id;
 RETURN NEW;
END $$;
CREATE TRIGGER record_case_decision AFTER INSERT OR UPDATE ON preparation.moderation_cases
 FOR EACH ROW EXECUTE FUNCTION preparation.record_moderation_decision();

CREATE FUNCTION preparation.row_cases(rid uuid,cells jsonb)
RETURNS TABLE(stage text,field text,decision text,note text,actor_id uuid)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
 WITH recorded AS (
  SELECT c.*,base.cells AS previous_cells FROM preparation.moderation_cases c
  JOIN preparation.offering_reviews t USING(row_id)
  JOIN preparation.worksheet_versions base ON base.id=t.row_head WHERE c.row_id=rid
 )
 SELECT c.stage,c.field,c.decision,c.note,c.actor_id FROM recorded c
 WHERE c.stage<>'conflict' OR (cells->c.field) IS NOT DISTINCT FROM (c.previous_cells->c.field)
 UNION ALL
 SELECT 'conflict',f.key,'open',NULL,NULL FROM jsonb_each(cells) f WHERE f.value->>'conflict'='true'
 AND NOT EXISTS(SELECT FROM recorded c WHERE c.stage='conflict' AND c.field=f.key
  AND (cells->c.field) IS NOT DISTINCT FROM (c.previous_cells->c.field))
 UNION ALL
 SELECT DISTINCT 'hours',f.interval_id::text,'open','Associazione al corso incerta',NULL::uuid
 FROM preparation.offering_reviews t JOIN data.offering_facts f USING(revision_id)
 WHERE t.row_id=rid AND f.binding='unresolved' AND NOT EXISTS(
  SELECT FROM recorded c WHERE c.stage='hours' AND c.field=f.interval_id::text)

$$;

CREATE FUNCTION preparation.review_rows(eid uuid,area text,page_offset integer,page_limit integer,ids uuid[]) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=preparation.actor(); rows jsonb;
BEGIN
 IF eid IS NOT NULL THEN PERFORM preparation.authorize_edition(eid); END IF;
 IF cardinality(ids)>100 THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_moderation_page'; END IF;
 IF page_offset IS NULL OR page_offset<0 OR page_limit IS NULL OR page_limit NOT BETWEEN 1 AND 100 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_moderation_page'; END IF;
 WITH allowed AS MATERIALIZED (SELECT (value->>'id')::uuid id FROM jsonb_array_elements(preparation.list_workspaces(false))),
 selected AS (SELECT r.id AS row_id,r.head AS row_head,r.edition_id,r.record_no,r.index_id,t.service_id,t.revision_id,t.version AS review_version,
  h.handoff_id,e.workspace_id,e.source_id,source.name AS source_name,w.cells,w.selected,w.state,
  title.original_text AS offering_name FROM preparation.worksheet_rows r JOIN preparation.editions e ON e.id=r.edition_id
  JOIN sources.registry source ON source.source_id=e.source_id JOIN preparation.worksheet_versions w ON w.id=r.head
  JOIN allowed ON allowed.id=e.workspace_id LEFT JOIN preparation.offering_reviews t ON t.row_id=r.id
  LEFT JOIN data.service_revisions service ON service.revision_id=t.revision_id
  LEFT JOIN i18n.content_units title ON title.content_id=service.name_content_id
  LEFT JOIN editorial.current_ready h ON h.row_id=r.id WHERE (eid IS NULL OR e.id=eid) AND (ids IS NULL OR r.id=ANY(ids))
  AND (e.expires_at IS NULL OR e.expires_at>clock_timestamp())
  AND (area IS NULL OR EXISTS(SELECT FROM preparation.row_cases(r.id,w.cells) c WHERE c.stage=area AND c.decision IN ('open','defer','abandon')))
  ORDER BY r.display_order OFFSET page_offset LIMIT page_limit)
 SELECT coalesce(jsonb_agg(to_jsonb(s)||jsonb_build_object('diagnostics',
  coalesce((SELECT jsonb_agg(to_jsonb(d) ORDER BY code,field) FROM governance.publication_diagnostics(s.revision_id) d
  WHERE s.revision_id IS NOT NULL),'[]'),'cases',coalesce((
  SELECT jsonb_agg(to_jsonb(c) ORDER BY stage,field) FROM preparation.row_cases(s.row_id,s.cells) c),'[]'))
  ORDER BY r.display_order),'[]') INTO rows FROM selected s JOIN preparation.worksheet_rows r ON r.id=s.row_id;
 RETURN rows;
END $$;

CREATE FUNCTION preparation.moderation_rows(eid uuid,area text,page_offset integer,page_limit integer) RETURNS jsonb
LANGUAGE sql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
 SELECT preparation.review_rows(eid,area,page_offset,page_limit,NULL)
$$;
CREATE FUNCTION preparation.moderation_selection(ids uuid[]) RETURNS jsonb
LANGUAGE sql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
 SELECT preparation.review_rows(NULL,NULL,0,100,coalesce(ids,'{}'))
$$;

CREATE FUNCTION editorial.list_ready_handoffs(page_offset integer,page_limit integer) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
 PERFORM access.require_admin();
 IF page_offset IS NULL OR page_offset<0 OR page_limit IS NULL OR page_limit NOT BETWEEN 1 AND 100 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_moderation_page';
 END IF;
 SELECT coalesce(jsonb_agg(to_jsonb(h) ORDER BY event_at DESC,handoff_id),'[]') INTO result FROM (
  SELECT r.*,s.reopened_at,s.reason AS reopen_reason,coalesce(s.reopened_at,r.decided_at) AS event_at
  FROM editorial.ready_handoffs r LEFT JOIN editorial.handoff_reopenings s USING(handoff_id)
  ORDER BY event_at DESC,handoff_id OFFSET page_offset LIMIT page_limit) h;
 RETURN result;
END $$;

REVOKE ALL ON FUNCTION preparation.lock_review_selection(uuid[],uuid[]),preparation.row_cases(uuid,jsonb),preparation.review_rows(uuid,text,integer,integer,uuid[]),preparation.moderation_selection(uuid[]),preparation.lock_review_row(uuid,uuid,uuid),preparation.check_review_version(uuid,uuid),
 preparation.bind_offering_review(uuid,uuid,uuid,uuid,uuid,uuid),
 preparation.decide_moderation_case(uuid,uuid,uuid,uuid,text,text,text,text),
 preparation.mark_offering_ready(uuid,uuid,uuid,uuid,uuid,text,uuid),
 preparation.reopen_offering(uuid,uuid,uuid,text,uuid),preparation.guard_ready_row(),preparation.guard_ready_revision(),
 preparation.record_moderation_decision(),preparation.moderation_rows(uuid,text,integer,integer),
 editorial.list_ready_handoffs(integer,integer),editorial.reopen_ready_handoff(uuid,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION preparation.lock_review_selection(uuid[],uuid[]),preparation.moderation_selection(uuid[]),preparation.bind_offering_review(uuid,uuid,uuid,uuid,uuid,uuid),
 preparation.decide_moderation_case(uuid,uuid,uuid,uuid,text,text,text,text),
 preparation.mark_offering_ready(uuid,uuid,uuid,uuid,uuid,text,uuid),
 preparation.reopen_offering(uuid,uuid,uuid,text,uuid),preparation.moderation_rows(uuid,text,integer,integer),
 editorial.list_ready_handoffs(integer,integer),editorial.reopen_ready_handoff(uuid,text) TO egi_editorial;
COMMIT;
