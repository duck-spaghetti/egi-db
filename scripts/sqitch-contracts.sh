#!/bin/sh
# This runner is called only from sqitch_disposable.py with a socket it owns.
set -eu
test "$PGDATABASE" = egi_contract
test -f "$PGHOST/resource.json"
test "$("$EGI_PSQL" -XAt -c "SELECT current_setting('data_directory') WHERE inet_server_addr() IS NULL")" = "$PGHOST/data"
"$EGI_SQITCH" --version
deploy() {
  "$EGI_SQITCH" deploy --verify --db-client "$EGI_PSQL" "$@" db:pg:egi_contract
}
verify() {
  "$EGI_SQITCH" verify --db-client "$EGI_PSQL" "$@" db:pg:egi_contract
}
contract() {
  "$EGI_PSQL" -Xq -v ON_ERROR_STOP=1 -f "$1"
}

# Stop at an intermediate registry state and prove a new process resumes it.
deploy --to 002_access
verify --to 002_access
if [ "$EGI_VERIFY_PHASE" = contracts ]; then
  # Force a real transaction failure at the next change, then resume.
  "$EGI_PSQL" -XAt -v ON_ERROR_STOP=1 -c 'CREATE SCHEMA transports'
  if interruption=$(deploy --to 003_transports 2>&1); then
    echo 'Unexpectedly installed into an occupied schema' >&2
    exit 1
  fi
  printf '%s\n' "$interruption" | grep -q transports || { echo "$interruption" >&2; exit 1; }
  test "$("$EGI_PSQL" -XAt -c 'SELECT count(*) FROM sqitch.changes')" = 2
  "$EGI_PSQL" -XAt -v ON_ERROR_STOP=1 -c 'DROP SCHEMA transports'
  verify --to 002_access
fi
deploy --to 013_operations
test "$("$EGI_PSQL" -XAt -c "SELECT to_regprocedure('api.adapter_baseline()') IS NULL")" = t
deploy
verify
contract tests/contract/00-clean.sql
case "${EGI_VERIFY_PHASE:?Owned verification phase required}" in
  contracts) ;;
  revert-redeploy)
    "$EGI_SQITCH" revert -y --db-client "$EGI_PSQL" db:pg:egi_contract
    deploy
    verify
    contract tests/contract/00-clean.sql
    ;;
  *) echo 'Unknown verification phase' >&2; exit 1 ;;
esac
for file in tests/contract/[0-9][0-9]-*.sql; do
  if [ "$file" != tests/contract/00-clean.sql ]; then contract "$file"; fi
done
"$EGI_PYTHON" tests/clients/baseline.py sqitch
"$EGI_PYTHON" tests/clients/examples.py
"$EGI_PYTHON" tests/clients/trial.py
"$EGI_PYTHON" tests/clients/transport.py
"$EGI_PYTHON" tests/clients/races.py
"$EGI_PYTHON" tests/clients/recovery.py
contract tests/contract/coverage.sql

# A refused first step must leave both registry and application rows unchanged.
state() {
  "$EGI_PSQL" -XAt -v ON_ERROR_STOP=1 -c \
    "SELECT (SELECT array_agg(change_id ORDER BY change_id) FROM sqitch.changes),
            (SELECT array_agg(version_key ORDER BY version_key) FROM transports.versions);"
}
before=$(state)
if refusal=$("$EGI_SQITCH" revert -y --db-client "$EGI_PSQL" db:pg:egi_contract 2>&1); then
  echo 'Unexpectedly reverted populated provider' >&2
  exit 1
fi
printf '%s\n' "$refusal" | grep -q retained_data || { echo "$refusal" >&2; exit 1; }
test "$before" = "$(state)"
verify
echo 'PASS registry, versioned readers and populated refusal'
