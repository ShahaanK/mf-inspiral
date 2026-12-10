---
type: concept
summary: "Overlap-save filters long data in overlapping blocks and keeps only each block's valid part; run_series and run_blocks in matchedfilter do this."
status: current
tags: [blocks, algorithm]
aliases: [Overlap save, run_series]
sources: [raw/docs/matchedfilter-internals.md, raw/docs/design-fast.md, raw/docs/short-templates-step1.md]
updated: 2026-12-10
---
# Overlap-save

Filtering a long series with a short transform: cut the data into blocks that overlap by the template's length, filter each block, and keep only the part not corrupted by wrap-around (the valid window). The [[matchedfilter library]]'s `run_series` takes a block layout from the caller, does the forward FFT of each block on the device, and gives each block its own window `[win_start, win_end)` so bins sit on a global grid. Output is `[block][template][bin]`.

## Key facts
- In mf_fast, windows are whole 2,048-sample bins, so no PyCBC bin is split across blocks. The last block is clipped at the analyse stop, giving the same partial last bin as PyCBC (docs/design-fast.md section 5).
- Per block: `valid = floor((n - support)/2048) * 2048` ([[Block size]]).
- After filtering, mf_fast stitches block peaks into the segment's bins and applies the symmetric clustering rule per template; stitching cost 0.92 s per job until batched stitching cut it to 0.011 s on 30 Nov (docs/short-templates-final-30nov.md, bit-identical output).
- Short blocks are only correct with a template that can be truncated: see [[Edge taper]] and [[Padding rule]].
- **Suspected bug #1** concerns `run_blocks` normalisation ([[Suspected bugs]]); this project pre-scales templates per segment instead ([[PSD and sigmasq]]).

## Related
- [[Matched filtering]], [[Peak mode]], [[mf_fast.search]]
