-- Scoped field associations and separately requested fragments; no source mutation.
BEGIN;
CREATE FUNCTION editorial.map_original_supports(original jsonb,current_value jsonb,field text) RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE baseline jsonb; row_value jsonb; prior jsonb; variant jsonb; n bigint; result jsonb:='[]'; proof jsonb;
BEGIN
 baseline:=original->field;
 IF field='description' THEN
  IF baseline IS NOT DISTINCT FROM current_value THEN
   FOR proof IN SELECT value FROM jsonb_array_elements(coalesce(original->'description_evidence','[]')) LOOP
    result:=result||jsonb_build_array(jsonb_build_object('occurrence',NULL,'proof',proof,'kind','assertion'));
   END LOOP;
  END IF;
 ELSIF jsonb_typeof(current_value)='array' AND jsonb_typeof(baseline)='array' THEN
  FOR row_value,n IN SELECT value,ordinality-1 FROM jsonb_array_elements(current_value) WITH ORDINALITY LOOP
   -- Duplicate values do not establish which observation belongs to the displayed row.
   IF (SELECT count(*) FROM jsonb_array_elements(baseline) v WHERE v-'evidence'=row_value-'evidence')<>1
    OR (SELECT count(*) FROM jsonb_array_elements(current_value) v WHERE v-'evidence'=row_value-'evidence')<>1 THEN CONTINUE; END IF;
   SELECT v INTO prior FROM jsonb_array_elements(baseline) v WHERE v-'evidence'=row_value-'evidence';
   FOR proof IN SELECT value FROM jsonb_array_elements(coalesce(prior->'evidence','[]')) LOOP
    result:=result||jsonb_build_array(jsonb_build_object('occurrence',n,'proof',proof,'kind','assertion'));
   END LOOP;
  END LOOP;
 END IF;
 IF baseline IS NOT DISTINCT FROM current_value THEN
  FOR variant IN SELECT value FROM jsonb_array_elements(coalesce(original->'variants','[]')) LOOP
   IF variant->>'field' NOT IN ('/'||field,'/service/'||field) THEN CONTINUE; END IF;
   FOR proof IN SELECT value FROM jsonb_array_elements(coalesce(variant->'evidence','[]')) LOOP
    result:=result||jsonb_build_array(jsonb_build_object('occurrence',NULL,'proof',proof,'kind','alternative'));
   END LOOP;
  END LOOP;
 END IF;
 RETURN result;
END $$;
REVOKE ALL ON FUNCTION editorial.map_original_supports(jsonb,jsonb,text) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE FUNCTION editorial.catalogue_field_evidence(mode text,pid uuid,item uuid,viewed uuid,binding uuid,
 expected jsonb,language text DEFAULT 'it',reference text DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE detail jsonb; snapshot jsonb; sites jsonb; site jsonb; original jsonb; current_fields jsonb; specific jsonb:='{}';
 field text; field_key text; field_value jsonb; atom jsonb; atoms jsonb; proof jsonb; source_value jsonb; sources_value jsonb;
 link jsonb; assertion jsonb; occurrence integer; matches integer; source_key text; ref_id text; quote text; kind text;
 refs jsonb:='[]'; output jsonb; target jsonb; r record; revision uuid;
BEGIN
 IF viewed IS NULL OR (reference IS NOT NULL AND reference !~ '^[0-9a-f]{64}$') THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_field_evidence_request'; END IF;
 -- This is the existing RR snapshot/permission fence, including publication visibility.
 detail:=editorial.catalogue_detail(mode,pid,item,expected,language);
 revision:=coalesce((detail#>>'{item,item_version_id}')::uuid,(detail#>>'{item,service_revision_id}')::uuid);
 IF viewed IS DISTINCT FROM revision THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='catalogue_changed'; END IF;
 IF binding IS NOT NULL AND NOT EXISTS(SELECT FROM jsonb_array_elements(detail#>'{item,places}') p WHERE p->>'binding_id'=binding::text) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='evidence_binding_not_found'; END IF;
 IF mode='trial' THEN
  snapshot:=editorial.read_preparation_item(pid,item,viewed);
  original:=coalesce(snapshot#>'{original,r2_detail}','{}');
  current_fields:=original||coalesce(snapshot#>'{draft,edits}','{}');
  sites:=editorial.read_preparation_sites(pid,item,viewed);
  IF binding IS NOT NULL THEN
   SELECT v INTO site FROM jsonb_array_elements(sites->'sites') v WHERE v->>'binding_id'=binding::text;
   specific:=coalesce(site->'specific','{}');
  END IF;
  sources_value:=coalesce(original->'sources','[]');
  FOREACH field IN ARRAY ARRAY['description','contacts','schedules','prestations','conditions','costs'] LOOP
   -- An explicit site value, including [], never inherits a common citation.
   IF specific ? field THEN CONTINUE; END IF;
   field_key:='common/'||field;field_value:=current_fields->field;
   atoms:=editorial.map_original_supports(original,field_value,field);
   FOR link IN SELECT value FROM jsonb_array_elements(coalesce(snapshot#>'{draft,provenance_links}','[]')) LOOP
    assertion:=link->'assertion';
    IF link->'active' IS DISTINCT FROM 'true'::jsonb OR link->>'integrity' IS DISTINCT FROM 'verified'
      OR assertion->>'field' IS DISTINCT FROM field THEN CONTINUE; END IF;
    occurrence:=NULL;
    IF field='description' THEN
     IF assertion->'value' IS DISTINCT FROM field_value THEN CONTINUE; END IF;
    ELSE
     SELECT count(*),min(n-1) INTO matches,occurrence FROM jsonb_array_elements(coalesce(field_value,'[]')) WITH ORDINALITY t(v,n)
      WHERE v-'evidence'=(assertion#>'{component,row}')-'evidence';
     IF matches<>1 THEN CONTINUE; END IF;
    END IF;
    FOR proof IN SELECT value FROM jsonb_array_elements(coalesce(assertion->'supports','[]')) LOOP
     atoms:=atoms||jsonb_build_array(jsonb_build_object('occurrence',occurrence,'proof',proof,'kind','interpretation'));
    END LOOP;
   END LOOP;
   FOR atom IN SELECT value FROM jsonb_array_elements(atoms) LOOP
    proof:=atom->'proof';source_value:=NULL;
    -- Resolve only explicit retained identities, or an unambiguous original source name.
    IF proof->>'source_id' IS NOT NULL THEN
     -- Item-retained source identities are the authorization boundary. A globally
     -- unique key in another archive is not permission to read that archive.
     SELECT count(*),jsonb_agg(v)->0 INTO matches,source_value FROM jsonb_array_elements(sources_value) v
      WHERE coalesce(v->>'source_id',v->>'id')=proof->>'source_id';
     IF matches<>1 THEN CONTINUE; END IF;
    ELSE
     SELECT count(*),jsonb_agg(v)->0 INTO matches,source_value FROM jsonb_array_elements(sources_value) v
      WHERE v->>'name'=proof->>'source';
     IF matches<>1 THEN CONTINUE; END IF;
    END IF;
    IF source_value IS NULL THEN CONTINUE; END IF;
    source_key:=coalesce(source_value->>'final_url',source_value->>'url');
    IF source_key IS NULL OR source_key !~ '^https?://' OR length(source_key)>2000 THEN CONTINUE; END IF;
    quote:=coalesce(proof->>'quote',proof->>'text');
    IF length(quote)>4000 THEN quote:=NULL; END IF;
    kind:=atom->>'kind';
    ref_id:=preparation.digest(jsonb_build_array(viewed,binding,field_key,atom,source_key));
    refs:=refs||jsonb_build_array(jsonb_build_object('id',ref_id,'field_key',field_key,'field',field,
      'occurrence',atom->'occurrence','source_id',source_key,'source_name',left(coalesce(source_value->>'name',proof->>'source',source_key),300),
      'source_url',source_key,'date',left(coalesce(source_value->>'retrieved_at',source_value->>'published_at'),80),
      'locator',left(coalesce(proof->>'page',proof->>'locator'),300),'kind',kind,'relation',CASE WHEN kind='alternative' THEN 'context' ELSE 'supporting' END,
      'quote',quote,'availability',CASE WHEN nullif(btrim(quote),'') IS NULL THEN 'fragment_unavailable' ELSE 'available' END));
   END LOOP;
  END LOOP;
 ELSE
  IF binding IS NOT NULL THEN specific:=coalesce(detail#>ARRAY['published_site_specifics',binding::text],'{}'); END IF;
  -- Published associations may identify a source without authorizing its raw assertion text.
  FOR r IN SELECT d.value_decision_id,d.field_code,d.component_id,e.assertion_id,e.evidence_role,s.source_id,s.name,s.homepage,c.retrieved_at,classification.axis AS classification_axis
   FROM governance.value_decisions d JOIN governance.value_evidence e USING(value_decision_id)
   JOIN sources.assertions a USING(assertion_id) JOIN sources.normalized_subjects n USING(subject_id)
   JOIN sources.processing_runs p USING(run_id) JOIN sources.captures c ON c.capture_id=p.capture_id
   JOIN sources.datasets ds USING(dataset_id) JOIN sources.registry s USING(source_id)
   LEFT JOIN LATERAL (SELECT v->>'axis' AS axis FROM taxonomy.assignments assigned
    JOIN jsonb_array_elements(detail#>'{details,classifications}') v ON v->>'term_id'=assigned.term_id::text
    WHERE assigned.revision_id=viewed AND assigned.value_decision_id=d.value_decision_id LIMIT 1) classification ON true
   WHERE d.revision_id=viewed ORDER BY d.field_code,d.component_id,e.assertion_id,e.evidence_role LOOP
   field:=CASE r.field_code WHEN 'contact' THEN 'contacts' WHEN 'condition' THEN 'conditions' WHEN 'schedule' THEN 'schedules' WHEN 'hours' THEN 'schedules' WHEN 'hours_interval' THEN 'schedules'
    WHEN 'organization_role' THEN 'organizations' WHEN 'classification' THEN CASE r.classification_axis WHEN 'offer' THEN 'prestations' WHEN 'audience' THEN 'conditions' WHEN 'access' THEN 'conditions' WHEN 'need' THEN 'categories' END
    WHEN 'classifications' THEN CASE r.classification_axis WHEN 'offer' THEN 'prestations' WHEN 'audience' THEN 'conditions' WHEN 'access' THEN 'conditions' WHEN 'need' THEN 'categories' END
    WHEN 'cost' THEN 'costs' WHEN 'cost_state' THEN 'costs' WHEN 'cost_note' THEN 'costs' ELSE r.field_code END;
   IF specific ? field THEN CONTINUE; END IF;
   IF field IS NULL OR field NOT IN ('name','description','contacts','conditions','schedules','costs','organizations','prestations','categories') THEN CONTINUE; END IF;
   IF field='contacts' AND NOT EXISTS(SELECT FROM jsonb_array_elements(detail#>'{details,contacts}') c WHERE c->>'component_id'=r.component_id::text) THEN CONTINUE; END IF;
   IF field='organizations' AND NOT EXISTS(SELECT FROM data.service_organizations o JOIN governance.published_heads h ON h.entity_id=o.organization_id
     WHERE o.revision_id=viewed AND o.component_id=r.component_id) THEN CONTINUE; END IF;
   IF field='schedules' AND r.field_code IN ('hours','hours_interval') AND NOT EXISTS(
    SELECT FROM jsonb_array_elements(detail#>'{details,weekly_hours}') w WHERE w->>'schedule_id'=CASE WHEN r.field_code='hours' THEN r.component_id::text
     ELSE (SELECT i.schedule_id::text FROM data.schedule_intervals i WHERE i.revision_id=viewed AND i.component_id=r.component_id) END) THEN CONTINUE; END IF;
   ref_id:=preparation.digest(jsonb_build_array(viewed,binding,r.value_decision_id,r.field_code,r.component_id,r.assertion_id,r.evidence_role));
   refs:=refs||jsonb_build_array(jsonb_build_object('id',ref_id,'field_key','common/'||field,'field',field,
    'component_id',r.component_id,'source_id',r.source_id,'source_name',left(r.name,300),
    'source_url',CASE WHEN r.homepage~'^https?://' THEN left(r.homepage,2000) END,'date',r.retrieved_at,
    'kind','assertion','relation',r.evidence_role,'quote',NULL,'availability','fragment_unavailable'));
  END LOOP;
  -- Only explicitly disclosed excerpts are suitable for the published fragment view.
  FOR r IN SELECT f.fact_id,f.kind,f.relation,c.citation_id,c.source_id,c.attribution,c.excerpt,c.created_at,c.locator_id,c.start_char,c.end_char,s.homepage
   FROM data.offering_facts f JOIN editorial.offering_citations c USING(citation_id)
   JOIN sources.registry s ON s.source_id=c.source_id WHERE f.revision_id=viewed ORDER BY f.fact_id LOOP
   field:=CASE r.kind WHEN 'interval' THEN 'schedules' WHEN 'organization_mention' THEN 'organizations' ELSE 'prestations' END;
   IF specific ? field THEN CONTINUE; END IF;
   ref_id:=preparation.digest(jsonb_build_array(viewed,binding,r.fact_id,r.citation_id));
   refs:=refs||jsonb_build_array(jsonb_build_object('id',ref_id,'field_key','common/'||field,'field',field,
    'source_id',r.source_id,'source_name',left(r.attribution,300),'source_url',CASE WHEN r.homepage~'^https?://' THEN left(r.homepage,2000) END,
    'date',r.created_at,'locator',jsonb_build_object('id',r.locator_id,'start',r.start_char,'end',r.end_char),
    'kind','interpretation','relation',r.relation,'quote',r.excerpt,'availability',CASE WHEN r.excerpt IS NULL THEN 'fragment_unavailable' ELSE 'available' END));
  END LOOP;
 END IF;
 IF jsonb_array_length(refs)>300 OR pg_column_size(refs)>524288 THEN
  RAISE EXCEPTION USING ERRCODE='54000',MESSAGE='field_evidence_budget_exceeded'; END IF;
 output:=jsonb_build_object('schema_version',1,'context_key',detail->'context_key','item_id',item,'item_version_id',viewed,'binding_id',binding);
 IF reference IS NOT NULL THEN
  SELECT v INTO target FROM jsonb_array_elements(refs) v WHERE v->>'id'=reference;
  IF target IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='field_evidence_not_found'; END IF;
  RETURN output||jsonb_build_object('reference',target);
 END IF;
 SELECT coalesce(jsonb_agg(DISTINCT v-'quote' ORDER BY v-'quote'),'[]') INTO refs FROM jsonb_array_elements(refs) v;
 IF pg_column_size(refs)>131072 THEN RAISE EXCEPTION USING ERRCODE='54000',MESSAGE='field_evidence_budget_exceeded'; END IF;
 RETURN output||jsonb_build_object('references',refs);
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_field_evidence(text,uuid,uuid,uuid,uuid,jsonb,text,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.catalogue_field_evidence(text,uuid,uuid,uuid,uuid,jsonb,text,text) TO egi_writer;
COMMIT;
