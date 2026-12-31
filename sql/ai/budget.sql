CREATE FUNCTION api.ai_configure(p_expected uuid,p_version text,p_model text,p_limits jsonb,p_enabled boolean)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.machine(); pin uuid;
BEGIN
    PERFORM access.require_write();
    PERFORM access.check_input(access.shape(p_limits,ARRAY['max_input','max_output','input_rate','output_rate',
        'cached_rate']) AND NOT EXISTS(SELECT FROM jsonb_each(p_limits)
        WHERE jsonb_typeof(value)<>'number' OR value::text !~ '^[0-9]+$'),'invalid_rates');
    PERFORM pg_advisory_xact_lock(708,1);
    PERFORM access.check_version((SELECT configuration_id FROM ai.settings) IS NOT DISTINCT FROM p_expected);
    INSERT INTO ai.configurations(version,model,max_input,max_output,input_rate,output_rate,cached_rate,actor_id)
        VALUES(p_version,p_model,(p_limits->>'max_input')::int,(p_limits->>'max_output')::int,
            (p_limits->>'input_rate')::bigint,(p_limits->>'output_rate')::bigint,(p_limits->>'cached_rate')::bigint,who)
        RETURNING configuration_id INTO pin;
    INSERT INTO ai.settings(singleton,configuration_id,enabled) VALUES(true,pin,p_enabled)
        ON CONFLICT(singleton) DO UPDATE SET configuration_id=excluded.configuration_id,
            enabled=excluded.enabled,changed_at=clock_timestamp();
    INSERT INTO ai.events(actor_id,action,configuration_id)
        VALUES(who,CASE WHEN p_enabled THEN 'enabled' ELSE 'disabled' END,pin);
    RETURN pin;
END $$;

CREATE FUNCTION ai.worker() RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.require_write();
    PERFORM access.authorize(access.member('egi_ai_worker') AND NOT EXISTS(SELECT FROM pg_roles
        WHERE rolname LIKE 'egi\_%' ESCAPE '\' AND rolname NOT IN ('egi_ai_worker',session_user)
        AND pg_has_role(session_user,oid,'MEMBER')));
    RETURN access.machine();
END $$;

CREATE FUNCTION ai.cost(config ai.configurations,inputs integer,outputs integer,cached integer) RETURNS bigint
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT ceil(((inputs-cached)::numeric*config.input_rate+outputs::numeric*config.output_rate
        +cached::numeric*config.cached_rate)/1000000)::bigint
$$;

CREATE FUNCTION api.ai_budget() RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE period date:=date_trunc('month',statement_timestamp() AT TIME ZONE 'UTC')::date;
BEGIN
    PERFORM access.actor();
    RETURN jsonb_build_object('month',period,'unit','micro-USD','ceiling',10000000,
        'reserved',coalesce((SELECT reserved FROM ai.budget_periods WHERE month=period),0),
        'committed',coalesce((SELECT committed FROM ai.budget_periods WHERE month=period),0),
        'active',(SELECT to_jsonb(c)-'actor_id' FROM ai.settings s JOIN ai.configurations c USING(configuration_id)
            WHERE s.enabled));
END $$;
