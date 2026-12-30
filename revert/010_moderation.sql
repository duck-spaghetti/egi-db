-- Revert egi_catalogue:010_moderation
-- requires: 008_ai
-- requires: 009_catalogue
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();

DROP TRIGGER route_report ON catalogue.reports;
DROP TRIGGER reviewed_intake ON catalogue.adoption_members;
DROP TRIGGER changed_support ON preparation.item_versions;
DROP TRIGGER sync_discrepancy ON preparation.sync_entries;
DROP TRIGGER new_comparison ON catalogue.match_candidates;
DROP TRIGGER settle_adoption ON catalogue.adoptions;
DROP TRIGGER apply_withdrawal ON catalogue.listings;
DROP FUNCTION
    api.service_area,
    api.position_impacts,
    api.position_review,
    api.position_observe,
    geo.require_job,
    api.position_request,
    geo.current_target,
    api.withdrawal_status,
    api.reinstate_listing,
    api.withdraw_listing,
    catalogue.record_withdrawal,
    api.verify_listing,
    catalogue.settle_comparison,
    catalogue.signal_candidate,
    catalogue.signal_gap,
    catalogue.signal_change,
    catalogue.intake_guard,
    catalogue.intake_ready,
    api.report_action,
    api.report_relocate,
    catalogue.report_log,
    api.report_detail,
    api.report_inbox,
    catalogue.report_access,
    api.report_submit,
    catalogue.visible,
    catalogue.identity_group,
    api.intake_setting,
    catalogue.route_new,
    catalogue.route,
    geo.point,
    catalogue.invalidate;
DROP TABLE
    geo.service_coverage,
    geo.reviews,
    geo.geocoding_cache,
    geo.observations,
    geo.position_jobs,
    catalogue.public_state,
    catalogue.moderation_withdrawals,
    catalogue.verifications,
    catalogue.active_targets,
    catalogue.corrections,
    catalogue.decisions,
    catalogue.assignments,
    catalogue.entries,
    catalogue.submissions,
    catalogue.reports,
    catalogue.intake_settings;

COMMIT;
