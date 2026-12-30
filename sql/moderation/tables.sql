-- One receipt and one outcome can be visible in several inboxes. Details
-- identifying a submitter are kept apart from both the offer and its review.
CREATE TABLE catalogue.intake_settings (
    catalogue_id uuid PRIMARY KEY REFERENCES catalogue.catalogues,
    enabled boolean NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    changed_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TABLE catalogue.reports (
    report_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    actor_id uuid NOT NULL REFERENCES access.actors,
    request_key uuid NOT NULL,
    request_digest text NOT NULL,
    kind text NOT NULL CHECK(kind IN ('new_service','listing','preparation','source_change','sync_gap','comparison')),
    catalogue_id uuid REFERENCES catalogue.catalogues,
    preparation_id uuid REFERENCES preparation.preparations,
    listing_id uuid,
    listing_version uuid,
    binding_id uuid,
    item_id uuid REFERENCES preparation.items,
    item_version uuid REFERENCES preparation.item_versions,
    candidate_id uuid UNIQUE REFERENCES catalogue.match_candidates,
    sync_version uuid REFERENCES preparation.sync_versions,
    point public.geometry(Point,4326),
    revision bigint NOT NULL DEFAULT 0,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (actor_id,request_key),
    FOREIGN KEY (catalogue_id,listing_id) REFERENCES catalogue.listings(catalogue_id,listing_id),
    FOREIGN KEY (listing_id,listing_version) REFERENCES catalogue.listing_versions(listing_id,listing_version),
    CHECK (num_nonnulls(catalogue_id,preparation_id)=1),
    CHECK ((listing_id IS NULL)=(listing_version IS NULL))
);
CREATE INDEX report_inbox ON catalogue.reports(catalogue_id,created_at,report_id);
CREATE INDEX private_reports ON catalogue.reports(preparation_id,item_id,created_at);
CREATE INDEX support_changes ON catalogue.reports(catalogue_id,listing_id,item_version) WHERE kind='source_change';
CREATE TABLE catalogue.submissions (
    report_id uuid PRIMARY KEY REFERENCES catalogue.reports,
    details jsonb NOT NULL CHECK(jsonb_typeof(details)='object' AND octet_length(details::text)<=8192),
    expires_at timestamptz NOT NULL DEFAULT clock_timestamp()+interval '90 days'
);
CREATE TABLE catalogue.entries (
    entry_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    report_id uuid NOT NULL REFERENCES catalogue.reports,
    ordinal integer NOT NULL CHECK(ordinal>0),
    body jsonb NOT NULL CHECK(jsonb_typeof(body)='object' AND octet_length(body::text)<=131072),
    state text NOT NULL DEFAULT 'open' CHECK(state IN ('open','deferred','dismissed','accepted','resolved')),
    accepted_version uuid REFERENCES preparation.item_versions,
    UNIQUE (report_id,ordinal)
);
CREATE INDEX review_by_version ON catalogue.entries(accepted_version) WHERE accepted_version IS NOT NULL;
CREATE TABLE catalogue.assignments (
    assignment_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    report_id uuid NOT NULL REFERENCES catalogue.reports,
    revision bigint NOT NULL,
    territory_id uuid,
    revision_id uuid,
    assigned_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    retired_at timestamptz,
    FOREIGN KEY (territory_id,revision_id) REFERENCES geo.territory_revisions(territory_id,revision_id),
    CHECK ((territory_id IS NULL)=(revision_id IS NULL))
);
CREATE UNIQUE INDEX one_route ON catalogue.assignments(report_id,territory_id) NULLS NOT DISTINCT
    WHERE retired_at IS NULL;
CREATE INDEX current_inbox ON catalogue.assignments(territory_id,report_id) WHERE retired_at IS NULL;
CREATE TABLE catalogue.decisions (
    decision_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    report_id uuid NOT NULL REFERENCES catalogue.reports,
    entry_id uuid REFERENCES catalogue.entries,
    revision bigint NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    action text NOT NULL CHECK(action IN ('defer','resume','dismiss','accept','resolve','reopen','relocate',
        'correction','applied','cancelled')),
    reason text NOT NULL CHECK(access.has_text(reason)),
    details jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (report_id,revision)
);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.decisions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TABLE catalogue.corrections (
    decision_id uuid PRIMARY KEY REFERENCES catalogue.decisions,
    listing_version uuid REFERENCES catalogue.listing_versions,
    item_version uuid REFERENCES preparation.item_versions,
    CHECK(num_nonnulls(listing_version,item_version)=1)
);
CREATE TABLE catalogue.active_targets (
    catalogue_id uuid NOT NULL,
    listing_id uuid NOT NULL,
    listing_version uuid NOT NULL,
    PRIMARY KEY (catalogue_id,listing_id),
    FOREIGN KEY (catalogue_id,listing_id) REFERENCES catalogue.listings(catalogue_id,listing_id),
    FOREIGN KEY (listing_id,listing_version) REFERENCES catalogue.listing_versions(listing_id,listing_version)
);
CREATE TABLE catalogue.verifications (
    verification_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    listing_version uuid NOT NULL REFERENCES catalogue.listing_versions,
    status text NOT NULL CHECK(status IN ('verified','unknown','disputed','withdrawn')),
    actor_id uuid NOT NULL REFERENCES access.actors,
    method text NOT NULL CHECK(access.has_text(method)),
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    valid_until timestamptz,
    sequence bigint GENERATED ALWAYS AS IDENTITY UNIQUE,
    CHECK (valid_until IS NULL OR valid_until>created_at)
);
CREATE INDEX last_verification ON catalogue.verifications(listing_version,sequence DESC);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.verifications
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TABLE catalogue.moderation_withdrawals (
    withdrawal_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    catalogue_id uuid NOT NULL,
    listing_id uuid NOT NULL,
    listing_version uuid NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    reinstated_by uuid REFERENCES access.actors,
    reinstated_at timestamptz,
    reinstatement_reason text,
    CHECK ((reinstated_at IS NULL AND reinstated_by IS NULL AND reinstatement_reason IS NULL)
        OR (reinstated_at IS NOT NULL AND reinstated_by IS NOT NULL AND access.has_text(reinstatement_reason))),
    FOREIGN KEY (catalogue_id,listing_id) REFERENCES catalogue.listings(catalogue_id,listing_id),
    FOREIGN KEY (listing_id,listing_version) REFERENCES catalogue.listing_versions(listing_id,listing_version)
);
CREATE UNIQUE INDEX active_withdrawal ON catalogue.moderation_withdrawals(listing_id) WHERE reinstated_at IS NULL;
CREATE TABLE catalogue.public_state (
    singleton boolean PRIMARY KEY DEFAULT true CHECK(singleton),
    generation bigint NOT NULL DEFAULT 0
);
