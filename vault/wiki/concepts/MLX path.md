---
type: concept
summary: "The MLX path filters at full length (2^20) on the GPU with untapered stock templates, as a baseline for how much matchedfilter's short blocks add."
status: current
tags: [mlx, gpu, baseline]
aliases: [MLX, MLX full length]
sources: [raw/docs/design-fast.md, raw/docs/short-templates-step3.md, raw/docs/short-templates-5000.md, raw/docs/throughput-results.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# MLX path

Apple's MLX array library (version 0.32.2) used the standard way on the GPU: per (template, segment), multiply, inverse FFT at 2^20, |z|^2 and a per-bin threshold, in batches (B8 = batch 8). It separates the gain from [[matchedfilter library]] fusion from the gain from shorter transforms. MLX cannot even be imported inside the sandbox, so it runs only unsandboxed, after approval ([[Working rules]]). Template caches are a separate large file ([[Disk and caches]]).

## Key facts
- **Lossless against stock:** 6,500 of 6,500 triggers at 5,000 templates, max 1.9e-6; at 403, 1.8e-6.
- **Filter step (measured):** 35.04 s at 5,000 templates, 7.01 ms per template, 6.1x stock; at 403 templates 3.08 s, 5.6-5.8x (the 5.6x is slightly low because it includes PSD variation; the step 3 doc gives 5.8x with 3.09 s).
- **Whole job:** 13.17 s at 403 (2.72x); 59.4 s at 5,000 (5.5x).
- **Per Mac:** 8 MLX jobs did 981 jobs/h on the C3 job on 9-10 Nov (979 on 19 Nov), limited by the GPU, 89% busy (docs/throughput-results.md); 1,037 on the 403-template job on 30 Nov; at 19 Nov the same code on MLX's CPU device did 363 (C8).
- On the full C3 job it matches stock within 1e-5 (gate: 221,314 of 221,314 triggers, SNR max 2.4e-6).

## Related
- [[Throughput]], [[Speed-up reporting]], [[MLX results]], [[Design - MLX backend]], [[mf_fast.mlx_backend]]
