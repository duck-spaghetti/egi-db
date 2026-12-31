CREATE TABLE geo.position_jobs (
    job_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    domain text NOT NULL CHECK(domain IN ('preparation','catalogue')),
    resource_id uuid NOT NULL,
    target_id uuid NOT NULL,
    target_version uuid NOT NULL,
    binding_id uuid,
    binding_version uuid,
    location_revision uuid NOT NULL,
    address_id uuid NOT NULL,
    method text NOT NULL CHECK(access.has_text(method)),
    snapshot_id uuid REFERENCES geo.address_builds,
    input_digest text NOT NULL,
    request_key uuid NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    expires_at timestamptz NOT NULL DEFAULT clock_timestamp()+interval '24 hours',
    UNIQUE (actor_id,request_key),
    FOREIGN KEY (domain,resource_id) REFERENCES access.scopes(kind,id),
    FOREIGN KEY (location_revision,address_id) REFERENCES cards.addresses,
    CHECK ((binding_id IS NULL)=(binding_version IS NULL))
);
CREATE INDEX target_positions ON geo.position_jobs(domain,resource_id,target_id,location_revision,binding_version);
CREATE TABLE geo.observations (
    observation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    job_id uuid UNIQUE NOT NULL REFERENCES geo.position_jobs,
    point public.geometry(Point,4326),
    accuracy text NOT NULL CHECK(accuracy IN ('entrance','street','approximate','manual','no_match')),
    attribution text NOT NULL CHECK(access.has_text(attribution)),
    confidence numeric CHECK(confidence BETWEEN 0 AND 1),
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    CHECK ((point IS NULL)=(accuracy='no_match'))
);
CREATE TABLE geo.geocoding_cache (
    domain text NOT NULL,
    resource_id uuid NOT NULL,
    input_digest text NOT NULL,
    observation_id uuid NOT NULL REFERENCES geo.observations,
    expires_at timestamptz NOT NULL,
    PRIMARY KEY (domain,resource_id,input_digest),
    FOREIGN KEY (domain,resource_id) REFERENCES access.scopes(kind,id)
);
CREATE TABLE geo.reviews (
    review_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    observation_id uuid UNIQUE NOT NULL REFERENCES geo.observations,
    actor_id uuid NOT NULL REFERENCES access.actors,
    approved boolean NOT NULL,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    sequence bigint GENERATED ALWAYS AS IDENTITY UNIQUE
);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON geo.observations FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON geo.reviews FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TABLE geo.service_coverage (
    membership_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    catalogue_id uuid NOT NULL,
    listing_id uuid NOT NULL,
    listing_version uuid NOT NULL,
    territory_id uuid NOT NULL,
    revision_id uuid NOT NULL,
    eligible boolean NOT NULL,
    explanation text NOT NULL CHECK(access.has_text(explanation)),
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    sequence bigint GENERATED ALWAYS AS IDENTITY UNIQUE,
    FOREIGN KEY (catalogue_id,listing_id) REFERENCES catalogue.listings(catalogue_id,listing_id),
    FOREIGN KEY (listing_id,listing_version) REFERENCES catalogue.listing_versions(listing_id,listing_version),
    FOREIGN KEY (territory_id,revision_id) REFERENCES geo.territory_revisions(territory_id,revision_id)
);
CREATE INDEX coverage_lookup ON geo.service_coverage(listing_version,territory_id,revision_id,sequence DESC);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON geo.service_coverage FOR EACH ROW EXECUTE FUNCTION access.immutable();
