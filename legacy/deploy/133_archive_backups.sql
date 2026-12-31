BEGIN;
CREATE TABLE evidence_archive.backup_sets (
 backup_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 state text NOT NULL DEFAULT 'pending' CHECK(state IN ('pending','complete','failed')),
 manifest jsonb,
 secondary_receipt text,
 expires_at timestamptz NOT NULL,
 CHECK(state<>'complete' OR (manifest IS NOT NULL AND secondary_receipt IS NOT NULL))
);
CREATE TABLE evidence_archive.backup_contents (
 backup_id uuid REFERENCES evidence_archive.backup_sets,
 content_id uuid REFERENCES evidence_archive.contents,
 PRIMARY KEY(backup_id,content_id)
);
CREATE TABLE evidence_archive.restore_gate (
 singleton boolean PRIMARY KEY DEFAULT true CHECK(singleton),
 restoring boolean NOT NULL DEFAULT false,
 opened boolean NOT NULL DEFAULT false,
 registry_digest text CHECK(registry_digest ~ '^[0-9a-f]{64}$')
);
INSERT INTO evidence_archive.restore_gate DEFAULT VALUES;
CREATE TABLE evidence_archive.registry_fences (
 nonce uuid PRIMARY KEY, transaction_id xid8 UNIQUE NOT NULL,
 acknowledged boolean NOT NULL DEFAULT false
);
CREATE TABLE evidence_archive.registry_events (
 event_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 kind text NOT NULL, payload jsonb NOT NULL,
 nonce uuid NOT NULL REFERENCES evidence_archive.registry_fences
);
CREATE FUNCTION evidence_archive.begin_registry_change(nonce uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM evidence_archive.writer();
 INSERT INTO evidence_archive.registry_fences(nonce,transaction_id) VALUES(nonce,pg_current_xact_id());
END $$;
CREATE FUNCTION evidence_archive.registry_event() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE fence uuid; payload jsonb; kind text;
BEGIN
 -- Activate fencing only once an archive actually has acquisitions.
 IF NOT EXISTS(SELECT FROM evidence_archive.acquisitions) THEN
  IF TG_OP='DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
 END IF;
 SELECT nonce INTO fence FROM evidence_archive.registry_fences WHERE transaction_id=pg_current_xact_id();
 IF fence IS NULL THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='archive_registry_fence_required'; END IF;
 IF TG_TABLE_NAME='preparation_library_grants' THEN
  kind:='grant_revoked';payload:=jsonb_build_object('preparation_id',OLD.preparation_id,'actor_id',OLD.actor_id,'capability',OLD.capability);
 ELSIF TG_TABLE_NAME='actors' THEN
  kind:='actor_disabled';payload:=jsonb_build_object('actor_id',NEW.actor_id);
 ELSE
  kind:='acquisition_suppressed';payload:=jsonb_build_object('acquisition_id',NEW.acquisition_id);
 END IF;
 INSERT INTO evidence_archive.registry_events(kind,payload,nonce) VALUES(kind,payload,fence);
 IF TG_OP='DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
END $$;
CREATE TRIGGER archive_grant_revocation AFTER DELETE ON editorial.preparation_library_grants
 FOR EACH ROW EXECUTE FUNCTION evidence_archive.registry_event();
CREATE TRIGGER archive_actor_disable AFTER UPDATE ON governance.actors
 FOR EACH ROW WHEN(OLD.enabled AND NOT NEW.enabled) EXECUTE FUNCTION evidence_archive.registry_event();
CREATE TRIGGER archive_suppression AFTER INSERT ON evidence_archive.suppressions
 FOR EACH ROW EXECUTE FUNCTION evidence_archive.registry_event();
CREATE FUNCTION evidence_archive.export_registry() RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
 PERFORM evidence_archive.writer();
 SELECT jsonb_build_object(
  'suppressed_acquisitions',coalesce((SELECT jsonb_agg(acquisition_id ORDER BY acquisition_id) FROM evidence_archive.suppressions),'[]'),
  'revoked_grants',coalesce((SELECT jsonb_agg(payload ORDER BY event_id) FROM evidence_archive.registry_events e
    WHERE kind='grant_revoked' AND NOT EXISTS(SELECT FROM editorial.preparation_library_grants g
      WHERE g.preparation_id=(e.payload->>'preparation_id')::uuid AND g.actor_id=(e.payload->>'actor_id')::uuid
       AND g.capability=e.payload->>'capability')),'[]'),
  'disabled_actors',coalesce((SELECT jsonb_agg(actor_id ORDER BY actor_id) FROM governance.actors WHERE NOT enabled),'[]')) INTO result;
 RETURN result;
END $$;
CREATE FUNCTION evidence_archive.acknowledge_registry(nonce uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM evidence_archive.writer();
 UPDATE evidence_archive.registry_fences SET acknowledged=true WHERE registry_fences.nonce=acknowledge_registry.nonce;
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_registry_fence_missing'; END IF;
END $$;
CREATE FUNCTION evidence_archive.check_restore_gate() RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 IF EXISTS(SELECT FROM evidence_archive.restore_gate WHERE restoring AND NOT opened) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='archive_restore_closed'; END IF;
END $$;
ALTER FUNCTION evidence_archive.read_acquisition(uuid,uuid,uuid) RENAME TO read_acquisition_before_restore;
CREATE FUNCTION evidence_archive.read_acquisition(pid uuid,aid uuid,eid uuid DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM evidence_archive.check_restore_gate();
 RETURN evidence_archive.read_acquisition_before_restore(pid,aid,eid);
END $$;
CREATE FUNCTION evidence_archive.begin_backup(expiry timestamptz) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result uuid;
BEGIN
 PERFORM evidence_archive.writer(); PERFORM pg_advisory_xact_lock(130,1);
 IF expiry IS NULL OR expiry<=clock_timestamp() THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_backup_expiry'; END IF;
 INSERT INTO evidence_archive.backup_sets(expires_at) VALUES(expiry) RETURNING backup_id INTO result;
 INSERT INTO evidence_archive.backup_contents SELECT result,content_id FROM evidence_archive.contents;
 RETURN result;
END $$;
CREATE FUNCTION evidence_archive.backup_manifest(bid uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
 PERFORM evidence_archive.writer();
 IF current_setting('transaction_isolation')<>'repeatable read' THEN
  RAISE EXCEPTION USING ERRCODE='25001',MESSAGE='archive_backup_snapshot_required'; END IF;
 IF NOT EXISTS(SELECT FROM evidence_archive.backup_sets WHERE backup_id=bid AND state='pending') THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_backup_not_found'; END IF;
 -- All contents visible in this snapshot are protected by a pending backup fence.
 SELECT coalesce(jsonb_agg(to_jsonb(c)||jsonb_build_object('locations',
  (SELECT jsonb_agg(to_jsonb(l)) FROM evidence_archive.locations l WHERE l.content_id=c.content_id))),'[]')
 INTO result FROM evidence_archive.contents c;
 UPDATE evidence_archive.backup_sets SET manifest=result WHERE backup_id=bid;
 INSERT INTO evidence_archive.backup_contents
 SELECT bid,(x->>'content_id')::uuid FROM jsonb_array_elements(result) x ON CONFLICT DO NOTHING;
 RETURN result;
END $$;
CREATE FUNCTION evidence_archive.finish_backup(bid uuid,manifest jsonb,receipt text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM evidence_archive.writer(); PERFORM pg_advisory_xact_lock(130,1);
 IF jsonb_typeof(manifest) IS DISTINCT FROM 'array' OR receipt IS NULL OR length(receipt) NOT BETWEEN 1 AND 512 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_backup_receipt'; END IF;
 UPDATE evidence_archive.backup_sets SET state='complete',manifest=finish_backup.manifest,secondary_receipt=receipt
 WHERE backup_id=bid AND state='pending' AND backup_sets.manifest=finish_backup.manifest;
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='archive_backup_not_pending'; END IF;
 INSERT INTO evidence_archive.backup_contents
 SELECT bid,(x->>'content_id')::uuid FROM jsonb_array_elements(manifest) x ON CONFLICT DO NOTHING;
END $$;
CREATE FUNCTION evidence_archive.backup_protected(cid uuid) RETURNS boolean
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT EXISTS(SELECT FROM evidence_archive.backup_sets WHERE state='pending') OR EXISTS(
  SELECT FROM evidence_archive.backup_contents bc JOIN evidence_archive.backup_sets b USING(backup_id)
  WHERE bc.content_id=cid AND b.state='complete' AND b.expires_at>clock_timestamp()) $$;
ALTER FUNCTION evidence_archive.retention_plan() RENAME TO retention_plan_before_backups;
CREATE FUNCTION evidence_archive.retention_plan() RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE plan jsonb; entry jsonb; protected boolean; result jsonb:='[]';
BEGIN
 plan:=evidence_archive.retention_plan_before_backups();
 FOR entry IN SELECT jsonb_array_elements(plan) LOOP
  SELECT coalesce(bool_or(evidence_archive.backup_protected(c.content_id)),false) INTO protected
  FROM evidence_archive.contents c WHERE c.content_id IN (
   SELECT content_id FROM evidence_archive.acquisitions WHERE acquisition_id=(entry->>'acquisition_id')::uuid
   UNION SELECT content_id FROM evidence_archive.extractions WHERE acquisition_id=(entry->>'acquisition_id')::uuid);
  result:=result||jsonb_build_array(entry||jsonb_build_object('backup_protected',protected,
    'eligible',(entry->>'eligible')::boolean AND NOT protected));
 END LOOP;
 RETURN result;
END $$;
-- No automatic TTL, purge, restore opening, or remote receipt is manufactured here.
REVOKE ALL ON ALL TABLES IN SCHEMA evidence_archive FROM PUBLIC,egi_library_operator,egi_archive_writer;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA evidence_archive FROM PUBLIC;
REVOKE ALL ON FUNCTION evidence_archive.retention_plan_before_backups() FROM egi_archive_writer;
GRANT EXECUTE ON FUNCTION evidence_archive.retention_plan() TO egi_archive_writer;
REVOKE ALL ON FUNCTION evidence_archive.read_acquisition_before_restore(uuid,uuid,uuid) FROM egi_library_operator;
GRANT EXECUTE ON FUNCTION evidence_archive.read_acquisition(uuid,uuid,uuid) TO egi_library_operator;
GRANT EXECUTE ON FUNCTION evidence_archive.begin_backup(timestamptz),evidence_archive.backup_manifest(uuid),
 evidence_archive.finish_backup(uuid,jsonb,text) TO egi_archive_writer;
GRANT EXECUTE ON FUNCTION evidence_archive.begin_registry_change(uuid),evidence_archive.export_registry(),
 evidence_archive.acknowledge_registry(uuid) TO egi_archive_writer;
COMMIT;
