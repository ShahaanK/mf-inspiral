# mf-inspiral

> **Start here:** `HANDOFF.md`, the complete handoff guide for any skill level. `ONBOARDING.md` is the short first-hour version. For the current state, see `docs/NEXT-SESSION.md`. Project memory is an LLM Wiki (Karpathy's pattern) in `vault/`: immutable `raw/` sources, compiled `wiki/` pages, the catalog in `vault/index.md`, and the schema in `vault/CLAUDE.md`. It opens in Obsidian. In Claude Code, the Manager agent (`CLAUDE.md`) and its team (`.claude/agents/`, `docs/ORCHESTRATION.md`) take you from there.
>
> Since 28 Oct 2026 the main work is **`mf_fast`** (`bin/mf_fast`, `mf_fast/`), fast batched matched filtering on the M2 GPU. The description below is the original CPU drop-in, `mf_inspiral`, which is kept as the validated reference.

A pycbc_inspiral-compatible executable that computes SNR-only triggers, using
the [matchedfilter](https://github.com/ahnitz/matchedfilter) package for the
correlation, threshold and per-segment clustering. Everything else (data
conditioning, PSDs, templates, template norms, PSD variation, output) is
PyCBC's.

Status: CPU path only. Chi-squared and the other vetoes are not implemented
and their options are refused.

```
bin/mf_inspiral [pycbc_inspiral options] --mf-device cpu
```

Requires PyCBC 2.10.0 and matchedfilter 0.1.0a9.

Tests (no pytest needed):

```
PYTHONPATH=. python tests/test_cluster.py
```

Compare an output with a pycbc_inspiral reference:

```
python tools/compare_triggers.py REFERENCE.hdf NEW.hdf
```

Licence: MIT (see `LICENSE`). The vendored Obsidian skills in `.claude/skills/` keep their own MIT licence.
