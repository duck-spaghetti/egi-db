COMMENT ON SCHEMA cards IS 'Typed immutable descriptions and their exact relationships. An aggregate card has no extra identity.';

-- A logical entity may have divergent revisions in several authorized
-- preparations or catalogues. There is deliberately no global latest head.
CREATE TABLE cards.entities (
    entity_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    kind text NOT NULL CHECK(kind IN ('organization','location','service')),
    created_by uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (entity_id,kind)
);
CREATE TABLE cards.entity_revisions (
    revision_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    entity_id uuid NOT NULL,
    kind text NOT NULL,
    prior uuid,
    domain text NOT NULL CHECK(domain IN ('preparation','catalogue')),
    resource_id uuid NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    name text NOT NULL CHECK(access.has_text(name) AND length(name)<=1000),
    description text,
    original_language text NOT NULL REFERENCES i18n.languages,
    body jsonb NOT NULL CHECK(jsonb_typeof(body)='object' AND octet_length(body::text)<=2097152),
    digest text NOT NULL,
    UNIQUE (entity_id,revision_id),
    UNIQUE (revision_id,kind),
    FOREIGN KEY (entity_id,kind) REFERENCES cards.entities(entity_id,kind),
    FOREIGN KEY (domain,resource_id) REFERENCES access.scopes(kind,id),
    FOREIGN KEY (entity_id,prior) REFERENCES cards.entity_revisions(entity_id,revision_id)
);
CREATE INDEX entity_history ON cards.entity_revisions(entity_id,created_at DESC);
CREATE INDEX revision_owner ON cards.entity_revisions(domain,resource_id,kind);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON cards.entity_revisions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
ALTER TABLE i18n.content_units ADD CONSTRAINT wording_entity FOREIGN KEY(entity_id)
    REFERENCES cards.entities DEFERRABLE INITIALLY DEFERRED;
CREATE TABLE cards.organization_revisions (
    revision_id uuid PRIMARY KEY,
    kind text GENERATED ALWAYS AS ('organization'::text) STORED,
    organization_type text,
    website text,
    tax_identifier text,
    FOREIGN KEY (revision_id,kind) REFERENCES cards.entity_revisions(revision_id,kind)
);
CREATE TABLE cards.location_revisions (
    revision_id uuid PRIMARY KEY,
    kind text GENERATED ALWAYS AS ('location'::text) STORED,
    location_type text,
    accessibility text,
    FOREIGN KEY (revision_id,kind) REFERENCES cards.entity_revisions(revision_id,kind)
);
CREATE TABLE cards.service_revisions (
    revision_id uuid PRIMARY KEY,
    kind text GENERATED ALWAYS AS ('service'::text) STORED,
    delivery_mode text NOT NULL CHECK(delivery_mode IN
        ('in_person','telephone','online','itinerant','home','hybrid','unknown')),
    operational_status text NOT NULL CHECK(operational_status IN ('active','temporarily_closed','defunct','unknown')),
    eligibility text,
    application_process text,
    fees text,
    website text,
    FOREIGN KEY (revision_id,kind) REFERENCES cards.entity_revisions(revision_id,kind)
);

CREATE FUNCTION cards.one_subtype() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF NOT (CASE NEW.kind
        WHEN 'organization' THEN EXISTS(SELECT FROM cards.organization_revisions WHERE revision_id=NEW.revision_id)
        WHEN 'location' THEN EXISTS(SELECT FROM cards.location_revisions WHERE revision_id=NEW.revision_id)
        ELSE EXISTS(SELECT FROM cards.service_revisions WHERE revision_id=NEW.revision_id) END) THEN
        RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='revision_subtype_required';
    END IF;
    RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER one_subtype AFTER INSERT ON cards.entity_revisions
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION cards.one_subtype();

CREATE TABLE cards.revision_territories (
    revision_id uuid NOT NULL REFERENCES cards.entity_revisions,
    territory_id uuid NOT NULL REFERENCES geo.territories,
    PRIMARY KEY (revision_id,territory_id)
);
CREATE TABLE cards.service_languages (
    revision_id uuid NOT NULL REFERENCES cards.service_revisions,
    language text NOT NULL REFERENCES i18n.languages,
    PRIMARY KEY (revision_id,language)
);
CREATE TABLE taxonomy.assignments (
    revision_id uuid NOT NULL REFERENCES cards.service_revisions,
    release_id uuid NOT NULL,
    axis_id uuid NOT NULL,
    term_id uuid NOT NULL,
    PRIMARY KEY (revision_id,axis_id,term_id),
    FOREIGN KEY (release_id,axis_id,term_id) REFERENCES taxonomy.term_revisions
);
CREATE INDEX assignment_filter ON taxonomy.assignments(release_id,axis_id,term_id,revision_id);
CREATE TABLE i18n.revision_content_links (
    revision_id uuid NOT NULL REFERENCES cards.entity_revisions,
    field text NOT NULL,
    content_id uuid NOT NULL REFERENCES i18n.content_units,
    PRIMARY KEY (revision_id,field)
);
CREATE INDEX original_versions ON i18n.revision_content_links(content_id,revision_id);

CREATE TABLE cards.organization_links (
    revision_id uuid NOT NULL REFERENCES cards.entity_revisions,
    organization_revision uuid NOT NULL REFERENCES cards.organization_revisions,
    role text NOT NULL CHECK(access.has_text(role)),
    ordinal integer NOT NULL CHECK(ordinal>0),
    PRIMARY KEY (revision_id,organization_revision,role),
    UNIQUE (revision_id,ordinal)
);
CREATE INDEX provider_references ON cards.organization_links(organization_revision);
