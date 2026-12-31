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
