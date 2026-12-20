-- Immutable evidence identities; no corpus migration or remote I/O.
BEGIN;
CREATE SCHEMA evidence_archive;
DO $$ BEGIN
 IF NOT EXISTS(SELECT FROM pg_roles WHERE rolname='egi_archive_writer') THEN
  CREATE ROLE egi_archive_writer NOLOGIN;
 END IF;
 IF EXISTS(SELECT FROM pg_roles WHERE rolname='egi_archive_writer' AND
  (rolcanlogin OR rolsuper OR rolcreatedb OR rolcreaterole OR rolreplication OR rolbypassrls)) THEN
  RAISE EXCEPTION 'unsafe archive writer role'; END IF;
END $$;
CREATE TABLE evidence_archive.contents (
 content_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 domain text NOT NULL CHECK(length(domain) BETWEEN 1 AND 200),
 sha256 text NOT NULL CHECK(sha256 ~ '^[0-9a-f]{64}$'),
 byte_length bigint NOT NULL CHECK(byte_length>=0),
 media_type text NOT NULL CHECK(length(media_type) BETWEEN 1 AND 200),
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 UNIQUE(domain,sha256)
);
CREATE TABLE evidence_archive.locations (
 content_id uuid NOT NULL REFERENCES evidence_archive.contents,
 location_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 region text NOT NULL CHECK(region IN ('fr-par','nl-ams','local-test','recovery-local')),
 bucket text NOT NULL CHECK(length(bucket) BETWEEN 1 AND 200),
 object_key text NOT NULL CHECK(length(object_key) BETWEEN 1 AND 512),
 verified_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 UNIQUE(region,bucket,object_key)
);
CREATE TABLE evidence_archive.acquisitions (
 acquisition_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 source_id uuid REFERENCES sources.registry,
 resource text NOT NULL CHECK(length(resource) BETWEEN 1 AND 2000),
 acquired_at timestamptz,
 original_expected boolean NOT NULL,
 content_id uuid REFERENCES evidence_archive.contents,
 metadata jsonb NOT NULL CHECK(jsonb_typeof(metadata)='object'),
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 CHECK(original_expected OR content_id IS NULL)
);
CREATE TABLE evidence_archive.extractions (
 extraction_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 acquisition_id uuid NOT NULL REFERENCES evidence_archive.acquisitions,
 content_id uuid NOT NULL REFERENCES evidence_archive.contents,
 method text NOT NULL CHECK(length(method) BETWEEN 1 AND 200),
 version text NOT NULL CHECK(length(version) BETWEEN 1 AND 200),
 configuration jsonb NOT NULL CHECK(jsonb_typeof(configuration)='object'),
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 UNIQUE(acquisition_id,extraction_id)
);
CREATE TABLE evidence_archive.memberships (
 preparation_id uuid NOT NULL REFERENCES editorial.preparation_library,
 acquisition_id uuid NOT NULL REFERENCES evidence_archive.acquisitions,
 PRIMARY KEY(preparation_id,acquisition_id)
);
CREATE TABLE evidence_archive.cm_aliases (
 archive text NOT NULL,
 source_key text NOT NULL,
 acquisition_id uuid NOT NULL,
 extraction_id uuid NOT NULL,
 PRIMARY KEY(archive,source_key),
 FOREIGN KEY(acquisition_id,extraction_id) REFERENCES evidence_archive.extractions(acquisition_id,extraction_id)
);
DO $$ DECLARE t text; BEGIN
 FOREACH t IN ARRAY ARRAY['contents','locations','acquisitions','extractions','cm_aliases'] LOOP
  EXECUTE format('CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON evidence_archive.%I FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()',t);
 END LOOP;
END $$;
REVOKE ALL ON SCHEMA evidence_archive FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA evidence_archive FROM PUBLIC;
GRANT USAGE ON SCHEMA evidence_archive TO egi_library_operator,egi_archive_writer;
COMMIT;
