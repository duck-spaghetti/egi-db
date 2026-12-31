-- Persistent fixture only in the isolated cluster owned by its shell runner.
\set keep_m1_transaction 1
\ir 46-edition-receipts.sql
CREATE TABLE public.m1_race AS SELECT :'ws'::uuid AS wid,gen_random_uuid() AS request, :'manifest'::jsonb AS manifest,
 ARRAY[convert_to(:'csv','UTF8'),convert_to(:'js','UTF8')] AS bodies,:'ix'::jsonb AS indexes;
GRANT SELECT ON public.m1_race TO egi_m1_editor;
COMMIT;
