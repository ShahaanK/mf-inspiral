---
type: problem
summary: Inside Claude's sandbox there is no Metal device, and top, ps, sysctl and /usr/bin/time fail, so GPU runs and timing live in unsandboxed session scripts.
status: worked-around
tags: [problem, sandbox, gpu, environment]
sources: [raw/docs/HANDOVER.md, raw/docs/short-templates-5000.md, tests/test_mlx_backend.py, raw/docs/matchedfilter-internals.md, sessions/s5000-step1-cpu-rest.zsh]
updated: 2026-12-10
---
# Problem - Sandbox cannot see Metal

**Symptom:** GPU commands fail inside the sandbox with "No Metal device available" (from session history). `top`, `ps`, `sysctl` and `/usr/bin/time` fail or exit 1 there too (from session history; `/usr/bin/time` is also in the docs).

**Verified in the docs and code:**
- HANDOVER section 1: "GPU work ... needs a normal login session. A sandbox without Metal access can't run it."
- HANDOVER section 4: "Under the sandbox, `/usr/bin/time` exits 1 (it can't read `kern.clockrate`)." The first version of the step 1 scripts stopped on it; `sessions/s5000-step1-cpu-rest.zsh` times from mf_fast's JSON instead.
- `tests/test_mlx_backend.py`: "Needs Metal even for MLX's CPU device: run outside the sandbox." `docs/design-mlx-backend.md`: MLX "can't import inside Claude's sandbox at all."
- `docs/matchedfilter-internals.md`: "The GPU is not visible inside the Claude sandbox".

**Cause:** the sandbox does not expose Metal or the system calls these tools use. Beyond that, unknown.

**Fix or workaround:** do not try to get around it. Quiet checks (`who`, `top -l 2`) and timing (`/usr/bin/time -l`) live inside the unsandboxed session scripts, run as one approved background command with no polling ([[Runbook - Run a benchmark session]]). CPU-only work (cache builds, analysis) can run in the sandbox without `/usr/bin/time`. If a command is blocked, stop and ask ([[Working rules]]).

## Related
- [[Known problems]], [[Quiet machine check]], [[Session scripts]], [[Device timing]], [[empire]].
