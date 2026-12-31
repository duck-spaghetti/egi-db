CREATE FUNCTION catalogue.contact_visible(cid uuid,lid uuid,channel text,val text,label text)
RETURNS boolean LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT CASE WHEN NOT EXISTS(SELECT FROM access.contact_protections WHERE catalogue_id=cid)
        THEN true ELSE NOT EXISTS(SELECT FROM catalogue.identity_group(cid,lid) x
            WHERE NOT access.contact_allowed(cid,x.subject_id,channel,val,label)) END
$$;

CREATE FUNCTION api.visibility_set(p_catalogue uuid,p_kind text,p_target uuid,p_hidden boolean,
    p_expected bigint,p_reason text) RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'manage'); id bigint;
BEGIN
    PERFORM access.check_version((SELECT policy_version=p_expected FROM catalogue.catalogues
        WHERE catalogue_id=p_catalogue));
    IF p_kind='listing' THEN
        PERFORM access.authorize(EXISTS(SELECT FROM catalogue.listings WHERE catalogue_id=p_catalogue
            AND listing_id=p_target));
    ELSE
        PERFORM access.check_input(p_kind IN ('location','address','point'),'invalid_protection');
        PERFORM access.authorize(EXISTS(
            WITH permitted AS (
                SELECT revision_id FROM catalogue.shared_entities WHERE catalogue_id=p_catalogue
                UNION SELECT d.revision_id FROM catalogue.release_dependencies d
                    JOIN catalogue.releases r USING(release_id) WHERE r.catalogue_id=p_catalogue
            )
            SELECT FROM permitted p JOIN cards.entity_revisions e USING(revision_id)
            LEFT JOIN cards.addresses a USING(revision_id)
            WHERE e.kind='location' AND CASE WHEN p_kind='location' THEN e.entity_id=p_target
                ELSE a.address_id=p_target END));
    END IF;
    INSERT INTO access.visibility_policies(catalogue_id,kind,target_id,hidden,actor_id,reason)
        VALUES(p_catalogue,p_kind,p_target,p_hidden,who,p_reason) RETURNING policy_id INTO id;
    PERFORM catalogue.log(p_catalogue,who,'visibility',p_reason,jsonb_build_object('policy_id',id),false);
    PERFORM catalogue.invalidate(p_catalogue,true);
    RETURN p_expected+1;
END $$;

CREATE FUNCTION api.contact_protect(p_catalogue uuid,p_listing uuid,p_version uuid,p_component uuid,
    p_expected bigint,p_reason text) RETURNS uuid[]
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'manage'); keys text[]; value_key text; id uuid;
    ids uuid[]:='{}'; rev uuid;
BEGIN
    PERFORM access.check_version((SELECT policy_version=p_expected FROM catalogue.catalogues
        WHERE catalogue_id=p_catalogue));
    -- Component keys are local to a revision. Cover every match in
    -- the exact dependency set, including explicitly linked contacts.
    FOR rev,keys IN
        SELECT c.revision_id,access.protection_contact_keys(c.channel,c.value,c.label)
        FROM catalogue.listings l JOIN catalogue.listing_versions v USING(listing_id)
        CROSS JOIN LATERAL cards.closure(v.revision_id) d JOIN cards.contact_entries c ON c.revision_id=d.revision_id
        WHERE l.catalogue_id=p_catalogue AND l.listing_id=p_listing AND v.listing_version=p_version
            AND c.component_id=p_component AND c.channel IN ('phone','whatsapp','other','fax','sms')
        ORDER BY c.revision_id
    LOOP
        IF coalesce(cardinality(keys),0)=0 THEN keys:=ARRAY[NULL::text]; END IF;
        FOREACH value_key IN ARRAY keys LOOP
            INSERT INTO access.contact_protections(catalogue_id,origin_id,origin_revision,phone_key,actor_id)
                VALUES(p_catalogue,p_listing,rev,value_key,who) RETURNING protection_id INTO id;
            INSERT INTO access.contact_protection_scopes(protection_id,subject_id) VALUES(id,p_listing);
            ids:=array_append(ids,id);
        END LOOP;
    END LOOP;
    PERFORM access.authorize(cardinality(ids)>0);
    PERFORM catalogue.log(p_catalogue,who,'contact_hold',p_reason,
        jsonb_build_object('protection_ids',ids,'listing_id',p_listing,'component_id',p_component),false);
    PERFORM catalogue.invalidate(p_catalogue,true);
    RETURN ids;
END $$;

CREATE FUNCTION api.contact_resolve(p_catalogue uuid,p_protection uuid,p_expected bigint,p_reason text)
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'manage');
BEGIN
    PERFORM access.check_version((SELECT policy_version=p_expected FROM catalogue.catalogues
        WHERE catalogue_id=p_catalogue));
    INSERT INTO access.contact_protection_resolutions(scope_id,actor_id,reason)
        SELECT s.scope_id,who,p_reason FROM access.contact_protection_scopes s
            JOIN access.contact_protections p USING(protection_id)
        WHERE p.catalogue_id=p_catalogue AND p.protection_id=p_protection
        ON CONFLICT DO NOTHING;
    PERFORM access.check_version(FOUND);
    PERFORM catalogue.log(p_catalogue,who,'resolve_hold',p_reason,jsonb_build_object('protection_id',p_protection),false);
    PERFORM catalogue.invalidate(p_catalogue,true);
    RETURN p_expected+1;
END $$;
