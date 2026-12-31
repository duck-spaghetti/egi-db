CREATE FUNCTION api.ai_read(p_preparation uuid,p_job uuid DEFAULT NULL,p_limit integer DEFAULT 100)
RETURNS SETOF jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'read',false); item ai.jobs; candidates jsonb;
BEGIN
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500,'invalid_page');
    FOR item IN SELECT * FROM ai.jobs WHERE preparation_id=p_preparation
        AND (p_job IS NULL OR job_id=p_job) ORDER BY created_at DESC,job_id LIMIT p_limit
    LOOP
        candidates:='[]';
        IF item.status='succeeded' AND access.allowed(who,'preparation',p_preparation,'evidence')
            AND EXISTS(SELECT FROM preparation.assertions a JOIN preparation.locators l USING(locator_id)
                JOIN sources.acquisitions x USING(acquisition_id) WHERE a.assertion_id=item.assertion_id
                AND access.allowed(who,'source',x.source_id,'evidence')) AND ai.eligible(item) THEN
            SELECT coalesce(jsonb_agg(jsonb_build_object('proposal_id',proposal_id,'body',body,
                'selected_version',selected_version) ORDER BY proposal_id),'[]') INTO candidates
                FROM preparation.proposals WHERE job_id=item.job_id;
        END IF;
        RETURN NEXT jsonb_build_object('job_id',item.job_id,'status',item.status,'created_at',item.created_at,
            'configuration_id',item.configuration_id,'failure',item.failure,'proposals',candidates,
            'settled',(SELECT amount FROM ai.charges WHERE job_id=item.job_id));
    END LOOP;
END $$;

CREATE FUNCTION api.ai_select(p_preparation uuid,p_request uuid,p_proposal uuid,p_key text,
    p_expected uuid,p_language text,p_reason text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); job ai.jobs; suggestion preparation.proposals;
    payload jsonb:=jsonb_build_array(p_proposal,p_key,p_expected,p_language,p_reason);
    result jsonb; doc jsonb; row record; protected text[]:='{}'; decisions jsonb:='{}'; head uuid; rev uuid;
BEGIN
    SELECT * INTO suggestion FROM preparation.proposals WHERE proposal_id=p_proposal
        AND preparation_id=p_preparation AND job_id IS NOT NULL FOR UPDATE;
    PERFORM access.authorize(FOUND);
    SELECT * INTO STRICT job FROM ai.jobs WHERE job_id=suggestion.job_id AND preparation_id=p_preparation;
    PERFORM preparation.assertion_source(p_preparation,job.assertion_id,true);
    PERFORM access.authorize(job.status='succeeded' AND ai.eligible(job));
    result:=preparation.replayed(p_preparation,who,p_request,'ai_select',payload);
    IF result IS NOT NULL THEN RETURN result; END IF;
    PERFORM access.check_version(suggestion.selected_version IS NULL);
    SELECT i.head,v.revision_id INTO head,rev FROM preparation.items i
        JOIN preparation.item_versions v ON i.head=v.item_version
        WHERE i.preparation_id=p_preparation AND i.item_key=p_key;
    PERFORM access.check_version(head IS NOT DISTINCT FROM p_expected);
    doc:=coalesce(preparation.body(p_expected),jsonb_build_object('original_language',p_language));
    FOR row IN SELECT * FROM jsonb_each(suggestion.body-'quote'-'start') LOOP
        IF (doc?row.key OR EXISTS(SELECT FROM cards.value_decisions
                WHERE revision_id=rev AND field=row.key AND mode IN ('cleared','omitted')))
            AND doc->row.key IS DISTINCT FROM row.value THEN
            protected:=array_append(protected,row.key);
        ELSIF NOT doc?row.key THEN
            doc:=doc||jsonb_build_object(row.key,row.value);
            decisions:=decisions||jsonb_build_object(row.key,jsonb_build_object('mode','observed',
                'assertions',jsonb_build_array(job.assertion_id)));
        END IF;
    END LOOP;
    result:=preparation.write_item(p_preparation,who,jsonb_build_object('proposal',p_proposal,
        'key',p_key,'kind','service','expected',p_expected,'state','held','decisions',decisions,'body',doc),
        p_reason,'ai')||jsonb_build_object('conflicts',protected);
    PERFORM preparation.note(p_preparation,who,'ai_select',p_reason,result);
    RETURN preparation.remember(p_preparation,who,p_request,'ai_select',payload,result);
END $$;
