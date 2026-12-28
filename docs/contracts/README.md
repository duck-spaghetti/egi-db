# Database contract catalogue

These provider-owned contracts describe SQL behavior by migration family at source
base 34ce935. Function signatures, ACLs, transaction/version boundaries, retention
and rollback rules remain with their owner. This migration changes documentation
only; it does not claim installation on a retained database or repeat product tests.

Read [architecture](../architecture.md) for evolution, especially original single-place
aggregates versus the later owned-site extension. Read [development](../development.md)
for executing the declared checks and [recovery](../operations/structural-recovery.md)
for structural versus editorial operations.

## Canonical data and access

- [Revision operations — checkpoint #1–#4](operations.md)
- [Hours, calendars, territorial taxonomy and dynamic text — checkpoint #5–#9](directory.md)
- [Sync operations — 005_sync](sync.md)
- [Moderator access — 010](access.md)
- [Visitor contributions — 011](editorial.md)

## Preparations and evidence

- [Standalone Community workspace (166–167)](community-workspace.md)

- [Private Community preparations](preparations.md)
- [Community source registration and admission](community-sources.md)
- [Attributed Community submissions — 019 / EGI-105](community-submissions.md)
- [Community canonical acceptance](community-acceptance.md)
- [Literal source facts — 023 / EGI-114](preparation-source-facts.md)
- [Community reference resolution](reference-resolution.md)

## Jobs and workbench

- [Durable interpretation jobs and selected candidates](preparation-jobs.md)
- [Private interpretations (EGI-146)](workbench-interpretations.md)
- [Frozen workbench plans](workbench-plans.md)
- [Workbench execution and coverage (EGI-148)](workbench-coverage.md)
- [Private groups and partial application](workbench-groups.md)
- [Workbench source and interpreted context](workbench-context.md)
- [Scoped proposal readers and recovery (EGI-148/149)](workbench-proposals.md)

## Editions and worksheets

- [Community editions and anonymous single intake](edition-receipts.md)
- [Edition-backed worksheets (040, EGI-163)](worksheet-edits.md)

## Library and independent work

- [Preparation library and canonical identity](preparation-library.md)
- [Scoped library manual intake and native Foglio](library-intake.md)
- [Independent derived preparations](preparation-derivation.md)
- [Verified local preparation sessions](local-preparation-sessions.md)
- [Owned service sites](preparation-sites.md)
- [Owned item history and recovery kernel](preparation-history.md)

## Geography and reference addresses

- [Geographic evidence and decisions](geographic-reviews.md)
- [Rome ANNCSU reference catalogue](address-catalogue.md)

## Catalogue and publication references

- [Local catalogue readers — M2a](catalogue-reads.md)
- [Private site-aware catalogue reads](catalogue-sites.md)
- [Private catalogue summary compaction (B120)](catalogue-compaction.md)
- [Private Map projections (B121)](map-projections.md)
- [Private reports on viewed preparation versions — B114](private-item-reports.md)
- [Permanent publication contributors — M2a-P02](publication-contributors.md)

## Layered contracts and evidence

Early change descriptions retain their own scope; later linked extensions define
new capabilities without implying a rewrite of the original evidence. The active
plan includes their dependency order. Some tests intentionally target historical
providers to demonstrate absence/compatibility. Source/default selectors are not
proof of which schema is installed on a live target.

Dated observations and obsolete candidate-only progress extracted during this
migration live in [implementation evidence](../archive/implementation-evidence/README.md).
Remaining verification descriptions define seams or retain their original scope;
they are not fresh success claims. M2b and D08 remain deferred as documented in
the [guide map](../documentation-map.md).
