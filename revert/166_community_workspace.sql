BEGIN;
DO $$ BEGIN
 IF EXISTS(SELECT FROM community.preparations) OR EXISTS(SELECT FROM community.reports)
 OR EXISTS(SELECT FROM community.releases) OR EXISTS(SELECT FROM community.decisions)
 OR EXISTS(SELECT FROM community.originals) OR EXISTS(SELECT FROM community.ledger)
 OR EXISTS(SELECT FROM community.catalogues) OR EXISTS(SELECT FROM community.corrections)
 OR EXISTS(SELECT FROM community.rules) THEN RAISE EXCEPTION 'retained_workspace'; END IF;
END $$;
DROP VIEW community.visible_releases;
DROP TABLE community.assignments,community.reports,community.inboxes,community.catalogues,
 community.ledger,community.pins,community.releases,community.rules,community.history,community.originals,
 community.preparations,community.corrections,community.decisions;
DROP FUNCTION community.route_report(),community.new_inbox();
DROP SCHEMA community;
COMMIT;
