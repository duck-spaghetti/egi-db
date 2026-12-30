-- No seed rows. A failed operation rolls back the global and local cache
-- versions in the same transaction as the decision.
CREATE FUNCTION catalogue.invalidate(cid uuid,policy boolean) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    UPDATE catalogue.catalogues SET public_sequence=public_sequence+1,
        policy_version=policy_version+policy::int WHERE catalogue_id=cid;
    INSERT INTO catalogue.public_state(singleton,generation) VALUES(true,1)
        ON CONFLICT(singleton) DO UPDATE SET generation=catalogue.public_state.generation+1;
END $$;

CREATE FUNCTION geo.point(lon double precision,lat double precision) RETURNS public.geometry
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF lon IS NULL AND lat IS NULL THEN RETURN NULL; END IF;
    PERFORM access.check_input(lon BETWEEN -180 AND 180 AND lat BETWEEN -90 AND 90,'invalid_point');
    RETURN public.ST_SetSRID(public.ST_MakePoint(lon,lat),4326);
END $$;

CREATE FUNCTION catalogue.route(r catalogue.reports) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    UPDATE catalogue.assignments SET retired_at=clock_timestamp()
        WHERE report_id=r.report_id AND retired_at IS NULL;
    INSERT INTO catalogue.assignments(report_id,revision,territory_id,revision_id)
        SELECT r.report_id,r.revision,t.territory_id,t.revision_id FROM catalogue.catalogues c
        JOIN catalogue.territories t USING(configuration_id)
        JOIN geo.territory_revisions b USING(territory_id,revision_id)
        WHERE c.catalogue_id=r.catalogue_id AND public.ST_Covers(b.boundary,r.point);
    IF NOT FOUND THEN
        INSERT INTO catalogue.assignments(report_id,revision) VALUES(r.report_id,r.revision);
    END IF;
END $$;

CREATE FUNCTION catalogue.route_new() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM catalogue.route(NEW);
    RETURN NULL;
END $$;
CREATE TRIGGER route_report AFTER INSERT ON catalogue.reports FOR EACH ROW EXECUTE FUNCTION catalogue.route_new();
