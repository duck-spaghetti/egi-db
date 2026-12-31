CREATE OR REPLACE FUNCTION api.preparation_trash(p_preparation uuid,p_expected bigint,p_remove boolean,p_reason text)
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.need('preparation',p_preparation,'manage'); workspace preparation.preparations;
BEGIN
    SELECT * INTO workspace FROM preparation.preparations WHERE preparation_id=p_preparation FOR UPDATE;
    PERFORM access.authorize(workspace.intake_for IS NULL
        AND (workspace.expires_at IS NULL OR workspace.expires_at>clock_timestamp()));
    IF p_remove IS NULL AND workspace.purged_at IS NOT NULL AND workspace.revision=p_expected+1 THEN
        RETURN workspace.revision;
    END IF;
    PERFORM access.authorize(workspace.purged_at IS NULL
        AND (workspace.trashed_at IS NULL OR workspace.trashed_at>clock_timestamp()-interval '30 days'));
    PERFORM access.check_version(workspace.revision=p_expected
        AND (workspace.trashed_at IS NULL)=coalesce(p_remove,false));
    IF p_remove IS NULL THEN
        UPDATE preparation.preparations SET purged_at=clock_timestamp() WHERE preparation_id=p_preparation;
        RETURN preparation.note(p_preparation,who,'purge',p_reason,'{}');
    END IF;
    UPDATE preparation.preparations SET trashed_at=CASE WHEN p_remove THEN clock_timestamp() END
        WHERE preparation_id=p_preparation;
    RETURN preparation.note(p_preparation,who,CASE WHEN p_remove THEN 'trash' ELSE 'restore' END,p_reason,'{}');
END $$;
