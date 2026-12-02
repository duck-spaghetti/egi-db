\ir helpers.sql
\ir catalogue-fixture.sql
BEGIN;
CREATE TABLE public.egi_catalogue_race(original uuid,a uuid,b uuid);
INSERT INTO public.egi_catalogue_race SELECT pg_temp.catalogue_fixture('2026-10-01'),
 pg_temp.catalogue_fixture('2026-10-02'),pg_temp.catalogue_fixture('2026-10-03');
SELECT address_catalog.activate(original) FROM public.egi_catalogue_race;
GRANT SELECT ON public.egi_catalogue_race TO egi_catalog_writer;
COMMIT;
