---
type: problem
summary: PyCBC's fd_taper needs a double-precision input but FilterBank templates are complex64, so mf_fast casts to complex128 before tapering.
status: worked-around
tags: [problem, templates, taper, precision]
sources: [mf_fast/templates.py, raw/docs/design-fast.md, raw/docs/fast-cpu-results.md]
updated: 2026-12-10
---
# Problem - fd_taper precision

**Symptom:** `pycbc.waveform.utils.fd_taper` builds its window in float64, so a complex64 series does not match it. FilterBank templates are complex64.

**Cause (`docs/design-fast.md` section 1):** "`fd_taper` needs a double-precision input (its window is float64). FilterBank templates are complex64, so they're cast to complex128 first. This is a usage constraint, not a bug."

**Workaround:** `tapered_template` (`mf_fast/templates.py:32`) casts the generated template to complex128 before both tapers (`:52-53`), and returns a complex128 array. Cost: the two `fd_taper`s, "the double-precision copy plus windows", took 1.39 s of the 431-template cache build (`docs/fast-cpu-results.md` section 4a, a non-timing-grade run).

**Where it can bite:** a precision mismatch between the tapered (double) and stock (single) template changes sigma^2 and SNR slightly; that difference is part of what check A and check B measure ([[Check A and check B]]). The tapered sigma^2 is "PyCBC's `sigmasq` of the tapered template" and differs from stock only through the high taper, at most 3e-6 per the design.

**Whether the session history had a different symptom** (a specific crash or dtype error) is not recorded in the docs I read: from session history only.

## Related
- [[Known problems]], [[mf_fast.templates]], [[Edge taper]], [[Design - fast path]].
