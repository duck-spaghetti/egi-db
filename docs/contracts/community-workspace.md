# Standalone Community workspace (166–167)

This optional local composition stores preparation bodies and their revision history,
originals keyed by digest, rules, the cost ledger, catalogue snapshots and a history
high-water mark. The operator reads the latest snapshot. The visitor application
uses only the active catalogue's explicit public version for release data and
projects a subset of its fields. The view itself contains private snapshot material.
Do not grant direct snapshot access to visitors.

A report has a unique receipt and a revision. PostGIS assigns it to all covering
catalogue inboxes, or the general inbox when none match. Relocation recalculates
assignments. Acceptance creates preparation material. Historical review decisions
and private corrections use external finding and service keys. A deferral is
reversible and does not apply a correction.

This schema does not replace [canonical acceptance](community-acceptance.md) or
[revision operations](operations.md). The trusted local application serializes
writes and owns the checks. No external login, production publication or canonical
migration is introduced. Use a dedicated test database for write tests.
Revert 167 before 166. Retained deferrals or retained workspace data block rollback.
