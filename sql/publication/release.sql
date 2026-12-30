CREATE FUNCTION api.release_freeze(p_catalogue uuid,p_request uuid,p_revision bigint,p_expected uuid,
    p_reason text,p_restore uuid DEFAULT NULL) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'publish'); c catalogue.catalogues; r catalogue.releases;
    digest text:=access.digest(jsonb_build_array(p_revision,p_expected,p_reason,p_restore)); config uuid;
BEGIN
    SELECT * INTO r FROM catalogue.releases
        WHERE catalogue_id=p_catalogue AND actor_id=who AND request_key=p_request;
    IF FOUND THEN
        PERFORM access.check_version(r.request_digest=digest);
        RETURN r.release_id;
    END IF;
    SELECT * INTO STRICT c FROM catalogue.catalogues WHERE catalogue_id=p_catalogue;
    PERFORM access.check_version(c.revision=p_revision AND c.active_release IS NOT DISTINCT FROM p_expected);
    config:=c.configuration_id;
    IF p_restore IS NOT NULL THEN
        PERFORM access.authorize(access.member('egi_app_editor'));
        SELECT x.configuration_id INTO config FROM catalogue.releases x JOIN catalogue.activations a USING(release_id)
            WHERE x.catalogue_id=p_catalogue AND x.release_id=p_restore;
        PERFORM access.authorize(FOUND);
    END IF;
    INSERT INTO catalogue.releases(catalogue_id,configuration_id,revision,policy_version,previous,restored_from,
        actor_id,request_key,request_digest,reason)
        VALUES(p_catalogue,config,p_revision,c.policy_version,p_expected,p_restore,who,p_request,digest,p_reason)
        RETURNING * INTO r;
    IF p_restore IS NULL THEN
        PERFORM catalogue.pin_work(r);
    ELSE
        PERFORM catalogue.copy_release(r);
    END IF;
    PERFORM catalogue.assert_releasable(r,who);
    PERFORM catalogue.log(p_catalogue,who,'freeze',p_reason,
        jsonb_build_object('release_id',r.release_id,'restored_from',p_restore),false);
    RETURN r.release_id;
END $$;

CREATE FUNCTION api.release_review(p_catalogue uuid,p_release uuid,p_approved boolean,p_reason text,
    p_expected uuid DEFAULT NULL) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'approve'); r catalogue.releases; id uuid; earlier uuid;
BEGIN
    SELECT * INTO r FROM catalogue.releases WHERE release_id=p_release AND catalogue_id=p_catalogue;
    PERFORM access.authorize(FOUND);
    SELECT approval_id INTO earlier FROM catalogue.release_approvals WHERE release_id=p_release
        ORDER BY sequence DESC LIMIT 1;
    PERFORM access.check_version(earlier IS NOT DISTINCT FROM p_expected
        AND NOT EXISTS(SELECT FROM catalogue.activations WHERE release_id=p_release));
    IF p_approved OR NOT access.member('egi_app_editor') THEN PERFORM catalogue.assert_releasable(r,who); END IF;
    INSERT INTO catalogue.release_approvals(release_id,actor_id,approved,reason)
        VALUES(p_release,who,p_approved,p_reason) RETURNING approval_id INTO id;
    PERFORM catalogue.log(p_catalogue,who,'review',p_reason,
        jsonb_build_object('release_id',p_release,'approval_id',id,'approved',p_approved),false);
    RETURN id;
END $$;

CREATE FUNCTION api.release_activate(p_catalogue uuid,p_release uuid,p_approval uuid,p_expected uuid,p_reason text)
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'publish'); r catalogue.releases;
    approval catalogue.release_approvals; generation bigint;
BEGIN
    SELECT * INTO r FROM catalogue.releases WHERE catalogue_id=p_catalogue AND release_id=p_release;
    PERFORM access.authorize(FOUND);
    PERFORM access.check_version(r.previous IS NOT DISTINCT FROM p_expected AND NOT EXISTS(
        SELECT FROM catalogue.activations WHERE release_id=p_release));
    SELECT * INTO approval FROM catalogue.release_approvals WHERE release_id=p_release
        ORDER BY sequence DESC LIMIT 1;
    PERFORM access.check_version(FOUND AND approval.approval_id=p_approval AND approval.approved);
    PERFORM FROM access.grants g JOIN access.actors a USING(actor_id)
        WHERE g.kind='catalogue' AND g.resource_id=p_catalogue AND g.actor_id=approval.actor_id
            AND g.capability='approve' AND a.enabled FOR SHARE OF g,a;
    PERFORM access.authorize(FOUND);
    PERFORM catalogue.assert_releasable(r,who);
    UPDATE catalogue.catalogues SET active_release=p_release WHERE catalogue_id=p_catalogue;
    DELETE FROM catalogue.active_targets WHERE catalogue_id=p_catalogue;
    INSERT INTO catalogue.active_targets SELECT p_catalogue,listing_id,listing_version
        FROM catalogue.release_entries WHERE release_id=p_release;
    PERFORM catalogue.invalidate(p_catalogue,false);
    SELECT public_sequence INTO generation FROM catalogue.catalogues WHERE catalogue_id=p_catalogue;
    INSERT INTO catalogue.activations(catalogue_id,release_id,approval_id,actor_id,reason,public_sequence)
        VALUES(p_catalogue,p_release,p_approval,who,p_reason,generation);
    PERFORM catalogue.log(p_catalogue,who,'activate',p_reason,jsonb_build_object('release_id',p_release,
        'public_sequence',generation,'previous',p_expected),false);
    RETURN generation;
END $$;
