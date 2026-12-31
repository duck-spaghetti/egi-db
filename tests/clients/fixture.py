"""Small psql client for synthetic fixtures, including explicit lock barriers."""
from contextlib import contextmanager
import json
import os
from pathlib import Path
import select
import subprocess
import time

ROOT = Path(__file__).resolve().parents[2]


def literal(value):
    """Quote a fixture value for a standard-conforming string literal."""
    if value is None:
        return 'NULL'
    if not isinstance(value, str):
        value = json.dumps(value, ensure_ascii=False, allow_nan=False)
    return "'" + value.replace("'", "''") + "'"


def command(user=None):
    """Use only the owning runner's private database."""
    if os.environ.get('PGDATABASE') not in ('egi_probe', 'egi_contract'):
        raise RuntimeError('Contract database required')
    binary = os.environ.get('EGI_PSQL') or str(Path(os.environ['EGI_PG_BIN']) / 'psql')
    result = [binary, '-XqAt', '-v', 'ON_ERROR_STOP=1', '-v', 'VERBOSITY=verbose', '-f', '-']
    if user:
        result.extend(['-U', user])
    return result


def scalar(sql, user=None, error=None):
    """Return output or check the exact failure state for a rejected request."""
    data = subprocess.run(command(user), input=sql, text=True, timeout=30, capture_output=True)
    if error is not None:
        if data.returncode and f'ERROR:  {error}:' in data.stderr:
            return data.stderr
        raise AssertionError(f'Expected {error}, saw {data.stderr[-600:]}')
    if data.returncode:
        raise AssertionError(data.stderr[-1400:])
    return data.stdout.strip()


def check_target():
    """Reject ambient DSNs and require the exact owned socket and server directory."""
    host = Path(os.environ['PGHOST'])
    if not host.is_absolute() or not (host / 'resource.json').is_file():
        raise RuntimeError('Private cluster record required')
    record = json.loads((host / 'resource.json').read_text())
    actual = scalar("SELECT current_setting('data_directory'),inet_server_addr() IS NULL;")
    if record['data'] != str(host / 'data') or actual != record['data'] + '|t':
        raise RuntimeError('Unverified fixture target')


class Session:
    """Hold a physical connection open until the test releases its transaction."""

    def __init__(self, user, database=None):
        """Start a client with bounded waits and a distinct server PID."""
        args = command(user) + (['-d', database] if database else [])
        self.process = subprocess.Popen(args, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                        stderr=subprocess.STDOUT, bufsize=0)
        self.pid = int(self.query("SET statement_timeout='15s'; SELECT pg_backend_pid();"))

    def start(self, sql):
        """Send a complete statement and a marker without waiting for a response."""
        self.process.stdin.write((sql + "\n\\echo __end__\n").encode())
        self.process.stdin.flush()

    def finish(self, error=None):
        """Wait for output or an expected connection-closing SQL failure."""
        limit = time.monotonic() + 20
        out = b''
        while not out.endswith(b'__end__\n'):
            left = limit - time.monotonic()
            if left <= 0 or not select.select([self.process.stdout], [], [], left)[0]:
                raise TimeoutError('Timed out waiting for fixture client')
            block = os.read(self.process.stdout.fileno(), 65536)
            if not block:
                if error and f'ERROR:  {error}:'.encode() in out:
                    return out.decode()
                raise AssertionError(out[-1400:].decode())
            out += block
        if error is not None:
            raise AssertionError(f'Expected {error}')
        return out[:-8].decode().strip()

    def query(self, sql):
        """Round-trip one group of requests on this backend."""
        self.start(sql)
        return self.finish()

    def wait_for(self, other):
        """Prove the second statement is blocked by this backend before releasing it."""
        deadline = time.monotonic() + 10
        while time.monotonic() < deadline:
            if other.process.poll() is not None:
                raise AssertionError(other.process.stdout.read().decode())
            if scalar(f'SELECT {self.pid}=ANY(pg_blocking_pids({other.pid}));') == 't':
                return
            time.sleep(.025)
        raise TimeoutError(f'No blocking edge {other.pid} -> {self.pid}')

    def close(self):
        """End the client and roll back any outstanding work."""
        self.process.stdin.close()
        try:
            self.process.wait(timeout=3)
        except subprocess.TimeoutExpired:
            self.process.terminate()
            self.process.wait(timeout=5)
        finally:
            self.process.stdout.close()


@contextmanager
def pair(left, right):
    """Close both clients even when a race assertion fails."""
    a = Session(left)
    try:
        b = Session(right)
        try:
            yield a, b
        finally:
            b.close()
    finally:
        a.close()
