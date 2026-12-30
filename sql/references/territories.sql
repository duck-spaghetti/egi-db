COMMENT ON SCHEMA geo IS 'Territories, frozen ANNCSU reference builds and separately reviewed geocoding.';
COMMENT ON SCHEMA taxonomy IS 'Release-scoped terms, hierarchy, original mapping labels and reviewed assignments.';
COMMENT ON SCHEMA i18n IS 'Original texts, exact translations and review history independent of delivery languages.';

CREATE TABLE geo.territories (
    territory_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    code text NOT NULL UNIQUE CHECK(access.has_text(code)),
    head uuid NOT NULL
);
CREATE TABLE geo.territory_revisions (
    territory_id uuid NOT NULL REFERENCES geo.territories,
    revision_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name text NOT NULL CHECK(access.has_text(name)),
    boundary public.geometry(MultiPolygon,4326),
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (territory_id,revision_id),
    CHECK (boundary IS NULL OR (public.ST_IsValid(boundary) AND NOT public.ST_IsEmpty(boundary)
        AND public.ST_CoveredBy(boundary,public.ST_MakeEnvelope(-180,-90,180,90,4326))))
);
ALTER TABLE geo.territories ADD CONSTRAINT territory_head FOREIGN KEY (territory_id,head)
    REFERENCES geo.territory_revisions(territory_id,revision_id) DEFERRABLE INITIALLY DEFERRED;
ALTER TABLE access.automation_policies ADD CONSTRAINT automated_area
    FOREIGN KEY (territory_id) REFERENCES geo.territories;
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON geo.territory_revisions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
