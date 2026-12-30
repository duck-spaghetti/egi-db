-- Exercise all three public transitions and ensure a failed activation
-- does not move the public pointer or increment its generation.
CREATE OR REPLACE FUNCTION pg_temp.expect_activation_denied(cid uuid,why text,
    previous uuid DEFAULT NULL,restore uuid DEFAULT NULL)
RETURNS void LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE before_attempt jsonb:=api.public_sequence(cid); candidate uuid; approval uuid;
BEGIN
    candidate:=api.release_freeze(cid,gen_random_uuid(),(api.catalogue_overview(cid)->>'revision')::bigint,
        previous,why,restore);
    approval:=api.release_review(cid,candidate,true,why);
    PERFORM pg_temp.expect_error(format('SELECT api.release_activate(%L,%L,%L,%L,%L)',
        cid,candidate,approval,previous,why),'42501');
    PERFORM pg_temp.assert_true(api.public_sequence(cid)=before_attempt,'no public change after '||why);
END $$;
GRANT EXECUTE ON FUNCTION pg_temp.expect_activation_denied TO PUBLIC;
