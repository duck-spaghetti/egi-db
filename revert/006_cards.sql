-- Revert egi_catalogue:006_cards
-- requires: 005_references
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();

DROP TRIGGER one_subtype ON cards.entity_revisions;
ALTER TABLE i18n.content_units DROP CONSTRAINT wording_entity;
DROP FUNCTION
    cards.opening,
    cards.open_state,
    cards.schedule_set,
    cards.clock_changes,
    cards.civil_occurrences,
    cards.eligible,
    cards.closure,
    cards.save,
    cards.save_addresses,
    cards.save_locations,
    cards.require_reference,
    cards.capture_components,
    cards.hours,
    cards.elements,
    api.calendars,
    api.calendar_publish,
    cards.one_subtype;
DROP TABLE
    cards.exception_intervals,
    cards.schedule_exception_effects,
    cards.schedule_calendar_links,
    cards.schedule_intervals,
    cards.schedule_days,
    cards.schedules,
    cards.calendar_event_versions,
    cards.calendar_versions,
    cards.exception_calendars,
    cards.directions,
    cards.costs,
    cards.access_conditions,
    cards.offering_facts,
    cards.service_contact_links,
    cards.contact_entries,
    cards.components,
    cards.service_at_location,
    cards.addresses,
    cards.organization_links,
    i18n.revision_content_links,
    taxonomy.assignments,
    cards.service_languages,
    cards.revision_territories,
    cards.service_revisions,
    cards.location_revisions,
    cards.organization_revisions,
    cards.entity_revisions,
    cards.entities;
DROP SCHEMA cards;

COMMIT;
