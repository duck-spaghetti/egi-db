-- Call these only from disposable contract fixtures, in the same backend.
CREATE OR REPLACE FUNCTION pg_temp.assert_true(ok boolean, explanation text) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    IF ok IS NOT TRUE THEN RAISE EXCEPTION 'Failed expectation: %',explanation; END IF;
END $$;

CREATE OR REPLACE FUNCTION pg_temp.expect_error(stmt text, expected text, reason text DEFAULT NULL)
RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    BEGIN
        EXECUTE stmt;
    EXCEPTION WHEN OTHERS THEN
        IF SQLSTATE <> expected OR (reason IS NOT NULL AND SQLERRM <> reason) THEN RAISE; END IF;
        RETURN;
    END;
    RAISE EXCEPTION 'Expected % for %',expected,stmt;
END $$;
GRANT EXECUTE ON FUNCTION pg_temp.assert_true, pg_temp.expect_error TO PUBLIC;
