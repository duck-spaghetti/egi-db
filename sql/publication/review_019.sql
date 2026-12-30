CREATE OR REPLACE FUNCTION catalogue.release_evidence(rid uuid)
RETURNS TABLE(source_id uuid,acquisition_id uuid)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT source_id,acquisition_id FROM catalogue.trace_release(rid,true)
$$;

CREATE OR REPLACE FUNCTION catalogue.release_origins(rid uuid) RETURNS TABLE(source_id uuid)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT DISTINCT source_id FROM catalogue.trace_release(rid,false)
$$;
