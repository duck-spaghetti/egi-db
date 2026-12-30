CREATE TABLE access.scopes (
    kind text NOT NULL CHECK (kind IN ('source','preparation','catalogue','territory')),
    id uuid NOT NULL,
    created_by uuid NOT NULL REFERENCES access.actors,
    PRIMARY KEY (kind,id)
);
CREATE TABLE access.grants (
    actor_id uuid NOT NULL REFERENCES access.actors,
    kind text NOT NULL,
    resource_id uuid NOT NULL,
    capability text NOT NULL CHECK (capability IN
        ('read','edit','manage','evidence','adopt','moderate','approve','publish','verify','run','backup')),
    granted_by uuid NOT NULL REFERENCES access.actors,
    granted_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    PRIMARY KEY (actor_id, kind, resource_id, capability),
    FOREIGN KEY (kind,resource_id) REFERENCES access.scopes
);
CREATE INDEX grants_by_resource ON access.grants(kind,resource_id);
