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
