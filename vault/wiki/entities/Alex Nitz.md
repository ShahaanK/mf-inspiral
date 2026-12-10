---
type: person
summary: "Alex Nitz wrote the matchedfilter package that mf_fast and mf_inspiral are built on; suspected bugs in it are logged, not sent to him."
tags: [people, matchedfilter]
aliases: [Nitz, Alex]
sources: [raw/docs/decisions.md, raw/docs/HANDOVER.md, raw/docs/matchedfilter-internals.md, raw/docs/NEXT-SESSION.md, raw/docs/progress-walkthrough-2026-10-28.md]
updated: 2026-12-10
---
# Alex Nitz

Author of the [[matchedfilter library]] (github.com/ahnitz/matchedfilter), the package this project builds on. The version in use is 0.1.0a9, an alpha. He also has his own method for long templates, which is why long templates are out of scope here (19 Nov, decision 8 in docs/decisions.md).

## What to remember
- **No contact about bugs.** On 12 Nov [[Colin Capano]] decided that neither suspected bug goes to Alex: #1 (`run_blocks` normalisation) and #2 (GPU gain loss, about -2.4e-6 at n = 8,192). They are recorded in [[Suspected bugs]] (`docs/suspected-bugs.md`) only. Never patch the installed package. See [[Working rules]].
- **Library-side fixes sit with him,** not in this repository: fewer Metal operations per hierarchical call (about 112 now, 27 for peak) is listed as his side in docs/NEXT-SESSION.md. It is a proposed fix, not agreed contact: see [[Fix - Fewer Metal operations]].
- On 28 Oct, [[Shahaan Khan]] asked whether it was OK to contact him about bugs in the alpha (docs/progress-walkthrough-2026-10-28.md). The 12 Nov answer is no.

## Related
- [[matchedfilter library]]: what the package does.
- [[Hierarchical filter]], [[Peak mode]]: the two modes of his library that the project uses.
- [[Project overview]]
