-- Run once on the pre-085 local Community pilot after schema deployment.
-- Caller owns the transaction. Preserve every old revision and decision.
DO $$
DECLARE item record; body jsonb; rev uuid; repaired integer := 0;
BEGIN
 FOR item IN
   SELECT c.service_id,h.* FROM editorial.catalogue_cards c
   JOIN editorial.catalogue_heads h USING(source_key)
   JOIN data.service_revisions s USING(revision_id)
   WHERE c.collection IN ('working','pending') AND s.delivery_mode='in_person'
   AND NOT coalesce((c.summary#>'{contract,service,modes}') ?|
       ARRAY['telephone','online','in_person','itinerant'],false)
   ORDER BY c.source_key FOR UPDATE OF c
 LOOP
   body := editorial.revision_body(item.revision_id);
   rev := governance.save_revision('service',item.service_id,item.revision_id,NULL,
     body || '{"delivery_mode":"unknown"}'::jsonb,'Modalità di erogazione non documentata');
   IF (editorial.revision_body(rev) - 'delivery_mode') IS DISTINCT FROM (body - 'delivery_mode')
   THEN RAISE EXCEPTION 'Unexpected changes to %',item.source_key; END IF;
   PERFORM editorial.catalogue_record(item.source_key,item.version,rev,item.draft,
     gen_random_uuid(),'085_unknown_delivery_mode','{}'::jsonb);
   repaired := repaired + 1;
 END LOOP;
 RAISE NOTICE 'Corrected % unpublished service heads',repaired;
END $$;
