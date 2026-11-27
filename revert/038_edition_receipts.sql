BEGIN;
DO $$ BEGIN IF EXISTS(SELECT FROM preparation.editions) THEN RAISE EXCEPTION 'retained_editions_exist'; END IF; END $$;
DROP FUNCTION preparation.purge_trash();
ALTER FUNCTION preparation.purge_trash_before_editions() RENAME TO purge_trash;
GRANT EXECUTE ON FUNCTION preparation.purge_trash() TO egi_retention;
DROP FUNCTION preparation.list_workspace_editions(uuid),preparation.read_edition_fact(uuid), preparation.resolve_edition_fact(uuid,uuid,int,jsonb),
 preparation.read_edition_member(uuid,uuid),preparation.read_edition_receipt(uuid,uuid),
 preparation.register_edition(uuid,uuid,jsonb,bytea[],jsonb),preparation.csv_values(text,text),
 preparation.json_at(jsonb,jsonb),preparation.edition_receipt(preparation.editions),preparation.authorize_edition(uuid,boolean);
DROP TABLE preparation.edition_work,preparation.fact_locators,preparation.edition_records,
 preparation.record_indexes,preparation.edition_members,preparation.editions;
COMMIT;
