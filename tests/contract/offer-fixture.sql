-- Synthetic private drafts have no importer receipt. The sync path must
-- fail closed without an applied plan, even in a fixture.
-- Construct pinned examples in real account scopes. Use the import contract
-- in the cross-catalogue journey for end-to-end acquisition and provenance.
\ir helpers.sql
CREATE OR REPLACE FUNCTION pg_temp.offer(pid uuid,who uuid,k text,doc jsonb,stage text DEFAULT 'ready',
    method text DEFAULT 'intake')
RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE result jsonb; pin uuid;
BEGIN
    SELECT head INTO pin FROM preparation.items WHERE preparation_id=pid AND item_key=k;
    result:=preparation.write_item(pid,who,jsonb_build_object('key',k,'expected',pin,'kind','service',
        'body',doc,'state',stage),'Synthetic setup',method);
    PERFORM preparation.note(pid,who,'setup','Synthetic example',result);
    RETURN result;
END $$;
SELECT actor_id AS admin FROM access.accounts WHERE login_name='testadmin' \gset
