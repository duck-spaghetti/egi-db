CREATE FUNCTION api.adoption_stage(p_catalogue uuid,p_preparation uuid,p_version uuid,p_request uuid,
    p_expected bigint,p_pins uuid[] DEFAULT NULL,p_detach boolean DEFAULT false,p_pairs jsonb DEFAULT '[]',
    p_source uuid DEFAULT NULL) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'adopt'); prep preparation.preparations;
    old catalogue.adoptions; a catalogue.adoptions; n bigint;
    digest text:=access.digest(jsonb_build_array(p_preparation,p_version,p_expected,p_pins,p_detach,p_pairs,p_source));
BEGIN
    PERFORM catalogue.input_access(p_preparation,who,true,
        CASE WHEN p_detach AND p_pairs='[]' THEN p_catalogue END);
    SELECT * INTO prep FROM preparation.preparations WHERE preparation_id=p_preparation;
    PERFORM access.authorize(prep.intake_for IS NULL OR (prep.intake_for=p_catalogue AND NOT p_detach
        AND access.member('egi_app_editor') AND access.allowed(who,'catalogue',p_catalogue,'moderate')));
    SELECT * INTO a FROM catalogue.adoptions
        WHERE catalogue_id=p_catalogue AND actor_id=who AND request_key=p_request;
    IF FOUND THEN
        PERFORM access.check_version(a.request_digest=digest);
        IF p_pairs<>'[]' THEN PERFORM catalogue.review_inputs(a,who,true,p_pairs); END IF;
        IF NOT access.member('egi_app_editor') THEN PERFORM catalogue.check_machine(a,who,'adopt'); END IF;
        RETURN catalogue.stage_result(a);
    END IF;
    SELECT * INTO old FROM catalogue.adoptions
        WHERE catalogue_id=p_catalogue AND preparation_id=p_preparation AND status='applied';
    PERFORM access.check_version((SELECT revision=p_expected FROM catalogue.catalogues WHERE catalogue_id=p_catalogue)
        AND NOT EXISTS(SELECT FROM catalogue.adoptions WHERE catalogue_id=p_catalogue
            AND preparation_id=p_preparation AND status='pending'));
    PERFORM access.check_input(p_request IS NOT NULL AND jsonb_typeof(p_pairs)='array'
        AND (NOT p_detach OR (old.adoption_id IS NOT NULL AND NOT old.detached
            AND p_version=old.version_id AND p_pins IS NULL)),
        'invalid_adoption');
    PERFORM preparation.check_pin(p_preparation,p_version);
    INSERT INTO catalogue.adoptions(catalogue_id,preparation_id,version_id,prior,detached,status,
        revision,request_key,request_digest,actor_id,source_id)
    VALUES(p_catalogue,p_preparation,p_version,old.adoption_id,p_detach,'pending',p_expected,
        p_request,digest,who,p_source) RETURNING * INTO a;
    IF NOT p_detach THEN
        INSERT INTO catalogue.adoption_members(adoption_id,preparation_id,version_id,item_id,item_version)
            SELECT a.adoption_id,p_preparation,p_version,m.item_id,m.item_version
            FROM preparation.members m JOIN preparation.item_versions v USING(item_version)
            WHERE m.version_id=p_version AND v.state='ready' AND (p_pins IS NULL OR m.item_version=ANY(p_pins));
        GET DIAGNOSTICS n=ROW_COUNT;
        PERFORM access.check_version(p_pins IS NULL OR cardinality(p_pins)=n);
    END IF;
    IF NOT access.member('egi_app_editor') THEN
        PERFORM access.authorize(p_pairs='[]');
        PERFORM catalogue.check_machine(a,who,'adopt');
    END IF;
    PERFORM catalogue.compare(a.adoption_id,p_pairs);
    IF p_pairs<>'[]' THEN PERFORM catalogue.review_inputs(a,who,true,p_pairs); END IF;
    PERFORM catalogue.log(p_catalogue,who,'stage','Pending selection',catalogue.stage_result(a),false);
    RETURN catalogue.stage_result(a);
END $$;

CREATE FUNCTION catalogue.pending(cid uuid,aid uuid,expected uuid,who uuid,stale_ok boolean DEFAULT false)
RETURNS catalogue.adoptions LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE a catalogue.adoptions;
BEGIN
    SELECT * INTO a FROM catalogue.adoptions WHERE catalogue_id=cid AND adoption_id=aid FOR UPDATE;
    PERFORM access.check_version(FOUND AND a.status='pending' AND a.token=expected AND (stale_ok OR
        a.revision=(SELECT revision FROM catalogue.catalogues WHERE catalogue_id=cid)));
    IF NOT stale_ok THEN
        PERFORM catalogue.input_access(a.preparation_id,who,true,CASE WHEN a.detached THEN cid END);
    END IF;
    RETURN a;
END $$;

CREATE FUNCTION api.adoption_cancel(p_catalogue uuid,p_adoption uuid,p_token uuid,p_reason text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'moderate');
BEGIN
    PERFORM catalogue.pending(p_catalogue,p_adoption,p_token,who,true);
    UPDATE catalogue.adoptions SET status='cancelled' WHERE adoption_id=p_adoption;
    PERFORM catalogue.log(p_catalogue,who,'cancel',p_reason,jsonb_build_object('adoption_id',p_adoption),false);
END $$;

CREATE FUNCTION api.adoption_preview(p_catalogue uuid,p_adoption uuid,p_limit int DEFAULT 100,
    p_offset int DEFAULT 0) RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'read',false); a catalogue.adoptions; candidate boolean;
BEGIN
    SELECT * INTO a FROM catalogue.adoptions WHERE catalogue_id=p_catalogue AND adoption_id=p_adoption;
    PERFORM access.authorize(FOUND);
    PERFORM catalogue.input_access(a.preparation_id,who,false,CASE WHEN a.detached THEN p_catalogue END);
    PERFORM catalogue.review_inputs(a,who,false);
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0,'invalid_page');
    candidate:=a.revision=(SELECT revision FROM catalogue.catalogues WHERE catalogue_id=p_catalogue);
    RETURN catalogue.stage_result(a)||jsonb_build_object('current',candidate AND a.status='pending',
        'cases',coalesce((SELECT jsonb_agg(to_jsonb(x)) FROM (
            SELECT h.* FROM catalogue.match_candidates h WHERE h.adoption_id=p_adoption
                ORDER BY h.candidate_id LIMIT p_limit OFFSET p_offset) x),'[]'),
        'changes',coalesce((WITH selected AS (
            SELECT m.item_id,m.item_version FROM catalogue.adoption_members m WHERE m.adoption_id=p_adoption
        ), former AS (
            SELECT m.item_id,m.item_version FROM catalogue.adoption_members m WHERE m.adoption_id=a.prior
        ), compared AS (
            SELECT item_id,s.item_version,f.item_version AS previous,
                CASE WHEN f.item_id IS NULL THEN 'added' WHEN s.item_id IS NULL THEN 'removed'
                    WHEN s.item_version<>f.item_version THEN 'changed' ELSE 'unchanged' END AS status
            FROM selected s FULL JOIN former f USING(item_id)
        )
        SELECT jsonb_agg(to_jsonb(x)) FROM (SELECT * FROM compared WHERE status<>'unchanged'
            ORDER BY item_id LIMIT p_limit OFFSET p_offset) x),'[]'));
END $$;
