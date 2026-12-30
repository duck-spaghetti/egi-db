# Acquisition and extraction contract

This additive contract extends [object archive](object-archive.md). Existing
130–133 functions, CM aliases and legacy bytes retain their semantics. No
historical bytes are migrated. Library preparation and workspace identifiers
belong to distinct authorities and are never interchangeable.

## SQL interface

Library mutations use the archive writer and the current library edit grant.
Library reads use the library authorization contract. Workspace calls use
the verified editorial session and current workspace policy. For workspace
acquisition and extraction mutations, execution through `egi_editorial` also
requires the login to be a member of `egi_archive_writer`. The
[workspace writer check](../../deploy/135_workspace_archive.sql) enforces
this in addition to edit access. Internal helpers have no public grants.

| Function | Result |
| --- | --- |
| evidence_archive.begin_acquisition(pid uuid, request_key uuid, metadata jsonb) | intent uuid |
| evidence_archive.complete_acquisition(intent_id uuid, original_ref jsonb) | acquisition receipt |
| evidence_archive.request_extraction(pid uuid, acquisition_id uuid, request_key uuid, recipe jsonb) | intent state |
| evidence_archive.complete_extraction(intent_id uuid, extraction_ref jsonb) | extraction receipt |
| preparation.begin_acquisition(wid uuid, expected_revision bigint, request_key uuid, metadata jsonb) | intent uuid |
| preparation.complete_acquisition(intent_id uuid, original_ref jsonb) | receipt with input or edition member identity |
| preparation.request_extraction(wid uuid, acquisition_id uuid, expected_revision bigint, request_key uuid, recipe jsonb) | intent state |
| preparation.complete_extraction(intent_id uuid, extraction_ref jsonb) | extraction receipt |
| preparation.read_acquisition(wid uuid, acquisition_id uuid) | authorized internal original descriptor and metadata |
| preparation.prepare_archived_input(wid uuid, input_id uuid, original bytea) | existing eligible, redacted job input |

The caller commits intent before object I/O and finalizes in a new transaction.
Finalize resolves actor, scope and expected revision from intent and checks
current permissions. Request keys are scoped to actor, authority and operation.
Identical requests return the existing intent or receipt. Different parameters
conflict, including on completed operations. A failed extraction retains its
attempt history. A new request key retries from the same acquisition. A completed
request replays its receipt without another upload.

## Data

Metadata is a closed object with kind (text or edition_member), domain,
resource, sha256, byte_length, media_type, acquired_at, source_id and provenance.
Nullable source_id and acquired_at preserve unknown values. Provenance carries
the existing trusted source attestations. Edition metadata additionally carries
format, encoding, delivery and member identity. No caller-supplied storage
locator is accepted in metadata. Scope and domain are resolved server-side.

An object descriptor contains region, bucket, key, sha256, size and
media_type. Only trusted writers submit verified descriptors. The descriptor
must match the intent digest, length and media type. Receipts contain
acquisition_id, operation_id, content_id, sha256, byte_length, media_type,
status and the authorized input/member identity where applicable. Extraction
receipts additionally contain extraction_id, method, version and configuration.
Recipes contain method, version and configuration; input identity and digest
are frozen from the acquisition. An extraction never requires a prior output.
Intent state contains operation_id, acquisition_id, status and a nullable receipt.
Acquisitions transition pending to complete or failed. Extraction attempts
transition pending to running to complete or failed. Failure records accept
only safe codes for storage, integrity, authorization and parsing failures.
No raw exception or payload is stored as a failure code.

Input and edition readiness requires successful extraction and existing
validation. An acquired member alone cannot make a delivery ready. Existing
legacy inputs remain readable from their recorded backend. An explicit
original read never chooses a derivative. Transient bytes for job preparation
must match the registered original digest and pass existing eligibility,
attestation, redaction and locator policy. They are not persisted again.

## Errors and HTTP

SQLSTATE 42501 means denied, P0002 unavailable, 40001 revision or request
conflict, 22023 invalid structure and 22000 integrity mismatch. HTTP maps
these to the existing non-disclosing 403/404, 409, 422 and safe integrity error
respectively. Storage unavailability is 503. No SQL or storage details escape.

Under the preparation router, POST input returns 201 with the existing receipt
and storage {acquisition_id, acquisition_status, extraction_status,
extraction_id?}. GET input returns 200 with identical original bytes. POST
editions returns 201 only when ready. Semantic parsing failure returns 422 with
the existing code and record number where applicable and storage complete/failed.
Transport, size and unsupported format fail before acquisition. GET edition
receipt returns 200 with durable state. GET acquisition original returns 200
after authorization even without extraction. POST acquisition extractions
accepts only request_key and expected_revision, returning 201 on completion
and 200 on replay. Pending or failed extraction blocks interpretation with 409
extraction_not_ready. No endpoint accepts a storage key or arbitrary recipe.

## Recovery

Registry version 2 contains suppressed_acquisitions, revoked_grants,
disabled_actors and workspace_policies. Each policy contains workspace_id,
owner_actor_id, typed grants, suppressed acquisitions, inputs and editions,
expiry information and policy revision. Collections are canonically ordered.
Every workspace in the manifest requires exactly one policy. Missing,
duplicate, pending or stale policy closes the restore gate. Version 1 is
sufficient only for manifests without workspace links. Backup includes
acquisitions without outputs and failed attempts. Existing retention, holds,
uses and suppression decisions remain in force. No new deletion is authorized.

## State operations and consumers

Both authorities expose `flow_status(intent_id)`, `start_extraction(intent_id)`
and `fail_extraction(intent_id, code)` in their respective schemas. Status
returns operation_id, status and a nullable receipt. Finalization stores the
verified descriptor internally and rejects a different descriptor on replay.
Only the initiating actor can finalize an intent. Workspace finalization and
reads recheck authorization. The current workspace revision is checked before
new operations and finalization.

The importer owns object verification and separate transactions. The Community
HTTP layer owns session authentication, fixed recipes and parser selection.
The worker uses the existing job contract and rechecks the policy digest.
Recovery applies the current secondary registry under a lease before opening
the database. The application cannot supply storage locators or SQL.

Changes 134–139 are additive. The SQL contract tests cover replay conflicts,
verified citations, edition facts and authorization. The local native harness
also exercises concurrent sessions, HTTP and encrypted recovery.

## Review corrections

Change 139 extends only `validate_payload_v1`; the schema 3 and 2 dispatch
wrappers remain in place. Its revert restores the original v1 validator.
Archived job eligibility checks current acquisition availability at request,
dispatch and result settlement. An unavailable input prevents dispatch and
cancels result application while allowing usage settlement.
