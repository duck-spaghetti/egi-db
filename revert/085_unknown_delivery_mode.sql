BEGIN;
-- Never rewrite immutable history as an invented delivery mode.
ALTER TABLE data.service_revisions
 DROP CONSTRAINT service_revisions_delivery_mode_check,
 ADD CONSTRAINT service_revisions_delivery_mode_check
 CHECK (delivery_mode IN ('in_person','telephone','online','itinerant'));
COMMIT;
