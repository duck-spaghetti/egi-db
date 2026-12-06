BEGIN;
-- Canonical identity metadata is not intentionally corrupted when reverting this repair.
SELECT 1;
COMMIT;
