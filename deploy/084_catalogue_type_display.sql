-- EGI-224: Derive type presentation from prepared display names, not another formatter.
BEGIN;
ALTER FUNCTION address_catalog.suggest(text,text,uuid,boolean,text) RENAME TO suggest_source;
CREATE FUNCTION address_catalog.suggest(query text, street text DEFAULT NULL, snapshot uuid DEFAULT NULL,
 allow_approximate_coordinates boolean DEFAULT false, input_revision text DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb; item jsonb; display text; items jsonb:='[]';
BEGIN
 result:=address_catalog.suggest_source(query,street,snapshot,allow_approximate_coordinates,input_revision);
 FOR item IN SELECT value FROM jsonb_array_elements(result->'suggestions') LOOP
  IF item->>'kind'='street_type' THEN
   SELECT split_part(display_name,' ',1) INTO display FROM address_catalog.streets
   WHERE snapshot_id=(result->>'snapshot_id')::uuid AND display_name IS NOT NULL
    AND search_name LIKE lower(item->>'label')||' %'
   ORDER BY (display_name IS DISTINCT FROM name) DESC,street_id LIMIT 1;
   item:=item||jsonb_build_object('display_label',coalesce(display,item->>'label'));
  END IF;
  items:=items||jsonb_build_array(item);
 END LOOP;
 RETURN jsonb_set(result,'{suggestions}',items);
END $$;
REVOKE ALL ON FUNCTION address_catalog.suggest_source(text,text,uuid,boolean,text)
 FROM PUBLIC,egi_catalog_reader,egi_catalog_writer;
REVOKE ALL ON FUNCTION address_catalog.suggest(text,text,uuid,boolean,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION address_catalog.suggest(text,text,uuid,boolean,text) TO egi_catalog_reader;
COMMIT;
