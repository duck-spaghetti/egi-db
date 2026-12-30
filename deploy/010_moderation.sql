-- Deploy egi_catalogue:010_moderation
-- requires: 008_ai
-- requires: 009_catalogue
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

-- One receipt and one outcome can be visible in several inboxes. Details
-- identifying a submitter are kept apart from both the offer and its review.
CREATE TABLE catalogue.intake_settings (
    catalogue_id uuid PRIMARY KEY REFERENCES catalogue.catalogues,
    enabled boolean NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    changed_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TABLE catalogue.reports (
    report_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    actor_id uuid NOT NULL REFERENCES access.actors,
    request_key uuid NOT NULL,
    request_digest text NOT NULL,
    kind text NOT NULL CHECK(kind IN ('new_service','listing','preparation','source_change','sync_gap','comparison')),
    catalogue_id uuid REFERENCES catalogue.catalogues,
    preparation_id uuid REFERENCES preparation.preparations,
    listing_id uuid,
    listing_version uuid,
    binding_id uuid,
    item_id uuid REFERENCES preparation.items,
    item_version uuid REFERENCES preparation.item_versions,
    candidate_id uuid UNIQUE REFERENCES catalogue.match_candidates,
    sync_version uuid REFERENCES preparation.sync_versions,
    point public.geometry(Point,4326),
    revision bigint NOT NULL DEFAULT 0,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (actor_id,request_key),
    FOREIGN KEY (catalogue_id,listing_id) REFERENCES catalogue.listings(catalogue_id,listing_id),
    FOREIGN KEY (listing_id,listing_version) REFERENCES catalogue.listing_versions(listing_id,listing_version),
    CHECK (num_nonnulls(catalogue_id,preparation_id)=1),
    CHECK ((listing_id IS NULL)=(listing_version IS NULL))
);
CREATE INDEX report_inbox ON catalogue.reports(catalogue_id,created_at,report_id);
CREATE INDEX private_reports ON catalogue.reports(preparation_id,item_id,created_at);
CREATE INDEX support_changes ON catalogue.reports(catalogue_id,listing_id,item_version) WHERE kind='source_change';
CREATE TABLE catalogue.submissions (
    report_id uuid PRIMARY KEY REFERENCES catalogue.reports,
    details jsonb NOT NULL CHECK(jsonb_typeof(details)='object' AND octet_length(details::text)<=8192),
    expires_at timestamptz NOT NULL DEFAULT clock_timestamp()+interval '90 days'
);
CREATE TABLE catalogue.entries (
    entry_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    report_id uuid NOT NULL REFERENCES catalogue.reports,
    ordinal integer NOT NULL CHECK(ordinal>0),
    body jsonb NOT NULL CHECK(jsonb_typeof(body)='object' AND octet_length(body::text)<=131072),
    state text NOT NULL DEFAULT 'open' CHECK(state IN ('open','deferred','dismissed','accepted','resolved')),
    accepted_version uuid REFERENCES preparation.item_versions,
    UNIQUE (report_id,ordinal)
);
CREATE INDEX review_by_version ON catalogue.entries(accepted_version) WHERE accepted_version IS NOT NULL;
CREATE TABLE catalogue.assignments (
    assignment_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    report_id uuid NOT NULL REFERENCES catalogue.reports,
    revision bigint NOT NULL,
    territory_id uuid,
    revision_id uuid,
    assigned_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    retired_at timestamptz,
    FOREIGN KEY (territory_id,revision_id) REFERENCES geo.territory_revisions(territory_id,revision_id),
    CHECK ((territory_id IS NULL)=(revision_id IS NULL))
);
CREATE UNIQUE INDEX one_route ON catalogue.assignments(report_id,territory_id) NULLS NOT DISTINCT
    WHERE retired_at IS NULL;
CREATE INDEX current_inbox ON catalogue.assignments(territory_id,report_id) WHERE retired_at IS NULL;
CREATE TABLE catalogue.decisions (
    decision_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    report_id uuid NOT NULL REFERENCES catalogue.reports,
    entry_id uuid REFERENCES catalogue.entries,
    revision bigint NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    action text NOT NULL CHECK(action IN ('defer','resume','dismiss','accept','resolve','reopen','relocate',
        'correction','applied','cancelled')),
    reason text NOT NULL CHECK(access.has_text(reason)),
    details jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (report_id,revision)
);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.decisions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TABLE catalogue.corrections (
    decision_id uuid PRIMARY KEY REFERENCES catalogue.decisions,
    listing_version uuid REFERENCES catalogue.listing_versions,
    item_version uuid REFERENCES preparation.item_versions,
    CHECK(num_nonnulls(listing_version,item_version)=1)
);
CREATE TABLE catalogue.active_targets (
    catalogue_id uuid NOT NULL,
    listing_id uuid NOT NULL,
    listing_version uuid NOT NULL,
    PRIMARY KEY (catalogue_id,listing_id),
    FOREIGN KEY (catalogue_id,listing_id) REFERENCES catalogue.listings(catalogue_id,listing_id),
    FOREIGN KEY (listing_id,listing_version) REFERENCES catalogue.listing_versions(listing_id,listing_version)
);
CREATE TABLE catalogue.verifications (
    verification_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    listing_version uuid NOT NULL REFERENCES catalogue.listing_versions,
    status text NOT NULL CHECK(status IN ('verified','unknown','disputed','withdrawn')),
    actor_id uuid NOT NULL REFERENCES access.actors,
    method text NOT NULL CHECK(access.has_text(method)),
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    valid_until timestamptz,
    sequence bigint GENERATED ALWAYS AS IDENTITY UNIQUE,
    CHECK (valid_until IS NULL OR valid_until>created_at)
);
CREATE INDEX last_verification ON catalogue.verifications(listing_version,sequence DESC);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.verifications
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TABLE catalogue.moderation_withdrawals (
    withdrawal_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    catalogue_id uuid NOT NULL,
    listing_id uuid NOT NULL,
    listing_version uuid NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    reinstated_by uuid REFERENCES access.actors,
    reinstated_at timestamptz,
    reinstatement_reason text,
    CHECK ((reinstated_at IS NULL AND reinstated_by IS NULL AND reinstatement_reason IS NULL)
        OR (reinstated_at IS NOT NULL AND reinstated_by IS NOT NULL AND access.has_text(reinstatement_reason))),
    FOREIGN KEY (catalogue_id,listing_id) REFERENCES catalogue.listings(catalogue_id,listing_id),
    FOREIGN KEY (listing_id,listing_version) REFERENCES catalogue.listing_versions(listing_id,listing_version)
);
CREATE UNIQUE INDEX active_withdrawal ON catalogue.moderation_withdrawals(listing_id) WHERE reinstated_at IS NULL;
CREATE TABLE catalogue.public_state (
    singleton boolean PRIMARY KEY DEFAULT true CHECK(singleton),
    generation bigint NOT NULL DEFAULT 0
);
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

CREATE FUNCTION api.intake_setting(p_catalogue uuid,p_enabled boolean DEFAULT NULL,p_reason text DEFAULT NULL)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid;
BEGIN
    IF p_enabled IS NOT NULL THEN
        who:=catalogue.authorize(p_catalogue,'manage');
        INSERT INTO catalogue.intake_settings(catalogue_id,enabled,actor_id,reason)
            VALUES(p_catalogue,p_enabled,who,p_reason)
            ON CONFLICT(catalogue_id) DO UPDATE SET enabled=p_enabled,actor_id=who,reason=p_reason,
                changed_at=clock_timestamp();
        PERFORM catalogue.log(p_catalogue,who,'intake',p_reason,jsonb_build_object('enabled',p_enabled),false);
        PERFORM catalogue.invalidate(p_catalogue,false);
    ELSIF access.member('egi_app_editor') THEN
        PERFORM catalogue.authorize(p_catalogue,'read',false);
    ELSE
        PERFORM access.machine();
    END IF;
    RETURN EXISTS(SELECT FROM catalogue.intake_settings s JOIN catalogue.catalogues c USING(catalogue_id)
        WHERE s.catalogue_id=p_catalogue AND c.enabled AND s.enabled);
END $$;

CREATE FUNCTION catalogue.identity_group(cid uuid,lid uuid) RETURNS TABLE(subject_id uuid)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH RECURSIVE linked(id) AS (
        SELECT lid UNION
        SELECT CASE WHEN a.old_id=l.id THEN a.listing_id ELSE a.old_id END
        FROM linked l JOIN catalogue.identity_aliases a ON a.catalogue_id=cid
            AND l.id IN (a.old_id,a.listing_id)
    )
    SELECT id FROM linked
$$;

-- Evaluate these against current policy even for a historical snapshot.
CREATE FUNCTION catalogue.visible(cid uuid,lid uuid) RETURNS boolean
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT CASE WHEN NOT EXISTS(SELECT FROM access.visibility_policies WHERE catalogue_id=cid AND kind='listing')
        AND NOT EXISTS(SELECT FROM catalogue.moderation_withdrawals WHERE catalogue_id=cid AND reinstated_at IS NULL)
        THEN true ELSE NOT EXISTS(SELECT FROM catalogue.identity_group(cid,lid) x
            WHERE access.hidden(cid,'listing',x.subject_id) OR EXISTS(SELECT FROM catalogue.moderation_withdrawals w
            WHERE w.listing_id=x.subject_id AND w.reinstated_at IS NULL)) END
$$;

CREATE FUNCTION api.report_submit(p_scope uuid,p_request uuid,p_kind text,p_entries jsonb,
    p_version uuid DEFAULT NULL,p_binding uuid DEFAULT NULL,p_lon double precision DEFAULT NULL,
    p_lat double precision DEFAULT NULL,p_private jsonb DEFAULT '{}') RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(true,p_scope); rid uuid:=gen_random_uuid(); existing catalogue.reports;
    cid uuid; pid uuid; target uuid; version uuid; pin uuid; item uuid; intake uuid; updated jsonb;
    digest text:=access.digest(jsonb_build_array(p_scope,p_kind,p_entries,p_version,p_binding,p_lon,p_lat,p_private));
BEGIN
    PERFORM access.check_input(p_request IS NOT NULL AND p_kind IN ('new_service','listing','preparation')
        AND jsonb_typeof(p_entries)='array' AND jsonb_array_length(p_entries) BETWEEN 1 AND 50
        AND NOT EXISTS(SELECT FROM jsonb_array_elements(p_entries) x WHERE jsonb_typeof(x)<>'object'
            OR x='{}' OR octet_length(x::text)>131072)
        AND (p_kind<>'new_service' OR (jsonb_array_length(p_entries)=1 AND p_version IS NULL))
        AND (p_kind<>'new_service' OR p_binding IS NULL),'invalid_report');
    IF p_kind='preparation' THEN
        pid:=p_scope;
        PERFORM access.authorize(access.member('egi_app_editor'));
        PERFORM preparation.authorize(pid,'read');
    ELSE
        cid:=p_scope;
        IF access.member('egi_app_editor') THEN
            PERFORM catalogue.authorize(cid,'read');
        ELSE
            PERFORM access.authorize(access.member('egi_intake'));
        END IF;
    END IF;
    PERFORM pg_advisory_xact_lock(hashtextextended(who::text||p_request::text,710));
    SELECT * INTO existing FROM catalogue.reports WHERE actor_id=who AND request_key=p_request;
    IF FOUND THEN
        PERFORM access.check_version(existing.request_digest=digest);
        RETURN existing.report_id;
    END IF;
    IF cid IS NOT NULL THEN
        SELECT intake_id INTO intake FROM catalogue.catalogues WHERE catalogue_id=cid AND enabled FOR SHARE;
        PERFORM access.authorize(FOUND AND (access.member('egi_app_editor')
            OR EXISTS(SELECT FROM catalogue.intake_settings WHERE catalogue_id=cid AND enabled)));
    END IF;
    IF p_kind='new_service' THEN
        PERFORM FROM preparation.preparations WHERE preparation_id=intake FOR UPDATE;
        updated:=preparation.write_item(intake,who,jsonb_build_object('key',rid::text,'kind','service',
            'state','partial','expected',NULL,'body',p_entries->0),'Submitted for review','intake');
        PERFORM preparation.note(intake,who,'intake','Received service',updated);
        item:=(updated->>'item_id')::uuid;
        pin:=(updated->>'item_version')::uuid;
    ELSIF p_kind='listing' THEN
        SELECT t.listing_id,t.listing_version INTO target,version FROM catalogue.active_targets t
            JOIN catalogue.listing_versions v USING(listing_version)
            JOIN cards.service_revisions s ON s.revision_id=v.revision_id
            WHERE t.catalogue_id=cid AND t.listing_version=p_version
            AND catalogue.visible(cid,t.listing_id)
            AND ((p_binding IS NULL AND (s.delivery_mode IN ('online','telephone') OR
                NOT EXISTS(SELECT FROM cards.service_at_location b WHERE b.revision_id=v.revision_id)))
              OR (s.delivery_mode NOT IN ('online','telephone') AND EXISTS(
                SELECT FROM cards.service_at_location b
                JOIN cards.entity_revisions e ON e.revision_id=b.location_revision
                WHERE b.revision_id=v.revision_id AND (p_binding IS NULL OR b.binding_id=p_binding)
                AND NOT access.hidden(cid,'location',e.entity_id))));
        PERFORM access.authorize(FOUND);
    ELSE
        SELECT v.item_id,v.item_version INTO item,pin FROM preparation.item_versions v
            WHERE v.item_version=p_version AND v.preparation_id=pid
                AND (p_binding IS NULL OR EXISTS(SELECT FROM cards.service_at_location b
                    WHERE b.revision_id=v.revision_id AND b.binding_id=p_binding));
        PERFORM access.authorize(FOUND);
    END IF;
    INSERT INTO catalogue.reports(report_id,actor_id,request_key,request_digest,kind,catalogue_id,preparation_id,
        listing_id,listing_version,binding_id,item_id,item_version,point)
        VALUES(rid,who,p_request,digest,p_kind,cid,pid,target,version,p_binding,item,pin,geo.point(p_lon,p_lat));
    INSERT INTO catalogue.entries(report_id,ordinal,body)
        SELECT rid,ord,x FROM jsonb_array_elements(p_entries) WITH ORDINALITY a(x,ord);
    IF p_private<>'{}' THEN INSERT INTO catalogue.submissions(report_id,details) VALUES(rid,p_private); END IF;
    RETURN rid;
END $$;

CREATE FUNCTION catalogue.report_access(scope uuid,rid uuid,writing boolean) RETURNS catalogue.reports
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE r catalogue.reports;
BEGIN
    SELECT * INTO r FROM catalogue.reports WHERE report_id=rid AND coalesce(catalogue_id,preparation_id)=scope;
    PERFORM access.authorize(FOUND);
    IF r.catalogue_id IS NOT NULL THEN
        PERFORM catalogue.authorize(scope,'moderate',writing);
    ELSE
        PERFORM preparation.authorize(scope,'edit',writing);
    END IF;
    IF writing THEN
        SELECT * INTO r FROM catalogue.reports WHERE report_id=rid FOR UPDATE;
    END IF;
    RETURN r;
END $$;

CREATE FUNCTION api.report_inbox(p_scope uuid,p_private boolean DEFAULT false,p_territory uuid DEFAULT NULL,
    p_all boolean DEFAULT false,p_limit int DEFAULT 100,p_offset int DEFAULT 0) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF p_private THEN
        PERFORM preparation.authorize(p_scope,'edit',false);
    ELSE
        PERFORM catalogue.authorize(p_scope,'moderate',false);
    END IF;
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0,'invalid_page');
    RETURN QUERY SELECT jsonb_build_object('report_id',r.report_id,'kind',r.kind,'revision',r.revision,
        'created_at',r.created_at,'open',count(*) FILTER(WHERE e.state='open'),
        'deferred',count(*) FILTER(WHERE e.state='deferred'))
        FROM catalogue.reports r JOIN catalogue.entries e USING(report_id)
        WHERE CASE WHEN p_private THEN r.preparation_id=p_scope ELSE r.catalogue_id=p_scope END
          AND (p_all OR EXISTS(SELECT FROM catalogue.assignments a WHERE a.report_id=r.report_id
            AND a.retired_at IS NULL AND a.territory_id IS NOT DISTINCT FROM p_territory))
        GROUP BY r.report_id ORDER BY r.created_at DESC,r.report_id LIMIT p_limit OFFSET p_offset;
END $$;

CREATE FUNCTION api.report_detail(p_scope uuid,p_report uuid,p_contact boolean DEFAULT false) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE r catalogue.reports:=catalogue.report_access(p_scope,p_report,false); contact jsonb;
    pid uuid; restricted boolean:=false;
BEGIN
    IF p_contact THEN
        PERFORM access.need(CASE WHEN r.catalogue_id IS NULL THEN 'preparation' ELSE 'catalogue' END,
            p_scope,'evidence',false);
        SELECT details INTO contact FROM catalogue.submissions WHERE report_id=p_report AND expires_at>clock_timestamp();
    END IF;
    -- Keep catalogue review available after losing access to an input.
    -- Keep the event visible and withhold the private item and its version.
    IF r.catalogue_id IS NOT NULL AND r.kind IN ('source_change','comparison','sync_gap') THEN
        IF r.kind='sync_gap' THEN
            SELECT preparation_id INTO pid FROM preparation.sync_versions WHERE sync_version=r.sync_version;
        ELSE
            SELECT preparation_id INTO pid FROM preparation.items WHERE item_id=r.item_id;
        END IF;
        restricted:=NOT (preparation.live(pid) AND access.allowed(access.actor(false,p_scope),'preparation',pid,'read'));
    END IF;
    RETURN (to_jsonb(r)-'request_key'-'request_digest'-'point'-
        CASE WHEN restricted THEN ARRAY['item_id','item_version','sync_version'] ELSE '{}'::text[] END)||jsonb_build_object(
        'contact',contact,'longitude',public.ST_X(r.point),'latitude',public.ST_Y(r.point),
        'entries',(SELECT jsonb_agg(CASE WHEN restricted AND r.kind='source_change'
            THEN jsonb_set(to_jsonb(x),'{body}',x.body-'pin'-'previous') ELSE to_jsonb(x) END ORDER BY ordinal)
            FROM catalogue.entries x WHERE report_id=p_report),
        'routes',(SELECT jsonb_agg(to_jsonb(x) ORDER BY assignment_id)
            FROM catalogue.assignments x WHERE report_id=p_report),
        'history',coalesce((SELECT jsonb_agg(to_jsonb(x) ORDER BY revision)
            FROM catalogue.decisions x WHERE report_id=p_report),'[]'));
END $$;

CREATE FUNCTION catalogue.report_log(r catalogue.reports,eid uuid,who uuid,op text,note text,payload jsonb)
RETURNS uuid LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE id uuid;
BEGIN
    UPDATE catalogue.reports SET revision=revision+1 WHERE report_id=r.report_id AND revision=r.revision;
    PERFORM access.check_version(FOUND);
    INSERT INTO catalogue.decisions(report_id,entry_id,revision,actor_id,action,reason,details)
        VALUES(r.report_id,eid,r.revision+1,who,op,note,payload) RETURNING decision_id INTO id;
    RETURN id;
END $$;

CREATE FUNCTION api.report_relocate(p_scope uuid,p_report uuid,p_expected bigint,p_lon double precision,
    p_lat double precision,p_reason text) RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE r catalogue.reports:=catalogue.report_access(p_scope,p_report,true);
BEGIN
    PERFORM access.check_version(r.revision=p_expected AND r.catalogue_id IS NOT NULL);
    PERFORM catalogue.report_log(r,NULL,access.actor(true,p_scope),'relocate',p_reason,
        jsonb_build_object('longitude',p_lon,'latitude',p_lat,'old_lon',public.ST_X(r.point),'old_lat',public.ST_Y(r.point)));
    UPDATE catalogue.reports SET point=geo.point(p_lon,p_lat) WHERE report_id=p_report RETURNING * INTO r;
    PERFORM catalogue.route(r);
    RETURN r.revision;
END $$;

CREATE FUNCTION api.report_action(p_scope uuid,p_report uuid,p_entry uuid,p_expected bigint,p_action text,
    p_reason text,p_version uuid DEFAULT NULL) RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE r catalogue.reports:=catalogue.report_access(p_scope,p_report,true); who uuid:=access.actor(true,p_scope);
    e catalogue.entries; next_state text; id uuid; pid uuid;
BEGIN
    SELECT * INTO e FROM catalogue.entries WHERE report_id=p_report AND entry_id=p_entry;
    PERFORM access.check_version(FOUND AND r.revision=p_expected);
    PERFORM access.check_input(access.has_text(p_reason)
        AND (p_action IN ('accept','correction'))=(p_version IS NOT NULL),'invalid_decision');
    next_state:=CASE
        WHEN p_action='resume' AND e.state='deferred' THEN 'open'
        WHEN p_action='reopen' AND e.state IN ('accepted','dismissed','resolved') THEN 'open'
        WHEN p_action='defer' AND e.state='open' THEN 'deferred'
        WHEN p_action='dismiss' AND e.state='open' THEN 'dismissed'
        WHEN p_action='resolve' AND e.state='open' AND r.kind NOT IN ('new_service','comparison') THEN 'resolved'
        WHEN p_action='accept' AND e.state='open' AND r.kind='new_service' THEN 'accepted'
        WHEN p_action='correction' AND e.state='open' AND r.kind<>'comparison' THEN 'open' END;
    PERFORM access.check_version(next_state IS NOT NULL);
    IF p_action IN ('correction','accept') THEN
        IF r.kind IN ('new_service','preparation') THEN
            SELECT coalesce(r.preparation_id,(SELECT intake_id FROM catalogue.catalogues
                WHERE catalogue_id=r.catalogue_id)) INTO pid;
            PERFORM access.authorize(access.allowed(who,'preparation',pid,'edit'));
            PERFORM FROM preparation.items i JOIN preparation.item_versions v ON v.item_version=i.head
                WHERE i.preparation_id=pid AND i.item_id=r.item_id AND i.head=p_version
                AND p_version<>r.item_version AND (p_action<>'accept' OR v.state='ready') FOR SHARE OF i;
            PERFORM access.check_version(FOUND);
        ELSE
            PERFORM access.check_version(EXISTS(SELECT FROM catalogue.listings l WHERE l.catalogue_id=p_scope
                AND l.state='current' AND l.head=p_version AND l.head<>r.listing_version
                AND (l.listing_id=r.listing_id OR EXISTS(SELECT FROM catalogue.identity_aliases a
                    WHERE a.old_id=r.listing_id AND a.listing_id=l.listing_id))));
        END IF;
    END IF;
    id:=catalogue.report_log(r,p_entry,who,p_action,p_reason,jsonb_build_object('previous',e.state,
        'state',next_state,'version',p_version));
    IF p_action='correction' THEN
        INSERT INTO catalogue.corrections VALUES(id,CASE WHEN pid IS NULL THEN p_version END,
            CASE WHEN pid IS NOT NULL THEN p_version END);
    END IF;
    UPDATE catalogue.entries SET state=next_state,
        accepted_version=CASE WHEN p_action='accept' THEN p_version END WHERE entry_id=p_entry;
    IF r.kind='new_service' AND (e.state='accepted' OR next_state='accepted') THEN
        PERFORM catalogue.log(p_scope,who,'intake_review',p_reason,jsonb_build_object('decision_id',id));
    END IF;
    RETURN r.revision+1;
END $$;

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

GRANT EXECUTE ON FUNCTION api.report_submit,api.intake_setting TO egi_intake,egi_app_editor;
GRANT EXECUTE ON FUNCTION api.report_action,api.report_detail,api.report_inbox,api.report_relocate,
    api.verify_listing,api.withdraw_listing,api.reinstate_listing TO egi_app_editor;
GRANT EXECUTE ON FUNCTION api.withdrawal_status TO egi_importer,egi_app_editor;

CREATE TABLE geo.position_jobs (
    job_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    domain text NOT NULL CHECK(domain IN ('preparation','catalogue')),
    resource_id uuid NOT NULL,
    target_id uuid NOT NULL,
    target_version uuid NOT NULL,
    binding_id uuid,
    binding_version uuid,
    location_revision uuid NOT NULL,
    address_id uuid NOT NULL,
    method text NOT NULL CHECK(access.has_text(method)),
    snapshot_id uuid REFERENCES geo.address_builds,
    input_digest text NOT NULL,
    request_key uuid NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    expires_at timestamptz NOT NULL DEFAULT clock_timestamp()+interval '24 hours',
    UNIQUE (actor_id,request_key),
    FOREIGN KEY (domain,resource_id) REFERENCES access.scopes(kind,id),
    FOREIGN KEY (location_revision,address_id) REFERENCES cards.addresses,
    CHECK ((binding_id IS NULL)=(binding_version IS NULL))
);
CREATE INDEX target_positions ON geo.position_jobs(domain,resource_id,target_id,location_revision,binding_version);
CREATE TABLE geo.observations (
    observation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    job_id uuid UNIQUE NOT NULL REFERENCES geo.position_jobs,
    point public.geometry(Point,4326),
    accuracy text NOT NULL CHECK(accuracy IN ('entrance','street','approximate','manual','no_match')),
    attribution text NOT NULL CHECK(access.has_text(attribution)),
    confidence numeric CHECK(confidence BETWEEN 0 AND 1),
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    CHECK ((point IS NULL)=(accuracy='no_match'))
);
CREATE TABLE geo.geocoding_cache (
    domain text NOT NULL,
    resource_id uuid NOT NULL,
    input_digest text NOT NULL,
    observation_id uuid NOT NULL REFERENCES geo.observations,
    expires_at timestamptz NOT NULL,
    PRIMARY KEY (domain,resource_id,input_digest),
    FOREIGN KEY (domain,resource_id) REFERENCES access.scopes(kind,id)
);
CREATE TABLE geo.reviews (
    review_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    observation_id uuid UNIQUE NOT NULL REFERENCES geo.observations,
    actor_id uuid NOT NULL REFERENCES access.actors,
    approved boolean NOT NULL,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    sequence bigint GENERATED ALWAYS AS IDENTITY UNIQUE
);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON geo.observations FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON geo.reviews FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TABLE geo.service_coverage (
    membership_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    catalogue_id uuid NOT NULL,
    listing_id uuid NOT NULL,
    listing_version uuid NOT NULL,
    territory_id uuid NOT NULL,
    revision_id uuid NOT NULL,
    eligible boolean NOT NULL,
    explanation text NOT NULL CHECK(access.has_text(explanation)),
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    sequence bigint GENERATED ALWAYS AS IDENTITY UNIQUE,
    FOREIGN KEY (catalogue_id,listing_id) REFERENCES catalogue.listings(catalogue_id,listing_id),
    FOREIGN KEY (listing_id,listing_version) REFERENCES catalogue.listing_versions(listing_id,listing_version),
    FOREIGN KEY (territory_id,revision_id) REFERENCES geo.territory_revisions(territory_id,revision_id)
);
CREATE INDEX coverage_lookup ON geo.service_coverage(listing_version,territory_id,revision_id,sequence DESC);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON geo.service_coverage FOR EACH ROW EXECUTE FUNCTION access.immutable();

CREATE FUNCTION geo.current_target(domain text,scope uuid,target uuid,version uuid,binding uuid,
    addr uuid,writing boolean) RETURNS TABLE(location_revision uuid,binding_version uuid,address jsonb)
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE rev uuid;
BEGIN
    IF domain='catalogue' THEN
        PERFORM catalogue.authorize(scope,'verify',writing,target,true);
        SELECT v.revision_id INTO rev FROM catalogue.listings l JOIN catalogue.listing_versions v
            ON v.listing_version=l.head WHERE l.catalogue_id=scope AND l.listing_id=target AND l.state='current'
            AND l.head=version;
    ELSIF domain='preparation' THEN
        PERFORM preparation.authorize(scope,'verify',writing,target,true);
        SELECT v.revision_id INTO rev FROM preparation.items i JOIN preparation.item_versions v ON v.item_version=i.head
            WHERE i.preparation_id=scope AND i.item_id=target AND i.head=version AND v.state<>'trash';
    ELSE
        PERFORM access.authorize(false);
    END IF;
    PERFORM access.check_version(rev IS NOT NULL);
    IF binding IS NULL THEN
        location_revision:=rev;
    ELSE
        SELECT b.location_revision,b.binding_version INTO location_revision,binding_version
            FROM cards.service_at_location b WHERE b.revision_id=rev AND b.binding_id=binding;
    END IF;
    SELECT to_jsonb(a)-'revision_id' INTO address FROM cards.addresses a
        WHERE a.revision_id=location_revision AND a.address_id=addr AND a.address_type='physical';
    PERFORM access.check_version(FOUND);
    RETURN NEXT;
END $$;

CREATE FUNCTION api.position_request(p_domain text,p_scope uuid,p_target uuid,p_version uuid,p_binding uuid,
    p_address uuid,p_method text,p_build uuid,p_request uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(true,p_scope,p_target,true); current_site record; job geo.position_jobs;
    fingerprint text; cached jsonb;
BEGIN
    SELECT * INTO STRICT current_site FROM geo.current_target(p_domain,p_scope,p_target,p_version,p_binding,p_address,true);
    IF p_build IS NOT NULL THEN PERFORM geo.pin(p_build); END IF;
    fingerprint:=access.digest(jsonb_build_array(current_site.address,p_method,p_build));
    INSERT INTO geo.position_jobs(domain,resource_id,target_id,target_version,binding_id,binding_version,
        location_revision,address_id,method,snapshot_id,input_digest,request_key,actor_id)
        VALUES(p_domain,p_scope,p_target,p_version,p_binding,current_site.binding_version,
            current_site.location_revision,p_address,p_method,p_build,fingerprint,p_request,who)
        ON CONFLICT(actor_id,request_key) DO NOTHING RETURNING * INTO job;
    IF NOT FOUND THEN
        SELECT * INTO STRICT job FROM geo.position_jobs WHERE actor_id=who AND request_key=p_request;
        PERFORM access.check_version((job.domain,job.resource_id,job.target_id,job.target_version,
            job.binding_id,job.input_digest) IS NOT DISTINCT FROM
            (p_domain,p_scope,p_target,p_version,p_binding,fingerprint));
    END IF;
    SELECT jsonb_build_object('longitude',public.ST_X(o.point),'latitude',public.ST_Y(o.point),
        'accuracy',o.accuracy,'attribution',o.attribution,'confidence',o.confidence)
        INTO cached FROM geo.geocoding_cache g JOIN geo.observations o USING(observation_id)
        WHERE g.domain=p_domain AND g.resource_id=p_scope AND g.input_digest=fingerprint
        AND g.expires_at>clock_timestamp();
    RETURN jsonb_build_object('job_id',job.job_id,'address',current_site.address,'cached',cached,
        'expires_at',job.expires_at,'input_digest',fingerprint);
END $$;

CREATE FUNCTION geo.require_job(scope uuid,target uuid,key uuid) RETURNS geo.position_jobs
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE job geo.position_jobs;
BEGIN
    SELECT * INTO job FROM geo.position_jobs WHERE job_id=key AND resource_id=scope AND target_id=target;
    PERFORM access.authorize(FOUND);
    PERFORM FROM geo.current_target(job.domain,scope,target,job.target_version,job.binding_id,job.address_id,true);
    PERFORM access.check_version(job.expires_at>clock_timestamp());
    IF job.snapshot_id IS NOT NULL THEN PERFORM geo.pin(job.snapshot_id); END IF;
    RETURN job;
END $$;

CREATE FUNCTION api.position_observe(p_scope uuid,p_target uuid,p_job uuid,p_lon double precision,
    p_lat double precision,p_accuracy text,p_attribution text,p_confidence numeric DEFAULT NULL) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(true,p_scope,p_target,true); job geo.position_jobs:=geo.require_job(p_scope,p_target,p_job);
    observation geo.observations; pt public.geometry:=geo.point(p_lon,p_lat);
BEGIN
    PERFORM access.authorize(job.actor_id=who);
    INSERT INTO geo.observations(job_id,point,accuracy,attribution,confidence,actor_id)
        VALUES(p_job,pt,p_accuracy,p_attribution,p_confidence,who)
        ON CONFLICT(job_id) DO NOTHING RETURNING * INTO observation;
    IF NOT FOUND THEN
        SELECT * INTO STRICT observation FROM geo.observations WHERE job_id=p_job;
        PERFORM access.check_version((public.ST_X(observation.point),public.ST_Y(observation.point),
            observation.accuracy,observation.attribution,observation.confidence)
            IS NOT DISTINCT FROM (p_lon,p_lat,p_accuracy,p_attribution,p_confidence));
    END IF;
    RETURN observation.observation_id;
END $$;

CREATE FUNCTION api.position_review(p_scope uuid,p_target uuid,p_job uuid,p_observation uuid,
    p_approve boolean,p_reason text) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(true,p_scope); job geo.position_jobs:=geo.require_job(p_scope,p_target,p_job); id uuid;
BEGIN
    PERFORM access.authorize(access.member('egi_app_editor'));
    PERFORM access.check_version(EXISTS(SELECT FROM geo.observations
        WHERE observation_id=p_observation AND job_id=p_job));
    INSERT INTO geo.reviews(observation_id,actor_id,approved,reason)
        VALUES(p_observation,who,p_approve,p_reason) RETURNING review_id INTO id;
    IF p_approve THEN
        INSERT INTO geo.geocoding_cache VALUES(job.domain,p_scope,job.input_digest,p_observation,
            clock_timestamp()+interval '30 days')
            ON CONFLICT(domain,resource_id,input_digest) DO UPDATE SET observation_id=p_observation,
                expires_at=excluded.expires_at;
    END IF;
    IF job.domain='catalogue' THEN
        PERFORM catalogue.log(p_scope,who,'position',p_reason,jsonb_build_object('review_id',id));
    ELSE
        PERFORM preparation.note(p_scope,who,'position',p_reason,jsonb_build_object('review_id',id));
    END IF;
    RETURN id;
END $$;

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

GRANT EXECUTE ON FUNCTION api.position_request,api.position_observe TO egi_importer,egi_app_editor;
GRANT EXECUTE ON FUNCTION api.position_review,api.position_impacts,api.service_area TO egi_app_editor;

COMMENT ON FUNCTION api.intake_setting IS 'Inspect or explicitly change whether visitors can submit reports to a catalogue.';
COMMENT ON FUNCTION api.report_submit IS 'Save a private submission against an exact target or create a draft in Segnalazioni.';
COMMENT ON FUNCTION api.report_inbox IS 'List routed receipts under the appropriate catalogue or private preparation permission.';
COMMENT ON FUNCTION api.report_detail IS 'Read a receipt, entries and decisions. Submitter data requires separate authority.';
COMMENT ON FUNCTION api.report_relocate IS 'Recompute every destination while retaining the original assignment history.';
COMMENT ON FUNCTION api.report_action IS 'Review an entry, attach an independent correction or defer and resume a decision.';
COMMENT ON FUNCTION api.verify_listing IS 'Attach a dated verification fact to the expected working listing version.';
COMMENT ON FUNCTION api.withdraw_listing IS 'Remove a listing from selection and immediately prevent public reuse.';
COMMENT ON FUNCTION api.reinstate_listing IS 'Reverse a specific moderation exclusion only while the same support remains eligible.';
COMMENT ON FUNCTION api.withdrawal_status IS 'Resolve current assignments and moderation holds for permitted preparation keys.';
COMMENT ON FUNCTION api.position_request IS 'Register a version-bound position request and inspect any approved matching cache entry.';
COMMENT ON FUNCTION api.position_observe IS 'Record a successful or missing point with precision, attribution and optional confidence.';
COMMENT ON FUNCTION api.position_review IS 'Review a position against the current item, address and site binding.';
COMMENT ON FUNCTION api.position_impacts IS 'Identify every working use of a shared location in this catalogue.';
COMMENT ON FUNCTION api.service_area IS 'Decide geographic eligibility for a listing independently from a physical position.';
COMMENT ON TABLE catalogue.intake_settings IS 'Explicit enablement of public intake for one catalogue. Defaults to closed.';
COMMENT ON COLUMN catalogue.intake_settings.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN catalogue.intake_settings.enabled IS 'Whether the intake operation accepts new submissions.';
COMMENT ON COLUMN catalogue.intake_settings.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN catalogue.intake_settings.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN catalogue.intake_settings.changed_at IS 'Instant of the most recent decision.';
COMMENT ON TABLE catalogue.reports IS 'Private receipt and target for one submission, discrepancy or adoption case.';
COMMENT ON COLUMN catalogue.reports.report_id IS 'Internal report identity shared by its entries and inbox assignments.';
COMMENT ON COLUMN catalogue.reports.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN catalogue.reports.request_key IS 'Caller-assigned retry identifier within the actor and target.';
COMMENT ON COLUMN catalogue.reports.request_digest IS 'Canonical input digest checked against a retried request.';
COMMENT ON COLUMN catalogue.reports.kind IS 'Intake channel or internal reason for review.';
COMMENT ON COLUMN catalogue.reports.catalogue_id IS 'Destination catalogue for external and adoption reports. Null for private work.';
COMMENT ON COLUMN catalogue.reports.preparation_id IS 'Private workspace for item reports. Null for catalogue reports.';
COMMENT ON COLUMN catalogue.reports.listing_id IS 'Catalogue-local identity with its own selection history.';
COMMENT ON COLUMN catalogue.reports.listing_version IS 'Exact listing revision identifier.';
COMMENT ON COLUMN catalogue.reports.binding_id IS 'Site concerned by this report. Null for a whole listing or an unrelated report.';
COMMENT ON COLUMN catalogue.reports.item_id IS 'Affected preparation item for a source change, if applicable.';
COMMENT ON COLUMN catalogue.reports.item_version IS 'Immutable exact version of a source item.';
COMMENT ON COLUMN catalogue.reports.candidate_id IS 'Pending adoption comparison that originated this report, if applicable.';
COMMENT ON COLUMN catalogue.reports.sync_version IS 'Confirmed source batch, including individual refusal outcomes.';
COMMENT ON COLUMN catalogue.reports.point IS 'Optional WGS84 routing point. A null value selects the general inbox.';
COMMENT ON COLUMN catalogue.reports.revision IS 'Expected counter across all entries, routes and decisions.';
COMMENT ON COLUMN catalogue.reports.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE catalogue.submissions IS 'Separately expiring personal data for a receipt.';
COMMENT ON COLUMN catalogue.submissions.report_id IS 'Report to which the private submission details belong.';
COMMENT ON COLUMN catalogue.submissions.details IS 'Private submitter contact metadata, accessible only with additional evidence permission.';
COMMENT ON COLUMN catalogue.submissions.expires_at IS 'Exclusive deadline for access to private submission details, 90 days after receipt.';
COMMENT ON TABLE catalogue.entries IS 'One proposed change and its review status. Raw entries never become public fields.';
COMMENT ON COLUMN catalogue.entries.entry_id IS 'One independently reviewable entry in a report.';
COMMENT ON COLUMN catalogue.entries.report_id IS 'Parent report controlling this entry and its decision history.';
COMMENT ON COLUMN catalogue.entries.ordinal IS 'One-based position in the ordered collection.';
COMMENT ON COLUMN catalogue.entries.body IS 'Original validated request for exact replay comparison.';
COMMENT ON COLUMN catalogue.entries.state IS 'Current review state, independent of publication.';
COMMENT ON COLUMN catalogue.entries.accepted_version IS 'Exact reviewed new service, null before acceptance or after reopening.';
COMMENT ON TABLE catalogue.assignments IS 'One territorial destination or the general fallback during a routing interval.';
COMMENT ON COLUMN catalogue.assignments.assignment_id IS 'Durable routing event, retained after relocation.';
COMMENT ON COLUMN catalogue.assignments.report_id IS 'Report routed to this inbox.';
COMMENT ON COLUMN catalogue.assignments.revision IS 'Report revision at the time of this inbox routing.';
COMMENT ON COLUMN catalogue.assignments.territory_id IS 'Destination territory of this inbox assignment. Null for the general inbox.';
COMMENT ON COLUMN catalogue.assignments.revision_id IS 'Territory revision used for routing. Null for the general inbox.';
COMMENT ON COLUMN catalogue.assignments.assigned_at IS 'When this destination was assigned.';
COMMENT ON COLUMN catalogue.assignments.retired_at IS 'Superseded route time or null for a current inbox.';
COMMENT ON TABLE catalogue.decisions IS 'Immutable relocation or entry decision with actor, reason and before and after context.';
COMMENT ON COLUMN catalogue.decisions.decision_id IS 'Moderation action at one report revision.';
COMMENT ON COLUMN catalogue.decisions.report_id IS 'Report affected by the moderation action.';
COMMENT ON COLUMN catalogue.decisions.entry_id IS 'Reviewed entry. Null for a routing change affecting every entry.';
COMMENT ON COLUMN catalogue.decisions.revision IS 'Report revision produced by the recorded moderation decision.';
COMMENT ON COLUMN catalogue.decisions.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN catalogue.decisions.action IS 'Recorded operation on the subject.';
COMMENT ON COLUMN catalogue.decisions.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN catalogue.decisions.details IS 'Additional event facts. Never store credentials.';
COMMENT ON COLUMN catalogue.decisions.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE catalogue.corrections IS 'Exact revision saved independently of the associated review decision.';
COMMENT ON COLUMN catalogue.corrections.decision_id IS 'Moderation decision that produced the corrected item or listing version.';
COMMENT ON COLUMN catalogue.corrections.listing_version IS 'Exact listing revision identifier.';
COMMENT ON COLUMN catalogue.corrections.item_version IS 'Immutable exact version of a source item.';
COMMENT ON TABLE catalogue.active_targets IS 'Current release targets used to validate incoming listing reports.';
COMMENT ON COLUMN catalogue.active_targets.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN catalogue.active_targets.listing_id IS 'Catalogue-local identity with its own selection history.';
COMMENT ON COLUMN catalogue.active_targets.listing_version IS 'Exact listing revision identifier.';
COMMENT ON TABLE catalogue.verifications IS 'One attributed assessment of a listing version, optionally expiring.';
COMMENT ON COLUMN catalogue.verifications.verification_id IS 'Exact attributed verification of a listing version.';
COMMENT ON COLUMN catalogue.verifications.listing_version IS 'Exact listing revision identifier.';
COMMENT ON COLUMN catalogue.verifications.status IS 'Assessment of the exact listing version, including disputes and withdrawals.';
COMMENT ON COLUMN catalogue.verifications.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN catalogue.verifications.method IS 'How the listing was checked, for example by calling its provider.';
COMMENT ON COLUMN catalogue.verifications.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN catalogue.verifications.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN catalogue.verifications.valid_until IS 'Optional exclusive expiry of the attestation.';
COMMENT ON COLUMN catalogue.verifications.sequence IS 'Server-assigned ordering independent of the wall clock.';
COMMENT ON TABLE catalogue.moderation_withdrawals IS 'Explicit withdrawal of a version and any separately authorized reinstatement.';
COMMENT ON COLUMN catalogue.moderation_withdrawals.withdrawal_id IS 'Explicit moderation action authorizing an exclusion.';
COMMENT ON COLUMN catalogue.moderation_withdrawals.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN catalogue.moderation_withdrawals.listing_id IS 'Catalogue-local identity with its own selection history.';
COMMENT ON COLUMN catalogue.moderation_withdrawals.listing_version IS 'Exact listing revision identifier.';
COMMENT ON COLUMN catalogue.moderation_withdrawals.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN catalogue.moderation_withdrawals.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN catalogue.moderation_withdrawals.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN catalogue.moderation_withdrawals.reinstated_by IS 'Reviewer authorizing the reversal. Absent for a current exclusion.';
COMMENT ON COLUMN catalogue.moderation_withdrawals.reinstated_at IS 'Time of explicit reinstatement, otherwise null.';
COMMENT ON COLUMN catalogue.moderation_withdrawals.reinstatement_reason IS 'Required rationale if the withdrawal is reversed.';
COMMENT ON TABLE catalogue.public_state IS 'Global cache generation. The empty installation has an implicit generation of zero.';
COMMENT ON COLUMN catalogue.public_state.singleton IS 'At most one global public sequence row.';
COMMENT ON COLUMN catalogue.public_state.generation IS 'Counter incremented atomically with each externally visible change.';
COMMENT ON TABLE geo.position_jobs IS 'Requested position for a pinned, scoped address and optional site binding.';
COMMENT ON COLUMN geo.position_jobs.job_id IS 'Geographic request for the exact target, location, address and method.';
COMMENT ON COLUMN geo.position_jobs.domain IS 'Preparation or catalogue that owns this position request.';
COMMENT ON COLUMN geo.position_jobs.resource_id IS 'Preparation or catalogue in which the position is requested.';
COMMENT ON COLUMN geo.position_jobs.target_id IS 'Stable item or catalogue listing within the specified scope.';
COMMENT ON COLUMN geo.position_jobs.target_version IS 'Expected item or listing version for the requested work.';
COMMENT ON COLUMN geo.position_jobs.binding_id IS 'Service-to-location binding key. Null on a common service fact.';
COMMENT ON COLUMN geo.position_jobs.binding_version IS 'Exact binding and overrides, preserved across unrelated service edits.';
COMMENT ON COLUMN geo.position_jobs.location_revision IS 'Pinned location revision supplying the site.';
COMMENT ON COLUMN geo.position_jobs.address_id IS 'Stable address identity inside a location.';
COMMENT ON COLUMN geo.position_jobs.method IS 'Geocoding method used to derive this exact address request.';
COMMENT ON COLUMN geo.position_jobs.snapshot_id IS 'Pinned ANNCSU build identity.';
COMMENT ON COLUMN geo.position_jobs.input_digest IS 'Digest of exact address, method version and reference build.';
COMMENT ON COLUMN geo.position_jobs.request_key IS 'Caller-assigned retry identifier within the actor and target.';
COMMENT ON COLUMN geo.position_jobs.actor_id IS 'Actor who requested verification of this position.';
COMMENT ON COLUMN geo.position_jobs.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN geo.position_jobs.expires_at IS 'Exclusive expiry of the request to observe this position.';
COMMENT ON TABLE geo.observations IS 'Attributed position result. A recorded observation is not permission to publish.';
COMMENT ON COLUMN geo.observations.observation_id IS 'Exact position observation, including a result without a match.';
COMMENT ON COLUMN geo.observations.job_id IS 'Geographic request for which the provider returned this observation.';
COMMENT ON COLUMN geo.observations.point IS 'Proposed longitude and latitude in WGS84. Null for no match.';
COMMENT ON COLUMN geo.observations.accuracy IS 'Precision category or explicit no-match result.';
COMMENT ON COLUMN geo.observations.attribution IS 'Text naming the source of the proposed coordinates.';
COMMENT ON COLUMN geo.observations.confidence IS 'Optional score from zero to one.';
COMMENT ON COLUMN geo.observations.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN geo.observations.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE geo.geocoding_cache IS 'Last approved result for identical scoped coordinates input, method and reference build.';
COMMENT ON COLUMN geo.geocoding_cache.domain IS 'Owner type isolating cached observations across resource scopes.';
COMMENT ON COLUMN geo.geocoding_cache.resource_id IS 'Preparation or catalogue authorized to reuse this cached result.';
COMMENT ON COLUMN geo.geocoding_cache.input_digest IS 'Fingerprint of the exact eligible, redacted request context.';
COMMENT ON COLUMN geo.geocoding_cache.observation_id IS 'Exact position observation, including a result without a match.';
COMMENT ON COLUMN geo.geocoding_cache.expires_at IS 'Exclusive expiry of this reusable geocoding result.';
COMMENT ON TABLE geo.reviews IS 'One human decision on one exact position candidate.';
COMMENT ON COLUMN geo.reviews.review_id IS 'Decision identifier binding a review to an exact candidate.';
COMMENT ON COLUMN geo.reviews.observation_id IS 'Exact position observation, including a result without a match.';
COMMENT ON COLUMN geo.reviews.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN geo.reviews.approved IS 'Whether the candidate passed this review.';
COMMENT ON COLUMN geo.reviews.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN geo.reviews.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN geo.reviews.sequence IS 'Server-assigned ordering independent of the wall clock.';
COMMENT ON TABLE geo.service_coverage IS 'Reviewed geographic eligibility, independent of physical site location.';
COMMENT ON COLUMN geo.service_coverage.membership_id IS 'Attributed geographic membership decision.';
COMMENT ON COLUMN geo.service_coverage.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN geo.service_coverage.listing_id IS 'Catalogue-local identity with its own selection history.';
COMMENT ON COLUMN geo.service_coverage.listing_version IS 'Exact listing revision identifier.';
COMMENT ON COLUMN geo.service_coverage.territory_id IS 'Stable geographic area. Its boundary is versioned independently.';
COMMENT ON COLUMN geo.service_coverage.revision_id IS 'Exact geographic boundary revision used for this coverage decision.';
COMMENT ON COLUMN geo.service_coverage.eligible IS 'Whether this specific service version may be shown for the selected territory.';
COMMENT ON COLUMN geo.service_coverage.explanation IS 'Reason for an independent decision about geographic eligibility.';
COMMENT ON COLUMN geo.service_coverage.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN geo.service_coverage.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN geo.service_coverage.sequence IS 'Server-assigned ordering independent of the wall clock.';

COMMENT ON FUNCTION catalogue.identity_group IS 'Trace connected predecessor and successor aliases inside one catalogue.';
COMMENT ON FUNCTION catalogue.intake_guard IS 'Prevent selection of unreviewed intake items.';
COMMENT ON FUNCTION catalogue.intake_ready IS 'Check whether the exact intake item may be selected in this catalogue.';
COMMENT ON FUNCTION catalogue.invalidate IS 'Advance the affected catalogue generation and any applicable global visibility state.';
COMMENT ON FUNCTION catalogue.record_withdrawal IS 'Keep withdrawal decisions effective when a later adoption changes working membership.';
COMMENT ON FUNCTION catalogue.report_access IS 'Require correct scope and rights for a specific private or catalogue report.';
COMMENT ON FUNCTION catalogue.report_log IS 'Record a review action and advance the receipt revision in one transaction.';
COMMENT ON FUNCTION catalogue.route IS 'Assign one report to all covering territories or to the general inbox when none match.';
COMMENT ON FUNCTION catalogue.route_new IS 'Establish the initial destinations of a submitted report.';
COMMENT ON FUNCTION catalogue.settle_comparison IS 'Close corresponding comparison work when an adoption reaches its decision.';
COMMENT ON FUNCTION catalogue.signal_candidate IS 'Create review work for a new unresolved duplicate candidate.';
COMMENT ON FUNCTION catalogue.signal_change IS 'Raise a report when a supporting item changes under an autonomous listing.';
COMMENT ON FUNCTION catalogue.signal_gap IS 'Record a discrepancy from a confirmed synchronization outcome.';
COMMENT ON FUNCTION catalogue.visible IS 'Enforce current visibility and moderation exclusions across the connected listing identities.';
COMMENT ON FUNCTION geo.current_target IS 'Check a location, binding and address against the currently authorized scope and exact version.';
COMMENT ON FUNCTION geo.point IS 'Validate and construct a WGS84 point from longitude and latitude.';
COMMENT ON FUNCTION geo.require_job IS 'Lock a position request and verify the actor and unchanged target.';

COMMIT;
