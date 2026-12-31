-- Time server execution independently of connection setup. The first call
-- is reported separately from a warm series in the same backend.
-- Nine intervening calls allow cached and generic plans to stabilize.
CREATE FUNCTION pg_temp.measure(label text, statement text, samples int DEFAULT 120)
RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE started timestamptz; durations double precision[] := '{}';
 elapsed double precision; first_ms double precision; i int; result record;
BEGIN
 FOR i IN 0..(samples+9) LOOP
  started := clock_timestamp();
  EXECUTE statement INTO result;
  IF result IS NULL THEN RAISE EXCEPTION 'No result for %',label; END IF;
  elapsed := extract(epoch FROM clock_timestamp()-started) * 1000;
  IF i=0 THEN first_ms:=elapsed; ELSIF i>=10 THEN durations:=array_append(durations,elapsed); END IF;
 END LOOP;
 RETURN (SELECT jsonb_build_object('case',label,'first_ms',first_ms,'n',samples,
    'median_ms',percentile_cont(0.5) WITHIN GROUP (ORDER BY d),
    'p95_ms',percentile_disc(0.95) WITHIN GROUP (ORDER BY d)) FROM unnest(durations) AS t(d));
END $$;
