CREATE TABLE cards.exception_calendars (
    calendar_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    code text NOT NULL UNIQUE CHECK(access.has_text(code)),
    territory_id uuid REFERENCES geo.territories,
    head uuid NOT NULL
);
CREATE TABLE cards.calendar_versions (
    version_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    calendar_id uuid NOT NULL REFERENCES cards.exception_calendars,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (calendar_id,version_id)
);
ALTER TABLE cards.exception_calendars ADD CONSTRAINT active_calendar FOREIGN KEY(calendar_id,head)
    REFERENCES cards.calendar_versions(calendar_id,version_id) DEFERRABLE INITIALLY DEFERRED;
CREATE TABLE cards.calendar_event_versions (
    version_id uuid NOT NULL REFERENCES cards.calendar_versions,
    event_id uuid NOT NULL,
    name text NOT NULL CHECK(access.has_text(name)),
    description text,
    event_kind text NOT NULL CHECK(event_kind IN ('advisory','confirmed')),
    date_from date NOT NULL,
    date_until date NOT NULL,
    PRIMARY KEY (version_id,event_id),
    CHECK (isfinite(date_from) AND isfinite(date_until) AND date_from<=date_until)
);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON cards.calendar_event_versions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
