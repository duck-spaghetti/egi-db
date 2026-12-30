CREATE FUNCTION api.intake_setting(p_catalogue uuid,p_enabled boolean DEFAULT NULL,p_reason text DEFAULT NULL)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid;
BEGIN
    IF p_enabled IS NOT NULL THEN
        who:=catalogue.authorize(p_catalogue,'manage');
        INSERT INTO catalogue.intake_settings(catalogue_id,enabled,actor_id,reason)
            VALUES(p_catalogue,p_enabled,who,p_reason)
            ON CONFLICT(catalogue_id) DO UPDATE SET enabled=p_enabled,actor_id=who,reason=p_reason,
                changed_at=clock_timestamp();
        PERFORM catalogue.log(p_catalogue,who,'intake',p_reason,jsonb_build_object('enabled',p_enabled),false);
        PERFORM catalogue.invalidate(p_catalogue,false);
    ELSIF access.member('egi_app_editor') THEN
        PERFORM catalogue.authorize(p_catalogue,'read',false);
    ELSE
        PERFORM access.machine();
    END IF;
    RETURN EXISTS(SELECT FROM catalogue.intake_settings s JOIN catalogue.catalogues c USING(catalogue_id)
        WHERE s.catalogue_id=p_catalogue AND c.enabled AND s.enabled);
END $$;

CREATE FUNCTION catalogue.identity_group(cid uuid,lid uuid) RETURNS TABLE(subject_id uuid)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH RECURSIVE linked(id) AS (
        SELECT lid UNION
        SELECT CASE WHEN a.old_id=l.id THEN a.listing_id ELSE a.old_id END
        FROM linked l JOIN catalogue.identity_aliases a ON a.catalogue_id=cid
            AND l.id IN (a.old_id,a.listing_id)
    )
    SELECT id FROM linked
$$;

-- Evaluate these against current policy even for a historical snapshot.
CREATE FUNCTION catalogue.visible(cid uuid,lid uuid) RETURNS boolean
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT CASE WHEN NOT EXISTS(SELECT FROM access.visibility_policies WHERE catalogue_id=cid AND kind='listing')
        AND NOT EXISTS(SELECT FROM catalogue.moderation_withdrawals WHERE catalogue_id=cid AND reinstated_at IS NULL)
        THEN true ELSE NOT EXISTS(SELECT FROM catalogue.identity_group(cid,lid) x
            WHERE access.hidden(cid,'listing',x.subject_id) OR EXISTS(SELECT FROM catalogue.moderation_withdrawals w
            WHERE w.listing_id=x.subject_id AND w.reinstated_at IS NULL)) END
$$;
