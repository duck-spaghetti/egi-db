BEGIN;
DROP TRIGGER published_offering_redirect ON governance.published_heads;
DROP FUNCTION governance.check_offering_redirect(),governance.offering_destination(uuid),editorial.revision_body(uuid);
ALTER FUNCTION editorial.revision_body_before_offering_facts(uuid) RENAME TO revision_body;
GRANT EXECUTE ON FUNCTION editorial.revision_body(uuid) TO egi_editorial;
DELETE FROM governance.revision_extensions WHERE code='90_offering_facts';
DROP FUNCTION governance.save_offering_facts(uuid,uuid,text,jsonb,jsonb,text),editorial.disclose_offering_citation(uuid,uuid,integer,integer,boolean,text);
DROP TABLE data.offering_matches,data.offering_facts,editorial.offering_citations;
COMMIT;
