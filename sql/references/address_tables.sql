-- Preserve the ANNCSU normalization, source coordinates, interpolation bounds
-- and per-street count checks in a single installed definition per operation.
CREATE TABLE geo.address_builds (
 snapshot_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 dataset text NOT NULL DEFAULT 'anncsu-058091' CHECK(dataset='anncsu-058091'),
 release_date date NOT NULL,
 mapping_version text NOT NULL,
 normalization_version text NOT NULL,
 build_key text NOT NULL UNIQUE,
 output_hashes jsonb NOT NULL,
 street_receipt jsonb NOT NULL,
 access_receipt jsonb NOT NULL,
 expected_streets bigint NOT NULL CHECK(expected_streets>0),
 expected_accesses bigint NOT NULL CHECK(expected_accesses>=0),
 sealed boolean NOT NULL DEFAULT false,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 sealed_at timestamptz
);
CREATE TABLE geo.streets (
 snapshot_id uuid NOT NULL REFERENCES geo.address_builds,
 street_id text NOT NULL CHECK(street_id ~ '^[0-9]{1,10}$'),
 municipality_code text NOT NULL CHECK(municipality_code='058091'),
 name text NOT NULL CHECK(length(btrim(name)) BETWEEN 1 AND 150),
 display_name text CHECK(display_name IS NULL OR length(btrim(display_name)) BETWEEN 1 AND 200),
 declared_accesses bigint NOT NULL CHECK(declared_accesses>=0),
 source_fields jsonb NOT NULL DEFAULT '{}' CHECK(jsonb_typeof(source_fields)='object'),
 representative_access_id text,
 PRIMARY KEY(snapshot_id,street_id)
);
CREATE TABLE geo.civic_numbers (
 snapshot_id uuid NOT NULL,
 access_id text NOT NULL CHECK(access_id ~ '^[0-9]{1,15}$'),
 street_id text NOT NULL,
 civic text NOT NULL CHECK(length(civic)<=5),
 exponent text NOT NULL DEFAULT '' CHECK(length(exponent)<=15),
 specificity text NOT NULL DEFAULT '' CHECK(length(specificity)<=5),
 metric text NOT NULL DEFAULT '' CHECK(length(metric)<=6),
 snc text NOT NULL DEFAULT '' CHECK(length(snc)<=5),
 longitude double precision,
 latitude double precision,
 method text NOT NULL DEFAULT '' CHECK(method IN ('','1','2','3','4','5')),
 source_fields jsonb NOT NULL DEFAULT '{}' CHECK(jsonb_typeof(source_fields)='object'),
 point_m public.geometry(Point,7792),
 PRIMARY KEY(snapshot_id,access_id),
 FOREIGN KEY(snapshot_id,street_id) REFERENCES geo.streets,
 UNIQUE(snapshot_id,street_id,civic,exponent,specificity,metric,snc),
 CHECK(civic<>'' OR metric<>'' OR snc<>''),
 CHECK((longitude IS NULL AND latitude IS NULL) OR
       (longitude IS NOT NULL AND latitude IS NOT NULL AND longitude BETWEEN 11.9 AND 13
        AND latitude BETWEEN 41.5 AND 42.3 AND method<>''))
);
CREATE INDEX catalog_access_street ON geo.civic_numbers(snapshot_id,street_id);
CREATE INDEX catalog_access_point ON geo.civic_numbers USING gist(point_m) WHERE point_m IS NOT NULL;
ALTER TABLE geo.streets ADD CONSTRAINT representative_access_fk
 FOREIGN KEY(snapshot_id,representative_access_id) REFERENCES geo.civic_numbers(snapshot_id,access_id);
CREATE TABLE geo.active_address_builds (
 singleton boolean PRIMARY KEY DEFAULT true CHECK(singleton),
 snapshot_id uuid NOT NULL REFERENCES geo.address_builds
);
