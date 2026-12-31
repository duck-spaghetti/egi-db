CREATE OR REPLACE FUNCTION api.adapter_baseline()
RETURNS TABLE(project text, terminal_change text, change_id text)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE
    profile name := access.login_group(session_user);
    installed text[];
    -- Ordered names and IDs from sqitch plan --format oneline.
    expected constant text[] := ARRAY[
        '001_platform:4b22b4022ec2c864c45c3fe81f8456ed9026bc62',
        '002_access:fd15fea426222843bc828e6c768e3441ccdcf0de',
        '003_transports:4dee046b580543967c1cd54b6a9990701ab77619',
        '004_sources:85c194b12778c7f5942db582b6091fbceeb859d9',
        '005_references:39f933d35810749f23fd6f99803adba20c4d2d48',
        '006_cards:0c001a7a0a86344b13aaf96d1c1499d33323a622',
        '007_preparation:236093d95db85f96d16866efe059ef13e8cef5b9',
        '008_ai:1d2e65f70aa5408203b29bdf728ec86cea22b385',
        '009_catalogue:5d940ee56b565efb81b2e8eeef8c2c9405e1b224',
        '010_moderation:9e5e374e60d4493060365886abb4bbb72d9af07c',
        '011_publication:8dba188d9789af4060d6858631cc5f002dcc2c81',
        '012_readers:b78aca069d399ca8aa92d7e6e9fcb7cd88aee94e',
        '013_operations:f1fcd8a47744063aab99694b707fab4a65bfd1c0',
        '014_adapter_baseline:6cb9cee01d76ee50eef7bd652f1a796a69cbf3b6',
        '015_recovery_attestation:9826cd93100baf9eb43b7cbc0e5559cb6c0e49eb',
        '016_visitor_contributions:1d3502181654b935a7c12d9d74713369f36e1748',
        '017_review_fixes:ad9ae9e16250894b8fe54c94eefd75ec04107a27',
        '018_editorial_safeguards:d047d404b86bc34dc0c9aaa15a6657201a48bea5',
        '019_editorial_lineage:f0675aac175556a72c318a6de4999ab9df89b8af',
        '020_retained_decisions:4d472cb80eb825efc35ae5030dea3bd6b4de8e5c',
        '021_preparation_purge:2aac7ffe6c3095d423b3f14806472863a7a1351f'];
BEGIN
    IF EXISTS(SELECT FROM access.restore_gate WHERE opened_at IS NULL) THEN
        -- An expired attempt still needs preflight for same-owner renewal.
        PERFORM access.authorize(current_setting('transaction_read_only')='on'
            AND profile='egi_evidence_backup');
        PERFORM access.authorize(EXISTS(
            SELECT FROM access.restore_gate g JOIN sources.restore_attempts t USING(nonce,backup_id)
            WHERE g.opened_at IS NULL AND t.completed_at IS NULL
                AND t.actor_id=sources.recovery_identity()));
    ELSE
        PERFORM access.authorize(access.member(profile));
        IF profile NOT IN ('egi_session_broker','egi_app_editor') THEN
            PERFORM access.machine();
        END IF;
    END IF;
    IF to_regclass('sqitch.changes') IS NULL THEN
        RAISE EXCEPTION 'adapter_registry_missing' USING ERRCODE='55000';
    END IF;
    SELECT array_agg(c.change || ':' || c.change_id ORDER BY c.committed_at)
        INTO installed FROM sqitch.changes c WHERE c.project='egi_catalogue';
    IF coalesce(cardinality(installed),0)<cardinality(expected) THEN
        RAISE EXCEPTION 'adapter_baseline_incomplete' USING ERRCODE='55000';
    END IF;
    IF installed IS DISTINCT FROM expected THEN
        RAISE EXCEPTION 'adapter_baseline_incompatible' USING ERRCODE='0A000';
    END IF;
    -- The unchanged machine, broker and reader ABI stays on its existing provider contract.
    IF profile='egi_app_editor' THEN
        RETURN QUERY SELECT 'egi_catalogue'::text,'021_preparation_purge'::text,
            split_part(expected[cardinality(expected)],':',2);
    ELSE
        RETURN QUERY SELECT 'egi_catalogue'::text,'020_retained_decisions'::text,
            split_part(expected[cardinality(expected)-1],':',2);
    END IF;
END $$;
