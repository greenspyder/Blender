# AUDIT_HIP_DRAG.md — hip drag (arrasto do quadril) on the bed

Date: 2026-12-09. Delivery audited: ZIP
`~/workspace/user/files/sandbox-ragdoll-hip-drag_37_zpyb.zip` (11,720,847 bytes,
178 files, SHA-256 `694062e256010ba8e460c98d3abd1242a5099a57fceaf98092590a45c1d2268a`),
extracted to `~/workspace/sandbox-ragdoll-hip-drag/`.
Binary: Godot 4.7.2 stock (`4.7.2.stable.official.ed1daf0bf`, same as the D1/D2
and liquid-jet audits). **One Godot process at a time**, headless.
Logs in `~/workspace/sandbox-ragdoll-hip-drag/logs/`; runner
`~/workspace/sandbox-ragdoll-hip-drag/run_audit.sh` (suite run1/run2, matrix1/matrix2,
repeat1/repeat2). Code read in `sandbox-ragdoll/scripts/mannequin.gd`,
`scripts/main.gd`, `tests/test_hip_drag.gd`, `tools/hip_drag_repeat.gd`,
`tools/hip_drag_probe.gd`, `README.md` (hip-drag section) and
`HANDOFF_HIP_DRAG.md` / `tasks/S3_hip_drag.md`.

## Verdict: VERIFIED WITH CAVEATS

The central claims reproduce exactly: `test_hip_drag` passes in both suite runs
with the handoff's distances to the millimetre; the 32-rep pass rates reproduce
exactly in two independent repeat runs (A back 31/32, B back 29/32, both forwards
32/32) with the same failure modes; the transition matrix is 798/800 with rows
bit-identical to the D2 base in both runs; the suite exit codes equal the D2 +
liquid-jet baseline in both runs; the JET output is identical; the mechanism
(4-step backward cycles, hand-plant lock, elbow-torque removal, closed loop on
measured depth) is in the code and scoped to bed poses only; neutrality holds
(0 new occurrences). The caveats are: (1) the perf p99 gate does not reproduce
in this VM (9th consecutive audit) — the handoff's 5.9 ms / 0.27% is not
confirmed here; measured ~20.8 ms / ~41%, essentially identical to the D2
audit's perf numbers, so it is the known VM artifact, not a regression;
(2) the body width across the bed measures 0.711 m here vs the README's 0.73 m
(0.019 m, minor; the bed width 0.90 m and the fit are unaffected);
(3) the "8/32 without the hand lock" figure was not independently reproduced
(it would require modifying the code); it is stated in the README and the lock
is confirmed present and essential to the mechanism.

## 1. Claim-by-claim verdicts

| # | claim (handoff) | measured | verdict |
|---|---|---|---|
| 1 | Hip drag done and in `main`; new `test_hip_drag` passes in both suite runs (exit 0) | run1 `test_hip_drag` exit 0; run2 `test_hip_drag` exit 0; RESULT PASS in both | **CONFIRMED** |
| 2 | Bed 0.45 m high, 1.96 x 0.90 m; length = lying body 1.751 m + 0.10 m each end, rounded up; width = minimum single bed; body occupies 0.73 m | Bed top 0.450 m, 1.960 x 0.900 m, front edge z 0.08; body_x −1.011..0.740 (span 1.751 m); 1.751 + 0.10 + 0.10 = 1.951 → 1.96 m; body_z 0.003..0.714 (span 0.711 m) vs README 0.73 m | **CONFIRMED** (body width 0.711 vs 0.73 m noted, §3) |
| 3 | Forward: single lift-and-shift (hands behind hips), then lower. Backward: 4-step cycles repeated per measured depth — (1) hands lift, (2) trunk leans back, hands placed under shoulders (measured lean 0.73 rad A, 0.76 rad B, NOT ~0.2 rad), (3) hip unloaded and shifted with hands locked, (4) body lowers; at end hands lift and body sits upright | Code: `bed_drag_fwd` (4 s) + `bed_drag_lower`; backward `bed_drag_raise` → `bed_drag_reach` → `bed_drag_back` (3 s, shift 0.12 m aimed 0.10 m further) → `bed_drag_lower`, repeated by `_drag_next` on measured depth (max 8 cycles, target + 0.04 m). Lean measured by probe: A 0.729 rad, B 0.758 rad at the reset pose (pelvis_y 0.590 / 0.580 m); after 300 frames of settling the pelvis sinks ~0.016 m and the lean reads 0.678 / 0.704 rad. Either way ~0.7 rad, far from ~0.2 rad. | **CONFIRMED** |
| 4 | Additions beyond the agreed scope, only in bed poses: planted-hands lock (Godot has no static friction; without it backward drag passes only 8/32 in B); no elbow torque spinning the forearm about its own axis (made B's forearm spin to 190 rad/s); cycle repetition by measured depth (each cycle gains 0–0.12 m) | Hand-plant lock `mannequin.gd:815–845` (`_hand_anchor`), gated on `BED_DRAG_KEEP_HANDS` or (`drag_lean_on` and `BED_DRAG_POSES`) — bed poses only. Constants match the README: wrist force 300 N/m, 15 N·s/m, at most 60 N (`BED_HAND_KP 300.0`, `BED_HAND_KD 15.0`, `BED_HAND_FMAX 60.0`); `BED_HAND_LOCK_MU 1.0`; `BED_REACH_FRAC 0.85`. Elbow-torque removal `mannequin.gd:2663` (`if seg_c.begins_with("forearm") and BED_ALL_POSES.has(current_pose)`), comment "spun B's forearm 8 → 190 rad/s" — bed poses only. Cycle repetition by measured depth confirmed in `main.gd` (`hip_drag_plan`, `_drag_cycle`, `_drag_next`; `BED_DRAG_MAX_CYCLES 8`, `BED_DRAG_MARGIN 0.04`). Backward average gain: A back 0.259 m / 4 cycles = 0.065 m/cycle; B back 0.272 m / 6 = 0.045 m/cycle — within 0–0.12 m. The "8/32 without the lock" figure is a README statement, not independently reproduced (no code modification). | **CONFIRMED** (8/32 figure stated, not reproduced) |
| 5 | Distances (`test_hip_drag`, depth from front edge at 0.08 m): A back 0.146 → 0.405 m (4 cycles); A forward 0.379 → 0.079 m (2); B back 0.120 → 0.392 m (6); B forward 0.379 → 0.095 m (1) | Run1 and run2 `test_hip_drag`, byte-identical DRAG lines: A back 0.146 → 0.405 m (4 cycles); A forward 0.379 → 0.079 m (2); B back 0.120 → 0.392 m (6); B forward 0.379 → 0.095 m (1). Pelvis load: A back lifting 0.10 / sitting 0.27; A forward 0.00 / −1.00; B back 0.28 / 0.30; B forward 0.00 / −1.00 (× body weight). Seg max 1.51–3.07 m/s (gate 10.0); step max 0.025–0.051 m (gate 0.3); trunk dot 0.934–0.985; settle 0.0009–0.0030 m; hands 0.400–0.428 m from the edge; stand-up done in both forwards (pelvis 0.728 / 0.710 m). | **CONFIRMED** (exact, both runs) |
| 6 | Success rates (32 reps per case): A back 31/32, A forward 32/32, B back 29/32, B forward 32/32. Almost all failures are the arm flailing (10–13 m/s); watchdog aborts and body falls back onto bed; in one failure B stopped at 0.345 m; five more fixes tried, none helped (listed in README) | `hip_drag_repeat -- 32`, two independent runs, byte-identical: repeat1 and repeat2 both A back 31/32, A forward 32/32, B back 29/32, B forward 32/32 (TOTAL failures 4). A back fail #31: blow-up forearm_l 13.00 m/s, step 0.217 m, depth 0.309 m < 0.35 m, trunk dot 0.01, fallen. B back fails: #2 upper_arm_r 10.79 m/s (blow-up 12.83 m/s, step 0.214 m), trunk dot 0.00, fallen; #26 forearm_l 10.00 m/s, depth 0.285 m, trunk dot 0.50, fallen; #27 depth 0.345 m < 0.35 m (the "stopped at 0.345 m" case). All blow-ups 10.00–13.00 m/s. Five fixes listed in README §"Hip drag open items": no twist torque on the upper arm either; capping the elbow torque; loading a hand only while it touches the bed; elbow damping; hand lock acting on the forearm's centre of mass. | **CONFIRMED** (exact, both repeat runs) |
| 7 | Criteria: matrix 798/800, rows bit-identical to base; suite (2 runs) exit codes match baseline, `test_hip_drag` exit 0 in both; jet output identical; perf p99 max 5.9 ms, worst case 0.27% of frames over 16.7 ms | Matrix: matrix1 and matrix2 both TOTAL failures 2 (798/800); PAIR lines (sorted) md5 `45783ecf4d8836f02642fbaab8db7979` in matrix1, matrix2, D2 `d2-matrix-off-run1` and `d2-matrix-off-run2` — bit-identical. The 2 failures are B standing>lying_face_down 14/16 (#1, #14, prone_hands wrist precondition), exactly as in the D2 audit. Suite: run1 and run2 exit codes identical to each other and to the D2 + jet baseline (see §2). `test_hip_drag` exit 0 in both. JET: all 21 JET lines identical in run1, run2, `lj-run1` and `lj-run2` (diff empty). Perf: p99 does NOT reproduce — measured lying p99 20.832 ms (run1) / 20.795 ms (run2), over-16.7 ms 250/600 (41.67%) in both; D2 audit measured 20.824 ms / 250 (41.67%). The handoff's 5.9 ms / 0.27% is not confirmed here. | **PARTIAL** (matrix, suite, jet confirmed; perf p99 not reproduced — known VM artifact, §3) |
| 8 | Neutrality: grep 0 occurrences of ROSE / BUBUROSTO / greenspyder / Blender in the sandbox code, tasks and docs | ROSE 2, BUBUROSTO 0, greenspyder 0, Blender 0. The 2 ROSE occurrences are pre-existing in `tasks/S2f_hand_coupling.md:67,71` — the same 2 the D2 audit documented. 0 new occurrences. | **CONFIRMED** |

## 2. Suite exit codes (run1 and run2 — identical)

26 invocations each (20 tests + 6 variants). Run1 and run2 agree on every code.

| test | run1 | run2 | D2 baseline |
|---|---|---|---|
| test_planner | 0 | 0 | 0 |
| test_foot_blowup | 0 | 0 | 0 |
| test_posture_settle | 0 | 0 | 0 |
| test_transitions | 0 | 0 | 0 |
| test_kneel_repeat | 0 | 0 | 0 |
| test_support | 0 | 0 | 0 |
| test_contact | 0 | 0 | 0 |
| test_ccd | 0 | 0 | 0 |
| test_hand | 0 | 0 | 0 |
| test_grip | 0 | 0 | 0 |
| test_grip_release | 0 | 0 | 0 |
| test_grip_hold | 0 | 0 | 0 |
| test_hand_coupling | 1 | 1 | 1 (flaky ~10–16%, known) |
| test_skin | 1 | 1 | 1 in 1/2 runs (known; here `dent changed the physics (0.00664782 m)`) |
| test_character | 0 | 0 | 0 |
| test_camera | 0 | 0 | 0 |
| test_perf | 1 | 1 | 1 (p99 gate, VM artifact — see §3) |
| test_balance | 1 | 1 | 1 (known; identical failure in both runs here and in D2: `B:hip strategy did not recover 1.0 m/s`, pelvis_y 0.121, trunk_dot 0.10, com_err_max 0.548) |
| test_liquid_jet | 0 | 0 | 0 |
| test_hip_drag | 0 | 0 | — (new) |
| test_foot_blowup_off | 1 | 1 | 1 (ablation; reproduces the 34.96 m/s / 0.583 m blow-up exactly) |
| test_grip_r | 1 | 1 | 1 (known; `bar slips 18.6 mm…`) |
| test_grip_release_r | 1 | 1 | 1 (known; `a hand body jumped 0.036 m`) |
| test_grip_hold_r | 0 | 0 | 0 |
| test_perf_jet | 1 | 1 | 1 (p99 gate, VM artifact) |
| test_perf_jet8 | 1 | 1 | 1 (p99 gate, VM artifact) |

No new suite failure vs the D2 + liquid-jet baseline. The hip-drag change
introduces zero regressions in the suite.

Notes on the non-zero codes:
- `test_hand_coupling` 1/1: the known flaky test (D2: ~10–16% in all trees).
  Not a regression.
- `test_skin` 1/1: the D2 audit recorded it failing 1/2 ("single occurrence,
  new"). Here it fails in both runs with the same message
  (`dent changed the physics (0.00664782 m)`). The skin test is sensitive to
  the dent/physics coupling; it is not a hip-drag regression (the hip drag
  does not touch the skin), but the 2/2 rate here vs 1/2 in D2 is recorded.
- `test_perf` / `test_perf_jet` / `test_perf_jet8` 1/1: the p99 gate. See §3.
- `test_balance` 1/1: the known D2 failure, byte-identical numbers
  (pelvis_y 0.121, trunk_dot 0.10, com_err_max 0.548) in run1, run2 and both
  D2 runs. Not a regression.
- `test_foot_blowup_off` 1/1: expected. The ablation (sole-load rules off)
  reproduces the documented S2g blow-up exactly: hands route, profile B,
  run #0, left foot 34.96 m/s, step 0.583 m — the same numbers as the
  `test_foot_blowup.gd` header and the D2 audit. This confirms the sole-load
  rules are what prevent that blow-up.

## 3. Divergences and caveats

**HD-1 — MEDIUM (perf).** The p99 gate does not reproduce in this VM — 9th
consecutive audit. Handoff claims frame p99 at most 5.9 ms with 0–0.27% of
frames over 16.7 ms. Measured here (`test_perf`, both runs): lying p50
13.834 / 13.842 ms, p95 20.763 / 20.755 ms, p99 20.832 / 20.795 ms,
max 23.012 / 24.090 ms, over-16.7 ms 250/600 (41.67%); transition p99
20.808 / 20.790 ms; 8 ragdolls p99 20.937 / 20.881 ms; hand grip p99
20.800 / 20.855 ms. The D2 audit measured lying p99 20.824 ms and
over-16.7 ms 250/600 (41.67%) — essentially identical to this audit.
The p50 (~13.84 ms) and the over-budget counts are stable across runs and
audits; the ~20.8 ms floor is the VM's periodic ~30–45 ms spike artifact
documented in the D1/D2/liquid-jet audits, not a code regression. The
handoff's 5.9 ms figure is therefore NOT confirmed here, and the perf claim
in the handoff should not be cited as reproduced. No perf regression vs D2.

**HD-2 — LOW (body width).** The README says "across the bed the body needs
0.73 m". The measured lying-body z span (`_measure_bed`, probe and
`test_hip_drag` BED line) is 0.003..0.714 m = 0.711 m. Difference 0.019 m
(2.6%). The bed width 0.90 m (standard single minimum) and the fit are
unaffected — the body fits with ~0.19 m to spare. Likely a rounding or
layout difference in the README's figure. No action required beyond
correcting the number if it is cited.

**HD-3 — LOW (lean measurement point).** The handoff's lean (0.73 rad A,
0.76 rad B) is measured at the reset pose. A probe measuring
`bed_reach_lean` after 300 frames of settling reads 0.678 rad (A) and
0.704 rad (B) because the pelvis sinks ~0.016 m while settling. At the
reset pose the probe reads 0.729 rad (A) and 0.758 rad (B) — the handoff's
values. Both readings confirm the substance (lean ~0.7 rad, not ~0.2 rad).
No discrepancy in the claim; the measurement point is recorded here so a
future check reproduces the number at the reset pose.

**HD-4 — LOW (8/32 without the hand lock).** The README states that without
the hand-plant lock the backward drag passes only 8/32 in B. This was not
independently reproduced: it would require disabling the lock in the code,
which the audit does not do. The lock is confirmed present, gated to bed
poses only, and its constants match the README. The figure is plausible
(the lock is the only thing holding the planted hands against Godot's lack
of static friction) but is cited as a README statement, not an audit
measurement.

## 4. Code verification (read, not just run)

- **Bed sizing** (`main.gd:_measure_bed`, `BED_PAD 0.10`, `BED_MIN_WIDTH 0.90`):
  bed 1.96 x 0.90 m from the lying body (x span 1.751 m + 0.10 m each end =
  1.951 m, rounded up). `SEAT_TOP 0.45`, front edge z 0.08. Bed replaces the
  support only in bed poses (`bed_sit`, `bed_lie`, `bed_longsit`,
  `bed_drag_*`); LIE_TOP, seat and chair unchanged.
- **Forward drag** (`main.gd:hip_drag_plan`, `bed_drag_fwd` 4 s, `bed_drag_lower`):
  from `bed_sit`, one lift and shift, virtual force leading the pelvis
  0.20 m past the target (`BED_DRAG_FWD = [1.0, 0.20, 4.0, 0.0]`).
- **Backward drag** (`main.gd:_drag_cycle`, `_drag_next`): cycles
  raise → reach → back (3 s, shift 0.12 m aimed 0.10 m further,
  `BED_DRAG_BACK = [0.12, 0.10, 3.0, 0.06]`) → lower; repeats while the
  measured depth is below target + 0.04 m (`BED_DRAG_MARGIN`), at most 8
  cycles. At the end the hands lift and the body sits up (`bed_sit`).
- **Hand-plant lock** (`mannequin.gd:815–845`, `_hand_anchor`): while the drag
  keeps the hands planted, each hand is held at its plant point by a
  horizontal wrist force capped by friction (1.0) × the hand's planned load.
  Gated on `BED_DRAG_KEEP_HANDS` (bed_drag_raise, bed_drag_lower) or
  (`drag_lean_on` and `BED_DRAG_POSES`) — bed poses only. Same class of fix
  as the foot-plant lock, which is not touched.
- **Wrist force** (`mannequin.gd:_update_drag_hands`): during raise and reach,
  a force at the wrist towards the moving target (300 N/m, 15 N·s/m, at most
  60 N) applied as shoulder and elbow joint torques (Jacobian transpose,
  equal and opposite, internal). `BED_REACH_FRAC 0.85` (arms 85% extended).
- **Elbow torque** (`mannequin.gd:2663`): no torque about the forearm's own
  axis when the current pose is in `BED_ALL_POSES` — bed poses only.
  Comment records the cause (B's forearm spun 8 → 190 rad/s).
- **Pelvis load** (`test_hip_drag.gd`): measured from Godot contact impulses
  as a fraction of body weight. A back lifting 0.10 / sitting 0.27 (separates);
  B back lifting 0.28 / sitting 0.30 (does not separate); both forwards
  sitting −1.00 (nonsensical negative). The reading is unreliable — see the
  recommendation on decision (c).
- **Feet** (`test_hip_drag.gd`, `FOOT_FLOOR 0.03`): B back feet 0.080 / 0.052 m
  above the floor (feet leave the floor); both forwards feet on the floor
  (−0.010..−0.007 m). The foot-height gate applies to the return to the edge,
  not to the backward drag — the test passes with B's feet off the floor.
- **Refused case**: `kneel>lying` with the `prone_hands` wrist inside the D1
  clearance is still refused (D1 precondition unchanged); the test reports
  the bed lying layout wrist clearance (0.164 / 0.199 m, need 0.155 m).
- **Scope**: the handoff's "nothing outside the bed poses changes" is
  consistent with the code read (all new mechanisms are gated on
  `BED_DRAG_POSES` / `BED_ALL_POSES` / `BED_DRAG_KEEP_HANDS`) and with the
  suite result (zero new failures vs the D2 baseline).

## 5. Neutrality

| term | occurrences | note |
|---|---|---|
| ROSE | 2 | Pre-existing in `tasks/S2f_hand_coupling.md:67,71` — the same 2 the D2 audit documented. 0 new. |
| BUBUROSTO | 0 | — |
| greenspyder | 0 | — |
| Blender | 0 | — |

Grep over the extracted `sandbox-ragdoll/` tree (scripts, tests, tools, tasks,
docs, README, handoff). No product code, captures, videos or references.
Neutrality holds.

## 6. Recommendation on the owner's 3 pending decisions

**(a) Is ~95% backward-drag success enough before returning to D3? — Yes,
proceed.** Measured: A back 31/32 (96.9%), B back 29/32 (90.6%), combined
60/64 (93.75%), identical in two independent 32-rep runs. The forward drag
is 32/32 in both profiles. All 4 failures in 64 backward runs are the same
single mode: an arm carrying a large planned load on a near-straight elbow
whips when its hand loses the bed for a frame (forearm/upper arm 10.00–
13.00 m/s); the watchdog aborts and the body falls back onto the bed
(trunk dot 0.00–0.50, "fallen") — a safe abort, not an explosion or a
teleport. The five fixes tried (README) did not help, so further work on
this mode has diminishing returns. D3's bed routes will use the drag as a
component; a ~6% abort rate on the backward leg, with a safe fallback
(the body stays on the bed), is acceptable for route work, and the abort
is detectable (the plan aborts with a reason). If a D3 route turns out to
depend on a backward drag that cannot abort, revisit then. Do not hold D3
for 100% here.

**(b) B's feet leaving the floor from ~0.25 m inward — Natural, not a defect.
No change.** Confirmed in the test: B back feet 0.080 / 0.052 m above the
floor at the end depth, while A back feet are −0.003 / 0.048 m. The cause is
geometric and stated in the README: B's shin + ankle (0.415 m) is shorter
than the knee's height when deep on this bed, so the feet cannot reach the
floor; only the hands carry the lift. The README cites the Sydney eSkills
transfer guide, which lists a bed so high that the feet miss the floor as a
common error — that is B's case deep on this bed. The bed height (0.45 m)
is the seat height, chosen so sitting on its edge is the existing seated
layout; changing it to keep B's feet down would break that. Accept the
feet-off-floor as the correct physics for B's proportions on this bed.
If a D3 route specifically needs B's feet planted, that route needs a
different technique or a lower support, not a fix to the drag.

**(c) The pelvis-load reading not distinguishing lifting from sitting in B —
Do not use it as a signal. Use the hand lock + trunk lean instead.**
Confirmed: B back lifting 0.28 vs sitting 0.30 (× body weight) — the two
numbers are within 0.02 and do not separate; both forward cases read a
nonsensical sitting load of −1.00. Godot's contact impulses are unreliable
for this (the same caveat is in the README's sole-load notes). The
"hips unloaded" claim in the test should not be read as proven by the
pelvis-load numbers. For D3, drive the "hip unloaded" decision from the
mechanism, not from the impulse reading: hands planted (hand-plant lock
engaged) + trunk leaned back (`bed_reach_lean` achieved) + the drag step
active. That combination is what actually unloads the hips (the contact
compensation gives the pelvis' load to the hands and feet). Do not add a
gate on the pelvis-load value, and do not try to "fix" the impulse reading
— it is a Godot limitation, not a drag defect.

## 7. Runs performed

- Import `--import --quit`: exit 0, clean (no errors).
- Suite run1: 26 invocations, ~1.7 h. Suite run2: 26 invocations, ~1.7 h
  (restarted once after a service restart killed the first attempt at
  `test_foot_blowup`; the restarted run2 is the one reported).
- Matrix `transition_repeat -- 16`: matrix1 (686 s, TOTAL failures 2) and
  matrix2 (856 s, TOTAL failures 2); the first matrix2 attempt was killed
  by a service restart at 32/60 pairs and was restarted from scratch.
- `hip_drag_repeat -- 32`: repeat1 (306 s, TOTAL failures 4) and repeat2
  (308 s, TOTAL failures 4) — byte-identical DRAG lines.
- Lean probes (`/tmp/lean_probe.gd`, `/tmp/lean_probe2.gd`): bed dimensions,
  body spans, `bed_reach_lean` at reset and after settling, both profiles.
- JET comparison: `grep ^JET` diff of run1 / run2 vs `lj-run1` / `lj-run2`
  (liquid-jet audit baseline) — empty diff, 21 lines each.
- Neutrality grep over the extracted tree; code read of the lock, the
  elbow-torque removal, the cycle loop, the bed sizing and the test gates.
- No sandbox code was modified. The original ZIP was not modified.

## 8. Sources

- `sandbox-ragdoll/HANDOFF_HIP_DRAG.md`, `tasks/S3_hip_drag.md`,
  `README.md` (§"Hip drag on the bed", §"Hip drag open items").
- `~/workspace/sandbox-ragdoll-d2/D2_AUDIT.md` and
  `~/workspace/sandbox-ragdoll-d2/logs/` (suite baseline, matrix base
  `d2-matrix-off-run1/run2`, perf numbers).
- `~/workspace/sandbox-ragdoll-liquid-jet/logs/lj-run1-test_liquid_jet.log`,
  `lj-run2-test_liquid_jet.log` (JET baseline).
- `~/workspace/sandbox-ragdoll-hip-drag/logs/` (all run1/run2/matrix1/matrix2/
  repeat1/repeat2 logs and exit-code files).
