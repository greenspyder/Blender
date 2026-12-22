> Estado: histórico (era 1.4.10, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](AGENTS.md) e [`docs/INDEX.md`](docs/INDEX.md).

# Burnice — Handoff (ROSE 1.4.10)

**Date:** 2026-12-08. **Branch:** `rose/burnice-integration` (on remote, GitHub `greenspyder/Blender`). **HEAD:** `883a1c2` (see git log; this doc was committed on top of it). **Last ZIP:** `ROSE_1_4_10_Phase_2_2_Candidate_6a23a24.zip` (95,862,246 bytes, 279 files, SHA-256 `510479e76124d124f5aabdffb5c428cf8fc70dea3ae48180d8a037f64fd82c04`).

## Project

ROSE 1.4.10, Godot 4.7.2. Adult-only game (explicit sexual content: penis/vagina/oral/anal interaction, ejaculation, nudity). The owner (Lucas) judges similarity to reference videos on a Galaxy S25 — headless results are NEVER device approval, and no numeric similarity percentage is ever given from headless work.

## What Burnice is

- New character built separately from BUBUROSTO (which stays intact as template/reference/fallback — NEVER delete, rename or alter BUBUROSTO files).
- Source: amplected Blender models (fan-made Zenless Zone Zero). Project is personal-use only, never commercialized.
- Burnice = `rig.002` in `burnice_base.blend`, main body mesh `body.011` (3,430 verts). Exported to `assets/burnice.glb` (918 bones, 11 skinned meshes). Room furniture exported to `assets/burnice_room.glb` (not loaded by the game yet).
- Global penis model = `penis.001` (from `yuri_backshots.blend`), exported to `assets/penis_burnice.glb` (15-bone skeleton incl. `balls.bone`). The piece-size slider was deprecated and removed (real model exists now).
- Burnice is the startup default. Source `.blend` files are in `blender-models/` (Git LFS, 8 files, 2.9 GB). **To see Burnice in Blender, open `blender-models/burnice_base.blend`.**

## What was done (branch history, oldest → newest)

- Integration (base `11f4db2`, refactoring Batch 1): penis export + replacement, Burnice export + rig mapping (`rig/burnice.tres`, `rig/active/burnice_muscles.tres`), character catalog, slider deprecation. HEAD `4deacdc`, ZIP delivered.
- Correction round 1 (HEAD `b4876ff`): white body (procedural materials w/o Principled BSDF exported white) → re-export with Principled conversion; brown neck band (shadow-tone RGB read by exporter) → skin tone; rear poses starting facing forward (rig-front sign flipped) → per-character `front_sign`; Burnice as startup default. ZIP delivered.
- Correction round 2 (HEAD `6a23a24`, 7 commits): lab lights reduced (skin was clipping to pure white); vaginal/breast anchors derived from her own mesh + `inward` → `+pelvis.y`; head pitch distributed across neck bones; boot crouch ramp + zero standing knee request; re-export with authored iris texture, materials, hair re-skinning, armature scale baked into joints; neck split in visual `present()`; free-idle rest grips fixed to physical body anchors. ZIP `6a23a24` delivered.
- `883a1c2`: amplected source `.blend` files committed via Git LFS.

## Round 2 diagnoses (measured, from `BURNICE_PARITY_REPORT_R2.md`)

- **Eyes:** head uses `eyes.012` (100% procedural, no iris texture). Authored concentric-disc iris texture (`eye_bake`, 512²) applied in re-export. Note: `eyebird.webp` is NOT the iris texture (bird mask from an unused material). Eyebrows: 0 faces in source.
- **Skin washout:** lab lights were 2–3.3× albedo. Fixed by reducing lights; 0 pure-white pixels in torso re-render.
- **Hair/neck:** hair re-skinned to `DEF-spine.006` (head) + `DEF-spine.005` (neck). Head pitch split across `.004/.005/.006`. Latent finding: effective split is 30/60/10, not documented 30/30/40 (1-line fix pending decision).
- **Genitalia:** cleft EXISTS in source (36–51 mm, preserved). External vulva/anus relief does NOT exist in source (smooth mound). `vagina.001`/`asshole.001`/`lips.001`/`inside.001` are 0-face material slots (masked out, never reach export).
- **Penetration:** anchors were on the Rosé branch; now derived from her own mesh. Max-approach probe: tip–anchor 0.066 m, `_real_contact=true` (4/4).
- **Scale:** mesh rendered ~2% larger and 26–55 mm above skeleton; fixed by baking armature scale 1.0205 into the 921 joint translations.
- **Toon shading:** real import limitation — `SHADERTORGB` has no glTF/StandardMaterial3D equivalent. Post-R7 shader work.

## ⚠️ OWNER'S VERDICT — THE PARITY REPORT IS REFUTED (2026-12-08 11:35)

**Lucas analyzed `burnice_base.blend` himself: the model is NOT broken in Blender the way it is in Godot. The file is rich and beautiful; the Godot model came out horrible.**

On the S25 (ZIP `6a23a24`), **breasts, torso, neck, anus and vagina are STILL wrong**. The round-2 parity report's central claim (torso/breasts/legs are faithful to the source, so "remodel is a design decision") is **WRONG** — do not trust it. The investigation restarts from the owner's direct Blender inspection. Re-measure everything with side-by-side renders (Blender nude side view vs Godot nude side view) before asserting anything about the source shape. The clothing in the Blender reference hides the torso (crop top + skirt + jacket), and the reference is a front view — the side profile is what matters.

## Refactoring state (NOT finished)

- Branch `rose/buburosto-phase-2-2-refinement`, checkout `~/workspace/rose-1.4.10/phase-2-1-2/proj-5802/`, HEAD **`11f4db2`** (Batch 1 only — dead-code removal in `adult_interaction.gd`, −83 lines).
- Batches 2–11 were NEVER done: removals in `gameplay/`, `rig/`, `cloth/`; extractions; context comments; deprecated branches; **affordances** (low-opacity icons over body parts, eye toggle top-right, two-handed forms, white range line, remove E/D "prender" buttons) and **joystick orbits camera + redefined top-right return-to-default button**. Spec: `~/workspace/rose-1.4.10/phase-2-2/CONTROL_INTERFACE_DESIGN.md` §8.
- **Owner's order, revised (2026-12-08 11:49): complete refactoring batches 2–11 and merge Burnice, so the work starts from a more refactored point.** The model fix remains the focus, but it lands on the refactored + merged tree. (An earlier narrowing to "model fix only" was superseded by this order.)

## Task for the next AI (refactor first, then merge, then model fix)

1. **Complete refactoring batches 2–11** on `rose/buburosto-phase-2-2-refinement` (HEAD `11f4db2`, Batch 1 only): removals in `gameplay/`, `rig/`, `cloth/`; extractions; context comments; deprecated branches; affordances (icons + eye toggle + two-handed forms + white range line, remove E/D "prender" buttons) and joystick orbits camera + redefined top-right return-to-default button (spec: `CONTROL_INTERFACE_DESIGN.md` §8). Verify each batch with the relevant tests; never loosen a test.
2. **Merge `rose/burnice-integration` into the refactored tree.** Resolve conflicts (mainly `adult_interaction.gd`, possibly `player_options.gd`). Keep the refactoring structure, reapply the integration's functional changes.
3. **Diagnose WHY the Godot model is wrong** on the merged tree. Source (`.blend`) vs Godot (`burnice.glb`, in-game). Check: GLB export, Godot import, skeleton/bone rest poses, pose-solver targets, Active Body segments/radii (`burnice_muscles.tres`), materials, lighting. Focus: breasts, torso, neck, anus, vagina. Deliver measured cause(s) with evidence (numbers + side-by-side renders). If a cause is a real import limitation, report what and why with evidence.
4. **Fix the diagnosed causes** on the merged tree. The Burnice model is the focus — it is what the owner will judge on the S25.
5. **Verify headless and package** a new ZIP from a clean commit via `DynamicInteraction/package_integration.py` → `~/workspace/rose-1.4.10/phase-2-2/ROSE_1_4_10_Phase_2_2_Candidate_<short-hash>.zip`; verify extraction/import/main scene (0 `SCRIPT ERROR`).

## Pending decisions for Lucas

1. BUBUROSTO `rest()` fix: her head in idle sits +37° back from the same broken grips; disabling the gate is 1 line but changes accepted behavior of hers.
2. Neck split effective 30/60/10 vs documented 30/30/40 — 1-line fix.
3. Toon shader (real limitation, post-R7). Eyebrows (0 faces in source) and external vulva/anus relief (absent in source) — geometry to author, design decision.
4. Torso/leg remodel — SUSPENDED by the parity directive, but the parity claim is now refuted; revisit after the new diagnosis.

## Standing rules

- **S25 is the gate.** Headless numbers are not device approval. Never give a similarity percentage from headless work.
- **Never loosen a test or criterion to get a PASS.** Regression is a safety net, not the work. Fix the specific visible defect in code first, measure it, run regression once.
- **Open questions resolve to the recommended option for maximum similarity to the reference videos** (owner's permanent rule, 2026-12-06) — do not re-ask at every decision.
- **BUBUROSTO untouched.** Active Body is the sole motor authority. Package only from a clean commit via `package_integration.py`. Small commits, English imperative messages. No push unless Lucas explicitly decides.
- **Do not version** `.godot`, `__pycache__`, loose `*.uid`, temporary probes.
- One Godot process at a time. SceneTree tests: `godot --headless --fixed-fps 60 --path DynamicInteraction/game -s res://tests/<suite>.gd` (no `--quit-after`).
- Reference videos/spec: `~/workspace/rose-1.4.10/phase-2-2/VIDEO_REPRODUCTION_SPEC.md` (V1–V28). **V5 is the whole-product character reference.** Key frames: `~/workspace/rose-1.4.10/phase-2-2/reference-frames/`.
- House rules: `AGENTS.md` in repo root and in `phase-2-1-2/proj-5802/`. Godot binary: `~/workspace/rose-1.4.10/phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`.
