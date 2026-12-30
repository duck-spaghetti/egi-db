CREATE FUNCTION preparation.resolve_path(doc jsonb,path jsonb) RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE step jsonb; result jsonb:=doc;
BEGIN
    PERFORM access.check_input(jsonb_typeof(path)='array','typed_path_required');
    FOR step IN SELECT * FROM jsonb_array_elements(path) LOOP
        IF jsonb_typeof(result)='array' AND jsonb_typeof(step)='number' AND step::text ~ '^[0-9]+$' THEN
            result:=result->(step::int);
        ELSIF jsonb_typeof(result)='object' AND jsonb_typeof(step)='string' THEN
            result:=result->(step#>>'{}');
        ELSE
            RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='wrong_path_type';
        END IF;
        PERFORM access.check_input(result IS NOT NULL,'missing_value');
    END LOOP;
    RETURN result;
END $$;

-- A locator is measured on exact bytes, before parsing or normalization.
-- For CSV the parser supplies the record, including quoted embedded lines.
CREATE FUNCTION preparation.csv_fields(line text,delimiter text) RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE i int:=1; value text:=''; result jsonb:='[]'; quoted boolean:=false; closed boolean:=false; ch text;
BEGIN
    PERFORM access.check_input(delimiter IN (',',';',E'\t','|'),'invalid_delimiter');
    line:=regexp_replace(line,E'(\r\n|\n|\r)$','');
    WHILE i<=length(line) LOOP
        ch:=substr(line,i,1);
        IF quoted THEN
            IF ch='"' AND substr(line,i+1,1)='"' THEN value:=value||'"'; i:=i+1;
            ELSIF ch='"' THEN quoted:=false; closed:=true;
            ELSE value:=value||ch; END IF;
        ELSIF ch=delimiter THEN
            result:=result||jsonb_build_array(value); value:=''; closed:=false;
        ELSIF ch='"' AND value='' AND NOT closed THEN quoted:=true;
        ELSIF closed OR ch IN (E'\n',E'\r','"') THEN
            RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_csv_row';
        ELSE value:=value||ch;
        END IF;
        i:=i+1;
    END LOOP;
    PERFORM access.check_input(NOT quoted,'unclosed_csv_field');
    RETURN result||jsonb_build_array(value);
END $$;

CREATE FUNCTION preparation.observe(pid uuid,who uuid,run uuid,source uuid,acquisition uuid,extraction uuid,
    ordinal_no integer,rec jsonb,raw bytea,encoding text,fmt text,parsed jsonb,delimiter text)
RETURNS jsonb LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE line_key uuid; record_pin uuid; locator uuid; subject uuid; assertion uuid; interpretation uuid;
    suggestion uuid; inputs jsonb:='{}'; fact record; first_byte int:=(rec->>'start')::int;
    last_byte int:=(rec->>'end')::int; excerpt text; path jsonb; literal jsonb;
BEGIN
    PERFORM access.check_input(access.shape(rec,ARRAY['key','start','end','quote','facts'],
        ARRAY['path','kind','normalized','interpretation','proposal'])
        AND jsonb_typeof(rec->'facts')='object' AND jsonb_typeof(rec->'quote')='string'
        AND access.has_text(rec->>'key') AND first_byte>=0 AND first_byte<last_byte
        AND last_byte<=length(raw) AND last_byte-first_byte<=262144,'invalid_record_bounds');
    excerpt:=convert_from(substring(raw FROM first_byte+1 FOR last_byte-first_byte),encoding::name);
    PERFORM access.check_input(excerpt=rec->>'quote','quote_mismatch');
    IF fmt='json' THEN
        PERFORM access.check_input(jsonb_typeof(rec->'path')='array'
            AND NOT EXISTS(SELECT FROM jsonb_array_elements(rec->'path') k
                WHERE jsonb_typeof(k) NOT IN ('string','number')),'json_path_required');
        path:=rec->'path';
        literal:=excerpt::jsonb;
        PERFORM access.check_input(preparation.resolve_path(parsed,path)=literal,'json_path_mismatch');
    ELSIF fmt='csv' THEN
        PERFORM access.check_input((first_byte=0 OR get_byte(raw,first_byte-1) IN (10,13))
            AND (last_byte=length(raw) OR get_byte(raw,last_byte-1) IN (10,13)
                OR get_byte(raw,last_byte) IN (10,13)),'csv_record_boundary');
        literal:=preparation.csv_fields(excerpt,delimiter);
    ELSE
        literal:=to_jsonb(excerpt);
    END IF;
    INSERT INTO preparation.records(preparation_id,source_id,record_key)
        VALUES(pid,source,rec->>'key') ON CONFLICT DO NOTHING;
    SELECT record_id INTO line_key FROM preparation.records WHERE preparation_id=pid AND source_id=source
        AND record_key=rec->>'key';
    INSERT INTO preparation.record_versions(preparation_id,record_id,run_id,literal,ordinal)
        VALUES(pid,line_key,run,literal,ordinal_no) RETURNING record_version INTO record_pin;
    INSERT INTO preparation.acquisition_records VALUES(pid,acquisition,extraction,record_pin);
    INSERT INTO preparation.locators(record_version,acquisition_id,start_byte,end_byte,path,quote)
        VALUES(record_pin,acquisition,first_byte,last_byte,path,excerpt) RETURNING locator_id INTO locator;
    FOR fact IN SELECT * FROM jsonb_each(rec->'facts') LOOP
        PERFORM access.check_input(CASE WHEN jsonb_typeof(fact.value)='string'
            THEN strpos(excerpt,fact.value#>>'{}')>0 OR (fmt='json' AND literal @> jsonb_build_object(fact.key,fact.value))
            ELSE (fmt='json' AND literal @> jsonb_build_object(fact.key,fact.value)) END,'assertion_outside_quote');
        INSERT INTO preparation.assertions(locator_id,field,literal,actor_id)
            VALUES(locator,fact.key,fact.value,who) RETURNING assertion_id INTO assertion;
        inputs:=inputs||jsonb_build_object(fact.key,assertion);
    END LOOP;
    INSERT INTO preparation.normalized_subjects(record_version,kind,normalized)
        VALUES(record_pin,coalesce(rec->>'kind','record'),coalesce(rec->'normalized','{}'))
        RETURNING subject_id INTO subject;
    IF rec?'interpretation' OR rec?'proposal' THEN
        INSERT INTO preparation.interpretations(run_id,subject_id,actor_id,body)
            VALUES(run,subject,who,coalesce(rec->'interpretation','{}')) RETURNING interpretation_id INTO interpretation;
        IF rec?'proposal' THEN
            INSERT INTO preparation.proposals(preparation_id,interpretation_id,actor_id,body)
                VALUES(pid,interpretation,who,rec->'proposal') RETURNING proposal_id INTO suggestion;
        END IF;
    END IF;
    RETURN jsonb_build_object('key',rec->>'key','record_version',record_pin,'assertions',inputs,
        'subject',subject,'interpretation',interpretation,'proposal',suggestion);
END $$;
