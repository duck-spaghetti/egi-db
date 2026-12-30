CREATE FUNCTION api.evidence_suppress(p_source uuid,p_acquisition uuid,p_reason text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.need('source',p_source,'manage');
BEGIN
    PERFORM access.check_input(access.has_text(p_reason),'reason_required');
    PERFORM FROM sources.acquisitions WHERE acquisition_id=p_acquisition AND source_id=p_source FOR UPDATE;
    PERFORM access.authorize(FOUND);
    INSERT INTO sources.suppressions(acquisition_id,actor_id,reason)
        VALUES(p_acquisition,who,p_reason) ON CONFLICT DO NOTHING;
END $$;
