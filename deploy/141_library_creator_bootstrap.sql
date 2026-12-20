-- Preserve technical bootstrap without inventing an editorial creator.
BEGIN;
CREATE OR REPLACE FUNCTION editorial.library_creator() RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 -- Technical bootstrap is not historical authorship. Only a verified acting identity is attributed.
 IF access.editorial_login() OR EXISTS(SELECT FROM governance.actors WHERE database_role=session_user AND enabled) THEN
  NEW.created_by:=editorial.library_actor();
 ELSE NEW.created_by:=NULL;
 END IF;
 RETURN NEW;
END $$;
COMMIT;
