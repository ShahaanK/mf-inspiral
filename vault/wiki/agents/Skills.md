---
type: moc
summary: The project skills in .claude/skills/, the procedures every session follows, and when each one is used.
tags: [agent, skills]
sources: [.claude/skills]
updated: 2026-12-10
---
# Skills

Skills are procedures that Claude loads when a task matches their description. They live in `.claude/skills/<name>/SKILL.md`, so anyone who clones the repo gets them.

| skill | used when | main agents |
|---|---|---|
| `session-start` | at the start of every conversation, or "where are we" | [[Agent - steward]], [[Manager]] |
| `session-end` | wrapping up or handing over | [[Agent - curator]], [[Agent - gatekeeper]] |
| `onboard-me` | someone new, or "explain X" | [[Agent - tutor]] |
| `gpu-session` | anything on the Metal GPU, or anything timed | [[Agent - bench-planner]], [[Agent - results-analyst]] |
| `filter-step-benchmark` | producing or writing any speed-up, timing or projection | [[Agent - results-analyst]], [[Agent - writer]] |
| `trigger-retention` | comparing outputs with stock or with a previous version | [[Agent - results-analyst]], [[Agent - mf-engineer]] |
| `results-writeup` | writing anything in `docs/` | [[Agent - writer]], [[Agent - results-analyst]] |
| `capano-update` | meetings, talks, slides, transcripts | [[Agent - writer]], [[Agent - verifier]] |
| `knowledge-vault` | the LLM Wiki: ingest, query (filing answers back), lint | [[Agent - curator]], [[Agent - librarian]] |
| `empire-rules` | leaving the sandbox, git, packages, anything blocked | [[Agent - gatekeeper]], [[Manager]] |
| `obsidian-markdown`, `obsidian-bases`, `json-canvas` | Obsidian syntax (vendored from kepano/obsidian-skills, MIT) | [[Agent - curator]] |

## Related
- [[Orchestration]]
- [[Speed-up reporting]], the rules `filter-step-benchmark` encodes
- [[Pass criterion]], the rules `trigger-retention` encodes
- [[Working rules]], the rules `empire-rules` encodes
