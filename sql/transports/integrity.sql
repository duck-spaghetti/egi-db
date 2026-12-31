CREATE FUNCTION transports.require_finish() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF EXISTS (SELECT FROM transports.versions WHERE version_key=NEW.version_key AND completed_at IS NULL) THEN
        RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='transport_load_unfinished';
    END IF;
    RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER finish_required AFTER INSERT ON transports.versions
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION transports.require_finish();
