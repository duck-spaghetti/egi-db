GRANT EXECUTE ON FUNCTION api.transport_version TO egi_transport_reader,egi_transport_loader;
GRANT EXECUTE ON FUNCTION api.transport_departures,api.transport_trip_patterns TO egi_transport_reader;
GRANT EXECUTE ON FUNCTION api.transport_begin_load,api.transport_append,api.transport_finish TO egi_transport_loader;
