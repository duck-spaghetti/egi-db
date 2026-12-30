"""Prove the deployment guard rejects foreign targets before taking ownership."""
import os
from pathlib import Path
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from devtools_source import source
source(ROOT)
from devchecks.resources import OwnedCluster


class PreflightTests(unittest.TestCase):
    """Use transaction rollback to test one conflicting object at a time."""

    def test_conflicts(self):
        """Refuse an application, stray routines, registry collisions and privileged role reuse."""
        binary = Path(os.environ.get('EGI_PG_BIN', '/Library/PostgreSQL/18/bin'))
        with OwnedCluster(ROOT, binary, 65432, 'egi_preflight') as owned:
            script = (ROOT / 'deploy/001_platform.sql').read_text()
            command = [binary / 'psql', '-XAtq', '-v', 'ON_ERROR_STOP=1']
            identity = subprocess.check_output(command + ['-c', "SELECT current_setting('data_directory') "
                "WHERE current_database()='egi_preflight' AND inet_server_addr() IS NULL"],
                text=True, env=owned.environment)
            self.assertEqual(identity.strip(), str(owned.data))
            for statement, reason in [
                ('CREATE SCHEMA community', 'empty_database_required'),
                ('CREATE TABLE public.saved(i int)', 'empty_database_required'),
                ('CREATE TYPE public.record_type AS (id int)', 'empty_database_required'),
                ('CREATE COLLATION public.other FROM "C"', 'empty_database_required'),
                ('CREATE SEQUENCE public.serial', 'empty_database_required'),
                ('CREATE TYPE public.local_type AS ENUM ($$existing$$)', 'empty_database_required'),
                ('CREATE FUNCTION public.saved() RETURNS int LANGUAGE sql AS $$SELECT 1$$', 'empty_database_required'),
                ('CREATE SCHEMA sqitch', 'foreign_registry'),
                ("CREATE SCHEMA sqitch; CREATE TABLE sqitch.projects(project text); "
                 "INSERT INTO sqitch.projects VALUES('egi_database')", 'foreign_registry'),
                ("CREATE SCHEMA sqitch; CREATE TABLE sqitch.projects(project text, uri text); "
                 "CREATE TABLE sqitch.changes (id int); CREATE TABLE sqitch.events(id int); "
                 "CREATE TABLE sqitch.tags(id int); CREATE TABLE sqitch.dependencies(id int); "
                 "CREATE TABLE sqitch.releases(id int); "
                 "INSERT INTO sqitch.projects VALUES('egi_catalogue', 'https://example.invalid/another-project')",
                 'foreign_registry'),
                ('CREATE ROLE egi_importer LOGIN', 'unsafe_group_role'),
                ('CREATE ROLE egi_core_owner; GRANT egi_core_owner TO CURRENT_USER', 'unsafe_group_role')
            ]:
                with self.subTest(statement=statement):
                    result = subprocess.run(command, env=owned.environment, cwd=ROOT / "deploy", capture_output=True,
                                            input=script.replace('BEGIN;', 'BEGIN;\n' + statement + ';', 1),
                                            text=True, timeout=30)
                    self.assertNotEqual(result.returncode, 0)
                    self.assertIn(reason, result.stderr)
            empty = subprocess.check_output(command + ['-c', "SELECT to_regnamespace('access') IS NULL "
                "AND to_regnamespace('sqitch') IS NULL"], text=True, env=owned.environment)
            self.assertEqual(empty.strip(), 't')
