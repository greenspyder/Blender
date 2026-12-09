# AUDIT_HYBRID.md — hybrid animation-driven active ragdoll

Date: 2026-12-09. Delivery audited: tarball
`~/workspace/user/files/hybrid_ragdoll_sandbox.tar_1_z7gj.gz` (55,018 bytes,
SHA-256 `0817280fb259795e1de2e99442935a53252a27e7647041178c41de1d009f1c78`),
extracted **excluding `.git`** (owner-authorized; the tarball's `.git` hooks were
the security flag) to `~/workspace/sandbox-ragdoll-hybrid/`.
Binary: Godot 4.7.2 stock (`4.7.2.stable.official.ed1daf0bf`). Claude used Godot
4.5.1; the numbers below reproduce exactly on 4.7.2, so no version sensitivity
was observed. **One Godot process at a time**, headless, `--fixed-fps 60`.
Logs: `/tmp/hybrid_run1.log`, `/tmp/hybrid_run2.log`,
`/tmp/test_hybrid_ragdoll.gd.log` (hybrid in sandbox),
`/tmp/sandbox_base_test_*.log` (baseline). Code read in
`sandbox/hybrid/hybrid_motor_controller.gd`,
`sandbox/hybrid/hybrid_mannequin.gd`, `sandbox/hybrid/animation_target.gd`,
`sandbox/tests/test_hybrid_ragdoll.gd`, `sandbox/tests/hybrid_limits.gd` and
`sandbox/README.md` (hybrid section).

Limits were read from `tests/hybrid_limits.gd` **before** running anything
(TRACK_TOL_DEG 8.0, TRACK_TOL_DEG_FULL_STRENGTH 4.0, PUSH 50 N × 0.2 s,
MIN_PUSH_DISPLACEMENT_M 0.03, MAX_RECOVERY_S 1.5, RECOVERY_HOLD_S 0.2,
MAX_RECOVERY_S_LOW_STRENGTH 3.0, MAX_ROOT_LIN_VEL 0.5, MAX_ROOT_ANG_VEL 2.0,
MAX_BONE_ANG_VEL 10.0, MAX_ROOT_HEIGHT_ERR 0.05, MAX_TORSO_TILT_DEG 10.0,
SWEEP [0.25, 0.6, 1.0], DEFAULT_STRENGTH 0.6). No limit was changed.

## Verdict: VERIFIED WITH CAVEATS

The central claims reproduce exactly: `tests/test_hybrid_ragdoll.gd` passes in
both runs (exit 0, RESULT PASS, 0 failures) with the handoff's numbers to the
reported precision — tracking 3.02° (s = 0.6) and 2.15° (s = 1.0), chest
displacement 0.0326 m, recovery 0.233 s, root velocity 0.0012 m/s / 0.0032 rad/s,
blend sweep 0.0438 / 0.0326 / 0.0074 m, s = 0.25 recovery 0.800 s; the two runs
are bit-identical (diff empty). The regression matrix in the real sandbox is
unchanged by the hybrid (6 PASS / 1 FAIL with it, 5 PASS / 1 FAIL without it;
the single FAIL is the pre-existing `test_posture_settle`, identical before and
after). The mechanism (Stable PD per Tan et al., orientation + bone-origin
position motors, free limbs anchored to their support, gravity feed-forward,
strength mapped geometrically) is in the code; the motor bug the review found
(reading velocity after overwriting it) is fixed; the controller maps physical
bones to target bones **by bone name**, so it is portable to any ragdoll whose
skeleton shares bone names; neutrality holds (0 occurrences). The caveats are:
(1) the push-displacement margin is thin — 0.0326 m vs the 0.03 m minimum
(2.6 mm); a heavier or stiffer host ragdoll will need the two gains retuned,
as the README says; (2) the root is held by a world-space position motor with
full gravity feed-forward ("hand of god", no balance controller), so the body
cannot fall by construction and the stability "did not fall" check is weak;
(3) the 60 s no-force stability numbers are **not** reproduced by the test —
the test has no 60 s phase (longest phase 11 s), so they rest on Claude's
manual runs only; (4) the claim that the limits were committed before the first
measurement cannot be verified from the extracted content (`.git` excluded by
instruction); the limits file exists, matches the README, and the test passes
against them.

## 1. Claim-by-claim verdicts

| # | claim (handoff / README) | measured (Godot 4.7.2, this audit) | verdict |
|---|---|---|---|
| 1 | Hybrid layer ready; `tests/test_hybrid_ragdoll.gd` passes | Run 1 and run 2: exit 0, `RESULT: PASS (0 failure(s))`, bit-identical logs (diff empty) | **CONFIRMED** |
| 2 | Animation `idle_arm_raise`, 4.0 s loop; arms 10°→90° sideways, elbows 30°, chest leans back 3°, head nods 8°, spine sways ±4°; mannequin generic 14 bones, 69 kg, GodotPhysics 60 Hz | `animation_target.gd`: CYCLE_S 4.0, keys as described (arm raise, elbow 30°, chest/head/spine motion). `hybrid_mannequin.gd` BONES: 14 bodies; masses 10+8+12+5+2.5+1.5+2.5+1.5+8+4+1+8+4+1 = 69 kg. Pin joints (root JOINT_TYPE_NONE). Bodies collide with world only (layer 2, mask 1). Physics 60 Hz in `project.godot`. | **CONFIRMED** |
| 3 | Tracking, s = 0.6, 1 cycle, no force: max joint-angle error 3.02° (limit ≤ 8.0°) | Run 1 and run 2: max_err **3.0195°**, worst `upper_arm.L` | **CONFIRMED** (exact) |
| 4 | Tracking, s = 1.0 ("nearly kinematic"): 2.15° (limit ≤ 4.0°) | Run 1 and run 2: max_err **2.1467°**, worst `upper_arm.L` | **CONFIRMED** (exact) |
| 5 | Push 50 N × 0.2 s on chest, s = 0.6: peak chest displacement 0.0326 m (minimum 0.03 m) | Run 1 and run 2: peak_disp **0.0326 m**; peak joint error 9.8449° (pre-push 1.1542°); peak torso tilt 4.4879°; chest back within 10 mm after 0.3833 s | **CONFIRMED** (exact; margin thin, §3) |
| 6 | Recovery to ≤ 8° of the animation target: 0.233 s (limit ≤ 1.5 s) | Run 1 and run 2: recovery_abs **0.2333 s**, recovery_base 0.2333 s | **CONFIRMED** (exact) |
| 7 | Stability, s = 0.6, 1 cycle: root max linear / angular velocity 0.0012 m/s / 0.0032 rad/s (limits 0.5 / 2.0); any-bone max angular velocity 3.05 rad/s (≤ 10); root height error 0.0013 m (≤ 0.05); torso tilt 0.47° (≤ 10°); no NaN | Run 1 and run 2: root_v **0.0012 m/s**, root_w **0.0032 rad/s**, bone_w **3.0491 rad/s**, h_err **0.0013 m**, tilt **0.4689°**, nan=false | **CONFIRMED** (exact; "did not fall" weakened by hand of god, §3) |
| 8 | Blend sweep, same push: chest 4.4 cm (0.25), 3.3 cm (0.6), 0.7 cm (1.0); displacement decreases with strength; tracking error at s = 1 ≤ at s = 0.25; s = 0.25 returns to its unpushed motion in 0.800 s (limit ≤ 3.0 s) | Run 1 and run 2: s = 0.25 track 6.9184°, disp **0.0438 m**, peak_err 14.0843°, rec_abs 0.6667 s, rec_base **0.8000 s**; s = 0.6 track 3.0195°, disp 0.0326 m, rec_abs 0.2333 s; s = 1.0 track 2.1467°, disp **0.0074 m**, rec_abs 0.0167 s. Checks pass: 0.0438 > 0.0326 > 0.0074; 2.15 ≤ 6.92; 0.800 ≤ 3.0 | **CONFIRMED** (exact) |
| 9 | Two runs bit-identical; deterministic | Run 1 and run 2 logs: `diff` empty. Same in the sandbox context (see §2) | **CONFIRMED** |
| 10 | 60 s no-force runs: no divergence at any strength (s = 0 → 73.3°, s = 0.25 → 6.9°, s = 0.6 → 3.0°, s = 1 → 2.1° max joint error) | The test file has **no 60 s phase** (longest phase 11 s: PUSH_AT 7.0 s + 4.0 s). The 60 s numbers come from Claude's manual runs outside the test and are not reproduced by any test I ran | **NOT VERIFIED** (manual claim only; the per-cycle stability in claim 7 is verified) |
| 11 | Limits in `tests/hybrid_limits.gd`, committed before the first measurement, never changed | Limits file exists, matches the README values, and the test passes against them; the limits were not changed by this audit. The "committed before first measurement" timing cannot be checked — `.git` was excluded from the extraction by instruction | **PARTIAL** (limits present and enforced; timing unverifiable here) |
| 12 | Motor bug fixed: the motor read velocity after overwriting it; retuned from scratch | Code `hybrid_motor_controller.gd` `_drive`: `w_old` is captured **before** `st.angular_velocity = w_new`, and the linear computation uses `w_old` (`v_origin = st.linear_velocity - w_old.cross(r_com)`), not the overwritten value. The anchor read (`ast.angular_velocity`) is intentional — anchors are processed first, so it reads the anchor's commanded velocity for this tick (commented in code). | **CONFIRMED** |
| 13 | Controller is generic: maps physical bones to target bones by bone name, fits any ragdoll sharing bone names; does not change D1, D2, jet, hip drag, grip | `_bind`: `target_skeleton.find_bone(pb.bone_name)` per PhysicalBone3D; `_find_parent_body` and `_anchor_body` derived from the target skeleton. No modification of existing sandbox mechanisms (the hybrid adds `hybrid/` + 2 test files only). Regression matrix unchanged (§2) | **CONFIRMED** |
| 14 | Hand of god: root held in place, no balance controller; body cannot fall by design | Code: root and support chain get full gravity feed-forward (`ff := 1.0` for root / `support_bones`); root linear motor `wr` (8→40 rad/s) is a world-space position motor. README states it explicitly. Consequence: the stability "did not fall" check (root height error) is trivially satisfied — the root is pinned by the motor, so the check does not prove balance | **CONFIRMED** (with the weakened-stability caveat, §3) |
| 15 | Neutrality: 0 occurrences of ROSE / BUBUROSTO / greenspyder / Blender | `grep -rni` over `*.gd`, `*.md`, `*.tscn`, `*.sh` in the extracted project: ROSE 0, BUBUROSTO 0, greenspyder 0, Blender 0 | **CONFIRMED** |
| 16 | Regression: not run by Claude (sandbox inaccessible to him); copy `hybrid/` + `tests/` to the sandbox and run `tests/run_suite.sh` | Done here (§2). Baseline (no hybrid): 5 PASS / 1 FAIL. With hybrid: 6 PASS / 1 FAIL — hybrid PASS, same single pre-existing FAIL (`test_posture_settle`). No regression | **CONFIRMED** (by this audit, not by Claude) |

## 2. Regression matrix (real sandbox `~/workspace/sandbox-ragdoll/`, Godot 4.7.2)

Baseline run first (hybrid not yet copied), then `hybrid/` + `tests/test_hybrid_ragdoll.gd`
+ `tests/hybrid_limits.gd` + `tests/run_suite.sh` copied in (copy, not move), project
re-imported, `bash tests/run_suite.sh <godot>`.

| test | baseline (no hybrid) | with hybrid |
|---|---|---|
| test_camera.gd | PASS | PASS |
| test_ccd.gd | PASS | PASS |
| test_contact.gd | PASS | PASS |
| test_hybrid_ragdoll.gd | — (not present) | **PASS** |
| test_perf.gd | PASS | PASS |
| test_posture_settle.gd | **FAIL** (poses failed: ["standing", "standing_lean"]) | **FAIL** (same poses, same failure) |
| test_support.gd | PASS | PASS |

Suite exit 1 in both cases, caused only by the pre-existing `test_posture_settle`
failure. The hybrid test's phase numbers in the sandbox context are identical to the
standalone runs (diff of the `[phase]` lines empty). **No regression from the hybrid.**

Note: the `test_posture_settle` failure is pre-existing and unrelated to the hybrid:
`standing` (pelvis_y 0.269, max_speed_settle 8.16, speed_end 0.350) and
`standing_lean` (pelvis_y 0.319, max_speed_settle 5.76, speed_end 1.153) do not
settle in the sandbox mannequin. It fails identically with and without the hybrid.

## 3. Caveats

1. **Thin displacement margin.** Peak chest displacement 0.0326 m vs the 0.03 m
   minimum — 2.6 mm of margin. The README says the same and names the two gains
   that set it (`torso_strength_exponent`, `ang_omega_min`). On a heavier or
   stiffer host ragdoll (ROSE's character is not this 69 kg mannequin), expect to
   retune those two gains; the limit itself should not be loosened.
2. **Hand of god weakens the stability check.** The root has a world-space position
   motor with full gravity feed-forward and there is no balance controller, so the
   body cannot fall by construction. The "root height error ≤ 0.05 m (did not fall)"
   check therefore does not prove balance — it proves the pin holds. The tracking
   and reaction numbers are unaffected by this (they measure the body against the
   target, not against falling), but any claim about the body "standing" or
   "not falling over" must not be read off this test.
3. **60 s stability not reproduced.** The test has no 60 s phase; the longest phase
   is 11 s. Claude's 60 s numbers (s = 0 → 73.3°, s = 0.25 → 6.9°, s = 0.6 → 3.0°,
   s = 1 → 2.1°) are manual-run claims. The per-cycle stability is verified
   (claim 7), and the 60 s claim is plausible given the per-cycle margins, but it
   was not reproduced here.
4. **Limits timing unverifiable.** The `.git` history was excluded from the
   extraction (owner-authorized, hooks were the security flag), so the claim that
   the limits were committed before the first measurement cannot be checked. The
   limits are present, match the README, and were not modified.
5. **Godot version.** Claude measured on 4.5.1; this audit ran on 4.7.2. Every
   reported number reproduced exactly, so no version sensitivity was observed.
6. **First run needed an import.** Running `-s tests/test_hybrid_ragdoll.gd` on a
   fresh extraction fails to parse (`HybridAnimationTarget` / `HybridMannequin`
   not declared) until the project is imported once (`--import`), because the
   `class_name` globals need the class cache. This is a project-setup note, not a
   defect in the mechanism — after one import the test runs.

## 4. Portability to ROSE

The controller is portable by construction: it binds physical bones to target
bones **by name** (`HybridMotorController._bind`, `find_bone(pb.bone_name)`), and
reads the target from a `Skeleton3D` posed by `HybridAnimationTarget` (or any
`AnimationPlayer` when `drive_target_from_keys` is false). To port it, ROSE would
need: a target skeleton posed by the render animation (the pose files' `sample(t)`
/ `BASE_POSE` are the target), the existing Active Body as the `simulator`, and
the controller's per-body motors driving it instead of `set_bone_pose_*` — which
is exactly the hybrid integration the Menu V2 stage needs. Two things to retune
on the real character: the displacement gains (`torso_strength_exponent`,
`ang_omega_min`) per caveat 1, and the strength mapping, because ROSE's character
is not 69 kg and its joints are not pin joints. The "hand of god" root pin is a
test-scaffold choice, not part of the mechanism — the port must decide what holds
the root (the V1 balance/support system) instead of copying the pin.
