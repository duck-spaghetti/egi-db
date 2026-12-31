BEGIN;
CREATE FUNCTION evidence_archive.workspace_registry_event() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE fence uuid; wid uuid;
BEGIN
 IF TG_TABLE_NAME='grants' THEN
  IF TG_OP='DELETE' THEN wid:=OLD.workspace_id; ELSE wid:=NEW.workspace_id; END IF;
 ELSE wid:=NEW.id; END IF;
 IF NOT EXISTS(SELECT FROM preparation.archive_links WHERE workspace_id=wid) THEN
  IF TG_OP='DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF; END IF;
 SELECT nonce INTO fence FROM evidence_archive.registry_fences WHERE transaction_id=pg_current_xact_id();
 IF fence IS NULL THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='archive_registry_fence_required'; END IF;
 INSERT INTO evidence_archive.registry_events(kind,payload,nonce)
 VALUES('workspace_policy_changed',jsonb_build_object('workspace_id',wid),fence);
 IF TG_OP='DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
END $$;
CREATE TRIGGER archive_workspace_grants AFTER INSERT OR UPDATE OR DELETE ON preparation.grants
 FOR EACH ROW EXECUTE FUNCTION evidence_archive.workspace_registry_event();
CREATE TRIGGER archive_workspace_state AFTER UPDATE ON preparation.workspaces
 FOR EACH ROW WHEN(OLD.state IS DISTINCT FROM NEW.state OR OLD.owner_actor_id IS DISTINCT FROM NEW.owner_actor_id)
 EXECUTE FUNCTION evidence_archive.workspace_registry_event();
-- Existing retention may remove private inputs. Such changes must be
-- published to the secondary registry before a restored database can reopen.
CREATE FUNCTION evidence_archive.workspace_input_retention_event() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE fence uuid;
BEGIN
 IF NOT EXISTS(SELECT FROM preparation.archive_links WHERE input_id=OLD.id) THEN RETURN OLD; END IF;
 SELECT nonce INTO fence FROM evidence_archive.registry_fences WHERE transaction_id=pg_current_xact_id();
 IF fence IS NULL THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='archive_registry_fence_required'; END IF;
 INSERT INTO evidence_archive.registry_events(kind,payload,nonce)
 VALUES('workspace_policy_changed',jsonb_build_object('workspace_id',OLD.workspace_id),fence);
 RETURN OLD;
END $$;
CREATE TRIGGER archive_input_retention BEFORE DELETE ON preparation.inputs
 FOR EACH ROW EXECUTE FUNCTION evidence_archive.workspace_input_retention_event();
REVOKE ALL ON FUNCTION evidence_archive.workspace_input_retention_event() FROM PUBLIC;
CREATE FUNCTION evidence_archive.export_registry_v2() RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE base jsonb; policies jsonb;
BEGIN
 base:=evidence_archive.export_registry();
 SELECT coalesce(jsonb_agg(jsonb_build_object(
  'workspace_id',w.id,'owner_actor_id',w.owner_actor_id,'revision',w.metadata_revision,'state',w.state,
  'grants',coalesce((SELECT jsonb_agg(jsonb_build_object('actor_id',g.actor_id,'permission',g.permission)
    ORDER BY g.actor_id) FROM preparation.grants g WHERE g.workspace_id=w.id),'[]'),
  'suppressed_acquisitions',coalesce((SELECT jsonb_agg(l.acquisition_id ORDER BY l.acquisition_id)
   FROM preparation.archive_links l LEFT JOIN evidence_archive.suppressions s USING(acquisition_id)
   WHERE l.workspace_id=w.id AND (s.acquisition_id IS NOT NULL OR
    (l.input_id IS NOT NULL AND NOT EXISTS(SELECT FROM preparation.inputs i WHERE i.id=l.input_id)))),'[]'),
  'suppressed_inputs',coalesce((SELECT jsonb_agg(l.input_id ORDER BY l.input_id) FROM preparation.archive_links l LEFT JOIN evidence_archive.suppressions s USING(acquisition_id)
   WHERE l.workspace_id=w.id AND l.input_id IS NOT NULL AND (s.acquisition_id IS NOT NULL OR
    NOT EXISTS(SELECT FROM preparation.inputs i WHERE i.id=l.input_id))),'[]'),
  'suppressed_editions',coalesce((SELECT jsonb_agg(DISTINCT m.edition_id ORDER BY m.edition_id)
   FROM preparation.archive_links l JOIN evidence_archive.suppressions s USING(acquisition_id)
   JOIN preparation.edition_members m ON m.id=l.edition_member_id WHERE l.workspace_id=w.id),'[]'),
  'editions',coalesce((SELECT jsonb_agg(jsonb_build_object('delivery_id',l.delivery_id,'member_id',l.edition_member_id,
   'expires_at',e.expires_at) ORDER BY l.delivery_id,l.member_key) FROM preparation.archive_links l
   LEFT JOIN preparation.edition_members m ON m.id=l.edition_member_id
   LEFT JOIN preparation.editions e ON e.id=m.edition_id WHERE l.workspace_id=w.id AND l.delivery_id IS NOT NULL),'[]')
 ) ORDER BY w.id),'[]') INTO policies FROM preparation.workspaces w
 WHERE EXISTS(SELECT FROM preparation.archive_links l WHERE l.workspace_id=w.id);
 RETURN base||jsonb_build_object('schema_version',2,'workspace_policies',policies);
END $$;
CREATE FUNCTION evidence_archive.backup_flow_manifest(bid uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE contents jsonb; links jsonb; attempts jsonb;
BEGIN
 contents:=evidence_archive.backup_manifest(bid);
 SELECT coalesce(jsonb_agg(to_jsonb(l) ORDER BY l.acquisition_id),'[]') INTO links FROM preparation.archive_links l;
 SELECT coalesce(jsonb_agg(jsonb_build_object('operation_id',f.intent_id,'authority',f.authority,
  'scope_id',f.scope_id,'operation',f.operation,'state',f.state,'failure_code',f.failure_code,
  'acquisition_id',f.body->'acquisition_id','result',f.result) ORDER BY f.intent_id),'[]')
 INTO attempts FROM evidence_archive.flow_intents f;
 RETURN jsonb_build_object('schema_version',2,'backup_id',bid,'contents',contents,'workspace_links',links,'attempts',attempts);
END $$;
REVOKE ALL ON FUNCTION evidence_archive.workspace_registry_event(),evidence_archive.export_registry_v2(),
 evidence_archive.backup_flow_manifest(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION evidence_archive.export_registry_v2(),evidence_archive.backup_flow_manifest(uuid) TO egi_archive_writer;
COMMIT;
