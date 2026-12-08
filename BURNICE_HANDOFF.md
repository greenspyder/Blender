# Burnice — Handoff (ROSE 1.4.10)

**Date:** 2026-12-08. **Branch:** `rose/buburosto-phase-2-2-refinement`. **Game commit:** `a3c6f69` (poses `5fba763`, aim `a3c6f69`; contact `66dd2e6`, detail `2907822`). **Candidate ZIP:** `ROSE_1_4_10_Phase_2_2_Candidate_a3c6f69.zip` (94,921,916 bytes, 282 files, SHA-256 `2e1fe34326105287331770bb7f941146505bf8c7abe856f1817f124797444d34`). Headless only. The Galaxy S25 has not run this ZIP.

## S25 defects, headless remeasure (`61cda5f`)

Game commit `61cda5f` sits on `2ca4fa9`. The ZIP is `ROSE_1_4_10_Phase_2_2_Candidate_61cda5f.zip` (94,933,394 bytes, 282 files, SHA-256 `e066d0c5ce404913242f5ba0ab1b7ad677b157ddc1a837ebbdfe689bb6ac19d1`), packed with `package_integration.py --ref 61cda5f`. Headless only. Not Galaxy S25 approval. No similarity percentage.

`res://gameplay/main.tscn` opened on Burnice in `free` with 0 `SCRIPT ERROR`. The test suites were not run. `s25_affordances_test.gd` T4 still asserts that choosing F2 hides F4. B9 keeps the other icons visible, and the test was not edited, so T4 fails by that decision.

Before is the S25 audit at `4804c0c` (device notes on ZIP `a3c6f69`). A1, A2, A3a, A4–A6 and B1–B9 were measured on `2ca4fa9` and the code for those paths is unchanged in `61cda5f`. A3b, A3c and A3d were measured again on `61cda5f`.

| Gate | Before | After |
|---|---|---|
| A1 F2 join | outward morph 6.1 mm; goals move apart | pull=1, `breast_shear_l` weight 1, medial vertex 34.18 mm. Anchors 155.5 mm, goals 35.5 mm |
| A2 chest_close | shaft 73.5° off chest up, tip −21.3 mm | shaft vs chest up 0.00° (0.00–0.02), tip +77.74 mm along chest up, screen −0.19°. Depth −75 mm is the 0.075 standoff. Arrival: boot → `chest_close`, then 600 frames after the pelvis settles |
| A3a aim | 178.8° off `+pelvis.y`, tip outside | prone 0.79°, rear 0.67°, stand_lean 0.70°, all depth lo 40 mm. Chair aim 0.92°, depth lo −85 mm (authored out-stroke, not forced to ≥0) |
| A3b oral | pitch +28.2°, palm 69 mm → 106 mm after hold | two cold boots, identical. Window: first sample with `auto_hold`>0.5 through sat 69 (pre-climax), every 40 frames. Captured pitch −28° (request −30). Palm 71.8, 67.7, 67.7, 62.9, 56.3, 48.7, 44.3, 40.3, 38.3, 42.2, 46.2 mm, all ≤80, last below the first. `face_up` +0.79 → +0.91. Yaw limit stays 40 |
| A3c low_front | chest yaw −27°…−31°, palm 150–167 mm | cold from free. Yaw request stays 0 until `face_up`>0.90, then latches at −6. Over the 10 s window f480–f1080, yaw −3.29° to −9.24° (within ±5 of −6). Palm 60.6 mm down to 48.9 mm, all ≤80. Head pitch −28°. Base 2, pelvis y 0.635–0.639 |
| A3d prone | `face_up` −0.82 | 10×60 frames after the pelvis is quiet: `face_up` 0.002–0.239, head not in `active_support` (0 frames), head y 0.209–0.218. Trunk-from-up 120.2–121.2°. Lumbar/chest stay 14/14. Yaw limit 110 only while prone, 40 otherwise |
| A3e free | yaw and roll drift | not remeasured. One earlier arrival, low_front → free: chest yaw +3.15° → +4.19°, roll −5.48° → −14.15°. Not tuned |
| A3f trunks | do not retune | not edited. This prone run 120–121°. Earlier rear 43.91°, chair 13.50°, stand_lean 54.43° |
| A3g `core.leg` | comment said 1.069 m | mesh/rig 0.9718 m. Comment now says 0.972 m |
| A4 opening | tube along the flipped axis | both inward helpers return `+pelvis.y`. No scene mesh imported |
| A5 dent | no inward dent; palm behind the skin | `breast_dent_l` weight 1, inward 17.73 mm. Palm +23.6 mm in front of the nipple along `+chest.z` |
| A6 hips open | goals converged; no lateral morph | rear pull=1, anchors 154.0 mm, hip goals 386.0 mm. `contact_left` 31.80 mm, `glute_shear_l` 13.63 mm, both weight 1 |
| B1 gesture | already starts on the line | F1 `claims_gesture` true at the line midpoint. Not reimplemented |
| B2 icons | centers under 44 px | 44×44, idle alpha 0.60. Smallest measured center gap 50 px |
| B3 text | clipped on the right | F2 instruction right edge 390 px inside width 400 |
| B4 F3 head | crown about 0 mm | 40.7–44.2 mm of the 45 mm line in 60 frames, pelvis drift 11.2 mm. Line not shortened. Not re-run on `61cda5f`; F3 still zeros the chin pull before it runs |
| B5 F4 | dead where the projected axis is under 4 px | low_front 70.77 px, insert 0→0.1065; stand_lean 43.64 px, insert 0→0.1950 |
| B6 F1 direction | both ways opened | F1 right opens (pull 1), left closes (pull 0). F5 stays absolute |
| B7 icon read | alpha 0.42, glyph ~19 px | idle alpha 0.60, glyph ~28 px. Spec §2.1 updated on `2ca4fa9` |
| B8 grasp | curl fixed at 0.62 | `lerpf(0.30, 0.85, pull)`. Pull=1 curl 0.85, thumb bone 46.96°. Pull=0 not remeasured |
| B9 switch | other icons hidden | F4 stayed visible at alpha 0.34 with F2 active. Spec §3.1 updated on `2ca4fa9` |

## Pose correction (Burnice, remeasured on `5ce98b7`)

Requests only. No mesh, rig, or blend edit. BUBUROSTO paths unchanged. Import and `main.tscn` opened with 0 `SCRIPT ERROR`. That is not device approval.

Steady window is 10 s after the pelvis settle, physics 60 Hz. Aim is the shaft versus her bone inward. Palm is her left palm to the tip, in millimetres.

| Pose | Before (`5ce98b7`) | After |
|---|---|---|
| prone | trunk dot −0.545, head in support, knees 104/105, shoulders 125/−116, aim 146° | dot −0.508, head clear (y 0.223, not in support), knees 90/89, shoulders 105/−105, aim 1.2° |
| rear | trunk 57°, aim 164° | trunk 46°, aim 1.2° |
| chair | trunk 20°, aim 132° | trunk 20° (name stays “inclinada”; body stays seated), aim 1.2° |
| stand_lean | trunk 31°, feet planted, aim 150° | trunk 54° (band 45–70), feet planted, aim 1.2° |
| low_front | palm 231 mm at 10 s, feet planted, squat | palm 69 mm at 5 s and 34 mm at 10 s; yaw back to −3°. Squat kept (base 2) |
| oral | palm 56/45 mm at 5 s on two boots, face_up +0.43 | palm 79/64 mm at 5 s on two boots. One boot left again by 10 s (141 mm). Face at settle is no longer at the ceiling (face_up −0.38/−0.23) |
| chest_close | both hands 220 mm from the breast midpoint, aim 89° | hands off the breasts (568/425 mm); one arm beside the head. Aim unchanged (89°, chest axis) |
| free | chest yaw 6° | unchanged (recorded; same class of twist on both characters) |
| prone→stand_lean | — | clean stand knees 40/40; after the transition 17/35 (recorded, not a new solver) |

Oral hold stays on once her palm is inside 80 mm. The posed oral head is no longer pulled by the crown grip. Weights on her pelvic axis are 0.98, measured here, not copied from the other character.

## Painted detail and soft-tissue follow (Burnice)

Recovered from the uncommitted tree on top of `4194793`. The `edd9464` ZIP was not on disk. `export_burnice.py` copies `UVMap.002` onto the first UV layer and keeps the source mouth and cloth colour when that RGB is the colour itself. `burnice.glb` is 9,387,544 bytes. A 1.75 Hz lag (`SOFT_HZ` 1.75, zeta 0.25, 10 mm full lag) writes only `breast_press_l`, `breast_press_r` and `hip_press`. On the main-scene boot those shapes moved 88, 88 and 190 vertices, peaks 6.1, 6.1 and 6.3 mm. No bone write. BUBUROSTO stays on the previous lag. `burnice_base.blend` was not edited. Import and `main.tscn` opened with 0 `SCRIPT ERROR`. That is not device approval.

## Contact opening (Burnice)

The mouth and the hip gain a runtime blend shape sized to the piece (`opening_morph.gd`). The free cavity on Burnice follows her anatomical channel. BUBUROSTO keeps the previous cavity, dent and drag. `burnice_base.blend` was not remodelled. `character_lifecycle_test.gd` ended with an empty error list and 0 `SCRIPT ERROR`. `s25_affordances_test.gd` failures=0 on the confirming run (one earlier T9 pelvis-quiet miss, bone gate unchanged). `direct_touch_test.gd` failures=0. `piece_contact_test.gd` still fails only the pre-existing low_front chest penetration (53.0 mm; the same check was 62.9 mm on `8a4f948`). `adult_position_test.gd` still fails the same 3 oral checks as `8a4f948`.

## Grasp round (device notes on ZIP `86fa2bd`)

Headless only. `docs/SIMILARITY.md` is not in this checkout.

- Icons were `modulate.a` 0.42 with a 19 px glyph, and on `chest_close` F2 and F4 projected 35 px apart, so F4 covered F2. Opacity is 0.60, the glyph is 28 px, and a crowded icon steps 64 px until the centers are at least 52 px apart (measured 74 px).
- A drag anywhere on the body released the form, so F2/F5 never opened on a full-frame character. The form keeps the drag when the finger is closer to its line or its anchor than to the shaft. The shaft midpoint still releases F5 (T6). Pull writes the existing breast/glute press and shear morphs.
- Partner hands close a grasp: MCP 70°, PIP 85°, DIP 55°, thumb +50° on local +X (measured, +45° toward the palm, dot 0.55). The palm gap goes from 28 mm open to 4 mm shut. No new solver. Active Body stays the motor.
- Chest no longer forces the shaft up the cleavage. If the approach points down, it is replaced by the horizontal toward the same target. Measured marker y: chest 0.58, prone 0.47–0.59. The glans mesh is the +Y end (`penis_glare_001`); −90° X still lays it on the −Z marker.
- `s25_affordances_test.gd` failures=0, including the new drag, gap and pitch checks. T9 samples after the feet are still; the 0.010 bone gate was not raised (delta 0.0039 m, `DEF-shin.L`). `direct_touch_test.gd` failures=0. `adult_position_test.gd` still fails the same 6 checks. `s25_partner_hands_test.gd` still fails only the empty `_presentation_hands()` check. Curl at 0.4 is 24.5°.

## Affordances (spec `docs/AFFORDANCES.md` at `3de8d84`)

Implemented on top of the Burnice candidate. Headless only — not device approval.

- Eye at the top-right, 44×44, `center` moves left by 52 px. Eye open by default and stored in `ui/affordances_visible`. It hides icons, the limit line and the instruction. It does not release a form and the direct grab does not read it.
- Forms F1–F5 per the pose table. Choosing one hides the others and injects partner hands (`-60`/`-61`) into `hand_contacts()`, or, for F4, draws the piece travel from the retreat point to full insert. The line is a HUD control, not a mesh.
- E/D buttons, `add_side_button`, `place_sides` and `refresh_lock` are gone. `toggle_contact_lock` stays as the internal side lock for the direct grab.
- Opening the panel releases the form. Pose changes still release it through `cancel_gestures`.
- F3 head travel was not in the code. The line is ±0.045 m along the direction from the mouth to the camera. The single hand uses `side` `"r"` (oral has no `_l`/`_r` suffix — still open). A non-zero gesture calls the existing `apply_grip("head")`; at rest it does not.
- E=left / D=right was not re-probed. No form uses that index.
- Piece axis, measured on Burnice after the pose bake: on every station the tip marker dots the target at 0.98–1.0 and the mesh reaches that marker (extent 0.127 m along the shaft). It is not aiming at the floor. `chest_close` stays on the chest-up axis (shaft y ≈ 0.95) by the existing cleavage rule. No placement change in this round.
- Soft regions: a damped lag writes only existing `breast_press_*` / `hip_press` morphs and falls back to 0 when the body is still. No new solver, no bone write, Active Body unchanged. Not compared with a Blender soft-body cache.
- `s25_affordances_test.gd` T1–T9 passed (0 failures) on the run after the quiet-window wait. `direct_touch_test.gd` and `adult_gameplay_test.gd` passed. `adult_position_test.gd` still fails the same 6 checks on this commit and on `3de8d84` (mouth open, chest breath, tip above the chin, base in frame, glute morphs). `s25_partner_hands_test.gd` still fails the prone `-50`/`-51` check because `_presentation_hands()` returns `[]` (appendix A2). Those assertions were not edited.

## Round 3 (device notes on ZIP `a8bb0f0`)

Three defects, measured against `burnice_base.blend`, `burnice_blow.blend` and `yuri_backshots.blend`. Headless numbers below are not device approval.

1. **Iris.** `export_burnice.py` turned toon trees into Principled and left `eyes.012` as a procedural gradient. glTF wrote it unlit with no colour, so the authored `eye_bake` from `7b2549b` was gone. The eye-island UVs in the new GLB were the source UVs shifted by exactly (−0.5, +0.5) in glTF space from that older file. The export now shifts those loops by +0.5/+0.5 in Blender and embeds `eye_bake` (512²). After re-export the UV range matches the older GLB (`u` 0.0148–0.9422, `v` 0.0042–0.9639) and Godot imports `eyes.012` with an albedo texture. Sclera and lashes are the source RGB again, not unlit-empty. Pose slices at z=0.50, 0.90, 1.00, 1.35, 1.40 and 1.50 still match the viewport bake. `clothes.061` still uses `体.png`.

2. **Piece direction.** In both reference scenes the shaft is Blender +Z, length 0.139 m (`yuri_backshots` `penis.001`) and 0.147 m (`burnice_blow` `penis.comdom`). The glTF keeps that as +Y under an armature scale of 0.416, so in pivot space the glare sat at about +Y 0.06 m while the tip marker and every approach use −Z (`marker` dot −Z was already 1). `_align_piece_model` rotates −90° about X and scales the glans onto `TIP_LENGTH` (0.141). After that, the glare extreme is at the tip marker (z=−0.1269 at erection scale 0.9).

3. **Camera.** Reference backshots camera is 1.13–1.57 m from the body, 45 mm, FOV 43.6°. On the baked rest the head was outside the frame: chair ndc y −0.67 at 0.77 m, prone −0.05 at 0.77 m, stand −0.18 at 0.65 m, rear −0.03 at 1.26 m. `pull` only moves the eye. After: chair 1.96 m (head y 0.07), prone 1.67 m (0.20), stand 1.47 m (0.06), rear 1.61 m (0.09). Oral and chest_close were left as the close shots (head already inside).

`character_lifecycle_test.gd` finished with an empty error list. `piece_size_deprecation_test.gd` reported 0 failures. `adult_position_test.gd` still fails the same three oral checks with and without these edits (`cara` −0.414, chest scale not above 1.001, piece base above the 0.78 line). Those are not from this round. BUBUROSTO was not edited.

## Project

ROSE 1.4.10, Godot 4.7.2. Game featuring a stylized female character (Burnice). The work here is technical 3D character work: modeling, rigging, GLB export/import, materials and lighting. The owner (Lucas) judges similarity to reference videos on a Galaxy S25 — headless results are NEVER device approval, and no numeric similarity percentage is ever given from headless work.

## What Burnice is

- New character built separately from BUBUROSTO (which stays intact as template/reference/fallback — NEVER delete, rename or alter BUBUROSTO files).
- Source: amplected Blender models (fan-made Zenless Zone Zero). Project is personal-use only, never commercialized.
- Burnice = `rig.002` in `burnice_base.blend`, main body mesh `body.011` (3,430 verts). Exported to `assets/burnice.glb` (918 bones, 11 skinned meshes). Room furniture exported to `assets/burnice_room.glb` (not loaded by the game yet).
- Burnice is the startup default. Source `.blend` files are in `blender-models/` (Git LFS, 8 files, 2.9 GB). **To see Burnice in Blender, open `blender-models/burnice_base.blend`.**

## What was done (branch history, oldest → newest)

- Integration (base `11f4db2`, refactoring Batch 1): piece export + replacement, Burnice export + rig mapping (`rig/burnice.tres`, `rig/active/burnice_muscles.tres`), character catalog, slider deprecation. HEAD `4deacdc`, ZIP delivered.
- Correction round 1 (HEAD `b4876ff`): white body (procedural materials w/o Principled BSDF exported white) → re-export with Principled conversion; brown neck band (shadow-tone RGB read by exporter) → skin tone; rear poses starting facing forward (rig-front sign flipped) → per-character `front_sign`; Burnice as startup default. ZIP delivered.
- Correction round 2 (HEAD `6a23a24`, 7 commits): lab lights reduced (skin was clipping to pure white); contact anchors derived from her own mesh; head pitch distributed across neck bones; boot crouch ramp + zero standing knee request; re-export with authored iris texture, materials, hair re-skinning, armature scale baked into joints; neck split in visual `present()`; free-idle rest grips fixed to physical body anchors. ZIP `6a23a24` delivered.
- `883a1c2`: amplected source `.blend` files committed via Git LFS.

## Round 2 diagnoses (measured, from `BURNICE_PARITY_REPORT_R2.md`)

- **Eyes:** head uses `eyes.012` (100% procedural, no iris texture). Authored concentric-disc iris texture (`eye_bake`, 512²) applied in re-export. Note: `eyebird.webp` is NOT the iris texture (bird mask from an unused material). Eyebrows: 0 faces in source.
- **Skin washout:** lab lights were 2–3.3× albedo. Fixed by reducing lights; 0 pure-white pixels in torso re-render.
- **Hair/neck:** hair re-skinned to `DEF-spine.006` (head) + `DEF-spine.005` (neck). Head pitch split across `.004/.005/.006`. Latent finding: effective split is 30/60/10, not documented 30/30/40 (1-line fix pending decision).
- **Scale:** mesh rendered ~2% larger and 26–55 mm above skeleton; fixed by baking armature scale 1.0205 into the 921 joint translations.
- **Toon shading:** real import limitation — `SHADERTORGB` has no glTF/StandardMaterial3D equivalent. Post-R7 shader work.

## Measured cause (2026-12-08, this branch)

The Blender viewport is the constrained Rigify pose. glTF was exporting the edit-bone rest. Those are not the same shape.

| | Viewport pose (what Blender shows) | Edit rest (what the old GLB exported) |
|---|---|---|
| Lumbar `DEF-spine.001` | 0.146 m | 0.093 m |
| Shin `DEF-shin.L` | 0.242 m | 0.301 m |
| Hip width | 0.173 m | 0.149 m |
| Chest depth at z=1.40 | 0.249 m | 0.228 m |

Side views of the unclothed body: the rest has a long neck, a flat chest and narrow hips; the pose has the chest, waist and legs the owner sees. Workbench images from that comparison are not in the repo. Slice widths of the baked mesh match the viewport pose at z=0.50, 0.90, 1.00, 1.35, 1.40 and 1.50.

A second export bug: re-parenting was dropped, so `DEF-upper_arm` and `DEF-thigh` no longer descended from chest and pelvis. Godot refused the model (`Hierarquia inválida`) and the game stayed on Rosé. `MCH-ear_handle.L.003` also carried a rest scale of about 1.000013, which fails Godot's unit-scale check.

`clothes.061` sampled `体.png` but the toon collapse read the 0.1 shadow RGB, so the legs exported black.

## What the export does now

`DynamicInteraction/game/tools/export_burnice.py` freezes the viewport meshes, copies that pose onto the edit bones, restores the shipped DEF parent map (`burnice_bone_parents.json`), snaps near-unit joint scales, and writes `assets/burnice.glb`. Toon materials become Principled. `clothes.061` keeps `体.png`. BUBUROSTO was not edited.

Godot 4.7.2, after reimport: validator errors 0. In-game rest, Burnice selected: pelvis y 0.999, hip width 0.173, breast y 1.472. `character_lifecycle_test.gd` finished with an empty error list and 0 `SCRIPT ERROR`. That is not device approval.

## Task for the next AI

Round 3 (iris, piece axis, station distance) is on this branch. The owner still has to judge the candidate ZIP on the Galaxy S25. Do not start batches 4–11 in this task.

## Refactoring state (not this task)

- Branch `rose/buburosto-phase-2-2-refinement`. Batches 4–11 remain (affordances, joystick camera). Spec: `phase-2-2/CONTROL_INTERFACE_DESIGN.md` §8.
- Merge of the Burnice work is commit `b1b230f`. Batches 2 and 3 are `f4696ed` and `cb0966f`.

## Pending decisions for Lucas

1. BUBUROSTO `rest()` fix: her head in idle sits +37° back from the same broken grips; disabling the gate is 1 line but changes accepted behavior of hers.
2. Neck split effective 30/60/10 vs documented 30/30/40 — 1-line fix.
3. Toon shader (real limitation, post-R7). Eyebrows (0 faces in source) and surface detail of the lower body (absent in source) — geometry to author, design decision.
4. Torso/leg remodel — not the cause. The viewport pose was never what glTF exported. No remodel in this fix.

## Standing rules

- **S25 is the gate.** Headless numbers are not device approval. Never give a similarity percentage from headless work.
- **Never loosen a test or criterion to get a PASS.** Regression is a safety net, not the work. Fix the specific visible defect in code first, measure it, run regression once.
- **Open questions resolve to the option that makes the Godot model match the Blender source most closely** (owner's permanent rule, 2026-12-06) — do not re-ask at every decision.
- **BUBUROSTO untouched.** Active Body is the sole motor authority. Package only from a clean commit via `package_integration.py`. Small commits, English imperative messages. No push unless Lucas explicitly decides.
- **Do not version** `.godot`, `__pycache__`, loose `*.uid`, temporary probes.
- One Godot process at a time. SceneTree tests: `godot --headless --fixed-fps 60 --path DynamicInteraction/game -s res://tests/<suite>.gd` (no `--quit-after`).
- House rules: `AGENTS.md` in repo root and in `phase-2-1-2/proj-5802/`. Godot binary: `~/workspace/rose-1.4.10/phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`.
