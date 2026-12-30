-- Deploy egi_catalogue:006_cards
-- requires: 005_references
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
CREATE SCHEMA cards AUTHORIZATION egi_core_owner;
SET LOCAL ROLE egi_core_owner;

COMMENT ON SCHEMA cards IS 'Typed immutable descriptions and their exact relationships. An aggregate card has no extra identity.';

-- A logical entity may have divergent revisions in several authorized
-- preparations or catalogues. There is deliberately no global latest head.
CREATE TABLE cards.entities (
    entity_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    kind text NOT NULL CHECK(kind IN ('organization','location','service')),
    created_by uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (entity_id,kind)
);
CREATE TABLE cards.entity_revisions (
    revision_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    entity_id uuid NOT NULL,
    kind text NOT NULL,
    prior uuid,
    domain text NOT NULL CHECK(domain IN ('preparation','catalogue')),
    resource_id uuid NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    name text NOT NULL CHECK(access.has_text(name) AND length(name)<=1000),
    description text,
    original_language text NOT NULL REFERENCES i18n.languages,
    body jsonb NOT NULL CHECK(jsonb_typeof(body)='object' AND octet_length(body::text)<=2097152),
    digest text NOT NULL,
    UNIQUE (entity_id,revision_id),
    UNIQUE (revision_id,kind),
    FOREIGN KEY (entity_id,kind) REFERENCES cards.entities(entity_id,kind),
    FOREIGN KEY (domain,resource_id) REFERENCES access.scopes(kind,id),
    FOREIGN KEY (entity_id,prior) REFERENCES cards.entity_revisions(entity_id,revision_id)
);
CREATE INDEX entity_history ON cards.entity_revisions(entity_id,created_at DESC);
CREATE INDEX revision_owner ON cards.entity_revisions(domain,resource_id,kind);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON cards.entity_revisions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
ALTER TABLE i18n.content_units ADD CONSTRAINT wording_entity FOREIGN KEY(entity_id)
    REFERENCES cards.entities DEFERRABLE INITIALLY DEFERRED;
CREATE TABLE cards.organization_revisions (
    revision_id uuid PRIMARY KEY,
    kind text GENERATED ALWAYS AS ('organization'::text) STORED,
    organization_type text,
    website text,
    tax_identifier text,
    FOREIGN KEY (revision_id,kind) REFERENCES cards.entity_revisions(revision_id,kind)
);
CREATE TABLE cards.location_revisions (
    revision_id uuid PRIMARY KEY,
    kind text GENERATED ALWAYS AS ('location'::text) STORED,
    location_type text,
    accessibility text,
    FOREIGN KEY (revision_id,kind) REFERENCES cards.entity_revisions(revision_id,kind)
);
CREATE TABLE cards.service_revisions (
    revision_id uuid PRIMARY KEY,
    kind text GENERATED ALWAYS AS ('service'::text) STORED,
    delivery_mode text NOT NULL CHECK(delivery_mode IN
        ('in_person','telephone','online','itinerant','home','hybrid','unknown')),
    operational_status text NOT NULL CHECK(operational_status IN ('active','temporarily_closed','defunct','unknown')),
    eligibility text,
    application_process text,
    fees text,
    website text,
    FOREIGN KEY (revision_id,kind) REFERENCES cards.entity_revisions(revision_id,kind)
);

CREATE FUNCTION cards.one_subtype() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF NOT (CASE NEW.kind
        WHEN 'organization' THEN EXISTS(SELECT FROM cards.organization_revisions WHERE revision_id=NEW.revision_id)
        WHEN 'location' THEN EXISTS(SELECT FROM cards.location_revisions WHERE revision_id=NEW.revision_id)
        ELSE EXISTS(SELECT FROM cards.service_revisions WHERE revision_id=NEW.revision_id) END) THEN
        RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='revision_subtype_required';
    END IF;
    RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER one_subtype AFTER INSERT ON cards.entity_revisions
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION cards.one_subtype();

CREATE TABLE cards.revision_territories (
    revision_id uuid NOT NULL REFERENCES cards.entity_revisions,
    territory_id uuid NOT NULL REFERENCES geo.territories,
    PRIMARY KEY (revision_id,territory_id)
);
CREATE TABLE cards.service_languages (
    revision_id uuid NOT NULL REFERENCES cards.service_revisions,
    language text NOT NULL REFERENCES i18n.languages,
    PRIMARY KEY (revision_id,language)
);
CREATE TABLE taxonomy.assignments (
    revision_id uuid NOT NULL REFERENCES cards.service_revisions,
    release_id uuid NOT NULL,
    axis_id uuid NOT NULL,
    term_id uuid NOT NULL,
    PRIMARY KEY (revision_id,axis_id,term_id),
    FOREIGN KEY (release_id,axis_id,term_id) REFERENCES taxonomy.term_revisions
);
CREATE INDEX assignment_filter ON taxonomy.assignments(release_id,axis_id,term_id,revision_id);
CREATE TABLE i18n.revision_content_links (
    revision_id uuid NOT NULL REFERENCES cards.entity_revisions,
    field text NOT NULL,
    content_id uuid NOT NULL REFERENCES i18n.content_units,
    PRIMARY KEY (revision_id,field)
);
CREATE INDEX original_versions ON i18n.revision_content_links(content_id,revision_id);

CREATE TABLE cards.organization_links (
    revision_id uuid NOT NULL REFERENCES cards.entity_revisions,
    organization_revision uuid NOT NULL REFERENCES cards.organization_revisions,
    role text NOT NULL CHECK(access.has_text(role)),
    ordinal integer NOT NULL CHECK(ordinal>0),
    PRIMARY KEY (revision_id,organization_revision,role),
    UNIQUE (revision_id,ordinal)
);
CREATE INDEX provider_references ON cards.organization_links(organization_revision);
CREATE TABLE cards.addresses (
    revision_id uuid NOT NULL REFERENCES cards.location_revisions,
    address_id uuid NOT NULL,
    ordinal integer NOT NULL CHECK(ordinal>0),
    address_type text NOT NULL CHECK(address_type IN ('physical','postal','virtual')),
    line1 text NOT NULL CHECK(access.has_text(line1)),
    line2 text,
    city text,
    province text,
    postal_code text,
    country text CHECK(country ~ '^[A-Z]{2}$'),
    original text,
    snapshot_id uuid,
    street_id text,
    access_id text,
    PRIMARY KEY (revision_id,address_id),
    UNIQUE (revision_id,ordinal),
    FOREIGN KEY (snapshot_id,street_id) REFERENCES geo.streets,
    FOREIGN KEY (snapshot_id,access_id) REFERENCES geo.civic_numbers,
    CHECK ((snapshot_id IS NULL)=(street_id IS NULL) AND (snapshot_id IS NOT NULL OR access_id IS NULL))
);
CREATE TABLE cards.service_at_location (
    revision_id uuid NOT NULL REFERENCES cards.service_revisions,
    binding_id uuid NOT NULL,
    binding_version uuid NOT NULL,
    ordinal integer NOT NULL CHECK(ordinal BETWEEN 1 AND 200),
    location_revision uuid NOT NULL REFERENCES cards.location_revisions,
    label text,
    specific jsonb NOT NULL CHECK(jsonb_typeof(specific)='object' AND octet_length(specific::text)<=131072),
    PRIMARY KEY (revision_id,binding_id),
    UNIQUE (revision_id,ordinal)
);
CREATE INDEX location_consumers ON cards.service_at_location(location_revision,revision_id);

-- Common values have a null binding. The exact set of override keys lives
-- on service_at_location so an empty array can explicitly clear a field.
CREATE TABLE cards.components (
    revision_id uuid NOT NULL REFERENCES cards.entity_revisions,
    component_id uuid NOT NULL,
    binding_id uuid,
    field text NOT NULL CHECK(field IN ('contacts','schedules','prestations','conditions','costs','directions')),
    ordinal integer NOT NULL CHECK(ordinal BETWEEN 1 AND 250),
    PRIMARY KEY (revision_id,component_id),
    UNIQUE NULLS NOT DISTINCT (revision_id,binding_id,field,ordinal),
    FOREIGN KEY (revision_id,binding_id) REFERENCES cards.service_at_location
);
CREATE TABLE cards.contact_entries (
    revision_id uuid NOT NULL,
    component_id uuid NOT NULL,
    channel text NOT NULL CHECK(channel IN ('phone','whatsapp','email','web','fax','sms','other')),
    value text NOT NULL CHECK(access.has_text(value) AND length(value)<=2048),
    label text,
    is_public boolean NOT NULL,
    PRIMARY KEY (revision_id,component_id),
    FOREIGN KEY (revision_id,component_id) REFERENCES cards.components
);
CREATE TABLE cards.service_contact_links (
    revision_id uuid NOT NULL REFERENCES cards.service_revisions,
    owner_revision uuid NOT NULL,
    component_id uuid NOT NULL,
    PRIMARY KEY (revision_id,owner_revision,component_id),
    FOREIGN KEY (owner_revision,component_id) REFERENCES cards.contact_entries
);
CREATE TABLE cards.offering_facts (
    revision_id uuid NOT NULL,
    component_id uuid NOT NULL,
    code text NOT NULL CHECK(access.has_text(code)),
    label text,
    original_codes text[] NOT NULL DEFAULT '{}',
    uncertain boolean NOT NULL,
    PRIMARY KEY (revision_id,component_id),
    FOREIGN KEY (revision_id,component_id) REFERENCES cards.components
);
CREATE TABLE cards.access_conditions (
    revision_id uuid NOT NULL,
    component_id uuid NOT NULL,
    condition_type text NOT NULL CHECK(access.has_text(condition_type)),
    code text,
    label text,
    scope text,
    uncertain boolean NOT NULL,
    PRIMARY KEY (revision_id,component_id),
    FOREIGN KEY (revision_id,component_id) REFERENCES cards.components
);
CREATE TABLE cards.costs (
    revision_id uuid NOT NULL,
    component_id uuid NOT NULL,
    state text NOT NULL CHECK(state IN ('free','paid','variable','donation','unknown')),
    amount numeric CHECK(amount>=0 AND amount<'Infinity'::numeric),
    currency text CHECK(currency ~ '^[A-Z]{3}$'),
    scope text,
    PRIMARY KEY (revision_id,component_id),
    FOREIGN KEY (revision_id,component_id) REFERENCES cards.components,
    CHECK ((amount IS NULL)=(currency IS NULL) AND (state<>'free' OR coalesce(amount,0)=0))
);
CREATE TABLE cards.directions (
    revision_id uuid NOT NULL,
    component_id uuid NOT NULL,
    description text NOT NULL CHECK(access.has_text(description)),
    PRIMARY KEY (revision_id,component_id),
    FOREIGN KEY (revision_id,component_id) REFERENCES cards.components
);

CREATE TABLE cards.exception_calendars (
    calendar_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    code text NOT NULL UNIQUE CHECK(access.has_text(code)),
    territory_id uuid REFERENCES geo.territories,
    head uuid NOT NULL
);
CREATE TABLE cards.calendar_versions (
    version_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    calendar_id uuid NOT NULL REFERENCES cards.exception_calendars,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (calendar_id,version_id)
);
ALTER TABLE cards.exception_calendars ADD CONSTRAINT active_calendar FOREIGN KEY(calendar_id,head)
    REFERENCES cards.calendar_versions(calendar_id,version_id) DEFERRABLE INITIALLY DEFERRED;
CREATE TABLE cards.calendar_event_versions (
    version_id uuid NOT NULL REFERENCES cards.calendar_versions,
    event_id uuid NOT NULL,
    name text NOT NULL CHECK(access.has_text(name)),
    description text,
    event_kind text NOT NULL CHECK(event_kind IN ('advisory','confirmed')),
    date_from date NOT NULL,
    date_until date NOT NULL,
    PRIMARY KEY (version_id,event_id),
    CHECK (isfinite(date_from) AND isfinite(date_until) AND date_from<=date_until)
);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON cards.calendar_event_versions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();

CREATE TABLE cards.schedules (
    revision_id uuid NOT NULL,
    component_id uuid NOT NULL,
    scope text NOT NULL CHECK(scope IN ('service','organization','location','intake','contact')),
    contact_id uuid,
    timezone text NOT NULL,
    completeness text NOT NULL CHECK(completeness IN ('complete','partial','unknown')),
    valid_from date,
    valid_to date,
    appointment boolean NOT NULL,
    PRIMARY KEY (revision_id,component_id),
    FOREIGN KEY (revision_id,component_id) REFERENCES cards.components,
    FOREIGN KEY (revision_id,contact_id) REFERENCES cards.contact_entries,
    CHECK ((scope='contact')=(contact_id IS NOT NULL)),
    CHECK (valid_to IS NULL OR valid_from IS NULL OR valid_from<valid_to)
);
CREATE TABLE cards.schedule_days (
    revision_id uuid NOT NULL,
    schedule_id uuid NOT NULL,
    weekday smallint NOT NULL CHECK(weekday BETWEEN 1 AND 7),
    state text NOT NULL CHECK(state IN ('intervals','closed','unknown')),
    completeness text NOT NULL CHECK(completeness IN ('complete','partial','unknown')),
    PRIMARY KEY (revision_id,schedule_id,weekday),
    FOREIGN KEY (revision_id,schedule_id) REFERENCES cards.schedules
);
CREATE TABLE cards.schedule_intervals (
    revision_id uuid NOT NULL,
    schedule_id uuid NOT NULL,
    weekday smallint NOT NULL,
    opens time NOT NULL CHECK(opens<'24:00'),
    closes time NOT NULL CHECK(closes<'24:00'),
    end_day_offset smallint NOT NULL CHECK(end_day_offset IN (0,1)),
    PRIMARY KEY (revision_id,schedule_id,weekday,opens,closes,end_day_offset),
    FOREIGN KEY (revision_id,schedule_id,weekday) REFERENCES cards.schedule_days,
    CHECK ((end_day_offset=0 AND opens<closes) OR (end_day_offset=1 AND closes<=opens))
);
CREATE TABLE cards.schedule_calendar_links (
    revision_id uuid NOT NULL,
    schedule_id uuid NOT NULL,
    calendar_id uuid NOT NULL,
    version_id uuid NOT NULL,
    PRIMARY KEY (revision_id,schedule_id,calendar_id),
    UNIQUE (revision_id,schedule_id,version_id),
    FOREIGN KEY (revision_id,schedule_id) REFERENCES cards.schedules,
    FOREIGN KEY (calendar_id,version_id) REFERENCES cards.calendar_versions(calendar_id,version_id)
);
CREATE TABLE cards.schedule_exception_effects (
    revision_id uuid NOT NULL,
    schedule_id uuid NOT NULL,
    version_id uuid NOT NULL,
    event_id uuid NOT NULL,
    effect text NOT NULL CHECK(effect IN ('closed','replace','add')),
    PRIMARY KEY (revision_id,schedule_id,version_id,event_id),
    FOREIGN KEY (revision_id,schedule_id,version_id)
        REFERENCES cards.schedule_calendar_links(revision_id,schedule_id,version_id),
    FOREIGN KEY (version_id,event_id) REFERENCES cards.calendar_event_versions
);
CREATE TABLE cards.exception_intervals (
    revision_id uuid NOT NULL,
    schedule_id uuid NOT NULL,
    version_id uuid NOT NULL,
    event_id uuid NOT NULL,
    opens time NOT NULL CHECK(opens<'24:00'),
    closes time NOT NULL CHECK(closes<'24:00'),
    end_day_offset smallint NOT NULL CHECK(end_day_offset IN (0,1)),
    PRIMARY KEY (revision_id,schedule_id,version_id,event_id,opens,closes,end_day_offset),
    FOREIGN KEY (revision_id,schedule_id,version_id,event_id) REFERENCES cards.schedule_exception_effects,
    CHECK ((end_day_offset=0 AND opens<closes) OR (end_day_offset=1 AND closes<=opens))
);

CREATE FUNCTION api.calendar_publish(p_code text,p_expected uuid,p_territory uuid,p_events jsonb,p_reason text)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(true); branch cards.exception_calendars; edition uuid:=gen_random_uuid();
BEGIN
    IF access.member('egi_app_editor') THEN PERFORM access.require_admin(); END IF;
    PERFORM access.check_input(access.has_text(p_code) AND jsonb_typeof(p_events)='array'
        AND NOT EXISTS(SELECT FROM jsonb_array_elements(p_events) e WHERE NOT access.shape(e,
            ARRAY['event_id','name','date_from','date_until'],ARRAY['event_kind','description'])),'invalid_calendar');
    PERFORM pg_advisory_xact_lock(hashtextextended(p_code,706));
    SELECT * INTO branch FROM cards.exception_calendars WHERE code=p_code FOR UPDATE;
    PERFORM access.check_version(branch.head IS NOT DISTINCT FROM p_expected);
    IF branch.calendar_id IS NULL THEN
        INSERT INTO cards.exception_calendars(code,territory_id,head)
            VALUES(p_code,p_territory,edition) RETURNING * INTO branch;
    ELSE
        PERFORM access.check_version(branch.territory_id IS NOT DISTINCT FROM p_territory);
        UPDATE cards.exception_calendars SET head=edition WHERE calendar_id=branch.calendar_id;
    END IF;
    INSERT INTO cards.calendar_versions(version_id,calendar_id,actor_id,reason)
        VALUES(edition,branch.calendar_id,who,p_reason);
    INSERT INTO cards.calendar_event_versions
        SELECT edition,e.event_id,e.name,e.description,coalesce(e.event_kind,'advisory'),e.date_from,e.date_until
        FROM jsonb_to_recordset(p_events) e(event_id uuid,name text,description text,event_kind text,
            date_from date,date_until date);
    RETURN edition;
END $$;

CREATE FUNCTION api.calendars(p_version uuid DEFAULT NULL) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.actor();
    RETURN QUERY SELECT jsonb_build_object('calendar_id',c.calendar_id,'code',c.code,'version_id',v.version_id,
        'territory_id',c.territory_id,'events',coalesce((SELECT jsonb_agg(to_jsonb(e) ORDER BY e.date_from,e.event_id)
        FROM cards.calendar_event_versions e WHERE e.version_id=v.version_id),'[]'))
    FROM cards.calendar_versions v JOIN cards.exception_calendars c USING(calendar_id)
    WHERE v.version_id=coalesce(p_version,c.head) ORDER BY c.code;
END $$;

-- Arrays are bounded before expanding rows. Absence, unlike JSON null,
-- means that the array was not supplied by this revision.
CREATE FUNCTION cards.elements(value jsonb,maximum integer DEFAULT 250)
RETURNS SETOF jsonb LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF value IS NULL THEN RETURN; END IF;
    PERFORM access.check_input(jsonb_typeof(value)='array','array_expected');
    PERFORM access.check_input(jsonb_array_length(value)<=maximum,'too_many_components');
    RETURN QUERY SELECT * FROM jsonb_array_elements(value);
END $$;

CREATE FUNCTION cards.hours(rev uuid,component uuid,body jsonb) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE d jsonb; e jsonb; c jsonb; periods jsonb; calendar uuid; pin uuid;
BEGIN
    PERFORM access.check_input(access.shape(body,ARRAY['timezone','days'],ARRAY['component_id','scope','contact_id',
        'completeness','valid_from','valid_to','appointment','calendars'])
        AND (body->>'timezone' IN ('Europe/Rome','UTC') OR EXISTS(
            SELECT FROM pg_timezone_names WHERE name=body->>'timezone')),'invalid_hours');
    INSERT INTO cards.schedules VALUES(rev,component,coalesce(body->>'scope','service'),(body->>'contact_id')::uuid,
        body->>'timezone',coalesce(body->>'completeness','complete'),(body->>'valid_from')::date,
        (body->>'valid_to')::date,coalesce((body->>'appointment')::boolean,false));
    FOR d IN SELECT * FROM cards.elements(body->'days',7) LOOP
        periods:=coalesce(d->'intervals','[]');
        PERFORM access.check_input(access.shape(d,ARRAY['weekday','state'],ARRAY['completeness','intervals'])
            AND jsonb_typeof(periods)='array' AND (d->>'state'='intervals')=(jsonb_array_length(periods)>0),
            'invalid_day');
        INSERT INTO cards.schedule_days VALUES(rev,component,(d->>'weekday')::smallint,d->>'state',
            coalesce(d->>'completeness','complete'));
        INSERT INTO cards.schedule_intervals
            SELECT rev,component,(d->>'weekday')::smallint,(v->>'opens')::time,(v->>'closes')::time,
                coalesce((v->>'end_day_offset')::smallint,0)
            FROM cards.elements(periods) v;
    END LOOP;
    FOR c IN SELECT * FROM cards.elements(body->'calendars') LOOP
        pin:=(c->>'version_id')::uuid;
        SELECT v.calendar_id INTO calendar FROM cards.calendar_versions v
            JOIN cards.exception_calendars k USING(calendar_id)
            WHERE v.version_id=pin AND (k.territory_id IS NULL OR EXISTS(
                SELECT FROM cards.revision_territories t WHERE t.revision_id=rev AND t.territory_id=k.territory_id));
        PERFORM access.check_input(FOUND,'calendar_out_of_scope');
        INSERT INTO cards.schedule_calendar_links VALUES(rev,component,calendar,pin);
        FOR e IN SELECT * FROM cards.elements(c->'effects') LOOP
            periods:=coalesce(e->'intervals','[]');
            PERFORM access.check_input(jsonb_typeof(periods)='array' AND
                (e->>'effect'='closed')=(jsonb_array_length(periods)=0)
                AND EXISTS(SELECT FROM cards.calendar_event_versions v WHERE v.version_id=pin
                    AND v.event_id=(e->>'event_id')::uuid AND v.event_kind='confirmed'),'invalid_effect');
            INSERT INTO cards.schedule_exception_effects VALUES(rev,component,pin,(e->>'event_id')::uuid,e->>'effect');
            INSERT INTO cards.exception_intervals
                SELECT rev,component,pin,(e->>'event_id')::uuid,(v->>'opens')::time,(v->>'closes')::time,
                    coalesce((v->>'end_day_offset')::smallint,0)
                FROM cards.elements(periods) v;
        END LOOP;
    END LOOP;
END $$;

CREATE FUNCTION cards.capture_components(rev uuid,binding uuid,facts jsonb) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE key text; value jsonb; position integer; component uuid;
BEGIN
    FOREACH key IN ARRAY ARRAY['contacts','prestations','conditions','costs','directions','schedules'] LOOP
        IF NOT facts?key THEN CONTINUE; END IF;
        position:=0;
        FOR value IN SELECT * FROM cards.elements(facts->key) LOOP
            position:=position+1;
            component:=coalesce((value->>'component_id')::uuid,gen_random_uuid());
            INSERT INTO cards.components VALUES(rev,component,binding,key,position);
            CASE key
            WHEN 'contacts' THEN
                PERFORM access.check_input(access.shape(value,ARRAY['channel','value'],
                    ARRAY['component_id','label','is_public'])
                    AND jsonb_typeof(value->'value')='string'
                    AND (NOT value?'is_public' OR jsonb_typeof(value->'is_public')='boolean'),'invalid_contact');
                INSERT INTO cards.contact_entries VALUES(rev,component,value->>'channel',value->>'value',
                    value->>'label',coalesce((value->>'is_public')::boolean,false));
            WHEN 'prestations' THEN
                PERFORM access.check_input(access.shape(value,ARRAY['code'],
                    ARRAY['component_id','label','original_codes','uncertain']),'invalid_prestation');
                INSERT INTO cards.offering_facts VALUES(rev,component,value->>'code',value->>'label',
                    ARRAY(SELECT jsonb_array_elements_text(value->'original_codes')),
                    coalesce((value->>'uncertain')::boolean,false));
            WHEN 'conditions' THEN
                PERFORM access.check_input(access.shape(value,ARRAY['type'],
                    ARRAY['component_id','code','label','scope','uncertain']),'invalid_condition');
                INSERT INTO cards.access_conditions VALUES(rev,component,value->>'type',value->>'code',
                    value->>'label',value->>'scope',coalesce((value->>'uncertain')::boolean,false));
            WHEN 'costs' THEN
                PERFORM access.check_input(access.shape(value,ARRAY['state'],
                    ARRAY['component_id','amount','currency','scope']),'invalid_cost');
                INSERT INTO cards.costs VALUES(rev,component,value->>'state',(value->>'amount')::numeric,
                    value->>'currency',value->>'scope');
            WHEN 'directions' THEN
                PERFORM access.check_input(access.shape(value,ARRAY['description'],ARRAY['component_id']),
                    'invalid_directions');
                INSERT INTO cards.directions VALUES(rev,component,value->>'description');
            WHEN 'schedules' THEN
                PERFORM cards.hours(rev,component,value);
            END CASE;
        END LOOP;
    END LOOP;
END $$;

CREATE FUNCTION cards.require_reference(who uuid,context text,resource uuid,rev uuid,expected_kind text)
RETURNS uuid LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE target cards.entity_revisions;
BEGIN
    SELECT * INTO target FROM cards.entity_revisions WHERE revision_id=rev AND kind=expected_kind;
    PERFORM access.authorize(FOUND);
    IF (context,resource) IS DISTINCT FROM (target.domain,target.resource_id) THEN
        PERFORM FROM access.grants g WHERE g.actor_id=who AND g.kind=target.domain
            AND g.resource_id=target.resource_id AND g.capability='read' FOR SHARE;
        PERFORM access.authorize(FOUND);
    END IF;
    RETURN target.entity_id;
END $$;

CREATE FUNCTION cards.save_locations(rev uuid,prior_rev uuid,who uuid,context text,resource uuid,places jsonb)
RETURNS void LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE item jsonb; n integer:=0; binding uuid; version uuid; location uuid; overrides jsonb;
BEGIN
    FOR item IN SELECT * FROM cards.elements(places,200) LOOP
        n:=n+1;
        binding:=(item->>'binding_id')::uuid;
        location:=(item->>'location_revision')::uuid;
        overrides:=coalesce(item->'specific','{}');
        PERFORM access.check_input(access.shape(item,ARRAY['binding_id','location_revision'],ARRAY['label','specific'])
            AND access.shape(overrides,'{}',ARRAY['contacts','prestations','conditions','costs','directions','schedules']),
            'invalid_site');
        PERFORM cards.require_reference(who,context,resource,location,'location');
        SELECT binding_version INTO version FROM cards.service_at_location p
            WHERE p.revision_id=prior_rev AND p.binding_id=binding AND p.location_revision=location
              AND p.specific=overrides AND p.label IS NOT DISTINCT FROM item->>'label';
        INSERT INTO cards.service_at_location VALUES(rev,binding,coalesce(version,gen_random_uuid()),
            n,location,item->>'label',overrides);
        PERFORM cards.capture_components(rev,binding,overrides);
    END LOOP;
END $$;

CREATE FUNCTION cards.save_addresses(rev uuid,addresses jsonb) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE item jsonb; n integer:=0; snap uuid;
BEGIN
    FOR item IN SELECT * FROM cards.elements(addresses) LOOP
        n:=n+1;
        PERFORM access.check_input(access.shape(item,ARRAY['address_id','line1'],
            ARRAY['address_type','line2','city','province','postal_code','country','original',
                'snapshot_id','street_id','access_id']),'invalid_address');
        snap:=(item->>'snapshot_id')::uuid;
        IF snap IS NOT NULL THEN
            PERFORM access.check_input(EXISTS(SELECT FROM geo.address_builds WHERE snapshot_id=snap AND sealed)
                AND (item->>'access_id' IS NULL OR EXISTS(SELECT FROM geo.civic_numbers c WHERE c.snapshot_id=snap
                AND c.street_id=item->>'street_id' AND c.access_id=item->>'access_id')),'invalid_address_match');
        END IF;
        INSERT INTO cards.addresses VALUES(rev,(item->>'address_id')::uuid,n,coalesce(item->>'address_type','physical'),
            item->>'line1',item->>'line2',item->>'city',item->>'province',item->>'postal_code',item->>'country',
            item->>'original',snap,item->>'street_id',item->>'access_id');
    END LOOP;
END $$;

-- Internal typed constructor shared by preparation saves and catalogue
-- decisions. Callers authorize resource writes and derive the prior revision.
CREATE FUNCTION cards.save(context text,resource uuid,who uuid,subtype text,base uuid,doc jsonb,note text)
RETURNS uuid LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE subject uuid; rev uuid:=gen_random_uuid(); ref jsonb; i integer:=0; path text;
    keys text[]:=ARRAY['description','contacts','territories','schedules','extensions'];
BEGIN
    PERFORM access.check_input(subtype IN ('organization','location','service'),'invalid_kind');
    keys:=keys||CASE subtype
        WHEN 'organization' THEN ARRAY['organization_type','website','tax_identifier']
        WHEN 'location' THEN ARRAY['location_type','accessibility','addresses','organizations']
        ELSE ARRAY['delivery_mode','operational_status','eligibility','application_process','fees','website',
            'places','organizations','prestations','conditions','costs','directions','languages','classifications',
            'linked_contacts'] END;
    PERFORM access.check_input(access.shape(doc,ARRAY['name','original_language'],keys)
        AND jsonb_typeof(doc->'name')='string' AND jsonb_typeof(doc->'original_language')='string'
        AND access.has_text(doc->>'name') AND access.has_text(note)
        AND (NOT doc?'extensions' OR jsonb_typeof(doc->'extensions')='object')
        AND NOT EXISTS(SELECT FROM jsonb_each(doc) x WHERE x.key IN ('description','website',
            'tax_identifier','organization_type','location_type','accessibility','eligibility','application_process',
            'fees','operational_status','delivery_mode') AND jsonb_typeof(x.value) NOT IN ('string','null')),
        'invalid_card');
    IF base IS NULL THEN
        INSERT INTO cards.entities(kind,created_by) VALUES(subtype,who) RETURNING entity_id INTO subject;
    ELSE
        subject:=cards.require_reference(who,context,resource,base,subtype);
    END IF;
    INSERT INTO cards.entity_revisions(revision_id,entity_id,kind,prior,domain,resource_id,actor_id,reason,
        name,description,original_language,body,digest)
    VALUES(rev,subject,subtype,base,context,resource,who,note,doc->>'name',doc->>'description',
        doc->>'original_language',doc,access.digest(doc));
    -- A site can supply hours for a common contact. Register those
    -- contact components before validating any dependent site schedule.
    PERFORM cards.capture_components(rev,NULL,doc);
    IF doc?'territories' THEN
        INSERT INTO cards.revision_territories SELECT rev,tid::uuid
            FROM jsonb_array_elements_text(doc->'territories') tid;
    END IF;
    CASE subtype
    WHEN 'organization' THEN
        INSERT INTO cards.organization_revisions(revision_id,organization_type,website,tax_identifier)
            VALUES(rev,doc->>'organization_type',doc->>'website',doc->>'tax_identifier');
    WHEN 'location' THEN
        INSERT INTO cards.location_revisions(revision_id,location_type,accessibility)
            VALUES(rev,doc->>'location_type',doc->>'accessibility');
        IF doc?'addresses' THEN PERFORM cards.save_addresses(rev,doc->'addresses'); END IF;
    WHEN 'service' THEN
        INSERT INTO cards.service_revisions(revision_id,delivery_mode,operational_status,eligibility,
            application_process,fees,website)
        VALUES(rev,coalesce(doc->>'delivery_mode','unknown'),coalesce(doc->>'operational_status','active'),
            doc->>'eligibility',doc->>'application_process',doc->>'fees',doc->>'website');
        IF doc?'languages' THEN
            INSERT INTO cards.service_languages SELECT rev,lang FROM jsonb_array_elements_text(doc->'languages') lang;
        END IF;
        IF doc?'classifications' THEN
            INSERT INTO taxonomy.assignments SELECT rev,t.release_id,t.axis_id,t.term_id
                FROM jsonb_to_recordset(doc->'classifications') t(release_id uuid,axis_id uuid,term_id uuid);
        END IF;
        IF doc?'places' THEN PERFORM cards.save_locations(rev,base,who,context,resource,doc->'places'); END IF;
    END CASE;
    IF doc?'organizations' THEN
        FOR ref IN SELECT * FROM cards.elements(doc->'organizations') LOOP
            i:=i+1;
            PERFORM access.check_input(access.shape(ref,ARRAY['revision_id','role'])
                AND (subtype='service' OR ref->>'role'<>'provider'),'invalid_organization_role');
            PERFORM cards.require_reference(who,context,resource,(ref->>'revision_id')::uuid,'organization');
            INSERT INTO cards.organization_links VALUES(rev,(ref->>'revision_id')::uuid,ref->>'role',i);
        END LOOP;
    END IF;
    IF doc?'linked_contacts' THEN
        FOR ref IN SELECT * FROM cards.elements(doc->'linked_contacts') LOOP
            PERFORM access.check_input(EXISTS(SELECT FROM cards.organization_links l WHERE l.revision_id=rev
                AND l.organization_revision=(ref->>'owner_revision')::uuid),'unrelated_contact');
            INSERT INTO cards.service_contact_links VALUES(rev,(ref->>'owner_revision')::uuid,
                (ref->>'component_id')::uuid);
        END LOOP;
    END IF;
    FOREACH path IN ARRAY ARRAY['name','description','eligibility','application_process','fees','accessibility'] LOOP
        IF access.has_text(doc->>path) THEN
            INSERT INTO i18n.revision_content_links VALUES(rev,path,
                i18n.unit(subject,path,doc->>'original_language',doc->>path));
        END IF;
    END LOOP;
    RETURN rev;
END $$;

CREATE FUNCTION cards.closure(rev uuid) RETURNS TABLE(revision_id uuid)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH direct(id) AS (
        SELECT rev UNION SELECT location_revision FROM cards.service_at_location WHERE revision_id=rev
    )
    SELECT id FROM direct UNION
    SELECT o.organization_revision FROM cards.organization_links o JOIN direct d ON d.id=o.revision_id
$$;

CREATE FUNCTION cards.eligible(rev uuid) RETURNS boolean
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT CASE WHEN s.revision_id IS NULL THEN true
        WHEN s.delivery_mode IN ('in_person','itinerant') THEN
            EXISTS(SELECT FROM cards.service_at_location WHERE revision_id=rev)
        WHEN s.delivery_mode IN ('telephone','online') THEN
            EXISTS(SELECT FROM (
                SELECT contact.revision_id,contact.component_id
                    FROM cards.contact_entries contact WHERE contact.revision_id=rev
                UNION ALL
                SELECT link.owner_revision,link.component_id
                    FROM cards.service_contact_links link WHERE link.revision_id=rev
            ) direct_or_linked JOIN cards.contact_entries c USING(revision_id,component_id)
            JOIN cards.components component USING(revision_id,component_id)
            WHERE c.is_public AND component.binding_id IS NULL
                AND CASE s.delivery_mode WHEN 'telephone' THEN c.channel IN ('phone','whatsapp')
                    ELSE c.channel IN ('web','email') END)
        ELSE true END FROM cards.entity_revisions r
    LEFT JOIN cards.service_revisions s USING(revision_id) WHERE r.revision_id=rev
$$;

GRANT EXECUTE ON FUNCTION api.calendar_publish TO egi_reference_writer,egi_app_editor;
GRANT EXECUTE ON FUNCTION api.calendars TO egi_reference_writer,egi_app_editor,egi_importer;

-- Return every real occurrence of a civil boundary (zero for a skipped time).
CREATE FUNCTION cards.civil_occurrences(civil timestamp,zone text) RETURNS SETOF timestamptz
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
 WITH offsets AS (
 SELECT DISTINCT (p AT TIME ZONE zone)-(p AT TIME ZONE 'UTC') AS delta
 FROM generate_series((civil AT TIME ZONE 'UTC')-interval '2 days',(civil AT TIME ZONE 'UTC')+interval '2 days',interval '1 hour') p
 ), candidates AS (SELECT (civil-delta) AT TIME ZONE 'UTC' AS instant FROM offsets)
 SELECT instant FROM candidates WHERE instant AT TIME ZONE zone=civil
$$;
-- Clock jumps themselves are boundaries even when a civil endpoint is skipped.
CREATE FUNCTION cards.clock_changes(zone text,lo timestamptz,hi timestamptz) RETURNS SETOF timestamptz
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE a timestamptz; b timestamptz; m timestamptz; cursor_at timestamptz; old_offset interval; new_offset interval;
BEGIN
 cursor_at:=lo;
 WHILE cursor_at<hi LOOP
 a:=cursor_at; b:=least(cursor_at+interval '6 hours',hi);
 old_offset:=(a AT TIME ZONE zone)-(a AT TIME ZONE 'UTC');
 new_offset:=(b AT TIME ZONE zone)-(b AT TIME ZONE 'UTC');
 IF old_offset<>new_offset THEN
 WHILE b-a>interval '1 microsecond' LOOP
 m:=a+(b-a)/2;
 IF (m AT TIME ZONE zone)-(m AT TIME ZONE 'UTC')=old_offset THEN a:=m; ELSE b:=m; END IF;
 END LOOP;
 RETURN NEXT b;
 END IF;
 cursor_at:=least(cursor_at+interval '6 hours',hi);
 END LOOP;
END $$;

CREATE FUNCTION cards.schedule_set(rev uuid,binding uuid,category text,contact uuid)
RETURNS SETOF cards.schedules LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT s.* FROM cards.schedules s JOIN cards.components c USING(revision_id,component_id)
    WHERE s.revision_id=rev AND s.scope=category AND s.contact_id IS NOT DISTINCT FROM contact
      AND c.binding_id IS NOT DISTINCT FROM (SELECT p.binding_id FROM cards.service_at_location p
          WHERE p.revision_id=rev AND p.binding_id=binding AND p.specific?'schedules')
      AND (binding IS NULL OR EXISTS(SELECT FROM cards.service_at_location a
          WHERE a.revision_id=rev AND a.binding_id=binding))
$$;

-- Evaluate each local start day independently. Keep the prior day's spill
-- into today, even across a civil offset change or end of validity.
CREATE FUNCTION cards.open_state(rev uuid,binding uuid,instant timestamptz,category text,contact uuid,
    weekly boolean) RETURNS jsonb
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE s cards.schedules; civil timestamp; day date; d cards.schedule_days;
    seen integer:=0; active boolean:=false; incomplete boolean:=false; warning boolean:=false;
    special boolean:=false; event_count integer; exception text; status text; zone text; appt boolean;
BEGIN
    IF NOT weekly AND category IN ('service','intake') AND EXISTS(SELECT FROM cards.service_revisions r
        WHERE r.revision_id=rev AND operational_status IN ('temporarily_closed','defunct')) THEN
        RETURN jsonb_build_object('status','closed','basis','operational_status','certainty','declared');
    END IF;
    FOR s IN SELECT * FROM cards.schedule_set(rev,binding,category,contact) LOOP
        civil:=instant AT TIME ZONE s.timezone;
        IF s.valid_from>civil::date OR s.valid_to<civil::date THEN CONTINUE; END IF;
        -- On valid_to only yesterday's overnight tail can contribute.
        -- It is not a second set of rules for today's start times.
        IF s.valid_to IS NULL OR civil::date<s.valid_to THEN
            seen:=seen+1;
            zone:=s.timezone;
            appt:=s.appointment;
        ELSIF seen=0 THEN
            zone:=s.timezone;
            appt:=s.appointment;
        END IF;
        FOR i IN 0..1 LOOP
            day:=civil::date-i;
            IF s.valid_from>day THEN CONTINUE; END IF;
            IF s.valid_to<=day THEN CONTINUE; END IF;
            exception:=NULL;
            IF NOT weekly THEN
                SELECT count(*),min(coalesce(e.effect,'unknown')) INTO event_count,exception
                FROM cards.schedule_calendar_links l
                JOIN cards.calendar_event_versions v USING(version_id)
                LEFT JOIN cards.schedule_exception_effects e ON (l.revision_id,l.schedule_id,l.version_id,v.event_id)
                    =(e.revision_id,e.schedule_id,e.version_id,e.event_id)
                WHERE l.revision_id=rev AND l.schedule_id=s.component_id
                    AND day BETWEEN v.date_from AND v.date_until;
                IF event_count>1 OR exception='unknown' THEN
                    IF i=0 THEN warning:=true; ELSE incomplete:=true; END IF;
                    CONTINUE;
                END IF;
                IF exception IS NOT NULL THEN
                    special:=true;
                    IF EXISTS(SELECT FROM cards.exception_intervals x JOIN cards.calendar_event_versions v
                        USING(version_id,event_id) WHERE x.revision_id=rev AND x.schedule_id=s.component_id
                        AND day BETWEEN v.date_from AND v.date_until
                        AND civil>=day+x.opens AND civil<day+x.end_day_offset+x.closes) THEN active:=true; END IF;
                    IF exception IN ('closed','replace') THEN CONTINUE; END IF;
                END IF;
            END IF;
            SELECT * INTO d FROM cards.schedule_days WHERE revision_id=rev AND schedule_id=s.component_id
                AND weekday=extract(isodow FROM day);
            IF NOT FOUND OR d.state='unknown' OR d.completeness<>'complete' OR s.completeness<>'complete' THEN
                incomplete:=true;
            END IF;
            IF EXISTS(SELECT FROM cards.schedule_intervals x WHERE x.revision_id=rev
                AND x.schedule_id=s.component_id AND x.weekday=extract(isodow FROM day)
                AND civil>=day+x.opens AND civil<day+x.end_day_offset+x.closes) THEN active:=true; END IF;
        END LOOP;
    END LOOP;
    IF seen=0 AND active THEN seen:=1; END IF;
    status:=CASE WHEN seen<>1 OR warning THEN 'unknown' WHEN active THEN 'open'
        WHEN incomplete THEN 'unknown' ELSE 'closed' END;
    RETURN jsonb_build_object('status',status,'timezone',CASE WHEN seen=1 THEN zone END,
        'certainty',CASE WHEN status='unknown' THEN 'unknown' ELSE 'declared' END,
        'basis',CASE WHEN seen<>1 THEN 'missing_or_conflicting' WHEN warning THEN 'calendar_warning'
            WHEN special THEN 'confirmed_calendar_effect' ELSE 'weekly_local_clock' END,
        'appointment',appt,'contact_warning',warning);
END $$;

CREATE FUNCTION cards.opening(rev uuid,binding uuid,instant timestamptz,
    category text DEFAULT 'service',contact uuid DEFAULT NULL,weekly boolean DEFAULT false) RETURNS jsonb
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE state jsonb:=cards.open_state(rev,binding,instant,category,contact,weekly);
    boundary timestamptz; transition timestamptz; next_state text; closing timestamptz;
BEGIN
    PERFORM access.check_input(isfinite(instant),'finite_instant_required');
    IF state->>'basis'<>'operational_status' AND EXISTS(
        SELECT FROM cards.schedule_set(rev,binding,category,contact)) THEN
        FOR boundary IN
            WITH rules AS MATERIALIZED (SELECT * FROM cards.schedule_set(rev,binding,category,contact)),
            days AS (
                SELECT r.component_id,r.timezone,(instant AT TIME ZONE r.timezone)::date+n AS day
                FROM rules r CROSS JOIN generate_series(-1,9) n
            ), periods AS (
                SELECT schedule_id,weekday,opens,closes,end_day_offset FROM cards.schedule_intervals
                    WHERE revision_id=rev
                UNION ALL
                SELECT schedule_id,NULL,opens,closes,end_day_offset FROM cards.exception_intervals
                    WHERE revision_id=rev AND NOT weekly
            ), bounds AS (
                SELECT timezone,day::timestamp AS civil FROM days
                UNION SELECT d.timezone,d.day+p.opens FROM days d JOIN periods p ON p.schedule_id=d.component_id
                    AND (p.weekday IS NULL OR p.weekday=extract(isodow FROM d.day))
                UNION SELECT d.timezone,d.day+p.end_day_offset+p.closes FROM days d JOIN periods p
                    ON p.schedule_id=d.component_id AND (p.weekday IS NULL OR p.weekday=extract(isodow FROM d.day))
            ), actual AS (
                SELECT cards.civil_occurrences(civil,timezone) AS at_time FROM bounds
                UNION SELECT cards.clock_changes(timezone,instant,instant+interval '192 hours') FROM rules
            ) SELECT at_time FROM actual WHERE at_time>instant AND at_time<=instant+interval '192 hours'
            ORDER BY at_time
        LOOP
            next_state:=cards.open_state(rev,binding,boundary,category,contact,weekly)->>'status';
            IF next_state<>state->>'status' THEN
                transition:=boundary;
                IF state->>'status'='open' AND next_state='closed' THEN closing:=transition; END IF;
                EXIT;
            END IF;
        END LOOP;
    END IF;
    RETURN state||jsonb_build_object('next_transition_at',transition,'closes_at',closing,
        'seconds_until_close',extract(epoch FROM closing-instant),
        'next_status',CASE WHEN transition IS NOT NULL THEN next_state END);
END $$;

COMMENT ON FUNCTION api.calendar_publish IS 'Publish one complete attributed exception calendar against the expected version.';
COMMENT ON FUNCTION api.calendars IS 'List current exception calendars or an exact historical edition.';
COMMENT ON TABLE cards.entities IS 'One stable typed entity identity with no global current head.';
COMMENT ON COLUMN cards.entities.entity_id IS 'Stable typed entity, independent of the selected revision.';
COMMENT ON COLUMN cards.entities.kind IS 'Discriminator constrained to the supported kinds in this domain.';
COMMENT ON COLUMN cards.entities.created_by IS 'Creating actor. The first invitation is issued by the administrator before an actor exists.';
COMMENT ON COLUMN cards.entities.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE cards.entity_revisions IS 'One immutable description in its owning scope, with exact prior and attributed reason.';
COMMENT ON COLUMN cards.entity_revisions.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.entity_revisions.entity_id IS 'Stable typed entity, independent of the selected revision.';
COMMENT ON COLUMN cards.entity_revisions.kind IS 'Discriminator constrained to the supported kinds in this domain.';
COMMENT ON COLUMN cards.entity_revisions.prior IS 'Preceding version, absent for a new identity.';
COMMENT ON COLUMN cards.entity_revisions.domain IS 'Registered scope type that owns the revision.';
COMMENT ON COLUMN cards.entity_revisions.resource_id IS 'Preparation or catalogue in which this revision was recorded.';
COMMENT ON COLUMN cards.entity_revisions.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN cards.entity_revisions.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN cards.entity_revisions.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN cards.entity_revisions.name IS 'Display name preserved as entered.';
COMMENT ON COLUMN cards.entity_revisions.description IS 'Optional descriptive text in the original language.';
COMMENT ON COLUMN cards.entity_revisions.original_language IS 'Registered language of the original description.';
COMMENT ON COLUMN cards.entity_revisions.body IS 'Full private input including extensions. Public reads use an allowlist.';
COMMENT ON COLUMN cards.entity_revisions.digest IS 'SHA-256 of canonical JSONB text in UTF-8.';
COMMENT ON TABLE cards.organization_revisions IS 'Organization-only fields for one typed revision.';
COMMENT ON COLUMN cards.organization_revisions.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.organization_revisions.kind IS 'Discriminator constrained to the supported kinds in this domain.';
COMMENT ON COLUMN cards.organization_revisions.organization_type IS 'Organization form or category, if supplied.';
COMMENT ON COLUMN cards.organization_revisions.website IS 'Supplied website, absent if unknown.';
COMMENT ON COLUMN cards.organization_revisions.tax_identifier IS 'Optional private fiscal identifier. Omit from public presentation.';
COMMENT ON TABLE cards.location_revisions IS 'Facility fields, independent of addresses or reviewed coordinates.';
COMMENT ON COLUMN cards.location_revisions.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.location_revisions.kind IS 'Discriminator constrained to the supported kinds in this domain.';
COMMENT ON COLUMN cards.location_revisions.location_type IS 'Kind of facility, independent of service delivery.';
COMMENT ON COLUMN cards.location_revisions.accessibility IS 'Original accessibility information.';
COMMENT ON TABLE cards.service_revisions IS 'Delivery, declared status and editorial fields of a service revision.';
COMMENT ON COLUMN cards.service_revisions.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.service_revisions.kind IS 'Discriminator constrained to the supported kinds in this domain.';
COMMENT ON COLUMN cards.service_revisions.delivery_mode IS 'Delivery channel. Unknown conveys no physical-site guarantee.';
COMMENT ON COLUMN cards.service_revisions.operational_status IS 'Declared service state. Temporary closure overrides weekly hours.';
COMMENT ON COLUMN cards.service_revisions.eligibility IS 'Original eligibility wording, separate from typed conditions.';
COMMENT ON COLUMN cards.service_revisions.application_process IS 'Original instructions for access.';
COMMENT ON COLUMN cards.service_revisions.fees IS 'Original fee description, independent of typed cost facts.';
COMMENT ON COLUMN cards.service_revisions.website IS 'Supplied website, absent if unknown.';
COMMENT ON TABLE cards.revision_territories IS 'Declared scope of this entity revision. Separate from catalogue coverage.';
COMMENT ON COLUMN cards.revision_territories.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.revision_territories.territory_id IS 'Geographic scope. Null leaves this rule independent of territory.';
COMMENT ON TABLE cards.service_languages IS 'Language in which the service is delivered.';
COMMENT ON COLUMN cards.service_languages.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.service_languages.language IS 'Registered language code for the wording.';
COMMENT ON TABLE taxonomy.assignments IS 'One term from a precise vocabulary release applied to a service revision.';
COMMENT ON COLUMN taxonomy.assignments.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN taxonomy.assignments.release_id IS 'Immutable vocabulary edition.';
COMMENT ON COLUMN taxonomy.assignments.axis_id IS 'Exact classification dimension within a vocabulary.';
COMMENT ON COLUMN taxonomy.assignments.term_id IS 'Stable term identifier within an axis.';
COMMENT ON TABLE i18n.revision_content_links IS 'Field-to-original mapping for exact translation reuse.';
COMMENT ON COLUMN i18n.revision_content_links.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN i18n.revision_content_links.field IS 'Field path within the described entity.';
COMMENT ON COLUMN i18n.revision_content_links.content_id IS 'Identity of verified bytes inside a sharing domain.';
COMMENT ON TABLE cards.organization_links IS 'Ordered provider, host or other organization association.';
COMMENT ON COLUMN cards.organization_links.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.organization_links.organization_revision IS 'Exact organization version for this relationship.';
COMMENT ON COLUMN cards.organization_links.role IS 'Explicit relationship code, such as provider or host.';
COMMENT ON COLUMN cards.organization_links.ordinal IS 'One-based position in the ordered collection.';
COMMENT ON TABLE cards.addresses IS 'One structured location address and optional reference match.';
COMMENT ON COLUMN cards.addresses.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.addresses.address_id IS 'Stable address identity inside a location.';
COMMENT ON COLUMN cards.addresses.ordinal IS 'One-based position in the ordered collection.';
COMMENT ON COLUMN cards.addresses.address_type IS 'Physical, postal or virtual address classification.';
COMMENT ON COLUMN cards.addresses.line1 IS 'First structured street line.';
COMMENT ON COLUMN cards.addresses.line2 IS 'Optional further address detail.';
COMMENT ON COLUMN cards.addresses.city IS 'Municipality or locality as supplied.';
COMMENT ON COLUMN cards.addresses.province IS 'Optional administrative subdivision.';
COMMENT ON COLUMN cards.addresses.postal_code IS 'Original postal code including leading zeroes.';
COMMENT ON COLUMN cards.addresses.country IS 'Two-letter uppercase country code when supplied.';
COMMENT ON COLUMN cards.addresses.original IS 'Private source spelling independent of standardized fields.';
COMMENT ON COLUMN cards.addresses.snapshot_id IS 'Pinned ANNCSU build identity.';
COMMENT ON COLUMN cards.addresses.street_id IS 'Opaque ANNCSU street identifier inside the build.';
COMMENT ON COLUMN cards.addresses.access_id IS 'Optional exact ANNCSU entrance belonging to the selected street.';
COMMENT ON TABLE cards.service_at_location IS 'Versioned site relationship and override keys. No primary site is implied.';
COMMENT ON COLUMN cards.service_at_location.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.service_at_location.binding_id IS 'Service-to-location binding key. Null on a common service fact.';
COMMENT ON COLUMN cards.service_at_location.binding_version IS 'Exact binding and overrides, preserved across unrelated service edits.';
COMMENT ON COLUMN cards.service_at_location.ordinal IS 'One-based position in the ordered collection.';
COMMENT ON COLUMN cards.service_at_location.location_revision IS 'Pinned location revision supplying the site.';
COMMENT ON COLUMN cards.service_at_location.label IS 'Human-readable label as supplied.';
COMMENT ON COLUMN cards.service_at_location.specific IS 'Explicit site replacements. Empty arrays clear and missing keys inherit.';
COMMENT ON TABLE cards.components IS 'Stable common or site-specific fact identity and position.';
COMMENT ON COLUMN cards.components.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.components.component_id IS 'Stable component identifier within a revision.';
COMMENT ON COLUMN cards.components.binding_id IS 'Service-to-location binding key. Null on a common service fact.';
COMMENT ON COLUMN cards.components.field IS 'Field path within the described entity.';
COMMENT ON COLUMN cards.components.ordinal IS 'One-based position in the ordered collection.';
COMMENT ON TABLE cards.contact_entries IS 'One channel and value with explicit visibility intent.';
COMMENT ON COLUMN cards.contact_entries.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.contact_entries.component_id IS 'Stable component identifier within a revision.';
COMMENT ON COLUMN cards.contact_entries.channel IS 'Contact channel, independent of visibility.';
COMMENT ON COLUMN cards.contact_entries.value IS 'Original contact value. Private by default.';
COMMENT ON COLUMN cards.contact_entries.label IS 'Human-readable label as supplied.';
COMMENT ON COLUMN cards.contact_entries.is_public IS 'Explicit consent for public presentation, still subject to current restrictions.';
COMMENT ON TABLE cards.service_contact_links IS 'Explicit reuse of a contact belonging to a linked organization.';
COMMENT ON COLUMN cards.service_contact_links.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.service_contact_links.owner_revision IS 'Pinned provider revision owning the reused contact.';
COMMENT ON COLUMN cards.service_contact_links.component_id IS 'Stable component identifier within a revision.';
COMMENT ON TABLE cards.offering_facts IS 'Declared prestation and namespace-preserving source codes.';
COMMENT ON COLUMN cards.offering_facts.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.offering_facts.component_id IS 'Stable component identifier within a revision.';
COMMENT ON COLUMN cards.offering_facts.code IS 'Stable machine-readable code in this scope.';
COMMENT ON COLUMN cards.offering_facts.label IS 'Human-readable label as supplied.';
COMMENT ON COLUMN cards.offering_facts.original_codes IS 'Original producer codes without label-based inference.';
COMMENT ON COLUMN cards.offering_facts.uncertain IS 'True when the assertion is qualified or uncertain.';
COMMENT ON TABLE cards.access_conditions IS 'A typed admission or audience condition.';
COMMENT ON COLUMN cards.access_conditions.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.access_conditions.component_id IS 'Stable component identifier within a revision.';
COMMENT ON COLUMN cards.access_conditions.condition_type IS 'Type of requirement or intended audience.';
COMMENT ON COLUMN cards.access_conditions.code IS 'Stable machine-readable code in this scope.';
COMMENT ON COLUMN cards.access_conditions.label IS 'Human-readable label as supplied.';
COMMENT ON COLUMN cards.access_conditions.scope IS 'Declared applicability of this fact.';
COMMENT ON COLUMN cards.access_conditions.uncertain IS 'True when the assertion is qualified or uncertain.';
COMMENT ON TABLE cards.costs IS 'One structured cost fact and optional monetary amount.';
COMMENT ON COLUMN cards.costs.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.costs.component_id IS 'Stable component identifier within a revision.';
COMMENT ON COLUMN cards.costs.state IS 'Cost classification independent of the amount.';
COMMENT ON COLUMN cards.costs.amount IS 'Amount in major currency units, absent for an unspecified cost.';
COMMENT ON COLUMN cards.costs.currency IS 'Three-letter uppercase currency paired with amount.';
COMMENT ON COLUMN cards.costs.scope IS 'Declared applicability of this fact.';
COMMENT ON TABLE cards.directions IS 'One instruction on how to reach or use the service.';
COMMENT ON COLUMN cards.directions.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.directions.component_id IS 'Stable component identifier within a revision.';
COMMENT ON COLUMN cards.directions.description IS 'Optional descriptive text in the original language.';
COMMENT ON TABLE cards.exception_calendars IS 'Shared calendar, optionally bounded to one territory.';
COMMENT ON COLUMN cards.exception_calendars.calendar_id IS 'Stable exception calendar identity.';
COMMENT ON COLUMN cards.exception_calendars.code IS 'Stable machine-readable code in this scope.';
COMMENT ON COLUMN cards.exception_calendars.territory_id IS 'Geographic scope. Null leaves this rule independent of territory.';
COMMENT ON COLUMN cards.exception_calendars.head IS 'Currently selected immutable revision.';
COMMENT ON TABLE cards.calendar_versions IS 'One complete approved calendar publication.';
COMMENT ON COLUMN cards.calendar_versions.version_id IS 'Exact frozen edition of the exception calendar.';
COMMENT ON COLUMN cards.calendar_versions.calendar_id IS 'Stable exception calendar identity.';
COMMENT ON COLUMN cards.calendar_versions.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN cards.calendar_versions.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN cards.calendar_versions.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE cards.calendar_event_versions IS 'Exact advisory or confirmed event and inclusive dates.';
COMMENT ON COLUMN cards.calendar_event_versions.version_id IS 'Exact frozen edition of the exception calendar.';
COMMENT ON COLUMN cards.calendar_event_versions.event_id IS 'Stable calendar event identity.';
COMMENT ON COLUMN cards.calendar_event_versions.name IS 'Display name preserved as entered.';
COMMENT ON COLUMN cards.calendar_event_versions.description IS 'Optional descriptive text in the original language.';
COMMENT ON COLUMN cards.calendar_event_versions.event_kind IS 'Advisory warning or confirmed event requiring an interpreted effect.';
COMMENT ON COLUMN cards.calendar_event_versions.date_from IS 'First affected local calendar date, inclusive.';
COMMENT ON COLUMN cards.calendar_event_versions.date_until IS 'Last affected local calendar date, inclusive.';
COMMENT ON TABLE cards.schedules IS 'Local-clock rule for a service, intake, facility, organization or contact.';
COMMENT ON COLUMN cards.schedules.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.schedules.component_id IS 'Stable component identifier within a revision.';
COMMENT ON COLUMN cards.schedules.scope IS 'Service, intake, organization, location or specific contact.';
COMMENT ON COLUMN cards.schedules.contact_id IS 'Contact component in this revision. Null for non-contact hours.';
COMMENT ON COLUMN cards.schedules.timezone IS 'IANA time zone for civil-clock evaluation.';
COMMENT ON COLUMN cards.schedules.completeness IS 'Whether absence may imply closure instead of an unknown schedule.';
COMMENT ON COLUMN cards.schedules.valid_from IS 'Inclusive first effective date. Null for an open start.';
COMMENT ON COLUMN cards.schedules.valid_to IS 'Exclusive upper date. Null for an open end.';
COMMENT ON COLUMN cards.schedules.appointment IS 'Whether the provider declares that an appointment is required.';
COMMENT ON TABLE cards.schedule_days IS 'Coverage and certainty for one declared weekday.';
COMMENT ON COLUMN cards.schedule_days.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.schedule_days.schedule_id IS 'Exact schedule component for this revision.';
COMMENT ON COLUMN cards.schedule_days.weekday IS 'ISO weekday from Monday 1 through Sunday 7.';
COMMENT ON COLUMN cards.schedule_days.state IS 'Intervals, explicitly closed, or unknown.';
COMMENT ON COLUMN cards.schedule_days.completeness IS 'Whether absence may imply closure instead of an unknown schedule.';
COMMENT ON TABLE cards.schedule_intervals IS 'Half-open interval on a declared start day, including overnight periods.';
COMMENT ON COLUMN cards.schedule_intervals.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.schedule_intervals.schedule_id IS 'Exact schedule component for this revision.';
COMMENT ON COLUMN cards.schedule_intervals.weekday IS 'ISO weekday from Monday 1 through Sunday 7.';
COMMENT ON COLUMN cards.schedule_intervals.opens IS 'Inclusive opening time on the local start day.';
COMMENT ON COLUMN cards.schedule_intervals.closes IS 'Exclusive closing time in the declared time zone.';
COMMENT ON COLUMN cards.schedule_intervals.end_day_offset IS 'Zero for same-day closing, one for next-day closing. Maximum span is 24 hours.';
COMMENT ON TABLE cards.schedule_calendar_links IS 'Exact shared calendar version adopted by a schedule.';
COMMENT ON COLUMN cards.schedule_calendar_links.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.schedule_calendar_links.schedule_id IS 'Exact schedule component for this revision.';
COMMENT ON COLUMN cards.schedule_calendar_links.calendar_id IS 'Stable exception calendar identity.';
COMMENT ON COLUMN cards.schedule_calendar_links.version_id IS 'Exact frozen edition of the exception calendar.';
COMMENT ON TABLE cards.schedule_exception_effects IS 'Interpreted effect of a confirmed event on one schedule.';
COMMENT ON COLUMN cards.schedule_exception_effects.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.schedule_exception_effects.schedule_id IS 'Exact schedule component for this revision.';
COMMENT ON COLUMN cards.schedule_exception_effects.version_id IS 'Exact frozen edition of the exception calendar.';
COMMENT ON COLUMN cards.schedule_exception_effects.event_id IS 'Event with an explicit interpretation.';
COMMENT ON COLUMN cards.schedule_exception_effects.effect IS 'Interpretation of a confirmed event for this schedule.';
COMMENT ON TABLE cards.exception_intervals IS 'Additional or replacement civil-clock interval on an event day.';
COMMENT ON COLUMN cards.exception_intervals.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.exception_intervals.schedule_id IS 'Exact schedule component for this revision.';
COMMENT ON COLUMN cards.exception_intervals.version_id IS 'Exact frozen edition of the exception calendar.';
COMMENT ON COLUMN cards.exception_intervals.event_id IS 'Event supplying the additional or replacement intervals.';
COMMENT ON COLUMN cards.exception_intervals.opens IS 'Inclusive opening time on the local start day.';
COMMENT ON COLUMN cards.exception_intervals.closes IS 'Exclusive closing time in the declared time zone.';
COMMENT ON COLUMN cards.exception_intervals.end_day_offset IS 'Zero for same-day closing, one for next-day closing. Maximum span is 24 hours.';

COMMENT ON FUNCTION cards.capture_components IS 'Persist typed details associated with the whole revision or an exact site binding.';
COMMENT ON FUNCTION cards.civil_occurrences IS 'Resolve possible instants for a local civil time, including clock gaps and repeated times.';
COMMENT ON FUNCTION cards.clock_changes IS 'Find timezone offset transitions inside the schedule evaluation interval.';
COMMENT ON FUNCTION cards.closure IS 'Enumerate exact typed revision dependencies of a service, organization or place.';
COMMENT ON FUNCTION cards.elements IS 'Validate a bounded array of component objects before processing it.';
COMMENT ON FUNCTION cards.eligible IS 'Check whether a typed revision is suitable for catalogue selection.';
COMMENT ON FUNCTION cards.hours IS 'Store and validate schedule intervals, weekdays, exception effects and calendar references.';
COMMENT ON FUNCTION cards.one_subtype IS 'Require exactly the subtype corresponding to a typed revision at constraint time.';
COMMENT ON FUNCTION cards.open_state IS 'Evaluate one service, intake or contact schedule at the requested instant and site.';
COMMENT ON FUNCTION cards.opening IS 'Assemble the operating result and optional weekly representation for a verified target.';
COMMENT ON FUNCTION cards.require_reference IS 'Enforce type and authorization for an exact related revision before linking it.';
COMMENT ON FUNCTION cards.save IS 'Validate a private card body and retain typed facts under an immutable revision.';
COMMENT ON FUNCTION cards.save_addresses IS 'Record addresses of a place revision with stable component identifiers.';
COMMENT ON FUNCTION cards.save_locations IS 'Resolve each delivery site and persist its exact place revision and specific overrides.';
COMMENT ON FUNCTION cards.schedule_set IS 'Choose applicable schedules using the category, contact and explicit site override.';

COMMIT;
