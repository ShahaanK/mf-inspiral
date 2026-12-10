---
type: code
summary: The LLM Wiki's command-line tool. It syncs raw sources, searches, walks the link graph, lints, regenerates the index and appends to the log. Standard library only.
status: current
tags: [code, tool, wiki]
sources: [tools/kg.py, tests/test_kg.py, vault/CLAUDE.md]
updated: 2026-12-10
---
# tools.kg

`tools/kg.py` is how agents, and people without Obsidian, work with the wiki. It needs no conda and no dependencies, so it runs in or out of the sandbox. The workflows it supports are defined in [[CLAUDE]].

## Commands (run from the repo root)

| command | what it does | workflow |
|---|---|---|
| `raw-sync [--dry-run]` | mirrors `docs/*.md`, `docs/experiments/README.md` and every `~/benchmark-runs/<run>/` (logs, summaries, flags) into `vault/raw/`, with other accounts' process details redacted; lists NEW and CHANGED; never deletes | ingest |
| `stamp "<page>"` | records the sha256 of each raw file a source page cites (`raw: [path@sha]`) | ingest |
| `index` | regenerates [[index]] from every page's `summary:` | ingest, query |
| `log OP "title" -m …` | appends `## [YYYY-MM-DD] op \| title` to [[log]] | all |
| `search WORDS [--raw]` | ranked search of pages; `--raw` also searches the raw sources | query |
| `note`, `links --depth N`, `path A B` | a page with its links and backlinks; a neighbourhood; the shortest link path | query |
| `list`, `open`, `stats`, `status` | filtered lists; the open items; counts and hubs; the session-start summary | all |
| `lint [--strict]` | errors: broken or alias-only links, missing frontmatter, missing raw files. Warnings: re-ingest, not ingested, orphans, no inbound links, stale pages | lint |
| `new TYPE "Name" --folder wiki/…` | a page from `vault/_templates/`; refuses to write into `raw/` | ingest, query |
| `build` | writes `vault/_graph/graph.json`, used by the published overview page | none |

## Gotchas
- **Links resolve by file name,** as in Obsidian. Raw files are linked by vault-relative path, for example `[[raw/docs/final-benchmarks|…]]`.
- **"Re-ingest" warnings appear right after `raw-sync`** whenever a doc changed. They clear once the source page is updated and stamped.
- **`tests/test_kg.py`** covers parsing, raw links, re-ingest and stamping, index and log, redaction, and a check that the real vault lints clean.

## Related
- [[Agent - curator]], who runs ingest and lint
- [[Agent - librarian]], who runs query
- [[Tests]]
- [[Session scripts]]
