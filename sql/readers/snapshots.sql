CREATE FUNCTION api.catalogues(p_public boolean DEFAULT true) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(false);
BEGIN
    PERFORM access.authorize(p_public OR access.member('egi_app_editor'));
    RETURN QUERY SELECT jsonb_build_object('catalogue_id',c.catalogue_id,'slug',c.slug,'title',c.title,
        'release_id',c.active_release,'public_sequence',c.public_sequence,
        'intake',coalesce(s.enabled,false),'territories',coalesce((
            SELECT jsonb_agg(jsonb_build_object('territory_id',t.territory_id,'code',t.code,'name',b.name)
                ORDER BY t.code)
            FROM catalogue.territories x JOIN geo.territories t USING(territory_id)
            JOIN geo.territory_revisions b ON b.revision_id=x.revision_id
            WHERE x.configuration_id=CASE WHEN p_public THEN r.configuration_id ELSE c.configuration_id END),'[]'))
        FROM catalogue.catalogues c LEFT JOIN catalogue.releases r ON r.release_id=c.active_release
        LEFT JOIN catalogue.intake_settings s ON s.catalogue_id=c.catalogue_id
        WHERE c.enabled AND CASE WHEN p_public THEN c.active_release IS NOT NULL
            ELSE access.allowed(who,'catalogue',c.catalogue_id,'read') END ORDER BY c.slug;
END $$;

-- Snapshot tokens are consistency witnesses, not credentials. Every operation
-- rebuilds the authorized selection in its own transaction before using it.
CREATE FUNCTION api.catalogue_snapshot(p_catalogue uuid,p_mode text DEFAULT 'public',p_release uuid DEFAULT NULL,
    p_preparation uuid DEFAULT NULL,p_territory uuid DEFAULT NULL,p_language text DEFAULT NULL,
    p_instant timestamptz DEFAULT transaction_timestamp(),p_version uuid DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE c catalogue.catalogues; who uuid; selection uuid; config uuid; work bigint; prep bigint; result jsonb;
BEGIN
    IF current_setting('transaction_isolation') NOT IN ('repeatable read','serializable') THEN
        RAISE EXCEPTION USING ERRCODE='25001',MESSAGE='consistent_snapshot_required';
    END IF;
    PERFORM access.check_input(p_catalogue IS NOT NULL AND isfinite(p_instant)
        AND p_mode IN ('public','working','trial','preview','history')
        AND (p_mode='trial' OR p_version IS NULL) AND (p_mode<>'trial' OR p_preparation IS NOT NULL)
        AND (p_mode IN ('preview','history','public') OR p_release IS NULL)
        AND (p_mode NOT IN ('preview','history') OR p_release IS NOT NULL)
        AND (p_language IS NULL OR length(p_language) BETWEEN 1 AND 64),'invalid_selection');
    IF p_mode='public' AND p_preparation IS NULL THEN
        who:=access.actor(false,p_catalogue);
    ELSE
        PERFORM access.authorize(access.member('egi_app_editor'));
        who:=catalogue.authorize(p_catalogue,'read',false);
        IF p_mode='preview' THEN
            PERFORM access.authorize(access.allowed(who,'catalogue',p_catalogue,'approve')
                OR access.allowed(who,'catalogue',p_catalogue,'publish'));
        END IF;
    END IF;
    SELECT * INTO c FROM catalogue.catalogues WHERE catalogue_id=p_catalogue AND enabled;
    PERFORM access.authorize(FOUND);
    IF p_mode='public' THEN
        PERFORM access.authorize(c.active_release IS NOT NULL);
        PERFORM access.check_version(p_release IS NULL OR p_release=c.active_release);
        selection:=c.active_release;
    ELSIF p_mode IN ('preview','history') THEN
        selection:=p_release;
        IF p_mode='history' THEN
            PERFORM access.authorize(EXISTS(SELECT FROM catalogue.activations
                WHERE catalogue_id=p_catalogue AND release_id=selection));
        END IF;
    ELSE
        work:=c.revision;
    END IF;
    IF selection IS NOT NULL THEN
        SELECT configuration_id INTO config FROM catalogue.releases
            WHERE catalogue_id=p_catalogue AND release_id=selection;
        PERFORM access.authorize(FOUND);
    ELSE
        config:=c.configuration_id;
    END IF;
    IF p_territory IS NOT NULL THEN
        PERFORM access.authorize(EXISTS(SELECT FROM catalogue.territories
            WHERE configuration_id=config AND territory_id=p_territory));
    END IF;
    IF p_preparation IS NOT NULL THEN
        PERFORM catalogue.input_access(p_preparation,who,false);
        SELECT revision INTO prep FROM preparation.preparations WHERE preparation_id=p_preparation
            AND (intake_for IS NULL OR intake_for=p_catalogue);
        PERFORM access.authorize(FOUND);
        IF p_version IS NOT NULL THEN PERFORM preparation.check_pin(p_preparation,p_version); END IF;
        IF p_mode<>'trial' THEN prep:=NULL; END IF;
    END IF;
    result:=jsonb_build_object('catalogue_id',p_catalogue,'mode',p_mode,'release_id',selection,
        'configuration_id',config,'preparation_id',p_preparation,'version_id',p_version,
        'territory_id',p_territory,'language',p_language,'instant',p_instant,'revision',work,
        'audience',access.digest(to_jsonb(who)),'preparation_revision',prep,'public_sequence',c.public_sequence,'policy_version',c.policy_version);
    RETURN result||jsonb_build_object('token',access.digest(jsonb_build_array(result,who,pg_backend_pid(),
        transaction_timestamp(),pg_current_snapshot()::text)));
END $$;

CREATE FUNCTION catalogue.assert_snapshot(ctx jsonb,cache boolean DEFAULT false) RETURNS boolean
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE actual jsonb;
BEGIN
    actual:=api.catalogue_snapshot((ctx->>'catalogue_id')::uuid,ctx->>'mode',(ctx->>'release_id')::uuid,
        (ctx->>'preparation_id')::uuid,(ctx->>'territory_id')::uuid,ctx->>'language',
        (ctx->>'instant')::timestamptz,(ctx->>'version_id')::uuid);
    IF cache THEN RETURN actual-'token'=ctx-'token'; END IF;
    PERFORM access.check_version(actual=ctx);
    RETURN true;
END $$;

CREATE FUNCTION api.catalogue_check(p_snapshot jsonb) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
    SELECT catalogue.assert_snapshot(p_snapshot,true)
$$;

CREATE FUNCTION catalogue.trial_allowed(cid uuid,item uuid,channel text DEFAULT NULL,val text DEFAULT NULL,
    label text DEFAULT NULL) RETURNS boolean LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT NOT EXISTS(
        SELECT FROM catalogue.support s JOIN catalogue.listing_versions v USING(listing_version)
        JOIN catalogue.listings l USING(listing_id) WHERE s.item_id=item AND l.catalogue_id=cid AND
        CASE WHEN channel IS NULL THEN NOT catalogue.visible(cid,l.listing_id)
            ELSE NOT catalogue.contact_visible(cid,l.listing_id,channel,val,label) END)
$$;
