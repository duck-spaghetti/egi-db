BEGIN;
CREATE TABLE evidence_archive.uses (
 acquisition_id uuid NOT NULL REFERENCES evidence_archive.acquisitions,
 kind text NOT NULL CHECK(kind IN ('decision','citation','conflict','derivation','publication','operation','hold')),
 reference text NOT NULL CHECK(length(reference) BETWEEN 1 AND 512),
 started_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 released_at timestamptz CHECK(released_at>=started_at),
 PRIMARY KEY(acquisition_id,kind,reference)
);
CREATE TABLE evidence_archive.suppressions (
 acquisition_id uuid PRIMARY KEY REFERENCES evidence_archive.acquisitions,
 recorded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 reason text NOT NULL CHECK(length(reason) BETWEEN 1 AND 512),
 secondary_receipt text,
 CHECK(secondary_receipt IS NULL OR length(secondary_receipt) BETWEEN 1 AND 512)
);
ALTER FUNCTION evidence_archive.finish_write(uuid,jsonb,jsonb) RENAME TO finish_write_before_uses;
CREATE FUNCTION evidence_archive.finish_write(iid uuid,original jsonb,extracted jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE receipt jsonb; entry jsonb;
BEGIN
 receipt:=evidence_archive.finish_write_before_uses(iid,original,extracted);
 FOR entry IN SELECT jsonb_array_elements(coalesce(body->'uses','[]')) FROM evidence_archive.intents WHERE intent_id=iid LOOP
  INSERT INTO evidence_archive.uses(acquisition_id,kind,reference)
  VALUES((receipt->>'acquisition_id')::uuid,entry->>'kind',entry->>'reference')
  ON CONFLICT DO NOTHING;
 END LOOP;
 RETURN receipt;
END $$;
CREATE FUNCTION evidence_archive.use_acquisition(aid uuid,kind text,ref text,release boolean DEFAULT false) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM evidence_archive.writer();
 PERFORM pg_advisory_xact_lock(130,1);
 IF EXISTS(SELECT FROM evidence_archive.suppressions WHERE acquisition_id=aid) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='archive_suppressed'; END IF;
 IF release THEN
  UPDATE evidence_archive.uses SET released_at=clock_timestamp()
   WHERE acquisition_id=aid AND uses.kind=use_acquisition.kind AND reference=ref AND released_at IS NULL;
 ELSE
  INSERT INTO evidence_archive.uses(acquisition_id,kind,reference) VALUES(aid,kind,ref)
  ON CONFLICT ON CONSTRAINT uses_pkey DO UPDATE SET
   started_at=clock_timestamp(),released_at=NULL;
 END IF;
END $$;
CREATE FUNCTION evidence_archive.retention_plan() RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
 PERFORM evidence_archive.writer();
 PERFORM pg_advisory_xact_lock(130,1);
 SELECT coalesce(jsonb_agg(jsonb_build_object('acquisition_id',a.acquisition_id,
  'eligible_at',greatest(a.acquired_at,u.last_event)+interval '90 days',
  'eligible',a.acquired_at IS NOT NULL AND coalesce((a.metadata->>'uses_classified')::boolean,false) AND coalesce(u.active,0)=0
   AND greatest(a.acquired_at,u.last_event)+interval '90 days'<=clock_timestamp(),
  'active_uses',coalesce(u.active,0),'date_known',a.acquired_at IS NOT NULL)),'[]') INTO result
 FROM evidence_archive.acquisitions a LEFT JOIN LATERAL (
  SELECT max(coalesce(released_at,started_at)) last_event,count(*) FILTER(WHERE released_at IS NULL) active
  FROM evidence_archive.uses WHERE acquisition_id=a.acquisition_id) u ON true;
 RETURN result;
END $$;
ALTER FUNCTION evidence_archive.read_acquisition(uuid,uuid,uuid) RENAME TO read_acquisition_before_retention;
CREATE FUNCTION evidence_archive.read_acquisition(pid uuid,aid uuid,eid uuid DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
 -- Authorize before exposing whether a suppression exists.
 result:=evidence_archive.read_acquisition_before_retention(pid,aid,eid);
 IF EXISTS(SELECT FROM evidence_archive.suppressions WHERE acquisition_id=aid) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_acquisition_not_found'; END IF;
 RETURN result;
END $$;
REVOKE ALL ON ALL TABLES IN SCHEMA evidence_archive FROM PUBLIC,egi_library_operator,egi_archive_writer;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA evidence_archive FROM PUBLIC;
REVOKE ALL ON FUNCTION evidence_archive.finish_write_before_uses(uuid,jsonb,jsonb) FROM egi_archive_writer;
GRANT EXECUTE ON FUNCTION evidence_archive.finish_write(uuid,jsonb,jsonb) TO egi_archive_writer;
REVOKE ALL ON FUNCTION evidence_archive.read_acquisition_before_retention(uuid,uuid,uuid) FROM egi_library_operator;
GRANT EXECUTE ON FUNCTION evidence_archive.read_acquisition(uuid,uuid,uuid) TO egi_library_operator;
GRANT EXECUTE ON FUNCTION evidence_archive.use_acquisition(uuid,text,text,boolean),evidence_archive.retention_plan() TO egi_archive_writer;
COMMIT;
