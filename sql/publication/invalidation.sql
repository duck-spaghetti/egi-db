CREATE FUNCTION catalogue.track_public_change() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    INSERT INTO catalogue.public_changes(catalogue_id,public_sequence,policy_version,active_release)
        VALUES(NEW.catalogue_id,NEW.public_sequence,NEW.policy_version,NEW.active_release);
    RETURN NULL;
END $$;
CREATE TRIGGER public_change AFTER UPDATE OF public_sequence ON catalogue.catalogues
    FOR EACH ROW WHEN(NEW.public_sequence<>OLD.public_sequence) EXECUTE FUNCTION catalogue.track_public_change();

CREATE FUNCTION catalogue.translation_changed() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF EXISTS(SELECT FROM catalogue.catalogues WHERE catalogue_id=NEW.catalogue_id) THEN
        PERFORM catalogue.log(NEW.catalogue_id,(SELECT actor_id FROM i18n.translation_publications
            WHERE publication_id=NEW.publication_id),'translation','New translation selected',
            jsonb_build_object('publication_id',NEW.publication_id));
    END IF;
    RETURN NULL;
END $$;
CREATE TRIGGER preview_translation AFTER INSERT OR UPDATE ON i18n.translation_heads
    FOR EACH ROW EXECUTE FUNCTION catalogue.translation_changed();

CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.releases
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.release_inputs
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.release_entries
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.release_dependencies
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.release_aliases
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.release_translations
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.release_positions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.release_coverage
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.release_approvals
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.activations
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON catalogue.public_changes
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
