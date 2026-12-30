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
