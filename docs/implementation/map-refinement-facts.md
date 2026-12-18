# Typed Map refinement facts — EGI-278

Migration 122 extends the private Map stream with optional `refinement` objects
at the logical row and each explicit site. It does not alter source assertions,
service values, publication writers or the existing public directory API.

`conditions` contains only declared audience conditions, retaining their literal
label, explicit code/scope and uncertainty. `costs` carries state/amount/currency
and scope without editorial prose. `schedules` carries structured operating facts,
timezones, validity, appointment/uncertainty and intervals, without source quotations
or debug references. Absence and explicit empty arrays remain distinguishable;
site-specific arrays replace inherited common arrays, including `[]`.

Plain-root trial reads project the minimal facts before materialization, once per
root/binding. Derived reads use the existing owned site envelope. Zero-binding rows
retain their common refinement facts. No browser detail request per card is needed.

Published facts come only from the actual published service revision. Common cost,
released recipient terms, protected public weekly-hour rows, current canonical
opening and published calendar events are separate from typed site overrides.
A specific schedule replaces common canonical hours/calendar/opening, including
an empty schedule override. Unpublished working edits do not affect these facts.

The helpers are not executable by ordinary app roles; only the existing authorized
Map stream can expose them, under the same coherent catalogue snapshot. Deployment
invalidates that snapshot. Revert restores the previous stream functions and removes
the helpers; it deletes no retained report/source/service data.

Verification uses the existing owned PostgreSQL catalogue fixture with explicit
multi-site overrides, missing facts, stale snapshot, permission denial and
revert/redeploy. Populated published-site verification exercises the real Map stream
and existing B101 HTTP projection. See `test_map_refinement_native.py` and the
extended published-site contract test. Native full-suite prerequisites remain
explicit; a configured or mocked check is not a passing native integration result.

With `EGI_APP_SOURCE` selected, the refinement native fixture also consumes the
actual protected Map job through the app's B101 sessions/CSRF and chunk transport,
checks specific populated/empty facts and confirms the same ordinary-catalogue
identities. Same-context refinement preferences pass through the real transition
route. All data and session writes remain inside the owned socket-only fixture.

Published refinement also retains the stable operational state and all service
schedule identities, timezone, validity and completeness, including schedules without
day rows. This prevents a consumer from treating two eligible schedules as one or
ignoring a declared operational closure. Site schedule overrides clear the inherited
canonical schedule metadata as well as hours/events. Canonical conflict, advisory and
uninterpreted-calendar semantics remain unknown rather than arbitrary event order.
