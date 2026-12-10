---
name: session-end
description: Handoff ritual at the end of a work session in mf-inspiral. Use when the user says they're done, "wrap up", "hand over", "write the next-session note", "update the vault", or before context runs out. The curator ingests what happened into the vault and docs/NEXT-SESSION.md, kg.py lint must be clean, and the commit happens only if the user says so.
---

# Session end (handoff)

The goal is that the next person, or the next session, can start from the files alone and lose nothing.

## Steps
1. **List what happened this session:**
   - sessions run (run folders);
   - results docs written or changed;
   - decisions made, with their exact wording from the user;
   - code changed;
   - problems found;
   - open items opened or closed.
2. **Spawn the curator** with that list. The brief:

   > "Run kg.py raw-sync and ingest every NEW or CHANGED raw source, following vault/CLAUDE.md. Also file these answers worth keeping: [list]. Update docs/NEXT-SESSION.md (under a page, pointing to HANDOVER). Run the lint workflow (0 errors), then kg.py build. Report the pages created and updated, the log entries, and the files to commit."

3. **If a results doc or NEXT-SESSION.md changed numbers,** spawn the **verifier** on the changed files.
4. **If the user wants a commit:**
   1. Stage only the files the curator listed, by path, with `git -C /Users/szkhan/projects/mf-inspiral add <files>`. Never use `-A` or `.`.
   2. Spawn the **gatekeeper** on `git diff --cached --stat` and `git diff --cached`.
   3. Commit with the repo identity, with no trailers and no push.
   4. Run `git status --short`, and report the hash and the count ahead of `origin/main`.
5. **Tell the user:**
   - what's recorded, and where;
   - whether it's committed or pushed;
   - the one or two first actions for next time.

## Rules
- **Don't commit unless the user said so in this conversation.** If they didn't, list the files and offer.
- **Never push.** The user pushes with their own credentials.
- **Decisions only go into `docs/decisions.md` in the user's words,** or as a proposal the user has confirmed.
- **If a session is still running,** record it in NEXT-SESSION.md as running, with its folder and the log line to wait for.
