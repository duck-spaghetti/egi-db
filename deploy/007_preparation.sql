-- Deploy egi_catalogue:007_preparation
-- requires: 006_cards
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
CREATE SCHEMA preparation AUTHORIZATION egi_core_owner;
SET LOCAL ROLE egi_core_owner;

COMMENT ON SCHEMA preparation IS 'Private workspaces, exact evidence, versioned selections, recovery and importer confirmation.';

CREATE TABLE preparation.preparations (
    preparation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    title text NOT NULL CHECK(access.has_text(title) AND length(title)<=200),
    created_by uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    request_key uuid NOT NULL,
    revision bigint NOT NULL DEFAULT 0 CHECK(revision>=0),
    latest_version uuid,
    intake_for uuid UNIQUE,
    expires_at timestamptz,
    trashed_at timestamptz,
    purged_at timestamptz,
    UNIQUE (created_by,request_key),
    CHECK (intake_for IS NULL OR (title='Segnalazioni' AND expires_at IS NULL
        AND trashed_at IS NULL AND purged_at IS NULL))
);
CREATE TABLE preparation.requests (
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    actor_id uuid NOT NULL REFERENCES access.actors,
    request_key uuid NOT NULL,
    operation text NOT NULL,
    digest text NOT NULL,
    receipt jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    PRIMARY KEY (preparation_id,actor_id,request_key)
);
CREATE TABLE preparation.history (
    event_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    revision bigint NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    action text NOT NULL,
    reason text NOT NULL CHECK(access.has_text(reason)),
    details jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (preparation_id,revision)
);
CREATE TABLE preparation.items (
    item_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    item_key text NOT NULL CHECK(access.has_text(item_key) AND length(item_key)<=500),
    kind text NOT NULL CHECK(kind IN ('organization','location','service','record')),
    head uuid NOT NULL,
    source_id uuid REFERENCES sources.registry,
    manual boolean NOT NULL,
    UNIQUE (preparation_id,item_key),
    UNIQUE (preparation_id,item_id)
);
CREATE TABLE preparation.item_versions (
    item_version uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL,
    item_id uuid NOT NULL,
    prior uuid,
    revision_id uuid UNIQUE REFERENCES cards.entity_revisions,
    state text NOT NULL CHECK(state IN ('partial','ready','held','suspended','trash')),
    draft jsonb,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    origin text NOT NULL CHECK(origin IN ('editor','sync','recovery','proposal','intake','geography')),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (preparation_id,item_id,item_version),
    FOREIGN KEY (preparation_id,item_id) REFERENCES preparation.items(preparation_id,item_id),
    FOREIGN KEY (preparation_id,item_id,prior)
        REFERENCES preparation.item_versions(preparation_id,item_id,item_version),
    CHECK ((revision_id IS NULL)=(draft IS NOT NULL)),
    CHECK (state<>'ready' OR revision_id IS NOT NULL),
    CHECK (draft IS NULL OR (jsonb_typeof(draft)='object' AND octet_length(draft::text)<=2097152))
);
ALTER TABLE preparation.items ADD CONSTRAINT item_head FOREIGN KEY(preparation_id,item_id,head)
    REFERENCES preparation.item_versions(preparation_id,item_id,item_version) DEFERRABLE INITIALLY DEFERRED;
CREATE INDEX item_chronology ON preparation.item_versions(item_id,created_at DESC,item_version);
CREATE TABLE preparation.versions (
    version_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    revision bigint NOT NULL,
    prior uuid,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (preparation_id,version_id),
    UNIQUE (preparation_id,revision),
    FOREIGN KEY (preparation_id,prior) REFERENCES preparation.versions(preparation_id,version_id)
);
ALTER TABLE preparation.preparations ADD CONSTRAINT preparation_head FOREIGN KEY(preparation_id,latest_version)
    REFERENCES preparation.versions(preparation_id,version_id);
CREATE TABLE preparation.members (
    preparation_id uuid NOT NULL,
    version_id uuid NOT NULL,
    item_id uuid NOT NULL,
    item_version uuid NOT NULL,
    ordinal integer NOT NULL CHECK(ordinal>0),
    PRIMARY KEY (version_id,item_id),
    UNIQUE (version_id,ordinal),
    UNIQUE (preparation_id,version_id,item_id,item_version),
    FOREIGN KEY (preparation_id,version_id) REFERENCES preparation.versions(preparation_id,version_id),
    FOREIGN KEY (preparation_id,item_id,item_version)
        REFERENCES preparation.item_versions(preparation_id,item_id,item_version)
);
CREATE INDEX member_history ON preparation.members(item_version);

CREATE TABLE preparation.acquisition_links (
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    acquisition_id uuid NOT NULL REFERENCES sources.acquisitions,
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    PRIMARY KEY (preparation_id,acquisition_id)
);
CREATE INDEX acquisition_users ON preparation.acquisition_links(acquisition_id,preparation_id);
CREATE TABLE preparation.recipes (
    recipe_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    code text NOT NULL CHECK(access.has_text(code)),
    UNIQUE (preparation_id,code)
);
CREATE TABLE preparation.recipe_versions (
    recipe_version uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    recipe_id uuid NOT NULL REFERENCES preparation.recipes,
    version text NOT NULL CHECK(access.has_text(version)),
    rules jsonb NOT NULL CHECK(jsonb_typeof(rules)='object'),
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (recipe_id,version)
);
CREATE TABLE preparation.processing_runs (
    run_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    recipe_version uuid NOT NULL REFERENCES preparation.recipe_versions,
    parameters jsonb NOT NULL CHECK(jsonb_typeof(parameters)='object'),
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (preparation_id,run_id)
);
CREATE TABLE preparation.records (
    record_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    source_id uuid NOT NULL REFERENCES sources.registry,
    record_key text NOT NULL CHECK(access.has_text(record_key)),
    UNIQUE (preparation_id,source_id,record_key),
    UNIQUE (preparation_id,record_id)
);
CREATE TABLE preparation.record_versions (
    record_version uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL,
    record_id uuid NOT NULL,
    run_id uuid NOT NULL,
    literal jsonb NOT NULL,
    ordinal integer NOT NULL CHECK(ordinal>0),
    UNIQUE (preparation_id,record_version),
    UNIQUE (run_id,record_id),
    FOREIGN KEY (preparation_id,record_id) REFERENCES preparation.records(preparation_id,record_id),
    FOREIGN KEY (preparation_id,run_id) REFERENCES preparation.processing_runs(preparation_id,run_id)
);
CREATE TABLE preparation.acquisition_records (
    preparation_id uuid NOT NULL,
    acquisition_id uuid NOT NULL,
    extraction_id uuid,
    record_version uuid NOT NULL,
    PRIMARY KEY (record_version,acquisition_id),
    FOREIGN KEY (preparation_id,record_version) REFERENCES preparation.record_versions(preparation_id,record_version),
    FOREIGN KEY (preparation_id,acquisition_id) REFERENCES preparation.acquisition_links,
    FOREIGN KEY (acquisition_id,extraction_id) REFERENCES sources.extractions(acquisition_id,extraction_id)
);
CREATE TABLE preparation.locators (
    locator_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    record_version uuid NOT NULL,
    acquisition_id uuid NOT NULL,
    start_byte bigint NOT NULL CHECK(start_byte>=0),
    end_byte bigint NOT NULL CHECK(end_byte>start_byte),
    path jsonb,
    quote text NOT NULL,
    FOREIGN KEY (record_version,acquisition_id) REFERENCES preparation.acquisition_records
);
CREATE TABLE preparation.assertions (
    assertion_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    locator_id uuid NOT NULL REFERENCES preparation.locators,
    field text NOT NULL CHECK(access.has_text(field)),
    literal jsonb NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors
);
CREATE TABLE preparation.normalized_subjects (
    subject_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    record_version uuid NOT NULL REFERENCES preparation.record_versions,
    kind text NOT NULL CHECK(kind IN ('organization','location','service','record')),
    normalized jsonb NOT NULL CHECK(jsonb_typeof(normalized)='object')
);
CREATE TABLE preparation.interpretations (
    interpretation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    run_id uuid NOT NULL REFERENCES preparation.processing_runs,
    subject_id uuid NOT NULL REFERENCES preparation.normalized_subjects,
    actor_id uuid NOT NULL REFERENCES access.actors,
    body jsonb NOT NULL CHECK(jsonb_typeof(body)='object'),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TABLE preparation.proposals (
    proposal_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    interpretation_id uuid REFERENCES preparation.interpretations,
    job_id uuid,
    actor_id uuid NOT NULL REFERENCES access.actors,
    body jsonb NOT NULL CHECK(jsonb_typeof(body)='object'),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    selected_version uuid UNIQUE REFERENCES preparation.item_versions,
    CHECK (num_nonnulls(interpretation_id,job_id)=1)
);

CREATE TABLE cards.value_decisions (
    decision_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    revision_id uuid NOT NULL REFERENCES cards.entity_revisions,
    field text NOT NULL CHECK(access.has_text(field)),
    binding_id uuid,
    present boolean NOT NULL,
    value jsonb,
    mode text NOT NULL CHECK(mode IN ('authored','source','carried','cleared','omitted','recovered','observed')),
    basis uuid REFERENCES cards.value_decisions,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (revision_id,field),
    CHECK (present=(value IS NOT NULL))
);
CREATE TABLE cards.value_evidence (
    decision_id uuid NOT NULL REFERENCES cards.value_decisions,
    assertion_id uuid REFERENCES preparation.assertions,
    item_version uuid REFERENCES preparation.item_versions,
    relationship text NOT NULL CHECK(relationship IN ('supports','conflicts','ignored')),
    CHECK (num_nonnulls(assertion_id,item_version)=1),
    UNIQUE NULLS NOT DISTINCT (decision_id,assertion_id,item_version,relationship)
);

CREATE TABLE preparation.subject_links (
    link_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL,
    left_item uuid NOT NULL,
    right_item uuid NOT NULL,
    relation text NOT NULL CHECK(relation IN ('same','distinct','unlinked')),
    revision bigint NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    CHECK (left_item<right_item),
    UNIQUE (preparation_id,left_item,right_item,revision),
    FOREIGN KEY (preparation_id,left_item) REFERENCES preparation.items(preparation_id,item_id),
    FOREIGN KEY (preparation_id,right_item) REFERENCES preparation.items(preparation_id,item_id)
);
CREATE TABLE preparation.sync_plans (
    token uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    source_id uuid NOT NULL REFERENCES sources.registry,
    actor_id uuid NOT NULL REFERENCES access.actors,
    request_key uuid NOT NULL,
    revision bigint NOT NULL,
    body jsonb NOT NULL,
    preview jsonb NOT NULL,
    expires_at timestamptz NOT NULL DEFAULT (clock_timestamp()+interval '30 minutes'),
    UNIQUE (preparation_id,actor_id,request_key)
);
CREATE TABLE preparation.sync_versions (
    sync_version uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    token uuid UNIQUE NOT NULL REFERENCES preparation.sync_plans,
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    source_id uuid NOT NULL REFERENCES sources.registry,
    revision bigint NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    selection text[],
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (preparation_id,revision)
);
CREATE TABLE preparation.sync_entries (
    sync_version uuid NOT NULL REFERENCES preparation.sync_versions,
    item_key text NOT NULL,
    item_version uuid REFERENCES preparation.item_versions,
    status text NOT NULL CHECK(status IN ('applied','unchanged','missing','conflict','rejected','skipped')),
    failure text,
    PRIMARY KEY (sync_version,item_key)
);
CREATE TABLE preparation.recovery_previews (
    preview_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL,
    item_id uuid NOT NULL,
    item_version uuid NOT NULL,
    origin uuid NOT NULL,
    fields text[] NOT NULL CHECK(cardinality(fields)>0),
    actor_id uuid NOT NULL REFERENCES access.actors,
    expires_at timestamptz NOT NULL DEFAULT (clock_timestamp()+interval '15 minutes'),
    result uuid REFERENCES preparation.item_versions,
    FOREIGN KEY (preparation_id,item_id,item_version)
        REFERENCES preparation.item_versions(preparation_id,item_id,item_version),
    FOREIGN KEY (preparation_id,item_id,origin)
        REFERENCES preparation.item_versions(preparation_id,item_id,item_version)
);
CREATE TABLE preparation.recovery_origins (
    item_version uuid NOT NULL REFERENCES preparation.item_versions,
    field text NOT NULL,
    origin uuid NOT NULL REFERENCES preparation.item_versions,
    PRIMARY KEY (item_version,field)
);

CREATE TABLE preparation.editions (
    edition_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    source_id uuid NOT NULL REFERENCES sources.registry,
    delivery_id uuid NOT NULL,
    manifest jsonb NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    received_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (preparation_id,source_id,delivery_id),
    UNIQUE (preparation_id,edition_id)
);
CREATE TABLE preparation.edition_members (
    member_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL,
    edition_id uuid NOT NULL,
    member_key text NOT NULL CHECK(access.has_text(member_key)),
    ordinal integer NOT NULL CHECK(ordinal>0),
    acquisition_id uuid NOT NULL,
    run_id uuid NOT NULL,
    UNIQUE (edition_id,member_key),
    UNIQUE (edition_id,ordinal),
    FOREIGN KEY (preparation_id,edition_id) REFERENCES preparation.editions(preparation_id,edition_id),
    FOREIGN KEY (preparation_id,acquisition_id) REFERENCES preparation.acquisition_links,
    FOREIGN KEY (preparation_id,run_id) REFERENCES preparation.processing_runs(preparation_id,run_id)
);

CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.history
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.requests
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.item_versions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.versions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.members
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.recipe_versions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.processing_runs
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.subject_links
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.sync_versions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON preparation.sync_entries
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON cards.value_decisions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON cards.value_evidence
    FOR EACH ROW EXECUTE FUNCTION access.immutable();

CREATE FUNCTION preparation.live(pid uuid) RETURNS boolean
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT EXISTS(SELECT FROM preparation.preparations p WHERE p.preparation_id=pid
        AND p.trashed_at IS NULL AND p.purged_at IS NULL
        AND (p.expires_at IS NULL OR p.expires_at>clock_timestamp()))
$$;

CREATE FUNCTION preparation.authorize(pid uuid,cap text,writing boolean DEFAULT true,
    item uuid DEFAULT NULL,geographic boolean DEFAULT false) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.need('preparation',pid,cap,writing,item,geographic);
BEGIN
    IF writing THEN
        PERFORM FROM preparation.preparations p JOIN access.actors a ON a.actor_id=p.created_by
            WHERE p.preparation_id=pid AND a.enabled FOR UPDATE OF p FOR SHARE OF a;
        PERFORM access.authorize(FOUND);
    END IF;
    PERFORM access.authorize(preparation.live(pid));
    RETURN who;
END $$;

CREATE FUNCTION preparation.note(pid uuid,who uuid,operation text,note text,payload jsonb)
RETURNS bigint LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE n bigint;
BEGIN
    UPDATE preparation.preparations SET revision=revision+1 WHERE preparation_id=pid RETURNING revision INTO n;
    INSERT INTO preparation.history(preparation_id,revision,actor_id,action,reason,details)
        VALUES(pid,n,who,operation,note,payload);
    RETURN n;
END $$;

CREATE FUNCTION preparation.replayed(pid uuid,who uuid,key uuid,op text,payload jsonb) RETURNS jsonb
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE request preparation.requests;
BEGIN
    PERFORM access.check_input(key IS NOT NULL AND payload IS NOT NULL,'request_required');
    SELECT * INTO request FROM preparation.requests WHERE preparation_id=pid AND actor_id=who AND request_key=key;
    IF NOT FOUND THEN RETURN NULL; END IF;
    PERFORM access.check_version(request.operation=op AND request.digest=access.digest(payload));
    RETURN request.receipt;
END $$;

CREATE FUNCTION preparation.remember(pid uuid,who uuid,key uuid,op text,payload jsonb,result jsonb)
RETURNS jsonb LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    INSERT INTO preparation.requests(preparation_id,actor_id,request_key,operation,digest,receipt)
        VALUES(pid,who,key,op,access.digest(payload),result);
    RETURN result;
END $$;

CREATE FUNCTION preparation.create_private(who uuid,key uuid,title text,expiry timestamptz,intake uuid)
RETURNS uuid LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE pid uuid; existing preparation.preparations;
BEGIN
    PERFORM access.check_input(key IS NOT NULL AND access.has_text(title),'invalid_workspace');
    PERFORM pg_advisory_xact_lock(hashtextextended(who::text||key::text,707));
    SELECT * INTO existing FROM preparation.preparations WHERE created_by=who AND request_key=key;
    IF FOUND THEN
        PERFORM access.authorize(preparation.live(existing.preparation_id)
            AND access.allowed(who,'preparation',existing.preparation_id,'read'));
        PERFORM access.check_version((existing.title,existing.expires_at,existing.intake_for)
            IS NOT DISTINCT FROM (title,expiry,intake));
        RETURN existing.preparation_id;
    END IF;
    PERFORM access.check_input(expiry IS NULL OR (isfinite(expiry) AND expiry>clock_timestamp()),'expired_workspace');
    INSERT INTO preparation.preparations(title,created_by,request_key,expires_at,intake_for)
        VALUES(title,who,key,expiry,intake) RETURNING preparation_id INTO pid;
    PERFORM access.open_scope('preparation',pid,who,ARRAY['read','edit','manage','evidence','adopt','run','verify']);
    INSERT INTO preparation.history(preparation_id,revision,actor_id,action,reason,details)
        VALUES(pid,0,who,'create','workspace opened','{}');
    RETURN pid;
END $$;

CREATE FUNCTION api.preparation_create(p_request uuid,p_title text,p_expires timestamptz DEFAULT NULL)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    RETURN preparation.create_private(access.actor(true),p_request,p_title,p_expires,NULL);
END $$;

CREATE FUNCTION api.preparation_list(p_trash boolean DEFAULT false) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor();
BEGIN
    RETURN QUERY SELECT to_jsonb(p)-'request_key' FROM preparation.preparations p
        WHERE access.allowed(who,'preparation',p.preparation_id,'read') AND p.purged_at IS NULL
        AND (p.expires_at IS NULL OR p.expires_at>clock_timestamp())
        AND (p.trashed_at IS NULL OR (p_trash AND p.trashed_at>clock_timestamp()-interval '30 days'))
        ORDER BY p.title,p.preparation_id;
END $$;

CREATE FUNCTION api.preparation_trash(p_preparation uuid,p_expected bigint,p_remove boolean,p_reason text)
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.need('preparation',p_preparation,'manage'); workspace preparation.preparations;
BEGIN
    SELECT * INTO workspace FROM preparation.preparations WHERE preparation_id=p_preparation FOR UPDATE;
    PERFORM access.authorize(workspace.intake_for IS NULL AND workspace.purged_at IS NULL
        AND (workspace.expires_at IS NULL OR workspace.expires_at>clock_timestamp())
        AND (workspace.trashed_at IS NULL OR workspace.trashed_at>clock_timestamp()-interval '30 days'));
    PERFORM access.check_version(workspace.revision=p_expected AND (workspace.trashed_at IS NULL)=p_remove);
    UPDATE preparation.preparations SET trashed_at=CASE WHEN p_remove THEN clock_timestamp() END
        WHERE preparation_id=p_preparation;
    RETURN preparation.note(p_preparation,who,CASE WHEN p_remove THEN 'trash' ELSE 'restore' END,p_reason,'{}');
END $$;

CREATE FUNCTION api.preparation_link(p_preparation uuid,p_acquisition uuid,p_expected bigint,p_request uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); origin uuid; n bigint;
    payload jsonb:=jsonb_build_array(p_acquisition,p_expected); prior jsonb;
BEGIN
    PERFORM access.need('preparation',p_preparation,'evidence');
    SELECT source_id INTO origin FROM sources.acquisitions WHERE acquisition_id=p_acquisition;
    PERFORM sources.assert_evidence(origin,p_acquisition,true);
    prior:=preparation.replayed(p_preparation,who,p_request,'link',payload);
    IF prior IS NOT NULL THEN RETURN prior; END IF;
    SELECT revision INTO n FROM preparation.preparations WHERE preparation_id=p_preparation;
    PERFORM access.check_version(n=p_expected);
    INSERT INTO preparation.acquisition_links(preparation_id,acquisition_id,actor_id)
        VALUES(p_preparation,p_acquisition,who) ON CONFLICT DO NOTHING;
    IF FOUND THEN
        INSERT INTO sources.uses(acquisition_id,kind,reference,actor_id)
            VALUES(p_acquisition,'membership',p_preparation::text,who);
        n:=preparation.note(p_preparation,who,'link','authorized original',jsonb_build_object('acquisition',p_acquisition));
    END IF;
    RETURN preparation.remember(p_preparation,who,p_request,'link',payload,
        jsonb_build_object('acquisition_id',p_acquisition,'revision',n));
END $$;

CREATE FUNCTION preparation.require_acquisition(pid uuid,acquisition uuid,writing boolean) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE origin uuid;
BEGIN
    PERFORM access.need('preparation',pid,'evidence',writing);
    SELECT a.source_id INTO origin FROM preparation.acquisition_links l JOIN sources.acquisitions a USING(acquisition_id)
        WHERE l.preparation_id=pid AND l.acquisition_id=acquisition;
    PERFORM access.authorize(FOUND);
    PERFORM sources.assert_evidence(origin,acquisition,writing);
    RETURN origin;
END $$;

CREATE FUNCTION api.preparation_original(p_preparation uuid,p_acquisition uuid,p_extraction uuid DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM preparation.authorize(p_preparation,'read',false);
    PERFORM preparation.require_acquisition(p_preparation,p_acquisition,false);
    RETURN sources.describe_object(p_acquisition,p_extraction);
END $$;

CREATE FUNCTION api.preparation_run(p_preparation uuid,p_request uuid,p_code text,p_version text,
    p_rules jsonb,p_parameters jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'run'); recipe uuid; pin uuid; run uuid; n bigint;
    payload jsonb:=jsonb_build_array(p_code,p_version,p_rules,p_parameters); result jsonb;
BEGIN
    result:=preparation.replayed(p_preparation,who,p_request,'run',payload);
    IF result IS NOT NULL THEN RETURN result; END IF;
    INSERT INTO preparation.recipes(preparation_id,code) VALUES(p_preparation,p_code) ON CONFLICT DO NOTHING;
    SELECT recipe_id INTO recipe FROM preparation.recipes WHERE preparation_id=p_preparation AND code=p_code;
    INSERT INTO preparation.recipe_versions(recipe_id,version,rules,actor_id)
        VALUES(recipe,p_version,p_rules,who) ON CONFLICT DO NOTHING;
    SELECT recipe_version INTO pin FROM preparation.recipe_versions
        WHERE recipe_id=recipe AND version=p_version AND rules=p_rules;
    PERFORM access.check_version(FOUND);
    INSERT INTO preparation.processing_runs(preparation_id,recipe_version,parameters,actor_id)
        VALUES(p_preparation,pin,p_parameters,who) RETURNING run_id INTO run;
    n:=preparation.note(p_preparation,who,'run','frozen recipe',jsonb_build_object('run_id',run,'recipe_version',pin));
    RETURN preparation.remember(p_preparation,who,p_request,'run',payload,
        jsonb_build_object('run_id',run,'recipe_version',pin,'revision',n));
END $$;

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

CREATE FUNCTION api.preparation_ingest(p_preparation uuid,p_request uuid,p_run uuid,p_acquisition uuid,
    p_extraction uuid,p_bytes bytea,p_records jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'run'); n bigint; result jsonb;
    origin uuid:=preparation.require_acquisition(p_preparation,p_acquisition,true);
    object jsonb:=sources.describe_object(p_acquisition,p_extraction); payload jsonb;
    parsed jsonb; encoding text:='UTF8'; fmt text:='text'; sep text; captured jsonb;
BEGIN
    IF length(p_bytes) IS DISTINCT FROM (object->>'size')::bigint
        OR encode(sha256(p_bytes),'hex') IS DISTINCT FROM object->>'sha256' THEN
        RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='observation_digest_mismatch';
    END IF;
    payload:=jsonb_build_array(p_run,p_acquisition,p_extraction,object->'sha256',p_records);
    result:=preparation.replayed(p_preparation,who,p_request,'ingest',payload);
    IF result IS NOT NULL THEN RETURN result; END IF;
    PERFORM access.check_version(NOT EXISTS(SELECT FROM preparation.edition_members
        WHERE run_id=p_run AND acquisition_id=p_acquisition));
    SELECT coalesce(parameters->>'delimiter',',') INTO sep FROM preparation.processing_runs
        WHERE preparation_id=p_preparation AND run_id=p_run;
    PERFORM access.authorize(FOUND);
    IF p_extraction IS NULL AND object->>'edition' IS NOT NULL THEN
        fmt:=object#>>'{edition,format}';
        encoding:=object#>>'{edition,encoding}';
    END IF;
    IF fmt='json' THEN parsed:=convert_from(p_bytes,encoding::name)::jsonb; END IF;
    SELECT jsonb_agg(preparation.observe(p_preparation,who,p_run,origin,p_acquisition,p_extraction,
            ord::integer,rec,p_bytes,encoding,fmt,parsed,sep) ORDER BY ord)
        INTO captured FROM cards.elements(p_records,10000) WITH ORDINALITY AS rows(rec,ord);
    PERFORM access.check_input(captured IS NOT NULL,'no_records');
    n:=preparation.note(p_preparation,who,'observe','verified record passages',jsonb_build_object('run_id',p_run,
        'acquisition_id',p_acquisition,'extraction_id',p_extraction,'count',jsonb_array_length(captured)));
    RETURN preparation.remember(p_preparation,who,p_request,'ingest',payload,
        jsonb_build_object('run_id',p_run,'records',captured,'revision',n));
END $$;

CREATE FUNCTION api.preparation_passage(p_preparation uuid,p_assertion uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
    PERFORM preparation.authorize(p_preparation,'read',false);
    SELECT jsonb_build_object('assertion',to_jsonb(a),'locator',to_jsonb(l),'record',to_jsonb(r),
        'acquisition_id',l.acquisition_id,'extraction_id',x.extraction_id,'source_id',s.source_id,
        'key',s.record_key,'recipe_version',v.recipe_version,'rules',v.rules,'parameters',p.parameters)
        INTO result FROM preparation.assertions a JOIN preparation.locators l USING(locator_id)
        JOIN preparation.acquisition_records x USING(record_version,acquisition_id)
        JOIN preparation.record_versions r USING(record_version)
        JOIN preparation.records s ON s.record_id=r.record_id
        JOIN preparation.processing_runs p ON p.run_id=r.run_id
        JOIN preparation.recipe_versions v USING(recipe_version)
        WHERE r.preparation_id=p_preparation AND a.assertion_id=p_assertion;
    PERFORM access.authorize(FOUND);
    PERFORM preparation.require_acquisition(p_preparation,(result->>'acquisition_id')::uuid,false);
    RETURN result;
END $$;

-- Field names address top-level values and binding-specific replacements.
-- Array position is only used within a pinned schedule and its intervals.
CREATE FUNCTION cards.fields(doc jsonb) RETURNS TABLE(path text,binding uuid,value jsonb)
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH top AS (
        SELECT key AS path,NULL::uuid AS binding,value FROM jsonb_each(doc-'extensions')
        UNION ALL
        SELECT 'places.'||(p->>'binding_id')||'.'||k.key,(p->>'binding_id')::uuid,k.value
        FROM jsonb_array_elements(doc->'places') p
        CROSS JOIN LATERAL jsonb_each(jsonb_build_object('location_revision',p->'location_revision')
            ||coalesce(p->'specific','{}')) k
    ), schedules AS (
        SELECT t.path||'.'||v.n AS path,t.binding,v.entry FROM top t
        CROSS JOIN LATERAL jsonb_array_elements(CASE WHEN t.path='schedules' OR t.path LIKE 'places.%.schedules'
            THEN t.value ELSE '[]' END) WITH ORDINALITY AS v(entry,n)
    )
    SELECT t.path,t.binding,t.value FROM top t
    UNION ALL SELECT s.path,s.binding,s.entry FROM schedules s
    UNION ALL SELECT s.path||'.day.'||(d->>'weekday')||'.interval.'||x.n,s.binding,x.period
        FROM schedules s CROSS JOIN LATERAL jsonb_array_elements(s.entry->'days') d
        CROSS JOIN LATERAL jsonb_array_elements(d->'intervals') WITH ORDINALITY AS x(period,n)
$$;

CREATE FUNCTION preparation.assertion_source(pid uuid,assertion uuid,writing boolean) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE observation uuid;
BEGIN
    SELECT l.acquisition_id INTO observation FROM preparation.assertions a
        JOIN preparation.locators l USING(locator_id) JOIN preparation.record_versions r USING(record_version)
        WHERE a.assertion_id=assertion AND r.preparation_id=pid;
    PERFORM access.authorize(FOUND);
    RETURN preparation.require_acquisition(pid,observation,writing);
END $$;

CREATE FUNCTION cards.decide(rev uuid,base uuid,who uuid,note text,choices jsonb,
    members uuid[] DEFAULT '{}',recovery uuid DEFAULT NULL,recovered_fields text[] DEFAULT '{}')
RETURNS void LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE current_row cards.entity_revisions; entry record; choice jsonb; target cards.value_decisions;
    origin_pin uuid; pin uuid; raw uuid; other uuid; sel text; why text; earlier cards.value_decisions;
BEGIN
    SELECT * INTO STRICT current_row FROM cards.entity_revisions WHERE revision_id=rev;
    PERFORM access.check_input(jsonb_typeof(choices)='object','invalid_decisions');
    -- Always record the full set of fields. Carry an unchanged value's
    -- basis rather than giving its authorship to the last editor.
    INSERT INTO cards.value_decisions(revision_id,field,binding_id,present,value,mode,basis,actor_id,reason)
    SELECT rev,coalesce(x.path,b.field),coalesce(x.binding,b.binding_id),x.path IS NOT NULL,x.value,
        CASE WHEN x.path IS NULL THEN 'omitted'
             WHEN b.decision_id IS NOT NULL AND b.value=x.value THEN 'carried'
             WHEN x.value IN ('null','[]') THEN 'cleared' ELSE 'authored' END,
        CASE WHEN b.value=x.value OR x.path IS NULL THEN b.decision_id END,who,note
    FROM cards.fields(current_row.body) x
    FULL JOIN (SELECT * FROM cards.value_decisions WHERE revision_id=base AND present) b ON b.field=x.path
    WHERE NOT choices?coalesce(x.path,b.field)
        AND NOT split_part(coalesce(x.path,b.field),'.',1)=ANY(recovered_fields);

    IF recovery IS NOT NULL THEN
        INSERT INTO cards.value_decisions(revision_id,field,binding_id,present,value,mode,basis,actor_id,reason)
        SELECT rev,coalesce(x.path,b.field),coalesce(x.binding,b.binding_id),x.path IS NOT NULL,x.value,
            CASE WHEN x.path IS NULL THEN 'omitted' ELSE 'recovered' END,b.decision_id,who,note
        FROM cards.fields(current_row.body) x
        FULL JOIN (SELECT * FROM cards.value_decisions WHERE revision_id=recovery) b ON b.field=x.path
        WHERE split_part(coalesce(x.path,b.field),'.',1)=ANY(recovered_fields);
    END IF;
    FOR entry IN SELECT * FROM jsonb_each(choices) LOOP
        choice:=entry.value;
        PERFORM access.check_input(access.shape(choice,ARRAY['mode'],
            ARRAY['from','assertions','conflicts','ignored','reason'])
            AND choice->>'mode' IN ('authored','source','observed','cleared','omitted'),'invalid_choice');
        sel:=choice->>'mode';
        why:=coalesce(choice->>'reason',note);
        origin_pin:=(choice->>'from')::uuid;
        SELECT f.path,f.value,f.binding INTO target.field,target.value,target.binding_id
            FROM cards.fields(current_row.body) f WHERE f.path=entry.key;
        target.present:=FOUND;
        PERFORM access.check_input((target.present AND sel<>'omitted') OR
            (NOT target.present AND sel='omitted' AND (EXISTS(SELECT FROM cards.value_decisions
                WHERE revision_id=base AND field=entry.key) OR EXISTS(SELECT FROM preparation.item_versions v
                JOIN cards.value_decisions d USING(revision_id) WHERE v.item_version=ANY(members)
                AND d.field=entry.key))),'invalid_choice_field');
        PERFORM access.check_input((sel<>'cleared' OR target.value IN ('null','[]'))
            AND (sel='source' OR origin_pin IS NULL) AND (sel<>'source' OR origin_pin IS NOT NULL
            OR jsonb_array_length(choice->'assertions')>0),'invalid_choice_source');
        pin:=NULL;
        IF origin_pin IS NOT NULL THEN
            PERFORM access.authorize(origin_pin=ANY(members));
            SELECT d.* INTO earlier FROM preparation.item_versions v JOIN cards.value_decisions d USING(revision_id)
                WHERE v.item_version=origin_pin AND d.field=entry.key AND d.present;
            PERFORM access.check_input(FOUND AND earlier.value=target.value,'source_value_mismatch');
            pin:=earlier.decision_id;
        END IF;
        INSERT INTO cards.value_decisions(revision_id,field,binding_id,present,value,mode,basis,actor_id,reason)
            VALUES(rev,entry.key,target.binding_id,target.present,target.value,sel,pin,who,why)
            RETURNING decision_id INTO target.decision_id;
        IF origin_pin IS NOT NULL THEN
            INSERT INTO cards.value_evidence VALUES(target.decision_id,NULL,origin_pin,'supports');
        END IF;
        FOR raw IN SELECT jsonb_array_elements_text(choice->'assertions')::uuid LOOP
            PERFORM access.check_input(current_row.domain='preparation','use_supporting_item');
            PERFORM preparation.assertion_source(current_row.resource_id,raw,true);
            INSERT INTO cards.value_evidence VALUES(target.decision_id,raw,NULL,'supports');
        END LOOP;
        FOREACH sel IN ARRAY ARRAY['conflicts','ignored'] LOOP
            FOR other IN SELECT jsonb_array_elements_text(choice->sel)::uuid LOOP
                PERFORM access.authorize(other=ANY(members));
                INSERT INTO cards.value_evidence VALUES(target.decision_id,NULL,other,sel);
            END LOOP;
        END LOOP;
    END LOOP;
END $$;

CREATE FUNCTION preparation.body(pin uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce(v.draft,r.body) FROM preparation.item_versions v
    LEFT JOIN cards.entity_revisions r USING(revision_id) WHERE v.item_version=pin
$$;

CREATE FUNCTION preparation.write_item(pid uuid,who uuid,entry jsonb,note text,method text,
    source uuid DEFAULT NULL,recovery uuid DEFAULT NULL,recovered_fields text[] DEFAULT '{}') RETURNS jsonb
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE subject preparation.items; pin uuid:=gen_random_uuid(); base uuid; saved uuid; result jsonb;
    expected uuid:=(entry->>'expected')::uuid; draft jsonb; proposed uuid:=(entry->>'proposal')::uuid;
    stage text:=entry->>'state'; subtype text:=entry->>'kind'; doc jsonb:=entry->'body';
BEGIN
    PERFORM access.check_input(access.shape(entry,ARRAY['key','kind','expected','state','body'],
        ARRAY['decisions','shared_revision','proposal']) AND access.has_text(entry->>'key')
        AND jsonb_typeof(entry->'key')='string' AND jsonb_typeof(doc)='object'
        AND subtype IN ('organization','location','service','record')
        AND stage IN ('ready','partial','held','suspended','trash') AND access.has_text(note),'invalid_item');
    SELECT * INTO subject FROM preparation.items WHERE preparation_id=pid AND item_key=entry->>'key' FOR UPDATE;
    IF NOT FOUND THEN
        PERFORM access.check_version(expected IS NULL);
        INSERT INTO preparation.items(preparation_id,item_key,kind,head,source_id,manual)
            VALUES(pid,entry->>'key',subtype,pin,source,method<>'sync') RETURNING * INTO subject;
        base:=(entry->>'shared_revision')::uuid;
        PERFORM access.check_input(base IS NULL OR subtype IN ('organization','location'),'invalid_shared_entity');
    ELSE
        PERFORM access.check_version(subject.head=expected AND subject.kind=subtype
            AND NOT entry?'shared_revision' AND (method<>'sync' OR (subject.source_id=source AND NOT subject.manual)));
        SELECT revision_id INTO base FROM preparation.item_versions WHERE item_version=expected;
        IF base IS NULL THEN
            SELECT revision_id INTO base FROM preparation.item_versions
                WHERE item_id=subject.item_id AND revision_id IS NOT NULL ORDER BY created_at DESC LIMIT 1;
        END IF;
        UPDATE preparation.items SET head=pin,manual=method<>'sync' WHERE item_id=subject.item_id;
    END IF;
    IF stage IN ('partial','trash') OR subtype='record' THEN
        PERFORM access.check_input(stage<>'ready' AND NOT entry?'decisions','draft_cannot_be_ready');
        draft:=doc;
    ELSE
        IF subtype='service' AND method='editor' AND base IS NULL AND proposed IS NULL
            AND NOT EXISTS(SELECT FROM preparation.preparations WHERE preparation_id=pid AND intake_for IS NOT NULL)
            AND NOT EXISTS(SELECT FROM jsonb_each(entry->'decisions') d
                WHERE jsonb_array_length(d.value->'assertions')>0) THEN
            RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='manual_service_requires_intake';
        END IF;
        saved:=cards.save('preparation',pid,who,subtype,base,doc,note);
        PERFORM access.check_input(stage<>'ready' OR cards.eligible(saved),'incomplete_item');
        PERFORM cards.decide(saved,base,who,note,coalesce(entry->'decisions','{}'),'{}',recovery,recovered_fields);
    END IF;
    INSERT INTO preparation.item_versions(item_version,preparation_id,item_id,prior,revision_id,state,draft,
        actor_id,reason,origin)
    VALUES(pin,pid,subject.item_id,expected,saved,stage,draft,who,note,
        CASE WHEN proposed IS NOT NULL THEN 'proposal' ELSE method END);
    IF proposed IS NOT NULL THEN
        PERFORM access.check_input(method IN ('editor','ai'),'proposal_needs_editor');
        PERFORM access.need('preparation',pid,'evidence');
        PERFORM preparation.require_acquisition(pid,x.acquisition_id,true)
            FROM preparation.proposals p JOIN preparation.interpretations i USING(interpretation_id)
            JOIN preparation.normalized_subjects n USING(subject_id)
            JOIN preparation.acquisition_records x USING(record_version)
            WHERE p.proposal_id=proposed AND p.preparation_id=pid;
        UPDATE preparation.proposals SET selected_version=pin WHERE proposal_id=proposed AND preparation_id=pid
            AND selected_version IS NULL AND (job_id IS NOT NULL)=(method='ai');
        PERFORM access.check_version(FOUND);
    END IF;
    result:=jsonb_build_object('key',subject.item_key,'item_id',subject.item_id,'item_version',pin,
        'revision_id',saved,'state',stage);
    RETURN result;
END $$;

CREATE FUNCTION api.preparation_save(p_preparation uuid,p_request uuid,p_rows jsonb,p_reason text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); n bigint; result jsonb;
    payload jsonb:=jsonb_build_array(p_rows,p_reason); updated jsonb;
BEGIN
    PERFORM access.authorize(NOT EXISTS(SELECT FROM preparation.preparations
        WHERE preparation_id=p_preparation AND intake_for IS NOT NULL)
        OR NOT EXISTS(SELECT FROM jsonb_array_elements(p_rows) r WHERE r->>'expected' IS NULL));
    result:=preparation.replayed(p_preparation,who,p_request,'save',payload);
    IF result IS NOT NULL THEN RETURN result; END IF;
    PERFORM access.check_input(jsonb_typeof(p_rows)='array' AND jsonb_array_length(p_rows) BETWEEN 1 AND 1000
        AND NOT EXISTS(SELECT FROM jsonb_array_elements(p_rows) r GROUP BY r->>'key' HAVING count(*)>1),
        'invalid_batch');
    SELECT jsonb_agg(preparation.write_item(p_preparation,who,entry,p_reason,'editor') ORDER BY ord)
        INTO updated FROM jsonb_array_elements(p_rows) WITH ORDINALITY AS x(entry,ord);
    n:=preparation.note(p_preparation,who,'save',p_reason,jsonb_build_object('items',updated));
    RETURN preparation.remember(p_preparation,who,p_request,'save',payload,
        jsonb_build_object('revision',n,'items',updated));
END $$;

CREATE FUNCTION preparation.freeze(pid uuid,who uuid,note text,pins uuid[] DEFAULT NULL) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE version uuid:=gen_random_uuid(); n bigint; amount bigint;
BEGIN
    SELECT revision+1 INTO n FROM preparation.preparations WHERE preparation_id=pid FOR UPDATE;
    INSERT INTO preparation.versions(version_id,preparation_id,revision,prior,actor_id,reason)
        SELECT version,pid,n,latest_version,who,note FROM preparation.preparations WHERE preparation_id=pid;
    INSERT INTO preparation.members
        SELECT pid,version,i.item_id,v.item_version,row_number() OVER (ORDER BY i.item_key COLLATE "C")
        FROM preparation.items i JOIN preparation.item_versions v ON v.item_version=i.head
        WHERE i.preparation_id=pid AND v.state<>'trash' AND (pins IS NULL OR i.head=ANY(pins));
    GET DIAGNOSTICS amount=ROW_COUNT;
    PERFORM access.check_version(pins IS NULL OR amount=cardinality(pins));
    UPDATE preparation.preparations SET latest_version=version WHERE preparation_id=pid;
    PERFORM preparation.note(pid,who,'freeze',note,jsonb_build_object('version_id',version,'members',amount));
    RETURN version;
END $$;

CREATE FUNCTION api.preparation_freeze(p_preparation uuid,p_request uuid,p_expected bigint,p_reason text,
    p_pins uuid[] DEFAULT NULL) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); pin uuid; prior jsonb;
    payload jsonb:=jsonb_build_array(p_expected,p_reason,p_pins);
BEGIN
    prior:=preparation.replayed(p_preparation,who,p_request,'freeze',payload);
    IF prior IS NOT NULL THEN RETURN (prior->>'version_id')::uuid; END IF;
    PERFORM access.check_version((SELECT revision=p_expected FROM preparation.preparations
        WHERE preparation_id=p_preparation));
    pin:=preparation.freeze(p_preparation,who,p_reason,p_pins);
    PERFORM preparation.remember(p_preparation,who,p_request,'freeze',payload,jsonb_build_object('version_id',pin));
    RETURN pin;
END $$;

CREATE FUNCTION preparation.check_pin(pid uuid,version uuid) RETURNS void
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT access.authorize(EXISTS(SELECT FROM preparation.versions
        WHERE preparation_id=pid AND version_id=version))
$$;

CREATE FUNCTION api.preparation_read(p_preparation uuid,p_version uuid DEFAULT NULL,
    p_limit integer DEFAULT 100,p_offset integer DEFAULT 0) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'read',false); result jsonb; rows jsonb;
BEGIN
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0,'invalid_page');
    IF p_version IS NOT NULL THEN PERFORM preparation.check_pin(p_preparation,p_version); END IF;
    SELECT to_jsonb(p)-'request_key' INTO result FROM preparation.preparations p WHERE p.preparation_id=p_preparation;
    SELECT coalesce(jsonb_agg(x.val ORDER BY x.key COLLATE "C"),'[]') INTO rows FROM (
        SELECT i.item_key AS key,jsonb_build_object('item_id',i.item_id,'key',i.item_key,'kind',i.kind,
            'item_version',v.item_version,'revision_id',v.revision_id,'state',v.state,'actor_id',v.actor_id,
            'source_id',i.source_id,'body',coalesce(v.draft,r.body),'entity_id',r.entity_id) AS val
        FROM preparation.items i LEFT JOIN preparation.members m ON m.version_id=p_version AND m.item_id=i.item_id
        JOIN preparation.item_versions v ON v.item_version=CASE WHEN p_version IS NULL THEN i.head ELSE m.item_version END
        LEFT JOIN cards.entity_revisions r USING(revision_id) WHERE i.preparation_id=p_preparation
        ORDER BY i.item_key COLLATE "C" LIMIT p_limit OFFSET p_offset
    ) x;
    RETURN result||jsonb_build_object('selected_version',p_version,'items',rows,
        'offset',p_offset,'limit',p_limit,'current_revision',result->'revision');
END $$;

CREATE FUNCTION api.preparation_history(p_preparation uuid,p_item uuid DEFAULT NULL,p_limit integer DEFAULT 100,
    p_offset integer DEFAULT 0) RETURNS SETOF jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM preparation.authorize(p_preparation,'read',false);
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0,'invalid_page');
    IF p_item IS NULL THEN
        RETURN QUERY SELECT to_jsonb(h) FROM preparation.history h WHERE preparation_id=p_preparation
            ORDER BY revision DESC LIMIT p_limit OFFSET p_offset;
    ELSE
        RETURN QUERY SELECT (to_jsonb(v)-'draft')||jsonb_build_object('body',preparation.body(v.item_version),
            'origins',coalesce((SELECT jsonb_object_agg(d.field,jsonb_build_object('mode',d.mode,
                'basis',d.basis,'actor',d.actor_id,'present',d.present,'decision_id',d.decision_id))
                FROM cards.value_decisions d WHERE d.revision_id=v.revision_id),'{}'))
            FROM preparation.item_versions v WHERE v.preparation_id=p_preparation AND v.item_id=p_item
            ORDER BY v.created_at DESC,v.item_version LIMIT p_limit OFFSET p_offset;
    END IF;
END $$;

CREATE FUNCTION api.preparation_compare(p_preparation uuid,p_old uuid,p_new uuid)
RETURNS TABLE(item_id uuid,before_version uuid,after_version uuid,outcome text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM preparation.authorize(p_preparation,'read',false);
    IF p_old IS NOT NULL THEN PERFORM preparation.check_pin(p_preparation,p_old); END IF;
    PERFORM preparation.check_pin(p_preparation,p_new);
    RETURN QUERY
        SELECT coalesce(a.item_id,b.item_id),a.item_version,b.item_version,CASE
            WHEN b.item_version IS NULL THEN 'missing'
            WHEN v.state IN ('partial','held','suspended') THEN v.state
            WHEN a.item_version IS NULL THEN 'added'
            WHEN a.item_version=b.item_version THEN 'unchanged' ELSE 'changed' END
        FROM (SELECT * FROM preparation.members WHERE version_id=p_old) a
        FULL JOIN (SELECT * FROM preparation.members WHERE version_id=p_new) b ON a.item_id=b.item_id
        LEFT JOIN preparation.item_versions v ON v.item_version=b.item_version
        ORDER BY coalesce(a.item_id,b.item_id);
END $$;

CREATE FUNCTION api.preparation_inputs(p_preparation uuid,p_run uuid DEFAULT NULL,p_limit integer DEFAULT 100,
    p_offset integer DEFAULT 0) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'read',false); result jsonb;
BEGIN
    PERFORM access.need('preparation',p_preparation,'evidence',false);
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0,'invalid_page');
    IF p_run IS NULL THEN
        SELECT jsonb_build_object('observations',coalesce((SELECT jsonb_agg(to_jsonb(x)) FROM (
            SELECT a.acquisition_id,a.source_id,a.acquired_at,a.edition,a.media_type,a.content_id,
                ARRAY(SELECT e.extraction_id FROM sources.extractions e WHERE e.acquisition_id=a.acquisition_id
                    ORDER BY e.created_at,e.extraction_id) AS extractions
            FROM preparation.acquisition_links l JOIN sources.acquisitions a USING(acquisition_id)
            WHERE l.preparation_id=p_preparation AND access.allowed(who,'source',a.source_id,'evidence')
                AND sources.available(a.acquisition_id)
            ORDER BY l.created_at DESC,l.acquisition_id LIMIT p_limit OFFSET p_offset) x),'[]'),
            'runs',coalesce((SELECT jsonb_agg(to_jsonb(x)) FROM (
                SELECT p.*,v.rules,v.version,r.code FROM preparation.processing_runs p
                JOIN preparation.recipe_versions v USING(recipe_version) JOIN preparation.recipes r USING(recipe_id)
                WHERE p.preparation_id=p_preparation ORDER BY p.created_at DESC,p.run_id LIMIT p_limit OFFSET p_offset
            ) x),'[]')) INTO result;
    ELSE
        PERFORM access.authorize(EXISTS(SELECT FROM preparation.processing_runs
            WHERE run_id=p_run AND preparation_id=p_preparation));
        SELECT jsonb_build_object('run_id',p_run,'records',coalesce(jsonb_agg(x.entry),'[]')) INTO result FROM (
            SELECT jsonb_build_object('record',to_jsonb(v),'key',r.record_key,'locator',to_jsonb(l),
                'subject',to_jsonb(n),'interpretation',to_jsonb(i),'proposal',to_jsonb(p),
                'assertions',coalesce((SELECT jsonb_agg(to_jsonb(a) ORDER BY a.field)
                    FROM preparation.assertions a WHERE a.locator_id=l.locator_id),'[]')) AS entry
            FROM preparation.record_versions v JOIN preparation.records r USING(record_id)
            JOIN preparation.locators l USING(record_version)
            JOIN preparation.normalized_subjects n USING(record_version)
            LEFT JOIN preparation.interpretations i USING(subject_id)
            LEFT JOIN preparation.proposals p USING(interpretation_id)
            WHERE v.run_id=p_run AND access.allowed(who,'source',r.source_id,'evidence')
                AND sources.available(l.acquisition_id)
            ORDER BY v.ordinal,v.record_id LIMIT p_limit OFFSET p_offset
        ) x;
    END IF;
    RETURN result;
END $$;

CREATE FUNCTION api.preparation_recovery_preview(p_preparation uuid,p_current uuid,p_origin uuid,p_fields text[])
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); target uuid; key uuid; before jsonb; original jsonb;
BEGIN
    SELECT i.item_id INTO target FROM preparation.items i JOIN preparation.item_versions v
        ON v.item_id=i.item_id WHERE i.preparation_id=p_preparation AND i.head=p_current AND v.item_version=p_origin;
    PERFORM access.check_version(FOUND);
    before:=preparation.body(p_current);
    original:=preparation.body(p_origin);
    PERFORM access.check_input(cardinality(p_fields) BETWEEN 1 AND 100 AND
        (SELECT count(DISTINCT f)=cardinality(p_fields) AND bool_and(before?f OR original?f)
            FROM unnest(p_fields) f),'invalid_recovery_fields');
    INSERT INTO preparation.recovery_previews(preparation_id,item_id,item_version,origin,fields,actor_id)
        VALUES(p_preparation,target,p_current,p_origin,p_fields,who) RETURNING preview_id INTO key;
    RETURN jsonb_build_object('preview_id',key,'item_id',target,'changes',(
        SELECT jsonb_object_agg(f,jsonb_build_object('present',before?f,'before',before->f,
            'restored_present',original?f,'after',original->f)) FROM unnest(p_fields) f));
END $$;

CREATE FUNCTION api.preparation_recover(p_preparation uuid,p_preview uuid,p_reason text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); plan preparation.recovery_previews;
    subject preparation.items; from_version preparation.item_versions; doc jsonb; output jsonb; f text;
BEGIN
    SELECT * INTO plan FROM preparation.recovery_previews WHERE preparation_id=p_preparation
        AND preview_id=p_preview AND actor_id=who FOR UPDATE;
    PERFORM access.authorize(FOUND);
    IF plan.result IS NOT NULL THEN
        PERFORM access.check_version(EXISTS(SELECT FROM preparation.item_versions WHERE item_version=plan.result
            AND reason=p_reason));
        RETURN (SELECT jsonb_build_object('item_version',plan.result,'revision_id',v.revision_id,
            'item_id',v.item_id,'state',v.state,'key',i.item_key)
            FROM preparation.item_versions v JOIN preparation.items i USING(item_id)
            WHERE v.item_version=plan.result AND v.reason=p_reason);
    END IF;
    SELECT * INTO subject FROM preparation.items WHERE item_id=plan.item_id;
    PERFORM access.check_version(subject.head=plan.item_version AND plan.expires_at>clock_timestamp());
    SELECT * INTO from_version FROM preparation.item_versions WHERE item_version=plan.origin;
    doc:=preparation.body(plan.item_version)-plan.fields;
    FOREACH f IN ARRAY plan.fields LOOP
        IF preparation.body(plan.origin)?f THEN
            doc:=doc||jsonb_build_object(f,preparation.body(plan.origin)->f);
        END IF;
    END LOOP;
    output:=preparation.write_item(p_preparation,who,jsonb_build_object('key',subject.item_key,'kind',subject.kind,
        'expected',subject.head,'state',CASE WHEN from_version.state='trash' THEN 'partial' ELSE from_version.state END,
        'body',doc),p_reason,'recovery',NULL,from_version.revision_id,plan.fields);
    UPDATE preparation.recovery_previews SET result=(output->>'item_version')::uuid WHERE preview_id=p_preview;
    INSERT INTO preparation.recovery_origins SELECT (output->>'item_version')::uuid,k,plan.origin
        FROM unnest(plan.fields) k;
    PERFORM preparation.note(p_preparation,who,'recovery',p_reason,output);
    RETURN output;
END $$;

-- Staging binds the producer's exact payload to the workspace revision.
-- Every operation which can affect confirmation takes the same row lock.
CREATE FUNCTION api.preparation_relate(p_preparation uuid,p_left uuid,p_right uuid,p_relation text,
    p_expected bigint,p_reason text) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); result uuid; n bigint;
BEGIN
    PERFORM access.check_version((SELECT revision=p_expected FROM preparation.preparations
        WHERE preparation_id=p_preparation));
    PERFORM access.check_input(p_left<>p_right AND (SELECT count(*)=2 FROM preparation.items
        WHERE preparation_id=p_preparation AND item_id IN (p_left,p_right) AND kind='service'),'invalid_pair');
    n:=preparation.note(p_preparation,who,'relation',p_reason,
        jsonb_build_object('left',p_left,'right',p_right,'relation',p_relation));
    INSERT INTO preparation.subject_links(preparation_id,left_item,right_item,relation,revision,actor_id,reason)
        VALUES(p_preparation,least(p_left,p_right),greatest(p_left,p_right),p_relation,n,who,p_reason)
        RETURNING link_id INTO result;
    RETURN result;
END $$;

CREATE FUNCTION api.preparation_relations(p_preparation uuid) RETURNS SETOF jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM preparation.authorize(p_preparation,'read',false);
    RETURN QUERY SELECT DISTINCT ON(left_item,right_item) to_jsonb(l) FROM preparation.subject_links l
        WHERE preparation_id=p_preparation ORDER BY left_item,right_item,revision DESC;
END $$;

CREATE FUNCTION preparation.sync_result(sync uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT to_jsonb(v)||jsonb_build_object('entries',coalesce(
        (SELECT jsonb_agg(to_jsonb(e)-'sync_version' ORDER BY e.item_key COLLATE "C")
        FROM preparation.sync_entries e WHERE e.sync_version=sync),'[]')) FROM preparation.sync_versions v
        WHERE v.sync_version=sync
$$;

CREATE FUNCTION api.sync_stage(p_preparation uuid,p_request uuid,p_batch jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); origin uuid;
    previewed jsonb; plan preparation.sync_plans; n bigint;
BEGIN
    PERFORM access.check_input(access.shape(p_batch,ARRAY['acquisition_id','run_id','complete','items'])
        AND jsonb_typeof(p_batch->'complete')='boolean' AND jsonb_typeof(p_batch->'items')='array'
        AND jsonb_array_length(p_batch->'items')<=50000 AND p_request IS NOT NULL,'invalid_sync_batch');
    PERFORM access.check_input(NOT EXISTS(SELECT FROM jsonb_array_elements(p_batch->'items') x
        WHERE NOT access.shape(x,ARRAY['key','kind','state','body'],ARRAY['decisions','shared_revision'])
        OR jsonb_typeof(x->'key')<>'string' OR NOT access.has_text(x->>'key')
        OR x->>'state'='trash') AND NOT EXISTS(SELECT FROM jsonb_array_elements(p_batch->'items') x
            GROUP BY x->>'key' HAVING count(*)>1),'invalid_sync_keys');
    origin:=preparation.require_acquisition(p_preparation,(p_batch->>'acquisition_id')::uuid,true);
    PERFORM access.authorize(EXISTS(SELECT FROM preparation.processing_runs r
        WHERE r.preparation_id=p_preparation AND r.run_id=(p_batch->>'run_id')::uuid));
    SELECT revision INTO n FROM preparation.preparations
        WHERE preparation_id=p_preparation AND intake_for IS NULL;
    PERFORM access.authorize(FOUND);
    SELECT * INTO plan FROM preparation.sync_plans s WHERE s.preparation_id=p_preparation
        AND s.actor_id=who AND s.request_key=p_request;
    IF FOUND THEN
        PERFORM access.check_version(plan.body=p_batch);
    ELSE
        WITH incoming AS (
            SELECT v->>'key' AS key,v FROM jsonb_array_elements(p_batch->'items') v
        ), working AS (
            SELECT i.item_key AS key,i.head,i.kind,i.manual,i.source_id,v.state,coalesce(v.draft,r.body) AS body
            FROM preparation.items i JOIN preparation.item_versions v ON v.item_version=i.head
            LEFT JOIN cards.entity_revisions r USING(revision_id) WHERE i.preparation_id=p_preparation
        )
        SELECT coalesce(jsonb_agg(jsonb_build_object('key',key,'expected',w.head,'action',
            CASE WHEN v IS NULL THEN 'missing'
                WHEN w.head IS NULL THEN 'add'
                WHEN w.manual OR w.source_id IS DISTINCT FROM origin OR w.kind IS DISTINCT FROM v->>'kind' THEN 'conflict'
                WHEN w.body=v->'body' AND w.state=v->>'state' AND NOT v?'decisions' THEN 'unchanged'
                ELSE 'change' END) ORDER BY key COLLATE "C"),'[]')
            INTO previewed FROM incoming FULL JOIN working w USING(key)
            WHERE v IS NOT NULL OR ((p_batch->>'complete')::boolean AND w.source_id=origin);
        INSERT INTO preparation.sync_plans(preparation_id,source_id,actor_id,request_key,revision,body,preview)
            VALUES(p_preparation,origin,who,p_request,n,p_batch,previewed) RETURNING * INTO plan;
    END IF;
    RETURN jsonb_build_object('token',plan.token,'entries',plan.preview,'revision',plan.revision,
        'expires_at',plan.expires_at);
END $$;

CREATE FUNCTION api.sync_confirm(p_preparation uuid,p_token uuid,p_keys text[] DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); plan preparation.sync_plans;
    edition preparation.sync_versions; picked text[]; delta record; state text; failure_code text; pin uuid;
    result jsonb; n bigint;
BEGIN
    SELECT * INTO plan FROM preparation.sync_plans
        WHERE token=p_token AND preparation_id=p_preparation AND actor_id=who;
    PERFORM access.authorize(FOUND);
    PERFORM preparation.require_acquisition(p_preparation,(plan.body->>'acquisition_id')::uuid,true);
    IF p_keys IS NOT NULL THEN
        picked:=ARRAY(SELECT DISTINCT k FROM unnest(p_keys) k ORDER BY k);
        PERFORM access.check_input(cardinality(picked)>0 AND array_position(picked,NULL) IS NULL
            AND NOT EXISTS(SELECT unnest(picked) EXCEPT SELECT x->>'key' FROM jsonb_array_elements(plan.preview) x),
            'invalid_selection');
    END IF;
    SELECT * INTO edition FROM preparation.sync_versions WHERE token=p_token;
    IF FOUND THEN
        PERFORM access.check_version(edition.selection IS NOT DISTINCT FROM picked);
        RETURN preparation.sync_result(edition.sync_version);
    END IF;
    SELECT revision INTO n FROM preparation.preparations WHERE preparation_id=p_preparation;
    PERFORM access.check_version(n=plan.revision AND plan.expires_at>clock_timestamp());
    INSERT INTO preparation.sync_versions(token,preparation_id,source_id,revision,actor_id,selection)
        VALUES(p_token,p_preparation,plan.source_id,n+1,who,picked) RETURNING * INTO edition;
    FOR delta IN
        SELECT x->>'key' AS key,x->>'action' AS action,x->'expected' AS expected,y AS payload
        FROM jsonb_array_elements(plan.preview) x LEFT JOIN jsonb_array_elements(plan.body->'items') y
        ON x->>'key'=y->>'key' ORDER BY x->>'key' COLLATE "C"
    LOOP
        state:=delta.action;
        failure_code:=NULL;
        pin:=(delta.expected#>>'{}')::uuid;
        IF picked IS NOT NULL AND NOT delta.key=ANY(picked) THEN
            state:='skipped';
        ELSIF state IN ('add','change') THEN
            BEGIN
                result:=preparation.write_item(p_preparation,who,
                    delta.payload||jsonb_build_object('expected',delta.expected),'source synchronization','sync',
                    plan.source_id);
                pin:=(result->>'item_version')::uuid;
                state:='applied';
            EXCEPTION WHEN data_exception OR integrity_constraint_violation THEN
                -- Only per-record input errors are recoverable. Permission,
                -- serialization and storage errors abort the entire command.
                state:='rejected';
                failure_code:=SQLSTATE;
            END;
        ELSIF state='conflict' THEN
            failure_code:='manual_or_foreign';
        ELSIF state='missing' THEN
            failure_code:='not_observed';
        END IF;
        INSERT INTO preparation.sync_entries VALUES(edition.sync_version,delta.key,pin,state,failure_code);
    END LOOP;
    PERFORM preparation.note(p_preparation,who,'sync','confirmed source version',
        jsonb_build_object('sync_version',edition.sync_version,'source_id',plan.source_id));
    RETURN preparation.sync_result(edition.sync_version);
END $$;

CREATE FUNCTION api.sync_history(p_preparation uuid,p_version uuid DEFAULT NULL,p_limit integer DEFAULT 50)
RETURNS SETOF jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM preparation.authorize(p_preparation,'read',false);
    PERFORM access.check_input(p_limit BETWEEN 1 AND 100,'invalid_page');
    RETURN QUERY SELECT preparation.sync_result(s.sync_version) FROM preparation.sync_versions s
        WHERE s.preparation_id=p_preparation AND (p_version IS NULL OR s.sync_version=p_version)
        ORDER BY s.revision DESC LIMIT p_limit;
END $$;

CREATE FUNCTION preparation.edition_receipt(pin uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT to_jsonb(e)||jsonb_build_object('members',(
        SELECT jsonb_agg(to_jsonb(m) ORDER BY m.ordinal) FROM preparation.edition_members m
        WHERE m.edition_id=pin)) FROM preparation.editions e WHERE e.edition_id=pin
$$;

CREATE FUNCTION api.edition_seal(p_preparation uuid,p_source uuid,p_delivery uuid,p_manifest jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'run'); edition preparation.editions;
    member jsonb; acquisition uuid; run uuid; position integer:=0; row_count bigint;
BEGIN
    PERFORM access.need('source',p_source,'evidence');
    PERFORM access.check_input(access.shape(p_manifest,ARRAY['scope','members'],
        ARRAY['source_date','source_version','scope_version','complete'])
        AND jsonb_typeof(p_manifest->'members')='array' AND jsonb_array_length(p_manifest->'members')>0,
        'invalid_edition_manifest');
    SELECT * INTO edition FROM preparation.editions WHERE preparation_id=p_preparation
        AND source_id=p_source AND delivery_id=p_delivery;
    IF FOUND THEN
        PERFORM access.check_version(edition.manifest=p_manifest);
        PERFORM preparation.require_acquisition(p_preparation,m.acquisition_id,true)
            FROM preparation.edition_members m WHERE m.edition_id=edition.edition_id;
        RETURN preparation.edition_receipt(edition.edition_id);
    END IF;
    INSERT INTO preparation.editions(preparation_id,source_id,delivery_id,manifest,actor_id)
        VALUES(p_preparation,p_source,p_delivery,p_manifest,who) RETURNING * INTO edition;
    FOR member IN SELECT * FROM cards.elements(p_manifest->'members',1000) LOOP
        position:=position+1;
        acquisition:=(member->>'acquisition_id')::uuid;
        run:=(member->>'run_id')::uuid;
        PERFORM access.authorize(preparation.require_acquisition(p_preparation,acquisition,true)=p_source);
        PERFORM access.check_input(access.shape(member,ARRAY['key','acquisition_id','run_id','count','sha256'])
            AND EXISTS(SELECT FROM sources.acquisitions a JOIN sources.contents c USING(content_id)
                WHERE a.acquisition_id=acquisition AND (a.edition->>'delivery')::uuid=p_delivery
                AND a.edition->>'member'=member->>'key' AND c.sha256=member->>'sha256'),'edition_pin_mismatch');
        SELECT count(*) INTO row_count FROM preparation.record_versions r
            JOIN preparation.acquisition_records x USING(record_version)
            WHERE r.preparation_id=p_preparation AND r.run_id=run AND x.acquisition_id=acquisition
            AND x.extraction_id IS NULL;
        PERFORM access.check_input(row_count>0 AND row_count=(member->>'count')::bigint,'edition_record_count');
        INSERT INTO preparation.edition_members(preparation_id,edition_id,member_key,ordinal,acquisition_id,run_id)
            VALUES(p_preparation,edition.edition_id,member->>'key',position,acquisition,run);
    END LOOP;
    PERFORM preparation.note(p_preparation,who,'edition','verified edition receipt',
        jsonb_build_object('edition_id',edition.edition_id,'delivery_id',p_delivery));
    RETURN preparation.edition_receipt(edition.edition_id);
END $$;

CREATE FUNCTION api.edition_receipts(p_preparation uuid,p_delivery uuid DEFAULT NULL)
RETURNS SETOF jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'read',false);
BEGIN
    PERFORM access.need('preparation',p_preparation,'evidence',false);
    RETURN QUERY SELECT preparation.edition_receipt(e.edition_id) FROM preparation.editions e
        WHERE e.preparation_id=p_preparation AND (p_delivery IS NULL OR e.delivery_id=p_delivery)
        AND access.allowed(who,'source',e.source_id,'evidence')
        AND NOT EXISTS(SELECT FROM preparation.edition_members m WHERE m.edition_id=e.edition_id
            AND NOT sources.available(m.acquisition_id)) ORDER BY e.received_at DESC,e.edition_id;
END $$;

CREATE FUNCTION api.edition_value(p_preparation uuid,p_edition uuid,p_member text,p_record text,p_path jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result record;
BEGIN
    PERFORM preparation.authorize(p_preparation,'read',false);
    SELECT l.*,v.literal INTO result FROM preparation.edition_members m
        JOIN preparation.acquisition_records x ON x.acquisition_id=m.acquisition_id AND x.extraction_id IS NULL
        JOIN preparation.record_versions v ON v.record_version=x.record_version AND v.run_id=m.run_id
        JOIN preparation.records r ON r.record_id=v.record_id
        JOIN preparation.locators l ON l.record_version=v.record_version AND l.acquisition_id=m.acquisition_id
        WHERE m.preparation_id=p_preparation AND m.edition_id=p_edition AND m.member_key=p_member
            AND r.record_key=p_record;
    PERFORM access.authorize(FOUND);
    PERFORM preparation.require_acquisition(p_preparation,result.acquisition_id,false);
    RETURN (to_jsonb(result)-'literal')||jsonb_build_object('selector',p_path,
        'value',preparation.resolve_path(result.literal,p_path));
END $$;

GRANT EXECUTE ON FUNCTION api.edition_seal,api.edition_receipts,api.edition_value TO egi_importer,egi_app_editor;

GRANT EXECUTE ON FUNCTION api.preparation_create,api.preparation_list,
    api.preparation_link,api.preparation_original,api.preparation_run,api.preparation_ingest,
    api.preparation_passage,api.preparation_freeze,api.preparation_read,api.preparation_relate,
    api.preparation_relations,api.preparation_history,api.preparation_compare,api.preparation_inputs,
    api.sync_history TO egi_importer,egi_app_editor;
GRANT EXECUTE ON FUNCTION api.preparation_save,api.preparation_trash,
    api.preparation_recovery_preview,api.preparation_recover TO egi_app_editor;
GRANT EXECUTE ON FUNCTION api.sync_stage,api.sync_confirm TO egi_importer;

COMMENT ON FUNCTION api.preparation_create IS 'Create or replay an empty preparation and grant its creator scoped capabilities.';
COMMENT ON FUNCTION api.preparation_list IS 'List live workspaces accessible to the verified caller, optionally including recoverable trash.';
COMMENT ON FUNCTION api.preparation_trash IS 'Trash or restore a managed ordinary workspace against an expected revision.';
COMMENT ON FUNCTION api.preparation_link IS 'Link a verified original under separate workspace and source evidence grants.';
COMMENT ON FUNCTION api.preparation_original IS 'Read an authorized original or exact named derivative from this workspace.';
COMMENT ON FUNCTION api.preparation_run IS 'Pin a recipe and parameters for an attributed run.';
COMMENT ON FUNCTION api.preparation_ingest IS 'Verify transient bytes, passages and assertions before storing observations and proposals.';
COMMENT ON FUNCTION api.preparation_passage IS 'Retrieve one authorized assertion with exact record, source and recipe context.';
COMMENT ON FUNCTION api.preparation_save IS 'Save an atomic batch of selected typed or partial items against exact heads.';
COMMENT ON FUNCTION api.preparation_freeze IS 'Pin the requested working versions, including non-service items.';
COMMENT ON FUNCTION api.preparation_read IS 'Page through a private workspace or one exact selection.';
COMMENT ON FUNCTION api.preparation_history IS 'Read attributed actions or the exact versions of one item.';
COMMENT ON FUNCTION api.preparation_compare IS 'Compare two frozen selections by stable item identity.';
COMMENT ON FUNCTION api.preparation_inputs IS 'Inspect authorized acquisitions and runs or exact observations and proposals.';
COMMENT ON FUNCTION api.preparation_recovery_preview IS 'Compare selected historical fields on the same item before restoration.';
COMMENT ON FUNCTION api.preparation_recover IS 'Create one new private version from a still-current preview.';
COMMENT ON FUNCTION api.preparation_relate IS 'Record a source-level pair decision against the expected revision.';
COMMENT ON FUNCTION api.preparation_relations IS 'List the latest scoped assertions about producer identity pairs.';
COMMENT ON FUNCTION api.sync_stage IS 'Stage an importer comparison of source keys and exact prior heads.';
COMMENT ON FUNCTION api.sync_confirm IS 'Confirm a live comparison once, recording individual input errors without discarding valid rows.';
COMMENT ON FUNCTION api.sync_history IS 'Inspect confirmed batches, retained discrepancies and selective retries.';
COMMENT ON FUNCTION api.edition_seal IS 'Pin verified parsed members and counts into one idempotent delivery receipt.';
COMMENT ON FUNCTION api.edition_receipts IS 'List complete receipts visible under current rights.';
COMMENT ON FUNCTION api.edition_value IS 'Resolve a typed JSON or CSV selector against the exact captured record.';
COMMENT ON TABLE preparation.preparations IS 'Flexible private container, possibly empty or limited to originals and partial records.';
COMMENT ON COLUMN preparation.preparations.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.preparations.title IS 'Human-readable workspace title.';
COMMENT ON COLUMN preparation.preparations.created_by IS 'Creating actor. The first invitation is issued by the administrator before an actor exists.';
COMMENT ON COLUMN preparation.preparations.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN preparation.preparations.request_key IS 'Caller-assigned retry identifier within the actor and target.';
COMMENT ON COLUMN preparation.preparations.revision IS 'Monotone workspace revision guarding confirmation.';
COMMENT ON COLUMN preparation.preparations.latest_version IS 'Last frozen selection. Null before the first freeze.';
COMMENT ON COLUMN preparation.preparations.intake_for IS 'Owning catalogue of the protected Segnalazioni workspace. Null for reusable workspaces.';
COMMENT ON COLUMN preparation.preparations.expires_at IS 'Absolute expiry, exclusive.';
COMMENT ON COLUMN preparation.preparations.trashed_at IS 'Time the workspace left normal use. Null while active.';
COMMENT ON COLUMN preparation.preparations.purged_at IS 'Time maintenance retired the workspace. Null while still recoverable.';
COMMENT ON TABLE preparation.requests IS 'Immutable request digests and receipts scoped to workspace and actor.';
COMMENT ON COLUMN preparation.requests.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.requests.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN preparation.requests.request_key IS 'Caller-assigned retry identifier within the actor and target.';
COMMENT ON COLUMN preparation.requests.operation IS 'Receipt type bound to the exact request digest.';
COMMENT ON COLUMN preparation.requests.digest IS 'SHA-256 of canonical JSONB text in UTF-8.';
COMMENT ON COLUMN preparation.requests.receipt IS 'Immutable result for an accepted request. Absent before completion.';
COMMENT ON COLUMN preparation.requests.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE preparation.history IS 'Attributed workspace events in revision order, without original documents.';
COMMENT ON COLUMN preparation.history.event_id IS 'Local sequence for ordering. Gaps are allowed.';
COMMENT ON COLUMN preparation.history.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.history.revision IS 'Monotone workspace revision guarding confirmation.';
COMMENT ON COLUMN preparation.history.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN preparation.history.action IS 'Recorded operation on the subject.';
COMMENT ON COLUMN preparation.history.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN preparation.history.details IS 'Additional event facts. Never store credentials.';
COMMENT ON COLUMN preparation.history.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE preparation.items IS 'Stable item and its working head. An item can precede a typed description.';
COMMENT ON COLUMN preparation.items.item_id IS 'Stable item within its preparation. May be absent for a whole-resource request.';
COMMENT ON COLUMN preparation.items.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.items.item_key IS 'Stable record key in this workspace. Preserve case and leading zeroes.';
COMMENT ON COLUMN preparation.items.kind IS 'Discriminator constrained to the supported kinds in this domain.';
COMMENT ON COLUMN preparation.items.head IS 'Currently selected immutable revision.';
COMMENT ON COLUMN preparation.items.source_id IS 'Registered origin of the material.';
COMMENT ON COLUMN preparation.items.manual IS 'True after a human or recovery change. A reload cannot replace it automatically.';
COMMENT ON TABLE preparation.item_versions IS 'One immutable work version, with a private draft or exact typed revision.';
COMMENT ON COLUMN preparation.item_versions.item_version IS 'Immutable exact version of a source item.';
COMMENT ON COLUMN preparation.item_versions.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.item_versions.item_id IS 'Stable item within its preparation. May be absent for a whole-resource request.';
COMMENT ON COLUMN preparation.item_versions.prior IS 'Preceding version, absent for a new identity.';
COMMENT ON COLUMN preparation.item_versions.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN preparation.item_versions.state IS 'Review state at this exact item version.';
COMMENT ON COLUMN preparation.item_versions.draft IS 'Private incomplete body. Null when a typed revision is present.';
COMMENT ON COLUMN preparation.item_versions.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN preparation.item_versions.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN preparation.item_versions.origin IS 'Operation that produced this version.';
COMMENT ON COLUMN preparation.item_versions.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE preparation.versions IS 'One frozen selection in the preparation history.';
COMMENT ON COLUMN preparation.versions.version_id IS 'Exact frozen selection of item versions within a workspace.';
COMMENT ON COLUMN preparation.versions.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.versions.revision IS 'Monotone workspace revision guarding confirmation.';
COMMENT ON COLUMN preparation.versions.prior IS 'Preceding version, absent for a new identity.';
COMMENT ON COLUMN preparation.versions.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN preparation.versions.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN preparation.versions.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE preparation.members IS 'One item version per item included in a frozen preparation version.';
COMMENT ON COLUMN preparation.members.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.members.version_id IS 'Exact frozen selection of item versions within a workspace.';
COMMENT ON COLUMN preparation.members.item_id IS 'Stable item within its preparation. May be absent for a whole-resource request.';
COMMENT ON COLUMN preparation.members.item_version IS 'Immutable exact version of a source item.';
COMMENT ON COLUMN preparation.members.ordinal IS 'One-based position in the ordered collection.';
COMMENT ON TABLE preparation.acquisition_links IS 'Authorized reuse of an original, independent of all other workspaces.';
COMMENT ON COLUMN preparation.acquisition_links.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.acquisition_links.acquisition_id IS 'Exact observation of an original, independent of byte identity.';
COMMENT ON COLUMN preparation.acquisition_links.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN preparation.acquisition_links.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE preparation.recipes IS 'Stable code for a reusable processing recipe.';
COMMENT ON COLUMN preparation.recipes.recipe_id IS 'Reusable recipe in one preparation.';
COMMENT ON COLUMN preparation.recipes.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.recipes.code IS 'Stable machine-readable code in this scope.';
COMMENT ON TABLE preparation.recipe_versions IS 'Frozen parsing, normalization and mapping rules.';
COMMENT ON COLUMN preparation.recipe_versions.recipe_version IS 'Exact recipe revision pinned by this run.';
COMMENT ON COLUMN preparation.recipe_versions.recipe_id IS 'Reusable recipe in one preparation.';
COMMENT ON COLUMN preparation.recipe_versions.version IS 'Caller-defined recipe revision label.';
COMMENT ON COLUMN preparation.recipe_versions.rules IS 'Immutable column mappings, transform rules and vocabulary pins.';
COMMENT ON COLUMN preparation.recipe_versions.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN preparation.recipe_versions.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE preparation.processing_runs IS 'Attributed execution of a pinned recipe with its exact parameters.';
COMMENT ON COLUMN preparation.processing_runs.run_id IS 'Attributed processing run.';
COMMENT ON COLUMN preparation.processing_runs.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.processing_runs.recipe_version IS 'Exact recipe revision pinned by this run.';
COMMENT ON COLUMN preparation.processing_runs.parameters IS 'Execution settings including the parser delimiter when used.';
COMMENT ON COLUMN preparation.processing_runs.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN preparation.processing_runs.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE preparation.records IS 'Stable producer record identity in a workspace.';
COMMENT ON COLUMN preparation.records.record_id IS 'Source record identity inside this preparation.';
COMMENT ON COLUMN preparation.records.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.records.source_id IS 'Registered origin of the material.';
COMMENT ON COLUMN preparation.records.record_key IS 'Stable producer row identifier in its source.';
COMMENT ON TABLE preparation.record_versions IS 'Observed raw value of one record within one run.';
COMMENT ON COLUMN preparation.record_versions.record_version IS 'Exact captured instance of a record.';
COMMENT ON COLUMN preparation.record_versions.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.record_versions.record_id IS 'Source record identity inside this preparation.';
COMMENT ON COLUMN preparation.record_versions.run_id IS 'Attributed processing run.';
COMMENT ON COLUMN preparation.record_versions.literal IS 'Source claim before interpretation or editorial correction.';
COMMENT ON COLUMN preparation.record_versions.ordinal IS 'One-based position in the ordered collection.';
COMMENT ON TABLE preparation.acquisition_records IS 'Exact original or named extraction used for an observation.';
COMMENT ON COLUMN preparation.acquisition_records.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.acquisition_records.acquisition_id IS 'Exact observation of an original, independent of byte identity.';
COMMENT ON COLUMN preparation.acquisition_records.extraction_id IS 'One immutable derived output. Omission selects the original where supported.';
COMMENT ON COLUMN preparation.acquisition_records.record_version IS 'Exact captured instance of a record.';
COMMENT ON TABLE preparation.locators IS 'A verified byte range and optional typed JSON path in the observed file.';
COMMENT ON COLUMN preparation.locators.locator_id IS 'Verifiable byte span in an exact original or extraction.';
COMMENT ON COLUMN preparation.locators.record_version IS 'Exact captured instance of a record.';
COMMENT ON COLUMN preparation.locators.acquisition_id IS 'Exact observation of an original, independent of byte identity.';
COMMENT ON COLUMN preparation.locators.start_byte IS 'Inclusive zero-based offset into the verified bytes.';
COMMENT ON COLUMN preparation.locators.end_byte IS 'Exclusive byte offset, never beyond the end of the file.';
COMMENT ON COLUMN preparation.locators.path IS 'Typed absolute JSON path with numeric array indices. Null for CSV or text.';
COMMENT ON COLUMN preparation.locators.quote IS 'Exact decoded excerpt, private to authorized evidence readers.';
COMMENT ON TABLE preparation.assertions IS 'One literal claim supported by a precise passage.';
COMMENT ON COLUMN preparation.assertions.assertion_id IS 'Documentary claim tied to a locator.';
COMMENT ON COLUMN preparation.assertions.locator_id IS 'Verifiable byte span in an exact original or extraction.';
COMMENT ON COLUMN preparation.assertions.field IS 'Field path within the described entity.';
COMMENT ON COLUMN preparation.assertions.literal IS 'Source claim before interpretation or editorial correction.';
COMMENT ON COLUMN preparation.assertions.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON TABLE preparation.normalized_subjects IS 'One normalized subject from a source record. No entity is implied.';
COMMENT ON COLUMN preparation.normalized_subjects.subject_id IS 'Local normalized subject identity for this observation.';
COMMENT ON COLUMN preparation.normalized_subjects.record_version IS 'Exact captured instance of a record.';
COMMENT ON COLUMN preparation.normalized_subjects.kind IS 'Discriminator constrained to the supported kinds in this domain.';
COMMENT ON COLUMN preparation.normalized_subjects.normalized IS 'Structured interpretation input independent of the original claim.';
COMMENT ON TABLE preparation.interpretations IS 'An attributed, version-specific reading of a normalized claim.';
COMMENT ON COLUMN preparation.interpretations.interpretation_id IS 'Attributed interpretation of one normalized subject.';
COMMENT ON COLUMN preparation.interpretations.run_id IS 'Attributed processing run.';
COMMENT ON COLUMN preparation.interpretations.subject_id IS 'Local normalized subject being interpreted.';
COMMENT ON COLUMN preparation.interpretations.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN preparation.interpretations.body IS 'Private interpretation with its mapping context.';
COMMENT ON COLUMN preparation.interpretations.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE preparation.proposals IS 'A selectable suggestion from an interpretation or authorized job.';
COMMENT ON COLUMN preparation.proposals.proposal_id IS 'Suggested change. Requires a separate accountable selection.';
COMMENT ON COLUMN preparation.proposals.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.proposals.interpretation_id IS 'Attributed interpretation of one normalized subject.';
COMMENT ON COLUMN preparation.proposals.job_id IS 'Durable AI job identity, absent for ordinary interpretations.';
COMMENT ON COLUMN preparation.proposals.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN preparation.proposals.body IS 'Untrusted candidate for explicit selection.';
COMMENT ON COLUMN preparation.proposals.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN preparation.proposals.selected_version IS 'Item version produced by selection. Null while unselected.';
COMMENT ON TABLE cards.value_decisions IS 'Field-level choice, including the basis for unchanged or recovered values.';
COMMENT ON COLUMN cards.value_decisions.decision_id IS 'Attributed field-level decision.';
COMMENT ON COLUMN cards.value_decisions.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN cards.value_decisions.field IS 'Field path within the described entity.';
COMMENT ON COLUMN cards.value_decisions.binding_id IS 'Service-to-location binding key. Null on a common service fact.';
COMMENT ON COLUMN cards.value_decisions.present IS 'False for an omitted field. JSON null remains a present value.';
COMMENT ON COLUMN cards.value_decisions.value IS 'Selected JSON value, SQL null only when absent.';
COMMENT ON COLUMN cards.value_decisions.mode IS 'Provenance of this choice including explicit clear, recovery and original authorship.';
COMMENT ON COLUMN cards.value_decisions.basis IS 'Prior or selected decision retaining exact lineage. Null for an independent value.';
COMMENT ON COLUMN cards.value_decisions.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN cards.value_decisions.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN cards.value_decisions.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE cards.value_evidence IS 'Original assertion or selected source item supporting or disputing a choice.';
COMMENT ON COLUMN cards.value_evidence.decision_id IS 'Attributed field-level decision.';
COMMENT ON COLUMN cards.value_evidence.assertion_id IS 'Documentary claim tied to a locator.';
COMMENT ON COLUMN cards.value_evidence.item_version IS 'Immutable exact version of a source item.';
COMMENT ON COLUMN cards.value_evidence.relationship IS 'Whether the source supported, contradicted or was explicitly ignored by this decision.';
COMMENT ON TABLE preparation.subject_links IS 'Attributed source link, separation or removal of a link between two service items.';
COMMENT ON COLUMN preparation.subject_links.link_id IS 'Identity of this source-pair decision.';
COMMENT ON COLUMN preparation.subject_links.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.subject_links.left_item IS 'First item in UUID order.';
COMMENT ON COLUMN preparation.subject_links.right_item IS 'Second item in UUID order.';
COMMENT ON COLUMN preparation.subject_links.relation IS 'Current assertion on the pair, independent of catalogue reconciliation.';
COMMENT ON COLUMN preparation.subject_links.revision IS 'Monotone workspace revision guarding confirmation.';
COMMENT ON COLUMN preparation.subject_links.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN preparation.subject_links.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN preparation.subject_links.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE preparation.sync_plans IS 'Time-limited importer comparison bound to the current workspace revision.';
COMMENT ON COLUMN preparation.sync_plans.token IS 'Random single-plan identifier bound to the authenticated actor and observed workspace revision.';
COMMENT ON COLUMN preparation.sync_plans.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.sync_plans.source_id IS 'Registered origin of the material.';
COMMENT ON COLUMN preparation.sync_plans.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN preparation.sync_plans.request_key IS 'Caller-assigned retry identifier within the actor and target.';
COMMENT ON COLUMN preparation.sync_plans.revision IS 'Monotone workspace revision guarding confirmation.';
COMMENT ON COLUMN preparation.sync_plans.body IS 'Original validated request for exact replay comparison.';
COMMENT ON COLUMN preparation.sync_plans.preview IS 'Exact predicted actions by producer key.';
COMMENT ON COLUMN preparation.sync_plans.expires_at IS 'Absolute expiry, exclusive.';
COMMENT ON TABLE preparation.sync_versions IS 'Confirmed source input and exact optional key selection.';
COMMENT ON COLUMN preparation.sync_versions.sync_version IS 'Confirmed source batch, including individual refusal outcomes.';
COMMENT ON COLUMN preparation.sync_versions.token IS 'Random single-plan identifier bound to the authenticated actor and observed workspace revision.';
COMMENT ON COLUMN preparation.sync_versions.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.sync_versions.source_id IS 'Registered origin of the material.';
COMMENT ON COLUMN preparation.sync_versions.revision IS 'Monotone workspace revision guarding confirmation.';
COMMENT ON COLUMN preparation.sync_versions.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN preparation.sync_versions.selection IS 'Producer keys selected for confirmation. Null includes the full plan.';
COMMENT ON COLUMN preparation.sync_versions.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE preparation.sync_entries IS 'Outcome for one producer key, including missing and rejected observations.';
COMMENT ON COLUMN preparation.sync_entries.sync_version IS 'Confirmed source batch, including individual refusal outcomes.';
COMMENT ON COLUMN preparation.sync_entries.item_key IS 'Stable record key in this workspace. Preserve case and leading zeroes.';
COMMENT ON COLUMN preparation.sync_entries.item_version IS 'Immutable exact version of a source item.';
COMMENT ON COLUMN preparation.sync_entries.status IS 'Current lifecycle state.';
COMMENT ON COLUMN preparation.sync_entries.failure IS 'Safe SQLSTATE or discrepancy code. Null for success.';
COMMENT ON TABLE preparation.recovery_previews IS 'Bounded field-level recovery comparison for one unchanged item head.';
COMMENT ON COLUMN preparation.recovery_previews.preview_id IS 'Time-limited same-item recovery handle for its creator.';
COMMENT ON COLUMN preparation.recovery_previews.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.recovery_previews.item_id IS 'Stable item within its preparation. May be absent for a whole-resource request.';
COMMENT ON COLUMN preparation.recovery_previews.item_version IS 'Immutable exact version of a source item.';
COMMENT ON COLUMN preparation.recovery_previews.origin IS 'Exact older version of the same item supplying the fields.';
COMMENT ON COLUMN preparation.recovery_previews.fields IS 'Top-level field names to restore, preserving absence and explicit clears.';
COMMENT ON COLUMN preparation.recovery_previews.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN preparation.recovery_previews.expires_at IS 'Absolute expiry, exclusive.';
COMMENT ON COLUMN preparation.recovery_previews.result IS 'New item version after successful recovery. Null until applied.';
COMMENT ON TABLE preparation.recovery_origins IS 'Historical item version supplying a selectively restored field.';
COMMENT ON COLUMN preparation.recovery_origins.item_version IS 'Immutable exact version of a source item.';
COMMENT ON COLUMN preparation.recovery_origins.field IS 'Field path within the described entity.';
COMMENT ON COLUMN preparation.recovery_origins.origin IS 'Item version that supplied this recovered field.';
COMMENT ON TABLE preparation.editions IS 'Complete receipt for a verified ordered delivery in one preparation.';
COMMENT ON COLUMN preparation.editions.edition_id IS 'Frozen structured delivery receipt.';
COMMENT ON COLUMN preparation.editions.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.editions.source_id IS 'Registered origin of the material.';
COMMENT ON COLUMN preparation.editions.delivery_id IS 'Producer retry identity, scoped by source and workspace.';
COMMENT ON COLUMN preparation.editions.manifest IS 'Declared delivery scope and ordered member pins including expected record counts.';
COMMENT ON COLUMN preparation.editions.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN preparation.editions.received_at IS 'Instant the database accepted the observation.';
COMMENT ON TABLE preparation.edition_members IS 'A parsed acquisition and exact index run within a delivery.';
COMMENT ON COLUMN preparation.edition_members.member_id IS 'Identity of one exact member in a frozen edition.';
COMMENT ON COLUMN preparation.edition_members.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN preparation.edition_members.edition_id IS 'Frozen structured delivery receipt.';
COMMENT ON COLUMN preparation.edition_members.member_key IS 'Original producer name within the edition.';
COMMENT ON COLUMN preparation.edition_members.ordinal IS 'One-based position in the ordered collection.';
COMMENT ON COLUMN preparation.edition_members.acquisition_id IS 'Exact observation of an original, independent of byte identity.';
COMMENT ON COLUMN preparation.edition_members.run_id IS 'Attributed processing run.';

COMMENT ON FUNCTION cards.decide IS 'Retain field-level selection and correction evidence for one editorial revision.';
COMMENT ON FUNCTION cards.fields IS 'Enumerate decision paths, including binding-specific facts, in an authored document.';
COMMENT ON FUNCTION preparation."freeze" IS 'Capture an ordered selection of exact item versions as a reusable preparation version.';
COMMENT ON FUNCTION preparation.assertion_source IS 'Resolve a source assertion in an authorized preparation and optionally verify access to evidence.';
COMMENT ON FUNCTION preparation.authorize IS 'Require a preparation capability and check the workspace lifecycle and requested scope.';
COMMENT ON FUNCTION preparation.body IS 'Return the saved description of an exact item version for comparison and recovery.';
COMMENT ON FUNCTION preparation.check_pin IS 'Require a pinned version to belong to the requested preparation.';
COMMENT ON FUNCTION preparation.create_private IS 'Allocate a private preparation, its scope and optional protected catalogue intake.';
COMMENT ON FUNCTION preparation.csv_fields IS 'Decode a source record while preserving quoted fields and delimiters.';
COMMENT ON FUNCTION preparation.edition_receipt IS 'Assemble the frozen membership of a confirmed structured delivery.';
COMMENT ON FUNCTION preparation.live IS 'Check that a workspace exists, is unexpired and has not been trashed or purged.';
COMMENT ON FUNCTION preparation.note IS 'Record an attributed preparation event and advance working state.';
COMMENT ON FUNCTION preparation.observe IS 'Store a versioned input record, verified locators, assertions and optional interpretation.';
COMMENT ON FUNCTION preparation.remember IS 'Save the committed result identity for a scoped idempotency key.';
COMMENT ON FUNCTION preparation.replayed IS 'Retrieve an exact previous command result or reject a conflicting use of its key.';
COMMENT ON FUNCTION preparation.require_acquisition IS 'Check direct membership, availability and any required evidence authorization for a linked capture.';
COMMENT ON FUNCTION preparation.resolve_path IS 'Resolve a field or array element from a retained structured record by its exact path.';
COMMENT ON FUNCTION preparation.sync_result IS 'Assemble confirmed per-key outcomes, including conflicts, omissions and failures.';
COMMENT ON FUNCTION preparation.write_item IS 'Apply a version-checked private item change while retaining its provenance and predecessor.';

COMMIT;
