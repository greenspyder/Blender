> Estado: histórico (era 1.4.10, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](AGENTS.md) e [`docs/INDEX.md`](docs/INDEX.md).

# Hibana — Handoff (ROSE 1.4.10)

**Date:** 2026-12-09. **Branch:** `rose/hibana-integration` (local only, not pushed). **Base:** `c04c981` on `rose/burnice-integration`. **Game revision packaged:** `e83d7fdd2a7ccd6867b3267460f538f86c2d2557`.

**ZIP:** `/workspace/artifacts/ROSE_1_4_10_Hibana.zip`  
283 files · 105,581,312 bytes · SHA-256 `db4922c90cea6ec7de5e77f56f6d3fae83c43ba074d4d798f94836d80fca589e`  
Built with `DynamicInteraction/package_integration.py --final-cloth` from that commit (`git archive` of `DynamicInteraction/game` only). The notice inside the ZIP is still the 1.4.10 cloth notice; the script was not changed. No Android run.

Commits on the branch, oldest first:

- `4446460` Add Hibana mesh, rig profile, and muscle settings
- `b8f77a3` Default startup to Hibana and deprecate Burnice
- `e83d7fd` Aim Hibana anchors and share the rig-family gates

`CHECKPOINT.md` and the existing handoffs were not edited.

## What changed

Hibana is the startup profile (`rig/full_body_lab.tscn` → `rig/hibana.tres`). Burnice stays in the catalog with `deprecated = true` (same contract as `chair_lean` / `surface`): files and code remain, the card reads "BURNICE (depreciada)" with a disabled "Depreciada" button, and `character_manager` will not boot or switch to her. BUBUROSTO was not edited. The piece is still `assets/penis_burnice.glb`. The piece-size slider stays deprecated.

A saved `player/character` of `rose` or `buburosto` still wins over the new default. A saved `burnice` or an unknown id falls through to Hibana. Headless checks that must open Hibana need `user://gameplay_ui.cfg` absent.

## Source inspection (read-only)

`hibana_base.blend` is the base (collection `chars/hibana`, armature `rig.002`, skin `body.011`). The other six blends are pose/action files. All seven LFS objects are real `BLENDER` files, not 134-byte pointers. Originals were not saved. Other characters in the base file (iris, tamaki, male) were not exported. `skills/` is not in the repository; nothing from the public skill repos was vendored.

Rig `rig.002`: 927 bones, 180 deform, 173 named `DEF-`. Burnice source: 924 bones, 177 deform, 173 `DEF-`. Same pelvis rest head `(0, 0.0543, 1.0839)`. Armature scale `1.02052` was baked into joints and mesh vertices. 85 DEF bones were reparented onto a DEF ancestor (the Godot parent map). Viewport pose was applied (action `kat.001`, frame 2); about five deform bones were posed, mostly the breasts (~10–16°). Evaluated skin before export: 26,390 verts, 26,302 polys.

Weights on base `body.011` (weight > 0.01), Hibana vs Burnice `body.011`:

| Group | Hibana | Burnice |
|---|---:|---:|
| DEF-breast.L | 341 | 30 |
| DEF-pelvis.L | 324 | 136 |
| DEF-thigh.L | 381 | 18 |
| DEF-jaw | 13 | 6 |
| DEF-hand.L | 68 | (group not present under that name) |
| DEF-f_index.01.L | 120 | (same) |
| DEF-thumb.01.L | 133 | (same) |
| butt.l | 107 | 6 |
| butt.r | 2 | 109 |

Same DEF count. Hibana has more direct DEF weight on breast, pelvis, thigh, and the finger bones of the body mesh. Not a different rig topology.

Lower openings are not faced orifices. On base `body.011` (3,335 polys, 42 slots) `vagina.001`, `asshole.001`, `inside.001`, `lips.001`, and `lips` each have 0 polygons. Evaluated boundary loops in the pelvic band (z 0.85–1.25, radius < 0.05): only a bilateral rear pair, 8 edges, r = 0.0141 m, centers `(±0.1027, 0.1112, 1.0425)`, relative to the pelvis `(±0.103, +0.057, −0.041)`. Burnice also has a centered 16-edge loop, r = 0.0098 m, at relative `(0, −0.007, −0.087)`. Hibana does not. The front "cavity" in `|x| < 0.06`, z 0.95–1.16 is shell thickness: 0.1464 m from outer `(0.058, −0.0925, 0.996)` to inner `(−0.013, 0.054, 1.077)` at the pelvis, not a canal. Back depth 0.0563 m.

Mouth: no shape keys. Across all seven files, no jaw/lip curve spans more than 0.05. The maximum is action `juri`, `jaw_master_mouth` location, span 0.00546 m, and nothing else qualifies. Action counts: base 58, blow 91, ride 92, amazon 92, ass 117, boner 86, cum 109. The mouth does not open. `facial_channels.jaw` records `DEF-jaw_master`, but adult mouth motion is driven by blend shapes (`mouth_open` / `Mouth_Open01`), which this mesh does not have.

Materials are Eevee toon (Diffuse + ShaderToRGB + ramps), not Principled, and the skin has no usable image (packed `eye.webp` is 0×0). Export replaced the surface with Principled BSDF using the chromatic RGB node, so the body is not white and there is no `baseColorTexture`. Toon shading does not survive. Approximate albedo: `skin.001` / `skin.face.003` `(0.704, 0.467, 0.306)`, `skin.nipple.005` `(0.884, 0.550, 0.616)`, `hair.sam.007` `(0.889, 0.802, 0.883)`. That hair RGB is the light ramp stop; the dark stop is about `(0.13, 0.07, 0.22)` and was not used. Godot rejected 12 facial bone rests whose scale was ~1.00003; node scales within 1e-3 of 1 were removed from the GLB (0 bad bones of 927 after that).

## Godot load (headless, suites not run)

`main.tscn` after import, with no saved character: `ID hibana`, `ready true`, manager errors empty, 0 `SCRIPT ERROR`, 927 visual bones. `Malformed message!` from the debug adapter is the usual harmless line. BUBUROSTO was not re-imported in this pass.

| Measure | Value |
|---|---|
| Leg | 0.9362 m |
| Skin AABB height (`body_011`) | 1.595 m (y from −0.001) |
| Bone Y head / pelvis / foot | 1.6161 / 1.0144 / 0.1187 (span 1.4974 m) |
| Pelvis basis X | (1, 0, 0) |
| Pelvis basis Y | (0, 0.778, 0.628) |
| Pelvis basis Z | (0, −0.628, 0.778) |
| `front_sign` | 1 (mesh faces +Z; not taken from the tilted pelvis) |

Anchors are bone-local offsets divided by leg length, then stored in `HIBANA_ANCHORS`. World points below are the rest pose after that.

| Target | /leg (x, y, z) | World (m) |
|---|---|---|
| Oral (`skin.lips`, n=692) | (0, 0.044, 0.098) | (0.000, 1.653, 0.110) |
| Breast midpoint (nipple, n=209+209) | (0, 0.167, 0.102) | (0.000, 1.438, 0.127) |
| Breast L / R | (±0.085, 0.167, 0.102) | (±0.079, 1.438, 0.127) |
| Vaginal stand-in | (0, −0.033, 0.054) | (0.000, 0.959, −0.036) |
| Glute L / R (n=26 / 28) | (±0.090, −0.030, −0.019) | (±0.084, 1.004, −0.087) |

The vaginal value is the midpoint of the deepest bilateral underside pair in pelvis space (local Y negative, so `+pelvis.y` still points toward the pelvis origin). It is not a measured introitus. Glute centroids use the rear band below the pelvis origin. Muscles, soles, `camera_height` 0.98, mass 60, collider, and `neck_pitch_split (0.3, 0.3, 0.4)` are copies of Burnice, not retuned. Clothing roles are a bounding-box split: upper `body_010` + `body_006`, lower `dress` + `dress_001` + `body_009`. `head_003` (2 faces) is unassigned glare.

Piece shaft (tip − pivot), angle above horizontal, after the anchors above. The probe angle between the shaft and (anchor − bone origin) is not the penetration axis and is not listed.

| Pose | Shaft (normalized) | Above horizontal | Tip (m) |
|---|---|---:|---|
| oral | (−0.155, −0.159, −0.975) | −9.1° | (0.018, 1.569, 0.136) |
| rear | (−0.050, 0.356, 0.933) | +20.9° | (0.007, 0.768, −0.127) |
| chair | (−0.049, 0.109, 0.993) | +6.3° | (0.000, 0.744, −0.138) |
| chest_close | (−0.003, 0.999, −0.048) | +87.2° | (0.001, 1.282, 0.106) |

Rear points +Z and oral points −Z, which matches a character facing +Z. Floor-entry knee/hip request is 0/0 for Hibana, same gate as Burnice. Rest grips use the physical bodies, same as the Burnice fix.

## Pending

- No mouth blend shapes, so the mouth will not open in play. Do not invent shape keys.
- No faced vaginal or anal opening. The stand-in anchor is the underside midpoint, not an introitus.
- Muscles, soles, camera, collider, and clothing classification were not retuned on this mesh.
- Hair and skin are flat Principled colors. Toon ramps and the missing iris texture do not export (`eye.webp` is empty).
- `tests/player_interface_test.gd` still expects character cards `rose` and `buburosto` only. That assertion was already stale when Burnice was added. It was not changed. `character_lifecycle_test.gd` now expects Hibana as the recovery default and Burnice as a disabled card. Suites were not run.
- No device pass. Headless load is not approval.

## Free-pose check (2026-12-09, device report)

The device report describes a free standing pose with the trunk twisted, the head rolled about 90°, one arm over the head, and a swollen belly. The capture file named in that report was not in this workspace, so the comparison below is to that description, not to the pixels. No game file was changed. Burnice and BUBUROSTO were not edited.

`main.tscn`, no saved character: `ID hibana`, `ready true`, position `free`, 0 `SCRIPT ERROR`.

### 1. Exported pose

`kat.001` on `rig.002` is frames 1–2 only. Its body curves are scale keys (largest listed body span is 0.59 on `tweak_spine.001` scale), not a twist animation. DEF bones carry `COPY_TRANSFORMS` (influence 1). The earlier note that only about five DEF bones were posed counted raw pose channels. The evaluated matrices differ from the edit rest by more than 2° on 110 DEF bones. Hands and fingers differ by about 140°. That evaluated pose is what `pose.armature_apply` baked.

Evaluated bone +Y at frame 2 (Blender, Z up) matches the Godot rest (Y up) after the axis swap:

| Bone | Blender +Y vs +Z | Godot rest +Y vs +Y |
|---|---:|---:|
| DEF-spine.006 (head) | 2.5° | 2.5° |
| DEF-spine.002 (chest) | 9.6° | 9.6° |
| DEF-upper_arm.L / R | 138.4° | 138.4° |
| DEF-thigh.L | 179.0° | 179.0° |

Head and spine bone +X are world +X (no roll). Both arms match. A point cloud of `body_011` + `head_002` at those vertices is a symmetric standing figure: arms out, head on the neck, face toward +Z. It is an A-pose, not a one-arm-up pose. Frame 2 was not replaced.

### 2. DEF parents

In the imported skeleton the chain is `DEF-spine` → `.001` → `.002` → `.003` → `.004` → `.005` → `.006`. `DEF-shoulder.L/R` parent to `.003`. Upper arms parent to the shoulders. Thighs parent to `DEF-spine`. No parent in that chain puts the head or one arm off the upright pose above.

### 3. In-game free pose

Angles are from the visual skeleton (`core.skin`), not the reference copy. "Full" is the angle between the posed basis and the rest basis. Lateral/forward lean is the pelvis-origin → head-origin line against world up. Arm angle is the upper-arm bone +Y against straight down. Left and right matched within 1° unless noted.

| | At ready (pose = rest) | After 3 s of free physics |
|---|---:|---:|
| Trunk lateral | 0° | 2.6° |
| Trunk forward | 6.9° | 6.9° |
| Head full / roll of +X | 0° / 0° | 14.7° / ~14° |
| Chest full | 0° | 3.1° |
| Upper arm vs down | 41° (A-pose) | ~16° |
| Forearm full vs rest | 0° | ~36° |
| Thigh full vs rest | 0° | 17° |

The 41° arm angle is the baked A-pose, same on both sides, not a twist. Three seconds of the copied Burnice muscles lower the arms and tilt the head about 15°. They do not roll the head to 90° or lift one arm over the head. Pelvis bone +Y stays 39° from world up; that is the rest axis of this rig (same family as Burnice), not a sideways lean of the body line.

### 4. Scale

All 927 bone rests pass the validator (basis scale equal to 1). For every skin bind, `global_rest * inverse_bind` is angle 0. On 8,000 vertices of `body_011` at rest, the skinning residual max is 9e-7 m. There is no residual armature scale twisting the body. Armature scale 1.02052 stays baked, as in the export section above.

The described device pose was not reproduced headless, so the mesh, the DEF map, and the muscle numbers were left as they were. The game revision and the ZIP are unchanged: `e83d7fd`, 283 files, 105,581,312 bytes, SHA-256 `db4922c90cea6ec7de5e77f56f6d3fae83c43ba074d4d798f94836d80fca589e`.

## Device capture vs headless (2026-12-09)

The capture `1796790959183.jpeg` is a paused recording (player chrome at 1.0x). It is not the free stand measured above. No game file was changed.

What the frame shows: knees deeply bent and the pelvis low, her left arm up with the forearm over the hair and the palm down, the other arm hanging, the head cocked toward the raised arm, a partial Satisfação bar, and small white spheres on the cheek, jaw, neck, and upper chest.

Headless free stand, no input, physics 120 Hz, position `free`, base 0, satisfaction 0, contact empty:

| | t = 0 | t = 5 s |
|---|---:|---:|
| Knee bend | 1° | 33–35° |
| Hands vs head bone | both −0.46 m | both about −0.50 m |
| Upper arm vs down | 42° / 42° | 19° / 26° |
| Head vs rest | 0° | 50° (still inside the ~17 s gaze oscillation; a 16 s run peaked near 42° and came back) |
| Trunk lateral | 0° | 11° |

Both feet stay under her. Neither hand rises. That oscillation is `observation.rest`: for Hibana the look-around offset is `head` basis.x, so a small sideways target feeds back into roll. It does not run in a station (`positions.active()` returns first). It does not lift an arm.

Headless `select_position("oral")` (base 6) does match the frame. Settled, before and just after climax:

| | oral, settled | oral, ~1–4 s after climax |
|---|---:|---:|
| Knee bend | 106–113° | 111–113° |
| Pelvis height | 0.48 m | 0.47–0.48 m |
| Left arm vs down | 136–154° | 145–154° |
| Left hand vs head bone | +0.06 to +0.08 m, x ≈ 0 | same, on the midline |
| Right hand vs head bone | −0.50 m | −0.50 m |
| Head vs rest | ~60° | 47–73° |
| Satisfaction / cum life | climbing, cum 0 | t=12 s: sat 100, cum 4.0 s, ejaculation 0.93 s; t=13–16 s: sat 0→27 while cum is still 3.0→0.0 s |

The head bone sits at the top of the skin (bone Y 1.62 m, skin height 1.60 m), so a hand 6–8 cm above that bone is over the skull, which is the forearm-over-the-hair shape in the capture. The white spheres are the cum drops (`CUM_LIFE` 4.4 s). A partial bar together with those drops exists only in the few seconds after climax, while contact raises satisfaction again. That is the frame.

`oral` asks for this on purpose: knees at 108°, and only `arm_l` at elevation 150° / flexion 120° (the other arm stays down). On the rig this was tuned for, that hand stayed about 21 cm out from the mouth. On Hibana the same request brings the left hand to the midline, above the head. The gaze grip is not involved. The belly is the exported mesh; oral contact does not scale it.

The mesh, the DEF map, the muscles, and the oral request were left as they were. Free stand is not this pose. The ZIP is unchanged.

## Face export (2026-12-09)

The free-pose capture is not a bad rest pose. The mesh, the DEF map, and the frame-2 bind are the ones measured above. The face looked blank because the Eevee toon graph (ShaderToRGB, color ramps, ambient occlusion) does not fit in glTF. The first export replaced every surface with one Principled color. Face and lips both became `(0.704, 0.467, 0.306)`, so the mouth line vanished, and `eyes.002` became a flat cyan disc `(0.105, 0.363, 0.444)`. Packed `eye.webp` is 0×0 and was not linked. A Cycles still of the untouched shader, head only, still draws the anime face: purple iris, catchlight, lashes, peach skin.

This export keeps the same pose apply, armature scale bake `1.02052`, 85 DEF reparents, and hair reskin. The rig and the muscles were not changed. Emission bakes of the surface color are `baseColorTexture` on `eyes.002`, `eye.white.002`, `eyelashes.002`, and `skin.face.002`. `skin.face.003` and `skin.lips` stay the flat peach: their UVs run outside 0–1, and a texture of only the in-range island painted the cheeks black. `mouth` uses the darkest authored RGB `(0.206, 0.070, 0.075)`, not the chromatic highlight. Non-metal roughness is 0.72. Godot reimport of the new GLB: 10 meshes, 4 surfaces with an albedo texture. A Cycles still of that head shows peach skin, purple irises, dark lashes, pale brow strokes, and a mouth line. The iris is still the low-poly eye, and some of its UVs leave the 0–1 square, so it is not a pixel match of the viewport.

Clothes: Hibana's legacy upper and lower pieces now start enabled. Burnice does not use that empty-outfit path, so she stays as she was. A phone that already saved `figurino/hibana` `camadas=false` keeps her nude until Vestuário is turned on once.

Game revision: `c902117ea50cdaf132bbeeaff2aa08c281f5bfa1`.  
ZIP: `/workspace/artifacts/ROSE_1_4_10_Hibana.zip`  
283 files · 106,088,418 bytes · SHA-256 `666d17968b0d827b0d9bd2028ec671cd823fcbf7563701ce723f27f230691a7b`  
Built with `DynamicInteraction/package_integration.py --final-cloth` from that commit. Not pushed. No Android run.

## Iris color (2026-12-09)

The purple iris in the export above is not what the Blender viewport draws. `eyes.002` mixes the procedural iris with `eye.webp`. That image is 0×0. The active material output targets Cycles, so a Cycles bake samples the image node's gray default and the iris comes out purple. The Eevee output is the same color graph, but Eevee ignores the empty image, which is why the viewport iris is cyan with a pale catchlight. The bake for `emit_eyes_002` was redone with that mix factor forced to 0. Only that image buffer in `hibana.glb` changed. The mesh is still 175,744 triangles, the skin is still 927 joints, and the other maps, the rig, the muscles, and the Hibana-only clothed default were left as they were.

`main.tscn`, no saved character: `ID hibana`, `ready true`. The only `SCRIPT ERROR` in that check was a throwaway probe cast, not the game. Suites were not run.

Game revision: `5aa0daf02aa5f5a78f45780768f87ce5ae835181`.  
ZIP: `/workspace/artifacts/ROSE_1_4_10_Hibana.zip`  
283 files · 106,110,590 bytes · SHA-256 `a7104b05452838dddca785b919fc81eb92d53cc98c5031055266cd266a50cff0`  
Built with `DynamicInteraction/package_integration.py --final-cloth` from that commit. Not pushed. No Android run.

## Body and clothes (2026-12-09)

The nude body on the phone was not a bad rest pose. `body_011` is the skin under the outfit, and that mesh was not resculpted. The Blender viewport shows the same skin with the jacket and the dress turned on. `dress` is hidden in the source file (`hide_viewport` and `hide_render`); `dress.001` is the visible skirt. The export had been parenting the hidden dress as well, so the lower piece was the viewport skirt plus a second hidden copy. That mesh is no longer skinned. `lower_clothes` is `dress_001` and `body_009`. Upper stays `body_010` and `body_006`.

Hibana still starts dressed when `figurino/hibana` has no saved `camadas`. A phone that already saved both layers off stays nude until Vestuário is turned on once. Burnice is unchanged. Fresh `main.tscn`: `ID hibana`, upper and lower on, garment slots `body_006 body_009 body_010 dress_001`, no `SCRIPT ERROR`. Suites were not run.

Game revision: `bd3255715f5a4aeeabf8d9244b3e1e441f10b258`.  
ZIP: `/workspace/artifacts/ROSE_1_4_10_Hibana.zip`  
283 files · 106,110,558 bytes · SHA-256 `9979637b51585675195931be72bee2930bcd9df02f83bcb12281fe1fee4c0b19`  
Built with `DynamicInteraction/package_integration.py --final-cloth` from that commit. Not pushed. No Android run.

## Necklace, shoes, and the eye map (2026-12-09)

The nude viewport still shows a gold choker and black shoes. Those are separate meshes, not the skin. `body.006` is the choker (gold `clothes.007`, neck band z 1.48–1.51 m). `body.009` is the pair of shoes (dark `clothes.019`, z 0.00–0.12 m). Both had been filed as clothes, so turning the outfit off hid them with the jacket and the skirt. `upper_clothes` is now only `body_010`. `lower_clothes` is now only `dress_001`. `shoes` is `body_009`. The choker is on neither clothing layer, so it stays. Fresh `main.tscn`: both layers on, all four meshes visible. After both layers are turned off: jacket and skirt hidden, choker and shoes still visible. `ID hibana`, `ready true`, no `SCRIPT ERROR`.

The flat cyan discs were the eye map missing the mesh. `eyes.002` UVs run outside 0–1 (about x −0.43–0.44, y −0.45–0.44 in Blender space). The cyan bake only paints the 0–1 square, and the iris sits partly outside it, so the game sampled the flat field. The same is true of the lashes and the small face patch. Those four maps were baked again with the mix on `eyes.002` forced to the viewport path, onto one 0–1 layout of `UVMap` (mirror applied, cage only). The head's texture coordinates in `hibana.glb` use that same layout. A Cycles still of the patched GLB shows cyan irises, the pale catchlight, dark lashes, brow strokes, and the two cheek marks. The mesh is otherwise the dressed export already in game: same vertices, same joints. `skin.face.003` and the lips stay flat peach. The toon cavity (nose shadow, lip line) is still not a texture. Suites were not run.

Game revision: `40ad5d087fbd1cb264e56bec5c15ad8d5407e07e`.  
ZIP: `/workspace/artifacts/ROSE_1_4_10_Hibana.zip`  
283 files · 106,252,742 bytes · SHA-256 `b6bbe4ac99c752ea1e246e065d969b4e65f9857bf7f1f26b9c5d79ab0a9c12e8`  
Built with `DynamicInteraction/package_integration.py --final-cloth` from that commit. Not pushed. No Android run.

