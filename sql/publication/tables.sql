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
