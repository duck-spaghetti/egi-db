BEGIN;
DROP TRIGGER shared_site_publication ON governance.publications;
DROP FUNCTION editorial.check_site_publication(),editorial.correct_shared_site(uuid,uuid,uuid,jsonb,jsonb,text),
 editorial.site_impact(uuid),editorial.lookup_civic(text,text,text),editorial.verify_position(uuid,uuid,text,text,text);
DROP FUNCTION editorial.lookup_civic_points(text,text,text);
DROP TABLE editorial.shared_site_corrections,editorial.civic_positions;
DROP FUNCTION editorial.civic_key(text,text);
COMMIT;
