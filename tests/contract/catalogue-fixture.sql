-- Reusable public, synthetic ANNCSU records; callers own the transaction.
CREATE FUNCTION pg_temp.catalogue_fixture(publication date, extra_civics integer DEFAULT 0) RETURNS uuid LANGUAGE plpgsql AS $$
DECLARE identifier uuid; receipt jsonb;
BEGIN
 receipt:=jsonb_build_object('url','https://example.invalid/anncsu.zip','sha256',repeat('a',64),
  'bytes',100,'release_date',publication,'retrieved_at','2026-12-03T00:00:00Z');
 identifier:=(api.address_begin(publication,receipt,receipt,4,9+extra_civics)->>'snapshot_id')::uuid;
 PERFORM api.address_load_streets(identifier,jsonb_set('[
  {"street_id":"1","municipality_code":"058091","name":"VIA OSTIENSE","declared_accesses":7},
  {"street_id":"2","municipality_code":"058091","name":"VIA XX SETTEMBRE 20","declared_accesses":0},
  {"street_id":"3","municipality_code":"058091","name":"VIALE GUGLIELMO MARCONI","declared_accesses":2},
  {"street_id":"4","municipality_code":"058091","name":"VIA ROMA 2000","declared_accesses":0}]'::jsonb,
  '{0,declared_accesses}',to_jsonb(7+extra_civics)));
 PERFORM api.address_load_civics(identifier,'[
  {"access_id":"1","street_id":"1","civic":"2","longitude":12.5,"latitude":41.9,"method":"3"},
  {"access_id":"2","street_id":"1","civic":"4","longitude":12.501,"latitude":41.9,"method":"3"},
  {"access_id":"3","street_id":"1","civic":"12","exponent":"A","longitude":12.502,"latitude":41.9,"method":"3"},
  {"access_id":"4","street_id":"1","civic":"1","longitude":12.5,"latitude":41.9,"method":"3"},
  {"access_id":"5","street_id":"1","civic":"5","longitude":12.501,"latitude":41.9,"method":"3"},
  {"access_id":"6","street_id":"1","civic":"97"},
  {"access_id":"7","street_id":"1","civic":"2000","longitude":12.6,"latitude":41.9,"method":"3"},
  {"access_id":"8","street_id":"3","civic":"10","longitude":12.5,"latitude":41.9,"method":"3"},
  {"access_id":"9","street_id":"3","civic":"20","longitude":12.51,"latitude":41.9,"method":"3"}]');
 IF extra_civics>0 THEN
  PERFORM api.address_load_civics(identifier,(SELECT jsonb_agg(jsonb_build_object(
   'access_id',(100+i)::text,'street_id','1','civic',i::text)) FROM generate_series(2001,2000+extra_civics) i));
 END IF;
 RETURN identifier;
END $$;

GRANT EXECUTE ON FUNCTION pg_temp.catalogue_fixture TO PUBLIC;
