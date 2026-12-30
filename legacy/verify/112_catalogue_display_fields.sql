BEGIN;
DO $$ BEGIN IF to_regprocedure('editorial.catalogue_display_fields(jsonb)') IS NULL OR has_function_privilege('egi_writer','editorial.catalogue_display_fields(jsonb)','EXECUTE') OR NOT EXISTS(SELECT FROM pg_proc WHERE oid='editorial.catalogue_summary(jsonb,jsonb)'::regprocedure AND prosecdef AND provolatile='s') THEN RAISE EXCEPTION 'unsafe catalogue display fields'; END IF; END $$;
ROLLBACK;
