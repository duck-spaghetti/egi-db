CREATE FUNCTION geo.search_key(value text) RETURNS text
LANGUAGE sql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp AS $$
 SELECT btrim(regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(
  lower(translate(value,'ÀÁÂÃÄÅàáâãäåÈÉÊËèéêëÌÍÎÏìíîïÒÓÔÕÖòóôõöÙÚÛÜùúûüÇç',
  'AAAAAAaaaaaaEEEEeeeeIIIIiiiiOOOOOoooooUUUUuuuuCc')),
  '^\s*v\.?le\.?(\s+|$)','viale '), '^\s*(p\.?zza|p\.?za)\.?(\s+|$)','piazza '),
  '^\s*l\.?go\.?(\s+|$)','largo '),'^\s*v\.(\s+|$)','via '),'[^[:alnum:]]+',' ','g'))
$$;
CREATE FUNCTION geo.civic_key(value text) RETURNS text
LANGUAGE sql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp AS $$
 SELECT CASE WHEN lower(btrim(value)) ~ '^[0-9]+(?: */? *[a-z])?$'
  THEN regexp_replace(lower(btrim(value)),'[ /]+','','g') ELSE lower(btrim(value)) END
$$;
CREATE FUNCTION geo.civic_label(number text, exponent text, specificity text, metric text, snc text)
RETURNS text LANGUAGE sql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp AS $$
 SELECT (CASE WHEN metric<>'' THEN 'metri '||metric ELSE number END)||
  CASE WHEN exponent<>'' THEN '/'||exponent ELSE '' END||
  CASE WHEN specificity<>'' THEN ' '||specificity ELSE '' END||
  CASE WHEN snc<>'' THEN ' SNC '||snc ELSE '' END
$$;

ALTER TABLE geo.streets ADD COLUMN search_name text GENERATED ALWAYS AS(geo.search_key(name)) STORED;
ALTER TABLE geo.streets ADD COLUMN search_body text GENERATED ALWAYS AS(
 regexp_replace(geo.search_key(name),'^[^ ]+ +','')) STORED;
ALTER TABLE geo.civic_numbers ADD COLUMN match_key text GENERATED ALWAYS AS(
 geo.civic_key(geo.civic_label(civic,exponent,specificity,metric,snc))) STORED;
ALTER TABLE geo.civic_numbers ADD COLUMN civic_number bigint GENERATED ALWAYS AS(
 CASE WHEN civic ~ '^[0-9]{1,5}$' AND exponent='' AND specificity='' AND metric='' AND snc='' THEN civic::bigint END) STORED;
CREATE INDEX catalog_street_name ON geo.streets(snapshot_id,search_name text_pattern_ops);
CREATE INDEX catalog_street_body ON geo.streets(snapshot_id,search_body text_pattern_ops);
-- Monthly bulk refreshes must expose ready-to-search indexes without a pending-list vacuum.
CREATE INDEX catalog_street_name_trgm ON geo.streets USING gin(search_name public.gin_trgm_ops) WITH (fastupdate=off);
CREATE INDEX catalog_street_body_trgm ON geo.streets USING gin(search_body public.gin_trgm_ops) WITH (fastupdate=off);
CREATE INDEX catalog_civic_match ON geo.civic_numbers(snapshot_id,street_id,match_key text_pattern_ops);
CREATE INDEX catalog_civic_anchor ON geo.civic_numbers(snapshot_id,street_id,(civic_number % 2),civic_number)
 WHERE point_m IS NOT NULL AND civic_number IS NOT NULL;
