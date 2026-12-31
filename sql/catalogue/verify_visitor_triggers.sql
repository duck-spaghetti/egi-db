-- Check the empty installation too. tgtype combines ROW (1), BEFORE (2)
-- and the event (INSERT 4 or UPDATE 16). AFTER has no timing bit.
DO $$
DECLARE required record;
BEGIN
    FOR required IN SELECT * FROM (VALUES
        ('visitor_origin','catalogue.catalogues','catalogue.new_visitor_origin()',5,NULL),
        ('visitor_limits','catalogue.reports','catalogue.check_visitor_report()',7,NULL),
        ('visitor_closure','catalogue.entries','catalogue.visitor_closed()',17,'state'),
        ('visitor_release','catalogue.activations','catalogue.check_visitor_release()',7,NULL),
        ('reserved_origin','sources.intents','sources.check_visitor_origin()',7,NULL),
        ('reserved_key','sources.storage_locations','sources.check_visitor_key()',7,NULL),
        ('isolate_visitors','access.restore_gate','catalogue.isolate_visitor_restore()',17,'opened_at')
    ) AS expected(trigger_name,relation,handler,event_type,updated_column)
    LOOP
        IF NOT EXISTS(
            SELECT FROM pg_trigger t
            WHERE t.tgrelid=required.relation::regclass AND t.tgname=required.trigger_name
              AND t.tgfoid=required.handler::regprocedure AND t.tgtype=required.event_type
              AND t.tgenabled='O' AND NOT t.tgisinternal AND t.tgnargs=0
              AND t.tgattr::text=coalesce((SELECT a.attnum::text FROM pg_attribute a
                  WHERE a.attrelid=t.tgrelid AND a.attname=required.updated_column AND NOT a.attisdropped),'')
              AND CASE WHEN required.trigger_name='isolate_visitors' THEN
                  pg_get_triggerdef(t.oid) LIKE '% WHEN (((new.opened_at IS NOT NULL) AND (old.opened_at IS NULL))) EXECUTE FUNCTION %'
                  ELSE t.tgqual IS NULL END
        ) THEN
            RAISE EXCEPTION 'Invalid visitor trigger % on %',required.trigger_name,required.relation;
        END IF;
    END LOOP;
END $$;
