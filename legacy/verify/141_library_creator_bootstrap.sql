BEGIN;
SELECT 1 / (position('database_role=session_user' in pg_get_functiondef('editorial.library_creator()'::regprocedure))>0)::int;
ROLLBACK;
