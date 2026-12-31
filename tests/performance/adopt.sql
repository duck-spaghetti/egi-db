\ir import.sql
CREATE FUNCTION pg_temp.adopt_trial(cid uuid,pid uuid,version uuid,n int)
RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE staged jsonb; started timestamptz:=clock_timestamp(); stage_ms numeric; apply_ms numeric; current_rev bigint;
BEGIN
    staged:=api.adoption_stage(cid,pid,version,gen_random_uuid(),0);
    stage_ms:=1000*extract(epoch FROM clock_timestamp()-started);
    IF (staged->>'selected')::int<>n+3 OR (staged->>'pending')::int<>0 THEN
        RAISE EXCEPTION 'Unexpected selection %',staged;
    END IF;
    started:=clock_timestamp();
    current_rev:=api.adoption_apply(cid,(staged->>'adoption_id')::uuid,(staged->>'token')::uuid,'Load fixture');
    apply_ms:=1000*extract(epoch FROM clock_timestamp()-started);
    RETURN jsonb_build_object('case','adopt','n',n,'stage_ms',stage_ms,'apply_ms',apply_ms,'revision',current_rev);
END $$;
GRANT EXECUTE ON FUNCTION pg_temp.adopt_trial TO fixture_editor;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.catalogue_create(gen_random_uuid(),'bulk','Services') AS cat \gset
COMMIT;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT pg_temp.adopt_trial(:'cat',:'prep',:'frozen',:size);
ROLLBACK;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT pg_temp.adopt_trial(:'cat',:'prep',:'frozen',:size);
ROLLBACK;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT pg_temp.adopt_trial(:'cat',:'prep',:'frozen',:size);
COMMIT;
ANALYZE;
SELECT pg_temp.assert_true((SELECT count(*) FROM catalogue.listings WHERE catalogue_id=:'cat')=:size,'size');
