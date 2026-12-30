COMMENT ON SCHEMA preparation IS 'Private workspaces, exact evidence, versioned selections, recovery and importer confirmation.';

CREATE TABLE preparation.preparations (
    preparation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    title text NOT NULL CHECK(access.has_text(title) AND length(title)<=200),
    created_by uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    request_key uuid NOT NULL,
    revision bigint NOT NULL DEFAULT 0 CHECK(revision>=0),
    latest_version uuid,
    intake_for uuid UNIQUE,
    expires_at timestamptz,
    trashed_at timestamptz,
    purged_at timestamptz,
    UNIQUE (created_by,request_key),
    CHECK (intake_for IS NULL OR (title='Segnalazioni' AND expires_at IS NULL
        AND trashed_at IS NULL AND purged_at IS NULL))
);
CREATE TABLE preparation.requests (
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    actor_id uuid NOT NULL REFERENCES access.actors,
    request_key uuid NOT NULL,
    operation text NOT NULL,
    digest text NOT NULL,
    receipt jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    PRIMARY KEY (preparation_id,actor_id,request_key)
);
CREATE TABLE preparation.history (
    event_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    revision bigint NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    action text NOT NULL,
    reason text NOT NULL CHECK(access.has_text(reason)),
    details jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (preparation_id,revision)
);
CREATE TABLE preparation.items (
    item_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    item_key text NOT NULL CHECK(access.has_text(item_key) AND length(item_key)<=500),
    kind text NOT NULL CHECK(kind IN ('organization','location','service','record')),
    head uuid NOT NULL,
    source_id uuid REFERENCES sources.registry,
    manual boolean NOT NULL,
    UNIQUE (preparation_id,item_key),
    UNIQUE (preparation_id,item_id)
);
CREATE TABLE preparation.item_versions (
    item_version uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL,
    item_id uuid NOT NULL,
    prior uuid,
    revision_id uuid UNIQUE REFERENCES cards.entity_revisions,
    state text NOT NULL CHECK(state IN ('partial','ready','held','suspended','trash')),
    draft jsonb,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    origin text NOT NULL CHECK(origin IN ('editor','sync','recovery','proposal','intake','geography')),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (preparation_id,item_id,item_version),
    FOREIGN KEY (preparation_id,item_id) REFERENCES preparation.items(preparation_id,item_id),
    FOREIGN KEY (preparation_id,item_id,prior)
        REFERENCES preparation.item_versions(preparation_id,item_id,item_version),
    CHECK ((revision_id IS NULL)=(draft IS NOT NULL)),
    CHECK (state<>'ready' OR revision_id IS NOT NULL),
    CHECK (draft IS NULL OR (jsonb_typeof(draft)='object' AND octet_length(draft::text)<=2097152))
);
ALTER TABLE preparation.items ADD CONSTRAINT item_head FOREIGN KEY(preparation_id,item_id,head)
    REFERENCES preparation.item_versions(preparation_id,item_id,item_version) DEFERRABLE INITIALLY DEFERRED;
CREATE INDEX item_chronology ON preparation.item_versions(item_id,created_at DESC,item_version);
CREATE TABLE preparation.versions (
    version_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    revision bigint NOT NULL,
    prior uuid,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (preparation_id,version_id),
    UNIQUE (preparation_id,revision),
    FOREIGN KEY (preparation_id,prior) REFERENCES preparation.versions(preparation_id,version_id)
);
ALTER TABLE preparation.preparations ADD CONSTRAINT preparation_head FOREIGN KEY(preparation_id,latest_version)
    REFERENCES preparation.versions(preparation_id,version_id);
CREATE TABLE preparation.members (
    preparation_id uuid NOT NULL,
    version_id uuid NOT NULL,
    item_id uuid NOT NULL,
    item_version uuid NOT NULL,
    ordinal integer NOT NULL CHECK(ordinal>0),
    PRIMARY KEY (version_id,item_id),
    UNIQUE (version_id,ordinal),
    UNIQUE (preparation_id,version_id,item_id,item_version),
    FOREIGN KEY (preparation_id,version_id) REFERENCES preparation.versions(preparation_id,version_id),
    FOREIGN KEY (preparation_id,item_id,item_version)
        REFERENCES preparation.item_versions(preparation_id,item_id,item_version)
);
CREATE INDEX member_history ON preparation.members(item_version);

CREATE TABLE preparation.acquisition_links (
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    acquisition_id uuid NOT NULL REFERENCES sources.acquisitions,
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    PRIMARY KEY (preparation_id,acquisition_id)
);
CREATE INDEX acquisition_users ON preparation.acquisition_links(acquisition_id,preparation_id);
CREATE TABLE preparation.recipes (
    recipe_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    code text NOT NULL CHECK(access.has_text(code)),
    UNIQUE (preparation_id,code)
);
CREATE TABLE preparation.recipe_versions (
    recipe_version uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    recipe_id uuid NOT NULL REFERENCES preparation.recipes,
    version text NOT NULL CHECK(access.has_text(version)),
    rules jsonb NOT NULL CHECK(jsonb_typeof(rules)='object'),
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (recipe_id,version)
);
CREATE TABLE preparation.processing_runs (
    run_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    recipe_version uuid NOT NULL REFERENCES preparation.recipe_versions,
    parameters jsonb NOT NULL CHECK(jsonb_typeof(parameters)='object'),
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (preparation_id,run_id)
);
CREATE TABLE preparation.records (
    record_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    source_id uuid NOT NULL REFERENCES sources.registry,
    record_key text NOT NULL CHECK(access.has_text(record_key)),
    UNIQUE (preparation_id,source_id,record_key),
    UNIQUE (preparation_id,record_id)
);
CREATE TABLE preparation.record_versions (
    record_version uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL,
    record_id uuid NOT NULL,
    run_id uuid NOT NULL,
    literal jsonb NOT NULL,
    ordinal integer NOT NULL CHECK(ordinal>0),
    UNIQUE (preparation_id,record_version),
    UNIQUE (run_id,record_id),
    FOREIGN KEY (preparation_id,record_id) REFERENCES preparation.records(preparation_id,record_id),
    FOREIGN KEY (preparation_id,run_id) REFERENCES preparation.processing_runs(preparation_id,run_id)
);
CREATE TABLE preparation.acquisition_records (
    preparation_id uuid NOT NULL,
    acquisition_id uuid NOT NULL,
    extraction_id uuid,
    record_version uuid NOT NULL,
    PRIMARY KEY (record_version,acquisition_id),
    FOREIGN KEY (preparation_id,record_version) REFERENCES preparation.record_versions(preparation_id,record_version),
    FOREIGN KEY (preparation_id,acquisition_id) REFERENCES preparation.acquisition_links,
    FOREIGN KEY (acquisition_id,extraction_id) REFERENCES sources.extractions(acquisition_id,extraction_id)
);
CREATE TABLE preparation.locators (
    locator_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    record_version uuid NOT NULL,
    acquisition_id uuid NOT NULL,
    start_byte bigint NOT NULL CHECK(start_byte>=0),
    end_byte bigint NOT NULL CHECK(end_byte>start_byte),
    path jsonb,
    quote text NOT NULL,
    FOREIGN KEY (record_version,acquisition_id) REFERENCES preparation.acquisition_records
);
CREATE TABLE preparation.assertions (
    assertion_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    locator_id uuid NOT NULL REFERENCES preparation.locators,
    field text NOT NULL CHECK(access.has_text(field)),
    literal jsonb NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors
);
CREATE TABLE preparation.normalized_subjects (
    subject_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    record_version uuid NOT NULL REFERENCES preparation.record_versions,
    kind text NOT NULL CHECK(kind IN ('organization','location','service','record')),
    normalized jsonb NOT NULL CHECK(jsonb_typeof(normalized)='object')
);
CREATE TABLE preparation.interpretations (
    interpretation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    run_id uuid NOT NULL REFERENCES preparation.processing_runs,
    subject_id uuid NOT NULL REFERENCES preparation.normalized_subjects,
    actor_id uuid NOT NULL REFERENCES access.actors,
    body jsonb NOT NULL CHECK(jsonb_typeof(body)='object'),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TABLE preparation.proposals (
    proposal_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    interpretation_id uuid REFERENCES preparation.interpretations,
    job_id uuid,
    actor_id uuid NOT NULL REFERENCES access.actors,
    body jsonb NOT NULL CHECK(jsonb_typeof(body)='object'),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    selected_version uuid UNIQUE REFERENCES preparation.item_versions,
    CHECK (num_nonnulls(interpretation_id,job_id)=1)
);

CREATE TABLE cards.value_decisions (
    decision_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    revision_id uuid NOT NULL REFERENCES cards.entity_revisions,
    field text NOT NULL CHECK(access.has_text(field)),
    binding_id uuid,
    present boolean NOT NULL,
    value jsonb,
    mode text NOT NULL CHECK(mode IN ('authored','source','carried','cleared','omitted','recovered','observed')),
    basis uuid REFERENCES cards.value_decisions,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (revision_id,field),
    CHECK (present=(value IS NOT NULL))
);
CREATE TABLE cards.value_evidence (
    decision_id uuid NOT NULL REFERENCES cards.value_decisions,
    assertion_id uuid REFERENCES preparation.assertions,
    item_version uuid REFERENCES preparation.item_versions,
    relationship text NOT NULL CHECK(relationship IN ('supports','conflicts','ignored')),
    CHECK (num_nonnulls(assertion_id,item_version)=1),
    UNIQUE NULLS NOT DISTINCT (decision_id,assertion_id,item_version,relationship)
);

CREATE TABLE preparation.subject_links (
    link_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL,
    left_item uuid NOT NULL,
    right_item uuid NOT NULL,
    relation text NOT NULL CHECK(relation IN ('same','distinct','unlinked')),
    revision bigint NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    CHECK (left_item<right_item),
    UNIQUE (preparation_id,left_item,right_item,revision),
    FOREIGN KEY (preparation_id,left_item) REFERENCES preparation.items(preparation_id,item_id),
    FOREIGN KEY (preparation_id,right_item) REFERENCES preparation.items(preparation_id,item_id)
);
CREATE TABLE preparation.sync_plans (
    token uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    source_id uuid NOT NULL REFERENCES sources.registry,
    actor_id uuid NOT NULL REFERENCES access.actors,
    request_key uuid NOT NULL,
    revision bigint NOT NULL,
    body jsonb NOT NULL,
    preview jsonb NOT NULL,
    expires_at timestamptz NOT NULL DEFAULT (clock_timestamp()+interval '30 minutes'),
    UNIQUE (preparation_id,actor_id,request_key)
);
CREATE TABLE preparation.sync_versions (
    sync_version uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    token uuid UNIQUE NOT NULL REFERENCES preparation.sync_plans,
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    source_id uuid NOT NULL REFERENCES sources.registry,
    revision bigint NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    selection text[],
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (preparation_id,revision)
);
CREATE TABLE preparation.sync_entries (
    sync_version uuid NOT NULL REFERENCES preparation.sync_versions,
    item_key text NOT NULL,
    item_version uuid REFERENCES preparation.item_versions,
    status text NOT NULL CHECK(status IN ('applied','unchanged','missing','conflict','rejected','skipped')),
    failure text,
    PRIMARY KEY (sync_version,item_key)
);
CREATE TABLE preparation.recovery_previews (
    preview_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL,
    item_id uuid NOT NULL,
    item_version uuid NOT NULL,
    origin uuid NOT NULL,
    fields text[] NOT NULL CHECK(cardinality(fields)>0),
    actor_id uuid NOT NULL REFERENCES access.actors,
    expires_at timestamptz NOT NULL DEFAULT (clock_timestamp()+interval '15 minutes'),
    result uuid REFERENCES preparation.item_versions,
    FOREIGN KEY (preparation_id,item_id,item_version)
        REFERENCES preparation.item_versions(preparation_id,item_id,item_version),
    FOREIGN KEY (preparation_id,item_id,origin)
        REFERENCES preparation.item_versions(preparation_id,item_id,item_version)
);
CREATE TABLE preparation.recovery_origins (
    item_version uuid NOT NULL REFERENCES preparation.item_versions,
    field text NOT NULL,
    origin uuid NOT NULL REFERENCES preparation.item_versions,
    PRIMARY KEY (item_version,field)
);

CREATE TABLE preparation.editions (
    edition_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    source_id uuid NOT NULL REFERENCES sources.registry,
    delivery_id uuid NOT NULL,
    manifest jsonb NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    received_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (preparation_id,source_id,delivery_id),
    UNIQUE (preparation_id,edition_id)
);
CREATE TABLE preparation.edition_members (
    member_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL,
    edition_id uuid NOT NULL,
    member_key text NOT NULL CHECK(access.has_text(member_key)),
    ordinal integer NOT NULL CHECK(ordinal>0),
    acquisition_id uuid NOT NULL,
    run_id uuid NOT NULL,
    UNIQUE (edition_id,member_key),
    UNIQUE (edition_id,ordinal),
    FOREIGN KEY (preparation_id,edition_id) REFERENCES preparation.editions(preparation_id,edition_id),
    FOREIGN KEY (preparation_id,acquisition_id) REFERENCES preparation.acquisition_links,
    FOREIGN KEY (preparation_id,run_id) REFERENCES preparation.processing_runs(preparation_id,run_id)
);

CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.history
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.requests
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.item_versions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.versions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.members
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.recipe_versions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.processing_runs
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.subject_links
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.sync_versions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.sync_entries
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON cards.value_decisions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON cards.value_evidence
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
