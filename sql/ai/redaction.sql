-- Only the verified excerpt may leave the service, never arbitrary client
-- text, a storage locator or raw metadata. Masking preserves character offsets.
CREATE FUNCTION ai.mask(excerpt text) RETURNS TABLE(redacted text,spans int4range[])
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE chunk text; pos int; start_at int; pattern text;
BEGIN
    redacted:=excerpt;
    spans:='{}';
    FOREACH pattern IN ARRAY ARRAY[
        '[[:alnum:]._%+-]+@[[:alnum:].-]+[.][[:alpha:]]+',
        '[+]?[[:digit:]]([[:digit:][:space:]()./‐‑–—+-]| | ){3,}[[:digit:]]'
    ] LOOP
        start_at:=1;
        LOOP
            chunk:=substring(redacted FROM '('||pattern||')');
            EXIT WHEN chunk IS NULL;
            pos:=strpos(redacted,chunk);
            spans:=array_append(spans,int4range(pos-1,pos-1+length(chunk)));
            redacted:=overlay(redacted placing repeat('█',length(chunk)) FROM pos FOR length(chunk));
        END LOOP;
    END LOOP;
    -- Include private non-phone contacts and previously protected originals.
    FOR chunk IN SELECT DISTINCT value FROM cards.contact_entries c
        WHERE NOT c.is_public OR EXISTS(SELECT FROM access.contact_protections p
            WHERE p.origin_revision=c.revision_id)
        ORDER BY value
    LOOP
        IF chunk='' OR strpos(chunk,'█')>0 THEN CONTINUE; END IF;
        start_at:=1;
        LOOP
            pos:=strpos(lower(substr(redacted,start_at)),lower(chunk));
            EXIT WHEN pos=0;
            pos:=start_at+pos-1;
            spans:=array_append(spans,int4range(pos-1,pos-1+length(chunk)));
            redacted:=overlay(redacted placing repeat('█',length(chunk)) FROM pos FOR length(chunk));
            start_at:=pos+length(chunk);
        END LOOP;
    END LOOP;
    RETURN NEXT;
END $$;

CREATE FUNCTION ai.input(pid uuid,requester uuid,assertion uuid,config uuid)
RETURNS TABLE(redacted text,spans int4range[],fingerprint text)
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE observation uuid; source uuid; excerpt text; recipe uuid; rights integer;
BEGIN
    IF NOT preparation.live(pid) THEN RETURN; END IF;
    PERFORM FROM ai.settings WHERE configuration_id=config AND enabled FOR SHARE;
    IF NOT FOUND THEN RETURN; END IF;
    SELECT l.acquisition_id,l.quote,r.recipe_version INTO observation,excerpt,recipe
        FROM preparation.assertions a JOIN preparation.locators l USING(locator_id)
        JOIN preparation.record_versions v USING(record_version)
        JOIN preparation.processing_runs r ON r.run_id=v.run_id
        WHERE a.assertion_id=assertion AND r.preparation_id=pid;
    IF NOT FOUND OR length(excerpt) NOT BETWEEN 1 AND 50000 THEN RETURN; END IF;
    SELECT s.source_id INTO source FROM sources.acquisitions s JOIN preparation.acquisition_links l USING(acquisition_id)
        JOIN access.source_admissions d USING(source_id)
        WHERE s.acquisition_id=observation AND l.preparation_id=pid AND d.approved
        AND s.provenance @> '{"public":true,"ai_allowed":true}' FOR SHARE OF s;
    IF NOT FOUND OR NOT sources.available(observation) THEN RETURN; END IF;
    PERFORM FROM preparation.preparations p JOIN access.actors a ON a.actor_id=p.created_by
        WHERE p.preparation_id=pid AND a.enabled FOR SHARE OF a;
    IF NOT FOUND THEN RETURN; END IF;
    SELECT count(*) INTO rights FROM (
        SELECT FROM access.grants g JOIN access.actors a USING(actor_id)
        WHERE g.actor_id=requester AND a.enabled AND (
          (g.kind='preparation' AND g.resource_id=pid AND g.capability IN ('read','edit','evidence','run'))
          OR (g.kind='source' AND g.resource_id=source AND g.capability='evidence'))
        FOR SHARE OF g,a
    ) held;
    IF rights<>5 THEN RETURN; END IF;
    SELECT m.redacted,m.spans INTO redacted,spans FROM ai.mask(excerpt) m;
    IF NOT access.has_text(regexp_replace(redacted,'[█[:space:]]','','g')) THEN RETURN; END IF;
    fingerprint:=access.digest(jsonb_build_array(pid,assertion,observation,config,recipe,redacted,spans));
    RETURN NEXT;
END $$;

CREATE FUNCTION ai.eligible(job ai.jobs) RETURNS boolean
LANGUAGE sql SET search_path=pg_catalog,pg_temp AS $$
    SELECT job.cancelled_at IS NULL AND EXISTS(
        SELECT FROM ai.input(job.preparation_id,job.actor_id,job.assertion_id,job.configuration_id) x
        WHERE x.fingerprint=job.input_digest)
$$;
