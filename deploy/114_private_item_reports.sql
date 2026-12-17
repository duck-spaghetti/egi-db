-- Private append-only reports preserve the viewed work version without editing it.
-- requires: 101_preparation_bindings 102_preparation_derivation
BEGIN;
CREATE TABLE editorial.private_item_reports (
 report_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 preparation_id uuid NOT NULL,item_id uuid NOT NULL,viewed_version_id uuid NOT NULL,
 source_key text,cm_revision_id uuid,private_version_id uuid,
 message text NOT NULL CHECK(length(message) BETWEEN 1 AND 2000 AND message !~ '^[[:space:]]*$'),
 submitted_by uuid NOT NULL REFERENCES governance.actors,
 submitted_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 request_key uuid NOT NULL,fingerprint text NOT NULL,
 FOREIGN KEY(preparation_id,item_id) REFERENCES editorial.preparation_members(preparation_id,item_id),
 FOREIGN KEY(source_key,cm_revision_id) REFERENCES editorial.catalogue_versions(source_key,revision_id),
 FOREIGN KEY(private_version_id,item_id) REFERENCES editorial.preparation_work_versions(version_id,item_id),
 CHECK((source_key IS NOT NULL AND cm_revision_id IS NOT NULL AND private_version_id IS NULL)
    OR(source_key IS NULL AND cm_revision_id IS NULL AND private_version_id IS NOT NULL)),
 CHECK(viewed_version_id=coalesce(cm_revision_id,private_version_id)),
 UNIQUE(submitted_by,request_key)
);
CREATE INDEX private_item_reports_queue ON editorial.private_item_reports(preparation_id,submitted_at,report_id);
CREATE INDEX private_item_reports_item ON editorial.private_item_reports(preparation_id,item_id,submitted_at,report_id);
CREATE TRIGGER private_item_reports_immutable BEFORE UPDATE OR DELETE ON editorial.private_item_reports
 FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();
REVOKE ALL ON editorial.private_item_reports FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE FUNCTION editorial.private_report_context(pid uuid,item uuid,writing boolean) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.library_actor();bound editorial.local_request_context;entry editorial.preparation_library;
BEGIN
 SELECT * INTO bound FROM editorial.local_request_context WHERE transaction_id=pg_current_xact_id_if_assigned();
 IF writing IS NULL OR bound.transaction_id IS NULL OR bound.purpose<>'library'
  OR bound.preparation_id IS DISTINCT FROM pid OR bound.item_id IS DISTINCT FROM item
  OR(writing AND NOT bound.mutation) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='private_report_scope_required'; END IF;
 entry:=editorial.library_authorize(pid,CASE WHEN writing THEN 'edit' ELSE 'read' END,writing);
 IF writing AND entry.state<>'working' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='preparation_read_only'; END IF;
 RETURN actor;
END $$;
REVOKE ALL ON FUNCTION editorial.private_report_context(uuid,uuid,boolean) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE FUNCTION editorial.submit_private_item_report(pid uuid,item uuid,viewed uuid,body text,rkey uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.private_report_context(pid,item,true);member editorial.preparation_members;
 prior editorial.private_item_reports;result editorial.private_item_reports;digest text;version_value jsonb;clean text:=regexp_replace(body,'^[[:space:]]+|[[:space:]]+$','','g');
BEGIN
 IF viewed IS NULL OR rkey IS NULL OR body IS NULL OR length(clean) NOT BETWEEN 1 AND 2000 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_private_report'; END IF;
 digest:=preparation.digest(jsonb_build_array(pid,item,viewed,clean));
 SELECT * INTO prior FROM editorial.private_item_reports WHERE submitted_by=actor AND request_key=rkey;
 IF FOUND THEN
  IF prior.fingerprint<>digest THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='private_report_request_reused'; END IF;
  result:=prior;
 ELSE
  -- Historical viewed versions remain valid evidence; never substitute the new head.
  version_value:=editorial.read_preparation_item(pid,item,viewed);
  SELECT * INTO STRICT member FROM editorial.preparation_members WHERE preparation_id=pid AND item_id=submit_private_item_report.item;
  INSERT INTO editorial.private_item_reports(preparation_id,item_id,viewed_version_id,source_key,cm_revision_id,private_version_id,message,submitted_by,request_key,fingerprint)
  VALUES(pid,item,viewed,member.source_key,CASE WHEN member.source_key IS NOT NULL THEN viewed END,
   CASE WHEN member.source_key IS NULL THEN viewed END,clean,actor,rkey,digest) RETURNING * INTO result;
 END IF;
 RETURN jsonb_build_object('schema_version',1,'report_id',result.report_id,'receipt',result.report_id,
  'preparation_id',result.preparation_id,'item_id',result.item_id,'viewed_version_id',result.viewed_version_id,
  'submitted_at',result.submitted_at,'state','received');
END $$;
REVOKE ALL ON FUNCTION editorial.submit_private_item_report(uuid,uuid,uuid,text,uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.submit_private_item_report(uuid,uuid,uuid,text,uuid) TO egi_writer;

CREATE FUNCTION editorial.list_private_item_reports(pid uuid,item uuid DEFAULT NULL,skip integer DEFAULT 0,lim integer DEFAULT 50) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.private_report_context(pid,item,false);result jsonb;total bigint;
BEGIN
 IF skip IS NULL OR skip<0 OR lim IS NULL OR lim NOT BETWEEN 1 AND 200 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_report_page'; END IF;
 IF item IS NOT NULL AND NOT EXISTS(SELECT FROM editorial.preparation_members m WHERE m.preparation_id=pid AND m.item_id=item) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='preparation_item_not_found'; END IF;
 SELECT count(*) INTO total FROM editorial.private_item_reports r WHERE r.preparation_id=pid AND(item IS NULL OR r.item_id=item);
 SELECT coalesce(jsonb_agg(jsonb_build_object('report_id',r.report_id,'item_id',r.item_id,
  'viewed_version_id',r.viewed_version_id,'message',r.message,'submitted_at',r.submitted_at,'state','received') ORDER BY r.submitted_at,r.report_id),'[]')
 INTO result FROM(SELECT * FROM editorial.private_item_reports r WHERE r.preparation_id=pid AND(item IS NULL OR r.item_id=item)
  ORDER BY r.submitted_at,r.report_id LIMIT lim OFFSET skip) r;
 RETURN jsonb_build_object('schema_version',1,'preparation_id',pid,'items',result,'total',total,'offset',skip,'limit',lim);
END $$;
REVOKE ALL ON FUNCTION editorial.list_private_item_reports(uuid,uuid,integer,integer) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.list_private_item_reports(uuid,uuid,integer,integer) TO egi_writer;
COMMENT ON TABLE editorial.private_item_reports IS 'Private immutable reports on the viewed preparation version; no automatic work/canonical/public mutation.';
COMMIT;
