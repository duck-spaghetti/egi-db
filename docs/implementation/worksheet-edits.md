# Edition-backed worksheets (040, EGI-163)

An edition creates one worksheet row for each indexed data record. CSV header and physically blank records stay in the original member and retain their record numbers. An omitted offer can share another row’s source record. A row UUID identifies the editorial offer in this sheet. Each change to its cells, selection or state creates a UUID revision with the previous revision and actor. Paginating or reopening uses the original stable order.

## Read and edit

All operations below are in the preparation schema. The caller establishes an editorial session in the same transaction. The workspace owner or an editor can write. Workspace readers can read available editions, sheet pages and individual facts. The intake login has no worksheet privileges.

| Operation | Input and result |
| --- | --- |
| list_workspace_editions(workspace) | Lists authorized live receipts in editions, newest first. |
| read_worksheet(edition, offset, limit) | Returns total, mapping, mapping_version and rows. Limit 1–100. Each row includes row_id, head, member_id, index_id, record_no, cells, selected, state and proposals. |
| add_worksheet_row(edition, index, record_no, key) | Returns the additional row, initially unselected, under the specified data record. |
| save_worksheet_rows(workspace, changes, key) | Each change has row_id and expected_head plus cells, selected or state. Cells map a field name to an object with value and optional reason and locator_id. State is review or abandoned. Returns rows with exact committed heads. |
| preview_remap(workspace, mapping, selected_heads) | Returns proposed cells and current mapping_version. The original and current row revisions stay intact. |
| apply_remap(workspace, expected_mapping_version, selected_heads, mapping, key) | Accepts a fresh preview on the selected heads. Returns mapping_version and committed rows. Use SQL NULL for the first mapping. |

A mapping contains edition_id, index_id and fields. Each field selects a zero-based physical CSV column such as `{"column":2}` or a record-relative JSON path such as `{"relative_path":["courses",0,"hours"]}`. selected_heads is an object mapping each selected row UUID to its expected head UUID. Preview and apply return the complete post-remap cells for each selected row. When a target is removed or its selector no longer resolves, a generated cell disappears from that revision. A JSON property containing null still resolves to a cell with a null value. Passing `fields:{}` withdraws all generated cells from the selected rows. Manual cells retain their value, author and evidence. Previous heads and their source locators remain available within the edition’s lifetime. A consumer can compare the current and preview cell keys to show withdrawals. For a withdrawn field still listed in the requested mapping, the source value was missing on that row. A manual correction preserves its original_locator_id and original_value. Evidence entries record locator_id, value and role. The active locator_id identifies the most recent assertion. A disagreement with the active assertion sets conflict. A cited fact from another row of this edition survives abandonment of that row.

Writes serialize at the workspace lock. A stale head or mapping version rejects the transaction. Repeating a committed write with its key and identical parameters recovers the exact committed result after a fresh access and lifetime check. Receipts store opaque identifiers. Expiry makes the sheet, proposals, historical values and locators inaccessible; physical purge cascades through all of them.

## Development worker and application

read_worksheet_draft_source(workspace,row,expected_head,field) returns the redacted text for a selected mapped slot, locator_id, head and context_heads. For schedules it also projects the same row’s course. The application obtains the moderator’s explicit attestation before dispatch. Missing, superseded, abandoned or unselected slots return SQL NULL.

record_worksheet_proposals(workspace,key,proposals) receives objects with row_id, expected_head, field, value, locator_id and context_heads. The DB checks the target’s original locator against the frozen version. Per-field context can use `{"row UUID":{"head":"version UUID","fields":["course"]}}`. The receipt reports proposal_id and pending/stale for each validly addressed result. A context or target that changed makes its own proposal stale. A later edit to an independent field leaves the proposal usable. apply_worksheet_proposal(workspace,proposal_id,key) rechecks the dependencies, applies an explicitly accepted current value, and records its provenance. A different manual correction requires a reasoned worksheet edit. Replay returns the original receipt.

## Storage boundary

The implementation keeps edition-backed row and version IDs in worksheet_rows and worksheet_versions, linked to the edition’s index and record. The edition owns the retention cascade. Legacy preparation.inputs and item_versions have immutable text payloads and separate readers and retention. Their contracts continue to serve existing preparations. An admin handoff that must outlive private evidence needs an expressly authorized projection. A worksheet head identifies private editorial work and does not by itself authorize disclosure.

## Durable analysis request

After explicit moderator attestation, enqueue_worksheet_analysis(workspace,key,targets) freezes the eligible slots of one edition. Each ordered target contains row_id, head and field. A request can cover up to 100 distinct row/field pairs. An empty eligible subset returns a durable completed receipt with the abstention count. read_worksheet_analysis(workspace,key,targets) returns SQL NULL for a new request and its original response after collection. list_worksheet_analyses(workspace,edition) lists the current editor’s uncollected request keys, targets and states so another browser session can resume pending work.

The dedicated worker calls claim_worksheet_analysis() to receive job_id, lease and sources (text, fields, optional course). Claim rechecks the editor’s current access, edition lifetime and protected contacts. An expired five-minute lease can be reclaimed. The worker closes its own lease using finish_worksheet_analysis_job(job,lease,result). result carries candidates with slot, field, value, quote, start and end, plus catalogued diagnostics. Zero-based character spans address the redacted projection. Separate candidates can cite different spans of one physical cell. The accepted cell retains the chosen passage as support for a structured value. A superseded lease receives status superseded. The editor’s next authorized poll records the valid proposals and the result once. Whole-request replay also preserves provider failure, abstentions and per-slot diagnostics. Expiry removes the private queue record along with the worksheet.
