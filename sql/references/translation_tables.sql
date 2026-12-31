-- One task per selected original, even when several services share it.
-- Prior releases retain the exact approved publication they selected.
CREATE TABLE i18n.translation_update_requests (
    catalogue_id uuid NOT NULL,
    content_id uuid NOT NULL REFERENCES i18n.content_units,
    PRIMARY KEY (catalogue_id,content_id)
);
CREATE TABLE i18n.translations (
    translation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    catalogue_id uuid NOT NULL,
    content_id uuid NOT NULL REFERENCES i18n.content_units,
    language text NOT NULL REFERENCES i18n.languages,
    translated text NOT NULL CHECK(access.has_text(translated)),
    origin text NOT NULL CHECK(origin IN ('human','ai','ai_verified')),
    model text,
    previous_id uuid,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (catalogue_id,content_id,language,translation_id),
    FOREIGN KEY (catalogue_id,content_id,language,previous_id)
        REFERENCES i18n.translations(catalogue_id,content_id,language,translation_id),
    CHECK (origin<>'ai_verified' OR previous_id IS NOT NULL),
    CHECK ((origin='human' AND model IS NULL) OR (origin IN ('ai','ai_verified') AND access.has_text(model)))
);
CREATE TABLE i18n.translation_reviews (
    review_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    translation_id uuid UNIQUE NOT NULL REFERENCES i18n.translations,
    approved boolean NOT NULL,
    reason text NOT NULL CHECK(access.has_text(reason)),
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (review_id,translation_id)
);
CREATE TABLE i18n.translation_publications (
    publication_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    catalogue_id uuid NOT NULL,
    content_id uuid NOT NULL,
    language text NOT NULL,
    translation_id uuid UNIQUE NOT NULL,
    review_id uuid NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    FOREIGN KEY (catalogue_id,content_id,language,translation_id)
        REFERENCES i18n.translations(catalogue_id,content_id,language,translation_id),
    FOREIGN KEY (review_id,translation_id) REFERENCES i18n.translation_reviews(review_id,translation_id),
    UNIQUE (catalogue_id,content_id,language,publication_id)
);
CREATE TABLE i18n.translation_heads (
    catalogue_id uuid NOT NULL,
    content_id uuid NOT NULL,
    language text NOT NULL,
    publication_id uuid NOT NULL,
    PRIMARY KEY (catalogue_id,content_id,language),
    FOREIGN KEY (catalogue_id,content_id,language,publication_id)
        REFERENCES i18n.translation_publications(catalogue_id,content_id,language,publication_id)
);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON i18n.content_units
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON i18n.translations
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON i18n.translation_reviews
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON i18n.translation_publications
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
