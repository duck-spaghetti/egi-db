"""Detect divergence between approved decisions, current grants and consumer fixtures."""
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from handoff import check
from transition import reconcile


class HandoffTests(unittest.TestCase):
    """Keep local checks independent of sibling repositories and their deployment state."""

    def test_decisions(self):
        """Keep all 880 historical decisions and their 423 sample references."""
        reconcile()

    def test_dispositions(self):
        """Check storage coverage, grants, fixture cases and generated scenario navigation."""
        self.assertEqual(check(), (172, 169))
