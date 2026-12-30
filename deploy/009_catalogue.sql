-- Deploy egi_catalogue:009_catalogue
-- requires: 007_preparation
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
CREATE SCHEMA catalogue AUTHORIZATION egi_core_owner;
SET LOCAL ROLE egi_core_owner;

COMMENT ON SCHEMA catalogue IS 'Local adoptions, reconciliation, decisions and release selections shared by Map and Community.';

CREATE TABLE catalogue.catalogues (
    catalogue_id uuid PRIMARY KEY,
    slug text NOT NULL UNIQUE CHECK(slug ~ '^[a-z0-9][a-z0-9_-]{0,99}$'),
    title text NOT NULL CHECK(access.has_text(title) AND length(title)<=200),
    created_by uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    request_key uuid NOT NULL,
    request_digest text NOT NULL,
    intake_id uuid UNIQUE NOT NULL REFERENCES preparation.preparations,
    configuration_id uuid NOT NULL,
    revision bigint NOT NULL DEFAULT 0,
    public_sequence bigint NOT NULL DEFAULT 0,
    policy_version bigint NOT NULL DEFAULT 0,
    active_release uuid,
    enabled boolean NOT NULL DEFAULT true,
    UNIQUE (created_by,request_key)
);
ALTER TABLE preparation.preparations ADD CONSTRAINT protected_intake FOREIGN KEY(intake_for)
    REFERENCES catalogue.catalogues DEFERRABLE INITIALLY DEFERRED;
ALTER TABLE access.automation_policies ADD CONSTRAINT automation_catalogue
    FOREIGN KEY(catalogue_id) REFERENCES catalogue.catalogues;
ALTER TABLE access.visibility_policies ADD CONSTRAINT visibility_catalogue
    FOREIGN KEY(catalogue_id) REFERENCES catalogue.catalogues;
ALTER TABLE access.contact_protections ADD CONSTRAINT protection_catalogue
    FOREIGN KEY(catalogue_id) REFERENCES catalogue.catalogues;
ALTER TABLE i18n.translations ADD CONSTRAINT translation_catalogue
    FOREIGN KEY(catalogue_id) REFERENCES catalogue.catalogues DEFERRABLE INITIALLY DEFERRED;

CREATE TABLE catalogue.configurations (
    configuration_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    catalogue_id uuid NOT NULL REFERENCES catalogue.catalogues,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (catalogue_id,configuration_id)
);
ALTER TABLE catalogue.catalogues ADD CONSTRAINT selected_configuration
    FOREIGN KEY(catalogue_id,configuration_id) REFERENCES catalogue.configurations(catalogue_id,configuration_id)
    DEFERRABLE INITIALLY DEFERRED;
CREATE TABLE catalogue.territories (
    configuration_id uuid NOT NULL REFERENCES catalogue.configurations,
    territory_id uuid NOT NULL,
    revision_id uuid NOT NULL,
    PRIMARY KEY (configuration_id,territory_id),
    FOREIGN KEY (territory_id,revision_id) REFERENCES geo.territory_revisions(territory_id,revision_id)
);
CREATE TABLE catalogue.language_priorities (
    configuration_id uuid NOT NULL REFERENCES catalogue.configurations,
    language text NOT NULL REFERENCES i18n.languages,
    priority integer NOT NULL CHECK(priority>0),
    PRIMARY KEY (configuration_id,language),
    UNIQUE (configuration_id,priority)
);
CREATE TABLE catalogue.taxonomy_adoptions (
    configuration_id uuid NOT NULL REFERENCES catalogue.configurations,
    axis_id uuid NOT NULL,
    release_id uuid NOT NULL,
    valid_from date NOT NULL DEFAULT '-infinity',
    valid_to date NOT NULL DEFAULT 'infinity',
    PRIMARY KEY (configuration_id,axis_id,valid_from),
    FOREIGN KEY (release_id,axis_id) REFERENCES taxonomy.release_axes,
    CHECK (valid_from<valid_to)
);

CREATE TABLE catalogue.adoptions (
    adoption_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    catalogue_id uuid NOT NULL REFERENCES catalogue.catalogues,
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    version_id uuid NOT NULL,
    prior uuid,
    detached boolean NOT NULL DEFAULT false,
    status text NOT NULL CHECK(status IN ('pending','applied','superseded','cancelled')),
    revision bigint NOT NULL,
    token uuid NOT NULL DEFAULT gen_random_uuid(),
    request_key uuid NOT NULL,
    request_digest text NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    source_id uuid REFERENCES sources.registry,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    applied_at timestamptz,
    UNIQUE (catalogue_id,actor_id,request_key),
    UNIQUE (catalogue_id,preparation_id,adoption_id),
    UNIQUE (adoption_id,preparation_id,version_id),
    FOREIGN KEY (preparation_id,version_id) REFERENCES preparation.versions(preparation_id,version_id),
    FOREIGN KEY (catalogue_id,preparation_id,prior)
        REFERENCES catalogue.adoptions(catalogue_id,preparation_id,adoption_id)
);
CREATE UNIQUE INDEX one_adoption ON catalogue.adoptions(catalogue_id,preparation_id) WHERE status='applied';
CREATE UNIQUE INDEX one_candidate ON catalogue.adoptions(catalogue_id,preparation_id) WHERE status='pending';
CREATE TABLE catalogue.adoption_members (
    adoption_id uuid NOT NULL,
    preparation_id uuid NOT NULL,
    version_id uuid NOT NULL,
    item_id uuid NOT NULL,
    item_version uuid NOT NULL,
    PRIMARY KEY (adoption_id,item_id),
    FOREIGN KEY (adoption_id,preparation_id,version_id)
        REFERENCES catalogue.adoptions(adoption_id,preparation_id,version_id),
    FOREIGN KEY (preparation_id,version_id,item_id,item_version)
        REFERENCES preparation.members(preparation_id,version_id,item_id,item_version)
);
CREATE INDEX adopted_versions ON catalogue.adoption_members(item_version,adoption_id);

CREATE TABLE catalogue.listings (
    listing_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    catalogue_id uuid NOT NULL REFERENCES catalogue.catalogues,
    anchor uuid REFERENCES preparation.items,
    state text NOT NULL DEFAULT 'current' CHECK(state IN ('current','superseded','withdrawn')),
    head uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (catalogue_id,listing_id)
);
CREATE UNIQUE INDEX one_simple ON catalogue.listings(catalogue_id,anchor)
    WHERE state='current' AND anchor IS NOT NULL;
CREATE INDEX current_listings ON catalogue.listings(catalogue_id,state,listing_id);
CREATE TABLE catalogue.listing_versions (
    listing_version uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    listing_id uuid NOT NULL REFERENCES catalogue.listings,
    prior uuid,
    revision_id uuid NOT NULL REFERENCES cards.service_revisions,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (listing_id,listing_version),
    FOREIGN KEY (listing_id,prior) REFERENCES catalogue.listing_versions(listing_id,listing_version)
);
ALTER TABLE catalogue.listings ADD CONSTRAINT listing_head FOREIGN KEY(listing_id,head)
    REFERENCES catalogue.listing_versions(listing_id,listing_version) DEFERRABLE INITIALLY DEFERRED;
ALTER TABLE i18n.translation_update_requests ADD CONSTRAINT requested_catalogue FOREIGN KEY(catalogue_id)
    REFERENCES catalogue.catalogues DEFERRABLE INITIALLY DEFERRED;

CREATE TABLE catalogue.support (
    listing_version uuid NOT NULL REFERENCES catalogue.listing_versions,
    preparation_id uuid NOT NULL,
    item_id uuid NOT NULL,
    item_version uuid NOT NULL,
    PRIMARY KEY (listing_version,item_id),
    FOREIGN KEY (preparation_id,item_id,item_version)
        REFERENCES preparation.item_versions(preparation_id,item_id,item_version)
);
CREATE INDEX supported_item ON catalogue.support(item_version,listing_version);
CREATE TABLE catalogue.offer_assignments (
    catalogue_id uuid NOT NULL,
    item_id uuid NOT NULL REFERENCES preparation.items,
    listing_id uuid NOT NULL,
    PRIMARY KEY (catalogue_id,item_id),
    FOREIGN KEY (catalogue_id,listing_id) REFERENCES catalogue.listings(catalogue_id,listing_id)
);
CREATE INDEX listing_assignments ON catalogue.offer_assignments(listing_id,item_id);
CREATE TABLE catalogue.identity_aliases (
    catalogue_id uuid NOT NULL,
    old_id uuid NOT NULL,
    listing_id uuid NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    PRIMARY KEY (catalogue_id,old_id),
    FOREIGN KEY (catalogue_id,old_id) REFERENCES catalogue.listings(catalogue_id,listing_id),
    FOREIGN KEY (catalogue_id,listing_id) REFERENCES catalogue.listings(catalogue_id,listing_id),
    CHECK (old_id<>listing_id)
);
CREATE TABLE catalogue.resolution_decisions (
    decision_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    adoption_id uuid NOT NULL REFERENCES catalogue.adoptions,
    action text NOT NULL CHECK(action IN ('distinct','same','revise','retain','withdraw')),
    listing_id uuid,
    revision_id uuid REFERENCES cards.service_revisions,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    CHECK ((action='distinct')=(listing_id IS NULL)),
    CHECK ((action IN ('distinct','withdraw'))=(revision_id IS NULL))
);
CREATE TABLE catalogue.resolution_members (
    decision_id uuid NOT NULL REFERENCES catalogue.resolution_decisions,
    item_id uuid NOT NULL REFERENCES preparation.items,
    item_version uuid NOT NULL REFERENCES preparation.item_versions,
    active boolean NOT NULL,
    previous_listing uuid REFERENCES catalogue.listings,
    PRIMARY KEY (decision_id,item_id)
);
CREATE TABLE catalogue.match_candidates (
    candidate_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    adoption_id uuid NOT NULL REFERENCES catalogue.adoptions,
    kind text NOT NULL CHECK(kind IN ('duplicate','identity','changed','missing','disputed')),
    left_item uuid NOT NULL REFERENCES preparation.items,
    left_version uuid NOT NULL REFERENCES preparation.item_versions,
    right_item uuid REFERENCES preparation.items,
    right_version uuid REFERENCES preparation.item_versions,
    listing_id uuid REFERENCES catalogue.listings,
    target_version uuid,
    FOREIGN KEY(listing_id,target_version) REFERENCES catalogue.listing_versions(listing_id,listing_version),
    CHECK ((kind='identity')=(target_version IS NOT NULL)),
    CHECK (kind<>'identity' OR listing_id IS NOT NULL),
    fingerprint text NOT NULL,
    basis text NOT NULL,
    decision_id uuid REFERENCES catalogue.resolution_decisions,
    CHECK ((right_item IS NULL)=(right_version IS NULL)),
    CHECK ((kind='duplicate')=(right_item IS NOT NULL)),
    CHECK (right_item IS NULL OR left_item<right_item),
    UNIQUE (adoption_id,fingerprint)
);
CREATE INDEX decision_comparisons ON catalogue.match_candidates(fingerprint,decision_id);

CREATE TABLE catalogue.exclusions (
    catalogue_id uuid NOT NULL,
    item_id uuid NOT NULL REFERENCES preparation.items,
    listing_id uuid NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    PRIMARY KEY (catalogue_id,item_id),
    FOREIGN KEY (catalogue_id,listing_id) REFERENCES catalogue.listings(catalogue_id,listing_id)
);

CREATE TABLE catalogue.events (
    event_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    catalogue_id uuid NOT NULL REFERENCES catalogue.catalogues,
    actor_id uuid NOT NULL REFERENCES access.actors,
    action text NOT NULL,
    revision bigint NOT NULL,
    reason text NOT NULL CHECK(access.has_text(reason)),
    details jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE INDEX catalogue_chronology ON catalogue.events(catalogue_id,revision DESC,event_id DESC);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.events FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.support FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.listing_versions FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.resolution_decisions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.resolution_members
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.adoption_members
    FOR EACH ROW EXECUTE FUNCTION access.immutable();

-- The current dependency set is for preview and the next freeze only.
-- Historical reads use explicit release dependencies.
CREATE VIEW catalogue.shared_entities WITH (security_barrier=true) AS
    WITH direct AS (
        SELECT l.catalogue_id,l.listing_id,v.revision_id FROM catalogue.listings l
        JOIN catalogue.listing_versions v ON v.listing_version=l.head WHERE l.state='current'
        UNION ALL
        SELECT a.catalogue_id,NULL::uuid,v.revision_id FROM catalogue.adoptions a
        JOIN catalogue.adoption_members m USING(adoption_id)
        JOIN preparation.item_versions v ON v.item_version=m.item_version
        JOIN cards.entity_revisions r ON r.revision_id=v.revision_id
        WHERE a.status='applied' AND r.kind<>'service'
    ), located AS (
        SELECT * FROM direct UNION ALL
        SELECT d.catalogue_id,d.listing_id,p.location_revision FROM direct d
            JOIN cards.service_at_location p USING(revision_id)
    )
    SELECT * FROM located UNION
    SELECT d.catalogue_id,d.listing_id,o.organization_revision FROM located d
        JOIN cards.organization_links o USING(revision_id);
COMMENT ON VIEW catalogue.shared_entities IS 'Current typed dependency closure. Null listing means an independently selected entity.';
COMMENT ON COLUMN catalogue.shared_entities.catalogue_id IS 'Catalogue selecting the current entity revision.';
COMMENT ON COLUMN catalogue.shared_entities.listing_id IS 'Current listing or null for a standalone organization or location.';
COMMENT ON COLUMN catalogue.shared_entities.revision_id IS 'Selected entity version, including provider, host and location dependencies.';

CREATE FUNCTION catalogue.authorize(cid uuid,cap text,writing boolean DEFAULT true,
    item uuid DEFAULT NULL,geographic boolean DEFAULT false) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.need('catalogue',cid,cap,writing,item,geographic);
BEGIN
    IF writing THEN
        PERFORM FROM catalogue.catalogues WHERE catalogue_id=cid AND enabled FOR UPDATE;
    ELSE
        PERFORM FROM catalogue.catalogues WHERE catalogue_id=cid AND enabled;
    END IF;
    PERFORM access.authorize(FOUND);
    RETURN who;
END $$;

CREATE FUNCTION catalogue.log(cid uuid,who uuid,op text,note text,payload jsonb,
    advance boolean DEFAULT true) RETURNS bigint LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE n bigint;
BEGIN
    IF advance THEN
        UPDATE catalogue.catalogues SET revision=revision+1 WHERE catalogue_id=cid RETURNING revision INTO n;
    ELSE
        SELECT revision INTO n FROM catalogue.catalogues WHERE catalogue_id=cid;
    END IF;
    INSERT INTO catalogue.events(catalogue_id,actor_id,action,revision,reason,details)
        VALUES(cid,who,op,n,note,payload);
    RETURN n;
END $$;

CREATE FUNCTION catalogue.coverage(config uuid,who uuid,areas uuid[]) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE n bigint;
BEGIN
    INSERT INTO catalogue.territories(configuration_id,territory_id,revision_id)
        SELECT config,t.territory_id,t.head FROM geo.territories t
        JOIN access.grants g ON g.kind='territory' AND g.resource_id=t.territory_id
            AND g.actor_id=who AND g.capability='read'
        WHERE t.territory_id=ANY(areas) FOR SHARE OF t,g;
    GET DIAGNOSTICS n=ROW_COUNT;
    PERFORM access.authorize(n=cardinality(areas));
END $$;

CREATE FUNCTION api.catalogue_create(p_key uuid,p_slug text,p_title text,p_territories uuid[] DEFAULT '{}')
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=(access.require_admin()).actor_id; cid uuid:=gen_random_uuid(); pid uuid;
    config uuid:=gen_random_uuid(); earlier catalogue.catalogues; version uuid;
    digest text:=access.digest(jsonb_build_array(p_slug,p_title,p_territories));
BEGIN
    PERFORM access.check_input(p_key IS NOT NULL AND access.has_text(p_title),'catalogue_key_required');
    PERFORM pg_advisory_xact_lock(hashtextextended(who::text||p_key::text,709));
    SELECT * INTO earlier FROM catalogue.catalogues WHERE created_by=who AND request_key=p_key;
    IF FOUND THEN
        PERFORM catalogue.authorize(earlier.catalogue_id,'read',false);
        PERFORM access.check_version(earlier.request_digest=digest);
        RETURN earlier.catalogue_id;
    END IF;
    pid:=preparation.create_private(who,gen_random_uuid(),'Segnalazioni',NULL,cid);
    version:=preparation.freeze(pid,who,'Initial empty intake');
    INSERT INTO catalogue.catalogues(catalogue_id,slug,title,created_by,request_key,request_digest,
        intake_id,configuration_id) VALUES(cid,p_slug,p_title,who,p_key,digest,pid,config);
    INSERT INTO catalogue.configurations(configuration_id,catalogue_id,actor_id,reason)
        VALUES(config,cid,who,'Initial selection');
    PERFORM catalogue.coverage(config,who,p_territories);
    PERFORM access.open_scope('catalogue',cid,who,
        ARRAY['read','edit','manage','adopt','moderate','approve','publish','verify','evidence']);
    INSERT INTO catalogue.adoptions(catalogue_id,preparation_id,version_id,status,revision,request_key,
        request_digest,actor_id,applied_at)
        VALUES(cid,pid,version,'applied',0,p_key,digest,who,clock_timestamp());
    PERFORM catalogue.log(cid,who,'create','Catalogue opened',jsonb_build_object('intake_id',pid),false);
    RETURN cid;
END $$;

CREATE FUNCTION api.catalogue_settings(p_catalogue uuid,p_expected bigint,p_languages text[],
    p_axes jsonb,p_territories uuid[],p_reason text) RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'manage'); config uuid:=gen_random_uuid();
BEGIN
    PERFORM access.check_version((SELECT revision=p_expected FROM catalogue.catalogues
        WHERE catalogue_id=p_catalogue));
    PERFORM access.check_input(access.has_text(p_reason) AND p_languages IS NOT NULL
        AND jsonb_typeof(p_axes)='array','invalid_configuration');
    INSERT INTO catalogue.configurations(configuration_id,catalogue_id,actor_id,reason)
        VALUES(config,p_catalogue,who,p_reason);
    PERFORM catalogue.coverage(config,who,p_territories);
    INSERT INTO catalogue.language_priorities SELECT config,x,i FROM unnest(p_languages) WITH ORDINALITY a(x,i);
    INSERT INTO catalogue.taxonomy_adoptions
        SELECT config,(x->>'axis_id')::uuid,(x->>'release_id')::uuid,
            coalesce((x->>'valid_from')::date,'-infinity'),coalesce((x->>'valid_to')::date,'infinity')
        FROM cards.elements(p_axes) x;
    PERFORM access.check_input(NOT EXISTS(SELECT FROM catalogue.taxonomy_adoptions a
        JOIN catalogue.taxonomy_adoptions b USING(configuration_id,axis_id)
        WHERE configuration_id=config AND a.valid_from<b.valid_from AND a.valid_to>b.valid_from),
        'overlapping_axis_releases');
    UPDATE catalogue.catalogues SET configuration_id=config WHERE catalogue_id=p_catalogue;
    PERFORM catalogue.refresh_requests(p_catalogue);
    RETURN catalogue.log(p_catalogue,who,'settings',p_reason,jsonb_build_object('configuration_id',config));
END $$;

CREATE FUNCTION api.automation_grant(p_catalogue uuid,p_source uuid,p_actor uuid,p_area uuid,
    p_operation text,p_enabled boolean,p_reason text) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'manage'); policy uuid;
BEGIN
    PERFORM access.authorize(EXISTS(SELECT FROM access.source_admissions WHERE source_id=p_source AND approved)
        AND EXISTS(SELECT FROM access.actors WHERE actor_id=p_actor AND database_role IS NOT NULL AND enabled));
    INSERT INTO access.automation_policies(catalogue_id,source_id,actor_id,territory_id,operation,version,
        enabled,approved_by)
        SELECT p_catalogue,p_source,p_actor,p_area,p_operation,coalesce(max(version),0)+1,p_enabled,who
        FROM access.automation_policies WHERE catalogue_id=p_catalogue AND source_id=p_source AND actor_id=p_actor
        AND territory_id IS NOT DISTINCT FROM p_area AND operation=p_operation RETURNING policy_id INTO policy;
    PERFORM catalogue.log(p_catalogue,who,'automation',p_reason,jsonb_build_object('policy_id',policy));
    RETURN policy;
END $$;

CREATE FUNCTION catalogue.automated(cid uuid,who uuid,src uuid,op text) RETURNS boolean
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT EXISTS(SELECT FROM access.source_admissions WHERE source_id=src AND approved)
        AND access.allowed(who,'source',src,'read')
        AND NOT EXISTS (
            SELECT FROM catalogue.catalogues c LEFT JOIN catalogue.territories t USING(configuration_id)
            WHERE c.catalogue_id=cid AND NOT coalesce((SELECT p.enabled FROM access.automation_policies p
                WHERE p.catalogue_id=cid AND p.source_id=src AND p.actor_id=who AND p.operation=op
                AND p.territory_id IS NOT DISTINCT FROM t.territory_id ORDER BY version DESC LIMIT 1),false))
$$;

-- A resource-bound catalogue session may use an input only with its own
-- grants. Do not bind a second session to reach the preparation.
CREATE FUNCTION catalogue.input_access(pid uuid,who uuid,writing boolean,
    retiring_from uuid DEFAULT NULL,lock_reader boolean DEFAULT false) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    -- Installing B can depend on read rights to A. Hold those grants
    -- through commit without requiring the right to adopt A again.
    IF writing OR lock_reader THEN
        PERFORM FROM access.grants WHERE actor_id=who AND kind='preparation' AND resource_id=pid
            AND (capability='read' OR (capability='adopt' AND (writing OR retiring_from IS NOT NULL))) FOR SHARE;
        PERFORM FROM preparation.preparations WHERE preparation_id=pid FOR SHARE;
    END IF;
    -- Only a moderator with the original grants may review removal of an
    -- already installed selection after its workspace closes. This does
    -- not reopen ordinary reads, edits or a new selection.
    PERFORM access.authorize(access.allowed(who,'preparation',pid,'read')
        AND (NOT writing OR access.allowed(who,'preparation',pid,'adopt'))
        AND (preparation.live(pid) OR (retiring_from IS NOT NULL AND access.member('egi_app_editor')
            AND access.allowed(who,'catalogue',retiring_from,'moderate')
            AND access.allowed(who,'preparation',pid,'adopt')
            AND EXISTS(SELECT FROM catalogue.adoptions WHERE catalogue_id=retiring_from
                AND preparation_id=pid AND status='applied' AND NOT detached))));
END $$;

-- Reading one adoption must not reveal other preparations' private
-- versions. Check both ends of each comparison and any additional
-- supporters included by the moderator, including on a later apply.
CREATE FUNCTION catalogue.review_inputs(a catalogue.adoptions,who uuid,writing boolean,
    pairs jsonb DEFAULT '[]') RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE pid uuid;
BEGIN
    FOR pid IN
        WITH compared AS (
            -- A previous distinction can suppress a pair in the case
            -- list. Still check read rights to explicitly requested items.
            SELECT member::uuid AS item_id FROM jsonb_array_elements(pairs) AS p(pair)
                CROSS JOIN LATERAL jsonb_array_elements_text(p.pair) AS v(member)
            UNION
            SELECT unnest(ARRAY[h.left_item,h.right_item]) AS item_id
                FROM catalogue.match_candidates h WHERE h.adoption_id=a.adoption_id
            UNION
            SELECT m.item_id FROM catalogue.resolution_decisions d JOIN catalogue.resolution_members m USING(decision_id)
                WHERE d.adoption_id=a.adoption_id
        )
        SELECT DISTINCT i.preparation_id FROM compared JOIN preparation.items i USING(item_id)
            WHERE i.preparation_id<>a.preparation_id ORDER BY i.preparation_id
    LOOP
        PERFORM catalogue.input_access(pid,who,false,CASE WHEN a.detached THEN a.catalogue_id END,
            lock_reader => writing);
    END LOOP;
END $$;

-- Compute the entire proposed set. Removed inputs remain visible to the
-- resolver until it has decided the future of their former listing.
CREATE FUNCTION catalogue.proposed(aid uuid)
RETURNS TABLE(item_id uuid,item_version uuid,preparation_id uuid,revision_id uuid,listing_id uuid,
    active boolean,changed boolean,autonomous boolean,old_revision uuid)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH candidate AS (
        SELECT * FROM catalogue.adoptions WHERE adoption_id=aid
    ), incoming AS (
        SELECT m.item_id,m.item_version,m.preparation_id,v.revision_id FROM candidate a
        JOIN catalogue.adoptions x ON x.catalogue_id=a.catalogue_id AND (x.adoption_id=a.adoption_id
            OR (x.status='applied' AND x.preparation_id<>a.preparation_id))
        JOIN catalogue.adoption_members m ON m.adoption_id=x.adoption_id
        JOIN preparation.item_versions v ON v.item_version=m.item_version
        JOIN cards.service_revisions r ON r.revision_id=v.revision_id
        LEFT JOIN catalogue.exclusions e ON e.catalogue_id=a.catalogue_id AND e.item_id=m.item_id
        WHERE e.item_id IS NULL
    ), existing AS (
        SELECT s.item_id,s.item_version,s.preparation_id,v.revision_id,l.listing_id,l.anchor IS NULL AS independent
        FROM candidate a JOIN catalogue.listings l ON l.catalogue_id=a.catalogue_id AND l.state='current'
        JOIN catalogue.support s ON s.listing_version=l.head
        JOIN preparation.item_versions v ON v.item_version=s.item_version
    )
    SELECT coalesce(i.item_id,e.item_id),coalesce(i.item_version,e.item_version),
        coalesce(i.preparation_id,e.preparation_id),coalesce(i.revision_id,e.revision_id),e.listing_id,
        i.item_id IS NOT NULL,i.item_version IS DISTINCT FROM e.item_version,coalesce(e.independent,false),
        e.revision_id FROM incoming i FULL JOIN existing e ON i.item_id=e.item_id
$$;

CREATE FUNCTION catalogue.pairable(items uuid[]) RETURNS uuid[]
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.check_input(cardinality(items)<=500,'narrow_ambiguous_selection');
    RETURN items;
END $$;

CREATE FUNCTION catalogue.compare(aid uuid,pairs jsonb) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE cid uuid; pair jsonb; n bigint;
BEGIN
    SELECT catalogue_id INTO cid FROM catalogue.adoptions WHERE adoption_id=aid;
    INSERT INTO catalogue.match_candidates(adoption_id,kind,left_item,left_version,listing_id,fingerprint,basis)
    SELECT aid,CASE WHEN NOT p.active THEN 'missing' WHEN p.autonomous THEN 'changed' ELSE 'disputed' END,
        p.item_id,p.item_version,p.listing_id,access.digest(jsonb_build_array(p.item_version,p.listing_id)),
        CASE WHEN NOT p.active THEN 'lost_support' WHEN p.autonomous THEN 'autonomous_revision' ELSE 'lost_site' END
    FROM catalogue.proposed(aid) p WHERE p.changed AND p.listing_id IS NOT NULL
        AND (NOT p.active OR p.autonomous OR EXISTS (
            SELECT binding_id FROM cards.service_at_location WHERE revision_id=p.old_revision
            EXCEPT SELECT binding_id FROM cards.service_at_location WHERE revision_id=p.revision_id));

    -- Compare incoming facts with all eligible source cards and with
    -- the current editorial description, even after its last support
    -- disappears. A listing is never fabricated as a preparation item.
    FOR pair IN SELECT * FROM cards.elements(pairs,1000) LOOP
        PERFORM access.check_input(jsonb_typeof(pair)='array' AND jsonb_array_length(pair)=2
            AND jsonb_typeof(pair->0)='string' AND jsonb_typeof(pair->1)='string'
            AND (pair->>0)::uuid<>(pair->>1)::uuid,'invalid_pair');
    END LOOP;
    WITH current_set AS MATERIALIZED (
        SELECT p.item_id AS id,p.item_version AS pin,p.revision_id,p.listing_id,p.changed,false AS editorial
            FROM catalogue.proposed(aid) p WHERE p.active
        UNION ALL
        SELECT l.listing_id,l.head,v.revision_id,l.listing_id,false,true FROM catalogue.listings l
            JOIN catalogue.listing_versions v ON v.listing_version=l.head
            WHERE l.catalogue_id=cid AND l.state='current' AND l.anchor IS NULL
    ), signals AS (
        SELECT p.id,p.changed,'name/'||geo.search_key(r.name) AS signal FROM current_set p
            JOIN cards.entity_revisions r USING(revision_id) WHERE geo.search_key(r.name)<>''
        UNION ALL
        SELECT p.id,p.changed,'contact/'||c.channel||'/'||
            CASE WHEN c.channel IN ('phone','sms','fax','whatsapp') THEN access.protection_phone_key(c.value)
                ELSE lower(trim(c.value)) END
            FROM current_set p JOIN cards.contact_entries c USING(revision_id)
            WHERE c.is_public AND c.channel IN ('phone','sms','fax','email','whatsapp')
    ), clusters AS (
        SELECT signal,catalogue.pairable(array_agg(DISTINCT id)) AS items FROM signals WHERE signal IS NOT NULL
        GROUP BY signal HAVING count(DISTINCT id)>1 AND bool_or(changed)
    ), hints AS (
        SELECT DISTINCT ON (left_item,right_item) left_item,right_item,relation
        FROM preparation.subject_links ORDER BY left_item,right_item,revision DESC
    ), specified AS (
        SELECT least((p->>0)::uuid,(p->>1)::uuid) AS x,greatest((p->>0)::uuid,(p->>1)::uuid) AS y
        FROM jsonb_array_elements(pairs) p
    ), matches AS (
        SELECT l AS x,r AS y,split_part(signal,'/',1) AS reason FROM clusters
            CROSS JOIN LATERAL unnest(items) l CROSS JOIN LATERAL unnest(items) r WHERE l<r
        UNION ALL
        SELECT left_item,right_item,'link' FROM hints WHERE relation='same'
        UNION ALL
        SELECT x,y,'explicit' FROM specified
    ), grouped AS (
        SELECT x,y,CASE WHEN bool_or(reason='explicit') THEN 'explicit' ELSE min(reason) END AS reason
        FROM matches GROUP BY x,y
    ), conflicts AS MATERIALIZED (
        SELECT x,y,a.pin AS left_pin,b.pin AS right_pin,
            a.listing_id AS left_listing,b.listing_id AS right_listing,
            a.editorial AS left_editorial,b.editorial AS right_editorial,reason
        FROM grouped JOIN current_set a ON a.id=x JOIN current_set b ON b.id=y
        WHERE (a.changed OR b.changed OR reason='explicit')
            AND NOT (a.editorial AND b.editorial)
            AND (a.listing_id IS NULL OR b.listing_id IS DISTINCT FROM a.listing_id)
    ), ordinary AS (
        SELECT * FROM conflicts WHERE NOT left_editorial AND NOT right_editorial
    ), identities AS (
        SELECT CASE WHEN left_editorial THEN y ELSE x END AS item,
            CASE WHEN left_editorial THEN right_pin ELSE left_pin END AS pin,
            CASE WHEN left_editorial THEN x ELSE y END AS lid,CASE WHEN left_editorial THEN left_pin ELSE right_pin END AS head,reason
        FROM conflicts WHERE left_editorial OR right_editorial
    ), cases AS (
        SELECT 'duplicate' AS kind,x,left_pin,y,right_pin,NULL::uuid AS lid,NULL::uuid AS head,
            access.digest(jsonb_build_array(left_pin,right_pin)) AS key,reason FROM ordinary
        UNION ALL
        SELECT 'identity',i.item,i.pin,NULL,NULL,i.lid,i.head,
            access.digest(jsonb_build_array('identity',i.pin,i.head)),i.reason FROM identities i
        -- An item pair with a supporter already puts this identity
        -- under review. Do not double the number of cases for that pair.
        WHERE i.reason='explicit' OR NOT EXISTS(SELECT FROM ordinary o
            WHERE (o.x=i.item AND o.right_listing=i.lid) OR (o.y=i.item AND o.left_listing=i.lid))
    ), opened AS (
        INSERT INTO catalogue.match_candidates(adoption_id,kind,left_item,left_version,right_item,right_version,
            listing_id,target_version,fingerprint,basis)
        SELECT aid,c.kind,c.x,c.left_pin,c.y,c.right_pin,c.lid,c.head,c.key,c.reason
        FROM cases c WHERE NOT EXISTS(
            SELECT FROM catalogue.match_candidates h JOIN catalogue.adoptions old USING(adoption_id)
            JOIN catalogue.resolution_decisions d USING(decision_id)
            WHERE old.catalogue_id=cid AND old.status IN ('applied','superseded')
                AND h.fingerprint=c.key AND d.action='distinct')
    )
    SELECT count(*) INTO n FROM specified s WHERE NOT EXISTS(
        SELECT FROM conflicts c WHERE c.x=s.x AND c.y=s.y);
    PERFORM access.check_input(n=0,'invalid_pair');
END $$;

CREATE FUNCTION catalogue.stage_result(x catalogue.adoptions) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT jsonb_build_object('adoption_id',x.adoption_id,'token',x.token,'revision',x.revision,
        'status',x.status,'version_id',x.version_id,'detached',x.detached,
        'selected',(SELECT count(*) FROM catalogue.adoption_members m WHERE m.adoption_id=x.adoption_id),
        'pending',(SELECT count(*) FROM catalogue.match_candidates h
            WHERE h.adoption_id=x.adoption_id AND h.decision_id IS NULL))
$$;

CREATE FUNCTION catalogue.check_machine(a catalogue.adoptions,who uuid,op text) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE dependency record;
BEGIN
    PERFORM access.authorize(access.member('egi_importer') AND a.source_id IS NOT NULL AND NOT a.detached
        AND a.actor_id=who AND EXISTS(SELECT FROM catalogue.adoption_members WHERE adoption_id=a.adoption_id)
        AND NOT EXISTS(SELECT FROM catalogue.adoption_members m WHERE m.adoption_id=a.prior
            AND NOT EXISTS(SELECT FROM catalogue.adoption_members k WHERE k.adoption_id=a.adoption_id
                AND k.item_id=m.item_id)));
    -- A readable reference alone is not an automation grant. Every live
    -- dependency must be an exact member of this selection or of another
    -- approved selection by this actor. A carried field may refer to a
    -- previous version. Verify its creator and sources without repinning it.
    FOR dependency IN
        WITH RECURSIVE selected AS (
            SELECT v.revision_id FROM catalogue.adoption_members m
                JOIN preparation.item_versions v USING(item_version) WHERE m.adoption_id=a.adoption_id
        ), needed AS MATERIALIZED (
            SELECT DISTINCT link.revision_id FROM selected s
                CROSS JOIN LATERAL cards.closure(s.revision_id) link
        ), eligible AS (
            SELECT m.item_version,p.source_id FROM catalogue.adoptions p
                JOIN catalogue.adoption_members m USING(adoption_id)
            WHERE p.catalogue_id=a.catalogue_id AND p.actor_id=who AND NOT p.detached
                AND (p.adoption_id=a.adoption_id OR
                     (p.status='applied' AND p.preparation_id<>a.preparation_id))
                AND NOT EXISTS(SELECT FROM catalogue.resolution_decisions d WHERE d.adoption_id=p.adoption_id)
        ), decisions AS (
            SELECT d.decision_id,d.revision_id,d.basis FROM cards.value_decisions d
                JOIN needed USING(revision_id) WHERE d.present
            UNION
            SELECT d.decision_id,d.revision_id,d.basis FROM decisions previous
                JOIN cards.value_decisions d ON d.decision_id=previous.basis
        ), required AS (
            SELECT v.preparation_id,i.source_id,NULL::uuid AS acquisition_id,
                (NOT i.manual AND v.origin='sync' AND v.actor_id=who AND i.head=v.item_version
                    AND e.source_id=i.source_id) IS TRUE AS clean
            FROM needed n LEFT JOIN preparation.item_versions v USING(revision_id)
                LEFT JOIN preparation.items i USING(item_id)
                LEFT JOIN eligible e USING(item_version)
            UNION
            SELECT v.preparation_id,i.source_id,NULL,v.origin='sync' AND v.actor_id=who
            FROM decisions d JOIN preparation.item_versions v USING(revision_id)
                JOIN preparation.items i USING(item_id)
            UNION
            SELECT v.preparation_id,p.source_id,(p.body->>'acquisition_id')::uuid,true
            FROM needed n JOIN preparation.item_versions v USING(revision_id)
                JOIN preparation.sync_entries e USING(item_version)
                JOIN preparation.sync_versions b USING(sync_version)
                JOIN preparation.sync_plans p USING(token)
            WHERE e.status='applied'
            UNION
            SELECT r.preparation_id,c.source_id,c.acquisition_id,true
            FROM decisions d JOIN cards.value_evidence e USING(decision_id)
                JOIN preparation.assertions f USING(assertion_id) JOIN preparation.locators l USING(locator_id)
                JOIN preparation.record_versions r USING(record_version)
                JOIN sources.acquisitions c USING(acquisition_id)
            WHERE e.relationship='supports'
        )
        SELECT * FROM required ORDER BY preparation_id,source_id,acquisition_id
    LOOP
        PERFORM access.authorize(dependency.clean AND dependency.source_id IS NOT NULL);
        PERFORM catalogue.input_access(dependency.preparation_id,who,true);
        PERFORM access.need('source',dependency.source_id,'read');
        PERFORM access.authorize(catalogue.automated(a.catalogue_id,who,dependency.source_id,op));
        IF dependency.acquisition_id IS NOT NULL THEN
            PERFORM preparation.require_acquisition(dependency.preparation_id,dependency.acquisition_id,true);
        END IF;
    END LOOP;
END $$;

CREATE FUNCTION api.adoption_stage(p_catalogue uuid,p_preparation uuid,p_version uuid,p_request uuid,
    p_expected bigint,p_pins uuid[] DEFAULT NULL,p_detach boolean DEFAULT false,p_pairs jsonb DEFAULT '[]',
    p_source uuid DEFAULT NULL) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'adopt'); prep preparation.preparations;
    old catalogue.adoptions; a catalogue.adoptions; n bigint;
    digest text:=access.digest(jsonb_build_array(p_preparation,p_version,p_expected,p_pins,p_detach,p_pairs,p_source));
BEGIN
    PERFORM catalogue.input_access(p_preparation,who,true,
        CASE WHEN p_detach AND p_pairs='[]' THEN p_catalogue END);
    SELECT * INTO prep FROM preparation.preparations WHERE preparation_id=p_preparation;
    PERFORM access.authorize(prep.intake_for IS NULL OR (prep.intake_for=p_catalogue AND NOT p_detach
        AND access.member('egi_app_editor') AND access.allowed(who,'catalogue',p_catalogue,'moderate')));
    SELECT * INTO a FROM catalogue.adoptions
        WHERE catalogue_id=p_catalogue AND actor_id=who AND request_key=p_request;
    IF FOUND THEN
        PERFORM access.check_version(a.request_digest=digest);
        IF p_pairs<>'[]' THEN PERFORM catalogue.review_inputs(a,who,true,p_pairs); END IF;
        IF NOT access.member('egi_app_editor') THEN PERFORM catalogue.check_machine(a,who,'adopt'); END IF;
        RETURN catalogue.stage_result(a);
    END IF;
    SELECT * INTO old FROM catalogue.adoptions
        WHERE catalogue_id=p_catalogue AND preparation_id=p_preparation AND status='applied';
    PERFORM access.check_version((SELECT revision=p_expected FROM catalogue.catalogues WHERE catalogue_id=p_catalogue)
        AND NOT EXISTS(SELECT FROM catalogue.adoptions WHERE catalogue_id=p_catalogue
            AND preparation_id=p_preparation AND status='pending'));
    PERFORM access.check_input(p_request IS NOT NULL AND jsonb_typeof(p_pairs)='array'
        AND (NOT p_detach OR (old.adoption_id IS NOT NULL AND NOT old.detached
            AND p_version=old.version_id AND p_pins IS NULL)),
        'invalid_adoption');
    PERFORM preparation.check_pin(p_preparation,p_version);
    INSERT INTO catalogue.adoptions(catalogue_id,preparation_id,version_id,prior,detached,status,
        revision,request_key,request_digest,actor_id,source_id)
    VALUES(p_catalogue,p_preparation,p_version,old.adoption_id,p_detach,'pending',p_expected,
        p_request,digest,who,p_source) RETURNING * INTO a;
    IF NOT p_detach THEN
        INSERT INTO catalogue.adoption_members(adoption_id,preparation_id,version_id,item_id,item_version)
            SELECT a.adoption_id,p_preparation,p_version,m.item_id,m.item_version
            FROM preparation.members m JOIN preparation.item_versions v USING(item_version)
            WHERE m.version_id=p_version AND v.state='ready' AND (p_pins IS NULL OR m.item_version=ANY(p_pins));
        GET DIAGNOSTICS n=ROW_COUNT;
        PERFORM access.check_version(p_pins IS NULL OR cardinality(p_pins)=n);
    END IF;
    IF NOT access.member('egi_app_editor') THEN
        PERFORM access.authorize(p_pairs='[]');
        PERFORM catalogue.check_machine(a,who,'adopt');
    END IF;
    PERFORM catalogue.compare(a.adoption_id,p_pairs);
    IF p_pairs<>'[]' THEN PERFORM catalogue.review_inputs(a,who,true,p_pairs); END IF;
    PERFORM catalogue.log(p_catalogue,who,'stage','Pending selection',catalogue.stage_result(a),false);
    RETURN catalogue.stage_result(a);
END $$;

CREATE FUNCTION catalogue.pending(cid uuid,aid uuid,expected uuid,who uuid,stale_ok boolean DEFAULT false)
RETURNS catalogue.adoptions LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE a catalogue.adoptions;
BEGIN
    SELECT * INTO a FROM catalogue.adoptions WHERE catalogue_id=cid AND adoption_id=aid FOR UPDATE;
    PERFORM access.check_version(FOUND AND a.status='pending' AND a.token=expected AND (stale_ok OR
        a.revision=(SELECT revision FROM catalogue.catalogues WHERE catalogue_id=cid)));
    IF NOT stale_ok THEN
        PERFORM catalogue.input_access(a.preparation_id,who,true,CASE WHEN a.detached THEN cid END);
    END IF;
    RETURN a;
END $$;

CREATE FUNCTION api.adoption_cancel(p_catalogue uuid,p_adoption uuid,p_token uuid,p_reason text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'moderate');
BEGIN
    PERFORM catalogue.pending(p_catalogue,p_adoption,p_token,who,true);
    UPDATE catalogue.adoptions SET status='cancelled' WHERE adoption_id=p_adoption;
    PERFORM catalogue.log(p_catalogue,who,'cancel',p_reason,jsonb_build_object('adoption_id',p_adoption),false);
END $$;

CREATE FUNCTION api.adoption_preview(p_catalogue uuid,p_adoption uuid,p_limit int DEFAULT 100,
    p_offset int DEFAULT 0) RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'read',false); a catalogue.adoptions; candidate boolean;
BEGIN
    SELECT * INTO a FROM catalogue.adoptions WHERE catalogue_id=p_catalogue AND adoption_id=p_adoption;
    PERFORM access.authorize(FOUND);
    PERFORM catalogue.input_access(a.preparation_id,who,false,CASE WHEN a.detached THEN p_catalogue END);
    PERFORM catalogue.review_inputs(a,who,false);
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0,'invalid_page');
    candidate:=a.revision=(SELECT revision FROM catalogue.catalogues WHERE catalogue_id=p_catalogue);
    RETURN catalogue.stage_result(a)||jsonb_build_object('current',candidate AND a.status='pending',
        'cases',coalesce((SELECT jsonb_agg(to_jsonb(x)) FROM (
            SELECT h.* FROM catalogue.match_candidates h WHERE h.adoption_id=p_adoption
                ORDER BY h.candidate_id LIMIT p_limit OFFSET p_offset) x),'[]'),
        'changes',coalesce((WITH selected AS (
            SELECT m.item_id,m.item_version FROM catalogue.adoption_members m WHERE m.adoption_id=p_adoption
        ), former AS (
            SELECT m.item_id,m.item_version FROM catalogue.adoption_members m WHERE m.adoption_id=a.prior
        ), compared AS (
            SELECT item_id,s.item_version,f.item_version AS previous,
                CASE WHEN f.item_id IS NULL THEN 'added' WHEN s.item_id IS NULL THEN 'removed'
                    WHEN s.item_version<>f.item_version THEN 'changed' ELSE 'unchanged' END AS status
            FROM selected s FULL JOIN former f USING(item_id)
        )
        SELECT jsonb_agg(to_jsonb(x)) FROM (SELECT * FROM compared WHERE status<>'unchanged'
            ORDER BY item_id LIMIT p_limit OFFSET p_offset) x),'[]'));
END $$;

-- Reasoned retention is an explicit new editorial choice for a value
-- whose cited item no longer supplies it. Historical evidence stays intact.
CREATE FUNCTION catalogue.corrected(cid uuid,who uuid,base uuid,doc jsonb,choices jsonb,
    pins uuid[],note text) RETURNS uuid LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE rev uuid; earlier uuid; affected jsonb; chosen jsonb;
BEGIN
    PERFORM access.check_input(access.has_text(note) AND jsonb_typeof(choices)='object','reason_required');
    SELECT revision_id INTO earlier FROM cards.entity_revisions
        WHERE revision_id=base AND domain='catalogue' AND resource_id=cid;
    rev:=cards.save('catalogue',cid,who,'service',earlier,doc,note);
    PERFORM access.check_input(cards.eligible(rev),'incomplete_listing');
    WITH RECURSIVE origins(field,decision_id,mode,basis) AS (
        SELECT d.field,d.decision_id,d.mode,d.basis FROM cards.value_decisions d
        JOIN cards.fields(doc) f ON f.path=d.field AND f.value=d.value
        WHERE d.revision_id=base AND NOT choices?d.field
        UNION ALL
        SELECT x.field,d.decision_id,d.mode,d.basis FROM origins x
        JOIN cards.value_decisions d ON d.decision_id=x.basis WHERE x.mode='carried'
    )
    SELECT jsonb_object_agg(o.field,jsonb_build_object('mode','authored','reason',note)) INTO affected
        FROM origins o JOIN cards.value_evidence e USING(decision_id) WHERE e.relationship='supports'
        AND e.item_version IS NOT NULL AND NOT e.item_version=ANY(pins);
    chosen:=coalesce(affected,'{}')||choices;
    -- When a simple card becomes independent, keep references for unchanged fields.
    IF base IS NOT NULL AND earlier IS NULL THEN
        SELECT coalesce(jsonb_object_agg(f.path,jsonb_build_object('mode','source','from',v.item_version,
            'reason',note)),'{}')||chosen INTO chosen
        FROM preparation.item_versions v JOIN cards.value_decisions d USING(revision_id)
        JOIN cards.fields(doc) f ON f.path=d.field AND f.value=d.value
        WHERE v.revision_id=base AND v.item_version=ANY(pins) AND NOT chosen?f.path;
    END IF;
    PERFORM cards.decide(rev,earlier,who,note,chosen,pins);
    -- Capture fields deliberately left out of a reconciliation, including
    -- fields that the new autonomous identity did not previously have.
    INSERT INTO cards.value_decisions(revision_id,field,binding_id,present,mode,actor_id,reason)
        SELECT DISTINCT rev,d.field,d.binding_id,false,'omitted',who,note
        FROM preparation.item_versions v JOIN cards.value_decisions d USING(revision_id)
        WHERE v.item_version=ANY(pins) AND d.present
            AND NOT EXISTS(SELECT FROM cards.value_decisions t WHERE t.revision_id=rev AND t.field=d.field)
        ON CONFLICT DO NOTHING;
    RETURN rev;
END $$;

-- Collapse the supporters of each current listing into one vertex.
-- Only pending comparisons can connect two vertices. An unrelated pair
-- in the same adoption is not a reason to merge disconnected groups.
CREATE FUNCTION catalogue.connected(aid uuid,items uuid[],identities uuid[]) RETURNS boolean
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH RECURSIVE vertices AS (
        SELECT p.item_id,coalesce(p.listing_id,p.item_id) AS node
        FROM catalogue.proposed(aid) p WHERE p.item_id=ANY(items)
    ), edges AS (
        SELECT a.node AS x,coalesce(b.node,h.listing_id) AS y
        FROM catalogue.match_candidates h JOIN vertices a ON a.item_id=h.left_item
        LEFT JOIN vertices b ON b.item_id=h.right_item
        WHERE h.adoption_id=aid AND h.decision_id IS NULL AND
            ((h.kind='duplicate' AND b.node IS NOT NULL) OR (h.kind='identity' AND h.listing_id=ANY(identities)))
    ), reachable(node) AS (
        SELECT node FROM vertices WHERE item_id=items[array_lower(items,1)]
        UNION
        SELECT CASE WHEN e.x=r.node THEN e.y ELSE e.x END
            FROM reachable r JOIN edges e ON e.x=r.node OR e.y=r.node
    )
    SELECT EXISTS(SELECT FROM edges) AND NOT EXISTS(SELECT node FROM vertices EXCEPT SELECT node FROM reachable)
$$;
COMMENT ON FUNCTION catalogue.connected IS 'Require one connected set of comparison cases before merging source offers with current listings.';

CREATE FUNCTION api.adoption_resolve(p_catalogue uuid,p_adoption uuid,p_token uuid,p_action text,
    p_items uuid[],p_document jsonb,p_choices jsonb,p_reason text,p_target uuid DEFAULT NULL,
    p_other_heads uuid[] DEFAULT '{}')
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'moderate'); a catalogue.adoptions;
    pins uuid[]; groups uuid[]; independent uuid[]; lid uuid; base uuid; saved uuid; pid uuid;
    verdict uuid; n int; changed int; additional uuid[];
BEGIN
    a:=catalogue.pending(p_catalogue,p_adoption,p_token,who);
    PERFORM access.check_input(p_action IN ('distinct','same','revise','retain','withdraw')
        AND access.has_text(p_reason) AND cardinality(p_items) BETWEEN 1 AND 500
        AND array_position(p_items,NULL) IS NULL,'invalid_decision');
    PERFORM access.check_input(cardinality(p_other_heads)=0 OR
        (p_action='same' AND p_target IS NOT NULL AND array_ndims(p_other_heads)=1
        AND cardinality(p_other_heads) BETWEEN 1 AND 499),'invalid_other_heads');
    SELECT count(*),coalesce(array_agg(item_version ORDER BY item_id) FILTER(WHERE active),'{}'),
        coalesce(array_agg(DISTINCT listing_id) FILTER(WHERE listing_id IS NOT NULL),'{}'),
        coalesce(array_agg(DISTINCT listing_id) FILTER(WHERE autonomous),'{}')
        INTO n,pins,groups,independent FROM catalogue.proposed(p_adoption) WHERE item_id=ANY(p_items);
    PERFORM access.check_version(n=cardinality(p_items));
    FOR pid IN SELECT DISTINCT preparation_id FROM preparation.items WHERE item_id=ANY(p_items) LOOP
        PERFORM catalogue.input_access(pid,who,false,CASE WHEN a.detached THEN p_catalogue END,
            lock_reader => true);
    END LOOP;
    IF p_action='distinct' THEN
        PERFORM access.check_input(p_document IS NULL AND p_choices='{}' AND cardinality(pins)=n
            AND ((n=2 AND p_target IS NULL) OR (n=1 AND p_target IS NOT NULL)),'distinct_pair_required');
    ELSE
        -- A retained identity can have no current supporters. The exact
        -- editorial head belongs to the review case, never to p_items.
        IF p_action='same' AND p_target IS NOT NULL AND NOT p_target=ANY(groups)
           AND EXISTS(SELECT FROM catalogue.match_candidates h JOIN catalogue.listings l USING(listing_id)
               WHERE h.adoption_id=p_adoption AND h.kind='identity' AND h.decision_id IS NULL
                   AND h.listing_id=p_target AND h.target_version=l.head AND h.left_item=ANY(p_items)) THEN
            groups:=array_append(groups,p_target);
            independent:=array_append(independent,p_target);
        END IF;
        -- No item can identify a second listing after its last support
        -- disappears. Only the exact pending heads selected by the
        -- moderator participate. Similarity alone never absorbs a listing.
        IF cardinality(p_other_heads)>0 THEN
            SELECT array_agg(DISTINCT h.listing_id) INTO additional
            FROM catalogue.match_candidates h JOIN catalogue.listings l USING(listing_id)
            WHERE h.adoption_id=p_adoption AND h.kind='identity' AND h.decision_id IS NULL
                AND h.left_item=ANY(p_items) AND h.target_version=ANY(p_other_heads)
                AND l.catalogue_id=p_catalogue AND l.head=h.target_version AND l.state='current'
                AND l.listing_id<>p_target AND NOT EXISTS(
                    SELECT FROM catalogue.offer_assignments WHERE listing_id=l.listing_id);
            PERFORM access.check_version(cardinality(additional)=cardinality(p_other_heads));
            groups:=groups||additional;
            independent:=independent||additional;
        END IF;
        PERFORM access.check_input(NOT EXISTS(SELECT FROM catalogue.offer_assignments
            WHERE catalogue_id=p_catalogue AND listing_id=ANY(groups) AND NOT item_id=ANY(p_items))
            AND NOT EXISTS(SELECT FROM catalogue.match_candidates h JOIN catalogue.resolution_decisions d
                USING(decision_id) WHERE h.adoption_id=p_adoption AND h.kind='identity'
                AND d.action='same' AND h.listing_id=ANY(groups))
            AND NOT EXISTS(SELECT FROM catalogue.resolution_decisions d JOIN catalogue.resolution_members m
                USING(decision_id) WHERE d.adoption_id=p_adoption AND d.action<>'distinct'
                AND (m.item_id=ANY(p_items) OR d.listing_id=ANY(groups))),'include_complete_group_once');
        IF p_action='same' THEN
            -- A third offer cannot silently overturn a prior distinction
            -- between the same two immutable inputs in this catalogue.
            PERFORM access.check_input(cardinality(pins)>=1 AND NOT EXISTS(
                SELECT FROM catalogue.match_candidates h JOIN catalogue.resolution_decisions d USING(decision_id)
                    JOIN catalogue.adoptions old ON old.adoption_id=h.adoption_id
                WHERE old.catalogue_id=p_catalogue AND d.action='distinct'
                    AND (old.adoption_id=p_adoption OR old.status IN ('applied','superseded'))
                    AND h.left_version=ANY(pins) AND (h.right_version=ANY(pins) OR
                        (h.kind='identity' AND h.listing_id=ANY(groups) AND h.target_version=(
                            SELECT head FROM catalogue.listings WHERE listing_id=h.listing_id)))),
                'duplicate_group_required');
            PERFORM access.check_input(catalogue.connected(p_adoption,p_items,independent),'unrelated_support');
        ELSE
            PERFORM access.check_input(cardinality(groups)=1 AND NOT EXISTS(
                SELECT FROM catalogue.proposed(p_adoption) WHERE item_id=ANY(p_items) AND listing_id IS NULL)
                AND EXISTS(SELECT FROM catalogue.match_candidates WHERE adoption_id=p_adoption
                    AND kind NOT IN ('duplicate','identity') AND decision_id IS NULL AND left_item=ANY(p_items)),
                'one_changed_group_required');
        END IF;
        IF p_action='withdraw' THEN
            PERFORM access.check_input(p_document IS NULL AND p_choices='{}' AND p_target IS NULL,'no_replacement');
            lid:=groups[1];
        ELSE
            IF cardinality(independent)>0 THEN
                lid:=coalesce(p_target,CASE WHEN cardinality(independent)=1 THEN independent[1] END);
                PERFORM access.check_input(lid=ANY(independent),'select_surviving_identity');
            ELSE
                PERFORM access.check_input(p_target IS NULL,'new_identity_required');
                lid:=gen_random_uuid();
            END IF;
            SELECT v.revision_id INTO base FROM catalogue.listings l JOIN catalogue.listing_versions v
                ON v.listing_version=l.head WHERE l.listing_id=coalesce(independent[1],groups[1])
                AND (cardinality(independent)<2 OR l.listing_id=lid);
            IF cardinality(independent)>1 OR (cardinality(groups)>1 AND cardinality(independent)=0) THEN
                SELECT v.revision_id INTO base FROM catalogue.listings l JOIN catalogue.listing_versions v
                    ON v.listing_version=l.head WHERE l.listing_id=lid;
            END IF;
            IF p_action='retain' THEN
                PERFORM access.check_input(p_document IS NULL AND p_choices='{}','retention_keeps_body');
                SELECT body INTO p_document FROM cards.entity_revisions WHERE revision_id=base;
            END IF;
            saved:=catalogue.corrected(p_catalogue,who,base,p_document,p_choices,pins,p_reason);
        END IF;
    END IF;
    INSERT INTO catalogue.resolution_decisions(adoption_id,action,listing_id,revision_id,actor_id,reason)
        VALUES(p_adoption,p_action,lid,saved,who,p_reason) RETURNING decision_id INTO verdict;
    INSERT INTO catalogue.resolution_members
        SELECT verdict,p.item_id,p.item_version,p.active,p.listing_id
        FROM catalogue.proposed(p_adoption) p WHERE p.item_id=ANY(p_items);
    UPDATE catalogue.match_candidates SET decision_id=verdict WHERE adoption_id=p_adoption
        AND decision_id IS NULL AND left_item=ANY(p_items)
        AND ((kind='duplicate' AND right_item=ANY(p_items) AND p_action IN ('same','distinct'))
            OR (kind='identity' AND ((p_action='distinct' AND listing_id=p_target)
                OR (p_action='same' AND listing_id=ANY(independent))))
            OR (kind NOT IN ('duplicate','identity') AND p_action<>'distinct'));
    GET DIAGNOSTICS changed=ROW_COUNT;
    PERFORM access.check_version(changed>0);
    UPDATE catalogue.adoptions SET token=gen_random_uuid() WHERE adoption_id=p_adoption RETURNING * INTO a;
    PERFORM catalogue.log(p_catalogue,who,'resolve',p_reason,jsonb_build_object('decision_id',verdict),false);
    RETURN catalogue.stage_result(a)||jsonb_build_object('decision_id',verdict,'listing_id',lid,'revision_id',saved);
END $$;

CREATE FUNCTION catalogue.refresh_requests(cid uuid) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    DELETE FROM i18n.translation_update_requests WHERE catalogue_id=cid;
    INSERT INTO i18n.translation_update_requests(catalogue_id,content_id)
        SELECT cid,u.content_id FROM catalogue.shared_entities x
        JOIN i18n.revision_content_links u USING(revision_id) WHERE x.catalogue_id=cid
        UNION
        SELECT cid,t.label_content_id FROM catalogue.catalogues c
        JOIN catalogue.taxonomy_adoptions a USING(configuration_id)
        JOIN taxonomy.term_revisions t USING(axis_id,release_id)
        WHERE c.catalogue_id=cid AND t.label_content_id IS NOT NULL;
END $$;

CREATE FUNCTION catalogue.install_group(cid uuid,who uuid,lid uuid,rev uuid,pins uuid[],former uuid[],note text)
RETURNS uuid LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE version uuid:=gen_random_uuid(); old uuid;
BEGIN
    SELECT head INTO old FROM catalogue.listings WHERE catalogue_id=cid AND listing_id=lid AND state='current';
    IF rev IS NULL THEN
        PERFORM access.check_version(old IS NOT NULL);
        INSERT INTO catalogue.exclusions(catalogue_id,item_id,listing_id,actor_id,reason)
            SELECT cid,item_id,lid,who,note FROM catalogue.offer_assignments WHERE listing_id=lid;
        DELETE FROM catalogue.offer_assignments WHERE listing_id=lid;
        UPDATE catalogue.listings SET state='withdrawn' WHERE listing_id=lid;
        RETURN old;
    END IF;
    IF old IS NULL THEN
        INSERT INTO catalogue.listings(listing_id,catalogue_id,head) VALUES(lid,cid,version);
    ELSE
        UPDATE catalogue.listings SET head=version WHERE listing_id=lid;
    END IF;
    INSERT INTO catalogue.listing_versions(listing_version,listing_id,prior,revision_id,actor_id,reason)
        VALUES(version,lid,old,rev,who,note);
    INSERT INTO catalogue.support SELECT version,preparation_id,item_id,item_version
        FROM preparation.item_versions WHERE item_version=ANY(pins);
    DELETE FROM catalogue.offer_assignments WHERE catalogue_id=cid AND listing_id=ANY(former);
    INSERT INTO catalogue.offer_assignments SELECT cid,item_id,lid FROM catalogue.support WHERE listing_version=version;
    UPDATE catalogue.listings SET state='superseded'
        WHERE catalogue_id=cid AND listing_id=ANY(former) AND listing_id<>lid;
    INSERT INTO catalogue.identity_aliases(catalogue_id,old_id,listing_id,actor_id,reason)
        SELECT cid,x,lid,who,note FROM unnest(former) x WHERE x<>lid;
    RETURN version;
END $$;

-- Keep the common case set-based. One item always has one current assignment,
-- even when an autonomous listing has several sources.
CREATE FUNCTION catalogue.advance_simple(a catalogue.adoptions,who uuid,note text)
RETURNS void LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    WITH work AS MATERIALIZED (
        SELECT m.item_id,m.item_version,v.revision_id,gen_random_uuid() AS version,
            coalesce(l.listing_id,gen_random_uuid()) AS lid,l.head AS previous
        FROM catalogue.adoption_members m JOIN preparation.item_versions v USING(item_version)
        JOIN cards.service_revisions r ON r.revision_id=v.revision_id
        LEFT JOIN catalogue.offer_assignments o ON o.catalogue_id=a.catalogue_id AND o.item_id=m.item_id
        LEFT JOIN catalogue.listings l ON l.listing_id=o.listing_id
        LEFT JOIN catalogue.support s ON s.listing_version=l.head AND s.item_id=m.item_id
        WHERE m.adoption_id=a.adoption_id AND (l.listing_id IS NULL OR
            (l.anchor IS NOT NULL AND m.item_version<>s.item_version))
            AND NOT EXISTS(SELECT FROM catalogue.exclusions e WHERE e.catalogue_id=a.catalogue_id
                AND e.item_id=m.item_id)
    ), opened AS (
        INSERT INTO catalogue.listings(listing_id,catalogue_id,anchor,head)
            SELECT lid,a.catalogue_id,item_id,version FROM work WHERE previous IS NULL RETURNING listing_id
    ), moved AS (
        UPDATE catalogue.listings l SET head=w.version FROM work w
            WHERE l.listing_id=w.lid AND w.previous IS NOT NULL RETURNING l.listing_id
    ), pinned AS (
        INSERT INTO catalogue.listing_versions(listing_version,listing_id,prior,revision_id,actor_id,reason)
            SELECT version,lid,previous,revision_id,who,note FROM work RETURNING listing_version
    ), linked AS (
        INSERT INTO catalogue.support SELECT version,a.preparation_id,item_id,item_version FROM work
    )
    INSERT INTO catalogue.offer_assignments SELECT a.catalogue_id,item_id,lid FROM work WHERE previous IS NULL;
END $$;

CREATE FUNCTION api.adoption_apply(p_catalogue uuid,p_adoption uuid,p_token uuid,p_reason text)
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'adopt'); a catalogue.adoptions; decision record;
BEGIN
    a:=catalogue.pending(p_catalogue,p_adoption,p_token,who);
    PERFORM access.check_input(access.has_text(p_reason),'reason_required');
    IF NOT access.member('egi_app_editor') THEN
        PERFORM catalogue.check_machine(a,who,'adopt');
        PERFORM access.authorize(a.actor_id=who AND NOT EXISTS(SELECT FROM catalogue.resolution_decisions
            WHERE adoption_id=p_adoption));
    ELSIF EXISTS(SELECT FROM catalogue.match_candidates WHERE adoption_id=p_adoption)
        OR EXISTS(SELECT FROM catalogue.catalogues WHERE catalogue_id=p_catalogue AND intake_id=a.preparation_id)
    THEN
        PERFORM access.need('catalogue',p_catalogue,'moderate');
        PERFORM catalogue.review_inputs(a,who,true);
    END IF;
    PERFORM access.check_version(NOT EXISTS(SELECT FROM catalogue.match_candidates
        WHERE adoption_id=p_adoption AND decision_id IS NULL));
    FOR decision IN
        SELECT d.*,coalesce(array_agg(m.item_version) FILTER(WHERE m.active),'{}') AS pins,
            ARRAY(SELECT r.previous_listing FROM catalogue.resolution_members r
                    WHERE r.decision_id=d.decision_id AND r.previous_listing IS NOT NULL
                UNION
                SELECT h.listing_id FROM catalogue.match_candidates h
                    WHERE h.adoption_id=p_adoption AND h.decision_id=d.decision_id AND h.kind='identity') AS former
        FROM catalogue.resolution_decisions d JOIN catalogue.resolution_members m USING(decision_id)
        WHERE d.adoption_id=p_adoption AND d.action<>'distinct' GROUP BY d.decision_id
    LOOP
        PERFORM catalogue.install_group(p_catalogue,decision.actor_id,decision.listing_id,decision.revision_id,
            decision.pins,decision.former,decision.reason);
    END LOOP;
    PERFORM catalogue.advance_simple(a,who,p_reason);
    UPDATE catalogue.adoptions SET status='superseded' WHERE adoption_id=a.prior;
    UPDATE catalogue.adoptions SET status='applied',applied_at=clock_timestamp() WHERE adoption_id=p_adoption;
    PERFORM catalogue.refresh_requests(p_catalogue);
    RETURN catalogue.log(p_catalogue,who,'apply',p_reason,jsonb_build_object('adoption_id',p_adoption));
END $$;

CREATE FUNCTION api.revise_listing(p_catalogue uuid,p_listing uuid,p_expected uuid,p_document jsonb,
    p_choices jsonb,p_reason text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'moderate'); lid uuid;
    base uuid; saved uuid; pins uuid[]; version uuid; n bigint;
BEGIN
    SELECT CASE WHEN l.anchor IS NULL THEN l.listing_id ELSE gen_random_uuid() END,v.revision_id INTO lid,base
        FROM catalogue.listings l JOIN catalogue.listing_versions v ON v.listing_version=l.head
        WHERE l.catalogue_id=p_catalogue AND l.listing_id=p_listing AND l.head=p_expected AND l.state='current';
    PERFORM access.check_version(FOUND);
    SELECT coalesce(array_agg(item_version),'{}') INTO pins FROM catalogue.support WHERE listing_version=p_expected;
    saved:=catalogue.corrected(p_catalogue,who,base,p_document,p_choices,pins,p_reason);
    version:=catalogue.install_group(p_catalogue,who,lid,saved,pins,ARRAY[p_listing],p_reason);
    PERFORM catalogue.refresh_requests(p_catalogue);
    n:=catalogue.log(p_catalogue,who,'revise',p_reason,jsonb_build_object('listing_id',lid,'version',version));
    RETURN jsonb_build_object('listing_id',lid,'listing_version',version,'revision_id',saved,'revision',n);
END $$;

CREATE FUNCTION api.catalogue_overview(p_catalogue uuid) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'read',false);
BEGIN
    RETURN (SELECT to_jsonb(c)-'request_key'-'request_digest'||jsonb_build_object(
        'adoptions',coalesce((SELECT jsonb_agg(catalogue.stage_result(a)||jsonb_build_object(
            'preparation_id',a.preparation_id) ORDER BY a.created_at,a.adoption_id)
            FROM catalogue.adoptions a WHERE a.catalogue_id=c.catalogue_id AND a.status IN ('applied','pending')
                AND access.allowed(who,'preparation',a.preparation_id,'read')),'[]'),
        'territories',coalesce((SELECT jsonb_agg(to_jsonb(t) ORDER BY territory_id)
            FROM catalogue.territories t WHERE t.configuration_id=c.configuration_id),'[]'),
        'languages',coalesce((SELECT jsonb_agg(language ORDER BY priority)
            FROM catalogue.language_priorities WHERE configuration_id=c.configuration_id),'[]'),
        'axes',coalesce((SELECT jsonb_agg(to_jsonb(a) ORDER BY axis_id,valid_from)
            FROM catalogue.taxonomy_adoptions a WHERE a.configuration_id=c.configuration_id),'[]'))
        FROM catalogue.catalogues c WHERE catalogue_id=p_catalogue);
END $$;

CREATE FUNCTION api.catalogue_history(p_catalogue uuid,p_before bigint DEFAULT NULL,p_limit int DEFAULT 100)
RETURNS SETOF jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'moderate',false);
BEGIN
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500,'invalid_page');
    RETURN QUERY SELECT CASE WHEN x.action='stage' AND NOT EXISTS(
        SELECT FROM catalogue.adoptions a WHERE a.adoption_id=(x.details->>'adoption_id')::uuid
            AND preparation.live(a.preparation_id)
            AND access.allowed(who,'preparation',a.preparation_id,'read'))
        THEN jsonb_set(to_jsonb(x),'{details}','{}') ELSE to_jsonb(x) END
        FROM catalogue.events x WHERE x.catalogue_id=p_catalogue
        AND (p_before IS NULL OR x.event_id<p_before) ORDER BY x.event_id DESC LIMIT p_limit;
END $$;

GRANT EXECUTE ON FUNCTION api.catalogue_create,api.catalogue_settings,api.automation_grant,api.adoption_cancel,
    api.adoption_resolve,api.revise_listing,api.catalogue_history TO egi_app_editor;
GRANT EXECUTE ON FUNCTION api.adoption_stage,api.adoption_preview,api.adoption_apply,api.catalogue_overview
    TO egi_app_editor,egi_importer;

COMMENT ON FUNCTION api.catalogue_create IS 'Create an empty catalogue with its protected intake and first empty adoption.';
COMMENT ON FUNCTION api.catalogue_settings IS 'Replace the pinned language, vocabulary and territory choices against a working revision.';
COMMENT ON FUNCTION api.automation_grant IS 'Version a source, actor, operation and area authorization for clean changes.';
COMMENT ON FUNCTION api.adoption_stage IS 'Compare a frozen selection with existing catalogue assignments, returning a token and counts.';
COMMENT ON FUNCTION api.adoption_cancel IS 'Retire a pending comparison, preserving all decisions and earlier assignments.';
COMMENT ON FUNCTION api.adoption_preview IS 'Inspect one selected comparison page including proposed changes and unresolved pairs.';
COMMENT ON FUNCTION api.adoption_resolve IS 'Reconcile a complete selection, explicitly pinning any additional unsupported identities. Return the next comparison token.';
COMMENT ON FUNCTION api.adoption_apply IS 'Install a complete checked selection in the working catalogue without changing public data.';
COMMENT ON FUNCTION api.revise_listing IS 'Save an independent editorial correction against an expected listing version.';
COMMENT ON FUNCTION api.catalogue_overview IS 'Show the authorized working selection, coverage, priorities, permissions-filtered inputs and counters.';
COMMENT ON FUNCTION api.catalogue_history IS 'Page attributed working events by descending event key.';
COMMENT ON TABLE catalogue.catalogues IS 'One local editorial boundary, its intake and independent working and public pointers.';
COMMENT ON COLUMN catalogue.catalogues.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN catalogue.catalogues.slug IS 'Stable human-readable key unique across catalogues.';
COMMENT ON COLUMN catalogue.catalogues.title IS 'Display title of the catalogue shown to its readers.';
COMMENT ON COLUMN catalogue.catalogues.created_by IS 'Actor who created the catalogue and its intake preparation.';
COMMENT ON COLUMN catalogue.catalogues.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN catalogue.catalogues.request_key IS 'Caller-assigned retry identifier within the actor and target.';
COMMENT ON COLUMN catalogue.catalogues.request_digest IS 'Canonical input digest checked against a retried request.';
COMMENT ON COLUMN catalogue.catalogues.intake_id IS 'Protected private preparation for reports about new services.';
COMMENT ON COLUMN catalogue.catalogues.configuration_id IS 'Current configuration, including territory revisions, languages and taxonomy editions.';
COMMENT ON COLUMN catalogue.catalogues.revision IS 'Working catalogue revision. Applying a selection or changing settings advances this counter.';
COMMENT ON COLUMN catalogue.catalogues.public_sequence IS 'Monotonic catalogue cache generation, including late restrictions.';
COMMENT ON COLUMN catalogue.catalogues.policy_version IS 'Local policy counter for consumer cache keys.';
COMMENT ON COLUMN catalogue.catalogues.active_release IS 'Currently visible immutable release, null before the first activation.';
COMMENT ON COLUMN catalogue.catalogues.enabled IS 'Whether this catalogue may participate in normal operations. Restore can quarantine it.';
COMMENT ON TABLE catalogue.configurations IS 'Territory, language and vocabulary selection authored at one point in time.';
COMMENT ON COLUMN catalogue.configurations.configuration_id IS 'Identifier of an immutable catalogue settings selection.';
COMMENT ON COLUMN catalogue.configurations.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN catalogue.configurations.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN catalogue.configurations.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN catalogue.configurations.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE catalogue.territories IS 'One exact coverage boundary for a catalogue configuration.';
COMMENT ON COLUMN catalogue.territories.configuration_id IS 'Settings selection pinning this exact territorial revision.';
COMMENT ON COLUMN catalogue.territories.territory_id IS 'Stable geographic area. Its boundary is versioned independently.';
COMMENT ON COLUMN catalogue.territories.revision_id IS 'Exact territorial boundary revision selected in the catalogue configuration.';
COMMENT ON TABLE catalogue.language_priorities IS 'One language priority in a pinned configuration.';
COMMENT ON COLUMN catalogue.language_priorities.configuration_id IS 'Catalogue configuration owning this language preference order.';
COMMENT ON COLUMN catalogue.language_priorities.language IS 'Registered language code for the wording.';
COMMENT ON COLUMN catalogue.language_priorities.priority IS 'Position starting at one. Lower values take precedence.';
COMMENT ON TABLE catalogue.taxonomy_adoptions IS 'Selected axis release during a half-open date interval for one configuration.';
COMMENT ON COLUMN catalogue.taxonomy_adoptions.configuration_id IS 'Catalogue configuration using this vocabulary edition for the named axis.';
COMMENT ON COLUMN catalogue.taxonomy_adoptions.axis_id IS 'Exact classification dimension within a vocabulary.';
COMMENT ON COLUMN catalogue.taxonomy_adoptions.release_id IS 'Immutable vocabulary edition.';
COMMENT ON COLUMN catalogue.taxonomy_adoptions.valid_from IS 'Inclusive first effective date. Null for an open start.';
COMMENT ON COLUMN catalogue.taxonomy_adoptions.valid_to IS 'Exclusive upper date. Null for an open end.';
COMMENT ON TABLE catalogue.adoptions IS 'Versioned selection from one preparation into one catalogue. Keep old and rejected choices.';
COMMENT ON COLUMN catalogue.adoptions.adoption_id IS 'Immutable identity of a particular version and subset selection.';
COMMENT ON COLUMN catalogue.adoptions.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN catalogue.adoptions.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN catalogue.adoptions.version_id IS 'Exact frozen selection of item versions within a workspace.';
COMMENT ON COLUMN catalogue.adoptions.prior IS 'Previously applied adoption for this pair, absent on first selection.';
COMMENT ON COLUMN catalogue.adoptions.detached IS 'True for an explicit empty replacement retaining the prior version reference.';
COMMENT ON COLUMN catalogue.adoptions.status IS 'Selection state. One applied selection and at most one candidate per pair.';
COMMENT ON COLUMN catalogue.adoptions.revision IS 'Working catalogue counter captured at staging.';
COMMENT ON COLUMN catalogue.adoptions.token IS 'Comparison token rotated after every decision.';
COMMENT ON COLUMN catalogue.adoptions.request_key IS 'Caller-assigned retry identifier within the actor and target.';
COMMENT ON COLUMN catalogue.adoptions.request_digest IS 'Canonical input digest checked against a retried request.';
COMMENT ON COLUMN catalogue.adoptions.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN catalogue.adoptions.source_id IS 'Source authorized to automate, absent for ordinary manual work.';
COMMENT ON COLUMN catalogue.adoptions.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN catalogue.adoptions.applied_at IS 'Successful selection time, absent while pending or cancelled.';
COMMENT ON TABLE catalogue.adoption_members IS 'One ready member from the selected version, including non-service records.';
COMMENT ON COLUMN catalogue.adoption_members.adoption_id IS 'Immutable identity of a particular version and subset selection.';
COMMENT ON COLUMN catalogue.adoption_members.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN catalogue.adoption_members.version_id IS 'Exact frozen selection of item versions within a workspace.';
COMMENT ON COLUMN catalogue.adoption_members.item_id IS 'Stable identity of the related preparation item.';
COMMENT ON COLUMN catalogue.adoption_members.item_version IS 'Immutable exact version of a source item.';
COMMENT ON TABLE catalogue.listings IS 'Stable identity for one offer in one catalogue. Autonomous listings outlive their inputs.';
COMMENT ON COLUMN catalogue.listings.listing_id IS 'Catalogue-local identity with its own selection history.';
COMMENT ON COLUMN catalogue.listings.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN catalogue.listings.anchor IS 'Source item for a simple listing. Null for an autonomous identity.';
COMMENT ON COLUMN catalogue.listings.state IS 'Current working assignment, superseded alias or reviewed withdrawal.';
COMMENT ON COLUMN catalogue.listings.head IS 'Exact working listing version. Old releases have their own pins.';
COMMENT ON COLUMN catalogue.listings.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE catalogue.listing_versions IS 'Immutable service revision selected for one version of a listing.';
COMMENT ON COLUMN catalogue.listing_versions.listing_version IS 'Exact listing revision identifier.';
COMMENT ON COLUMN catalogue.listing_versions.listing_id IS 'Catalogue-local identity with its own selection history.';
COMMENT ON COLUMN catalogue.listing_versions.prior IS 'Prior version of this listing or null on creation.';
COMMENT ON COLUMN catalogue.listing_versions.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN catalogue.listing_versions.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN catalogue.listing_versions.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN catalogue.listing_versions.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE catalogue.support IS 'One contributing item version for a listing version. Sources have equal standing.';
COMMENT ON COLUMN catalogue.support.listing_version IS 'Exact listing revision identifier.';
COMMENT ON COLUMN catalogue.support.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN catalogue.support.item_id IS 'Stable identity of the related preparation item.';
COMMENT ON COLUMN catalogue.support.item_version IS 'Immutable exact version of a source item.';
COMMENT ON TABLE catalogue.offer_assignments IS 'Unique current catalogue destination for one source item.';
COMMENT ON COLUMN catalogue.offer_assignments.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN catalogue.offer_assignments.item_id IS 'Stable identity of the related preparation item.';
COMMENT ON COLUMN catalogue.offer_assignments.listing_id IS 'Catalogue-local identity with its own selection history.';
COMMENT ON TABLE catalogue.identity_aliases IS 'One reviewed link from an earlier listing to its replacement in the same catalogue.';
COMMENT ON COLUMN catalogue.identity_aliases.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN catalogue.identity_aliases.old_id IS 'Superseded local listing retained for existing links.';
COMMENT ON COLUMN catalogue.identity_aliases.listing_id IS 'Catalogue-local identity with its own selection history.';
COMMENT ON COLUMN catalogue.identity_aliases.actor_id IS 'Actor responsible for the identity replacement.';
COMMENT ON COLUMN catalogue.identity_aliases.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN catalogue.identity_aliases.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE catalogue.resolution_decisions IS 'Moderator decision on the exact candidate set, kept even after cancellation.';
COMMENT ON COLUMN catalogue.resolution_decisions.decision_id IS 'Attributed resolution of one group of matches or changes.';
COMMENT ON COLUMN catalogue.resolution_decisions.adoption_id IS 'Immutable identity of a particular version and subset selection.';
COMMENT ON COLUMN catalogue.resolution_decisions.action IS 'Review outcome for a candidate group, such as a match, distinction, retention or withdrawal.';
COMMENT ON COLUMN catalogue.resolution_decisions.listing_id IS 'Future identity, not yet installed. Distinct pairs do not have one.';
COMMENT ON COLUMN catalogue.resolution_decisions.revision_id IS 'Optional staged replacement. Distinct and withdrawal choices have none.';
COMMENT ON COLUMN catalogue.resolution_decisions.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN catalogue.resolution_decisions.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN catalogue.resolution_decisions.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE catalogue.resolution_members IS 'One included or removed comparison item at decision time.';
COMMENT ON COLUMN catalogue.resolution_members.decision_id IS 'Resolution that reviewed this input and its prior assignment.';
COMMENT ON COLUMN catalogue.resolution_members.item_id IS 'Stable identity of the related preparation item.';
COMMENT ON COLUMN catalogue.resolution_members.item_version IS 'Immutable exact version of a source item.';
COMMENT ON COLUMN catalogue.resolution_members.active IS 'False for an input that the proposed selection removes.';
COMMENT ON COLUMN catalogue.resolution_members.previous_listing IS 'Existing working assignment, absent for a new offer.';
COMMENT ON TABLE catalogue.match_candidates IS 'Required review of a possible duplicate, missing input, changed source or lost site.';
COMMENT ON COLUMN catalogue.match_candidates.candidate_id IS 'Review case identifier within a pending comparison.';
COMMENT ON COLUMN catalogue.match_candidates.adoption_id IS 'Immutable identity of a particular version and subset selection.';
COMMENT ON COLUMN catalogue.match_candidates.kind IS 'Duplicate item pair, editorial identity match, changed support, missing input or disputed site loss.';
COMMENT ON COLUMN catalogue.match_candidates.left_item IS 'First stable preparation item in the comparison.';
COMMENT ON COLUMN catalogue.match_candidates.left_version IS 'Exact item version on the first side.';
COMMENT ON COLUMN catalogue.match_candidates.right_item IS 'Second item when comparing two offers, otherwise absent.';
COMMENT ON COLUMN catalogue.match_candidates.right_version IS 'Exact item version on the optional second side.';
COMMENT ON COLUMN catalogue.match_candidates.listing_id IS 'Current listing for an editorial comparison, change or loss. Null for an item pair.';
COMMENT ON COLUMN catalogue.match_candidates.target_version IS 'Exact editorial listing version compared with the left item. Null for item comparisons and support changes.';
COMMENT ON COLUMN catalogue.match_candidates.fingerprint IS 'Comparison digest over exact input pins.';
COMMENT ON COLUMN catalogue.match_candidates.basis IS 'Trigger such as a matching name, lost site or reported pair.';
COMMENT ON COLUMN catalogue.match_candidates.decision_id IS 'Applied reasoning for this comparison, absent until reviewed.';
COMMENT ON TABLE catalogue.exclusions IS 'Explicit withdrawal prevents an import from restoring an offer without review.';
COMMENT ON COLUMN catalogue.exclusions.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN catalogue.exclusions.item_id IS 'Stable identity of the related preparation item.';
COMMENT ON COLUMN catalogue.exclusions.listing_id IS 'Catalogue-local identity with its own selection history.';
COMMENT ON COLUMN catalogue.exclusions.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN catalogue.exclusions.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN catalogue.exclusions.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE catalogue.events IS 'Attributed decisions in the catalogue, including staging, cancellation and settings.';
COMMENT ON COLUMN catalogue.events.event_id IS 'Local sequence for ordering. Gaps are allowed.';
COMMENT ON COLUMN catalogue.events.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN catalogue.events.actor_id IS 'Human or service actor responsible for this event.';
COMMENT ON COLUMN catalogue.events.action IS 'Recorded operation on the subject.';
COMMENT ON COLUMN catalogue.events.revision IS 'Catalogue revision when recorded, shared by pending events.';
COMMENT ON COLUMN catalogue.events.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN catalogue.events.details IS 'Additional event facts. Never store credentials.';
COMMENT ON COLUMN catalogue.events.created_at IS 'Time the row was recorded, as an absolute instant.';

COMMENT ON FUNCTION catalogue.advance_simple IS 'Update eligible simple listings while preserving reviewed identity and withdrawal decisions.';
COMMENT ON FUNCTION catalogue.authorize IS 'Require a capability on an enabled catalogue and lock it when writing.';
COMMENT ON FUNCTION catalogue.automated IS 'Check scoped machine delegation for the requested source and operation.';
COMMENT ON FUNCTION catalogue.check_machine IS 'Verify explicit automation rights and selection eligibility for this adoption.';
COMMENT ON FUNCTION catalogue.compare IS 'Identify unresolved duplicates inside the proposed selection, respecting earlier exact decisions.';
COMMENT ON FUNCTION catalogue.corrected IS 'Save an independently authored service revision with decisions and exact supporting inputs.';
COMMENT ON FUNCTION catalogue.coverage IS 'Require authorized territory references and retain the boundaries for a catalogue configuration.';
COMMENT ON FUNCTION catalogue.input_access IS 'Require current preparation rights. Only an authorized detachment may refer to a closed selection.';
COMMENT ON FUNCTION catalogue.review_inputs IS 'Recheck rights to compared items and recorded supporters before displaying or installing a decision.';
COMMENT ON FUNCTION catalogue.install_group IS 'Install a resolved listing version, preserve its support and record predecessor aliases.';
COMMENT ON FUNCTION catalogue.log IS 'Append a local attributed event and optionally advance the working revision.';
COMMENT ON FUNCTION catalogue.pairable IS 'Guard against an unbounded pairwise comparison of an ambiguous group.';
COMMENT ON FUNCTION catalogue.pending IS 'Lock a staged adoption and require the expected token and authorized actor.';
COMMENT ON FUNCTION catalogue.proposed IS 'Combine the staged selection with the unaffected inputs for this catalogue only.';
COMMENT ON FUNCTION catalogue.refresh_requests IS 'Rebuild outstanding translation targets from the catalogue’s selected revision closure.';
COMMENT ON FUNCTION catalogue.stage_result IS 'Return the current comparison token, selected member count and unresolved work for an adoption.';

COMMIT;
