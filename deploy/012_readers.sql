-- Deploy egi_catalogue:012_readers
-- requires: 011_publication
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
CREATE SCHEMA hsds AUTHORIZATION egi_core_owner;
SET LOCAL ROLE egi_core_owner;

COMMENT ON SCHEMA hsds IS 'Read-only release projections and exclusions reached through api.hsds_rows. No canonical state.';

CREATE FUNCTION api.catalogues(p_public boolean DEFAULT true) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(false);
BEGIN
    PERFORM access.authorize(p_public OR access.member('egi_app_editor'));
    RETURN QUERY SELECT jsonb_build_object('catalogue_id',c.catalogue_id,'slug',c.slug,'title',c.title,
        'release_id',c.active_release,'public_sequence',c.public_sequence,
        'intake',coalesce(s.enabled,false),'territories',coalesce((
            SELECT jsonb_agg(jsonb_build_object('territory_id',t.territory_id,'code',t.code,'name',b.name)
                ORDER BY t.code)
            FROM catalogue.territories x JOIN geo.territories t USING(territory_id)
            JOIN geo.territory_revisions b ON b.revision_id=x.revision_id
            WHERE x.configuration_id=CASE WHEN p_public THEN r.configuration_id ELSE c.configuration_id END),'[]'))
        FROM catalogue.catalogues c LEFT JOIN catalogue.releases r ON r.release_id=c.active_release
        LEFT JOIN catalogue.intake_settings s ON s.catalogue_id=c.catalogue_id
        WHERE c.enabled AND CASE WHEN p_public THEN c.active_release IS NOT NULL
            ELSE access.allowed(who,'catalogue',c.catalogue_id,'read') END ORDER BY c.slug;
END $$;

-- Snapshot tokens are consistency witnesses, not credentials. Every operation
-- rebuilds the authorized selection in its own transaction before using it.
CREATE FUNCTION api.catalogue_snapshot(p_catalogue uuid,p_mode text DEFAULT 'public',p_release uuid DEFAULT NULL,
    p_preparation uuid DEFAULT NULL,p_territory uuid DEFAULT NULL,p_language text DEFAULT NULL,
    p_instant timestamptz DEFAULT transaction_timestamp(),p_version uuid DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE c catalogue.catalogues; who uuid; selection uuid; config uuid; work bigint; prep bigint; result jsonb;
BEGIN
    IF current_setting('transaction_isolation') NOT IN ('repeatable read','serializable') THEN
        RAISE EXCEPTION USING ERRCODE='25001',MESSAGE='consistent_snapshot_required';
    END IF;
    PERFORM access.check_input(p_catalogue IS NOT NULL AND isfinite(p_instant)
        AND p_mode IN ('public','working','trial','preview','history')
        AND (p_mode='trial' OR p_version IS NULL) AND (p_mode<>'trial' OR p_preparation IS NOT NULL)
        AND (p_mode IN ('preview','history','public') OR p_release IS NULL)
        AND (p_mode NOT IN ('preview','history') OR p_release IS NOT NULL)
        AND (p_language IS NULL OR length(p_language) BETWEEN 1 AND 64),'invalid_selection');
    IF p_mode='public' AND p_preparation IS NULL THEN
        who:=access.actor(false,p_catalogue);
    ELSE
        PERFORM access.authorize(access.member('egi_app_editor'));
        who:=catalogue.authorize(p_catalogue,'read',false);
        IF p_mode='preview' THEN
            PERFORM access.authorize(access.allowed(who,'catalogue',p_catalogue,'approve')
                OR access.allowed(who,'catalogue',p_catalogue,'publish'));
        END IF;
    END IF;
    SELECT * INTO c FROM catalogue.catalogues WHERE catalogue_id=p_catalogue AND enabled;
    PERFORM access.authorize(FOUND);
    IF p_mode='public' THEN
        PERFORM access.authorize(c.active_release IS NOT NULL);
        PERFORM access.check_version(p_release IS NULL OR p_release=c.active_release);
        selection:=c.active_release;
    ELSIF p_mode IN ('preview','history') THEN
        selection:=p_release;
        IF p_mode='history' THEN
            PERFORM access.authorize(EXISTS(SELECT FROM catalogue.activations
                WHERE catalogue_id=p_catalogue AND release_id=selection));
        END IF;
    ELSE
        work:=c.revision;
    END IF;
    IF selection IS NOT NULL THEN
        SELECT configuration_id INTO config FROM catalogue.releases
            WHERE catalogue_id=p_catalogue AND release_id=selection;
        PERFORM access.authorize(FOUND);
    ELSE
        config:=c.configuration_id;
    END IF;
    IF p_territory IS NOT NULL THEN
        PERFORM access.authorize(EXISTS(SELECT FROM catalogue.territories
            WHERE configuration_id=config AND territory_id=p_territory));
    END IF;
    IF p_preparation IS NOT NULL THEN
        PERFORM catalogue.input_access(p_preparation,who,false);
        SELECT revision INTO prep FROM preparation.preparations WHERE preparation_id=p_preparation
            AND (intake_for IS NULL OR intake_for=p_catalogue);
        PERFORM access.authorize(FOUND);
        IF p_version IS NOT NULL THEN PERFORM preparation.check_pin(p_preparation,p_version); END IF;
        IF p_mode<>'trial' THEN prep:=NULL; END IF;
    END IF;
    result:=jsonb_build_object('catalogue_id',p_catalogue,'mode',p_mode,'release_id',selection,
        'configuration_id',config,'preparation_id',p_preparation,'version_id',p_version,
        'territory_id',p_territory,'language',p_language,'instant',p_instant,'revision',work,
        'audience',access.digest(to_jsonb(who)),'preparation_revision',prep,'public_sequence',c.public_sequence,'policy_version',c.policy_version);
    RETURN result||jsonb_build_object('token',access.digest(jsonb_build_array(result,who,pg_backend_pid(),
        transaction_timestamp(),pg_current_snapshot()::text)));
END $$;

CREATE FUNCTION catalogue.assert_snapshot(ctx jsonb,cache boolean DEFAULT false) RETURNS boolean
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE actual jsonb;
BEGIN
    actual:=api.catalogue_snapshot((ctx->>'catalogue_id')::uuid,ctx->>'mode',(ctx->>'release_id')::uuid,
        (ctx->>'preparation_id')::uuid,(ctx->>'territory_id')::uuid,ctx->>'language',
        (ctx->>'instant')::timestamptz,(ctx->>'version_id')::uuid);
    IF cache THEN RETURN actual-'token'=ctx-'token'; END IF;
    PERFORM access.check_version(actual=ctx);
    RETURN true;
END $$;

CREATE FUNCTION api.catalogue_check(p_snapshot jsonb) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
    SELECT catalogue.assert_snapshot(p_snapshot,true)
$$;

CREATE FUNCTION catalogue.trial_allowed(cid uuid,item uuid,channel text DEFAULT NULL,val text DEFAULT NULL,
    label text DEFAULT NULL) RETURNS boolean LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT NOT EXISTS(
        SELECT FROM catalogue.support s JOIN catalogue.listing_versions v USING(listing_version)
        JOIN catalogue.listings l USING(listing_id) WHERE s.item_id=item AND l.catalogue_id=cid AND
        CASE WHEN channel IS NULL THEN NOT catalogue.visible(cid,l.listing_id)
            ELSE NOT catalogue.contact_visible(cid,l.listing_id,channel,val,label) END)
$$;
CREATE INDEX support_item ON catalogue.support(item_id,listing_version);

CREATE FUNCTION catalogue.wording(ctx jsonb,rev uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce(jsonb_object_agg(u.field,i18n.resolve((ctx->>'catalogue_id')::uuid,u.content_id,
        ctx->>'language',CASE WHEN ctx->>'release_id' IS NULL THEN h.publication_id ELSE p.publication_id END)),'{}')
        FROM i18n.revision_content_links u
        LEFT JOIN catalogue.release_translations p ON p.release_id=(ctx->>'release_id')::uuid
            AND p.content_id=u.content_id AND p.language=ctx->>'language'
        LEFT JOIN i18n.translation_heads h ON ctx->>'release_id' IS NULL
            AND h.catalogue_id=(ctx->>'catalogue_id')::uuid AND h.content_id=u.content_id AND h.language=ctx->>'language'
        WHERE u.revision_id=rev
$$;

CREATE FUNCTION catalogue.label(ctx jsonb,rev uuid,original text) RETURNS text
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT CASE WHEN ctx->>'language' IS NULL THEN original ELSE
        coalesce(catalogue.wording(ctx,rev)#>>'{name,text}',original) END
$$;

CREATE FUNCTION catalogue.subject(ctx jsonb,id uuid) RETURNS uuid
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT CASE WHEN ctx->>'release_id' IS NULL THEN id ELSE coalesce((SELECT listing_id
        FROM catalogue.release_aliases WHERE release_id=(ctx->>'release_id')::uuid AND old_id=id),id) END
$$;

CREATE FUNCTION catalogue.position(ctx jsonb,lid uuid,bid uuid,bver uuid,loc uuid,addr uuid)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE cid uuid:=(ctx->>'catalogue_id')::uuid; selection uuid:=(ctx->>'release_id')::uuid;
    chosen uuid; ok boolean;
BEGIN
    IF access.hidden(cid,'address',addr) OR access.hidden(cid,'point',addr) THEN RETURN NULL; END IF;
    IF selection IS NOT NULL THEN
        SELECT review_id INTO chosen FROM catalogue.release_positions
            WHERE release_id=selection AND listing_id=lid AND binding_id=bid AND binding_version=bver AND address_id=addr;
    ELSE
        SELECT v.review_id,v.approved INTO chosen,ok FROM geo.position_jobs j
            JOIN geo.observations o USING(job_id) JOIN geo.reviews v USING(observation_id)
            WHERE j.location_revision=loc AND j.address_id=addr AND
                ((ctx->>'mode'='working' AND j.domain='catalogue' AND j.resource_id=cid AND j.target_id=lid
                    AND j.binding_version=bver)
                OR (j.domain='preparation' AND (j.binding_version IS NULL OR j.binding_version=bver) AND
                    ((ctx->>'mode'='trial' AND j.resource_id=(ctx->>'preparation_id')::uuid AND
                        CASE WHEN ctx->>'version_id' IS NULL THEN EXISTS(SELECT FROM preparation.items i
                            WHERE i.item_id=j.target_id AND i.head=j.target_version)
                        ELSE EXISTS(SELECT FROM preparation.members m WHERE m.version_id=(ctx->>'version_id')::uuid
                            AND m.item_version=j.target_version) END)
                    OR (ctx->>'mode'='working' AND EXISTS(SELECT FROM catalogue.adoptions a
                        JOIN catalogue.adoption_members m USING(adoption_id) WHERE a.catalogue_id=cid
                        AND a.status='applied' AND m.item_version=j.target_version)))))
            ORDER BY (j.domain='catalogue') DESC,v.sequence DESC LIMIT 1;
        IF NOT ok THEN RETURN NULL; END IF;
    END IF;
    IF chosen IS NULL THEN RETURN NULL; END IF;
    RETURN (SELECT jsonb_build_object('longitude',public.ST_X(o.point),'latitude',public.ST_Y(o.point),
        'accuracy',o.accuracy,'attribution',o.attribution,'confidence',o.confidence)
        FROM geo.reviews v JOIN geo.observations o USING(observation_id)
        WHERE v.review_id=chosen AND v.approved AND o.point IS NOT NULL);
END $$;

CREATE FUNCTION catalogue.addresses(ctx jsonb,lid uuid,bid uuid,bver uuid,loc uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce(jsonb_agg(jsonb_build_object('address_id',a.address_id,'address_type',a.address_type,
        'line1',a.line1,'line2',a.line2,'city',a.city,'province',a.province,'postal_code',a.postal_code,
        'country',a.country,'point',catalogue.position(ctx,lid,bid,bver,loc,a.address_id))
        ORDER BY a.ordinal),'[]') FROM cards.addresses a WHERE a.revision_id=loc
        AND NOT access.hidden((ctx->>'catalogue_id')::uuid,'address',a.address_id)
$$;

CREATE FUNCTION catalogue.contacts(ctx jsonb,lid uuid,rev uuid,bid uuid,linked boolean DEFAULT false)
RETURNS jsonb LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce(jsonb_agg(jsonb_build_object('component_id',c.component_id,'channel',c.channel,'value',c.value,
        'label',c.label,'linked',linked) ORDER BY x.ordinal,c.component_id),'[]')
        FROM (
            SELECT a.* FROM cards.contact_entries a WHERE NOT linked AND a.revision_id=rev
            UNION ALL
            SELECT a.* FROM cards.service_contact_links k JOIN cards.contact_entries a
                ON a.revision_id=k.owner_revision AND a.component_id=k.component_id
                WHERE linked AND k.revision_id=rev
        ) c JOIN cards.components x USING(revision_id,component_id)
        WHERE c.is_public AND x.binding_id IS NOT DISTINCT FROM (
            SELECT b.binding_id FROM cards.service_at_location b
            WHERE b.revision_id=rev AND b.binding_id=bid AND b.specific?'contacts')
        AND CASE WHEN ctx->>'mode'='trial' THEN
            catalogue.trial_allowed((ctx->>'catalogue_id')::uuid,lid,c.channel,c.value,c.label)
            ELSE catalogue.contact_visible((ctx->>'catalogue_id')::uuid,lid,c.channel,c.value,c.label) END
$$;

CREATE FUNCTION catalogue.weekly(rev uuid,bid uuid,contacts jsonb) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce(jsonb_agg(jsonb_build_object('scope',s.scope,'contact_id',s.contact_id,
        'timezone',s.timezone,'appointment',s.appointment,'completeness',s.completeness,
        'valid_from',s.valid_from,'valid_to',s.valid_to,
        'days',coalesce((SELECT jsonb_agg(jsonb_build_object('weekday',d.weekday,'state',d.state,
            'completeness',d.completeness,'intervals',coalesce((SELECT jsonb_agg(jsonb_build_object(
                'opens',i.opens,'closes',i.closes,'end_day_offset',i.end_day_offset) ORDER BY i.opens)
                FROM cards.schedule_intervals i WHERE i.revision_id=rev AND i.schedule_id=s.component_id
                    AND i.weekday=d.weekday),'[]')) ORDER BY d.weekday)
            FROM cards.schedule_days d WHERE d.revision_id=rev AND d.schedule_id=s.component_id),'[]'),
        'calendars',coalesce((SELECT jsonb_agg(k.version_id ORDER BY k.version_id)
            FROM cards.schedule_calendar_links k WHERE k.revision_id=rev AND k.schedule_id=s.component_id),'[]'))
        ORDER BY x.ordinal),'[]') FROM cards.schedules s JOIN cards.components x USING(revision_id,component_id)
        WHERE s.revision_id=rev AND x.binding_id IS NOT DISTINCT FROM bid AND (s.contact_id IS NULL
            OR EXISTS(SELECT FROM jsonb_array_elements(contacts) c WHERE c->>'component_id'=s.contact_id::text))
$$;

-- Only the explicitly validated factual fields are projected. Derive
-- contacts, weekly hours and their identifiers from typed components.
CREATE FUNCTION catalogue.details(ctx jsonb,lid uuid,rev uuid,bid uuid,facts jsonb) RETURNS jsonb
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb; contact_list jsonb:='[]';
BEGIN
    SELECT coalesce(jsonb_object_agg(key,value),'{}') INTO result FROM jsonb_each(facts)
        WHERE key IN ('directions','conditions','costs','prestations');
    IF facts?'contacts' OR facts?'schedules' OR bid IS NULL THEN
        contact_list:=catalogue.contacts(ctx,lid,rev,bid);
    END IF;
    IF facts?'contacts' OR bid IS NULL THEN
        result:=result||jsonb_build_object('contacts',contact_list);
    END IF;
    IF facts?'schedules' THEN
        result:=result||jsonb_build_object('schedules',catalogue.weekly(rev,bid,contact_list));
    END IF;
    RETURN result;
END $$;

CREATE FUNCTION catalogue.taxonomy(ctx jsonb,rev uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH at(day) AS (SELECT ((ctx->>'instant')::timestamptz AT TIME ZONE 'Europe/Rome')::date)
    SELECT coalesce(jsonb_agg(jsonb_build_object('axis_id',t.axis_id,'axis',a.code,'term_id',t.term_id,
        'code',k.code,'label',coalesce(w.wording->>'text',t.label),'wording',w.wording,
        'release_id',t.release_id) ORDER BY a.code,k.code),'[]')
        FROM taxonomy.assignments x JOIN taxonomy.term_revisions t USING(release_id,axis_id,term_id)
        JOIN taxonomy.terms k USING(axis_id,term_id) JOIN taxonomy.axes a ON a.axis_id=t.axis_id
        JOIN catalogue.taxonomy_adoptions p ON p.axis_id=t.axis_id AND p.release_id=t.release_id
        LEFT JOIN catalogue.release_translations frozen ON frozen.release_id=(ctx->>'release_id')::uuid
            AND frozen.content_id=t.label_content_id AND frozen.language=ctx->>'language'
        LEFT JOIN i18n.translation_heads working ON ctx->>'release_id' IS NULL
            AND working.catalogue_id=(ctx->>'catalogue_id')::uuid
            AND working.content_id=t.label_content_id AND working.language=ctx->>'language'
        CROSS JOIN LATERAL (SELECT i18n.resolve((ctx->>'catalogue_id')::uuid,t.label_content_id,ctx->>'language',
            coalesce(frozen.publication_id,working.publication_id)) AS wording) w CROSS JOIN at
        WHERE x.revision_id=rev AND p.configuration_id=(ctx->>'configuration_id')::uuid
            AND p.valid_from<=day AND p.valid_to>day AND (t.valid_from IS NULL OR t.valid_from<=day)
            AND (t.valid_to IS NULL OR t.valid_to>day)
$$;

CREATE FUNCTION catalogue.area_allowed(ctx jsonb,lid uuid,lv uuid,rev uuid) RETURNS boolean
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE area uuid:=(ctx->>'territory_id')::uuid; chosen boolean; selection uuid:=(ctx->>'release_id')::uuid;
BEGIN
    IF area IS NULL THEN RETURN true; END IF;
    IF selection IS NOT NULL THEN
        SELECT g.eligible INTO chosen FROM catalogue.release_coverage r JOIN geo.service_coverage g USING(membership_id)
            WHERE r.release_id=selection AND r.listing_id=lid AND r.territory_id=area;
    ELSIF ctx->>'mode'='working' THEN
        SELECT g.eligible INTO chosen FROM geo.service_coverage g JOIN catalogue.territories t USING(territory_id,revision_id)
            WHERE g.listing_version=lv AND g.territory_id=area AND t.configuration_id=(ctx->>'configuration_id')::uuid
            ORDER BY g.sequence DESC LIMIT 1;
    END IF;
    IF chosen IS NOT NULL THEN RETURN chosen; END IF;
    RETURN NOT EXISTS(SELECT FROM cards.revision_territories WHERE revision_id=rev)
        OR EXISTS(SELECT FROM cards.revision_territories WHERE revision_id=rev AND territory_id=area);
END $$;

CREATE FUNCTION catalogue.filters(f jsonb) RETURNS void
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE entry record;
BEGIN
    PERFORM access.check_input(access.shape(f,'{}',ARRAY['search','prestations','conditions','access','languages',
        'terms','open_now','position','delivery_modes']) AND octet_length(f::text)<=32768
        AND (NOT f?'search' OR (jsonb_typeof(f->'search')='string' AND length(f->>'search')<=160))
        AND (NOT f?'terms' OR jsonb_typeof(f->'terms')='object')
        AND (NOT f?'open_now' OR jsonb_typeof(f->'open_now')='boolean')
        AND (NOT f?'position' OR jsonb_typeof(f->'position')='boolean'),'invalid_filter');
    FOR entry IN SELECT * FROM jsonb_each(f-'search'-'terms'-'open_now'-'position')
        UNION ALL SELECT * FROM jsonb_each(f->'terms')
    LOOP
        PERFORM access.check_input(jsonb_typeof(entry.value)='array' AND jsonb_array_length(entry.value)<=100
            AND NOT EXISTS(SELECT FROM jsonb_array_elements(entry.value) t
                WHERE jsonb_typeof(t)<>'string' OR NOT access.has_text(t#>>'{}')),'invalid_selection');
    END LOOP;
END $$;

CREATE FUNCTION catalogue.same_site(f jsonb,base jsonb,overrides jsonb) RETURNS boolean
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT NOT EXISTS(SELECT FROM jsonb_array_elements_text(f->'prestations') p WHERE NOT EXISTS(
        SELECT FROM jsonb_array_elements(coalesce(overrides->'prestations',base->'prestations')) x
        WHERE x->>'code'=p OR x->'original_codes'?p))
    AND NOT EXISTS(SELECT FROM jsonb_array_elements_text(f->'conditions') c WHERE NOT EXISTS(
        SELECT FROM jsonb_array_elements(coalesce(overrides->'conditions',base->'conditions')) x WHERE x->>'type'=c))
    AND NOT EXISTS(SELECT FROM jsonb_array_elements_text(f->'access') a WHERE NOT EXISTS(
        SELECT FROM jsonb_array_elements(coalesce(overrides->'conditions',base->'conditions')) x WHERE x->>'code'=a))
$$;

-- Null means excluded. An empty array identifies a matching remote or
-- unlocated service with no site bindings.
CREATE FUNCTION catalogue.matching(ctx jsonb,lid uuid,lv uuid,rev uuid,f jsonb) RETURNS uuid[]
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE original jsonb; area uuid:=(ctx->>'territory_id')::uuid; cid uuid:=(ctx->>'catalogue_id')::uuid;
    result uuid[]; terms jsonb; remote boolean; p record; used boolean:=false;
    need_time boolean:=coalesce((f->>'open_now')::boolean,false);
    need_point boolean:=coalesce((f->>'position')::boolean,false);
    need_facts boolean:=f?|ARRAY['prestations','conditions','access'];
BEGIN
    IF area IS NOT NULL AND NOT catalogue.area_allowed(ctx,lid,lv,rev) THEN RETURN NULL; END IF;
    IF f?'terms' THEN
        terms:=catalogue.taxonomy(ctx,rev);
        IF EXISTS(SELECT FROM jsonb_each(f->'terms') a WHERE NOT EXISTS(SELECT FROM jsonb_array_elements(terms) x
            WHERE x->>'axis'=a.key AND a.value?(x->>'term_id'))) THEN RETURN NULL; END IF;
    END IF;
    IF f?'languages' AND EXISTS(SELECT FROM jsonb_array_elements_text(f->'languages') l WHERE NOT EXISTS(
        SELECT FROM cards.service_languages x WHERE x.revision_id=rev AND x.language=l)) THEN RETURN NULL; END IF;
    SELECT s.delivery_mode IN ('online','telephone'),CASE WHEN need_facts THEN e.body END INTO remote,original
        FROM cards.service_revisions s JOIN cards.entity_revisions e USING(revision_id) WHERE s.revision_id=rev
        AND (NOT f?'delivery_modes' OR f->'delivery_modes'?s.delivery_mode);
    IF NOT FOUND THEN RETURN NULL; END IF;
    IF NOT remote THEN
        FOR p IN SELECT b.*,e.entity_id FROM cards.service_at_location b
            JOIN cards.entity_revisions e ON e.revision_id=b.location_revision
            WHERE b.revision_id=rev ORDER BY b.ordinal
        LOOP
            used:=true;
            IF access.hidden(cid,'location',p.entity_id) THEN CONTINUE; END IF;
            IF need_facts AND NOT catalogue.same_site(f,original,p.specific) THEN CONTINUE; END IF;
            IF need_time AND cards.open_state(rev,p.binding_id,(ctx->>'instant')::timestamptz,
                'service',NULL,false)->>'status' IS DISTINCT FROM 'open' THEN CONTINUE; END IF;
            IF need_point AND NOT EXISTS(SELECT FROM cards.addresses a WHERE a.revision_id=p.location_revision
                AND catalogue.position(ctx,lid,p.binding_id,p.binding_version,p.location_revision,a.address_id)
                IS NOT NULL) THEN CONTINUE; END IF;
            result:=array_append(result,p.binding_id);
        END LOOP;
    END IF;
    IF used THEN RETURN result; END IF;
    IF need_point OR (need_facts AND NOT catalogue.same_site(f,original,'{}')) OR
        (need_time AND cards.open_state(rev,NULL,(ctx->>'instant')::timestamptz,'service',NULL,false)->>'status'
            IS DISTINCT FROM 'open') THEN RETURN NULL; END IF;
    RETURN '{}';
END $$;

CREATE FUNCTION catalogue.pick(ctx jsonb,wanted uuid,f jsonb,maxrows int,start_at int)
RETURNS TABLE(id uuid,pin uuid,rev uuid,check_id uuid,matches uuid[])
LANGUAGE plpgsql STABLE SET plan_cache_mode=force_custom_plan SET search_path=pg_catalog,pg_temp AS $$
DECLARE cid uuid:=(ctx->>'catalogue_id')::uuid; selection uuid:=(ctx->>'release_id')::uuid;
    pid uuid:=(ctx->>'preparation_id')::uuid; frozen uuid:=(ctx->>'version_id')::uuid;
    needle text:=lower(btrim(coalesce(f->>'search','')));
    pattern text:='%'||replace(replace(replace(needle,'!','!!'),'%','!%'),'_','!_')||'%'; one_id uuid:=catalogue.subject(ctx,wanted);
    hides boolean; sites boolean; skip_match boolean;
BEGIN
    PERFORM catalogue.filters(f);
    hides:=EXISTS(SELECT FROM catalogue.moderation_withdrawals WHERE catalogue_id=cid AND reinstated_at IS NULL)
        OR EXISTS(SELECT FROM access.visibility_policies WHERE catalogue_id=cid AND kind='listing');
    sites:=EXISTS(SELECT FROM access.visibility_policies WHERE catalogue_id=cid AND kind='location');
    skip_match:=NOT sites AND (f-'search')='{}' AND ctx->>'territory_id' IS NULL;
    IF selection IS NOT NULL THEN
        RETURN QUERY SELECT e.listing_id,e.listing_version,e.revision_id,e.verification_id,m.found
        FROM catalogue.release_entries e JOIN cards.service_revisions s USING(revision_id)
        CROSS JOIN LATERAL (SELECT CASE WHEN skip_match THEN '{}'::uuid[] ELSE
            catalogue.matching(ctx,e.listing_id,e.listing_version,e.revision_id,f) END AS found OFFSET 0) m
        WHERE e.release_id=selection AND (one_id IS NULL OR e.listing_id=one_id)
            AND (one_id IS NOT NULL OR s.operational_status<>'defunct')
            AND (needle='' OR e.sort_name LIKE pattern ESCAPE '!' OR (ctx->>'language' IS NOT NULL
                AND position(needle IN lower(catalogue.label(ctx,e.revision_id,'')))>0))
            AND (pid IS NULL OR EXISTS(SELECT FROM catalogue.support x
                WHERE x.listing_version=e.listing_version AND x.preparation_id=pid))
            AND (NOT hides OR catalogue.visible(cid,e.listing_id)) AND m.found IS NOT NULL
        ORDER BY e.sort_name,e.listing_id LIMIT maxrows OFFSET start_at;
    ELSIF ctx->>'mode'='working' THEN
        RETURN QUERY SELECT l.listing_id,l.head,v.revision_id,
            (SELECT x.verification_id FROM catalogue.verifications x
             WHERE x.listing_version=l.head ORDER BY x.sequence DESC LIMIT 1),m.found
        FROM catalogue.listings l JOIN catalogue.listing_versions v ON v.listing_version=l.head
        JOIN cards.entity_revisions e ON e.revision_id=v.revision_id
        CROSS JOIN LATERAL (SELECT CASE WHEN skip_match THEN '{}'::uuid[] ELSE
            catalogue.matching(ctx,l.listing_id,l.head,v.revision_id,f) END AS found OFFSET 0) m
        WHERE l.catalogue_id=cid AND l.state='current' AND (one_id IS NULL OR l.listing_id=one_id)
            AND (needle='' OR position(needle IN lower(catalogue.label(ctx,v.revision_id,e.name)))>0)
            AND (pid IS NULL OR EXISTS(SELECT FROM catalogue.support x
                WHERE x.listing_version=l.head AND x.preparation_id=pid))
            AND (NOT hides OR catalogue.visible(cid,l.listing_id)) AND m.found IS NOT NULL
        ORDER BY lower(e.name) COLLATE "C",l.listing_id LIMIT maxrows OFFSET start_at;
    ELSE
        RETURN QUERY SELECT i.item_id,v.item_version,v.revision_id,NULL::uuid,m.found
        FROM preparation.items i LEFT JOIN preparation.members b ON b.item_id=i.item_id AND b.version_id=frozen
        JOIN preparation.item_versions v ON v.item_version=CASE WHEN frozen IS NULL THEN i.head ELSE b.item_version END
        JOIN cards.entity_revisions e ON e.revision_id=v.revision_id
        CROSS JOIN LATERAL (SELECT CASE WHEN skip_match THEN '{}'::uuid[] ELSE
            catalogue.matching(ctx,i.item_id,v.item_version,v.revision_id,f) END AS found OFFSET 0) m
        WHERE i.preparation_id=pid AND i.kind='service' AND v.state='ready'
            AND (one_id IS NULL OR i.item_id=one_id)
            AND (needle='' OR position(needle IN lower(catalogue.label(ctx,v.revision_id,e.name)))>0)
            AND (NOT hides OR catalogue.trial_allowed(cid,i.item_id)) AND m.found IS NOT NULL
        ORDER BY lower(e.name) COLLATE "C",i.item_id LIMIT maxrows OFFSET start_at;
    END IF;
END $$;

CREATE FUNCTION catalogue.attribution(ctx jsonb,lv uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce(jsonb_agg(jsonb_build_object('name',s.name,'publisher',s.publisher,'homepage',s.homepage,
        'license',s.license,'attribution',s.attribution) ORDER BY s.name,s.source_id),'[]')
        FROM sources.registry s JOIN access.source_admissions a USING(source_id)
        WHERE a.approved AND s.source_id IN (
            SELECT i.source_id FROM catalogue.support x JOIN preparation.items i USING(item_id)
            WHERE x.listing_version=lv AND ctx->>'mode'<>'trial'
            UNION SELECT i.source_id FROM preparation.item_versions v JOIN preparation.items i USING(item_id)
            WHERE v.item_version=lv AND ctx->>'mode'='trial')
$$;

CREATE FUNCTION catalogue.organizations(ctx jsonb,rev uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce(jsonb_agg(jsonb_build_object('organization_id',e.entity_id,'revision_id',e.revision_id,
        'role',o.role,'name',coalesce(w.value#>>'{name,text}',e.name),
        'description',coalesce(w.value#>>'{description,text}',e.description),'website',r.website)
        ORDER BY o.ordinal),'[]') FROM cards.organization_links o
        JOIN cards.organization_revisions r ON r.revision_id=o.organization_revision
        JOIN cards.entity_revisions e ON e.revision_id=r.revision_id
        CROSS JOIN LATERAL (SELECT CASE WHEN ctx->>'language' IS NOT NULL THEN catalogue.wording(ctx,e.revision_id)
            END AS value OFFSET 0) w WHERE o.revision_id=rev
$$;

CREATE FUNCTION catalogue.places(ctx jsonb,lid uuid,rev uuid,detail boolean) RETURNS jsonb
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE cid uuid:=(ctx->>'catalogue_id')::uuid; p record; addresses jsonb; point jsonb;
    location jsonb; result jsonb:='[]'; site jsonb;
BEGIN
    FOR p IN SELECT b.*,e.entity_id,e.name,e.description,x.accessibility FROM cards.service_at_location b
        JOIN cards.entity_revisions e ON e.revision_id=b.location_revision
        JOIN cards.location_revisions x ON x.revision_id=b.location_revision
        WHERE b.revision_id=rev AND NOT access.hidden(cid,'location',e.entity_id) ORDER BY b.ordinal
    LOOP
        addresses:=catalogue.addresses(ctx,lid,p.binding_id,p.binding_version,p.location_revision);
        SELECT a->'point' INTO point FROM jsonb_array_elements(addresses) a WHERE a->>'point' IS NOT NULL LIMIT 1;
        location:=jsonb_build_object('location_id',p.entity_id,'name',catalogue.label(ctx,p.location_revision,p.name),
            'point',point,'address',addresses#>>'{0,line1}');
        site:=jsonb_build_object('binding_id',p.binding_id,'binding_version',p.binding_version,'label',p.label);
        IF detail THEN
            location:=location||jsonb_build_object('revision_id',p.location_revision,'addresses',addresses,
                'description',p.description,'accessibility',p.accessibility,'organizations',
                catalogue.organizations(ctx,p.location_revision),'contacts',catalogue.contacts(ctx,lid,p.location_revision,NULL));
            site:=site||jsonb_build_object('specific',catalogue.details(ctx,lid,rev,p.binding_id,p.specific),
                'opening',cards.opening(rev,p.binding_id,(ctx->>'instant')::timestamptz));
        ELSE
            site:=site||jsonb_build_object('specific',jsonb_strip_nulls(jsonb_build_object(
                'prestations',p.specific->'prestations','conditions',p.specific->'conditions')));
        END IF;
        result:=result||jsonb_build_array(site||jsonb_build_object('place',location));
    END LOOP;
    RETURN result;
END $$;

CREATE FUNCTION catalogue.present(ctx jsonb,lid uuid,lv uuid,rev uuid,check_id uuid,matched uuid[],form text)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE e cards.entity_revisions; s cards.service_revisions; sites jsonb:='[]'; result jsonb; wording jsonb;
    full_card boolean:=form='detail'; verification jsonb; instant timestamptz:=(ctx->>'instant')::timestamptz;
BEGIN
    SELECT * INTO STRICT e FROM cards.entity_revisions WHERE revision_id=rev;
    SELECT * INTO STRICT s FROM cards.service_revisions WHERE revision_id=rev;
    IF s.delivery_mode NOT IN ('telephone','online') THEN sites:=catalogue.places(ctx,lid,rev,full_card); END IF;
    IF full_card OR ctx->>'language' IS NOT NULL THEN wording:=catalogue.wording(ctx,rev); END IF;
    IF cardinality(matched)=0 THEN
        matched:=ARRAY(SELECT (x->>'binding_id')::uuid FROM jsonb_array_elements(sites) x);
    END IF;
    result:=jsonb_build_object('id',lid,'version',lv,'name',coalesce(wording#>>'{name,text}',e.name),
        'status',s.operational_status,'delivery_mode',s.delivery_mode,'places',sites,
        'site_count',jsonb_array_length(sites),'matching_binding_ids',matched,
        'place',CASE WHEN jsonb_array_length(sites)=1 THEN sites#>'{0,place}' END,
        'prestations',coalesce(e.body->'prestations','[]'),'conditions',coalesce(e.body->'conditions','[]'),
        'languages',coalesce(e.body->'languages','[]'),'classifications',
            CASE WHEN e.body?'classifications' THEN catalogue.taxonomy(ctx,rev) ELSE '[]'::jsonb END);
    IF form='map' THEN RETURN result; END IF;
    IF check_id IS NOT NULL THEN
        SELECT jsonb_build_object('status',v.status,'checked_at',v.created_at,'valid_until',v.valid_until,
            'expired',coalesce(v.valid_until<=instant,false)) INTO verification
            FROM catalogue.verifications v WHERE v.verification_id=check_id AND v.listing_version=lv;
    END IF;
    result:=result||jsonb_build_object('description',coalesce(wording#>>'{description,text}',e.description),
        'opening',CASE WHEN full_card THEN cards.opening(rev,NULL,instant)
            ELSE cards.open_state(rev,NULL,instant,'service',NULL,false) END,
        'verification',coalesce(verification,'{"status":"unknown"}'));
    IF NOT full_card THEN RETURN result; END IF;
    RETURN result||catalogue.details(ctx,lid,rev,NULL,e.body)||jsonb_build_object('wording',wording,
        'eligibility',coalesce(wording#>>'{eligibility,text}',s.eligibility),
        'application_process',coalesce(wording#>>'{application_process,text}',s.application_process),
        'fees',coalesce(wording#>>'{fees,text}',s.fees),'website',s.website,
        'organizations',catalogue.organizations(ctx,rev),
        'linked_contacts',CASE WHEN e.body?'linked_contacts' THEN catalogue.contacts(ctx,lid,rev,NULL,true)
            ELSE '[]'::jsonb END,'sources',catalogue.attribution(ctx,lv));
END $$;

CREATE FUNCTION api.catalogue_rows(p_snapshot jsonb,p_filters jsonb DEFAULT '{}',p_limit int DEFAULT 100,
    p_offset int DEFAULT 0,p_format text DEFAULT 'map') RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0 AND p_format IN ('map','summary'),
        'invalid_page');
    RETURN QUERY SELECT catalogue.present(p_snapshot,x.id,x.pin,x.rev,x.check_id,x.matches,p_format)
        FROM catalogue.pick(p_snapshot,NULL,p_filters,p_limit,p_offset) x;
END $$;

CREATE FUNCTION api.catalogue_detail(p_snapshot jsonb,p_listing uuid,p_expected uuid DEFAULT NULL,
    p_filters jsonb DEFAULT '{}') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE row record;
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    PERFORM access.check_input(p_listing IS NOT NULL,'listing_required');
    SELECT * INTO row FROM catalogue.pick(p_snapshot,p_listing,p_filters,1,0);
    PERFORM access.authorize(FOUND);
    PERFORM access.check_version(p_expected IS NULL OR row.pin=p_expected);
    RETURN catalogue.present(p_snapshot,row.id,row.pin,row.rev,row.check_id,row.matches,'detail');
END $$;

CREATE FUNCTION api.catalogue_header(p_snapshot jsonb,p_filters jsonb DEFAULT '{}') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    WITH selection AS MATERIALIZED (
        SELECT x.* FROM catalogue.pick(p_snapshot,NULL,p_filters,NULL,0) x
    ), sites AS (
        SELECT x.id,b.binding_id,b.binding_version,b.location_revision FROM selection x
        JOIN cards.service_revisions s ON s.revision_id=x.rev AND s.delivery_mode NOT IN ('telephone','online')
        JOIN cards.service_at_location b ON b.revision_id=x.rev
        JOIN cards.entity_revisions l ON l.revision_id=b.location_revision
        WHERE (cardinality(x.matches)=0 OR b.binding_id=ANY(x.matches))
        AND NOT access.hidden((p_snapshot->>'catalogue_id')::uuid,'location',l.entity_id)
    )
    SELECT jsonb_build_object('count',(SELECT count(*) FROM selection),'sites',count(*),
        'located',count(*) FILTER(WHERE EXISTS(SELECT FROM cards.addresses a WHERE a.revision_id=b.location_revision
            AND catalogue.position(p_snapshot,b.id,b.binding_id,b.binding_version,b.location_revision,a.address_id)
                IS NOT NULL)),
        'digest',(SELECT access.digest(coalesce(jsonb_agg(jsonb_build_array(id,pin) ORDER BY id),'[]'))
            FROM selection),'snapshot',p_snapshot) INTO result FROM sites b;
    RETURN result;
END $$;

CREATE FUNCTION api.catalogue_facets(p_snapshot jsonb,p_filters jsonb DEFAULT '{}') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    WITH selection AS MATERIALIZED (
        SELECT x.*,e.body,s.delivery_mode FROM catalogue.pick(p_snapshot,NULL,p_filters,NULL,0) x
        JOIN cards.service_revisions s ON s.revision_id=x.rev JOIN cards.entity_revisions e ON e.revision_id=x.rev
    ), sites AS MATERIALIZED (
        SELECT x.id,x.body,b.specific FROM selection x LEFT JOIN cards.service_at_location b
            ON b.revision_id=x.rev AND x.delivery_mode NOT IN ('telephone','online')
            AND (cardinality(x.matches)=0 OR b.binding_id=ANY(x.matches))
    ), values_by_service AS (
        SELECT id,'delivery' AS facet,delivery_mode AS value FROM selection
        UNION ALL SELECT id,'language',jsonb_array_elements_text(body->'languages') FROM selection
        UNION ALL SELECT id,'prestations',v->>'code' FROM sites
            CROSS JOIN LATERAL jsonb_array_elements(coalesce(specific->'prestations',body->'prestations')) v
        UNION ALL SELECT id,'conditions',v->>'type' FROM sites
            CROSS JOIN LATERAL jsonb_array_elements(coalesce(specific->'conditions',body->'conditions')) v
        UNION ALL SELECT id,'axis/'||(v->>'axis'),v->>'term_id' FROM selection
            CROSS JOIN LATERAL jsonb_array_elements(catalogue.taxonomy(p_snapshot,rev)) v
            WHERE body?'classifications'
    ), totals AS (
        SELECT facet,value,count(DISTINCT id) AS n FROM values_by_service GROUP BY facet,value
    )
    SELECT coalesce(jsonb_object_agg(facet,counts),'{}') INTO result
        FROM (SELECT facet,jsonb_object_agg(value,n) AS counts FROM totals GROUP BY facet) x;
    RETURN result;
END $$;

CREATE FUNCTION api.catalogue_supplements(p_snapshot jsonb,p_ids uuid[]) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    PERFORM access.check_input(cardinality(p_ids) BETWEEN 1 AND 100 AND array_position(p_ids,NULL) IS NULL,
        'invalid_selection');
    RETURN QUERY SELECT jsonb_build_object('id',x.id,'version',x.pin,'organizations',
        catalogue.organizations(p_snapshot,x.rev),'linked_contacts',catalogue.contacts(p_snapshot,x.id,x.rev,NULL,true))
        FROM (SELECT DISTINCT unnest(p_ids) AS target) t
        CROSS JOIN LATERAL catalogue.pick(p_snapshot,t.target,'{}',1,0) x ORDER BY x.id;
END $$;

CREATE FUNCTION api.catalogue_export(p_snapshot jsonb,p_pairs jsonb) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE pair jsonb; x record; doc jsonb; site jsonb; bid uuid;
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    PERFORM access.check_input(jsonb_typeof(p_pairs)='array' AND jsonb_array_length(p_pairs) BETWEEN 1 AND 500,
        'invalid_selection');
    FOR pair IN SELECT * FROM cards.elements(p_pairs,500) LOOP
        PERFORM access.check_input(access.shape(pair,ARRAY['id','version','binding_id'])
            AND pair->>'id' IS NOT NULL,'invalid_pair');
        bid:=(pair->>'binding_id')::uuid;
        SELECT * INTO x FROM catalogue.pick(p_snapshot,(pair->>'id')::uuid,'{}',1,0);
        PERFORM access.authorize(FOUND);
        PERFORM access.check_version(x.pin=(pair->>'version')::uuid);
        doc:=catalogue.present(p_snapshot,x.id,x.pin,x.rev,x.check_id,x.matches,'detail');
        SELECT v INTO site FROM jsonb_array_elements(doc->'places') v WHERE (v->>'binding_id')::uuid=bid;
        PERFORM access.check_version(FOUND OR (bid IS NULL AND doc->'places'='[]'));
        RETURN NEXT (doc-'places'-'place'-'matching_binding_ids')||jsonb_build_object('site',site,
            'effective',(SELECT coalesce(jsonb_object_agg(key,value),'{}') FROM jsonb_each(doc)
                WHERE key IN ('directions','conditions','costs','prestations','contacts','schedules'))
                ||coalesce(site->'specific','{}'));
    END LOOP;
END $$;

CREATE FUNCTION api.catalogue_opening(p_snapshot jsonb,p_listing uuid,p_binding uuid DEFAULT NULL,
    p_category text DEFAULT 'service',p_contact uuid DEFAULT NULL,p_weekly boolean DEFAULT false) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE x record;
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    PERFORM access.check_input(p_listing IS NOT NULL AND p_category IN ('service','intake','contact')
        AND (p_category='contact')=(p_contact IS NOT NULL) AND p_weekly IS NOT NULL,'invalid_target');
    SELECT * INTO x FROM catalogue.pick(p_snapshot,p_listing,'{}',1,0);
    PERFORM access.authorize(FOUND AND (p_binding IS NULL OR EXISTS(
        SELECT FROM cards.service_at_location b JOIN cards.entity_revisions l ON l.revision_id=b.location_revision
        JOIN cards.service_revisions s ON s.revision_id=b.revision_id
        WHERE b.revision_id=x.rev AND b.binding_id=p_binding AND s.delivery_mode NOT IN ('telephone','online')
            AND NOT access.hidden((p_snapshot->>'catalogue_id')::uuid,'location',l.entity_id))));
    IF p_contact IS NOT NULL THEN
        PERFORM access.authorize(EXISTS(SELECT FROM jsonb_array_elements(
            catalogue.contacts(p_snapshot,x.id,x.rev,p_binding)) c WHERE c->>'component_id'=p_contact::text));
    END IF;
    RETURN cards.opening(x.rev,p_binding,(p_snapshot->>'instant')::timestamptz,p_category,p_contact,p_weekly);
END $$;

GRANT EXECUTE ON FUNCTION api.catalogues,api.catalogue_snapshot,api.catalogue_check,api.catalogue_header,
    api.catalogue_rows,api.catalogue_facets,api.catalogue_detail,api.catalogue_supplements,
    api.catalogue_export,api.catalogue_opening TO egi_map_reader,egi_app_editor;

-- Constrain a related identifier to its parent without overloading an
-- address or binding UUID reused by different feeds. UUID version 8.
CREATE FUNCTION hsds.related_id(owner_id uuid,local_id uuid) RETURNS uuid
LANGUAGE sql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp AS $$
    SELECT overlay(overlay(left(access.digest(jsonb_build_array(owner_id,local_id)),32)
        PLACING '8' FROM 13 FOR 1) PLACING '8' FROM 17 FOR 1)::uuid
$$;

-- Freeze the graph first, enforce current visibility, then distinguish
-- missing HSDS fields from a missing canonical record.
CREATE FUNCTION hsds.graph(ctx jsonb)
RETURNS TABLE(kind text,id uuid,rev uuid,parent uuid,child uuid,reason text)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH selected AS MATERIALIZED (
        SELECT p.id,p.rev,s.delivery_mode,s.operational_status FROM catalogue.pick(ctx,NULL,'{}',NULL,0) p
            JOIN cards.service_revisions s ON s.revision_id=p.rev
    ), usable AS (
        SELECT * FROM selected WHERE operational_status<>'unknown'
    ), independent AS (
        SELECT v.revision_id FROM catalogue.release_inputs i JOIN catalogue.adoption_members m USING(adoption_id)
            JOIN preparation.item_versions v ON v.item_version=m.item_version
            JOIN cards.entity_revisions e ON e.revision_id=v.revision_id WHERE i.release_id=(ctx->>'release_id')::uuid
            AND e.kind<>'service' AND ctx->>'territory_id' IS NULL
            AND (ctx->>'preparation_id' IS NULL OR i.preparation_id=(ctx->>'preparation_id')::uuid)
    ), associations AS (
        SELECT s.id,b.binding_id,b.location_revision FROM usable s
            JOIN cards.service_at_location b ON b.revision_id=s.rev
            WHERE s.delivery_mode NOT IN ('telephone','online')
    ), places AS (
        SELECT l.revision_id,l.location_type IN ('physical','postal','virtual') AS eligible
        FROM cards.location_revisions l JOIN cards.entity_revisions e ON e.revision_id=l.revision_id
        WHERE l.revision_id IN (SELECT location_revision FROM associations UNION SELECT revision_id FROM independent)
            AND NOT access.hidden((ctx->>'catalogue_id')::uuid,'location',e.entity_id)
    ), organizations AS (
        SELECT e.revision_id,access.has_text(e.description) AS eligible FROM cards.entity_revisions e
        WHERE e.kind='organization' AND e.revision_id IN (
            SELECT revision_id FROM independent UNION SELECT organization_revision FROM cards.organization_links
            WHERE revision_id IN (SELECT rev FROM usable UNION SELECT revision_id FROM places WHERE eligible))
    )
    SELECT 'service',s.id,s.rev,NULL::uuid,NULL::uuid,
        CASE WHEN s.operational_status='unknown' THEN 'missing_status' END FROM selected s
    UNION ALL SELECT 'organization',o.revision_id,o.revision_id,NULL,NULL,
        CASE WHEN NOT o.eligible THEN 'missing_description' END FROM organizations o
    UNION ALL SELECT 'location',p.revision_id,p.revision_id,NULL,NULL,
        CASE WHEN p.eligible IS NOT TRUE THEN 'missing_location_type' END FROM places p
    UNION ALL SELECT 'service_at_location',hsds.related_id(b.id,b.binding_id),b.binding_id,b.id,p.revision_id,
        CASE WHEN p.eligible IS NOT TRUE THEN 'excluded_location' END
        FROM associations b JOIN places p ON p.revision_id=b.location_revision
    UNION ALL SELECT 'address',hsds.related_id(a.revision_id,a.address_id),a.address_id,p.revision_id,NULL,
        CASE WHEN NOT (access.has_text(a.city) AND access.has_text(a.province) AND access.has_text(a.postal_code)
            AND access.has_text(a.country)) THEN 'incomplete_address' END FROM places p
        JOIN cards.addresses a USING(revision_id) WHERE p.eligible
        AND NOT access.hidden((ctx->>'catalogue_id')::uuid,'address',a.address_id)
    UNION ALL SELECT 'service_provider',hsds.related_id(s.id,o.revision_id),o.revision_id,s.id,o.revision_id,
        CASE WHEN NOT o.eligible THEN 'excluded_organization' END FROM usable s
        JOIN cards.organization_links l ON l.revision_id=s.rev AND l.role='provider'
        JOIN organizations o ON o.revision_id=l.organization_revision
$$;

CREATE FUNCTION hsds.project(ctx jsonb,k text,item uuid,rev uuid,parent uuid,child uuid) RETURNS jsonb
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE words jsonb; result jsonb;
BEGIN
    IF k IN ('service','organization','location') THEN
        words:=catalogue.wording(ctx,rev);
        result:=jsonb_build_object('id',item,'name',words#>>'{name,text}','description',words#>>'{description,text}');
    ELSE
        result:=jsonb_build_object('id',item);
    END IF;
    CASE k WHEN 'service' THEN
        result:=result||(SELECT jsonb_build_object('status',CASE WHEN s.operational_status='temporarily_closed'
            THEN 'temporarily closed' ELSE s.operational_status END,'url',s.website,
            'phones',coalesce((SELECT jsonb_agg(jsonb_build_object('id',hsds.related_id(item,
                (c->>'component_id')::uuid),'number',c->>'value') ORDER BY c->>'component_id')
                FROM jsonb_array_elements(catalogue.contacts(ctx,item,rev,NULL)) c
                WHERE c->>'channel'='phone'),'[]')) FROM cards.service_revisions s WHERE s.revision_id=rev);
    WHEN 'organization' THEN
        result:=result||jsonb_build_object('url',(SELECT website FROM cards.organization_revisions WHERE revision_id=rev));
    WHEN 'location' THEN
        result:=result||jsonb_build_object('location_type',(SELECT location_type FROM cards.location_revisions
            WHERE revision_id=rev));
    WHEN 'address' THEN
        result:=result||(SELECT jsonb_build_object('location_id',parent,'address_1',a.line1,'address_2',a.line2,
            'city',a.city,'state_province',a.province,'postal_code',a.postal_code,
            'country',a.country,'address_type',a.address_type) FROM cards.addresses a
            WHERE a.revision_id=parent AND a.address_id=rev);
    WHEN 'service_at_location' THEN
        result:=result||jsonb_build_object('service_id',parent,'location_id',child);
    WHEN 'service_provider' THEN
        result:=result||jsonb_build_object('service_id',parent,'organization_id',child);
    END CASE;
    RETURN jsonb_strip_nulls(result);
END $$;

CREATE FUNCTION api.hsds_rows(p_snapshot jsonb,p_kind text,p_limit int DEFAULT 100,p_offset int DEFAULT 0)
RETURNS SETOF jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    PERFORM access.authorize(p_snapshot->>'mode' IN ('public','history','preview'));
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0 AND p_kind IN ('service','location',
        'organization','address','service_at_location','service_provider','exclusion'),'invalid_projection');
    RETURN QUERY SELECT CASE WHEN p_kind='exclusion'
        THEN jsonb_build_object('kind',g.kind,'id',g.id,'reason',g.reason)
        ELSE hsds.project(p_snapshot,g.kind,g.id,g.rev,g.parent,g.child) END FROM hsds.graph(p_snapshot) g
        WHERE CASE WHEN p_kind='exclusion' THEN g.reason IS NOT NULL ELSE g.kind=p_kind AND g.reason IS NULL END
        ORDER BY g.kind,g.id LIMIT p_limit OFFSET p_offset;
END $$;
GRANT EXECUTE ON FUNCTION api.hsds_rows TO egi_map_reader,egi_app_editor;

CREATE FUNCTION api.catalogue_field_evidence(p_snapshot jsonb,p_listing uuid,p_version uuid,
    p_binding uuid DEFAULT NULL,p_reference text DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE cid uuid:=(p_snapshot->>'catalogue_id')::uuid; who uuid; x record; overrides jsonb:='{}';
    hit record; result jsonb:='[]'; private_view boolean:=p_snapshot->>'mode'='trial'; allow_quote boolean;
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    who:=catalogue.authorize(cid,'evidence',false);
    PERFORM access.check_input(p_listing IS NOT NULL AND p_version IS NOT NULL,'exact_view_required');
    SELECT * INTO x FROM catalogue.pick(p_snapshot,p_listing,'{}',1,0);
    PERFORM access.check_version(FOUND AND x.pin=p_version);
    IF p_binding IS NOT NULL THEN
        SELECT b.specific INTO overrides FROM cards.service_at_location b
            JOIN cards.entity_revisions e ON e.revision_id=b.location_revision
            JOIN cards.service_revisions s ON s.revision_id=b.revision_id
            WHERE b.revision_id=x.rev AND b.binding_id=p_binding AND s.delivery_mode NOT IN ('online','telephone')
                AND NOT access.hidden(cid,'location',e.entity_id);
        PERFORM access.authorize(FOUND);
    END IF;
    -- The public, historical and release-preview projections never expose
    -- raw assertions. Source and preparation rights are independent.
    allow_quote:=private_view AND NOT EXISTS(SELECT FROM access.contact_protections WHERE catalogue_id=cid)
        AND NOT EXISTS(SELECT FROM access.visibility_policies WHERE catalogue_id=cid AND hidden);
    FOR hit IN
        WITH RECURSIVE selected(field,decision_id,basis) AS (
            SELECT d.field,d.decision_id,d.basis FROM cards.value_decisions d
            WHERE d.revision_id=x.rev AND d.present AND d.field NOT IN ('contacts','places','linked_contacts')
                AND d.field NOT LIKE '%.contacts' AND d.field NOT LIKE '%.location_revision'
                AND ((d.binding_id IS NULL AND NOT overrides?split_part(d.field,'.',1))
                    OR d.binding_id=p_binding)
            UNION
            SELECT z.field,d.decision_id,d.basis FROM selected z JOIN cards.value_decisions d ON d.decision_id=z.basis
        )
        SELECT z.field,s.name,s.source_id,a.acquired_at,l.start_byte,l.end_byte,
            CASE WHEN s.homepage ~ '^https?://' THEN s.homepage END AS url,e.relationship,
            access.digest(jsonb_build_array(cid,x.id,x.pin,p_binding,z.field,e.assertion_id,e.relationship)) AS ref,
            CASE WHEN allow_quote THEN left(l.quote,4000) END AS quote
        FROM selected z JOIN cards.value_evidence e USING(decision_id)
        JOIN preparation.assertions f USING(assertion_id) JOIN preparation.locators l USING(locator_id)
        JOIN preparation.record_versions v ON v.record_version=l.record_version
        JOIN sources.acquisitions a ON a.acquisition_id=l.acquisition_id JOIN sources.registry s USING(source_id)
        WHERE sources.available(l.acquisition_id) AND preparation.live(v.preparation_id)
            AND access.allowed(who,'preparation',v.preparation_id,'read')
            AND access.allowed(who,'preparation',v.preparation_id,'evidence')
            AND access.allowed(who,'source',s.source_id,'evidence')
            AND EXISTS(SELECT FROM preparation.acquisition_links k
                WHERE k.preparation_id=v.preparation_id AND k.acquisition_id=l.acquisition_id)
        ORDER BY z.field,e.assertion_id,e.relationship LIMIT 301
    LOOP
        IF p_reference IS NOT NULL AND p_reference=hit.ref THEN
            RETURN jsonb_build_object('ref',hit.ref,'available',hit.quote IS NOT NULL,'quote',hit.quote);
        END IF;
        result:=result||jsonb_build_array((to_jsonb(hit)-'quote')||jsonb_build_object('available',hit.quote IS NOT NULL));
        IF jsonb_array_length(result)>300 OR octet_length(result::text)>131072 THEN
            RAISE EXCEPTION USING ERRCODE='54000',MESSAGE='evidence_limit';
        END IF;
    END LOOP;
    PERFORM access.authorize(p_reference IS NULL);
    RETURN result;
END $$;

CREATE FUNCTION api.catalogue_lineage(p_snapshot jsonb,p_listing uuid,p_version uuid) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE cid uuid:=(p_snapshot->>'catalogue_id')::uuid; who uuid; x record;
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    who:=catalogue.authorize(cid,'moderate',false);
    PERFORM access.check_input(p_listing IS NOT NULL AND p_snapshot->>'mode'<>'trial','listing_required');
    SELECT * INTO x FROM catalogue.pick(p_snapshot,p_listing,'{}',1,0);
    PERFORM access.check_version(FOUND AND x.pin=p_version);
    RETURN jsonb_build_object('id',x.id,'version',x.pin,'support',coalesce((
        SELECT jsonb_agg(to_jsonb(s) ORDER BY s.item_id) FROM catalogue.support s WHERE s.listing_version=x.pin
            AND preparation.live(s.preparation_id) AND access.allowed(who,'preparation',s.preparation_id,'read')),'[]'),
        'choices',coalesce((
            -- A carried value can refer to a field decision several
            -- listings back. Expose authorized item pins, never raw values,
            -- assertions, reasons or abandoned preparations here.
            WITH RECURSIVE chain(root,decision_id,basis) AS (
                SELECT d.decision_id,d.decision_id,d.basis FROM cards.value_decisions d
                    WHERE d.revision_id=x.rev
                UNION
                SELECT c.root,d.decision_id,d.basis FROM chain c JOIN cards.value_decisions d
                    ON d.decision_id=c.basis
            ), inputs AS (
                SELECT c.root,jsonb_agg(jsonb_build_object('relationship',e.relationship,
                    'item_version',e.item_version,'item_id',v.item_id,'preparation_id',v.preparation_id)
                    ORDER BY e.relationship,e.item_version) AS pins
                FROM chain c JOIN cards.value_evidence e USING(decision_id)
                JOIN preparation.item_versions v USING(item_version)
                WHERE preparation.live(v.preparation_id)
                    AND access.allowed(who,'preparation',v.preparation_id,'read')
                GROUP BY c.root
            )
            SELECT jsonb_agg(jsonb_build_object('field',d.field,'decision_id',d.decision_id,
                'mode',d.mode,'basis',d.basis,'present',d.present,'binding_id',d.binding_id,
                'inputs',coalesce(i.pins,'[]')) ORDER BY d.field)
            FROM cards.value_decisions d LEFT JOIN inputs i ON i.root=d.decision_id
                WHERE d.revision_id=x.rev),'[]'),
        'revision_id',x.rev,'autonomous',(SELECT anchor IS NULL FROM catalogue.listings WHERE listing_id=x.id));
END $$;

CREATE FUNCTION api.contributions(p_catalogue uuid,p_preparation uuid,p_release uuid,p_limit int DEFAULT 100,
    p_offset int DEFAULT 0) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'read',false);
BEGIN
    PERFORM catalogue.input_access(p_preparation,who,false);
    PERFORM access.authorize(EXISTS(SELECT FROM catalogue.releases WHERE catalogue_id=p_catalogue
        AND release_id=p_release));
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0,'invalid_page');
    RETURN QUERY SELECT jsonb_build_object('adoption_id',a.adoption_id,'version_id',a.version_id,'item_id',m.item_id,
        'item_version',m.item_version,'key',i.item_key,'kind',i.kind,'listing_id',selected.listing_id,
        'listing_version',selected.listing_version)
        FROM catalogue.release_inputs a0 JOIN catalogue.adoptions a USING(adoption_id)
        JOIN catalogue.adoption_members m USING(adoption_id) JOIN preparation.items i ON i.item_id=m.item_id
        LEFT JOIN LATERAL (SELECT e.listing_id,e.listing_version FROM catalogue.support s
            JOIN catalogue.release_entries e USING(listing_version) WHERE e.release_id=p_release
            AND s.item_version=m.item_version AND catalogue.visible(p_catalogue,e.listing_id)) selected ON true
        WHERE a0.release_id=p_release AND a0.preparation_id=p_preparation ORDER BY i.item_key COLLATE "C"
        LIMIT p_limit OFFSET p_offset;
END $$;

CREATE FUNCTION api.activity(p_since timestamptz,p_limit int DEFAULT 100,p_offset int DEFAULT 0)
RETURNS SETOF jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(false);
BEGIN
    PERFORM access.authorize(EXISTS(SELECT FROM access.accounts WHERE actor_id=who AND role='admin' AND state='active'));
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0 AND p_since IS NOT NULL,'invalid_page');
    RETURN QUERY WITH events AS (
        SELECT 'access' AS domain,event_id::text AS id,actor_id,action,created_at FROM access.events
        UNION ALL SELECT 'preparation',event_id::text,actor_id,action,created_at FROM preparation.history
        UNION ALL SELECT 'catalogue',event_id::text,actor_id,action,created_at FROM catalogue.events
        UNION ALL SELECT 'reports',decision_id::text,actor_id,action,created_at FROM catalogue.decisions
        UNION ALL SELECT 'registry',e.event_id::text,f.actor_id,e.action,e.created_at
            FROM sources.registry_events e JOIN sources.registry_fences f USING(nonce)
        UNION ALL SELECT 'ai',event_id::text,actor_id,action,created_at FROM ai.events
        UNION ALL SELECT 'position',review_id::text,actor_id,'review',created_at FROM geo.reviews
    )
    SELECT to_jsonb(e) FROM events e WHERE e.created_at>=p_since
        ORDER BY e.created_at DESC,e.domain,e.id LIMIT p_limit OFFSET p_offset;
END $$;

GRANT EXECUTE ON FUNCTION api.catalogue_field_evidence,api.catalogue_lineage,api.activity TO egi_app_editor;
GRANT EXECUTE ON FUNCTION api.contributions TO egi_importer,egi_app_editor;

COMMENT ON FUNCTION api.catalogues IS 'List visible catalogue choices and their exact territory options without inferring a default.';
COMMENT ON FUNCTION api.catalogue_snapshot IS 'Bind one read mode, catalogue, version, actor, policy, language and instant to this transaction.';
COMMENT ON FUNCTION api.catalogue_check IS 'Revalidate the cache identity in a fresh consistent transaction without authorizing the old token.';
COMMENT ON FUNCTION api.catalogue_rows IS 'Page distinct matching offers with thin markers or richer summaries.';
COMMENT ON FUNCTION api.catalogue_detail IS 'Resolve an authorized exact listing, identity alias or trial item with current redactions.';
COMMENT ON FUNCTION api.catalogue_header IS 'Count distinct services and matching places and compute a digest of listing and version pairs.';
COMMENT ON FUNCTION api.catalogue_facets IS 'Count distinct matching services for each effective fact, term, language and delivery mode.';
COMMENT ON FUNCTION api.catalogue_supplements IS 'Read fresh provider and visible linked contact data for a bounded set.';
COMMENT ON FUNCTION api.catalogue_export IS 'Resolve exact service and binding selections for a consumer-owned CSV serializer.';
COMMENT ON FUNCTION api.catalogue_opening IS 'Resolve approved weekly or exception-aware opening status at the snapshot instant.';
COMMENT ON FUNCTION api.hsds_rows IS 'Page one read-only release projection or inspect exclusions with no private values.';
COMMENT ON FUNCTION api.catalogue_field_evidence IS 'Discover authorized version-bound evidence and retrieve a bounded private fragment separately.';
COMMENT ON FUNCTION api.catalogue_lineage IS 'Inspect the current or historical authorized support and decision identities for one listing.';
COMMENT ON FUNCTION api.contributions IS 'Resolve exact adopted preparation members and visible assignments in a named release.';
COMMENT ON FUNCTION api.activity IS 'Page operator event identifiers across domains without revealing credentials or original documents.';

COMMENT ON FUNCTION catalogue."position" IS 'Resolve the approved current or frozen point for a visible address at an exact site.';
COMMENT ON FUNCTION catalogue.addresses IS 'Project permitted addresses and positions for one location binding.';
COMMENT ON FUNCTION catalogue.area_allowed IS 'Test territorial selection against the proper current or frozen service decision.';
COMMENT ON FUNCTION catalogue.assert_snapshot IS 'Reconstruct the expected read context and reject stale, forged or unauthorized tokens.';
COMMENT ON FUNCTION catalogue.attribution IS 'Identify source credit for the selected support without exposing private evidence.';
COMMENT ON FUNCTION catalogue.contacts IS 'Select allowed public contact entries, applying site overrides and current protection.';
COMMENT ON FUNCTION catalogue.details IS 'Build a permitted subset of delivery facts for the whole service or a specific site.';
COMMENT ON FUNCTION catalogue.filters IS 'Validate supported search criteria before evaluating the selection.';
COMMENT ON FUNCTION catalogue.label IS 'Resolve the display title under the selected release and language policy.';
COMMENT ON FUNCTION catalogue.matching IS 'Find bindings that satisfy all requested site filters together, retaining eligible remote services.';
COMMENT ON FUNCTION catalogue.organizations IS 'Project public information about the organizations linked to the requested revision.';
COMMENT ON FUNCTION catalogue.pick IS 'Select and order permitted listings from the chosen release, working set or private trial.';
COMMENT ON FUNCTION catalogue.places IS 'Assemble visible sites, scoped facts, overrides and references for a service.';
COMMENT ON FUNCTION catalogue.present IS 'Project a listing or trial item with the requested level of detail under current restrictions.';
COMMENT ON FUNCTION catalogue.same_site IS 'Check effective service and site facts together, honoring explicit clears.';
COMMENT ON FUNCTION catalogue.subject IS 'Resolve an exact scoped ID or a permitted historical alias under the requested snapshot.';
COMMENT ON FUNCTION catalogue.taxonomy IS 'Read assignments under the selected vocabulary versions and axes.';
COMMENT ON FUNCTION catalogue.trial_allowed IS 'Apply contact restrictions to the support of an unpublished preparation item.';
COMMENT ON FUNCTION catalogue.weekly IS 'Present weekly schedules without exposing protected contact details.';
COMMENT ON FUNCTION catalogue.wording IS 'Choose language-specific field values using the applicable translation pins and source fallback.';
COMMENT ON FUNCTION hsds.graph IS 'Build the authorized, reference-closed exchange graph and identify excluded records.';
COMMENT ON FUNCTION hsds.project IS 'Convert selected graph rows into the supported read-only HSDS representation.';
COMMENT ON FUNCTION hsds.related_id IS 'Derive a stable identifier for a relation in the exchange projection.';

COMMIT;
