CREATE TABLE cards.schedules (
    revision_id uuid NOT NULL,
    component_id uuid NOT NULL,
    scope text NOT NULL CHECK(scope IN ('service','organization','location','intake','contact')),
    contact_id uuid,
    timezone text NOT NULL,
    completeness text NOT NULL CHECK(completeness IN ('complete','partial','unknown')),
    valid_from date,
    valid_to date,
    appointment boolean NOT NULL,
    PRIMARY KEY (revision_id,component_id),
    FOREIGN KEY (revision_id,component_id) REFERENCES cards.components,
    FOREIGN KEY (revision_id,contact_id) REFERENCES cards.contact_entries,
    CHECK ((scope='contact')=(contact_id IS NOT NULL)),
    CHECK (valid_to IS NULL OR valid_from IS NULL OR valid_from<valid_to)
);
CREATE TABLE cards.schedule_days (
    revision_id uuid NOT NULL,
    schedule_id uuid NOT NULL,
    weekday smallint NOT NULL CHECK(weekday BETWEEN 1 AND 7),
    state text NOT NULL CHECK(state IN ('intervals','closed','unknown')),
    completeness text NOT NULL CHECK(completeness IN ('complete','partial','unknown')),
    PRIMARY KEY (revision_id,schedule_id,weekday),
    FOREIGN KEY (revision_id,schedule_id) REFERENCES cards.schedules
);
CREATE TABLE cards.schedule_intervals (
    revision_id uuid NOT NULL,
    schedule_id uuid NOT NULL,
    weekday smallint NOT NULL,
    opens time NOT NULL CHECK(opens<'24:00'),
    closes time NOT NULL CHECK(closes<'24:00'),
    end_day_offset smallint NOT NULL CHECK(end_day_offset IN (0,1)),
    PRIMARY KEY (revision_id,schedule_id,weekday,opens,closes,end_day_offset),
    FOREIGN KEY (revision_id,schedule_id,weekday) REFERENCES cards.schedule_days,
    CHECK ((end_day_offset=0 AND opens<closes) OR (end_day_offset=1 AND closes<=opens))
);
CREATE TABLE cards.schedule_calendar_links (
    revision_id uuid NOT NULL,
    schedule_id uuid NOT NULL,
    calendar_id uuid NOT NULL,
    version_id uuid NOT NULL,
    PRIMARY KEY (revision_id,schedule_id,calendar_id),
    UNIQUE (revision_id,schedule_id,version_id),
    FOREIGN KEY (revision_id,schedule_id) REFERENCES cards.schedules,
    FOREIGN KEY (calendar_id,version_id) REFERENCES cards.calendar_versions(calendar_id,version_id)
);
CREATE TABLE cards.schedule_exception_effects (
    revision_id uuid NOT NULL,
    schedule_id uuid NOT NULL,
    version_id uuid NOT NULL,
    event_id uuid NOT NULL,
    effect text NOT NULL CHECK(effect IN ('closed','replace','add')),
    PRIMARY KEY (revision_id,schedule_id,version_id,event_id),
    FOREIGN KEY (revision_id,schedule_id,version_id)
        REFERENCES cards.schedule_calendar_links(revision_id,schedule_id,version_id),
    FOREIGN KEY (version_id,event_id) REFERENCES cards.calendar_event_versions
);
CREATE TABLE cards.exception_intervals (
    revision_id uuid NOT NULL,
    schedule_id uuid NOT NULL,
    version_id uuid NOT NULL,
    event_id uuid NOT NULL,
    opens time NOT NULL CHECK(opens<'24:00'),
    closes time NOT NULL CHECK(closes<'24:00'),
    end_day_offset smallint NOT NULL CHECK(end_day_offset IN (0,1)),
    PRIMARY KEY (revision_id,schedule_id,version_id,event_id,opens,closes,end_day_offset),
    FOREIGN KEY (revision_id,schedule_id,version_id,event_id) REFERENCES cards.schedule_exception_effects,
    CHECK ((end_day_offset=0 AND opens<closes) OR (end_day_offset=1 AND closes<=opens))
);
