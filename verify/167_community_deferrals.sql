BEGIN;
SELECT finding,actor,deferred_at FROM community.deferrals LIMIT 0;
SELECT 1 / (NOT has_table_privilege('egi_reader','community.deferrals','SELECT'))::int;
ROLLBACK;
