-- Deploy egi_catalogue:011_publication
-- requires: 010_moderation
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

-- The release itself never changes. Approval and activation are separate
-- facts. Restoring earlier content creates a distinct new candidate.
CREATE TABLE catalogue.releases (
    release_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    catalogue_id uuid NOT NULL REFERENCES catalogue.catalogues,
    configuration_id uuid NOT NULL,
    previous uuid,
    restored_from uuid,
    revision bigint NOT NULL,
    policy_version bigint NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    request_key uuid NOT NULL,
    request_digest text NOT NULL,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (catalogue_id,release_id),
    UNIQUE (catalogue_id,actor_id,request_key),
    FOREIGN KEY (catalogue_id,configuration_id) REFERENCES catalogue.configurations(catalogue_id,configuration_id),
    FOREIGN KEY (catalogue_id,previous) REFERENCES catalogue.releases(catalogue_id,release_id),
    FOREIGN KEY (catalogue_id,restored_from) REFERENCES catalogue.releases(catalogue_id,release_id)
);
ALTER TABLE catalogue.catalogues ADD CONSTRAINT active_selection FOREIGN KEY(catalogue_id,active_release)
    REFERENCES catalogue.releases(catalogue_id,release_id);

CREATE TABLE catalogue.release_inputs (
    release_id uuid NOT NULL,
    catalogue_id uuid NOT NULL,
    preparation_id uuid NOT NULL,
    adoption_id uuid NOT NULL,
    PRIMARY KEY (release_id,preparation_id),
    FOREIGN KEY (catalogue_id,release_id) REFERENCES catalogue.releases(catalogue_id,release_id),
    FOREIGN KEY (catalogue_id,preparation_id,adoption_id)
        REFERENCES catalogue.adoptions(catalogue_id,preparation_id,adoption_id)
);
CREATE INDEX release_adoption ON catalogue.release_inputs(adoption_id);
CREATE TABLE catalogue.release_entries (
    release_id uuid NOT NULL,
    catalogue_id uuid NOT NULL,
    listing_id uuid NOT NULL,
    listing_version uuid NOT NULL,
    revision_id uuid NOT NULL REFERENCES cards.service_revisions,
    verification_id uuid REFERENCES catalogue.verifications,
    sort_name text COLLATE "C" NOT NULL,
    PRIMARY KEY (release_id,listing_id),
    UNIQUE (release_id,listing_version),
    FOREIGN KEY (catalogue_id,release_id) REFERENCES catalogue.releases(catalogue_id,release_id),
    FOREIGN KEY (catalogue_id,listing_id) REFERENCES catalogue.listings(catalogue_id,listing_id),
    FOREIGN KEY (listing_id,listing_version) REFERENCES catalogue.listing_versions(listing_id,listing_version)
);
CREATE INDEX release_page ON catalogue.release_entries(release_id,sort_name,listing_id);
CREATE INDEX release_support ON catalogue.release_entries(listing_version,release_id);
CREATE INDEX release_service ON catalogue.release_entries(revision_id,release_id);
CREATE INDEX release_names ON catalogue.release_entries USING gin(sort_name public.gin_trgm_ops) WITH (fastupdate=off);
CREATE TABLE catalogue.release_dependencies (
    release_id uuid NOT NULL REFERENCES catalogue.releases,
    revision_id uuid NOT NULL REFERENCES cards.entity_revisions,
    standalone boolean NOT NULL,
    PRIMARY KEY (release_id,revision_id)
);
CREATE TABLE catalogue.release_aliases (
    release_id uuid NOT NULL,
    old_id uuid NOT NULL REFERENCES catalogue.listings,
    listing_id uuid NOT NULL,
    PRIMARY KEY(release_id,old_id),
    FOREIGN KEY(release_id,listing_id) REFERENCES catalogue.release_entries(release_id,listing_id),
    CHECK(old_id<>listing_id)
);
CREATE TABLE catalogue.release_translations (
    release_id uuid NOT NULL,
    catalogue_id uuid NOT NULL,
    content_id uuid NOT NULL,
    language text NOT NULL,
    publication_id uuid NOT NULL,
    PRIMARY KEY(release_id,content_id,language),
    FOREIGN KEY(catalogue_id,release_id) REFERENCES catalogue.releases(catalogue_id,release_id),
    FOREIGN KEY(catalogue_id,content_id,language,publication_id)
        REFERENCES i18n.translation_publications(catalogue_id,content_id,language,publication_id)
);
CREATE TABLE catalogue.release_positions (
    release_id uuid NOT NULL,
    listing_id uuid NOT NULL,
    binding_id uuid NOT NULL,
    binding_version uuid NOT NULL,
    address_id uuid NOT NULL,
    review_id uuid NOT NULL REFERENCES geo.reviews,
    PRIMARY KEY(release_id,listing_id,binding_id,address_id),
    FOREIGN KEY(release_id,listing_id) REFERENCES catalogue.release_entries(release_id,listing_id)
);
CREATE TABLE catalogue.release_coverage (
    release_id uuid NOT NULL,
    listing_id uuid NOT NULL,
    territory_id uuid NOT NULL REFERENCES geo.territories,
    membership_id uuid NOT NULL REFERENCES geo.service_coverage,
    PRIMARY KEY(release_id,listing_id,territory_id),
    FOREIGN KEY(release_id,listing_id) REFERENCES catalogue.release_entries(release_id,listing_id)
);
CREATE TABLE catalogue.release_approvals (
    approval_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    release_id uuid NOT NULL REFERENCES catalogue.releases,
    actor_id uuid NOT NULL REFERENCES access.actors,
    approved boolean NOT NULL,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    sequence bigint GENERATED ALWAYS AS IDENTITY UNIQUE
);
CREATE INDEX release_review ON catalogue.release_approvals(release_id,sequence DESC);
CREATE TABLE catalogue.activations (
    activation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    catalogue_id uuid NOT NULL,
    release_id uuid UNIQUE NOT NULL,
    approval_id uuid NOT NULL REFERENCES catalogue.release_approvals,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    public_sequence bigint NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (catalogue_id,public_sequence),
    FOREIGN KEY (catalogue_id,release_id) REFERENCES catalogue.releases(catalogue_id,release_id)
);
CREATE TABLE catalogue.public_changes (
    change_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    catalogue_id uuid NOT NULL REFERENCES catalogue.catalogues,
    public_sequence bigint NOT NULL,
    policy_version bigint NOT NULL,
    active_release uuid REFERENCES catalogue.releases,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (catalogue_id,public_sequence)
);
CREATE FUNCTION catalogue.track_public_change() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    INSERT INTO catalogue.public_changes(catalogue_id,public_sequence,policy_version,active_release)
        VALUES(NEW.catalogue_id,NEW.public_sequence,NEW.policy_version,NEW.active_release);
    RETURN NULL;
END $$;
CREATE TRIGGER public_change AFTER UPDATE OF public_sequence ON catalogue.catalogues
    FOR EACH ROW WHEN(NEW.public_sequence<>OLD.public_sequence) EXECUTE FUNCTION catalogue.track_public_change();

CREATE FUNCTION catalogue.translation_changed() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF EXISTS(SELECT FROM catalogue.catalogues WHERE catalogue_id=NEW.catalogue_id) THEN
        PERFORM catalogue.log(NEW.catalogue_id,(SELECT actor_id FROM i18n.translation_publications
            WHERE publication_id=NEW.publication_id),'translation','New translation selected',
            jsonb_build_object('publication_id',NEW.publication_id));
    END IF;
    RETURN NULL;
END $$;
CREATE TRIGGER preview_translation AFTER INSERT OR UPDATE ON i18n.translation_heads
    FOR EACH ROW EXECUTE FUNCTION catalogue.translation_changed();

CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.releases
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.release_inputs
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.release_entries
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.release_dependencies
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.release_aliases
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.release_translations
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.release_positions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.release_coverage
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.release_approvals
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.activations
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.public_changes
    FOR EACH ROW EXECUTE FUNCTION access.immutable();

CREATE FUNCTION catalogue.pin_work(r catalogue.releases) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    INSERT INTO catalogue.release_inputs
        SELECT r.release_id,r.catalogue_id,a.preparation_id,a.adoption_id FROM catalogue.adoptions a
        WHERE a.catalogue_id=r.catalogue_id AND a.status='applied' AND NOT a.detached;
    INSERT INTO catalogue.release_entries
        SELECT r.release_id,r.catalogue_id,l.listing_id,l.head,v.revision_id,x.verification_id,
            left(lower(btrim(e.name)),400)
        FROM catalogue.listings l JOIN catalogue.listing_versions v ON v.listing_version=l.head
        JOIN cards.entity_revisions e ON e.revision_id=v.revision_id
        LEFT JOIN LATERAL (SELECT verification_id FROM catalogue.verifications WHERE listing_version=l.head
            ORDER BY sequence DESC LIMIT 1) x ON true
        WHERE l.catalogue_id=r.catalogue_id AND l.state='current';
    INSERT INTO catalogue.release_dependencies
        SELECT r.release_id,d.revision_id,bool_or(d.listing_id IS NULL) FROM catalogue.shared_entities d
        WHERE d.catalogue_id=r.catalogue_id GROUP BY d.revision_id;
    INSERT INTO catalogue.release_translations
        SELECT DISTINCT r.release_id,r.catalogue_id,h.content_id,h.language,h.publication_id
        FROM catalogue.release_dependencies d JOIN i18n.revision_content_links x USING(revision_id)
        JOIN i18n.translation_heads h ON h.content_id=x.content_id AND h.catalogue_id=r.catalogue_id
        WHERE d.release_id=r.release_id;
    -- Resolve chains only against the working identities at freeze time.
    WITH RECURSIVE replacements(old_id,listing_id) AS (
        SELECT a.old_id,a.listing_id FROM catalogue.identity_aliases a JOIN catalogue.release_entries e
            USING(listing_id) WHERE e.release_id=r.release_id AND a.catalogue_id=r.catalogue_id
        UNION
        SELECT a.old_id,x.listing_id FROM replacements x
            JOIN catalogue.identity_aliases a ON a.listing_id=x.old_id AND a.catalogue_id=r.catalogue_id
    )
    INSERT INTO catalogue.release_aliases SELECT r.release_id,old_id,listing_id FROM replacements;
    INSERT INTO catalogue.release_coverage
        SELECT DISTINCT ON (e.listing_id,x.territory_id) r.release_id,e.listing_id,x.territory_id,x.membership_id
        FROM catalogue.release_entries e JOIN geo.service_coverage x USING(listing_version)
        JOIN catalogue.territories t ON t.territory_id=x.territory_id AND t.revision_id=x.revision_id
        WHERE e.release_id=r.release_id AND t.configuration_id=r.configuration_id
        ORDER BY e.listing_id,x.territory_id,x.sequence DESC;
    -- Catalogue-specific assessments take precedence over input reviews.
    -- A location-level review can travel only with that selected revision.
    WITH reviewed AS MATERIALIZED (
        SELECT j.*,v.review_id,v.approved,v.sequence FROM geo.position_jobs j
            JOIN geo.observations o USING(job_id) JOIN geo.reviews v USING(observation_id)
    ), positions AS (
        SELECT e.listing_id,b.binding_id,b.binding_version,j.address_id,j.review_id,j.approved,
            j.domain='catalogue' AS local,j.sequence FROM catalogue.release_entries e
        JOIN cards.service_at_location b USING(revision_id) JOIN reviewed j USING(location_revision)
        WHERE e.release_id=r.release_id AND (
            (j.domain='catalogue' AND j.resource_id=r.catalogue_id AND j.target_id=e.listing_id
                AND j.binding_version=b.binding_version)
            OR (j.domain='preparation' AND EXISTS(
                SELECT FROM catalogue.release_inputs i JOIN catalogue.adoption_members m USING(adoption_id)
                WHERE i.release_id=r.release_id AND i.preparation_id=j.resource_id
                AND m.item_id=j.target_id AND m.item_version=j.target_version)
                AND (j.binding_version IS NULL OR j.binding_version=b.binding_version)))
    ), latest AS (
        SELECT DISTINCT ON(listing_id,binding_id,address_id) * FROM positions
            ORDER BY listing_id,binding_id,address_id,local DESC,sequence DESC
    )
    INSERT INTO catalogue.release_positions
        SELECT r.release_id,listing_id,binding_id,binding_version,address_id,review_id FROM latest WHERE approved;
END $$;

CREATE FUNCTION catalogue.copy_release(r catalogue.releases) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    INSERT INTO catalogue.release_inputs
        SELECT r.release_id,catalogue_id,preparation_id,adoption_id
        FROM catalogue.release_inputs WHERE release_id=r.restored_from;
    INSERT INTO catalogue.release_entries
        SELECT r.release_id,catalogue_id,listing_id,listing_version,revision_id,verification_id,sort_name
        FROM catalogue.release_entries WHERE release_id=r.restored_from;
    INSERT INTO catalogue.release_dependencies
        SELECT r.release_id,revision_id,standalone
        FROM catalogue.release_dependencies WHERE release_id=r.restored_from;
    INSERT INTO catalogue.release_aliases
        SELECT r.release_id,old_id,listing_id
        FROM catalogue.release_aliases WHERE release_id=r.restored_from;
    INSERT INTO catalogue.release_translations
        SELECT r.release_id,catalogue_id,content_id,language,publication_id
        FROM catalogue.release_translations WHERE release_id=r.restored_from;
    INSERT INTO catalogue.release_positions
        SELECT r.release_id,listing_id,binding_id,binding_version,address_id,review_id
        FROM catalogue.release_positions WHERE release_id=r.restored_from;
    INSERT INTO catalogue.release_coverage
        SELECT r.release_id,listing_id,territory_id,membership_id
        FROM catalogue.release_coverage WHERE release_id=r.restored_from;
END $$;

-- Collect the exact source identities behind the frozen selection. A
-- preparation can have no registered source of its own yet still cite
-- assertions or a selected interpretation. Follow carried decisions back
-- through the immutable version chain, never through an item's latest head.
CREATE FUNCTION catalogue.release_origins(rid uuid) RETURNS TABLE(source_id uuid)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH RECURSIVE selected AS (
        SELECT revision_id FROM catalogue.release_dependencies WHERE release_id=rid
        UNION
        SELECT v.revision_id FROM catalogue.release_entries e JOIN catalogue.support s USING(listing_version)
            JOIN preparation.item_versions v USING(item_version) WHERE e.release_id=rid
    ), decisions AS (
        SELECT d.decision_id,d.revision_id,d.basis FROM cards.value_decisions d
            JOIN selected USING(revision_id) WHERE d.present
        UNION
        SELECT parent.decision_id,parent.revision_id,parent.basis FROM decisions d
            JOIN cards.value_decisions parent ON parent.decision_id=d.basis
    ), versions AS (
        SELECT v.item_id,v.item_version FROM preparation.item_versions v JOIN (
            SELECT revision_id FROM selected UNION SELECT revision_id FROM decisions
        ) relevant USING(revision_id)
    )
    SELECT i.source_id FROM versions v JOIN preparation.items i USING(item_id) WHERE i.source_id IS NOT NULL
    UNION
    SELECT a.source_id FROM decisions d JOIN cards.value_evidence e USING(decision_id)
        JOIN preparation.assertions f USING(assertion_id) JOIN preparation.locators l USING(locator_id)
        JOIN sources.acquisitions a USING(acquisition_id) WHERE e.relationship='supports'
    UNION
    SELECT a.source_id FROM versions v JOIN preparation.proposals p ON p.selected_version=v.item_version
        JOIN preparation.interpretations i USING(interpretation_id)
        JOIN preparation.normalized_subjects n USING(subject_id)
        JOIN preparation.acquisition_records x USING(record_version)
        JOIN sources.acquisitions a USING(acquisition_id)
$$;
COMMENT ON FUNCTION catalogue.release_origins IS 'Registered sources supporting the frozen entities, item versions, observed fields and selected interpretations.';

CREATE FUNCTION catalogue.assert_releasable(r catalogue.releases,who uuid) RETURNS void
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
    -- A source may be registered for private work before it is admitted.
    -- When every registered source is admitted the FKs already prove this
    -- condition, so large clean imports need no recursive evidence walk.
    IF EXISTS(SELECT FROM sources.registry s WHERE NOT EXISTS(
        SELECT FROM access.source_admissions d WHERE d.source_id=s.source_id AND d.approved)) THEN
        PERFORM access.authorize(NOT EXISTS(
            SELECT FROM catalogue.release_origins(r.release_id) origin WHERE NOT EXISTS(
                SELECT FROM access.source_admissions d WHERE d.source_id=origin.source_id AND d.approved)));
    END IF;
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

CREATE FUNCTION api.release_history(p_catalogue uuid,p_limit int DEFAULT 50,p_offset int DEFAULT 0)
RETURNS SETOF jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM catalogue.authorize(p_catalogue,'read',false);
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0,'invalid_page');
    RETURN QUERY SELECT (to_jsonb(r)-'request_key'-'request_digest')||jsonb_build_object('approval',to_jsonb(x),
        'activation',to_jsonb(a),'listings',(SELECT count(*) FROM catalogue.release_entries e
            WHERE e.release_id=r.release_id))
        FROM catalogue.releases r LEFT JOIN catalogue.activations a USING(release_id)
        LEFT JOIN LATERAL (SELECT * FROM catalogue.release_approvals WHERE release_id=r.release_id
            ORDER BY sequence DESC LIMIT 1) x ON true
        WHERE r.catalogue_id=p_catalogue ORDER BY r.created_at DESC,r.release_id LIMIT p_limit OFFSET p_offset;
END $$;

CREATE FUNCTION api.release_compare(p_catalogue uuid,p_left uuid,p_right uuid,p_limit int DEFAULT 100,
    p_offset int DEFAULT 0) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM catalogue.authorize(p_catalogue,'read',false);
    PERFORM access.authorize(EXISTS(SELECT FROM catalogue.releases WHERE release_id=p_right
        AND catalogue_id=p_catalogue) AND (p_left IS NULL OR EXISTS(
            SELECT FROM catalogue.releases WHERE release_id=p_left AND catalogue_id=p_catalogue)));
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0,'invalid_page');
    RETURN QUERY WITH before AS (
        SELECT * FROM catalogue.release_entries WHERE release_id=p_left
    ), after AS (
        SELECT * FROM catalogue.release_entries WHERE release_id=p_right
    )
    SELECT jsonb_build_object('listing_id',listing_id,'before',b.listing_version,'after',a.listing_version,
        'status',CASE WHEN b.listing_id IS NULL THEN 'added' WHEN a.listing_id IS NULL THEN 'removed'
            WHEN (a.listing_version,a.verification_id) IS DISTINCT FROM (b.listing_version,b.verification_id)
            THEN 'changed' ELSE 'unchanged' END)
        FROM before b FULL JOIN after a USING(listing_id) ORDER BY listing_id LIMIT p_limit OFFSET p_offset;
END $$;

GRANT EXECUTE ON FUNCTION api.release_freeze,api.release_review,api.release_activate,api.release_compare,
    api.release_history TO egi_app_editor,egi_importer;

CREATE INDEX alias_destinations ON catalogue.identity_aliases(catalogue_id,listing_id);
CREATE INDEX protection_origin ON access.contact_protections(catalogue_id,origin_id,origin_revision);
CREATE FUNCTION catalogue.contact_visible(cid uuid,lid uuid,channel text,val text,label text)
RETURNS boolean LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT CASE WHEN NOT EXISTS(SELECT FROM access.contact_protections WHERE catalogue_id=cid)
        THEN true ELSE NOT EXISTS(SELECT FROM catalogue.identity_group(cid,lid) x
            WHERE NOT access.contact_allowed(cid,x.subject_id,channel,val,label)) END
$$;

CREATE FUNCTION api.visibility_set(p_catalogue uuid,p_kind text,p_target uuid,p_hidden boolean,
    p_expected bigint,p_reason text) RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'manage'); id bigint;
BEGIN
    PERFORM access.check_version((SELECT policy_version=p_expected FROM catalogue.catalogues
        WHERE catalogue_id=p_catalogue));
    IF p_kind='listing' THEN
        PERFORM access.authorize(EXISTS(SELECT FROM catalogue.listings WHERE catalogue_id=p_catalogue
            AND listing_id=p_target));
    ELSE
        PERFORM access.check_input(p_kind IN ('location','address','point'),'invalid_protection');
        PERFORM access.authorize(EXISTS(
            WITH permitted AS (
                SELECT revision_id FROM catalogue.shared_entities WHERE catalogue_id=p_catalogue
                UNION SELECT d.revision_id FROM catalogue.release_dependencies d
                    JOIN catalogue.releases r USING(release_id) WHERE r.catalogue_id=p_catalogue
            )
            SELECT FROM permitted p JOIN cards.entity_revisions e USING(revision_id)
            LEFT JOIN cards.addresses a USING(revision_id)
            WHERE e.kind='location' AND CASE WHEN p_kind='location' THEN e.entity_id=p_target
                ELSE a.address_id=p_target END));
    END IF;
    INSERT INTO access.visibility_policies(catalogue_id,kind,target_id,hidden,actor_id,reason)
        VALUES(p_catalogue,p_kind,p_target,p_hidden,who,p_reason) RETURNING policy_id INTO id;
    PERFORM catalogue.log(p_catalogue,who,'visibility',p_reason,jsonb_build_object('policy_id',id),false);
    PERFORM catalogue.invalidate(p_catalogue,true);
    RETURN p_expected+1;
END $$;

CREATE FUNCTION api.contact_protect(p_catalogue uuid,p_listing uuid,p_version uuid,p_component uuid,
    p_expected bigint,p_reason text) RETURNS uuid[]
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'manage'); keys text[]; value_key text; id uuid;
    ids uuid[]:='{}'; rev uuid;
BEGIN
    PERFORM access.check_version((SELECT policy_version=p_expected FROM catalogue.catalogues
        WHERE catalogue_id=p_catalogue));
    -- Component keys are local to a revision. Cover every match in
    -- the exact dependency set, including explicitly linked contacts.
    FOR rev,keys IN
        SELECT c.revision_id,access.protection_contact_keys(c.channel,c.value,c.label)
        FROM catalogue.listings l JOIN catalogue.listing_versions v USING(listing_id)
        CROSS JOIN LATERAL cards.closure(v.revision_id) d JOIN cards.contact_entries c ON c.revision_id=d.revision_id
        WHERE l.catalogue_id=p_catalogue AND l.listing_id=p_listing AND v.listing_version=p_version
            AND c.component_id=p_component AND c.channel IN ('phone','whatsapp','other','fax','sms')
        ORDER BY c.revision_id
    LOOP
        IF coalesce(cardinality(keys),0)=0 THEN keys:=ARRAY[NULL::text]; END IF;
        FOREACH value_key IN ARRAY keys LOOP
            INSERT INTO access.contact_protections(catalogue_id,origin_id,origin_revision,phone_key,actor_id)
                VALUES(p_catalogue,p_listing,rev,value_key,who) RETURNING protection_id INTO id;
            INSERT INTO access.contact_protection_scopes(protection_id,subject_id) VALUES(id,p_listing);
            ids:=array_append(ids,id);
        END LOOP;
    END LOOP;
    PERFORM access.authorize(cardinality(ids)>0);
    PERFORM catalogue.log(p_catalogue,who,'contact_hold',p_reason,
        jsonb_build_object('protection_ids',ids,'listing_id',p_listing,'component_id',p_component),false);
    PERFORM catalogue.invalidate(p_catalogue,true);
    RETURN ids;
END $$;

CREATE FUNCTION api.contact_resolve(p_catalogue uuid,p_protection uuid,p_expected bigint,p_reason text)
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'manage');
BEGIN
    PERFORM access.check_version((SELECT policy_version=p_expected FROM catalogue.catalogues
        WHERE catalogue_id=p_catalogue));
    INSERT INTO access.contact_protection_resolutions(scope_id,actor_id,reason)
        SELECT s.scope_id,who,p_reason FROM access.contact_protection_scopes s
            JOIN access.contact_protections p USING(protection_id)
        WHERE p.catalogue_id=p_catalogue AND p.protection_id=p_protection
        ON CONFLICT DO NOTHING;
    PERFORM access.check_version(FOUND);
    PERFORM catalogue.log(p_catalogue,who,'resolve_hold',p_reason,jsonb_build_object('protection_id',p_protection),false);
    PERFORM catalogue.invalidate(p_catalogue,true);
    RETURN p_expected+1;
END $$;

CREATE FUNCTION api.public_sequence(p_catalogue uuid DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE generation bigint; c catalogue.catalogues;
BEGIN
    IF access.member('egi_app_editor') THEN
        IF p_catalogue IS NOT NULL THEN PERFORM catalogue.authorize(p_catalogue,'read',false);
        ELSE PERFORM access.actor(false); END IF;
    ELSE
        PERFORM access.machine();
    END IF;
    SELECT coalesce((SELECT s.generation FROM catalogue.public_state s),0) INTO generation;
    IF p_catalogue IS NULL THEN RETURN jsonb_build_object('global',generation); END IF;
    SELECT * INTO c FROM catalogue.catalogues WHERE catalogue_id=p_catalogue AND enabled;
    PERFORM access.authorize(FOUND AND (c.active_release IS NOT NULL OR access.member('egi_app_editor')));
    RETURN jsonb_build_object('global',generation,'catalogue_id',p_catalogue,'release_id',c.active_release,
        'public_sequence',c.public_sequence,'policy_version',c.policy_version);
END $$;

GRANT EXECUTE ON FUNCTION api.visibility_set,api.contact_protect,api.contact_resolve TO egi_app_editor;
GRANT EXECUTE ON FUNCTION api.public_sequence TO egi_map_reader,egi_app_editor;

COMMENT ON FUNCTION api.release_freeze IS 'Freeze all inputs under a request key or copy an earlier activated release for fresh review.';
COMMENT ON FUNCTION api.release_review IS 'Approve or refuse one candidate against the previous decision.';
COMMENT ON FUNCTION api.release_activate IS 'Switch the public selection once against exact approval, working, privacy and published state.';
COMMENT ON FUNCTION api.release_history IS 'Inspect release candidates, decisions and activation facts under catalogue read permission.';
COMMENT ON FUNCTION api.release_compare IS 'Compare listing versions and verification pins across two exact candidates.';
COMMENT ON FUNCTION api.visibility_set IS 'Apply or lift a current restriction on a listing, location, address or point.';
COMMENT ON FUNCTION api.contact_protect IS 'Hold the normalized number or uncertain phone family at a specific listing version.';
COMMENT ON FUNCTION api.contact_resolve IS 'Lift one precise hold without affecting newer or independent protections.';
COMMENT ON FUNCTION api.public_sequence IS 'Read the current global cache generation or exact catalogue public state.';
COMMENT ON TABLE catalogue.releases IS 'Immutable release candidate and its precise working and policy preconditions.';
COMMENT ON COLUMN catalogue.releases.release_id IS 'Immutable identity of this catalogue snapshot. Visibility requires an activation.';
COMMENT ON COLUMN catalogue.releases.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN catalogue.releases.configuration_id IS 'Frozen catalogue configuration used by all readers of the release.';
COMMENT ON COLUMN catalogue.releases.previous IS 'Expected active release when frozen. Null for the first publication.';
COMMENT ON COLUMN catalogue.releases.restored_from IS 'Earlier activated release copied verbatim, absent for a working freeze.';
COMMENT ON COLUMN catalogue.releases.revision IS 'Catalogue revision at freeze, including the current revision when restoring.';
COMMENT ON COLUMN catalogue.releases.policy_version IS 'Local policy counter for consumer cache keys.';
COMMENT ON COLUMN catalogue.releases.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN catalogue.releases.request_key IS 'Caller-assigned retry identifier within the actor and target.';
COMMENT ON COLUMN catalogue.releases.request_digest IS 'Canonical input digest checked against a retried request.';
COMMENT ON COLUMN catalogue.releases.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN catalogue.releases.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE catalogue.release_inputs IS 'One adopted preparation and exact selection per release.';
COMMENT ON COLUMN catalogue.release_inputs.release_id IS 'Exact catalogue release to which this selection or decision belongs.';
COMMENT ON COLUMN catalogue.release_inputs.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN catalogue.release_inputs.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN catalogue.release_inputs.adoption_id IS 'Immutable identity of a particular version and subset selection.';
COMMENT ON TABLE catalogue.release_entries IS 'One public candidate service version per catalogue identity.';
COMMENT ON COLUMN catalogue.release_entries.release_id IS 'Exact catalogue release to which this selection or decision belongs.';
COMMENT ON COLUMN catalogue.release_entries.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN catalogue.release_entries.listing_id IS 'Catalogue-local identity with its own selection history.';
COMMENT ON COLUMN catalogue.release_entries.listing_version IS 'Exact listing revision identifier.';
COMMENT ON COLUMN catalogue.release_entries.revision_id IS 'Service revision carried by the exact published listing version.';
COMMENT ON COLUMN catalogue.release_entries.verification_id IS 'Pinned editorial attestation, null when no check was recorded.';
COMMENT ON COLUMN catalogue.release_entries.sort_name IS 'Deterministic ordering prefix, up to 400 lowercase characters in C collation.';
COMMENT ON TABLE catalogue.release_dependencies IS 'Closed set of selected immutable revisions, including providers, hosts and locations.';
COMMENT ON COLUMN catalogue.release_dependencies.release_id IS 'Exact catalogue release to which this selection or decision belongs.';
COMMENT ON COLUMN catalogue.release_dependencies.revision_id IS 'Immutable service, organization or location revision needed by this release.';
COMMENT ON COLUMN catalogue.release_dependencies.standalone IS 'True when an entity was also independently selected without a listing.';
COMMENT ON TABLE catalogue.release_aliases IS 'Historical identifier resolved to a listing selected in this exact release.';
COMMENT ON COLUMN catalogue.release_aliases.release_id IS 'Exact catalogue release to which this selection or decision belongs.';
COMMENT ON COLUMN catalogue.release_aliases.old_id IS 'Superseded listing key valid for this release only.';
COMMENT ON COLUMN catalogue.release_aliases.listing_id IS 'Catalogue-local identity with its own selection history.';
COMMENT ON TABLE catalogue.release_translations IS 'Exact published translation per selected original and target language.';
COMMENT ON COLUMN catalogue.release_translations.release_id IS 'Exact catalogue release to which this selection or decision belongs.';
COMMENT ON COLUMN catalogue.release_translations.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN catalogue.release_translations.content_id IS 'Original text unit whose translation is pinned for this catalogue release.';
COMMENT ON COLUMN catalogue.release_translations.language IS 'Registered language code for the wording.';
COMMENT ON COLUMN catalogue.release_translations.publication_id IS 'Approved translation publication, independent of catalogue activation.';
COMMENT ON TABLE catalogue.release_positions IS 'Reviewed address position per selected site binding.';
COMMENT ON COLUMN catalogue.release_positions.release_id IS 'Exact catalogue release to which this selection or decision belongs.';
COMMENT ON COLUMN catalogue.release_positions.listing_id IS 'Catalogue-local identity with its own selection history.';
COMMENT ON COLUMN catalogue.release_positions.binding_id IS 'Service site to which this frozen position assessment belongs.';
COMMENT ON COLUMN catalogue.release_positions.binding_version IS 'Exact binding and overrides, preserved across unrelated service edits.';
COMMENT ON COLUMN catalogue.release_positions.address_id IS 'Stable address identity inside a location.';
COMMENT ON COLUMN catalogue.release_positions.review_id IS 'Decision identifier binding a review to an exact candidate.';
COMMENT ON TABLE catalogue.release_coverage IS 'Selected eligibility decision for the release and exact boundary.';
COMMENT ON COLUMN catalogue.release_coverage.release_id IS 'Exact catalogue release to which this selection or decision belongs.';
COMMENT ON COLUMN catalogue.release_coverage.listing_id IS 'Catalogue-local identity with its own selection history.';
COMMENT ON COLUMN catalogue.release_coverage.territory_id IS 'Stable geographic area. Its boundary is versioned independently.';
COMMENT ON COLUMN catalogue.release_coverage.membership_id IS 'Attributed geographic membership decision.';
COMMENT ON TABLE catalogue.release_approvals IS 'Explicit approval or refusal. Only the latest decision can authorize activation.';
COMMENT ON COLUMN catalogue.release_approvals.approval_id IS 'Attributed decision required to publish an exact release.';
COMMENT ON COLUMN catalogue.release_approvals.release_id IS 'Exact catalogue release to which this selection or decision belongs.';
COMMENT ON COLUMN catalogue.release_approvals.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN catalogue.release_approvals.approved IS 'Whether the candidate passed this review.';
COMMENT ON COLUMN catalogue.release_approvals.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN catalogue.release_approvals.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN catalogue.release_approvals.sequence IS 'Server-assigned ordering independent of the wall clock.';
COMMENT ON TABLE catalogue.activations IS 'Atomic public selection. Each release can be activated only once.';
COMMENT ON COLUMN catalogue.activations.activation_id IS 'Immutable publication fact tying the public change to a reviewed selection.';
COMMENT ON COLUMN catalogue.activations.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN catalogue.activations.release_id IS 'Exact catalogue release to which this selection or decision belongs.';
COMMENT ON COLUMN catalogue.activations.approval_id IS 'Attributed decision required to publish an exact release.';
COMMENT ON COLUMN catalogue.activations.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN catalogue.activations.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN catalogue.activations.public_sequence IS 'Monotonic catalogue cache generation, including late restrictions.';
COMMENT ON COLUMN catalogue.activations.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE catalogue.public_changes IS 'One committed cache invalidation for publication, withdrawal, intake or privacy.';
COMMENT ON COLUMN catalogue.public_changes.change_id IS 'Change sequence for diagnostics. Use public_sequence as the local cache generation.';
COMMENT ON COLUMN catalogue.public_changes.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN catalogue.public_changes.public_sequence IS 'Monotonic catalogue cache generation, including late restrictions.';
COMMENT ON COLUMN catalogue.public_changes.policy_version IS 'Local policy counter for consumer cache keys.';
COMMENT ON COLUMN catalogue.public_changes.active_release IS 'Currently visible immutable release, null before the first activation.';
COMMENT ON COLUMN catalogue.public_changes.created_at IS 'Time the row was recorded, as an absolute instant.';

COMMENT ON FUNCTION catalogue.assert_releasable IS 'Validate authorization, approval inputs and dependencies before selecting a candidate for public use.';
COMMENT ON FUNCTION catalogue.contact_visible IS 'Check current protection across every linked identity before returning a contact.';
COMMENT ON FUNCTION catalogue.copy_release IS 'Copy an earlier frozen dependency set into a newly reviewed restore candidate.';
COMMENT ON FUNCTION catalogue.pin_work IS 'Freeze the selected working entries, inputs, aliases and exact dependent versions into a release.';
COMMENT ON FUNCTION catalogue.track_public_change IS 'Append the event that makes a public selection or protection change observable to consumers.';
COMMENT ON FUNCTION catalogue.translation_changed IS 'Mark private preview state stale after an applicable translation change.';

COMMIT;
