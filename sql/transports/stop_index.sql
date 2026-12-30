-- One stop can serve many patterns. The short, non-unique key lets
-- the B-tree group repeated keys while the primary key keeps each service.
CREATE INDEX departures_by_stop ON transports.departures(version_key,stop_id);
COMMENT ON INDEX transports.departures_by_stop IS
    'Compact edition and stop lookup for scheduled departures, including route-filtered batches.';
