"""Tests for tools/kg.py, the LLM Wiki tooling. No pytest needed:

    python3 tests/test_kg.py

Builds a throwaway wiki (raw/ plus wiki/) and checks parsing, link resolution
(including path links into raw/), lint (broken links, re-ingest, never
ingested, orphans), stamping, index and log generation, search, open items,
the redaction raw-sync applies, and the graph export. The last test lints the
real vault and requires 0 errors.
"""
import io
import json
import os
import sys
import tempfile
import unittest
from contextlib import redirect_stdout

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "tools"))
import kg  # noqa: E402


def write(root, rel, text):
    path = os.path.join(root, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    return path


ALPHA = """---
type: concept
summary: Alpha concept.
tags: [gpu, speed]
aliases:
  - First letter
sources: [raw/docs/report.md]
updated: 2026-12-10
---
# Alpha

Links to [[Beta]], [[Beta#Section|beta's section]] and [[Gamma\\|shown]] in a table.
Code is ignored: `[[NotALink]]` and

```
[[AlsoNotALink]]
```

%% [[CommentLink]] %% #inline-tag
"""

BETA = """---
type: open-decision
status: open
owner: Capano
summary: Should beta be accepted?
---
# Beta

Back to [[Alpha]]. A broken one: [[Nowhere]]. By alias only: [[First letter]].
"""

GAMMA = """---
type: proposed-fix
status: applied
summary: Gamma was fixed.
---
# Gamma
See [[Alpha]].
"""

SOURCE = """---
type: result
summary: Summary of the report.
raw: [raw/docs/report.md@{sha}]
updated: 2026-12-10
---
# Report summary

**Raw source:** [[raw/docs/report|docs/report.md]]. Feeds [[Alpha]].
"""


class WikiTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        r = self.root = self.tmp.name
        write(r, "raw/docs/report.md", "# Report\nThe speed-up was 24.7x.\n")
        write(r, "raw/docs/unread.md", "# Never ingested\n")
        write(r, "wiki/concepts/Alpha.md", ALPHA)
        write(r, "wiki/open/Beta.md", BETA)
        write(r, "wiki/open/Gamma.md", GAMMA)
        sha = kg.sha12(b"# Report\nThe speed-up was 24.7x.\n")
        write(r, "wiki/sources/docs/Report summary.md", SOURCE.format(sha=sha))
        write(r, "wiki/Lonely.md", "---\ntype: concept\nsummary: Nobody links here.\n---\n# Lonely\n")
        write(r, "wiki/NoMeta.md", "# No frontmatter\n[[Alpha]]\n")
        write(r, "_templates/note.md", "---\ntype: concept\nsummary: \n---\n# {{title}}\n[[Ignored]]\n")
        self.v = kg.Vault(r)

    def tearDown(self):
        self.tmp.cleanup()

    def test_layers_are_separated(self):
        self.assertIn("raw/docs/report.md", self.v.raw)
        self.assertNotIn("report", self.v.notes)       # raw files are not wiki pages
        self.assertNotIn("note", self.v.notes)         # templates are skipped

    def test_frontmatter_and_raw_refs(self):
        a = self.v.notes["alpha"]
        self.assertEqual(a.meta["tags"], ["gpu", "speed"])
        self.assertEqual(a.aliases, ["First letter"])
        refs = self.v.notes["report summary"].raw_refs
        self.assertEqual(refs[0][0], "raw/docs/report.md")
        self.assertEqual(len(refs[0][1]), 12)

    def test_links_skip_code_and_comments(self):
        targets = [t for t, _e, _h in self.v.notes["alpha"].links]
        self.assertIn("Beta", targets)
        self.assertIn("Gamma", targets)
        for bad in ("NotALink", "AlsoNotALink", "CommentLink"):
            self.assertNotIn(bad, targets)
        self.assertIn("inline-tag", self.v.notes["alpha"].tags)

    def test_path_link_into_raw_resolves(self):
        outs = [t for t, _ in self.v.out["Report summary"]]
        self.assertIn("raw/docs/report.md", outs)
        self.assertIn("Report summary", self.v.back["raw/docs/report.md"])

    def test_lint_findings(self):
        errors, warnings = kg.lint(self.v, quiet=True)
        e, w = "\n".join(errors), "\n".join(warnings)
        self.assertIn("[[Nowhere]]", e)
        self.assertIn("link by alias", e)
        self.assertIn("no frontmatter: wiki/NoMeta.md", e)
        self.assertIn("not ingested: raw/docs/unread.md", w)
        self.assertIn("orphan", w)
        self.assertNotIn("re-ingest", w)

    def test_changed_raw_needs_reingest_and_stamp_clears_it(self):
        write(self.root, "raw/docs/report.md", "# Report\nThe speed-up was 25.3x.\n")
        v = kg.Vault(self.root)
        _, warnings = kg.lint(v, quiet=True)
        self.assertTrue(any(x.startswith("re-ingest: raw/docs/report.md") for x in warnings))
        with redirect_stdout(io.StringIO()):
            kg.main(["--vault", self.root, "stamp", "Report summary"])
        _, warnings = kg.lint(kg.Vault(self.root), quiet=True)
        self.assertFalse(any(x.startswith("re-ingest") for x in warnings))

    def test_index_and_log(self):
        with redirect_stdout(io.StringIO()):
            kg.main(["--vault", self.root, "index"])
            kg.main(["--vault", self.root, "log", "ingest", "raw/docs/report.md", "-m", "pages: Alpha",
                     "--date", "2026-12-10"])
        idx = open(os.path.join(self.root, "index.md")).read()
        self.assertIn("[[Report summary]]: Summary of the report.", idx)
        self.assertIn("## Sources: documents", idx)
        v = kg.Vault(self.root)
        self.assertEqual(kg.log_entries(v)[-1], ("2026-12-10", "ingest", "raw/docs/report.md"))

    def test_new_refuses_raw(self):
        with self.assertRaises(SystemExit):
            kg.main(["--vault", self.root, "new", "note", "X", "--folder", "raw/docs"])

    def test_search_ranks_title_and_finds_raw(self):
        buf = io.StringIO()
        with redirect_stdout(buf):
            kg.main(["--vault", self.root, "search", "beta"])
        self.assertIn("Beta", buf.getvalue().split("\n")[0])
        buf = io.StringIO()
        with redirect_stdout(buf):
            kg.main(["--vault", self.root, "search", "24.7x", "--raw"])
        self.assertIn("raw/docs/report.md", buf.getvalue())

    def test_open_items_exclude_closed(self):
        self.assertEqual([n.name for n in kg.open_items(self.v)], ["Beta"])

    def test_graph_export_includes_raw_nodes(self):
        g = kg.graph_dict(self.v)
        types = {n["id"]: n["type"] for n in g["nodes"]}
        self.assertEqual(types["raw/docs/report.md"], "raw")
        self.assertIn({"source": "Beta", "target": "Alpha", "embed": False}, g["edges"])
        json.dumps(g)


class RedactionTest(unittest.TestCase):
    def test_other_accounts_hidden_code_kept(self):
        text = ("38301  cdcapano    4.2  Activity Monitor\n"
                "cdcapano         ttys003      Nov  3 09:39\n"
                "- Other users: cdcapano's `photoanalysisd` (84%), `corespotlightd`\n"
                "  (56%) and Spotlight `mds_stores` (86%).\n"
                "stop if cdcapano is on the console or another user is above 20% CPU\n"
                "431 templates 1752 blocks\n")
        out = kg._redact(text, logs=True)
        for leaked in ("Activity Monitor", "photoanalysisd", "corespotlightd"):
            self.assertNotIn(leaked, out)
        self.assertIn("`mds_stores`", out)                       # system process kept
        self.assertIn("stop if cdcapano is on the console", out)  # prose kept
        self.assertIn("431 templates 1752 blocks", out)           # numeric tables kept


class RealVaultTest(unittest.TestCase):
    def test_real_vault_lints_clean(self):
        if not os.path.isdir(kg.DEFAULT_VAULT):
            self.skipTest("no vault/")
        errors, _ = kg.lint(kg.Vault(kg.DEFAULT_VAULT), quiet=True)
        self.assertEqual(errors, [], "kg.py lint errors:\n" + "\n".join(errors[:20]))


if __name__ == "__main__":
    unittest.main(verbosity=1)
