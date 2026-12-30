"""Verify the standalone Obsidian navigation and executable reference."""
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from db_inventory.operations import sql
from vault import DOCS, check, diagrams, glossary, graph_distance, targets


class VaultTests(unittest.TestCase):
    """Keep the rendered reference and the reader's navigation usable without a server."""

    def test_standalone(self):
        """Check reachability, reviewed ACLs, field coverage, examples and the unique glossary."""
        report = check()
        self.assertEqual(report['unreachable'], 0)
        self.assertGreaterEqual(report['diagrams'], 12)
        self.assertEqual((DOCS / 'glossary.md').read_text(), glossary())

    def test_link_guards(self):
        """An HTML anchor, unknown heading or out-of-vault glossary cannot replace a note link."""
        home = DOCS / 'README.md'
        notes = {home: '# Home\n\n<a id="lost"></a>'}
        for target in ('../GLOSSARY.md', 'README.md#lost', 'missing.md'):
            with self.subTest(target=target), self.assertRaises(ValueError):
                list(targets(home, f'[Go]({target})', notes))
        self.assertEqual(list(targets(home, '[Go](README.md#home)', notes)), [home])

    def test_missing_domain(self):
        """A missing diagram, unlabelled relationship or unbalanced fence cannot pass."""
        domain = DOCS / 'domains' / 'tests.md'
        for body in ('', '~~~mermaid\nerDiagram\n    A -- B\n~~~', '~~~mermaid\nerDiagram'):
            with self.subTest(body=body), self.assertRaises(ValueError):
                diagrams(domain, body.replace('~~~', chr(96) * 3))

    def test_shortest_path(self):
        """Use directed links, include cycles and disregard isolated notes."""
        graph = {'start': ['index', 'glossary'], 'index': ['domain'], 'glossary': ['start'],
                 'domain': ['start'], 'unlinked': ['start']}
        self.assertEqual(graph_distance(graph, 'start'), {'start': 0, 'index': 1, 'glossary': 1, 'domain': 2})

    def test_parameter_binding(self):
        """Do not reinterpret casts, quoted colons or repeated names in the generated SQL."""
        args = """:id::uuid, :id, '{"seen":true,"text":"it''s :safe"}', :value"""
        bound = sql('api.sample', {'example_arguments': args}, True)
        self.assertEqual(bound, """SELECT * FROM api.sample($1::uuid, $1, '{"seen":true,"text":"it''s :safe"}', $2);""")
