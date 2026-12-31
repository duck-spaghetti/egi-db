CREATE OR REPLACE FUNCTION catalogue.isolate_visitor_restore() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    UPDATE catalogue.visitor_receipts SET code_hash=NULL WHERE code_hash IS NOT NULL;
    UPDATE sources.visitor_uploads SET state='quarantined'
        WHERE state NOT IN ('admitted','disposed','quarantined');
    -- The independent head does not contain intake switches or limits.
    -- An old copy is never authority for either. Opening already advances
    -- both public generations and invalidates every session.
    UPDATE catalogue.intake_settings SET enabled=false, changed_at=clock_timestamp(),
        actor_id=(SELECT actor_id FROM sources.restore_attempts WHERE nonce=NEW.nonce),
        reason='Intake suspended on recovery';
    UPDATE catalogue.visitor_settings SET revision=revision+1,
        settings='{"new_service":false,"general":false,"attachments":false,"reports_hour":1,
                   "uploads_hour":1,"max_files":1,"max_bytes":1,"total_bytes":1}';
    RETURN NULL;
END $$;
