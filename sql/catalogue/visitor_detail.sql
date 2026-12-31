CREATE OR REPLACE FUNCTION api.report_detail(p_scope uuid,p_report uuid,p_contact boolean DEFAULT false) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE r catalogue.reports:=catalogue.report_access(p_scope,p_report,false); contact jsonb;
    pid uuid; restricted boolean:=false;
BEGIN
    IF p_contact THEN
        PERFORM access.need(CASE WHEN r.catalogue_id IS NULL THEN 'preparation' ELSE 'catalogue' END,
            p_scope,'evidence',false);
        SELECT details INTO contact FROM catalogue.submissions WHERE report_id=p_report AND expires_at>clock_timestamp();
    END IF;
    -- Keep catalogue review available after losing access to an input.
    -- Keep the event visible and withhold the private item and its version.
    IF r.catalogue_id IS NOT NULL AND r.kind IN ('source_change','comparison','sync_gap') THEN
        IF r.kind='sync_gap' THEN
            SELECT preparation_id INTO pid FROM preparation.sync_versions WHERE sync_version=r.sync_version;
        ELSE
            SELECT preparation_id INTO pid FROM preparation.items WHERE item_id=r.item_id;
        END IF;
        restricted:=NOT (preparation.live(pid) AND access.allowed(access.actor(false,p_scope),'preparation',pid,'read'));
    END IF;
    RETURN (to_jsonb(r)-'request_key'-'request_digest'-'point'-
        CASE WHEN restricted THEN ARRAY['item_id','item_version','sync_version'] ELSE '{}'::text[] END)||jsonb_build_object(
        'visitor_parent',(SELECT report_id FROM catalogue.visitor_receipts WHERE linked_report=p_report),
        'visitor_child',(SELECT linked_report FROM catalogue.visitor_receipts WHERE report_id=p_report),
        'listing_changed',CASE WHEN r.kind='listing' THEN NOT EXISTS(
            SELECT FROM catalogue.active_targets t JOIN catalogue.listings l USING(catalogue_id,listing_id)
            WHERE t.catalogue_id=r.catalogue_id AND t.listing_id=r.listing_id
              AND t.listing_version=r.listing_version AND l.head=r.listing_version AND l.state='current'
              AND (r.binding_id IS NULL OR EXISTS(
                  SELECT FROM catalogue.listing_versions lv
                    JOIN cards.service_at_location b USING(revision_id)
                    JOIN cards.entity_revisions e ON e.revision_id=b.location_revision
                  WHERE lv.listing_version=r.listing_version AND b.binding_id=r.binding_id
                    AND NOT access.hidden(t.catalogue_id,'location',e.entity_id)))
              AND catalogue.visible(t.catalogue_id,t.listing_id)) END,
        'contact',contact,'longitude',public.ST_X(r.point),'latitude',public.ST_Y(r.point),
        'entries',(SELECT jsonb_agg(CASE WHEN restricted AND r.kind='source_change'
            THEN jsonb_set(to_jsonb(x),'{body}',x.body-'pin'-'previous') ELSE to_jsonb(x) END ORDER BY ordinal)
            FROM catalogue.entries x WHERE report_id=p_report),
        'routes',(SELECT jsonb_agg(to_jsonb(x) ORDER BY assignment_id)
            FROM catalogue.assignments x WHERE report_id=p_report),
        'history',coalesce((SELECT jsonb_agg(to_jsonb(x) ORDER BY revision)
            FROM catalogue.decisions x WHERE report_id=p_report),'[]'));
END $$;
