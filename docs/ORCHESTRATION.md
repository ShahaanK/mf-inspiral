# Orchestration: how the agent team runs this project

This doc explains the multi-agent setup in this repo: what each part is, why it's built that way, and how to brief each agent. It's for whoever takes the project over, and for the Manager agent itself.

## In plain English
Open Claude Code in this repo and you're talking to **one agent, the Manager**. It never makes you deal with the others. Behind it are **11 specialists**, each with one job, its own instructions and a model sized to the job:
- **Haiku** for fast, cheap lookups and checks.
- **Sonnet** for structured production work.
- **Opus** where a mistake would be expensive: changing numerical code, and turning raw runs into numbers that go to the advisor.

The team shares one memory: an **LLM Wiki** on Andrej Karpathy's pattern (`vault/`). Immutable raw sources feed a wiki of linked pages that the agents compile, query and lint, and Obsidian is the viewer. A command-line tool (`tools/kg.py`) gives agents the sync, search, graph, index, log and lint. **Skills** (`.claude/skills/`) hold the project's procedures, so every session runs them the same way.

## The pieces

| piece | where | what it does |
|---|---|---|
| Manager | `CLAUDE.md` (repo root) | Loaded into every session here. Talks to the user, routes work, holds every approval, and is the only one that launches GPU sessions, commits or publishes |
| Specialists | `.claude/agents/*.md` | 11 subagent definitions: role, tools, model, procedure, boundaries |
| Skills | `.claude/skills/*/SKILL.md` | Procedures loaded on demand. 10 project skills, plus 3 vendored Obsidian skills |
| Memory | `vault/` | The LLM Wiki: `raw/` sources, `wiki/` pages, `index.md`, `log.md`, schema `vault/CLAUDE.md` |
| Wiki tool | `tools/kg.py` | raw-sync, search (wiki and raw), page with backlinks, neighbourhoods, paths, open items, lint, index, log, stamp, JSON export |
| Session template | `sessions/TEMPLATE-session.zsh` | The safety helpers every GPU session uses: quiet check, swap check, stop, bit-identity |
| Handoff | `docs/NEXT-SESSION.md`, `docs/HANDOVER.md`, `ONBOARDING.md` | The one-page state, the full handover, and a newcomer's first hour |

## The team

| agent | model | goal | writes? | why this model |
|---|---|---|---|---|
| **librarian** | Haiku | The exact fact, with its source, fast | no | Retrieval with `kg.py` and `grep` is mechanical and frequent, so cheap and fast wins |
| **steward** | Haiku | A status card: git, environment, disk, last session, vault | no | Fixed checklist of read-only commands |
| **verifier** | Haiku | Every number in a draft matches its source | no | Literal comparison. Deliberately not anchored on the author's reasoning |
| **pycbc-oracle** | Sonnet | How stock PyCBC and the matchedfilter library really work, with `file:line` | no | Reading large unfamiliar codebases accurately |
| **bench-planner** | Sonnet | A safe, self-contained session script and plan, ready for one approval | `~/benchmark-runs/`, `docs/plan-*` | Templated but detail-heavy: memory pre-flight, runtime estimate, stop rules |
| **writer** | Sonnet | Documents a busy advisor can act on in one read | `docs/*.md` | Clear prose under strict house style |
| **curator** | Sonnet | Ingests every new source, files answers back, lints. The wiki and NEXT-SESSION always say what's true now | `vault/wiki/`, `index.md`, `log.md`, `docs/NEXT-SESSION.md` | Structured edits across many pages, with lint discipline |
| **gatekeeper** | Sonnet | Catch rule breaks before they happen: PASS or BLOCK | no | Judgement on scripts and diffs against the hard rules |
| **tutor** | Sonnet | A newcomer productive fast, at any depth | no | Teaching needs accuracy and good explanations |
| **mf-engineer** | Opus | Code changes that keep outputs bit-identical | `mf_fast/`, `tools/`, `tests/` | Numerical code where a subtle change breaks identity with stock |
| **results-analyst** | Opus | Numbers the advisor can trust, labelled and traceable | `docs/*.md` results | Every claim goes to the advisor. It must refuse unverified causes and catch inconsistencies |

### Why these boundaries
The roles come from the work itself. A transcript review of about 90 requests from 28 Oct to 10 Dec found these as the most frequent kinds of request:
- approving a plan or design (about 14);
- running a session (about 12);
- summarising results (about 12);
- git hygiene (about 10);
- slides and docs (about 8);
- meetings turned into decisions (about 5);
- handover (about 4).

The roles follow from those, with three design choices:
1. **Read-only agents can't break anything.** Six of the 11 never write: librarian, steward, verifier, pycbc-oracle, tutor and gatekeeper.
2. **Writers own disjoint territory.** The results-analyst owns the results docs, the writer owns other docs, the curator owns the vault and NEXT-SESSION, the mf-engineer owns code, and the bench-planner owns scripts and plans. Two agents never edit the same file.
3. **Checks are independent of authorship.** The verifier checks numbers it didn't write, and the gatekeeper reviews scripts and diffs it didn't produce.

### Why the Manager holds every approval
Subagents can't talk to the user. Every approval the project's rules require therefore goes through the Manager:
- seeing a script before a GPU run;
- leaving the sandbox;
- committing;
- package changes;
- anything published.

This also enforces "one GPU session at a time": only the Manager can launch one.

## Pipelines

```
Measurement:  bench-planner ─▶ gatekeeper ─▶ USER APPROVES ─▶ Manager launches (1 background cmd, no polling)
              ─▶ results-analyst ─▶ verifier ─▶ curator ─▶ Manager reports

Code change:  USER APPROVES fix ─▶ mf-engineer (bit-identical proof) ─▶ gatekeeper (diff)
              ─▶ Measurement pipeline ─▶ curator marks the fix applied

Advisor pack: librarian + results-analyst ─▶ writer ─▶ verifier ─▶ (artifact or commit only if the user asks)

Meeting:      writer (minutes, proposed decisions) ─▶ USER CONFIRMS ─▶ docs/decisions.md ─▶ curator

Every session: session-start (steward + kg.py status + NEXT-SESSION) … session-end (curator ─▶ lint 0 ─▶ commit if told)
```

## Briefing templates
Subagents know only what the brief tells them. Copy and fill these in.

**librarian**
> Question: <…>. Answer with exact values, their conditions, measured or projected, and `path:line` for each. Say "not found" for any part with no written answer.

**steward**
> Status card for <session start / before planning a GPU session / before commit / before push>.

**pycbc-oracle**
> How does <stock pycbc_inspiral / matchedfilter> do <X>? We need it because <…>. Already known: <…>. Return a short answer, `file:line` evidence, the implications for mf_fast, and anything uncertain.

**bench-planner**
> Measure <question>. Paths: <…>. Bank <s5000 / C3 / sub-bank>, span <C3 / run C>, blocks <8192>. Repeats <3>. Budget <N min>, <overnight yes/no>. Stop rules: default<, plus …>. Deliver the script in `~/benchmark-runs/`, `docs/plan-<name>.md`, and the launch note.

**gatekeeper**
> Review <script path / `git diff --cached` / the command `<…>` / the artifact file> before I <launch / commit / push / publish>. Return the verdict.

**results-analyst**
> Run folder `~/benchmark-runs/<…>`, plan `docs/plan-<…>.md`. Write <docs/<name>.md / a section in …>. Compare against <docs/…>. Hand back the headline numbers, the surprises, the decisions for Capano, and the vault notes to update.

**verifier**
> Check every number in <file(s)> against the sources (`docs/`, run folders). Return the table, problems first.

**writer**
> Write <progress update / slides text / minutes / NEXT-SESSION> for <audience> from <sources>. Format <…>. Decisions needed: <…>. Mark new numbers. Don't append to `decisions.md`; propose entries.

**curator**
> Ingest: <run folders, results docs, decisions (exact wording), problems, fixes approved or applied>. Update NEXT-SESSION.md. Lint to 0, then build. Report the notes touched and the files to commit.

**mf-engineer**
> Implement the approved fix <name> (vault note "Fix - …", approved by the user on <date>). Constraints: bit-identical against <reference outputs>. Hand back the diff summary, the proof, the GPU checks for bench-planner, and the risks.

**tutor**
> Onboard <background>, goal <understand / present / run / code>. Give a reading path, a level-appropriate explanation, and the open questions relevant to their goal.

## The memory system: an LLM Wiki (Karpathy's pattern)
The memory follows Andrej Karpathy's "LLM Wiki" idea. A persistent wiki sits between the raw sources and the questions, and the LLM compiles and maintains it, so knowledge compounds instead of being re-derived from the documents on every question. Obsidian is the IDE, the agents are the programmers, and the wiki is the codebase. The schema is `vault/CLAUDE.md`.

**The layers:**
- **`vault/raw/`** holds the immutable sources: a mirror of `docs/`, one file per benchmark run folder, the session-history lessons, and a snapshot of the rules. Only `kg.py raw-sync` writes there, and it redacts other accounts' process details from logs.
- **`vault/wiki/`** holds the LLM-owned pages:
  - the overview;
  - one summary page per raw source, each recording the raw file's sha256 at ingest;
  - entities, concepts, decisions, meetings, open items, problems, guides and agents;
  - analyses, including filed answers to questions (`Q - …`), lint reports, and a Marp slide deck.
- **`vault/index.md`** is the catalog that agents read first. It's generated from the pages' summaries.
- **`vault/log.md`** is append-only: `## [YYYY-MM-DD] op | title`, for every source, ingest, query, lint and schema event.

**The three workflows,** defined in the schema and carried out by the agents:
- **Ingest** (the curator):
  1. `raw-sync`;
  2. read the source and discuss it;
  3. write its summary page;
  4. update the 10–15 pages it touches;
  5. stamp, re-index, log.
- **Query** (the librarian): index first, then the pages, then raw for exact numbers. Answers worth keeping are **filed back** as `Q - …` pages, so explorations add up.
- **Lint:**
  - **deterministic,** with `kg.py lint`:
    - broken links;
    - raw files changed since ingest, or never ingested;
    - orphans;
    - stale pages;
  - **an LLM pass** for contradictions, stale claims, missing pages and data gaps, written up as `Lint - YYYY-MM-DD` pages.

`tests/test_kg.py` includes a test that the real wiki lints clean. Per-user Claude memory doesn't carry over to a new person, so a snapshot of it lives in `vault/raw/rules/`, summarised by the wiki page `Working rules`.

## What was deliberately not done
- **No user-level configuration was touched:** no `~/.claude/settings.json`, hooks, agents or permission rules. Everything lives in the repo, so the next person gets it by cloning.
- **No hooks were added.** The rituals are skills and Manager instructions, not automation that runs code by itself.
- **The vendored Obsidian skills** are `obsidian-markdown`, `obsidian-bases` and `json-canvas`. They're copied unmodified, with the MIT licence. `obsidian-cli` and `obsidian-headless` were left out: they need the Obsidian app or Node tools, which empire doesn't have.
