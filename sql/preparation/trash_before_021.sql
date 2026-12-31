CREATE OR REPLACE FUNCTION api.preparation_trash(p_preparation uuid,p_expected bigint,p_remove boolean,p_reason text)
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.need('preparation',p_preparation,'manage'); workspace preparation.preparations;
BEGIN
    SELECT * INTO workspace FROM preparation.preparations WHERE preparation_id=p_preparation FOR UPDATE;
    PERFORM access.authorize(workspace.intake_for IS NULL AND workspace.purged_at IS NULL
        AND (workspace.expires_at IS NULL OR workspace.expires_at>clock_timestamp())
        AND (workspace.trashed_at IS NULL OR workspace.trashed_at>clock_timestamp()-interval '30 days'));
    PERFORM access.check_version(workspace.revision=p_expected AND (workspace.trashed_at IS NULL)=p_remove);
    UPDATE preparation.preparations SET trashed_at=CASE WHEN p_remove THEN clock_timestamp() END
        WHERE preparation_id=p_preparation;
    RETURN preparation.note(p_preparation,who,CASE WHEN p_remove THEN 'trash' ELSE 'restore' END,p_reason,'{}');
END $$;
