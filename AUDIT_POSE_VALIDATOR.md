# AUDIT_POSE_VALIDATOR.md — Godot bone pose application: pitfalls and validator

Date: 2026-12-09. Delivery audited: ZIP
`~/workspace/user/files/bone_pose_validator.zip` (123,020 bytes,
SHA-256 `0da0bb191de00c6cfe31fa57eea5ce8e25cb3a3d74c0cfe4c69b658550de220b`),
25 files, no `.git`, no `.godot`, no `__pycache__`, no `out/`.
Extracted to `~/workspace/sandbox-ragdoll-pose/posecheck/`.
Binary: Godot 4.7.2 stock (`4.7.2.stable.official.ed1daf0bf`), renderer
`gl_compatibility`, adapter `llvmpipe (LLVM 20.1.2, 256 bits)`, under Xvfb.
Claude used Godot 4.5.1; the numbers below reproduce exactly on 4.7.2, so no
version sensitivity was observed. Python 3.12.3, NumPy 1.26.4, Pillow 10.2.0
(older than Claude's 3.13 / 2.5.3 / 13.0.0 — same numbers, so no version
sensitivity there either). Code read in `scripts/rig.gd`,
`scripts/render_pose.gd`, `scripts/pose_modifier.gd`,
`validator/validate_pose.py`, `pose/pose_spec.json`, `render.sh`,
`run_all.sh`, `README.md` and `HANDOFF.md`.

## Verdict: VERIFIED WITH CAVEATS

The central claims reproduce exactly: `./run_all.sh` exits 0 with
`RUN_ALL: PASS` in two independent runs on Godot 4.7.2, with the handoff's
numbers to the reported precision — correct modes 100/100 render and 2/2
numeric; the four pitfalls caught with the reported render/numeric splits
(4/48, 11/94, 9/100, 9/100); the two numeric-PASS-but-image-wrong cases
(duplicate skeleton, AnimationPlayer) both reproduce as claimed (render
9/100, numeric 2/2); the fifth pitfall measures 90.0000025° exactly as
claimed. The renders are byte-identical across runs (md5 diff empty), and the
`correct` validation output is byte-identical to the reference file shipped in
the ZIP. The key findings hold in 4.7.2: the pose includes the rest
(`intended_local` composes `rest * delta` in code), local `set_bone_pose_*`
calls are order-independent (reverse order gives an identical image),
`set_bone_global_pose` requires parents first, an AnimationPlayer overwrites
script-applied poses, and the `SkeletonModifier3D` fix works (100/100). The
caveats are: (1) neutrality is not literally zero for the word "Blender" —
two occurrences of "like Blender pose mode" (a generic tool reference, not a
product file); (2) the import-cache behaviour is documented from sources only,
not demonstrated (no imported assets in the project); (3) the validator's
scope is narrow by design — orthographic views, rigid skinning, flat colours,
two fixed views — so it proves the pose-application pitfalls, not skinning or
blend-weight errors.

## 1. Claim-by-claim verdicts

| # | claim (handoff / README) | measured (Godot 4.7.2, this audit) | verdict |
|---|---|---|---|
| 1 | Minimal Godot project, 11-bone humanoid, kneeling pose rendered front + side, validator compares image with intended pose; `run_all.sh` exits 0 (`RUN_ALL: PASS`) from a clean ZIP, no import step | Two runs: exit 0, `RUN_ALL: PASS` both times. `rig.gd` builds 11 bones (hips, spine, head, 2 upper arms, 2 forearms, 2 thighs, 2 shins); pose `kneel_on_right_knee`; renders 640×640 front + side, full figure + per-bone isolated | **CONFIRMED** |
| 2 | Correct mode: render 100/100, numeric 2/2, PASS; every bone IoU 1.000, centroid/bbox offsets 0.0 px, worst axis angle 0.21°, worst joint-extent 0.9 px, worst numeric rotation error 0.0125° | `out/correct/validation.txt`: 103 PASS lines; IoU 1.0 on every bone; centroid/bbox 0.0 px; worst axis angle **0.21°** (upper_arm.L/R); worst joint-extent 0.9 px; numeric max rotation error **0.0125°** (spine); RENDER PASS (100/100), NUMERIC PASS (2/2). File byte-identical to `reference/correct_validation.txt` | **CONFIRMED** (exact) |
| 3 | Correct, reverse order: 100/100, 2/2, PASS (local `set_bone_pose_*` order-independent) | Run 1 and run 2: **100/100, 2/2, PASS**. Render byte-identical to `correct` mode (md5 match across runs and modes — same image) | **CONFIRMED** (exact) |
| 4 | Pitfall Godot-3-relative (pose treated as relative to rest): render 4/48, numeric 0/2, caught | Run 1 and run 2: **4/48, 0/2, FAIL** (caught). Symptom as described: figure folds and drops below the floor | **CONFIRMED** (exact) |
| 5 | Pitfall global child-first (`set_bone_global_pose` children before parents): render 11/94, numeric 0/2, caught | Run 1 and run 2: **11/94, 0/2, FAIL** (caught). Limbs scattered, hips correct — as described | **CONFIRMED** (exact) |
| 6 | Fix global parent-first: 100/100, 2/2, PASS | Run 1 and run 2: **100/100, 2/2, PASS** | **CONFIRMED** (exact) |
| 7 | Pitfall duplicate skeleton: render 9/100, numeric **2/2 (numeric PASSES, image wrong)**, caught | Run 1 and run 2: **9/100, 2/2, FAIL** (caught). Render stays in T-pose rest; the numeric check reads the duplicate copy, which holds the right numbers | **CONFIRMED** (exact — the key case) |
| 8 | Pitfall AnimationPlayer: render 9/100, numeric **2/2 (numeric PASSES, image wrong)**, caught | Run 1 and run 2: **9/100, 2/2, FAIL** (caught). Render shows the clip (T-pose); the numeric read right after setting passes because the overwrite happens on the next frame | **CONFIRMED** (exact — the key case) |
| 9 | Fix SkeletonModifier3D: 100/100, 2/2, PASS | Run 1 and run 2: **100/100, 2/2, PASS** | **CONFIRMED** (exact) |
| 10 | Fifth pitfall (measured): with the modifier, the render is correct, but `get_bone_global_pose` read outside the modifier returns the animation pose, 90° off | `out/fix_modifier/globals.json`: `rendered_skeleton_read_after_frames_max_rot_err_deg` = **90.0000025°**; render 100/100 in the same run | **CONFIRMED** (exact) |
| 11 | Pose includes the rest (Godot 4: pose is the full local transform relative to the parent, not an offset from rest; Godot 3 was relative) | Code `rig.gd` `intended_local`: `rot := rest.basis.get_rotation_quaternion() * delta_quat(...)`, `Transform3D(Basis(rot), rest.origin + position_offset(...))` — the pose is composed WITH rest. Behaviourally confirmed by claim 4 (treating it as relative fails 4/48) and by claim 2 (composing with rest passes 100/100) | **CONFIRMED** (code + behaviour) |
| 12 | Order: local `set_bone_pose_*` independent of order; only `set_bone_global_pose` requires parents first | Claim 3 (reverse order, identical image, 100/100) vs claim 5 (global child-first, 11/94) vs claim 6 (global parent-first, 100/100) | **CONFIRMED** |
| 13 | Animation overwrites: an AnimationPlayer / AnimationTree overwrites script-applied poses every frame; the right place is `SkeletonModifier3D` (runs after every AnimationMixer) | Claim 8 (pose set once under an active player: render shows the clip, 9/100) vs claim 9 (modifier fix: 100/100). `pose_modifier.gd` implements `SkeletonModifier3D._process_modification()` | **CONFIRMED** |
| 14 | Render byte-identical across runs (determinism); worst axis angle 0.21° | All PNGs md5-identical between run 1 and run 2 (diff empty); `validation.txt` byte-identical to the shipped reference; worst axis angle 0.21° (claim 2) | **CONFIRMED** |
| 15 | Import cache: changes to the generated scene in `.godot/imported` are lost on reimport | Documented in README §7 with sources; **not demonstrated** — the project uses no imported assets, so no reimport test exists. The claim rests on the cited docs/forum threads, not on a measurement in this delivery | **NOT VERIFIED** (documented only) |
| 16 | Neutrality: zero product, character, game or project names (only third-party names are the cited sources) | `grep -rni` over `*.gd`, `*.py`, `*.sh`, `*.md`, `*.json`, `*.txt`: ROSE 0, BUBUROSTO 0, greenspyder 0, Hibana 0, Burnice 0, **Blender 2** — both "like Blender pose mode" (`README.md:75`, `pose/pose_spec.json:18`), a generic reference to the DCC tool's pose-mode rotation convention, not a product file or character. The cited sources in the README are Godot docs/forums only | **PARTIAL** (substance holds; the literal word "Blender" appears twice as a generic tool reference, so the "zero" claim is slightly inaccurate) |
| 17 | ZIP hygiene: no `.git`, no `.godot`, no `__pycache__`, no `out/`; `run_all.sh` works from a clean checkout | ZIP has 25 files; no `.git`, `.godot`, `__pycache__` or `out/` entries. Both runs here started from the extracted ZIP with no import step and passed | **CONFIRMED** |
| 18 | Limits: orthographic views only, rigid skinning (one bone per vertex), flat colours as bone IDs, two fixed views | Stated in README/HANDOFF and true of the implementation: orthographic cameras in `pose_spec.json`, rigid weights in `rig.gd`, flat unshaded colours as bone IDs, front + side views only | **CONFIRMED** (limits as declared) |

## 2. Reproduction (Godot 4.7.2, this audit)

Extracted the ZIP to `~/workspace/sandbox-ragdoll-pose/posecheck/` and ran
`GODOT=<godot-4.7.2> ./run_all.sh` twice. Both runs: exit 0, `RUN_ALL: PASS`,
identical table to the shipped `reference/run_all_result.txt`.

| Mode | Expected | Render (run 1 / run 2) | Numeric | Verdict |
|---|---|---|---|---|
| correct | PASS | 100/100 / 100/100 | 2/2 | PASS |
| correct_reverse_order | PASS | 100/100 / 100/100 | 2/2 | PASS |
| pitfall_godot3_relative | FAIL | 4/48 / 4/48 | 0/2 | FAIL (caught) |
| pitfall_global_child_first | FAIL | 11/94 / 11/94 | 0/2 | FAIL (caught) |
| fix_global_parent_first | PASS | 100/100 / 100/100 | 2/2 | PASS |
| pitfall_duplicate | FAIL | 9/100 / 9/100 | **2/2** | FAIL (caught) |
| pitfall_animation_player | FAIL | 9/100 / 9/100 | **2/2** | FAIL (caught) |
| fix_modifier | PASS | 100/100 / 100/100 | 2/2 | PASS |

The `pitfalls_overview.png` in `reference/` matches the image Claude sent
(visually inspected): `correct` is a legible kneeling pose front + side;
`pitfall_godot3_relative` folds below the floor; `pitfall_global_child_first`
scatters the limbs; `pitfall_duplicate` and `pitfall_animation_player` stay in
T-pose; `fix_modifier` is the correct kneeling pose. White outlines are the
validator's expected silhouettes.

## 3. Caveats

1. **Neutrality is not literally zero for "Blender".** Two occurrences of the
   phrase "like Blender pose mode" (`README.md:75`, `pose/pose_spec.json:18`)
   refer to the DCC tool's pose-mode rotation convention as a semantic
   reference. No product, character, game or project name appears, and no
   product file is referenced — the substance of the neutrality claim holds —
   but the handoff's "zero matches" wording is slightly inaccurate for the
   literal word. (The task grep list included "Blender", so this is reported
   rather than rounded down.)
2. **Import-cache behaviour is documented, not demonstrated.** The README cites
   Godot docs and a forum thread for the claim that edits to the generated
   scene in `.godot/imported` are lost on reimport. The project contains no
   imported assets, so no reimport test was run. Treat it as a documented
   warning, not a measured result.
3. **Narrow scope by design.** Orthographic cameras only, rigid skinning (one
   bone per vertex), flat colours as bone IDs, two fixed views. The validator
   proves pose-application pitfalls; it does not exercise blend-weight errors,
   perspective projection, or lit/textured meshes. The Menu V2 character uses
   multi-bone skinning, so a skinning error would not be caught by this tool
   as built.
4. **Godot version.** Claude measured on 4.5.1; this audit ran on 4.7.2. Every
   reported number reproduced exactly, so no version sensitivity was observed
   for these findings.
5. **Rendering needs a display server.** `--headless` gives a dummy renderer
   with no image, so the project runs under Xvfb + Mesa (llvmpipe, CPU). This
   is documented in the README and worked here; a machine without Xvfb/Mesa
   cannot run the render step.

## 4. Relevance to the current Menu V2 problem (twisted character, numeric checks passing)

The Menu V2 stage poses Hibana by applying `BASE_POSE` + motion through
`set_bone_pose_*` on the skeleton from `character_manager.prepare`, and the
numeric verification kept passing (19/19, then 0/173 FAIL) while the
character rendered twisted on the owner's PC — the exact failure mode this
validator is built to catch ("numbers pass, image wrong"). What applies, what
does not, and what is ruled out:

- **The principle applies and is now proven with numbers.** Pitfalls 3
  (duplicate skeleton) and 4 (AnimationPlayer) both show numeric 2/2 PASS
  with render 9/100 FAIL. A numeric-only check cannot distinguish a correct
  pose from a T-pose rest or an overwritten pose. This is the direct
  justification for the owner's new rule (2026-12-09 15:40): tests must
  analyse the rendered image against the Blender reference; numeric-only
  verification is not sufficient. The validator's method (render + independent
  FK + pixel comparison) is the right shape for Menu V2 pose verification,
  and the `imgcompare` tool (audited separately, `AUDIT_COMPARE.md`) is the
  matching comparator for Godot-render vs Blender-render.
- **"Pose includes rest" applies — and is already the fix.** The
  `pitfall_godot3_relative` mode (pose treated as relative to rest: figure
  folds and drops, 4/48) is the same symptom class as the reverted `fe390a6`
  (`DEF-spine 179°`). Correction 3 already composes the pose with rest
  (full local transform), and the validator confirms that semantics in
  Godot 4.7.2. No further action from this finding.
- **Order independence rules out one Menu V2 hypothesis.** Local
  `set_bone_pose_*` calls are order-independent (reverse order: identical
  image, 100/100). The Menu V2 stage applies `BASE_POSE` in dictionary
  order; that order cannot be the cause of the twist. The attempt-2 agent's
  hypothesis (a) — parent-child application order — is eliminated by this
  result.
- **Duplicate skeleton and AnimationPlayer are ruled out for Menu V2 — by the
  visual diagnostic agent's headless checks, not by this validator.** The
  diagnostic agent verified "only 1 Skeleton3D, and it is the one the stage
  poses" and "no AnimationPlayer in the model (empty list)". Those two
  pitfalls therefore do not explain the Menu V2 twist as measured headless.
  Caveat: both checks were headless. If the owner's PC editor loads something
  different (an editor import creating a second skeleton, or a player in the
  editor's scene), the headless checks would not see it — but that is
  speculation, not a measured finding here.
- **`set_bone_global_pose` parents-first does not apply.** Menu V2 uses local
  `set_bone_pose_*`, not the global setter, so the child-first pitfall is not
  in play.
- **The fifth pitfall (90° read outside the modifier) does not apply
  directly.** Menu V2 uses no `SkeletonModifier3D` and no AnimationPlayer, so
  there is no modifier for a read to be "outside" of. It is a warning for any
  future hybrid port that reads bone globals while a modifier or animation is
  active: read inside `_process_modification()` (or after
  `modification_processed`), not from normal code.
- **The import-cache warning is relevant to the owner's PC hypothesis, but
  weak.** The owner already deleted `.godot` and reimported on the PC, and
  the twist persisted — so a stale import cache is unlikely to be the cause
  here, even though the documented behaviour makes "delete `.godot` and
  reimport" a legitimate step.
- **What this validator does NOT explain about Menu V2.** The twist appears
  only with the full pose (a single bone works cleanly), while all 173 DEF
  bone globals measure correct (worst 0.05 mm / 2.54°) and the skin binds
  check out. None of the four demonstrated pitfalls produces that exact
  signature (correct globals + correct single-bone + twisted full pose +
  correct skin binds). The remaining hypotheses for attempt 2 are therefore
  outside this validator's scope: a group of bones that only errs in
  combination, deformed-vertex (skinning) divergence despite correct bone
  globals, or a second pose application path that runs only in the editor/Play
  loop and not headless. The validator's lasting contribution to Menu V2 is
  methodological — render and compare, never trust numbers alone — not a
  diagnosis of the current twist.
