#!/bin/sh
# Concurrent delivery from two actual sessions and a new session after commit.
set -eu
case "${PGHOST:-}:${PGDATABASE:-}" in /private/tmp/egi-resource-*/pg-*:egi_contract|/private/tmp/egi-resource-*/pg-*:egi_workbench|/private/tmp/egi-*:egi_contract) ;; *) echo 'requires disposable egi_contract socket' >&2; exit 1;; esac
psql=${EGI_PSQL:?}
"$psql" -Xq -v ON_ERROR_STOP=1 -f tests/contract/48-edition-concurrency.sql >/dev/null
deliver() {
 "$psql" -XqAt -v ON_ERROR_STOP=1 <<'SQL'
BEGIN;
SET LOCAL SESSION AUTHORIZATION egi_m1_editor;
SELECT access.verify_session(encode(sha256(convert_to('m1-session','UTF8')),'hex'));
SELECT preparation.register_edition(wid,request,manifest,bodies,indexes) FROM public.m1_race;
SELECT pg_sleep(0.15);
COMMIT;
SQL
}
deliver >/dev/null & first=$!
deliver >/dev/null & second=$!
wait "$first"
wait "$second"
deliver >/dev/null
"$psql" -XqAt -v ON_ERROR_STOP=1 <<'SQL'
SELECT 1/(count(*)=1)::int FROM preparation.editions e JOIN public.m1_race r ON e.delivery_id=r.request
 JOIN preparation.edition_work w ON w.edition_id=e.id;
SELECT 1/(count(*)=2)::int FROM preparation.edition_members m JOIN preparation.editions e ON m.edition_id=e.id
 JOIN public.m1_race r ON e.delivery_id=r.request;
SQL
