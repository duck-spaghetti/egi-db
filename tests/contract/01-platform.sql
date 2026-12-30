BEGIN;
\ir helpers.sql
CREATE ROLE fixture_platform LOGIN IN ROLE egi_map_reader;
SET LOCAL SESSION AUTHORIZATION fixture_platform;
SELECT pg_temp.expect_error('CREATE TEMP TABLE no_shadow(x int)','42501');
SELECT pg_temp.expect_error('CREATE TABLE public.no_shadow(x int)','42501');
SELECT pg_temp.expect_error('SELECT access.guard_revert()','42501');
SELECT pg_temp.expect_error('SET ROLE egi_core_owner','42501');
RESET SESSION AUTHORIZATION;
ROLLBACK;
