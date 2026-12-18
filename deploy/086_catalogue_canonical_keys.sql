-- EGI-224: Repair derived identity metadata produced by a pre-fix non-ISO upgrade.
BEGIN;
UPDATE address_catalog.snapshots SET build_key=address_catalog.build_key(release_date,
 street_receipt->>'sha256',access_receipt->>'sha256',mapping_version,normalization_version)
WHERE build_key IS DISTINCT FROM address_catalog.build_key(release_date,
 street_receipt->>'sha256',access_receipt->>'sha256',mapping_version,normalization_version);
-- Unique build identity fails safely on conflicting historical identities; never delete a snapshot.
COMMIT;
