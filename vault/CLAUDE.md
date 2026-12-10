---
type: schema
summary: The wiki's schema, following Karpathy's LLM Wiki pattern. It sets the three layers, the page conventions, and the ingest, query and lint workflows that every agent follows.
tags: [schema, wiki]
updated: 2026-12-10
---
# Schema: the mf-inspiral LLM Wiki

This vault follows **Andrej Karpathy's "LLM Wiki" pattern**. A persistent wiki of Markdown pages sits between the raw sources and the questions people ask. The LLM compiles it, keeps it current and answers from it, so knowledge compounds instead of disappearing into chat history. Obsidian is the IDE, the LLM is the programmer, and the wiki is the codebase. The human curates sources, asks questions and decides what things mean. The LLM does the summarising, cross-referencing, filing and bookkeeping.

## The three layers

| layer | where | who writes it | rule |
|---|---|---|---|
| **Raw sources** | `raw/` | only `python3 tools/kg.py raw-sync` | **Immutable.** Agents read raw files and never edit them. |
| **The wiki** | `wiki/`, plus `index.md` and `log.md` | the LLM (the **curator** agent) | Every claim traces to a raw source. People read it and rarely edit it. |
| **The schema** | this file | the user and the LLM, together | Change it deliberately, and log the change as `schema`. |

### Raw sources
- **`raw/docs/`** is a mirror of the repo's `docs/*.md`: results, decisions, plans, handover. It's the project's source of truth, as written.
- **`raw/runs/<folder>.md`** has one file per benchmark run folder in `~/benchmark-runs/`: the session log, the summaries, the stop and skip flags, and the file listing. Big data files are listed, not copied.
- **`raw/history/`** holds lessons from the past Claude sessions (28 Oct–10 Dec 2026).
- **`raw/rules/`** holds a snapshot of the machine's rules and the old per-user memory, as of 10 Dec 2026.
- **`raw/assets/`** holds images, through Obsidian's attachment folder.

`raw-sync` copies text verbatim with one exception: it **redacts other accounts' process and login details**, which the session logs record during quiet checks. It never deletes a raw file. When a doc changes, its mirror changes, and lint reports every page that needs re-ingesting.

### The wiki (`wiki/`)

| folder | page type (`type:`) | what it holds |
|---|---|---|
| `wiki/Project overview.md` | `project` | the overview: what the project is and where it stands |
| `wiki/sources/docs/` | `result`, `doc`, `plan` | **one summary page per raw document** |
| `wiki/sources/runs/` | `session` | one summary page per run folder, plus `Session index` |
| `wiki/sources/other/` | `source` | summaries of `raw/history/` and `raw/rules/` |
| `wiki/entities/` | `person`, `machine`, `entity`, `code` | things: people, empire, the software, code modules (`entities/code/`), banks, data spans, GW170814 |
| `wiki/concepts/` | `concept` | ideas and methods: filter step, hierarchical filter, gate table, pass criterion… |
| `wiki/decisions/`, `wiki/meetings/` | `decision`, `meeting` | the advisor's decisions (`Decision log`) and meetings |
| `wiki/open/` | `open-decision`, `proposed-fix`, `unmeasured` | what's waiting, with `status` and `owner` |
| `wiki/problems/` | `problem` | known problems, pitfalls and workarounds |
| `wiki/guides/` | `runbook` | how to do things, and `Working rules` |
| `wiki/analyses/` | `analysis`, `moc` | syntheses, comparisons, lint reports, slide decks, and **filed answers to questions** (`Q - …`) |
| `wiki/agents/` | `agent`, `moc` | the agent team that maintains this wiki |

### Special files
- **`index.md`** is the catalog: every page, with a link and a one-line summary, grouped by category. **Read it first when answering a question.** It's regenerated from the pages' `summary:` fields by `kg.py index`, so never edit it by hand.
- **`log.md`** is the append-only history of ingests, queries, lint passes and schema changes. Every entry starts with `## [YYYY-MM-DD] op | title`, which makes it parseable with `grep "^## \[" vault/log.md | tail -5`. Add entries with `kg.py log`. Never rewrite old entries.

## Page conventions
- **Frontmatter:**
  - `type` and `summary` are required. The summary is one plain sentence, and it feeds `index.md`.
  - Optional: `status`, `tags`, `aliases`, `date`, `owner`.
  - `sources` lists the raw files, code paths and scripts the page relies on.
  - `updated` is the date the page was last checked against its sources.
- **Source pages** also carry `raw: [raw/<path>@<sha>]`, the raw file or files they summarise and the sha256 prefix at ingest. They open with a `**Raw source:**` link to the raw file.
- **Links** use the file name (`[[Gate table]]`, or `[[Gate table|gate tables]]`). Raw files are linked by path (`[[raw/docs/final-benchmarks|final-benchmarks.md]]`). Escape the pipe inside tables as `\|`.
- **Numbers:**
  - Copy them exactly from the raw source, and say whether each is measured, estimated or projected.
  - **Never state a cause the source doesn't verify:** "unknown" is fine.
  - When sources disagree, keep both values with their sources and record the contradiction in the latest `Lint - …` page.
- **Privacy:**
  - No email addresses or credentials.
  - Never copy other accounts' process names from logs.
  - People pages give the role and what the person decides.

## Workflows

### Ingest (a new or changed raw source)
1. **Sync:** `python3 tools/kg.py raw-sync`. It prints NEW and CHANGED raw files. For something that isn't mirrored automatically, such as a meeting transcript, write it into `raw/history/` or another `raw/` subfolder once, then never edit it.
2. **Read the raw source in full.** Tell the user the key takeaways, what's new, and what contradicts the wiki. Do one source at a time, unless the user asks for a batch.
3. **Write or update the source summary page** in `wiki/sources/`: the purpose, the headline numbers, the verdicts, the caveats, and links.
4. **Update every entity, concept, decision, open-item and analysis page the source affects.** That's typically 10–15 pages. Add new pages for things mentioned that have no page yet. Update `Headline numbers` and `Project overview` if the big picture moved.
5. **Close the loop:**
   - `kg.py stamp "<source page>"` records the raw sha;
   - `kg.py index` rebuilds the catalog;
   - `kg.py log ingest "<raw path>" -m "pages: A, B, C" -m "<one-line takeaway>"`;
   - `kg.py lint` must show 0 errors.

### Query (answering from the wiki)
1. Read `index.md`, then open the relevant pages (`kg.py note`, `kg.py links --depth 2`, `kg.py search`). Go down to the raw source for exact numbers (`kg.py search --raw`).
2. Answer with citations: wiki pages and raw paths. The answer can be prose, a table, a Marp slide deck or a chart.
3. **File good answers back.** A comparison, an analysis or a connection worth keeping becomes a page in `wiki/analyses/`, named `Q - <question>`, with `type: analysis`, the pages and raw files it used under `sources`, and links from the pages it draws on. Then run `kg.py index` and `kg.py log query "<question>" -m "filed: Q - …"`.

### Lint (a periodic health check)
1. **The deterministic checks:** `kg.py lint`.
   - **Errors:** broken links, alias-only links, missing frontmatter, missing raw files.
   - **Warnings:**
     - raw files changed since ingest (re-ingest them);
     - raw files never ingested;
     - orphans, and pages with no inbound links;
     - stale pages whose sources changed after `updated`.
2. **The LLM pass,** by the curator, which needs judgement:
   - contradictions between pages, or between a page and the raw sources;
   - claims made stale by newer sources;
   - concepts mentioned without their own page;
   - missing cross-references;
   - data gaps, with the questions or measurements that would fill them.
3. **Write the findings** to `wiki/analyses/Lint - YYYY-MM-DD.md`, fix what's clear, list what needs the user, and log it with `kg.py log lint "…"`.

## Who does what
- The **curator** agent owns ingest and lint.
- The **librarian** answers queries and proposes answers worth filing.
- The **verifier** checks numbers in new pages against raw sources.
- The **Manager** asks the user before anything leaves the repo.

See [[Orchestration]] and the `knowledge-vault` skill. Start reading at [[index]].
