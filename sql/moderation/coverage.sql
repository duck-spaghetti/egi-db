CREATE FUNCTION api.position_impacts(p_catalogue uuid,p_location uuid)
RETURNS TABLE(listing_id uuid,listing_version uuid,binding_id uuid,binding_version uuid)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM catalogue.authorize(p_catalogue,'verify',false);
    RETURN QUERY SELECT l.listing_id,l.head,b.binding_id,b.binding_version FROM catalogue.listings l
        JOIN catalogue.listing_versions v ON v.listing_version=l.head
        JOIN cards.service_at_location b ON b.revision_id=v.revision_id
        WHERE l.catalogue_id=p_catalogue AND l.state='current' AND b.location_revision=p_location
        ORDER BY l.listing_id,b.binding_id;
END $$;

CREATE FUNCTION api.service_area(p_catalogue uuid,p_listing uuid,p_version uuid,p_territory uuid,
    p_eligible boolean,p_reason text) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'verify'); id uuid;
BEGIN
    INSERT INTO geo.service_coverage(catalogue_id,listing_id,listing_version,territory_id,revision_id,
        eligible,explanation,actor_id)
        SELECT p_catalogue,p_listing,p_version,p_territory,t.revision_id,p_eligible,p_reason,who
        FROM catalogue.catalogues c JOIN catalogue.territories t USING(configuration_id)
        JOIN catalogue.listings l USING(catalogue_id)
        WHERE c.catalogue_id=p_catalogue AND t.territory_id=p_territory AND l.listing_id=p_listing
            AND l.head=p_version AND l.state='current' RETURNING membership_id INTO id;
    PERFORM access.check_version(FOUND);
    PERFORM catalogue.log(p_catalogue,who,'area',p_reason,jsonb_build_object('membership_id',id));
    RETURN id;
END $$;
