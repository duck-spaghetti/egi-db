# catalogue inventory

[All domains](README.md)


## Routine

- [`routine:catalogue.advance_simple(catalogue.adoptions,uuid,text)`](routine-catalogue-advance-simple-f0e2d2cc38.md)
- [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md)
- [`routine:catalogue.automated(uuid,uuid,uuid,text)`](routine-catalogue-automated-5e424dc598.md)
- [`routine:catalogue.check_machine(catalogue.adoptions,uuid,text)`](routine-catalogue-check-machine-cee818641b.md)
- [`routine:catalogue.compare(uuid,jsonb)`](routine-catalogue-compare-01ee8a08ae.md)
- [`routine:catalogue.corrected(uuid,uuid,uuid,jsonb,jsonb,uuid[],text)`](routine-catalogue-corrected-fec44733b7.md)
- [`routine:catalogue.coverage(uuid,uuid,uuid[])`](routine-catalogue-coverage-486cb13057.md)
- [`routine:catalogue.input_access(uuid,uuid,boolean)`](routine-catalogue-input-access-921899d9c9.md)
- [`routine:catalogue.install_group(uuid,uuid,uuid,uuid,uuid[],uuid[],text)`](routine-catalogue-install-group-1f2b69d619.md)
- [`routine:catalogue.intake_guard()`](routine-catalogue-intake-guard-792cc804c7.md)
- [`routine:catalogue.intake_ready(uuid,uuid)`](routine-catalogue-intake-ready-b0f2a29599.md)
- [`routine:catalogue.invalidate(uuid,boolean)`](routine-catalogue-invalidate-e61877c9b3.md)
- [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md)
- [`routine:catalogue.pairable(uuid[])`](routine-catalogue-pairable-71eb9f47ad.md)
- [`routine:catalogue.pending(uuid,uuid,uuid,uuid,boolean)`](routine-catalogue-pending-2d9ce4e06e.md)
- [`routine:catalogue.proposed(uuid)`](routine-catalogue-proposed-039e4d4933.md)
- [`routine:catalogue.record_withdrawal()`](routine-catalogue-record-withdrawal-2651de1870.md)
- [`routine:catalogue.refresh_requests(uuid)`](routine-catalogue-refresh-requests-3e1608131c.md)
- [`routine:catalogue.report_access(uuid,uuid,boolean)`](routine-catalogue-report-access-1abb09a723.md)
- [`routine:catalogue.report_log(catalogue.reports,uuid,uuid,text,text,jsonb)`](routine-catalogue-report-log-6e2a8e7c6e.md)
- [`routine:catalogue.route(catalogue.reports)`](routine-catalogue-route-dbf2a1f2be.md)
- [`routine:catalogue.route_new()`](routine-catalogue-route-new-ef7ea5434f.md)
- [`routine:catalogue.settle_comparison()`](routine-catalogue-settle-comparison-ed6f224118.md)
- [`routine:catalogue.signal_candidate()`](routine-catalogue-signal-candidate-13e8db23bc.md)
- [`routine:catalogue.signal_change()`](routine-catalogue-signal-change-ebcaff1d78.md)
- [`routine:catalogue.signal_gap()`](routine-catalogue-signal-gap-af1d18cdfd.md)
- [`routine:catalogue.stage_result(catalogue.adoptions)`](routine-catalogue-stage-result-b4619e3647.md)

## Schema

- [`schema:catalogue`](schema-catalogue.md)

## Sequence

- [`sequence:catalogue.assignments_assignment_id_seq`](sequence-catalogue-assignments-assignment-id-seq.md)
- [`sequence:catalogue.events_event_id_seq`](sequence-catalogue-events-event-id-seq.md)
- [`sequence:catalogue.verifications_sequence_seq`](sequence-catalogue-verifications-sequence-seq.md)

## Table

- [`table:catalogue.active_targets`](table-catalogue-active-targets.md)
- [`table:catalogue.adoption_members`](table-catalogue-adoption-members.md)
- [`table:catalogue.adoptions`](table-catalogue-adoptions.md)
- [`table:catalogue.assignments`](table-catalogue-assignments.md)
- [`table:catalogue.catalogues`](table-catalogue-catalogues.md)
- [`table:catalogue.configurations`](table-catalogue-configurations.md)
- [`table:catalogue.corrections`](table-catalogue-corrections.md)
- [`table:catalogue.decisions`](table-catalogue-decisions.md)
- [`table:catalogue.entries`](table-catalogue-entries.md)
- [`table:catalogue.events`](table-catalogue-events.md)
- [`table:catalogue.exclusions`](table-catalogue-exclusions.md)
- [`table:catalogue.identity_aliases`](table-catalogue-identity-aliases.md)
- [`table:catalogue.intake_settings`](table-catalogue-intake-settings.md)
- [`table:catalogue.language_priorities`](table-catalogue-language-priorities.md)
- [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md)
- [`table:catalogue.listings`](table-catalogue-listings.md)
- [`table:catalogue.match_candidates`](table-catalogue-match-candidates.md)
- [`table:catalogue.moderation_withdrawals`](table-catalogue-moderation-withdrawals.md)
- [`table:catalogue.offer_assignments`](table-catalogue-offer-assignments.md)
- [`table:catalogue.public_state`](table-catalogue-public-state.md)
- [`table:catalogue.reports`](table-catalogue-reports.md)
- [`table:catalogue.resolution_decisions`](table-catalogue-resolution-decisions.md)
- [`table:catalogue.resolution_members`](table-catalogue-resolution-members.md)
- [`table:catalogue.submissions`](table-catalogue-submissions.md)
- [`table:catalogue.support`](table-catalogue-support.md)
- [`table:catalogue.taxonomy_adoptions`](table-catalogue-taxonomy-adoptions.md)
- [`table:catalogue.territories`](table-catalogue-territories.md)
- [`table:catalogue.verifications`](table-catalogue-verifications.md)

## View

- [`view:catalogue.shared_entities`](view-catalogue-shared-entities.md)
