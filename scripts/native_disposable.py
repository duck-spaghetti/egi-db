"""Verify plan SQL and contracts on an owned PostgreSQL cluster without Sqitch claims."""
import os
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
from devtools_source import source
from plan import current_changes, plan_changes
source(ROOT)
from devchecks.resources import OwnedCluster, ResourceRun, PrerequisiteError


def verify():
    """Deploy/verify/revert/redeploy and run discovered contracts on private sockets."""
    binary = Path(os.environ.get("EGI_PG_BIN", "/Library/PostgreSQL/18/bin"))
    version = subprocess.check_output([binary / "postgres", "--version"], text=True)
    if not version.startswith("postgres (PostgreSQL) 18."):
        raise RuntimeError("Selected PostgreSQL18 prerequisite unavailable")
    names = plan_changes(ROOT)
    (ROOT / ".local").mkdir(exist_ok=True)
    (ROOT / ".local/native-last.log").write_text("")
    # Concurrency fixtures commit data; schema reversion must use a clean target.
    for phase in ("contracts", "revert-redeploy"):
        with OwnedCluster(ROOT, binary, 65432, 'egi_contract') as owned:
            data = owned.data
            environment = {**owned.environment, 'EGI_PSQL': str(binary / 'psql')}
            with (ROOT / ".local/native-last.log").open("a") as log:
                log.write("PHASE " + phase + "\n"); log.flush()
                def command(*args):
                    """Execute only the selected binaries against this owned fixture environment."""
                    subprocess.run([str(item) for item in args], env=environment, cwd=ROOT,
                                   stdout=log, stderr=subprocess.STDOUT, timeout=180, check=True)

                identity = subprocess.check_output([binary / "psql", "-XAt", "-c",
                    "SELECT current_database()||'|'||current_setting('data_directory')||'|'||COALESCE(inet_server_addr()::text,'socket')"],
                    env=environment, text=True).strip()
                if identity != "egi_contract|" + str(data) + "|socket":
                    raise RuntimeError("Owned fixture identity mismatch")
                log.write(identity + "\n"); log.flush()

                def sql(path):
                    """Apply one actual owning plan/contract file with failure-on-error."""
                    command(binary / "psql", "-X", "-v", "ON_ERROR_STOP=1", "-f", path)

                def contracts():
                    """Discover SQL and concurrent checks once, excluding the cleanup from test order."""
                    sql(ROOT / "tests/contract/00-clean.sql")
                    for path in sorted((ROOT / "tests/contract").glob("[0-9][0-9]*-*.sql"),
                                       key=lambda path: (int(path.name.split("-", 1)[0]), path.name)):
                        if path.name != "00-clean.sql" and not path.with_suffix(".sh").is_file():
                            sql(path)
                    command(sys.executable, ROOT / "tests/clients/baseline.py", "native")
                    command(sys.executable, ROOT / "tests/clients/examples.py")
                    command(sys.executable, ROOT / "tests/clients/trial.py")
                    command(sys.executable, ROOT / "tests/clients/transport.py")
                    command(sys.executable, ROOT / "tests/clients/races.py")
                    command(sys.executable, ROOT / "tests/clients/recovery.py")
                    sql(ROOT / "tests/contract/coverage.sql")

                for name in names:
                    sql(ROOT / "deploy" / (name + ".sql"))
                    sql(ROOT / "verify" / (name + ".sql"))
                for name in current_changes(names):
                    sql(ROOT / "verify" / (name + ".sql"))
                if phase == "revert-redeploy":
                    for name in reversed(names):
                        sql(ROOT / "revert" / (name + ".sql"))
                    for name in names:
                        sql(ROOT / "deploy" / (name + ".sql"))
                    for name in current_changes(names):
                        sql(ROOT / "verify" / (name + ".sql"))
                contracts()
                log.write("PASS isolated native SQL and discovered contracts/concurrency; not Sqitch registry evidence\n")



if __name__ == "__main__":
    try:
        if ResourceRun.inherited():
            verify()
        else:
            with ResourceRun(ROOT).activate():
                verify()
    except PrerequisiteError as error:
        print(str(error))
        raise SystemExit(2)
