CREATE FUNCTION api.verify_listing(p_catalogue uuid,p_listing uuid,p_version uuid,p_status text,
    p_method text,p_reason text,p_until timestamptz DEFAULT NULL) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'verify'); id uuid;
BEGIN
    PERFORM access.check_version(EXISTS(SELECT FROM catalogue.listings WHERE catalogue_id=p_catalogue
        AND listing_id=p_listing AND state='current' AND head=p_version));
    INSERT INTO catalogue.verifications(listing_version,status,actor_id,method,reason,valid_until)
        VALUES(p_version,p_status,who,p_method,p_reason,p_until) RETURNING verification_id INTO id;
    PERFORM catalogue.log(p_catalogue,who,'verify',p_reason,jsonb_build_object('verification_id',id));
    RETURN id;
END $$;

CREATE FUNCTION catalogue.record_withdrawal() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE attributed catalogue.exclusions;
BEGIN
    SELECT * INTO attributed FROM catalogue.exclusions WHERE listing_id=NEW.listing_id LIMIT 1;
    INSERT INTO catalogue.moderation_withdrawals(catalogue_id,listing_id,listing_version,actor_id,reason)
        VALUES(NEW.catalogue_id,NEW.listing_id,NEW.head,
            coalesce(attributed.actor_id,access.actor(true,NEW.catalogue_id)),
            coalesce(attributed.reason,'Explicit withdrawal without active support'));
    PERFORM catalogue.invalidate(NEW.catalogue_id,true);
    RETURN NULL;
END $$;
CREATE TRIGGER apply_withdrawal AFTER UPDATE OF state ON catalogue.listings
    FOR EACH ROW WHEN(NEW.state='withdrawn' AND OLD.state='current') EXECUTE FUNCTION catalogue.record_withdrawal();

CREATE FUNCTION api.withdraw_listing(p_catalogue uuid,p_listing uuid,p_version uuid,p_reason text)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'moderate'); id uuid;
BEGIN
    PERFORM access.check_version(EXISTS(SELECT FROM catalogue.listings WHERE catalogue_id=p_catalogue
        AND listing_id=p_listing AND head=p_version AND state='current'));
    PERFORM catalogue.install_group(p_catalogue,who,p_listing,NULL,'{}','{}',p_reason);
    SELECT withdrawal_id INTO id FROM catalogue.moderation_withdrawals
        WHERE listing_id=p_listing AND reinstated_at IS NULL;
    PERFORM catalogue.refresh_requests(p_catalogue);
    PERFORM catalogue.log(p_catalogue,who,'withdraw',p_reason,jsonb_build_object('withdrawal_id',id));
    RETURN id;
END $$;

CREATE FUNCTION api.reinstate_listing(p_catalogue uuid,p_withdrawal uuid,p_reason text) RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'moderate'); w catalogue.moderation_withdrawals;
BEGIN
    SELECT * INTO w FROM catalogue.moderation_withdrawals
        WHERE catalogue_id=p_catalogue AND withdrawal_id=p_withdrawal AND reinstated_at IS NULL FOR UPDATE;
    PERFORM access.check_version(FOUND AND NOT EXISTS(
        SELECT FROM catalogue.support s WHERE s.listing_version=w.listing_version AND NOT EXISTS(
            SELECT FROM catalogue.adoptions a JOIN catalogue.adoption_members m USING(adoption_id)
            WHERE a.catalogue_id=p_catalogue AND a.status='applied' AND m.item_version=s.item_version)));
    UPDATE catalogue.moderation_withdrawals SET reinstated_by=who,reinstated_at=clock_timestamp(),
        reinstatement_reason=p_reason WHERE withdrawal_id=p_withdrawal;
    UPDATE catalogue.listings SET state='current' WHERE listing_id=w.listing_id AND state='withdrawn';
    PERFORM access.check_version(FOUND);
    INSERT INTO catalogue.offer_assignments SELECT p_catalogue,item_id,w.listing_id
        FROM catalogue.support WHERE listing_version=w.listing_version;
    DELETE FROM catalogue.exclusions WHERE listing_id=w.listing_id;
    PERFORM catalogue.refresh_requests(p_catalogue);
    PERFORM catalogue.invalidate(p_catalogue,true);
    RETURN catalogue.log(p_catalogue,who,'reinstate',p_reason,jsonb_build_object('withdrawal_id',p_withdrawal));
END $$;

CREATE FUNCTION api.withdrawal_status(p_catalogue uuid,p_preparation uuid,p_keys text[])
RETURNS TABLE(item_key text,withdrawal_id uuid,listing_id uuid,revision bigint)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'read',false);
BEGIN
    PERFORM catalogue.input_access(p_preparation,who,false);
    PERFORM access.check_input(cardinality(p_keys) BETWEEN 1 AND 10000,'invalid_keys');
    RETURN QUERY SELECT i.item_key,w.withdrawal_id,coalesce(o.listing_id,w.listing_id),c.revision
        FROM preparation.items i JOIN catalogue.catalogues c ON c.catalogue_id=p_catalogue
        LEFT JOIN catalogue.offer_assignments o ON o.catalogue_id=p_catalogue AND o.item_id=i.item_id
        LEFT JOIN catalogue.exclusions e ON e.catalogue_id=p_catalogue AND e.item_id=i.item_id
        LEFT JOIN catalogue.moderation_withdrawals w ON w.listing_id=e.listing_id AND w.reinstated_at IS NULL
        WHERE i.preparation_id=p_preparation AND i.item_key=ANY(p_keys) ORDER BY i.item_key;
END $$;
