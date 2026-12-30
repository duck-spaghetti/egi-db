CREATE OR REPLACE FUNCTION catalogue.isolate_visitor_restore() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    UPDATE catalogue.visitor_receipts SET code_hash=NULL WHERE code_hash IS NOT NULL;
    UPDATE sources.visitor_uploads SET state='quarantined'
        WHERE state NOT IN ('admitted','disposed','quarantined');
    RETURN NULL;
END $$;
