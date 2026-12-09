# AUDIT_CLOTH.md — cloth garment: move and remove

Date: 2026-12-09. Delivery audited: ZIP
`~/workspace/user/files/sandbox_cloth.zip` (561,838 bytes,
SHA-256 `a39aa49828b58184350e0e454c30648fc36e9cc9ea99ea095df5ad2b34ac7092`),
plus `~/workspace/user/files/HANDOFF_cloth.md` (SHA-256
`fc3c58601f4fc7c018521691eab6215fd070cd21a747f2252046c3ce22d8f303`) and
`~/workspace/user/media_library/image/overview.png` (160,409 bytes).
Extracted to `/tmp/cloth_audit/sandbox/` (42 files; **no `.git`, no `.godot`,
no `__pycache__`** — verified by listing and by `find`).
Binary: Godot 4.7.2 stock (`4.7.2.stable.official.ed1daf0bf`). Claude used Godot
4.5.1; the numbers below reproduce exactly on 4.7.2, so no version sensitivity
was observed. **One Godot process at a time**, headless, `--fixed-fps 60`.
Logs: `/tmp/cloth_audit/run1.log`, `/tmp/cloth_audit/run2.log` (cloth test,
two runs), `/tmp/cloth_audit/hybrid_run2.log` (hybrid regression test).
Code read in `sandbox/cloth/cloth_garment.gd` (499 lines),
`cloth/cloth_body.gd` (62 lines), `cloth/cloth_scenarios.gd` (140 lines),
`cloth/render_cloth.gd`, `sandbox/tests/test_cloth_garment.gd` (139 lines),
`sandbox/tests/cloth_limits.gd` and `sandbox/README.md` (cloth section).

Limits were read from `tests/cloth_limits.gd` **before** running anything
(DRAPE_MIN_LOWEST_Y 0.55 m, DRAPE_MAX_SHOULDER_GAP 0.025 m,
DRAPE_MAX_CENTROID_DRIFT 0.03 m, FOLLOW_BODY_SHIFT 0.30 m,
FOLLOW_MAX_CENTROID_ERR 0.05 m, PULL_DISTANCE 0.20 m,
PULL_MIN_CLOTH_SHIFT 0.18 m, PULL_MAX_RETURN_ERR 0.03 m,
REMOVE_MAX_TIME_S 5.0 s, OFF_BODY_MIN_GAP 0.02 m, GROUND_MAX_Y 0.20 m,
MAX_PENETRATION 0.005 m, MAX_STRAIN 0.10, MAX_SPEED 10.0 m/s).
No limit was changed by this audit.

## Verdict: VERIFIED WITH CAVEATS

The central claims reproduce exactly: `tests/test_cloth_garment.gd` passes in
both runs (exit 0, `RESULT: PASS (0 failure(s))`, **21/21 checks**) with the
handoff's numbers to the reported precision — drape lowest vertex 0.6556 m,
shoulder gap 13.9 mm, drift 4.8 mm; follow shift 0.3050 m; pull 0.2010 m with
15.2 mm return and 4.68 % strain; removal off the body in 2.733 s, on the
ground at 0.1438 m with 179 mm gap; max strain 8.90 %, max speed 8.243 m/s,
penetration 0.00 mm, no NaN. The two runs are bit-identical (`diff` of the two
logs shows only the wall-time line). The mechanism is a genuine XPBD solver
(one Gauss-Seidel pass per substep with compliance in the denominator,
"Small Steps", plus strain limiting, long-range tethers, a 3-point curvature
constraint and shoulder-region refinement passes; analytic capsule collision
with position-based Coulomb friction) — read in the code, not taken from the
README. The garment is 477 vertices on a 4 cm grid with 885 structural edges,
both counts independently re-derived from the build parameters. The reference
images show what the test measures (same scripted scenarios): the hem follows
the hand and returns on release; the garment goes over the head and ends on
the floor. Neutrality holds (zero product/character/project names; the single
"Blender" hit is a cited source URL). The caveats are: (1) the peak-strain
margin is thin — 8.90 % vs the 10 % limit (1.1 pp) — and the removal path is
tuned to this mannequin and cut, as the README says; (2) collision is
per-vertex only, so triangle faces can cut slightly into curved body parts
between vertices (visible at the hip in `pull_after.png`, as Claude admits);
the task's limit is vertex penetration, which is 0.00 mm; (3) the regression
matrix is incomplete — the original D1/D2/liquid/hip-drag/grip suite is not
in this environment (Claude admits this); what is here passes (cloth ×2,
hybrid, imgcompare 62/62); (4) the claim that the limits were committed
before the first measurement cannot be verified from the ZIP (no `.git`
included); the limits file exists, matches the handoff table, and the test
passes against them; (5) wall time here was 506 s / 681 s per run, not the
~2.5 min in the README — this VM was heavily loaded (many parallel agents,
1.5 shared CPUs) and the sim is deterministic, so this is a load observation,
not a correctness issue; (6) the solver is ~100 ms/frame in GDScript by
Claude's measurement — a measurable reference, not real-time, as he states.

## 1. Claim-by-claim verdicts

| # | claim (handoff / README) | measured (Godot 4.7.2, this audit) | verdict |
|---|---|---|---|
| 1 | Cloth test passes, 21 checks | Run 1 and run 2: exit 0, `RESULT: PASS (0 failure(s))`, 21/21; logs bit-identical except wall time | **CONFIRMED** |
| 2 | Tunic: front/back panels joined over shoulders, open neck, open sides, 4 cm grid, 477 vertices | `cloth_garment.gd` `_build()`: half_width 0.22, half_length 0.84, spacing 0.04, neck ellipse (0.14 × 0.15). Independent Python replication of the grid loop with doubles: 516 grid points − 39 neck-cutout = **477 kept**; structural edges **885** (README claim), shear 826, bend 817 | **CONFIRMED** (independently re-derived) |
| 3 | Mannequin: capsules, sloped shoulders (~15°) | `cloth_body.gd`: 15 capsules; shoulder capsules run (0, 1.47, 0) → (±0.19, 1.42, 0), i.e. 0.05 m drop over 0.19 m ≈ 15° | **CONFIRMED** |
| 4 | Solver: own XPBD in GDScript, not SoftBody3D (Godot docs warn of bugs, recommend Jolt; project uses GodotPhysics); analytic capsule collision | `cloth_garment.gd` `step()`: 10 substeps; per substep gravity → displacement clamp → grabbed vertices follow hand → XPBD distance pass (`_solve_one`/`_solve_range` with `ccomp * inv_dt2` in the denominator — the XPBD compliance form) → curvature → strain limit → tethers → capsule+floor collision with friction → velocities. `_collide` uses closest point on segment + push-out + Coulomb friction. No SoftBody3D anywhere | **CONFIRMED** (code read) |
| 5 | Drape 5 s: lowest vertex ≥ 0.55 m; shoulder gap ≤ 25 mm; drift ≤ 30 mm | Run 1 and run 2: lowest **0.6556 m** (hem rests 0.6569 m), gap **0.0139 m**, drift **0.0048 m**, penetration 0.00 mm | **CONFIRMED** (exact) |
| 6 | Follow 0.30 m: centroid shift 0.30 ± 0.05 m; shoulder gap ≤ 25 mm; lowest ≥ 0.55 m | Run 1 and run 2: shift **0.3050 m**, gap **0.0142 m**, lowest **0.6543 m**, penetration 0.00 mm | **CONFIRMED** (exact) |
| 7 | Pull 20 cm: cloth follows ≥ 0.18 m; returns ≤ 30 mm after 3 s; strain ≤ 10 % | Run 1 and run 2: grabbed (4 vertices) moved **0.2010 m**, return **0.0152 m**, strain **4.68 %**, penetration 0.00 mm | **CONFIRMED** (exact) |
| 8 | Remove over head: off the body ≤ 5 s; on the ground ≤ 0.20 m; gap ≥ 20 mm | Run 1 and run 2: off after **2.733 s**, highest vertex **0.1438 m**, min gap **0.1794 m**, penetration 0.00 mm | **CONFIRMED** (exact) |
| 9 | Penetration (vertices), all scenarios ≤ 5 mm | Run 1 and run 2: **0.00 mm** in every scenario and in the stability summary | **CONFIRMED** |
| 10 | Max strain / max speed / NaN: ≤ 10 % / ≤ 10 m/s / none | Run 1 and run 2: strain **8.90 %**, speed **8.243 m/s**, no NaN/inf | **CONFIRMED** (exact) |
| 11 | Limits set before the first measurement and unchanged (`git diff 3a78687` empty) | Limits file as delivered matches the handoff table exactly; **cannot verify the "before measurement" history from the ZIP — no `.git` included**. No evidence of loosening: all checks pass with the stated limits, and the README documents the failure→fix history with measurements | **UNVERIFIABLE (history)**; limits as delivered **CONFIRMED** |
| 12 | No regression: `run_suite.sh` passes; hybrid unchanged (3.02°, 0.233 s) | Hybrid test: **PASS (0 failures)** after the documented `--import` (class_name cache); tracking 3.02° (s=0.6) / 2.15° (s=1.0), displacement 0.0326 m, recovery 0.233 s, sweep 0.0438/0.0326/0.0074 m — identical to the hybrid audit. imgcompare self-test: **62/62 PASS** (this VM, Python 3.12.3). Note: I ran the two test files directly (the same commands `run_suite.sh` runs) rather than the shell script; the first hybrid run without `--import` fails to parse (missing class_name cache — the known first-run requirement from the hybrid audit, not a regression) | **CONFIRMED** for the suites present here; original D1/D2/liquid/hip-drag/grip suite **NOT PRESENT** (Claude admits this) |
| 13 | Reference images from the exact scenarios the test measures | `cloth/render_cloth.gd` runs the same `cloth_scenarios.gd` as the test and captures pull_before/after/released and remove_before/over_head/after. Viewed `overview.png` (ZIP) and `pull_after.png`: hem follows the red hand dot 20 cm aside and returns; garment goes over the head and ends flat on the floor; mannequin bare afterwards. The ZIP's `overview.png` (154,639 bytes) differs in bytes from the uploaded one (160,409 bytes) but shows the same 6 panels — re-encoded by the media pipeline, same content | **CONFIRMED** |
| 14 | Neutrality: grep zero for product/character/project names | `grep -rin` over the whole extracted tree for rose/buburosto/greenspyder/blender/hibana/burnice/peachypop/amplected: **1 hit** — README line 298, "Blender developer docs — XPBD Solver" (a cited source URL). Zero ROSE/BUBUROSTO/greenspyder/Hibana/Burnice | **CONFIRMED** (1 citation hit, same class as previous audits) |
| 15 | ZIP clean (no `.git`, `.godot`, `__pycache__`) | `unzip -l` (42 files) + `find` after extraction: none present | **CONFIRMED** |
| 16 | Sources cited (Clegg et al. et al.) | README cites Clegg et al. 2015 (dressing), Müller PBD, Macklin XPBD + Small Steps, Bender survey, Kim long-range attachments, Unity Cloth, Godot SoftBody3D docs, Blender XPBD docs. Checked live: Clegg PDF **200**, XPBD PDF **200**, Kim PDF **200**, Godot SoftBody3D 4.1 **200**, Unity Cloth **200**; diglib Small Steps link returned **502** from this VM but the DOI `10.1145/3309486.3340247` resolves (302) — the paper is real, the link failure is server-side | **CONFIRMED** (1 link 502, DOI resolves) |
| 17 | Hand path goes around the head; "the test checks it" | `cloth_scenarios.gd` waypoints: (0, 1.80, −0.17) → (0, 2.02, 0) → (0, 2.00, 0.30) → (0, 1.50, 1.00) — behind, over, forward, down. No explicit hand-position assertion exists in the test; the check is indirect but real: grabbed vertices are pinned to the hand and **are included** in the `_measure()` penetration scan, so a hand-through-head path would fail the ≤ 5 mm penetration check (0.00 mm measured). Wording is stronger than the assertion; enforcement is equivalent for this path | **CONFIRMED with wording nuance** |

## 2. What the code actually does (read, not copied)

- **Garment construction** (`_build`): one flat sheet folded over the shoulders
  (arc radius 0.15 m about X, then straight front/back panels), elliptical neck
  cutout, open sides. Constraints in three passes: structural (885), shear
  (826), skip-one bend (817); structural edges sorted from the shoulder line
  outward so one Gauss-Seidel sweep propagates the hanging load.
- **Solver** (`step`, 10 substeps at 1/60 s): gravity + displacement clamp
  (2 cm, anti-tunnelling) → pinned grabbed vertices → one XPBD pass
  (stretch + extra stretch pass, shear, bend) → 3-point curvature across the
  width (rest flat across u, so it does not fight the shoulder fold) →
  Provot strain limiting (edges > +4 % projected back, before and after
  collision) → long-range tethers to the grab (Kim et al. 2012) → capsule +
  floor collision with position-based Coulomb friction (μ = 0.4, 8 mm
  thickness margin) → 4 local stretch+collision passes on the shoulder region
  → velocity update with damping. No self-collision; the hand is a kinematic
  pin (vertices within 5 cm); one-way coupling (kinematic capsules, not the
  ragdoll).
- **Scenarios** (`cloth_scenarios.gd`): fixed 1/60 s timelines shared by test
  and renderer — drape 5 s idle; follow (body +0.30 m in 1 s); pull (grab
  front-hem centre at 2.0 s, +0.20 m sideways flat at fixed height, release at
  3.5 s, settle to 6.5 s); remove (grab back of collar at 2.0 s, waypoints
  around the head, release at 5.8 s, settle to 8.8 s). Deterministic.

## 3. Numbers measured by this audit (Godot 4.7.2)

| Check | Limit | Claude | Audit run 1 | Audit run 2 |
|---|---|---|---|---|
| Drape: lowest vertex (m) | ≥ 0.55 | 0.656 | 0.6556 | 0.6556 |
| Drape: shoulder gap (mm) | ≤ 25 | 13.9 | 13.9 | 13.9 |
| Drape: centroid drift (mm) | ≤ 30 | 4.8 | 4.8 | 4.8 |
| Follow: centroid shift (m) | 0.30 ± 0.05 | 0.305 | 0.3050 | 0.3050 |
| Follow: shoulder gap (mm) | ≤ 25 | 14.2 | 14.2 | 14.2 |
| Follow: lowest vertex (m) | ≥ 0.55 | 0.654 | 0.6543 | 0.6543 |
| Pull: cloth follows (m) | ≥ 0.18 | 0.201 | 0.2010 | 0.2010 |
| Pull: return after 3 s (mm) | ≤ 30 | 15.2 | 15.2 | 15.2 |
| Pull: max strain (%) | ≤ 10 | 4.68 | 4.68 | 4.68 |
| Remove: off the body (s) | ≤ 5 | 2.73 | 2.733 | 2.733 |
| Remove: highest vertex on ground (m) | ≤ 0.20 | 0.144 | 0.1438 | 0.1438 |
| Remove: min gap to body (mm) | ≥ 20 | 179 | 179.4 | 179.4 |
| Max penetration, all scenarios (mm) | ≤ 5 | 0.00 | 0.00 | 0.00 |
| Max strain, all scenarios (%) | ≤ 10 | 8.90 | 8.90 | 8.90 |
| Max speed (m/s) | ≤ 10 | 8.24 | 8.243 | 8.243 |
| NaN / inf | none | none | none | none |
| **RESULT** | | **PASS** | **PASS (0 fail)** | **PASS (0 fail)** |

Wall time: run 1 **506.4 s**, run 2 **680.8 s** (README claims ~2.5 min;
this VM was heavily loaded with parallel agents on 1.5 shared CPUs — the
sim is deterministic, so this is load, not correctness). Hybrid regression
run: **PASS (0 failures)** after `--import`. imgcompare self-test: **62/62**.

## 4. Caveats (carried into the verdict)

1. **Thin strain margin.** Max strain 8.90 % vs the 10 % limit (1.1 pp),
   peaking while the neck opening passes the head; max speed 8.24 vs 10 m/s.
   Both are tuned to this mannequin and cut — a different body needs the
   removal path re-checked, as the README says; the test will flag it.
2. **Per-vertex collision only.** Faces between the 4 cm-spaced vertices can
   cut slightly into curved body parts; visible at the hip in
   `pull_after.png` (Claude admits it). The task's limit is vertex
   penetration (0.00 mm measured). A finer grid or face-level collision
   would be needed to remove the visual cut.
3. **Regression matrix incomplete.** The original D1/D2/liquid/hip-drag/grip
   suite is not in this environment. Verified here: cloth ×2, hybrid,
   imgcompare 62/62. Run `tests/run_suite.sh` in the main sandbox to
   complete the matrix.
4. **Limits history unverifiable from the ZIP.** No `.git` included, so the
   "committed before the first measurement" claim cannot be checked; the
   limits file matches the handoff and the README documents the failures
   that were fixed in the mechanism (friction 5×, weak bending, hand path
   through the head, shallow neck, level shoulders) with before/after
   measurements — consistent with limits held fixed.
5. **Not real-time, not two-way.** ~100 ms/frame in GDScript (Claude's
   figure; on this loaded VM the wall time per simulated frame was
   ~350–480 ms); no self-collision; the hand has no force limit; the body
   is kinematic capsules that do not react to the cloth. Open sides are
   deliberate (a closed tube would need raised arms to remove over the
   head). All of this is declared in the README/handoff, not hidden.
6. **Hand-path check is indirect.** See claim 17: no explicit hand-position
   assertion; enforcement runs through the penetration scan over pinned
   vertices. Equivalent for this path, weaker as a general guarantee.

## 5. Relevance to ROSE

The mechanism is what the ROSE clothing work needs as a reference: a garment
that drapes, follows the body, is pulled by a hand and comes off over the
head without clipping — measured, with the failure modes named (friction
over-application, weak bending, hand path through the head, level shoulders
letting the garment slide). The port, when it comes, must re-tune for the
real body (the strain margin and removal path are cut-specific), add
face-level collision if the hip cut matters visually, and decide what holds
the garment when the body is a ragdoll rather than kinematic capsules.
Nothing here is a ROSE integration — the sandbox stays generic, as required.
