# Hibana — Handoff (ROSE 1.4.10)

Date: 2026-12-09. Branch: rose/hibana-integration (local only, not pushed). Base: c04c981 on rose/burnice-integration. Game revision packaged: e83d7fdd2a7ccd6867b3267460f538f86c2d2557.

ZIP: /workspace/artifacts/ROSE_1_4_10_Hibana.zip
283 files · 105,581,312 bytes · SHA-256 db4922c90cea6ec7de5e77f56f6d3fae83c43ba074d4d798f94836d80fca589e
Built with DynamicInteraction/package_integration.py --final-cloth from that commit (git archive of DynamicInteraction/game only). The notice inside the ZIP is still the 1.4.10 cloth notice; the script was not changed. No Android run.

Commits on the branch, oldest first:

- 4446460 Add Hibana mesh, rig profile, and muscle settings
- b8f77a3 Default startup to Hibana and deprecate Burnice
- e83d7fd Aim Hibana anchors and share the rig-family gates

CHECKPOINT.md and the existing handoffs were not edited.

## What changed

Hibana is the startup profile (rig/full_body_lab.tscn → rig/hibana.tres). Burnice stays in the catalog with deprecated = true (same contract as chair_lean / surface): files and code remain, the card reads "BURNICE (depreciada)" with a disabled "Depreciada" button, and character_manager will not boot or switch to her. BUBUROSTO was not edited. The piece is still assets/penis_burnice.glb. The piece-size slider stays deprecated.

A saved player/character of rose or buburosto still wins over the new default. A saved burnice or an unknown id falls through to Hibana. Headless checks that must open Hibana need user://gameplay_ui.cfg absent.

## Source inspection (read-only)

hibana_base.blend is the base (collection chars/hibana, armature rig.002, skin body.011). The other six blends are pose/action files. All seven LFS objects are real BLENDER files, not 134-byte pointers. Originals were not saved. Other characters in the base file (iris, tamaki, male) were not exported. skills/ is not in the repository; nothing from the public skill repos was vendored.

Rig rig.002: 927 bones, 180 deform, 173 named DEF-. Burnice source: 924 bones, 177 deform, 173 DEF-. Same pelvis rest head (0, 0.0543, 1.0839). Armature scale 1.02052 was baked into joints and mesh vertices. 85 DEF bones were reparented onto a DEF ancestor (the Godot parent map). Viewport pose was applied (action kat.001, frame 2); about five deform bones were posed, mostly the breasts (~10–16°). Evaluated skin before export: 26,390 verts, 26,302 polys.

Weights on base body.011 (weight > 0.01), Hibana vs Burnice body.011:

| Group | Hibana | Burnice |
|---|---|---|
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

Lower openings are not faced orifices. On base body.011 (3,335 polys, 42 slots) vagina.001, asshole.001, inside.001, lips.001, and lips each have 0 polygons. Evaluated boundary loops in the pelvic band (z 0.85–1.25, radius < 0.05): only a bilateral rear pair, 8 edges, r = 0.0141 m, centers (±0.1027, 0.1112, 1.0425), relative to the pelvis (±0.103, +0.057, −0.041). Burnice also has a centered 16-edge loop, r = 0.0098 m, at relative (0, −0.007, −0.087). Hibana does not. The front "cavity" in |x| < 0.06, z 0.95–1.16 is shell thickness: 0.1464 m from outer (0.058, −0.0925, 0.996) to inner (−0.013, 0.054, 1.077) at the pelvis, not a canal. Back depth 0.0563 m.

Mouth: no shape keys. Across all seven files, no jaw/lip curve spans more than 0.05. The maximum is action juri, jaw_master_mouth location, span 0.00546 m, and nothing else qualifies. Action counts: base 58, blow 91, ride 92, amazon 92, ass 117, boner 86, cum 109. The mouth does not open. facial_channels.jaw records DEF-jaw_master, but adult mouth motion is driven by blend shapes (mouth_open / Mouth_Open01), which this mesh does not have.

Materials are Eevee toon (Diffuse + ShaderToRGB + ramps), not Principled, and the skin has no usable image (packed eye.webp is 0×0). Export replaced the surface with Principled BSDF using the chromatic RGB node, so the body is not white and there is no baseColorTexture. Toon shading does not survive. Approximate albedo: skin.001 / skin.face.003 (0.704, 0.467, 0.306), skin.nipple.005 (0.884, 0.550, 0.616), hair.sam.007 (0.889, 0.802, 0.883). That hair RGB is the light ramp stop; the dark stop is about (0.13, 0.07, 0.22) and was not used. Godot rejected 12 facial bone rests whose scale was ~1.00003; node scales within 1e-3 of 1 were removed from the GLB (0 bad bones of 927 after that).

## Godot load (headless, suites not run)

main.tscn after import, with no saved character: ID hibana, ready true, manager errors empty, 0 SCRIPT ERROR, 927 visual bones. Malformed message! from the debug adapter is the usual harmless line. BUBUROSTO was not re-imported in this pass.

| Measure | Value |
|---|---|
| Leg | 0.9362 m |
| Skin AABB height (body_011) | 1.595 m (y from −0.001) |
| Bone Y head / pelvis / foot | 1.6161 / 1.0144 / 0.1187 (span 1.4974 m) |
| Pelvis basis X | (1, 0, 0) |
| Pelvis basis Y | (0, 0.778, 0.628) |
| Pelvis basis Z | (0, −0.628, 0.778) |
| front_sign | 1 (mesh faces +Z; not taken from the tilted pelvis) |

Anchors are bone-local offsets divided by leg length, then stored in HIBANA_ANCHORS. World points below are the rest pose after that.

| Target | /leg (x, y, z) | World (m) |
|---|---|---|
| Oral (skin.lips, n=692) | (0, 0.044, 0.098) | (0.000, 1.653, 0.110) |
| Breast midpoint (nipple, n=209+209) | (0, 0.167, 0.102) | (0.000, 1.438, 0.127) |
| Breast L / R | (±0.085, 0.167, 0.102) | (±0.079, 1.438, 0.127) |
| Vaginal stand-in | (0, −0.033, 0.054) | (0.000, 0.959, −0.036) |
| Glute L / R (n=26 / 28) | (±0.090, −0.030, −0.019) | (±0.084, 1.004, −0.087) |

The vaginal value is the midpoint of the deepest bilateral underside pair in pelvis space (local Y negative, so +pelvis.y still points toward the pelvis origin). It is not a measured introitus. Glute centroids use the rear band below the pelvis origin. Muscles, soles, camera_height 0.98, mass 60, collider, and neck_pitch_split (0.3, 0.3, 0.4) are copies of Burnice, not retuned. Clothing roles are a bounding-box split: upper body_010 + body_006, lower dress + dress_001 + body_009. head_003 (2 faces) is unassigned glare.

## Piece shaft (tip − pivot), angle above horizontal, after the anchors above

The probe angle between the shaft and (anchor − bone origin) is not the penetration axis and is not listed.

| Pose | Shaft (normalized) | Above horizontal | Tip (m) |
|---|---|---|---|
| oral | (−0.155, −0.159, −0.975) | −9.1° | (0.018, 1.569, 0.136) |
| rear | (−0.050, 0.356, 0.933) | +20.9° | (0.007, 0.768, −0.127) |
| chair | (−0.049, 0.109, 0.993) | +6.3° | (0.000, 0.744, −0.138) |
| chest_close | (−0.003, 0.999, −0.048) | +87.2° | (0.001, 1.282, 0.106) |

Rear points +Z and oral points −Z, which matches a character facing +Z. Floor-entry knee/hip request is 0/0 for Hibana, same gate as Burnice. Rest grips use the physical bodies, same as the Burnice fix.

## Pending

- No mouth blend shapes, so the mouth will not open in play. Do not invent shape keys.
- No faced vaginal or anal opening. The stand-in anchor is the underside midpoint, not an introitus.
- Muscles, soles, camera, collider, and clothing classification were not retuned on this mesh.
- Hair and skin are flat Principled colors. Toon ramps and the missing iris texture do not export (eye.webp is empty).
- tests/player_interface_test.gd still expects character cards rose and buburosto only. That assertion was already stale when Burnice was added. It was not changed. character_lifecycle_test.gd now expects Hibana as the recovery default and Burnice as a disabled card. Suites were not run.
- No device pass. Headless load is not approval.

---
_Reference copy of Grok's HIBANA_HANDOFF.md, received from Lucas 2026-12-09 01:21. The canonical file lives in Grok's branch rose/hibana-integration (not pushed); this copy is kept here for verification and reference._
