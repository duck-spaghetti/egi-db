-- Common values have a null binding. The exact set of override keys lives
-- on service_at_location so an empty array can explicitly clear a field.
CREATE TABLE cards.components (
    revision_id uuid NOT NULL REFERENCES cards.entity_revisions,
    component_id uuid NOT NULL,
    binding_id uuid,
    field text NOT NULL CHECK(field IN ('contacts','schedules','prestations','conditions','costs','directions')),
    ordinal integer NOT NULL CHECK(ordinal BETWEEN 1 AND 250),
    PRIMARY KEY (revision_id,component_id),
    UNIQUE NULLS NOT DISTINCT (revision_id,binding_id,field,ordinal),
    FOREIGN KEY (revision_id,binding_id) REFERENCES cards.service_at_location
);
CREATE TABLE cards.contact_entries (
    revision_id uuid NOT NULL,
    component_id uuid NOT NULL,
    channel text NOT NULL CHECK(channel IN ('phone','whatsapp','email','web','fax','sms','other')),
    value text NOT NULL CHECK(access.has_text(value) AND length(value)<=2048),
    label text,
    is_public boolean NOT NULL,
    PRIMARY KEY (revision_id,component_id),
    FOREIGN KEY (revision_id,component_id) REFERENCES cards.components
);
CREATE TABLE cards.service_contact_links (
    revision_id uuid NOT NULL REFERENCES cards.service_revisions,
    owner_revision uuid NOT NULL,
    component_id uuid NOT NULL,
    PRIMARY KEY (revision_id,owner_revision,component_id),
    FOREIGN KEY (owner_revision,component_id) REFERENCES cards.contact_entries
);
CREATE TABLE cards.offering_facts (
    revision_id uuid NOT NULL,
    component_id uuid NOT NULL,
    code text NOT NULL CHECK(access.has_text(code)),
    label text,
    original_codes text[] NOT NULL DEFAULT '{}',
    uncertain boolean NOT NULL,
    PRIMARY KEY (revision_id,component_id),
    FOREIGN KEY (revision_id,component_id) REFERENCES cards.components
);
CREATE TABLE cards.access_conditions (
    revision_id uuid NOT NULL,
    component_id uuid NOT NULL,
    condition_type text NOT NULL CHECK(access.has_text(condition_type)),
    code text,
    label text,
    scope text,
    uncertain boolean NOT NULL,
    PRIMARY KEY (revision_id,component_id),
    FOREIGN KEY (revision_id,component_id) REFERENCES cards.components
);
CREATE TABLE cards.costs (
    revision_id uuid NOT NULL,
    component_id uuid NOT NULL,
    state text NOT NULL CHECK(state IN ('free','paid','variable','donation','unknown')),
    amount numeric CHECK(amount>=0 AND amount<'Infinity'::numeric),
    currency text CHECK(currency ~ '^[A-Z]{3}$'),
    scope text,
    PRIMARY KEY (revision_id,component_id),
    FOREIGN KEY (revision_id,component_id) REFERENCES cards.components,
    CHECK ((amount IS NULL)=(currency IS NULL) AND (state<>'free' OR coalesce(amount,0)=0))
);
CREATE TABLE cards.directions (
    revision_id uuid NOT NULL,
    component_id uuid NOT NULL,
    description text NOT NULL CHECK(access.has_text(description)),
    PRIMARY KEY (revision_id,component_id),
    FOREIGN KEY (revision_id,component_id) REFERENCES cards.components
);
