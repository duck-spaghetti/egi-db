CREATE FUNCTION catalogue.check_selection(r catalogue.releases,who uuid) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE machine boolean:=NOT access.member('egi_app_editor'); a catalogue.adoptions; selected int:=0;
BEGIN
    PERFORM access.check_version(EXISTS(SELECT FROM catalogue.catalogues c
        WHERE c.catalogue_id=r.catalogue_id AND c.revision=r.revision AND c.policy_version=r.policy_version
            AND c.active_release IS NOT DISTINCT FROM r.previous)
        AND NOT EXISTS(SELECT FROM catalogue.adoptions WHERE catalogue_id=r.catalogue_id AND status='pending'));
    PERFORM access.check_input(EXISTS(SELECT FROM catalogue.release_inputs i
        JOIN catalogue.catalogues c ON i.catalogue_id=c.catalogue_id AND c.intake_id=i.preparation_id
        WHERE i.release_id=r.release_id),'missing_intake');
    IF machine THEN
        PERFORM access.authorize(access.member('egi_importer') AND r.restored_from IS NULL AND r.actor_id=who);
        FOR a IN SELECT x.* FROM catalogue.release_inputs i JOIN catalogue.adoptions x USING(adoption_id)
            WHERE i.release_id=r.release_id AND EXISTS(
                SELECT FROM catalogue.adoption_members m WHERE m.adoption_id=x.adoption_id)
        LOOP
            PERFORM access.authorize(a.actor_id=who AND NOT EXISTS(SELECT FROM catalogue.resolution_decisions
                WHERE adoption_id=a.adoption_id));
            PERFORM catalogue.input_access(a.preparation_id,who,true);
            PERFORM catalogue.check_machine(a,who,'activate');
            selected:=selected+1;
        END LOOP;
        PERFORM access.authorize(selected>0
            AND NOT EXISTS(SELECT FROM catalogue.reports q JOIN catalogue.entries e USING(report_id)
                WHERE q.catalogue_id=r.catalogue_id AND q.kind IN ('sync_gap','source_change','comparison')
                    AND e.state IN ('open','deferred'))
            AND NOT EXISTS(SELECT FROM catalogue.release_entries e JOIN catalogue.listings l USING(listing_id)
                WHERE e.release_id=r.release_id AND l.anchor IS NULL));
    END IF;
    -- The complete transitive service description points to immutable
    -- revisions. No head, schedule, label or imported member is reselected.
    PERFORM access.check_input(NOT EXISTS(
        SELECT FROM catalogue.release_entries e JOIN catalogue.listing_versions v USING(listing_version)
        LEFT JOIN catalogue.verifications x USING(verification_id)
        WHERE e.release_id=r.release_id AND (e.revision_id<>v.revision_id OR x.status IN ('disputed','withdrawn')
            OR x.listing_version<>v.listing_version)),'unverified_conflict');
    PERFORM access.check_input(NOT EXISTS(
        SELECT FROM catalogue.release_entries e JOIN catalogue.support s USING(listing_version)
            LEFT JOIN catalogue.release_inputs i ON i.release_id=e.release_id AND i.preparation_id=s.preparation_id
            LEFT JOIN catalogue.adoption_members m ON m.adoption_id=i.adoption_id AND m.item_id=s.item_id
                AND m.item_version=s.item_version
        WHERE e.release_id=r.release_id AND m.item_id IS NULL),'unsupported_listing');
    PERFORM access.check_input(NOT EXISTS(
        SELECT FROM catalogue.release_inputs i JOIN catalogue.catalogues c ON c.catalogue_id=i.catalogue_id
            AND c.intake_id=i.preparation_id JOIN catalogue.adoption_members m ON m.adoption_id=i.adoption_id
        WHERE i.release_id=r.release_id AND NOT catalogue.intake_ready(i.preparation_id,m.item_version)),
        'intake_review_required');
    PERFORM access.check_input(NOT EXISTS(
        SELECT FROM catalogue.release_entries e JOIN taxonomy.assignments x USING(revision_id)
        WHERE e.release_id=r.release_id AND NOT EXISTS(SELECT FROM catalogue.taxonomy_adoptions t
            WHERE t.configuration_id=r.configuration_id AND t.axis_id=x.axis_id AND t.release_id=x.release_id)),
        'assignment_review_required');
    PERFORM access.check_input(NOT EXISTS(
        SELECT FROM catalogue.release_entries e JOIN cards.service_at_location b USING(revision_id)
            LEFT JOIN catalogue.release_dependencies d ON d.release_id=e.release_id AND d.revision_id=b.location_revision
        WHERE e.release_id=r.release_id AND d.revision_id IS NULL),'missing_site');
END $$;

COMMENT ON FUNCTION catalogue.check_selection IS 'Validate frozen membership, current authority and exact typed dependencies at every release transition.';

CREATE OR REPLACE FUNCTION catalogue.assert_releasable(r catalogue.releases,who uuid) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM catalogue.check_selection(r,who);
    -- Freeze and review check admission. Activation repeats it under
    -- the registry fence in the same pass as visitor disclosure checks.
    IF EXISTS(SELECT FROM sources.registry s WHERE NOT EXISTS(
        SELECT FROM access.source_admissions d WHERE d.source_id=s.source_id AND d.approved)) THEN
        PERFORM access.authorize(NOT EXISTS(
            SELECT FROM catalogue.release_origins(r.release_id) origin WHERE NOT EXISTS(
                SELECT FROM access.source_admissions d WHERE d.source_id=origin.source_id AND d.approved)));
    END IF;
END $$;

CREATE OR REPLACE FUNCTION api.release_activate(p_catalogue uuid,p_release uuid,p_approval uuid,p_expected uuid,p_reason text)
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
    PERFORM catalogue.check_selection(r,who);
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
