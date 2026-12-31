\ir adopt.sql
CREATE FUNCTION pg_temp.publish_trial(cid uuid,n int)
RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE candidate uuid; approval uuid; started timestamptz:=clock_timestamp(); freeze_ms numeric;
    review_ms numeric; activation_ms numeric; status bigint;
BEGIN
    candidate:=api.release_freeze(cid,gen_random_uuid(),1,NULL,'Trial');
    freeze_ms:=1000*extract(epoch FROM clock_timestamp()-started);
    started:=clock_timestamp();
    approval:=api.release_review(cid,candidate,true,'Checked');
    review_ms:=1000*extract(epoch FROM clock_timestamp()-started);
    started:=clock_timestamp();
    status:=api.release_activate(cid,candidate,approval,NULL,'Trial');
    activation_ms:=1000*extract(epoch FROM clock_timestamp()-started);
    RETURN jsonb_build_object('case','publish','n',n,'freeze_ms',freeze_ms,'review_ms',review_ms,
        'activate_ms',activation_ms,'public_sequence',status);
END $$;
GRANT EXECUTE ON FUNCTION pg_temp.publish_trial TO fixture_editor;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT pg_temp.publish_trial(:'cat',:size);
ROLLBACK;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT pg_temp.publish_trial(:'cat',:size);
ROLLBACK;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT pg_temp.publish_trial(:'cat',:size);
COMMIT;
ANALYZE;
SELECT active_release AS release FROM catalogue.catalogues WHERE catalogue_id=:'cat' \gset
SELECT pg_temp.assert_true((SELECT count(*) FROM catalogue.release_entries WHERE release_id=:'release')=:size,'published');
SELECT s.nspname,sum(pg_total_relation_size(c.oid)) AS bytes
    FROM pg_class c JOIN pg_namespace s ON s.oid=c.relnamespace WHERE c.relkind='r'
    AND s.nspname IN ('preparation','cards','catalogue','i18n') GROUP BY 1 ORDER BY 1;
