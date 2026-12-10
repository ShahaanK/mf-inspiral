#!/usr/bin/env python3
"""Build docs/artifact/agent-team.html from the template and the live vault.

    python3 docs/artifact/build.py

Injects the vault graph (from tools/kg.py) and the current counts (notes,
links, lint errors, skills), so the published page always matches the repo.
Re-publish the output with the Artifact tool after rebuilding.
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(REPO, "tools"))
import kg  # noqa: E402

v = kg.Vault(kg.DEFAULT_VAULT)
errors, _ = kg.lint(v, quiet=True)
g = kg.graph_dict(v)
index = {n["id"]: i for i, n in enumerate(g["nodes"])}
def top(folder):
    parts = folder.split("/") if folder else []
    if not parts:
        return "(root)"
    if parts[0] == "raw":
        return "Raw sources"
    return parts[1] if len(parts) > 1 else "(root)"
data = {
    "nodes": [{"id": n["id"], "f": top(n["folder"]), "t": n["type"], "s": n["summary"][:170],
               "d": n["in"], "p": n["path"][len("vault/"):]} for n in g["nodes"]],
    "links": [[index[e["source"]], index[e["target"]]] for e in g["edges"]],
}
skills = sorted(d for d in os.listdir(os.path.join(REPO, ".claude", "skills"))
                if os.path.isfile(os.path.join(REPO, ".claude", "skills", d, "SKILL.md")))
with open(os.path.join(HERE, "agent-team.template.html"), encoding="utf-8") as f:
    html = f.read()
import re as _re
logtxt = open(os.path.join(kg.DEFAULT_VAULT, "log.md"), encoding="utf-8").read()
heads = [l for l in logtxt.split("\n") if l.startswith("## [")]
logtail = "\n".join(h if len(h) <= 78 else h[:77] + "…" for h in heads[-4:])
html = html.replace("__LOGTAIL__", logtail.replace("&", "&amp;").replace("<", "&lt;")).replace("__LOGCOUNT__", str(len(heads)))
html = (html.replace("/*GRAPH_DATA*/null", json.dumps(data, separators=(",", ":")).replace("</", "<\\/"))
            .replace("__NOTES__", str(len(v.notes))).replace("__RAW__", str(len(v.raw)))
            .replace("__LINKS__", f"{len(g['edges']):,}")
            .replace("__LINT__", str(len(errors)))
            .replace("__SKILLS__", str(len(skills))))
out = os.path.join(HERE, "agent-team.html")
with open(out, "w", encoding="utf-8") as f:
    f.write(html)
print(f"wrote {os.path.relpath(out, REPO)}: {len(g['nodes'])} notes, {len(g['edges'])} links, "
      f"{len(errors)} lint errors, {len(skills)} skills ({', '.join(skills)}), {len(html)//1024} KB")
