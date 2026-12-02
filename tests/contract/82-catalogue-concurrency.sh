#!/bin/sh
# Two independent activations use the same expected head on the owned native fixture.
set -eu
case "${PGHOST:-}:${PGDATABASE:-}" in
 /private/tmp/egi-resource-*/pg-*:egi_contract) ;;
 *) echo 'requires owned catalogue contract socket' >&2; exit 1 ;;
esac
EGI_CATALOGUE_LOGS=$(mktemp -d /private/tmp/egi-catalogue-race.XXXXXX)
trap 'case "$EGI_CATALOGUE_LOGS" in /private/tmp/egi-catalogue-race.*) rm -rf -- "$EGI_CATALOGUE_LOGS" ;; esac' EXIT HUP INT TERM
"${EGI_PSQL:?}" -X -q -v ON_ERROR_STOP=1 -f tests/contract/82-catalogue-concurrency.sql > "$EGI_CATALOGUE_LOGS/setup.log"
for EGI_CATALOGUE_CANDIDATE in a b; do
 "${EGI_PSQL}" -X -q -v ON_ERROR_STOP=1 -v VERBOSITY=verbose -v candidate="$EGI_CATALOGUE_CANDIDATE" > "$EGI_CATALOGUE_LOGS/$EGI_CATALOGUE_CANDIDATE.log" 2>&1 <<'SQL' &
BEGIN;
SET LOCAL ROLE egi_catalog_writer;
SELECT address_catalog.activate(:"candidate",original) FROM public.egi_catalogue_race;
SELECT pg_sleep(1);
COMMIT;
SQL
 if [ "$EGI_CATALOGUE_CANDIDATE" = a ]; then EGI_CATALOGUE_A=$!; else EGI_CATALOGUE_B=$!; fi
done
# While the activation is uncommitted, an independent reader still sees the prior snapshot.
"${EGI_PSQL}" -X -q -v ON_ERROR_STOP=1 <<'SQL'
DO $$ BEGIN
 IF (address_catalog.status()->>'snapshot_id')::uuid<>(SELECT original FROM public.egi_catalogue_race) THEN
  RAISE EXCEPTION 'reader_saw_uncommitted_catalogue';
 END IF;
END $$;
SQL
EGI_CATALOGUE_A_STATUS=0
EGI_CATALOGUE_B_STATUS=0
wait "$EGI_CATALOGUE_A" || EGI_CATALOGUE_A_STATUS=$?
wait "$EGI_CATALOGUE_B" || EGI_CATALOGUE_B_STATUS=$?
if [ "$EGI_CATALOGUE_A_STATUS" = 0 ] && [ "$EGI_CATALOGUE_B_STATUS" != 0 ]; then EGI_CATALOGUE_LOSER=b
elif [ "$EGI_CATALOGUE_B_STATUS" = 0 ] && [ "$EGI_CATALOGUE_A_STATUS" != 0 ]; then EGI_CATALOGUE_LOSER=a
else cat "$EGI_CATALOGUE_LOGS/a.log" "$EGI_CATALOGUE_LOGS/b.log" >&2; exit 1
fi
rg '40001.*catalogue_activation_changed' "$EGI_CATALOGUE_LOGS/$EGI_CATALOGUE_LOSER.log" > /dev/null
"${EGI_PSQL}" -X -q -v ON_ERROR_STOP=1 <<'SQL'
DO $$ BEGIN
 IF (SELECT count(*) FROM address_catalog.snapshots WHERE sealed)<>2 THEN RAISE EXCEPTION 'two_catalogue_successors'; END IF;
END $$;
DROP TABLE public.egi_catalogue_race;
SQL
printf '%s\n' 'PASS: catalogue readers retain prior release; competing activations have one winner and one stale-head failure.'
