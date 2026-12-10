---
name: capano-update
description: Prepare a progress update, talk or meeting pack for Prof. Capano (or a summary for Alex Nitz) — headline numbers, what changed, what failed, decisions needed, next steps — as a doc, slides text or artifact. Use when the user mentions a meeting, talk, slides, "update for Colin/Capano", or needs to present results. Also covers turning a meeting transcript into minutes and decision entries.
---

# Update for Capano

## Before the meeting
1. **Gather in parallel:**
   - the **librarian**: "Everything new since <date of last meeting>: results docs, decisions, sessions";
   - the **steward**: the status card;
   - `python3 tools/kg.py open`, for the open decisions and fixes.
2. **Spawn the writer** with the material and the format. Formats used before:
   - a progress-update doc (`docs/progress-update-YYYY-MM-DD.md`);
   - slides text, at most 7 slides for a 10-minute talk;
   - a one-page summary.

   The structure:
   1. what changed since last time;
   2. the headline numbers (filter step, jobs/h per Mac, retention);
   3. what failed or surprised;
   4. the decisions needed, each with its options and a recommendation labelled as ours;
   5. the next steps, including anything that didn't finish, marked as next steps.
3. **Run the verifier** on the draft. Fix every MISMATCH or LABEL MISSING.
4. **If the user wants a page to share,** publish it as an artifact (the Artifact tool, private by default), matching the style of earlier artifacts. Send nothing to anyone yourself.

## After the meeting (transcript or notes)
1. **Spawn the writer:**

   > "Minutes from this transcript: shown, decided, still open, actions. Propose numbered entries for docs/decisions.md, continuing from the last number."

2. **Show the user the proposed decision entries.** Append them to `docs/decisions.md` only with the user's go, in the user's wording.
3. **Spawn the curator:** create `Meeting YYYY-MM-DD` and the `Decision NN` notes, and close or update the matching open items.

## Rules
- **Hierarchical mode's loss and any failed criterion** are stated plainly, as decisions for Capano.
- **Projections are labelled.** Mark which numbers are new since the last update.
- **Suspected library bugs aren't sent to Alex** (decided 12 Nov), unless the user says otherwise.
