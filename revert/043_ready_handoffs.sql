BEGIN;
DROP TRIGGER guard_ready_row ON preparation.worksheet_rows;
DROP TRIGGER guard_ready_revision ON governance.working_heads;
DROP TRIGGER record_case_decision ON preparation.moderation_cases;
DROP FUNCTION editorial.reopen_ready_handoff(uuid,text),preparation.guard_ready_row(),preparation.guard_ready_revision(),preparation.record_moderation_decision(),
 preparation.moderation_rows(uuid,text,integer,integer),editorial.list_ready_handoffs(integer,integer),
 preparation.reopen_offering(uuid,uuid,uuid,text,uuid),preparation.mark_offering_ready(uuid,uuid,uuid,uuid,uuid,text,uuid),
 preparation.decide_moderation_case(uuid,uuid,uuid,uuid,text,text,text,text),
 preparation.bind_offering_review(uuid,uuid,uuid,uuid,uuid,uuid),preparation.check_review_version(uuid,uuid),
 preparation.lock_review_row(uuid,uuid,uuid);
DROP FUNCTION preparation.moderation_selection(uuid[]),preparation.review_rows(uuid,text,integer,integer,uuid[]);
DROP FUNCTION preparation.lock_review_selection(uuid[],uuid[]),preparation.row_cases(uuid,jsonb);
DROP TABLE editorial.current_ready,editorial.handoff_reopenings,editorial.ready_handoffs,preparation.moderation_decisions,
 preparation.moderation_cases,preparation.offering_reviews;
COMMIT;
