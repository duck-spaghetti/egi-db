BEGIN;
-- Retain complete immutable inputs independently of the mutable review heads.
CREATE TABLE editorial.catalogue_archives(
 archive text PRIMARY KEY, digest text NOT NULL, payload jsonb NOT NULL,
 imported_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TABLE editorial.catalogue_captures(
 archive text REFERENCES editorial.catalogue_archives, source_key text,
 original bytea NOT NULL, extracted text NOT NULL, PRIMARY KEY(archive,source_key)
);
CREATE TABLE editorial.catalogue_cards(
 source_key text PRIMARY KEY, service_id uuid UNIQUE NOT NULL REFERENCES data.services,
 assertion_id uuid NOT NULL REFERENCES sources.assertions,
 collection text NOT NULL CHECK(collection IN ('working','pending','new')),
 original jsonb NOT NULL, summary jsonb NOT NULL,
 CHECK(original->>'id'=source_key)
);
CREATE TABLE editorial.catalogue_versions(
 source_key text REFERENCES editorial.catalogue_cards, version integer CHECK(version>=0),
 revision_id uuid UNIQUE NOT NULL REFERENCES data.service_revisions,
 draft jsonb NOT NULL, receipt uuid UNIQUE NOT NULL, request_hash text NOT NULL,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 PRIMARY KEY(source_key,version)
);
CREATE TABLE editorial.catalogue_findings(
 archive text REFERENCES editorial.catalogue_archives, run text, finding text,
 source_key text NOT NULL REFERENCES editorial.catalogue_cards,
 payload jsonb NOT NULL, PRIMARY KEY(archive,run,finding)
);
CREATE TABLE editorial.catalogue_events(
 archive text, run text, finding text, version integer, source_key text,
 decision jsonb NOT NULL, actor uuid NOT NULL REFERENCES governance.actors,
 recorded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 PRIMARY KEY(archive,run,finding,version),
 FOREIGN KEY(archive,run,finding) REFERENCES editorial.catalogue_findings,
 FOREIGN KEY(source_key,version) REFERENCES editorial.catalogue_versions
);
CREATE VIEW editorial.catalogue_heads AS
 SELECT DISTINCT ON(source_key) * FROM editorial.catalogue_versions ORDER BY source_key,version DESC;
CREATE VIEW editorial.catalogue_queue AS
 SELECT f.*, coalesce(e.decision,f.payload->'decision') AS decision
 FROM editorial.catalogue_findings f
 LEFT JOIN LATERAL (SELECT decision FROM editorial.catalogue_events e
   WHERE (e.archive,e.run,e.finding,e.source_key)=(f.archive,f.run,f.finding,f.source_key)
   ORDER BY version DESC LIMIT 1) e ON true
 WHERE f.archive='reviewer-tools-pilot/runtime' AND f.run='reviewer-tools-pilot'
 AND jsonb_array_length(f.payload->'options')>0
 AND coalesce(e.decision,f.payload->'decision')->>'action' IN ('pending','deferred');

CREATE FUNCTION editorial.catalogue_record(k text, expected integer, revision uuid, body jsonb,
 token uuid, fingerprint text, decisions jsonb) RETURNS integer LANGUAGE plpgsql AS $$
DECLARE head integer; item record; target uuid;
BEGIN
 SELECT service_id INTO STRICT target FROM editorial.catalogue_cards WHERE source_key=k FOR UPDATE;
 SELECT coalesce(max(version),-1) INTO head FROM editorial.catalogue_versions WHERE source_key=k;
 IF head<>expected OR NOT EXISTS(SELECT FROM governance.working_heads WHERE entity_id=target AND revision_id=revision)
 THEN RAISE EXCEPTION 'stale catalogue head' USING ERRCODE='40001'; END IF;
 INSERT INTO editorial.catalogue_versions VALUES(k,head+1,revision,body,token,fingerprint,DEFAULT);
 FOR item IN SELECT * FROM jsonb_each(decisions) LOOP
  INSERT INTO editorial.catalogue_events(archive,run,finding,version,source_key,decision,actor)
   SELECT archive,run,finding,head+1,k,item.value,governance.current_actor()
   FROM editorial.catalogue_findings WHERE source_key=k AND archive='reviewer-tools-pilot/runtime'
    AND run='reviewer-tools-pilot' AND finding=item.key;
  IF NOT FOUND THEN RAISE EXCEPTION 'foreign proposal'; END IF;
 END LOOP;
 RETURN head+1;
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_record FROM PUBLIC;
-- Only project unambiguous service facts into core. Keep scoped occurrences in the version.
CREATE FUNCTION editorial.catalogue_fields(detail jsonb) RETURNS jsonb
LANGUAGE sql IMMUTABLE AS $$
 SELECT jsonb_build_object(
 'contacts',coalesce((SELECT jsonb_agg(jsonb_build_object('channel_type',
   CASE c->>'channel' WHEN 'website' THEN 'web' WHEN 'phone' THEN 'phone' WHEN 'email' THEN 'email' ELSE 'other' END,
   'value',c->>'value','sort_order',n) ORDER BY n)
   FROM jsonb_array_elements(detail->'contacts') WITH ORDINALITY t(c,n)
   WHERE c->>'owner'='service' AND btrim(c->>'value')<>''),'[]'),
 'cost_state',CASE WHEN jsonb_array_length(detail->'costs')=1 AND detail#>>'{costs,0,scope}'='service'
   AND detail#>>'{costs,0,state}' IN ('paid','free','variable') THEN detail#>>'{costs,0,state}' ELSE 'unknown' END,
 'schedules',coalesce((SELECT jsonb_agg(jsonb_build_object('timezone',coalesce(s->>'timezone','Europe/Rome'),
   'scope','service','days',days,'valid_from',s->>'valid_from','valid_until',s->>'valid_to'))
   FROM jsonb_array_elements(detail->'schedules') s
   CROSS JOIN LATERAL (SELECT jsonb_agg(jsonb_build_object('weekday',weekday_key,'state','intervals','intervals',slots)) days
    FROM (SELECT i->>'weekday' AS weekday_key,jsonb_agg(jsonb_build_object('opens',i->>'start','closes',i->>'end',
     'end_day_offset',CASE WHEN (i->>'overnight')::boolean THEN 1 ELSE 0 END)) slots
     FROM jsonb_array_elements(s->'intervals') i GROUP BY 1) grouped) week
   WHERE days IS NOT NULL AND s->>'scope'='service' AND s->>'review_state' IS NULL
   AND s->>'calendar_state' IS NULL AND NOT coalesce((s->>'appointment_required')::boolean,false)
   AND NOT EXISTS(SELECT FROM jsonb_array_elements(s->'intervals') i WHERE i->>'end'='24:00'
    OR ((i->>'end') <= (i->>'start')) IS DISTINCT FROM coalesce((i->>'overnight')::boolean,false))),'[]'))
$$;
REVOKE ALL ON FUNCTION editorial.catalogue_fields FROM PUBLIC;
COMMIT;
