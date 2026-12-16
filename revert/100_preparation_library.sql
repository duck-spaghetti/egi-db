-- Revert egi_database:100_preparation_library
BEGIN;
DO $$ BEGIN
 IF EXISTS(SELECT FROM editorial.preparation_library) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='preparation_library_not_empty'; END IF;
END $$;
DROP FUNCTION editorial.resolve_preparation_item(uuid,uuid,uuid,text);
DROP FUNCTION editorial.read_preparation_archive(uuid);
DROP FUNCTION editorial.read_preparation_item(uuid,uuid,uuid);
DROP FUNCTION editorial.list_preparation_items(uuid,integer,integer);
DROP FUNCTION editorial.list_preparations(integer,integer);
DROP FUNCTION editorial.preparation_descriptor(uuid);
DROP FUNCTION editorial.activate_preparation_run(uuid,text,text,bigint,uuid);
DROP FUNCTION editorial.register_preparation_member(uuid,uuid,text,bigint,uuid);
DROP FUNCTION editorial.set_preparation_grants(uuid,uuid,text[],bigint,uuid);
DROP FUNCTION editorial.register_preparation(uuid,text,text,text,text,text,jsonb,uuid);
DROP FUNCTION editorial.library_receipt(uuid,text,jsonb,uuid,jsonb);
DROP FUNCTION editorial.library_replay(uuid,text,jsonb,uuid);
DROP FUNCTION editorial.library_authorize(uuid,text,boolean);
DROP FUNCTION editorial.library_actor();
DROP TABLE editorial.preparation_library_requests;
DROP TABLE editorial.preparation_members;
DROP TABLE editorial.preparation_library_grants;
DROP TRIGGER preparation_library_identity ON editorial.preparation_library;
DROP FUNCTION editorial.library_identity_guard();
DROP TABLE editorial.preparation_library;
COMMIT;
