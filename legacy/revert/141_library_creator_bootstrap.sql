BEGIN;
CREATE OR REPLACE FUNCTION editorial.library_creator() RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN NEW.created_by:=editorial.library_actor(); RETURN NEW; END $$;
COMMIT;
