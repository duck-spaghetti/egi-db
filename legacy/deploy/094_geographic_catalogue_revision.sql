-- Transactional MVCC identity for current geographic catalogue projections.
BEGIN;
CREATE TABLE editorial.geographic_catalogue_clock (
 singleton boolean PRIMARY KEY DEFAULT true CHECK(singleton),
 revision uuid NOT NULL DEFAULT gen_random_uuid()
);
INSERT INTO editorial.geographic_catalogue_clock DEFAULT VALUES;
REVOKE ALL ON TABLE editorial.geographic_catalogue_clock FROM PUBLIC,egi_writer,egi_editorial,egi_retention,egi_preparation_worker;

CREATE FUNCTION editorial.advance_geographic_catalogue_revision() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 -- A real row update participates in MVCC/rollback and serializes writers.
 -- Sequence reservations and transaction start order are not commit identities.
 UPDATE editorial.geographic_catalogue_clock SET revision=gen_random_uuid() WHERE singleton;
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='geographic_revision_unavailable'; END IF;
 RETURN NULL;
END $$;
REVOKE ALL ON FUNCTION editorial.advance_geographic_catalogue_revision() FROM PUBLIC,egi_writer,egi_editorial;
CREATE TRIGGER geographic_reviews_catalogue_revision AFTER INSERT OR UPDATE OR DELETE OR TRUNCATE
 ON editorial.geographic_reviews FOR EACH STATEMENT EXECUTE FUNCTION editorial.advance_geographic_catalogue_revision();
CREATE TRIGGER geographic_decisions_catalogue_revision AFTER INSERT OR UPDATE OR DELETE OR TRUNCATE
 ON editorial.geographic_decisions FOR EACH STATEMENT EXECUTE FUNCTION editorial.advance_geographic_catalogue_revision();
CREATE TRIGGER geographic_applications_catalogue_revision AFTER INSERT OR UPDATE OR DELETE OR TRUNCATE
 ON editorial.geographic_applications FOR EACH STATEMENT EXECUTE FUNCTION editorial.advance_geographic_catalogue_revision();
CREATE TRIGGER civic_positions_catalogue_revision AFTER INSERT OR UPDATE OR DELETE OR TRUNCATE
 ON editorial.civic_positions FOR EACH STATEMENT EXECUTE FUNCTION editorial.advance_geographic_catalogue_revision();

CREATE FUNCTION editorial.geographic_catalogue_revision() RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid; allowed boolean; result text;
BEGIN
 -- B101 is an independently delivered provider, not a second login in A's plan.
 IF to_regprocedure('editorial.local_operator_actor()') IS NULL OR
    to_regclass('editorial.local_request_context') IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='local_session_provider_unavailable'; END IF;
 EXECUTE 'SELECT editorial.local_operator_actor()' INTO actor;
 EXECUTE $query$SELECT EXISTS(
  SELECT FROM editorial.local_request_context c
  JOIN editorial.local_sessions s ON s.token_hash=c.token_hash
  JOIN editorial.local_operator o ON o.actor_id=s.actor_id
  WHERE c.transaction_id=pg_current_xact_id_if_assigned()
   AND c.purpose IN ('library','catalogue','geography') AND s.actor_id=$1
   AND o.database_role=session_user AND o.instance_id=s.instance_id AND o.epoch=s.epoch
   AND s.expires_at>clock_timestamp())$query$ INTO allowed USING actor;
 IF NOT coalesce(allowed,false) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='local_session_required'; END IF;
 SELECT revision::text INTO result FROM editorial.geographic_catalogue_clock WHERE singleton;
 IF result IS NULL THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='geographic_revision_unavailable'; END IF;
 RETURN result;
END $$;
REVOKE ALL ON FUNCTION editorial.geographic_catalogue_revision() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.geographic_catalogue_revision() TO egi_writer;
COMMIT;
