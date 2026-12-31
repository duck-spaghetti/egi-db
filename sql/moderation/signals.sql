CREATE FUNCTION catalogue.intake_ready(pid uuid,pin uuid) RETURNS boolean
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT NOT EXISTS(SELECT FROM preparation.preparations WHERE preparation_id=pid AND intake_for IS NOT NULL)
        OR EXISTS(SELECT FROM catalogue.entries e JOIN catalogue.reports r USING(report_id)
            JOIN preparation.item_versions v ON v.item_id=r.item_id
            WHERE r.kind='new_service' AND e.state='accepted' AND e.accepted_version=pin AND v.item_version=pin
            AND v.preparation_id=pid)
$$;
CREATE FUNCTION catalogue.intake_guard() RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF EXISTS(SELECT FROM preparation.preparations WHERE preparation_id=NEW.preparation_id AND intake_for IS NOT NULL)
    THEN
        PERFORM access.authorize(catalogue.intake_ready(NEW.preparation_id,NEW.item_version));
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER reviewed_intake BEFORE INSERT ON catalogue.adoption_members
    FOR EACH ROW EXECUTE FUNCTION catalogue.intake_guard();

CREATE FUNCTION catalogue.signal_change() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE row record; rid uuid; payload jsonb;
BEGIN
    FOR row IN SELECT l.* FROM catalogue.offer_assignments o JOIN catalogue.listings l USING(catalogue_id,listing_id)
        WHERE o.item_id=NEW.item_id AND l.anchor IS NULL AND l.state='current'
    LOOP
        payload:=jsonb_build_object('event','input_changed','previous',NEW.prior,'pin',NEW.item_version);
        INSERT INTO catalogue.reports(actor_id,request_key,request_digest,kind,catalogue_id,
            listing_id,listing_version,item_id,item_version)
            VALUES(NEW.actor_id,gen_random_uuid(),access.digest(payload),'source_change',row.catalogue_id,
                row.listing_id,row.head,NEW.item_id,NEW.item_version) RETURNING report_id INTO rid;
        INSERT INTO catalogue.entries(report_id,ordinal,body) VALUES(rid,1,payload);
    END LOOP;
    RETURN NULL;
END $$;
CREATE TRIGGER changed_support AFTER INSERT ON preparation.item_versions
    FOR EACH ROW WHEN (NEW.prior IS NOT NULL) EXECUTE FUNCTION catalogue.signal_change();

CREATE FUNCTION catalogue.signal_gap() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE s preparation.sync_versions; rid uuid; row record; payload jsonb;
BEGIN
    SELECT * INTO STRICT s FROM preparation.sync_versions WHERE sync_version=NEW.sync_version;
    payload:=jsonb_build_object('event',NEW.status,'key',NEW.item_key);
    INSERT INTO catalogue.reports(actor_id,request_key,request_digest,kind,preparation_id,item_id,item_version,sync_version)
        VALUES(s.actor_id,gen_random_uuid(),access.digest(payload),'sync_gap',s.preparation_id,
            (SELECT item_id FROM preparation.item_versions WHERE item_version=NEW.item_version),
            NEW.item_version,s.sync_version) RETURNING report_id INTO rid;
    INSERT INTO catalogue.entries(report_id,ordinal,body) VALUES(rid,1,payload);
    FOR row IN SELECT l.* FROM catalogue.offer_assignments o JOIN catalogue.listings l USING(catalogue_id,listing_id)
        JOIN preparation.items i USING(item_id)
        WHERE i.preparation_id=s.preparation_id AND i.item_key=NEW.item_key AND l.state='current'
    LOOP
        payload:=jsonb_build_object('event',NEW.status);
        INSERT INTO catalogue.reports(actor_id,request_key,request_digest,kind,catalogue_id,
            listing_id,listing_version,item_version,sync_version)
            VALUES(s.actor_id,gen_random_uuid(),access.digest(payload),'sync_gap',row.catalogue_id,
                row.listing_id,row.head,NEW.item_version,s.sync_version) RETURNING report_id INTO rid;
        INSERT INTO catalogue.entries(report_id,ordinal,body) VALUES(rid,1,payload);
    END LOOP;
    RETURN NULL;
END $$;
CREATE TRIGGER sync_discrepancy AFTER INSERT ON preparation.sync_entries
    FOR EACH ROW WHEN (NEW.status IN ('missing','conflict','rejected')) EXECUTE FUNCTION catalogue.signal_gap();

CREATE FUNCTION catalogue.signal_candidate() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE a catalogue.adoptions; rid uuid; payload jsonb;
BEGIN
    SELECT * INTO STRICT a FROM catalogue.adoptions WHERE adoption_id=NEW.adoption_id;
    payload:=jsonb_build_object('event',NEW.kind,'basis',NEW.basis,'adoption_id',a.adoption_id);
    INSERT INTO catalogue.reports(actor_id,request_key,request_digest,kind,catalogue_id,
        listing_id,listing_version,candidate_id,item_id,item_version)
        VALUES(a.actor_id,gen_random_uuid(),access.digest(payload),'comparison',a.catalogue_id,
        NEW.listing_id,(SELECT head FROM catalogue.listings WHERE listing_id=NEW.listing_id),
        NEW.candidate_id,NEW.left_item,NEW.left_version) RETURNING report_id INTO rid;
    INSERT INTO catalogue.entries(report_id,ordinal,body) VALUES(rid,1,payload);
    RETURN NULL;
END $$;
CREATE TRIGGER new_comparison AFTER INSERT ON catalogue.match_candidates
    FOR EACH ROW EXECUTE FUNCTION catalogue.signal_candidate();

CREATE FUNCTION catalogue.settle_comparison() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE r catalogue.reports; e catalogue.entries; who uuid;
BEGIN
    IF OLD.status<>'pending' OR NEW.status NOT IN ('applied','cancelled') THEN RETURN NULL; END IF;
    who:=access.actor(true,NEW.catalogue_id);
    FOR r IN
        SELECT q.* FROM catalogue.reports q WHERE q.catalogue_id=NEW.catalogue_id AND
            ((q.kind='comparison' AND EXISTS(SELECT FROM catalogue.match_candidates h
                WHERE h.adoption_id=NEW.adoption_id AND h.candidate_id=q.candidate_id))
            OR (q.kind='source_change' AND NEW.status='applied' AND EXISTS(
                SELECT FROM catalogue.match_candidates h WHERE h.adoption_id=NEW.adoption_id
                AND h.left_version=q.item_version AND h.listing_id=q.listing_id)))
            FOR UPDATE
    LOOP
        SELECT * INTO STRICT e FROM catalogue.entries WHERE report_id=r.report_id;
        IF e.state='deferred' AND NEW.status='applied' THEN
            RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='deferred_comparison';
        END IF;
        IF e.state IN ('open','deferred') THEN
            PERFORM catalogue.report_log(r,e.entry_id,who,NEW.status,'Selection completed',
                jsonb_build_object('adoption_id',NEW.adoption_id));
            UPDATE catalogue.entries SET state='resolved' WHERE entry_id=e.entry_id;
        END IF;
    END LOOP;
    RETURN NULL;
END $$;
CREATE TRIGGER settle_adoption AFTER UPDATE OF status ON catalogue.adoptions
    FOR EACH ROW EXECUTE FUNCTION catalogue.settle_comparison();
