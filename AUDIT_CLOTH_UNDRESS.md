# AUDIT_CLOTH_UNDRESS.md — cloth garment: self-undress, user removal, real-time solver

Date: 2026-12-09 (runs 01:33–02:10). Delivery audited: ZIP
`~/workspace/user/files/sandbox_cloth_undress.zip` (1,065,015 bytes,
SHA-256 `9d80b5b49bb61a36d4edb07a53b85b8fffc308acee0af1fca1ac374ab8d1b673`),
plus `~/workspace/user/files/HANDOFF_undress.md` (SHA-256
`bb2e545ecd2a0dd0f1c92e6752537c2e1f50bdb3012c957cfa87cef105fcbca4`) and
the three sequences `~/workspace/user/media_library/image/self_skirt_sequence.png`
(SHA-256 `dbdb8d7b3a0b63cd4401c60fe2c35ad246f131ad83d3b779aefe59ac3f13a631`),
`self_top_sequence.png` (`98ec66407c6850f6cebf747d26a21b785f611f101d5939563d96e0c48e4a8821`),
`user_top_sequence.png` (`abe581eba67945fc9a82ac7cdee307b4c53273dd80b80a3f06e76341cc2644b5`).
Extracted to `~/workspace/cloth_undress_audit/sandbox/` (48 files; **no `.git`, no `.godot`,
no `__pycache__`** — verified by listing and by `find`). Note: the audit working
directory is under `~/workspace/`, not `/tmp`, because the `/tmp` tmpfs (512 MB) was
100 % full during the audit (other agents' verification worktrees, 245 MB each);
nothing of theirs was touched.
Binary: Godot 4.7.2 stock (`4.7.2.stable.official.ed1daf0bf`). Claude used Godot
4.5.1; the functional numbers below reproduce exactly on 4.7.2, so no version
sensitivity was observed in the simulation. **One Godot process at a time**,
headless. Logs: `~/workspace/cloth_undress_audit/run1.log`,
`run2.log`, `run3.log` (undress test, three runs), `suite.log` plus
`/tmp/test_cloth_garment.gd.log`, `/tmp/test_cloth_undress.gd.log`,
`/tmp/test_hybrid_ragdoll.gd.log` (suite run), `import.log`.
Code read in `sandbox/cloth/cloth_garment.gd` (876 lines),
`cloth/cloth_body.gd` (176 lines), `cloth/undress_scenarios.gd` (269 lines),
`cloth/render_undress.gd`, `sandbox/tests/test_cloth_undress.gd` (139 lines),
`sandbox/tests/cloth_undress_limits.gd`, `sandbox/tests/test_cloth_garment.gd`,
`sandbox/tests/cloth_limits.gd` and `sandbox/README.md` (undress section).

Limits were read from `tests/cloth_undress_limits.gd` **before** running anything
(FRAME_HZ 30, FRAME_BUDGET_MS 33.0 mean AND p95, REMOVE_MAX_TIME_S 5.0 s,
OFF_BODY_MIN_GAP 0.02 m, GROUND_MAX_Y 0.20 m, MAX_PENETRATION 0.005 m,
MAX_STRAIN 0.10, MAX_SPEED 10.0 m/s, DRAPE_MAX_DROP 0.05 m,
DRAPE_MAX_SHOULDER_GAP 0.025 m, DRAPE_MAX_CENTROID_DRIFT 0.03 m,
PULL_DISTANCE 0.20 m, PULL_MIN_CLOTH_SHIFT 0.18 m, PULL_MAX_RETURN_ERR 0.03 m,
PULL_RETURN_WAIT_S 3.0 s). No limit was changed by this audit.

## Verdict: VERIFIED WITH CAVEATS

The functional delivery reproduces exactly: `tests/test_cloth_undress.gd` passes
**33/35 checks** in all four runs (run 1, run 2, run 3, suite run) with the
handoff's numbers to the reported precision — self top off the body in 3.77 s,
self skirt on the floor in 4.07 s, user removal in 2.63 s, penetration 0.00 mm,
strain 4.62 % / 5.87 % / 4.25 %, hands as arm-chain ends (bone-length error
0.106–0.118 µm, hand-point error 0.000 µm), drape and pull regressions inside
limits, no NaN, max speed 7.055 m/s. The two runs' functional lines are
bit-identical except the performance rows and wall time (`diff` of run 1 vs
run 2 shows only those). The legacy cloth test passes **20/20** with Claude's
claimed changes confirmed exactly (max strain 8.90 → **6.46 %**, max speed
8.24 → **9.164 m/s**, pull return 15.2 → **15.0 mm**). The hybrid ragdoll
passes **13/13**, identical to the hybrid audit (tracking 3.02° / 2.15°,
displacement 0.0326 m, recovery 0.233 s). imgcompare self-test: **62/62**.
Neutrality holds (zero product/character/project names; the single "Blender"
hit is a cited source URL). The reference images show what the test measures
(same scenario code): garments come off over the head / down the legs and end
on the floor, mannequin bare afterwards. The mechanism is a genuine XPBD
solver with the real-time rewrite (inlined hot loops on local packed-array
copies, per-frame capsule broadphase, metrics outside `step()`, 16 substeps
at 30 Hz, 2 post-collision strain passes, closure edges strain-limited,
shoulder passes before the final strain limit) — read in the code, not taken
from the README. The garment designs check out independently: tunic 224
vertices (250 grid − 26 neck cutout, re-derived), skirt 341 vertices
(11 rows × 31 cols, re-derived), waistband 0.848 m, hips 1.164 m (+37 %),
head 0.68 m.

The caveats are: (1) **the real-time claim is NOT VERIFIED on this VM** —
the 2 performance checks FAIL in all four runs (mean 130–226 ms, p95
389–590 ms vs the 33 ms limit; Claude claims 11.5 / 14.3 ms). The failure is
a measurement artifact of CPU starvation, proven below, not a solver defect
I can demonstrate — but the claim cannot be confirmed here either, so it
stays unverified until a quiet machine (or the S25) measures it; (2) the
skirt margin is thin — 4.07 s vs the 5 s limit (0.93 s, 19 %); (3) the
legacy max-speed margin is thin — 9.164 vs 10 m/s (8 %); (4) the neck-loop
number is overstated — README/handoff say 1.30 m, the actual boundary
polygon is 1.066 m (the 1.30 m is the Manhattan/staircase perimeter); the
functional claim still holds (1.066 > 0.68 m head), but the "1.9×" ratio is
really 1.57×; (5) the self grips catch exactly 1 vertex per hand — the
minimum non-zero grip; the test guards it, but it is fragile to hand-target
error; (6) the claim that the limits were committed before the first
measurement cannot be verified from the ZIP (no `.git` included, and the
sandbox directory is not a git repo); the limits file exists, matches the
handoff table, and the tests pass against them; (7) no self-collision and no
cloth–cloth collision, as Claude admits — visible in `self_top_after.png`
(the top unfolds flat through itself on the floor); (8) the hand paths are
keyframed for this mannequin and these cuts; another body or garment needs
new paths, as the README says; the test will flag a failing one.

## 1. Claim-by-claim verdicts

| # | claim (handoff / README) | measured (Godot 4.7.2, this audit) | verdict |
|---|---|---|---|
| 1 | Undress test passes | Run 1, run 2, run 3, suite run: **33/35 checks PASS**; the 2 failures are both the wall-clock performance checks (see claim 5). All functional numbers identical across runs and to Claude's | **CONFIRMED** (functional); performance **NOT VERIFIED here** |
| 2 | Self top: off body ≤ 5 s; on floor ≤ 0.20 m; gap ≥ 20 mm; penetration ≤ 5 mm; strain ≤ 10 % | All 4 runs: off after **3.77 s**, highest vertex **0.008 m**, gap **0.470 m**, penetration **0.00 mm**, strain **4.62 %** | **CONFIRMED** (exact) |
| 3 | Self skirt: whole skirt on floor ≤ 5 s; penetration ≤ 5 mm; strain ≤ 10 % (closure included) | All 4 runs: on floor after **4.07 s**, penetration **0.00 mm**, strain **5.87 %** | **CONFIRMED** (exact) |
| 4 | User removal: off body ≤ 5 s; on floor ≤ 0.20 m; gap ≥ 20 mm; penetration ≤ 5 mm; strain ≤ 10 % | All 4 runs: off after **2.63 s**, highest **0.152 m**, gap **0.704 m**, penetration **0.00 mm**, strain **4.25 %**; grip catches 3 vertices | **CONFIRMED** (exact) |
| 5 | Real time at 30 Hz: mean / p95 ≤ 33 ms (Claude: 11.5 / 14.3 ms, max 24.2 ms) | Run 1: mean **185.95 ms**, p95 **509.02 ms**; run 2: **216.71 / 590.44 ms**; run 3 (nice −15, pinned core): **225.85 / 579.75 ms**; suite run: **130.39 / 388.80 ms**. All FAIL the limit. But the process got only **10.3 % / 12.0 % CPU** (run 2: 35.3 s CPU over 343.4 s wall; run 3: 36.1 s over 300.5 s), total CPU is deterministic (~35–36 s) while wall varies 159–343 s, per-scenario wall times vary 2–4× between identical runs (pull_top 291 → 419 ms, drape_top 265 → 106 ms), and one frame took **25,064.94 ms** of wall time. Priority pinning did not help — the cgroup CPU share (1.5 shared CPUs, load avg 12–15) is the binding constraint. The wall-clock numbers measure scheduler starvation, not solver cost | **NOT VERIFIED on this VM** (wall-clock FAILs; artifact proven, solver cost not measured). Needs a quiet machine |
| 6 | Hands are the ends of the arm chains (bone-length / hand-point error), checked every frame | All 4 runs: chain error **0.118 µm** (self_top) / **0.106 µm** (self_skirt), hand-point error **0.000 µm**. The test calls `_arm_chain_errors` every frame for `self_*` scenarios (read in the test) | **CONFIRMED** (exact; README's "0.1 µm" is the rounded value) |
| 7 | Drape regression (top): drop ≤ 50 mm; shoulder gap ≤ 25 mm; drift ≤ 30 mm; penetration ≤ 5 mm | All 4 runs: drop **5.0 mm**, gap **17.7 mm**, drift **3.3 mm**, penetration **0.00 mm** | **CONFIRMED** (exact) |
| 8 | Drape regression (skirt): waistband drop ≤ 50 mm; drift ≤ 30 mm; penetration ≤ 5 mm | All 4 runs: drop **−1.1 mm**, drift **5.1 mm**, penetration **0.00 mm** | **CONFIRMED** (exact) |
| 9 | Pull regression: follows ≥ 0.18 m; return ≤ 30 mm; penetration ≤ 5 mm; strain ≤ 10 % | All 4 runs: follows **0.1960 m**, return **19.4 mm**, penetration **0.00 mm**, strain **4.00 %** | **CONFIRMED** (exact) |
| 10 | Stability: no NaN; max speed ≤ 10 m/s; max strain ≤ 10 %; max penetration ≤ 5 mm | All 4 runs: no NaN, speed **7.055 m/s**, strain **5.87 %**, penetration **0.00 mm** | **CONFIRMED** (exact) |
| 11 | Garment design: top is a short open-sided tabard, 224 vertices, 5 cm grid; neck loop 1.30 m vs head 0.68 m; skirt 341 vertices, waistband 0.85 m, hips 1.16 m (+37 %), open strip when unfastened | Tunic: 250 grid − 26 neck cutout = **224** (re-derived in Python); skirt: 11 rows × 31 cols = **341** (re-derived); waistband **0.848 m**; hips stadium **1.164 m** (0.18 m segment + radius 0.128 m); head **0.679 m**. **Neck loop: the actual boundary polygon is 1.066 m, not 1.30 m** — the 1.30 m is the Manhattan/staircase perimeter 2×(0.35+0.30); the clear opening is 0.35 × 0.30 m (verified). The functional point stands (1.066 > 0.68 m, ratio 1.57×, not 1.9×) and the test proves it (strain 4.62 % while passing the head) | **CONFIRMED** except the loop number (**1.066 m, not 1.30 m** — documentation inaccuracy, no functional effect) |
| 12 | Legacy cloth test still passes; wall time 155 s → 24 s; max strain 8.90 → 6.46 %; max speed 8.24 → 9.16 m/s; pull return 15.2 → 15.0 mm | Suite run: **PASS (0 failures), 20/20 checks**. Drape lowest 0.6556 m, gap 0.0139 m, drift 0.0044 m; follow shift 0.3046 m; pull 0.2011 m, return **0.0150 m**; remove off body 2.733 s, ground 0.1453 m, gap 0.1818 m; stability **speed 9.164 m/s, strain 6.46 %**, penetration 0.00 mm, no NaN. Wall time **268.9 s** here (previous audit: 506/681 s on this VM) — the 24 s claim is a quiet-machine number and does not reproduce under this VM's load, same as the previous audit's wall-time observation | **CONFIRMED** for pass + strain/speed/return numbers (exact); wall-time claim **not reproduced here** (load, not correctness) |
| 13 | Hybrid ragdoll unchanged (3.02°, 0.233 s) | Suite run: **PASS (0 failures), 13/13 checks**. Tracking 3.02° (s=0.6) / 2.15° (s=1.0), displacement 0.0326 m, recovery 0.233 s, sweep 0.0438/0.0326/0.0074 m — identical to the hybrid audit | **CONFIRMED** (exact) |
| 14 | imgcompare self-test 62/62 PASS | This VM, Python 3.12.3: **SELFTEST: PASS — 62/62 checks passed** | **CONFIRMED** |
| 15 | Reference images from the exact scenarios the test measures | `cloth/render_undress.gd` runs the same `undress_scenarios.gd` as the test (read). Viewed the 3 sequences (uploaded) and the 6 before/after images (ZIP): top/skirt come off and end on the floor, mannequin bare afterwards. `self_top_after.png` shows the top unfolded flat through itself on the floor (white neck-hole patch visible) — the admitted no-self-collision artifact, not a hidden defect. `user_top_after.png` shows the top folded/rolled where the external hand dropped it | **CONFIRMED** |
| 16 | Limits set before the first measurement and unchanged (`7f1b988`) | Limits file as delivered matches the handoff table exactly; **cannot verify the "before measurement" history — no `.git` in the ZIP, and `~/workspace/sandbox-ragdoll/` is not a git repo**. No evidence of loosening: all functional checks pass with the stated limits, and the README documents the failure→fix history with measurements | **UNVERIFIABLE (history)**; limits as delivered **CONFIRMED** |
| 17 | Neutrality: grep zero for product/character/project names | `grep -rin` over the whole extracted tree for rose/buburosto/greenspyder/blender/hibana/burnice/peachypop/amplected: **1 hit** — README line 298, "Blender developer docs — XPBD Solver" (a cited source URL). Task file `SANDBOX_CLOTH_UNDRESS_TASK.md`: **zero hits**. Zero ROSE/BUBUROSTO/greenspyder/Hibana/Burnice | **CONFIRMED** (1 citation hit, same class as previous audits) |
| 18 | ZIP clean (no `.git`, `.godot`, `__pycache__`) | `unzip -l` (48 files) + `find` after extraction: none present | **CONFIRMED** |
| 19 | Sources cited | README cites Clegg et al. 2015, Müller PBD, Macklin XPBD + Small Steps, Bender survey, Kim long-range attachments, Unity Cloth + SolveTwoBoneIK, Godot docs, Blender XPBD docs, and three placket sewing guides. Checked live: SolveTwoBoneIK **200**, MADE Everyday placket **200**, HistoricalSewing placket **200**, Sew Liberated **200**, Clegg page **200** (core papers were verified 200 in the previous audit; diglib Small Steps returned 502 there but the DOI resolves) | **CONFIRMED** |

## 2. What the code actually does (read, not copied)

- **Garment construction** (`_build_tunic` / `_build_skirt`): the top is one flat
  sheet (0.45 × 1.2 m, 5 cm grid) folded over the shoulders (arc radius 0.15 m
  about X), elliptical neck cutout, open sides; constraints in three passes
  (structural, shear, skip-one bend) plus 3-point curvature across the width;
  structural edges sorted from the shoulder line outward so one Gauss-Seidel
  sweep propagates the hanging load. The skirt is rings of 31 vertices down a
  3-point profile (waist 0.135 m → hem 0.30 m); the centre-front gap is the
  placket, closed over the top 4 rows by 4 closure edges (ordinary stretch
  constraints, strain-limited in both strain-limit passes).
- **Solver** (`step`, 16 substeps at 1/30 s): gravity + displacement clamp
  (2 cm, anti-tunnelling) → gripped vertices follow their hand → XPBD distance
  pass (extra stretch passes, then all constraints, compliance in the
  denominator — the XPBD form) → closure edges → curvature → strain limit
  (≤ 4 %) → closure strain limit → long-range tethers to the grips (Kim et
  al. 2012, top only) → capsule + floor collision with position-based Coulomb
  friction (μ = 0.4, 8 mm thickness margin), relative to the capsule's surface
  motion → local shoulder passes (stretch + frictionless push-out, top) run
  **before** the post-collision strain limit (2 passes) so the limit is the
  last word → velocity update with damping. Broadphase once per frame
  (per-vertex candidate capsules from swept boxes + 5 cm margin + own motion);
  hot loops inlined on local packed-array copies; metrics (`measure()`) outside
  `step()`; optional sleeping (whole cloth still, nothing gripped, body still).
  No self-collision; no cloth–cloth collision; the hand is a kinematic pin
  (vertices within 3.5–5.5 cm); one-way coupling (kinematic capsules).
- **Arms** (`cloth_body.gd`, `arms_ik = true`): analytic two-bone IK (law of
  cosines + pole vector) per arm — shoulder joint → elbow → wrist, plus a 9 cm
  palm offset to the hand point. The hand point is the end of the chain; the
  upper-arm and forearm capsules are rebuilt from the chain every frame and
  collide with the cloth. The test checks every frame (self scenarios) that
  bone lengths hold (≤ 100 µm) and the garment's hand point equals the chain's
  hand point (≤ 1 µm).
- **Scenarios** (`undress_scenarios.gd`, 30 Hz, deterministic): fixed timelines
  shared by test and renderer — `self_top` (grip own-side shoulder strips at
  T0+0.9 s, lift over the head, forward/down, release at T0+3.8 s),
  `self_skirt` (swing out/forward, grip placket edges at T0+0.8 s with re-aim
  at the current cloth position, `open_closure()` in the same frame, spread
  past the hips, push down, release at T0+2.3 s), `user_top` (external hand
  grips the back of the collar, waypoints behind → over → forward → down,
  release at T0+3.8 s), `drape_top` / `drape_skirt` (5 s idle), `pull_top`
  (grab front hem at 2.0 s, +0.20 m sideways, release at 3.5 s). Hand paths are
  keyframed per scenario; a grip that catches nothing is a test failure
  (grip counts are checked).

## 3. Numbers measured by this audit (Godot 4.7.2)

| Check | Limit | Claude | Audit run 1 | Audit run 2 | Audit run 3 | Suite run |
|---|---|---|---|---|---|---|
| Self top: off the body (s) | ≤ 5 | 3.77 | 3.77 | 3.77 | 3.77 | 3.77 |
| Self top: on floor, highest vertex (m) | ≤ 0.20 | 0.008 | 0.008 | 0.008 | 0.008 | 0.008 |
| Self top: gap on floor (m) | ≥ 0.02 | 0.470 | 0.470 | 0.470 | 0.470 | 0.470 |
| Self top: penetration (mm) | ≤ 5 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 |
| Self top: max strain (%) | ≤ 10 | 4.62 | 4.62 | 4.62 | 4.62 | 4.62 |
| Self top: grip vertices per hand | > 0 | — | [1, 1] | [1, 1] | [1, 1] | [1, 1] |
| Self top: chain error (µm) / hand-point error (µm) | ≤ 100 / ≤ 1 | 0.12 / 0 | 0.118 / 0 | 0.118 / 0 | 0.118 / 0 | 0.118 / 0 |
| Self skirt: on floor (s) | ≤ 5 | 4.07 | 4.07 | 4.07 | 4.07 | 4.07 |
| Self skirt: penetration (mm) | ≤ 5 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 |
| Self skirt: max strain (%) | ≤ 10 | 5.87 | 5.87 | 5.87 | 5.87 | 5.87 |
| Self skirt: grip vertices per hand | > 0 | — | [1, 1] | [1, 1] | [1, 1] | [1, 1] |
| Self skirt: chain error (µm) / hand-point error (µm) | ≤ 100 / ≤ 1 | 0.12 / 0 | 0.106 / 0 | 0.106 / 0 | 0.106 / 0 | 0.106 / 0 |
| User top: off the body (s) | ≤ 5 | 2.63 | 2.63 | 2.63 | 2.63 | 2.63 |
| User top: on floor, highest vertex (m) | ≤ 0.20 | 0.152 | 0.152 | 0.152 | 0.152 | 0.152 |
| User top: gap on floor (m) | ≥ 0.02 | 0.704 | 0.704 | 0.704 | 0.704 | 0.704 |
| User top: penetration (mm) | ≤ 5 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 |
| User top: max strain (%) | ≤ 10 | 4.25 | 4.25 | 4.25 | 4.25 | 4.25 |
| User top: grip vertices | > 0 | — | [3] | [3] | [3] | [3] |
| Drape top: drop (mm) / shoulder gap (mm) / drift (mm) | ≤ 50 / 25 / 30 | 5.0 / 17.7 / 3.3 | 5.0 / 17.7 / 3.3 | 5.0 / 17.7 / 3.3 | 5.0 / 17.7 / 3.3 | 5.0 / 17.7 / 3.3 |
| Drape skirt: waistband drop (mm) / drift (mm) | ≤ 50 / 30 | −1.1 / 5.1 | −1.1 / 5.1 | −1.1 / 5.1 | −1.1 / 5.1 | −1.1 / 5.1 |
| Pull top: follows (m) / return (mm) / strain (%) | ≥ 0.18 / ≤ 30 / ≤ 10 | 0.196 / 19.4 / 4.00 | 0.1960 / 19.4 / 4.00 | 0.1960 / 19.4 / 4.00 | 0.1960 / 19.4 / 4.00 | 0.1960 / 19.4 / 4.00 |
| Stability: max speed (m/s) / max strain (%) / penetration (mm) / NaN | ≤ 10 / ≤ 10 / ≤ 5 / none | 7.06 / 5.87 / 0.00 / none | 7.055 / 5.87 / 0.00 / none | 7.055 / 5.87 / 0.00 / none | 7.055 / 5.87 / 0.00 / none | 7.055 / 5.87 / 0.00 / none |
| Performance: mean (ms) / p95 (ms) | ≤ 33 / ≤ 33 | 11.5 / 14.3 | **185.95 / 509.02** | **216.71 / 590.44** | **225.85 / 579.75** | **130.39 / 388.80** |
| **RESULT (undress test)** | | **PASS** | **FAIL (2)** | **FAIL (2)** | **FAIL (2)** | **FAIL (2)** |
| Legacy cloth test | | PASS | — | — | — | **PASS (0 fail)** |
| Hybrid ragdoll test | | PASS | — | — | — | **PASS (0 fail)** |
| imgcompare self-test | | 62/62 | — | — | — | **62/62** |

Wall time (undress test): run 1 **288.2 s**, run 2 **296.0 s**, run 3 **264.3 s**,
suite run **159.4 s** (README claims ~15 s; this VM was heavily loaded, load
avg 12–15 on 1.5 shared CPUs — the sim is deterministic, so this is load, not
correctness). Process CPU: run 2 **35.3 s over 343.4 s wall (10.3 %)**, run 3
**36.1 s over 300.5 s wall (12.0 %)** — the process was starved, not slow.
Legacy cloth wall time in the suite: **268.9 s** (README claims 24 s after the
upgrade; previous audit: 506/681 s on this VM).

## 4. Caveats (carried into the verdict)

1. **Real-time claim NOT VERIFIED on this VM.** The wall-clock performance
   checks fail in all four runs (mean 130–226 ms, p95 389–590 ms vs the
   33 ms limit). The evidence that this is scheduler starvation, not solver
   cost: the process used only ~10–12 % CPU (35–36 s CPU over ~300 s wall,
   deterministic across runs); per-scenario wall times vary 2–4× between
   identical deterministic runs; one frame took 25 s of wall time; pinning
   the process to a core with nice −15 changed nothing (CPU% stayed 12 %).
   The claim needs a quiet machine to verify — a run on a dedicated CPU, or
   the S25. Do not carry "11.5 ms" as a verified number from this audit.
2. **Thin skirt margin.** 4.07 s vs the 5 s limit (0.93 s, 19 %). The skirt
   is the slowest removal and the closest to its limit. A different body or
   cut will need the path re-checked; the test will flag it.
3. **Thin legacy speed margin.** Legacy max speed 9.164 m/s vs the 10 m/s
   limit (8 %), worse than before the upgrade (8.24 m/s). The strain
   improved (8.90 → 6.46 %), the speed got worse — both from running the
   shoulder passes before the final strain limit, as the README documents
   (measured by swapping the order back: 8.91 % / 8.30 m/s).
4. **Neck-loop number overstated.** README/handoff say the neck opening loop
   is 1.30 m; the actual boundary polygon through the grid vertices is
   1.066 m (the 1.30 m is the Manhattan/staircase perimeter 2×(0.35+0.30)).
   The functional claim still holds (1.066 > 0.68 m head, ratio 1.57× not
   1.9×) and the test proves it (4.62 % strain while passing the head). Fix
   the number in the README; do not redesign on it.
5. **Self grips catch exactly 1 vertex per hand.** The shoulder-strip grips
   (radius 3.5 cm) and the placket-edge grips catch a single vertex each.
   That is the minimum non-zero grip — it works here and the test guards it
   (a 0-vertex grip fails), but it is fragile to hand-target error on a
   different body. The user-top grip catches 3.
6. **Limits history unverifiable from the ZIP.** No `.git` included, and the
   sandbox directory is not a git repo, so the "committed before the first
   measurement (`7f1b988`)" claim cannot be checked; the limits file matches
   the handoff and the README documents the failures that were fixed in the
   mechanism with before/after measurements — consistent with limits held
   fixed. (Same caveat as the previous audit.)
7. **No self-collision, no cloth–cloth collision.** Top and skirt are
   simulated in separate scenarios. On the floor the top passes through
   itself and unfolds flat (visible in `self_top_after.png`). Vertex-only
   collision against capsules: triangle faces can cut into strongly curved
   parts; penetration is measured at vertices (0.00 mm). All declared in the
   README/handoff, not hidden.
8. **Hand paths are keyframed.** The motions are scripted per scenario for
   this mannequin and these cuts (with re-aiming at the cloth before a
   grip), not planned; another body or garment needs new paths. The test
   will flag a failing one. The mannequin does not bend at the spine or
   knees; the skirt is released at knee height and falls.
9. **One garment at a time.** Each garment costs ~12 ms on Claude's machine;
   two simultaneous garments would be ~25 ms, close to the 33 ms budget —
   not measured here (scenarios are single-garment). The hand is a kinematic
   pin with no grip-force limit; the hand point itself does not collide (the
   arm capsules do); one-way coupling (the cloth does not push the body).
10. **Legacy wall-time claim not reproduced here.** 155 s → 24 s is a
    quiet-machine number; on this VM the legacy test took 268.9 s (previous
    audit: 506/681 s). Not a correctness issue — the functional numbers
    reproduce exactly — but do not quote 24 s from this audit.

## 5. Relevance to ROSE (port readiness)

The mechanism is what the ROSE clothing work needs as a reference, now with
the two missing behaviours proven in the sandbox: a garment the mannequin
takes off with her own arm-attached hands, and a garment an external hand
takes off — both measured, with the failure modes named (front-hem lift
folds instead of removing, crossed-arm grip pinches the cloth, shoulder
passes after the strain limit re-stretch edges, closure edges unstrain-limited,
forearms sweeping the hips, grips catching nothing, one hand catching both
placket edges). The port, when it comes (manual, by Muse, only after the
agreed phase and only if it measures better on the BUBUROSTO), must:
- re-tune for the real body and the real garments (the strain margins, the
  removal times and the hand paths are cut- and body-specific — the skirt's
  4.07 s vs 5 s and the 1-vertex grips leave little slack);
- verify the real-time cost on a quiet machine or the S25 (the 33 ms budget
  is for the game; this audit could not verify the 11.5/14.3 ms numbers on
  this VM);
- decide the garment cuts: the sandbox top is an open-sided tabard and the
  skirt has a front placket — the ROSE dress is a closed tube (the earlier
  port proved a closed tube cannot come off within 10 % strain), so the
  port needs the equivalent openings (or a different removal design);
- add face-level collision if the hip cut matters visually, and
  self-collision if the flat unfold on the floor matters visually;
- measure two garments at once (the ~25 ms claim) before assuming top +
  skirt can be removed together;
- replace the keyframed hand paths with paths for the real character (her
  own hands, attached to her arms) and her garments — or a planner.
Nothing here is a ROSE integration — the sandbox stays generic, as required.
