CREATE TABLE i18n.languages (
    code text PRIMARY KEY CHECK(code ~ '^[a-z]{2,3}(-[A-Za-z0-9]{2,8})*$' AND length(code)<=35),
    native_name text NOT NULL CHECK(access.has_text(native_name)),
    english_name text NOT NULL CHECK(access.has_text(english_name)),
    direction text NOT NULL CHECK(direction IN ('ltr','rtl')),
    actor_id uuid NOT NULL REFERENCES access.actors
);
-- One bundle contains the complete immutable vocabulary revision, axis
-- memberships, term revisions and exact source mappings for this release.
CREATE TABLE taxonomy.vocabularies (
    vocabulary_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    code text NOT NULL UNIQUE CHECK(access.has_text(code))
);
CREATE TABLE taxonomy.axes (
    axis_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    vocabulary_id uuid NOT NULL REFERENCES taxonomy.vocabularies,
    code text NOT NULL CHECK(access.has_text(code)),
    UNIQUE (vocabulary_id,code)
);
CREATE TABLE taxonomy.terms (
    term_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    axis_id uuid NOT NULL REFERENCES taxonomy.axes,
    code text NOT NULL CHECK(access.has_text(code)),
    UNIQUE (axis_id,code),
    UNIQUE (axis_id,term_id)
);
CREATE TABLE i18n.content_units (
    content_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    entity_id uuid,
    term_id uuid REFERENCES taxonomy.terms,
    field text NOT NULL CHECK(access.has_text(field)),
    language text NOT NULL REFERENCES i18n.languages,
    original text NOT NULL CHECK(access.has_text(original)),
    digest text NOT NULL,
    CHECK (num_nonnulls(entity_id,term_id)=1 AND (field='term_label')=(term_id IS NOT NULL))
);
CREATE UNIQUE INDEX one_original ON i18n.content_units(coalesce(entity_id,term_id),field,language,digest);

CREATE TABLE taxonomy.releases (
    release_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    vocabulary_id uuid NOT NULL REFERENCES taxonomy.vocabularies,
    version text NOT NULL CHECK(access.has_text(version)),
    parent uuid REFERENCES taxonomy.releases,
    name text NOT NULL CHECK(access.has_text(name)),
    body jsonb NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (vocabulary_id,version)
);
CREATE TABLE taxonomy.release_axes (
    release_id uuid NOT NULL REFERENCES taxonomy.releases,
    axis_id uuid NOT NULL REFERENCES taxonomy.axes,
    label text NOT NULL CHECK(access.has_text(label)),
    PRIMARY KEY (release_id,axis_id)
);
CREATE TABLE taxonomy.term_revisions (
    release_id uuid NOT NULL,
    axis_id uuid NOT NULL,
    term_id uuid NOT NULL,
    label text NOT NULL CHECK(access.has_text(label)),
    label_content_id uuid REFERENCES i18n.content_units,
    definition text,
    valid_from date,
    valid_to date,
    PRIMARY KEY (release_id,axis_id,term_id),
    FOREIGN KEY (release_id,axis_id) REFERENCES taxonomy.release_axes,
    FOREIGN KEY (axis_id,term_id) REFERENCES taxonomy.terms(axis_id,term_id),
    CHECK (valid_to IS NULL OR valid_from IS NULL OR valid_from<valid_to)
);
CREATE TABLE taxonomy.broader_links (
    release_id uuid NOT NULL,
    axis_id uuid NOT NULL,
    term_id uuid NOT NULL,
    parent_id uuid NOT NULL,
    PRIMARY KEY (release_id,axis_id,term_id,parent_id),
    FOREIGN KEY (release_id,axis_id,term_id) REFERENCES taxonomy.term_revisions,
    FOREIGN KEY (release_id,axis_id,parent_id) REFERENCES taxonomy.term_revisions,
    CHECK (term_id<>parent_id)
);
CREATE TABLE taxonomy.source_mappings (
    release_id uuid NOT NULL,
    axis_id uuid NOT NULL,
    source_id uuid NOT NULL REFERENCES sources.registry,
    mapping_version text NOT NULL CHECK(access.has_text(mapping_version)),
    source_label text NOT NULL CHECK(access.has_text(source_label)),
    term_id uuid NOT NULL,
    PRIMARY KEY (release_id,axis_id,source_id,source_label),
    FOREIGN KEY (release_id,axis_id,term_id) REFERENCES taxonomy.term_revisions
);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON taxonomy.releases
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON taxonomy.term_revisions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
