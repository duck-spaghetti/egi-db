CREATE TABLE cards.addresses (
    revision_id uuid NOT NULL REFERENCES cards.location_revisions,
    address_id uuid NOT NULL,
    ordinal integer NOT NULL CHECK(ordinal>0),
    address_type text NOT NULL CHECK(address_type IN ('physical','postal','virtual')),
    line1 text NOT NULL CHECK(access.has_text(line1)),
    line2 text,
    city text,
    province text,
    postal_code text,
    country text CHECK(country ~ '^[A-Z]{2}$'),
    original text,
    snapshot_id uuid,
    street_id text,
    access_id text,
    PRIMARY KEY (revision_id,address_id),
    UNIQUE (revision_id,ordinal),
    FOREIGN KEY (snapshot_id,street_id) REFERENCES geo.streets,
    FOREIGN KEY (snapshot_id,access_id) REFERENCES geo.civic_numbers,
    CHECK ((snapshot_id IS NULL)=(street_id IS NULL) AND (snapshot_id IS NOT NULL OR access_id IS NULL))
);
CREATE TABLE cards.service_at_location (
    revision_id uuid NOT NULL REFERENCES cards.service_revisions,
    binding_id uuid NOT NULL,
    binding_version uuid NOT NULL,
    ordinal integer NOT NULL CHECK(ordinal BETWEEN 1 AND 200),
    location_revision uuid NOT NULL REFERENCES cards.location_revisions,
    label text,
    specific jsonb NOT NULL CHECK(jsonb_typeof(specific)='object' AND octet_length(specific::text)<=131072),
    PRIMARY KEY (revision_id,binding_id),
    UNIQUE (revision_id,ordinal)
);
CREATE INDEX location_consumers ON cards.service_at_location(location_revision,revision_id);
