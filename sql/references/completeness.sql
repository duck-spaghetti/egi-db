CREATE FUNCTION geo.complete_build() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF EXISTS(SELECT FROM geo.address_builds WHERE snapshot_id=NEW.snapshot_id AND NOT sealed) THEN
        RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='incomplete_address_build';
    END IF;
    RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER complete_build AFTER INSERT ON geo.address_builds
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION geo.complete_build();
