BEGIN;
SELECT 1 / CASE WHEN NOT EXISTS(SELECT FROM address_catalog.snapshots WHERE build_key IS DISTINCT FROM
 address_catalog.build_key(release_date,street_receipt->>'sha256',access_receipt->>'sha256',
 mapping_version,normalization_version)) THEN 1 ELSE 0 END;
ROLLBACK;
