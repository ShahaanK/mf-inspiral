---
name: knowledge-vault
description: How to use the project's LLM Wiki (vault/, built on Andrej Karpathy's LLM Wiki pattern) — immutable raw sources, LLM-owned wiki pages, index.md and log.md — and its three workflows: ingest a new or changed source, answer a query from the wiki and file the answer back, and lint the wiki. Use whenever you need project memory, a doc or run has changed, a question deserves a lasting answer, or the user mentions the vault, the wiki, Obsidian, the knowledge graph, notes, ingest or lint.
---

# Knowledge vault (the LLM Wiki)

`vault/` follows Karpathy's LLM Wiki pattern. The schema, `vault/CLAUDE.md`, is the authority; read it before writing anything. In short:
- **`raw/`** holds immutable sources: a mirror of `docs/`, one file per run folder, the session history and the rules. Only `kg.py raw-sync` writes there.
- **`wiki/`** holds LLM-owned pages: the overview, source summaries, entities, concepts, decisions, open items, problems, guides, analyses and agents.
- **`index.md`** is the catalog: read it first. **`log.md`** is append-only: `## [YYYY-MM-DD] op | title`.

All commands run from `/Users/szkhan/projects/mf-inspiral`.

## Ingest: something new or changed in docs/ or ~/benchmark-runs/
```zsh
python3 tools/kg.py raw-sync          # prints NEW and CHANGED raw files
```
For each NEW or CHANGED file, one at a time unless told to batch:
1. Read the raw file in full. Tell the user the takeaways and any contradictions with the wiki.
2. Write or update its source page in `wiki/sources/`. A new one starts with `python3 tools/kg.py new source "<Name>" --folder wiki/sources/docs`.
3. Update the 10–15 entity, concept, decision, open-item and analysis pages it affects, including `Headline numbers` and `Project overview` if the picture moved. Create pages for things mentioned that have no page.
4. Finish:
   ```zsh
   python3 tools/kg.py stamp "<Source page>"
   python3 tools/kg.py index
   python3 tools/kg.py log ingest "raw/<path>" -m "pages: A, B, C" -m "<takeaway>"
   python3 tools/kg.py lint                 # must show 0 errors
   ```

## Query: answer from the wiki
1. Read `vault/index.md`, then the pages you need:
   ```zsh
   python3 tools/kg.py note "<Page>"
   python3 tools/kg.py links "<Page>" --depth 2
   python3 tools/kg.py search <words>        # add --raw to search the raw sources
   ```
2. Answer with citations: page names and `raw/` paths, with exact numbers from raw.
3. **File good answers back** as `wiki/analyses/Q - <question>.md`, starting from `kg.py new analysis …`. Link it from the pages it draws on, then run `kg.py index` and `kg.py log query "<question>" -m "filed: [[Q - …]]"`.

## Lint: the health check
1. `python3 tools/kg.py lint`:
   - **errors:** broken links, alias-only links, missing frontmatter, missing raw files;
   - **warnings:** needs re-ingest, never ingested, orphans, no inbound links, stale pages.
2. **The LLM pass:**
   - contradictions between pages, or between pages and raw sources;
   - stale claims;
   - concepts without a page;
   - missing cross-links;
   - data gaps.
3. Write the findings to `wiki/analyses/Lint - YYYY-MM-DD.md` and log them with `kg.py log lint "…"`.

## Rules
- **Never edit `raw/`.** A source the sync doesn't cover, such as a meeting transcript, is written into `raw/history/` once and never changed after that.
- **Links use page file names.** Raw files are linked by path, as in `[[raw/docs/x|docs/x.md]]`.
- **Numbers:** copy them from raw sources, label them measured or projected, and never state an unverified cause.
- **Privacy:** no emails, credentials, or other accounts' process names.
- **Obsidian syntax** (callouts, embeds, properties, bases, canvas, Marp decks) is covered by the vendored `obsidian-markdown`, `obsidian-bases` and `json-canvas` skills.
