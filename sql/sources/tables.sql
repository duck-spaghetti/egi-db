COMMENT ON SCHEMA sources IS 'Private acquisition receipts, retained content, use and recovery fences.';

CREATE TABLE sources.registry (
    source_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    request_key uuid NOT NULL,
    created_by uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    name text NOT NULL CHECK (access.has_text(name) AND length(name)<=200),
    source_kind text NOT NULL CHECK (access.has_text(source_kind) AND length(source_kind)<=80),
    publisher text CHECK (length(publisher)<=500),
    homepage text CHECK (length(homepage)<=2048),
    license text CHECK (length(license)<=2000),
    attribution text CHECK (length(attribution)<=4000),
    UNIQUE (created_by,request_key)
);
ALTER TABLE access.source_admissions ADD CONSTRAINT admitted_origin
    FOREIGN KEY (source_id) REFERENCES sources.registry;
ALTER TABLE access.automation_policies ADD CONSTRAINT automated_origin
    FOREIGN KEY (source_id) REFERENCES sources.registry;

CREATE TABLE sources.resources (
    resource_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    source_id uuid NOT NULL REFERENCES sources.registry,
    resource_key text NOT NULL CHECK (access.has_text(resource_key)),
    UNIQUE (source_id,resource_key),
    UNIQUE (source_id,resource_id)
);
-- The sharing boundary is the registered source. Permission to another
-- source is never implied by supplying a matching digest.
CREATE TABLE sources.contents (
    content_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    source_id uuid NOT NULL REFERENCES sources.registry,
    sha256 text NOT NULL CHECK (sha256 ~ '^[0-9a-f]{64}$'),
    byte_length bigint NOT NULL CHECK (byte_length>=0),
    UNIQUE (source_id,sha256),
    UNIQUE (source_id,content_id)
);
CREATE TABLE sources.storage_locations (
    location_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    content_id uuid NOT NULL REFERENCES sources.contents,
    region text NOT NULL,
    bucket text NOT NULL,
    object_key text NOT NULL,
    recovered boolean NOT NULL DEFAULT false,
    verified_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (region,bucket,object_key)
);
CREATE INDEX storage_by_content ON sources.storage_locations(content_id,recovered DESC,verified_at DESC);

CREATE TABLE sources.intents (
    operation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    source_id uuid NOT NULL REFERENCES sources.registry,
    actor_id uuid NOT NULL REFERENCES access.actors,
    request_key uuid NOT NULL,
    operation text NOT NULL CHECK (operation IN ('original','extraction')),
    body jsonb NOT NULL,
    status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','running','complete','failed')),
    origin_xid xid8 NOT NULL DEFAULT pg_current_xact_id(),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    descriptor jsonb,
    receipt jsonb,
    failure text CHECK (failure IN ('storage','integrity','authorization','parsing')),
    UNIQUE (actor_id,source_id,request_key),
    CHECK ((status='complete')=(descriptor IS NOT NULL) AND (status='complete')=(receipt IS NOT NULL)),
    CHECK ((status='failed')=(failure IS NOT NULL))
);
CREATE TABLE sources.acquisitions (
    acquisition_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    source_id uuid NOT NULL,
    resource_id uuid NOT NULL,
    operation_id uuid UNIQUE NOT NULL REFERENCES sources.intents,
    content_id uuid NOT NULL,
    media_type text NOT NULL CHECK (access.has_text(media_type)),
    acquired_at timestamptz,
    provenance jsonb NOT NULL,
    edition jsonb,
    received_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    FOREIGN KEY (source_id,content_id) REFERENCES sources.contents(source_id,content_id),
    FOREIGN KEY (source_id,resource_id) REFERENCES sources.resources(source_id,resource_id),
    UNIQUE (source_id,acquisition_id)
);
CREATE INDEX acquisitions_of_content ON sources.acquisitions(content_id);
CREATE TABLE sources.extractions (
    extraction_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    source_id uuid NOT NULL,
    acquisition_id uuid NOT NULL,
    operation_id uuid UNIQUE NOT NULL REFERENCES sources.intents,
    content_id uuid NOT NULL,
    media_type text NOT NULL CHECK (access.has_text(media_type)),
    method text NOT NULL CHECK (access.has_text(method)),
    version text NOT NULL CHECK (access.has_text(version)),
    configuration jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    FOREIGN KEY (source_id,acquisition_id) REFERENCES sources.acquisitions(source_id,acquisition_id),
    FOREIGN KEY (source_id,content_id) REFERENCES sources.contents(source_id,content_id),
    UNIQUE (acquisition_id,extraction_id)
);
CREATE INDEX extractions_of_content ON sources.extractions(content_id);
CREATE TABLE sources.cm_aliases (
    archive text NOT NULL CHECK (access.has_text(archive)),
    source_key text NOT NULL CHECK (access.has_text(source_key)),
    acquisition_id uuid NOT NULL REFERENCES sources.acquisitions,
    extraction_id uuid,
    PRIMARY KEY (archive,source_key),
    FOREIGN KEY (acquisition_id,extraction_id) REFERENCES sources.extractions(acquisition_id,extraction_id)
);
CREATE TABLE sources.uses (
    use_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    acquisition_id uuid NOT NULL REFERENCES sources.acquisitions,
    kind text NOT NULL CHECK (kind IN ('citation','decision','conflict','derivation','publication',
        'operation','hold','membership')),
    reference text NOT NULL CHECK (access.has_text(reference)),
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    released_at timestamptz,
    released_by uuid REFERENCES access.actors,
    CHECK ((released_by IS NULL)=(released_at IS NULL))
);
CREATE UNIQUE INDEX one_active_use ON sources.uses(acquisition_id,kind,reference) WHERE released_at IS NULL;
CREATE TABLE sources.suppressions (
    acquisition_id uuid PRIMARY KEY REFERENCES sources.acquisitions,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK (access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TABLE sources.backup_sets (
    backup_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    created_by uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    expires_at timestamptz NOT NULL,
    origin_xid xid8 NOT NULL DEFAULT pg_current_xact_id(),
    manifest jsonb,
    secondary_receipt text CHECK (secondary_receipt IS NULL OR access.has_text(secondary_receipt)),
    completed_at timestamptz,
    CHECK (expires_at>created_at),
    CHECK ((completed_at IS NULL)=(secondary_receipt IS NULL)),
    CHECK (completed_at IS NULL OR manifest IS NOT NULL)
);
CREATE TABLE sources.backup_contents (
    backup_id uuid NOT NULL REFERENCES sources.backup_sets,
    content_id uuid NOT NULL REFERENCES sources.contents,
    PRIMARY KEY (backup_id,content_id)
);
CREATE INDEX backup_dependencies ON sources.backup_contents(content_id,backup_id);
CREATE TABLE sources.registry_fences (
    nonce uuid PRIMARY KEY,
    actor_id uuid NOT NULL REFERENCES access.actors,
    origin_xid xid8 UNIQUE NOT NULL DEFAULT pg_current_xact_id(),
    requested_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    acknowledged_at timestamptz,
    digest text,
    CHECK ((acknowledged_at IS NULL)=(digest IS NULL))
);
CREATE TABLE sources.registry_events (
    event_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nonce uuid NOT NULL REFERENCES sources.registry_fences,
    action text NOT NULL,
    details jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE INDEX registry_by_fence ON sources.registry_events(nonce);
ALTER TABLE access.restore_gate ADD CONSTRAINT restored_set FOREIGN KEY (backup_id) REFERENCES sources.backup_sets;

CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON sources.registry FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON sources.acquisitions FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON sources.extractions FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON sources.cm_aliases FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON sources.suppressions FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON sources.registry_events FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON access.source_admissions FOR EACH ROW EXECUTE FUNCTION access.immutable();
