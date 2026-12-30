BEGIN;
SELECT id,name,version,items FROM community.visible_releases LIMIT 0;
SELECT 1 / (EXISTS(SELECT FROM community.inboxes WHERE id='general'))::int;
SELECT 1 / (NOT has_table_privilege('egi_reader','community.reports','SELECT'))::int;
SELECT 1 / (NOT has_table_privilege('egi_reader','community.originals','SELECT'))::int;
ROLLBACK;
