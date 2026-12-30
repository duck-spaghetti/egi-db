-- A reviewer can keep the service after the last input is detached.
-- The two-session test reopens this report during the next activation.
\ir helpers.sql
\set historical false
\set direct false
\set editor fixture_editor
\set reader fixture_map
\set submitter fixture_submitter
\set slug detached-report
\ir retained-report.sql
SELECT pg_temp.assert_true((SELECT count(*)=2 AND bool_and(d.mode='authored' AND d.basis IS NOT NULL)
    FROM catalogue.release_entries e JOIN cards.value_decisions d USING(revision_id)
    WHERE e.release_id=:'active' AND d.present),'reasoned retention keeps both decision bases');
