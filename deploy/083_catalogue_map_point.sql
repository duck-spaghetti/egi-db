-- EGI-225: Map projection preserves the original address point and coordinate evidence.
BEGIN;
CREATE FUNCTION address_catalog.map_address(street text, civic text DEFAULT NULL, snapshot uuid DEFAULT NULL,
 allow_approximate_coordinates boolean DEFAULT false) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb; source jsonb; projected public.geometry; map_point jsonb;
BEGIN
 result:=address_catalog.address(street,civic,snapshot,allow_approximate_coordinates);
 source:=result->'point';
 IF source IS NOT NULL AND source<>'null'::jsonb THEN
  projected:=public.ST_Transform(public.ST_SetSRID(public.ST_MakePoint(
   (source->>'longitude')::double precision,(source->>'latitude')::double precision),6706),4326);
  map_point:=jsonb_build_object('longitude',public.ST_X(projected),'latitude',public.ST_Y(projected),
   'crs','EPSG:4326','source_crs','EPSG:6706');
 END IF;
 RETURN result||jsonb_build_object('map_point',map_point);
END $$;
REVOKE ALL ON FUNCTION address_catalog.map_address(text,text,uuid,boolean) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION address_catalog.map_address(text,text,uuid,boolean) TO egi_catalog_reader;
COMMIT;
