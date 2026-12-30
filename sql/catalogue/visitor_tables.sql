ALTER TABLE catalogue.reports DROP CONSTRAINT reports_kind_check;
ALTER TABLE catalogue.reports ADD CONSTRAINT reports_kind_check CHECK
    (kind IN ('new_service','listing','preparation','source_change','sync_gap','comparison','general'));

CREATE TABLE catalogue.visitor_settings (
    catalogue_id uuid PRIMARY KEY REFERENCES catalogue.catalogues,
    source_id uuid NOT NULL UNIQUE REFERENCES sources.registry,
    revision bigint NOT NULL DEFAULT 0,
    settings jsonb NOT NULL DEFAULT '{"new_service":true,"general":false,"attachments":false,
        "max_files":5,"max_bytes":5242880,"total_bytes":15728640,"reports_hour":100,"uploads_hour":500}'
);

CREATE TABLE catalogue.visitor_receipts (
    report_id uuid PRIMARY KEY REFERENCES catalogue.reports,
    code_hash text UNIQUE,
    fingerprint text NOT NULL,
    closed_at timestamptz,
    linked_report uuid UNIQUE REFERENCES catalogue.reports,
    route_key uuid,
    route_digest text,
    CHECK (report_id IS DISTINCT FROM linked_report)
);
CREATE INDEX visitor_code_expiry ON catalogue.visitor_receipts(closed_at) WHERE code_hash IS NOT NULL;

CREATE TABLE sources.visitor_uploads (
    upload_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    catalogue_id uuid NOT NULL REFERENCES catalogue.visitor_settings,
    writer uuid NOT NULL REFERENCES access.actors,
    request_key uuid NOT NULL,
    slot integer NOT NULL CHECK (slot BETWEEN 1 AND 5),
    file_info jsonb,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    origin_xid xid8 NOT NULL DEFAULT pg_current_xact_id(),
    state text NOT NULL DEFAULT 'pending' CHECK (state IN
        ('pending','clean','rejected','admitted','disposal','disposed','quarantined')),
    descriptor jsonb,
    report_id uuid REFERENCES catalogue.visitor_receipts,
    acquisition_id uuid UNIQUE REFERENCES sources.acquisitions,
    admission_digest text,
    disposal_digest text,
    UNIQUE (catalogue_id,request_key,slot),
    CHECK ((state='admitted')=(acquisition_id IS NOT NULL))
);
CREATE UNIQUE INDEX visitor_acquisitions ON sources.visitor_uploads(acquisition_id) WHERE state='admitted';
CREATE INDEX visitor_upload_rate ON sources.visitor_uploads(catalogue_id,created_at);
CREATE INDEX visitor_files ON sources.visitor_uploads(report_id);
CREATE INDEX visitor_expiry ON sources.visitor_uploads(created_at) WHERE state IN ('pending','clean','rejected');
CREATE INDEX visitor_disposals ON sources.visitor_uploads(writer,created_at) WHERE state='disposal';
