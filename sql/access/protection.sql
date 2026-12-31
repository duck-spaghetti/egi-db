-- Keep the established Italian normalization across telephone channels.
CREATE FUNCTION access.protection_phone_whitespace(value text) RETURNS text
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT btrim(regexp_replace(translate(COALESCE(value,''),U&'\0009\000A\000B\000C\000D\001C\001D\001E\001F\0020\0085\00A0\1680\2000\2001\2002\2003\2004\2005\2006\2007\2008\2009\200A\2028\2029\202F\205F\3000',repeat(' ',29)),' +',' ','g'))
$$;
CREATE FUNCTION access.protection_phone_text(value text) RETURNS text
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT regexp_replace(access.protection_phone_whitespace(value),'^(telefono|tel|whatsapp)[.]?[[:space:]]*:?[[:space:]]*','','i')
$$;
CREATE FUNCTION access.protection_phone_key(value text) RETURNS text
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE printed text:=access.protection_phone_text(value); digits text;
BEGIN
 IF printed LIKE '+39%' THEN printed:=btrim(substr(printed,4));
 ELSIF printed LIKE '0039%' THEN printed:=btrim(substr(printed,5)); END IF;
 IF printed ~ '^0[0-9]{1,3}/[0-9 .()-]+$' THEN printed:=replace(printed,'/',' '); END IF;
 IF printed !~ '^[+]?[0-9][0-9 .()-]*$' THEN RETURN NULL; END IF;
 digits:=regexp_replace(printed,'[^0-9]','','g');
 IF printed LIKE '+%' THEN RETURN NULL; END IF;
 IF length(digits)=12 AND digits LIKE '393%' THEN digits:=substr(digits,3); END IF;
 IF digits ~ '^(0[0-9]{5,10}|3[0-9]{8,9}|80[0-9]{4,7}|1[0-9]{2,5})$' THEN RETURN digits; END IF;
 RETURN NULL;
END $$;
CREATE FUNCTION access.protection_phone_keys(value text) RETURNS text[]
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE printed text:=access.protection_phone_text(value); single text; part text;
 pieces text[]; result text[]:=ARRAY[]::text[]; shorthand text[]; second_number text;
BEGIN
 single:=access.protection_phone_key(printed);
 IF single IS NOT NULL THEN RETURN ARRAY[single]; END IF;
 pieces:=regexp_split_to_array(printed,'[[:space:]]*/[[:space:]]*');
 IF cardinality(pieces)>1 THEN
  FOREACH part IN ARRAY pieces LOOP
   single:=access.protection_phone_key(part);
   IF single IS NULL THEN result:=ARRAY[]::text[]; EXIT; END IF;
   result:=array_append(result,single);
  END LOOP;
  IF cardinality(result)=cardinality(pieces) THEN
   RETURN ARRAY(SELECT DISTINCT key FROM unnest(result) AS a(key) ORDER BY key);
  END IF;
 END IF;
 shorthand:=regexp_match(printed,'^(.+)[[:space:]]*/[[:space:]]*([0-9]{1,3})$');
 IF shorthand IS NOT NULL THEN
  single:=access.protection_phone_key(btrim(shorthand[1]));
  IF single IS NOT NULL AND length(shorthand[2])<length(single) THEN
   second_number:=left(single,length(single)-length(shorthand[2]))||shorthand[2];
   IF access.protection_phone_key(second_number)=second_number THEN
    RETURN ARRAY(SELECT DISTINCT key FROM unnest(ARRAY[single,second_number]) AS a(key) ORDER BY key);
   END IF;
  END IF;
 END IF;
 RETURN ARRAY[]::text[];
END $$;
CREATE FUNCTION access.protection_phone_labelled(value text,label text) RETURNS boolean
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT access.protection_phone_whitespace(label) ~* '(^|[^[:alnum:]_])(telefono|tel[.]?|whatsapp)([^[:alnum:]_]|$)'
  OR access.protection_phone_whitespace(value) ~* '^[[:space:]]*(telefono|tel|whatsapp)([.]|[[:space:]:]|$)'
$$;
CREATE FUNCTION access.protection_contact_keys(channel text,value text,label text) RETURNS text[]
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT CASE WHEN channel='other' AND NOT access.protection_phone_labelled(value,label)
  AND access.protection_phone_text(value) ~ '^(0?[1-9]|[12][0-9]|3[01])[[:space:]]*[/.-][[:space:]]*(0?[1-9]|1[0-2])[[:space:]]*[/.-][[:space:]]*[0-9]{4}$'
 THEN ARRAY[]::text[] ELSE access.protection_phone_keys(value) END
$$;
CREATE FUNCTION access.protection_phone_uncertain(channel text,value text,label text DEFAULT NULL)
RETURNS boolean LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT CASE WHEN channel NOT IN ('phone','whatsapp','other') THEN false
  WHEN cardinality(access.protection_contact_keys(channel,value,label))>0 THEN false
  WHEN channel IN ('phone','whatsapp') THEN true
  ELSE access.protection_phone_labelled(value,label)
    OR (access.protection_phone_text(value) !~ '^(0?[1-9]|[12][0-9]|3[01])[[:space:]]*[/.-][[:space:]]*(0?[1-9]|1[0-2])[[:space:]]*[/.-][[:space:]]*[0-9]{4}$'
        AND access.protection_phone_text(value) ~ '^([+]39|0039)?[[:space:]]*(0|3|80|1)[0-9 ()/.-]{5,}')
 END
$$;

CREATE FUNCTION access.contact_allowed(catalogue uuid, subject uuid, channel text, val text, label text)
RETURNS boolean LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT NOT EXISTS (
        SELECT FROM access.contact_protection_scopes s
        JOIN access.contact_protections p USING(protection_id)
        LEFT JOIN access.contact_protection_resolutions r USING(scope_id)
        WHERE s.subject_id=subject AND p.catalogue_id=catalogue AND r.scope_id IS NULL
          AND (p.phone_key=ANY(access.protection_contact_keys(channel,val,label))
               OR (p.phone_key IS NULL AND channel IN ('phone','whatsapp','other','fax','sms'))
               OR access.protection_phone_uncertain(channel,val,label)))
$$;
