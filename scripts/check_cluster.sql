-- Preflight before installing in a new database. Explicit paths also
-- reveal non-inheriting grants and mixed profiles, without inferring
-- membership from superuser privilege.
\set ON_ERROR_STOP on
BEGIN READ ONLY;
WITH RECURSIVE memberships(member,roleid) AS (
    SELECT member,roleid FROM pg_auth_members
    UNION
    SELECT m.member,a.roleid FROM memberships m JOIN pg_auth_members a ON a.member=m.roleid
)
SELECT l.rolname AS login,l.oid AS login_oid,
    array_agg(g.rolname ORDER BY g.rolname) AS profiles
FROM memberships m JOIN pg_roles l ON l.oid=m.member JOIN pg_roles g ON g.oid=m.roleid
WHERE l.rolcanlogin AND g.rolname ~ '^egi_' AND NOT g.rolcanlogin
GROUP BY l.rolname,l.oid ORDER BY l.rolname;
ROLLBACK;
