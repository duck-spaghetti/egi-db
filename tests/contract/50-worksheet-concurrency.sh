#!/bin/sh
# Two real sessions save the same head. Each request changes a different value.
set -eu
case "${PGHOST:-}:${PGDATABASE:-}" in /private/tmp/egi-resource-*/pg-*:egi_contract) ;; *) echo 'requires owned contract socket' >&2; exit 1;; esac
psql=${EGI_PSQL:?}
if [ "$("$psql" -XqAt -c "SELECT to_regclass('public.m1_race') IS NULL")" = t ]; then
 sh tests/contract/48-edition-concurrency.sh
fi
"$psql" -Xq -v ON_ERROR_STOP=1 <<'SQL'
CREATE TABLE public.m1_sheet_race AS SELECT r.id,r.head,m.wid FROM preparation.worksheet_rows r JOIN preparation.editions e ON e.id=r.edition_id
 JOIN public.m1_race m ON e.delivery_id=m.request ORDER BY r.display_order LIMIT 1;
GRANT SELECT ON public.m1_sheet_race TO egi_m1_editor;
SQL
save() {
 "$psql" -XqAt -v ON_ERROR_STOP=1 -v value="$1" <<'SQL'
BEGIN;
SET LOCAL SESSION AUTHORIZATION egi_m1_editor;
SELECT access.verify_session(encode(sha256(convert_to('m1-session','UTF8')),'hex'));
SELECT preparation.save_worksheet_rows(wid,jsonb_build_array(jsonb_build_object('row_id',id,'expected_head',head,'cells',
 jsonb_build_object('note',jsonb_build_object('value',:'value')))),gen_random_uuid()) FROM public.m1_sheet_race;
SELECT pg_sleep(0.1);
COMMIT;
SQL
}
race_logs=$(mktemp -d "${TMPDIR:-/private/tmp}/egi-m1-worksheet.XXXXXX")
trap 'rm -f -- "$race_logs/one" "$race_logs/two"; rmdir "$race_logs"' EXIT
save one >"$race_logs/one" 2>&1 & first=$!
save two >"$race_logs/two" 2>&1 & second=$!
a=0; b=0
wait "$first" || a=$?
wait "$second" || b=$?
if [ "$a" -eq 0 ] && [ "$b" -ne 0 ]; then loser=two
elif [ "$b" -eq 0 ] && [ "$a" -ne 0 ]; then loser=one
else echo 'expected exactly one committed edit' >&2; exit 1; fi
rg 'worksheet_head_conflict' "$race_logs/$loser" >/dev/null
"$psql" -XqAt -v ON_ERROR_STOP=1 <<'SQL'
SELECT 1/(count(*)=1)::int FROM preparation.worksheet_versions v JOIN public.m1_sheet_race race ON race.id=v.row_id AND race.head=v.parent;
SQL
