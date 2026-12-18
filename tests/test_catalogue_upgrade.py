"""Verify a populated source-only catalogue upgrade under non-ISO session settings."""
import json
import os
from pathlib import Path
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from devtools_source import source
source(ROOT)
from devchecks.resources import ResourceRun, OwnedCluster


class CatalogueUpgradeTests(unittest.TestCase):
    """Preserve sealed source rows while repairing locale-independent build metadata."""

    def test_populated_non_iso_upgrade_and_legacy_repeat(self):
        """An SQL/DMY deployment retains source identity and repeat/no-op legacy behavior."""
        if not ResourceRun.inherited():
            self.enterContext(ResourceRun(ROOT).activate())
        pg = Path(os.environ.get('EGI_PG_BIN', '/Library/PostgreSQL/18/bin'))
        cluster = self.enterContext(OwnedCluster(ROOT, pg, port=int(os.environ.get('EGI_CATALOGUE_TEST_PORT', '55110')),
                                                   database='egi_lane_a_catalogue_upgrade'))
        env = {**cluster.environment, 'PGDATESTYLE': 'SQL, DMY'}
        names = [line.split()[0] for line in (ROOT / 'sqitch.plan').read_text().splitlines() if line[:3].isdigit()]

        def sql(statement):
            """Run bounded SQL against only this test's explicit owned environment."""
            return subprocess.check_output([pg / 'psql', '-XqAt', '-v', 'ON_ERROR_STOP=1', '-c', statement],
                                           env=env, cwd=ROOT, text=True, timeout=60).strip()

        def deploy(name):
            """Apply one actual plan file without claiming Sqitch registry verification."""
            subprocess.run([pg / 'psql', '-Xq', '-v', 'ON_ERROR_STOP=1', '-f', ROOT / 'deploy' / (name + '.sql')],
                           env=env, cwd=ROOT, capture_output=True, check=True, timeout=60)

        for name in names:
            if name.startswith('082_'):
                break
            deploy(name)
        fixture = (ROOT / 'tests/contract/catalogue-fixture.sql').read_text()
        sql(fixture + "\nSELECT address_catalog.activate(pg_temp.catalogue_fixture(date '2026-12-01'));")
        original = json.loads(sql("SELECT jsonb_agg(to_jsonb(s) ORDER BY street_id) FROM address_catalog.streets s"))
        for name in names:
            if int(name[:3]) >= 82:
                deploy(name)
        current = json.loads(sql("SELECT jsonb_agg(to_jsonb(s)-'display_name' ORDER BY street_id) FROM address_catalog.streets s"))
        self.assertEqual(original, current)
        self.assertEqual(sql("SELECT bool_and(build_key=address_catalog.build_key(release_date,street_receipt->>'sha256',"
                             "access_receipt->>'sha256',mapping_version,normalization_version)) FROM address_catalog.snapshots"), 't')
        self.assertEqual(sql("SELECT address_catalog.begin_snapshot(release_date,street_receipt,access_receipt,"
                             "expected_streets,expected_accesses)->>'sealed' FROM address_catalog.snapshots"), 'true')
        self.assertEqual(sql("SELECT count(*) FROM address_catalog.snapshots"), '1')
