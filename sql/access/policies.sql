CREATE TABLE access.source_admissions (
    source_id uuid PRIMARY KEY,
    approved boolean NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK (access.has_text(reason)),
    changed_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TABLE access.automation_policies (
    policy_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    catalogue_id uuid NOT NULL, source_id uuid NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    territory_id uuid,
    operation text NOT NULL CHECK (operation IN ('adopt','activate')),
    version integer NOT NULL CHECK(version>0),
    enabled boolean NOT NULL,
    approved_by uuid NOT NULL REFERENCES access.actors,
    approved_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE NULLS NOT DISTINCT (catalogue_id,source_id,actor_id,territory_id,operation,version)
);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON access.automation_policies
    FOR EACH ROW EXECUTE FUNCTION access.immutable();

-- Store restrictions separately from immutable published facts. An unblock
-- refers to one application, never to a future occurrence of the same key.
CREATE TABLE access.visibility_policies (
    policy_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    catalogue_id uuid NOT NULL,
    kind text NOT NULL CHECK (kind IN ('listing','location','address','point')),
    target_id uuid NOT NULL, hidden boolean NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK (access.has_text(reason)),
    changed_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE INDEX visibility_latest ON access.visibility_policies(catalogue_id,kind,target_id,policy_id DESC);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON access.visibility_policies
    FOR EACH ROW EXECUTE FUNCTION access.immutable();

CREATE FUNCTION access.hidden(catalogue uuid, target_kind text, target uuid)
RETURNS boolean LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce((SELECT hidden FROM access.visibility_policies
        WHERE catalogue_id=catalogue AND kind=target_kind AND target_id=target
        ORDER BY policy_id DESC LIMIT 1), false)
$$;

CREATE TABLE access.contact_protections (
    protection_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    catalogue_id uuid NOT NULL, origin_id uuid NOT NULL, origin_revision uuid NOT NULL,
    phone_key text,
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TABLE access.contact_protection_scopes (
    scope_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    protection_id uuid NOT NULL REFERENCES access.contact_protections,
    subject_id uuid NOT NULL,
    UNIQUE (subject_id,protection_id)
);
CREATE TABLE access.contact_protection_resolutions (
    scope_id uuid PRIMARY KEY REFERENCES access.contact_protection_scopes,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK (access.has_text(reason)),
    resolved_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON access.contact_protections
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON access.contact_protection_scopes
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON access.contact_protection_resolutions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON access.events
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
