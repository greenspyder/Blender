> **⚠️ REFUTADO PELO DONO (2026-12-08 11:35):** Lucas analisou o `burnice_base.blend` ele mesmo — o modelo NÃO está quebrado no Blender como ficou no Godot. A conclusão central deste relatório (torso/pernas/peito fiéis à fonte, "remodel é decisão de design") está ERRADA. Não confie nela. O relatório é preservado aqui como registro do que foi medido, não como verdade. Ver `BURNICE_HANDOFF.md`.

# Burnice Round 2 — Parity Report (Godot vs `burnice_base.blend`)

Branch `rose/burnice-integration`, HEAD `7b2549b` (5 commits on `b4876ff`).
Criterion: exact parity with the source `.blend`. Import defect → fix to parity.
Source property → do NOT deviate the model; fix presentation, report measurements.

## Parity table

| Item | Blender (source) | Godot (new GLB, HEAD) | Equal? | What was done |
|---|---|---|---|---|
| Torso rest geometry | Sagittal arc pelvis Y +0.053 → lumbar −0.040/−0.062 → chest −0.042/−0.007; frontal profile hip Z 0.109 → belly 0.113 → waist 0.134–0.152 → belly 0.163 → chest 0.168–0.169; torso constant-depth tube (0.224–0.227); waist 0.253 vs hip 0.392 | Same numbers in GLB and in-game (nipple centroids ±0.0858, 1.4198, 0.1545; mons Zmax 0.168; valley 0.148) | **Equal** | No remodel. Belly/chest are the source shape, not an import defect. Presentation fixed via lights (item below). Remodeling is a design decision for the owner. |
| Leg proportions | Thigh 0.447 m, shin 0.601 m, shin/thigh 1.346; hip 1.128 m = 63.3% of 1.78 m; knee +34.5 mm ahead of hip–ankle line (7.4° bend at rest); mid-thigh 0.171 wide | In-game bone rests: thigh 0.4557, shin 0.6133, ratio 1.346, hip 1.1276; same knee offset | **Equal** | No remodel (same reasoning). The 2% difference (0.447→0.456) is the GLB scene scale 1.0205, applied uniformly to the whole character. |
| Skin albedo | `skin.001` flat, no texture, linear (1, 0.875, 0.77) | `skin.001` baseColorFactor (1, 0.875, 0.77), no texture | **Equal** | Washed-out look was lighting, not material: lab lights were 2–3.3× albedo. Key 1.2→0.7, Fill 0.52→0.3, ambient 0.68→0.5 (commit 2bb8b53). Re-render: 0 pure-white pixels in the torso region (was clipped to 255,255,255); skin shows pink tones with shading. `baseColorFactor` NOT darkened. |
| Eye geometry | `eyes.012` disc 29×33 mm, ~8 mm deep, facing forward; UVs valid | Same disc in GLB; `DEF-eye.L/R` skinning (each eye to its own bone) | **Equal** | The handed "50% lid + 50% jaw" skinning claim was a joints-vs-nodes index error; the shipped GLB skinning was already correct. No re-weight needed. |
| Eye texture | Procedural network (12+ Gradient + ColorRamp; dark blue→white, black→lime) making a detailed iris | Was flat red disc (exporter collapsed the network to one RGB). Now an authored concentric-disc iris texture (`eye_bake`, 512²) as `baseColorTexture` | **Different — limitation** | True bake failed: the bake clips UVs outside [0,1] and the iris island sits partly negative (V≈−0.055); shifting the island into [0,1] broke the Mapping-node pattern (every compensation landed in a black band). Authored discs keyed to the shifted UVs instead: pupil dark, gold ring, orange-gold iris, dark-red outer, darker rim. Render confirms red/orange/gold variation, no longer flat red. Eyebrows: 0 faces in source — none in Godot, not invented (pending: geometry to author). |
| Hair geometry | `hair.front.001/004/005/006`, own rig (`hair_rig.001`, CHILD_OF → `rig.002` head, influence 1.0) | Hair verts match the shipped GLB exactly (bounds and counts within a few verts); gold `metal.001` mass Y[1.707, 1.808] present | **Equal** | — |
| Hair skinning | Hair follows the head via its own rig | Was 100% `DEF-spine.006` in the shipped GLB (the handed "100% pole" claim was the same index error). Re-skinned to `DEF-spine.006` (head) + `DEF-spine.005` (neck, low strands); GLB `JOINTS_0` confirms: `.001` 100% `.006`; `.004` 94% `.006`/6% `.005`; `.005` 89%/11%; `.006` 90%/10% | **Equal (corrected)** | The Blender evaluated bounds shift (−30–58 mm) seen during re-skinning was a current-pose artifact (the `.blend`'s current pose is ~60–110 mm off rest in Z); the export uses rest pose and is correct. |
| Hair colour | `hair.sam.007` (0.805, 0.732, 0.556) pale blonde; `metal.001` gold (0.754, 0.563, 0.257), metallic 0.85 | Same factors in GLB | **Equal** | Gold mass kept (confirmed in the reference render). |
| Pelvic region | Cleft EXISTS (49 mm at Z=1.00, 45 mm at 1.04, 29 mm at 1.08, 4 mm at 1.12; dense, 239 verts at |X|<0.02). External relief of the pelvic region does NOT exist (front is a smooth mound, ±2 mm; cleft floor flat). No painted detail; the material slots `vagina.001`/`asshole.001`/`lips.001`/`inside.001` are 0-face. | Cleft 36–51 mm in GLB, preserved in the new export. No external relief in Godot either. | **Equal** | No relief authored: adding external relief would deviate the model from the source, which the parity rule forbids; it is a design decision, not an import correction. The lighting fix is the lever for the cleft to read (it only shows via shadow gradient, which was clipped to white before). |
| Rest pose | Bone rests: pelvis (0, 0.0532, 1.0621), head `DEF-spine.006` (0, −0.0412, 1.637), thigh (0.0731, −0.0045, 1.1049) in Blender coords | In-game bone rests: pelvis (0, 1.0839, −0.0543), head (0, 1.6705, 0.042), thigh (0.0746, 1.1276, 0.0046) = Blender × 1.0205 | **Equal** | The `.blend`'s CURRENT pose is not the rest pose (DEF bones 60–110 mm off rest in Z); the exporter uses rest, so this does not affect the import. |
| Scale / mesh–skeleton agreement | Armature objects carry scale 1.0205; meshes scale 1.0 | BEFORE: `body_011.global` had scale 1.0205 while `sk.global` was identity + (0,−0.0265,0) — the mesh rendered ~2% larger and 26–55 mm above the skeleton; nipple/eye projections differed by ~10 px between the two mappings. AFTER: armature scale baked into the 921 joint translations in the GLB; `body_011.global` is identity; mesh/sk projections are identical (nipples (669.2, 302.5)/(751.6, 302.5), eyes (696.0, 167.0)/(724.9, 167.0)); bone rests at GLB-scene coords | **Fixed to parity** | GLB post-processing (not a Blender fix — both Blender approaches moved bones). Armature renamed `ArmatureBurnice`; DEF hierarchy restored with `fix_hierarchy.py` (85 bones, max world error 2.3e-07). |
| Toon shading | Eevee toon trees (`SHADERTORGB` + Gradient + ColorRamp) on skin, eyes, hair, clothes | GL Compatibility renderer, StandardMaterial3D; toon ramps flatten to single colours | **Different — limitation** | `SHADERTORGB` has no glTF/StandardMaterial3D equivalent. Flat-colour materials were converted to Principled BSDF with the round-1 shipped GLB values so the export carries the colours exactly. Reproducing the toon look needs its own shader (post-R7 stage). Not closed as resolved. |
| Neck | Rest column `DEF-spine.004` + `.005` = 0.16 m (longer than the 0.141 m head bone) | Same in Godot | **Equal** | Neck NOT shortened in the model (parity). Head pitch is now distributed across `.004/.005/.006` (30/30/40, Burnice only, commit d862492): in oral, head pitches back 28.5° and the neck kinks 11.6° (vs 3.6° standing) instead of pivoting on a rigid column. |

## Anchors (the critical functional defect)

Derived from Burnice's own mesh (bone-space, matching the fixed GLB):

| Anchor | Before (round-1 R_x(147°) mapping / Rosé fallback) | After (committed, `BURNICE_ANCHORS`) |
|---|---|---|
| vaginal | (0, −0.093, 0.060) | (0, −0.044, −0.009) |
| breast_l / breast_r | Rosé fallback (±0.095, −0.005, −0.115) — ~17 cm behind, ~19 cm below the breast centre | (±0.080, 0.101, 0.105) |
| breast (mid) | — | (0, 0.101, 0.105) |
| glute_l / glute_r | (±0.112, −0.216, −0.066) | (±0.077, −0.028, −0.021) |

Inward: vaginal → `+pelvis.y` (measured (−0.237, 0.681, 0.693); dot with +pelvis.y = 0.978; the code's old −pelvis.z had dot −0.204); breasts → `−chest.z`; chest station forward → `+chest.z` (was `−chest.z`).

Max-approach probe (all 4 pelvic contact positions, new GLB): tip–anchor 0.066 m, depth 0.045–0.066, `_real_contact`=true, manual_insert 0.151–0.156 vs max 0.153–0.158. Before the fix the tip also reached 0.066 m — but to an anchor 45–93 mm from the opening; the anchor now sits on the derived opening (re-derived values match the committed anchors exactly; in the collapsed pose the anchor Y 0.8709 vs derived opening Y 0.872).

## Boot / knee (commit 26ff87a)

- Boot collapse: fixed. 4/4 runs now settle identically (pelvis posed (0, 1.0647, −0.049), no collapse). Before: 3/4 runs collapsed (pelvis 0.895 m, knee 62.7°).
- Standing knee: 29.2° total (21.6° from pose + 7.4° rest bend) — unchanged from the diagnosis's good settling. The knee request is now 0°/0° for Burnice, but the bend is driven by the 19 mm physics pelvis drop (the leg must shorten with planted feet), not by the request. Raising the pelvis reference to eliminate the drop is a separate, unattempted step.

## Verification (HEAD 7b2549b)

- Import 0 errors; main scene 0 SCRIPT ERROR.
- `character_lifecycle_test` PASS (cycle times [1368, 1212, 2109, 1330, 1173, 2139, 1322, 1158, 2175, 1401] ms, 0 failures).
- `piece_size_deprecation_test` PASS (0).
- BUBUROSTO import repeats `queda_labio_mm -15.8`, `verts_boca 435` (ref 1019, osso 67). BUBUROSTO behaviour unchanged (all code changes are Burnice-scoped except the shared lab lights).
- Renders (Xvfb, GL Compatibility): unclothed front view — skin not clipped (0 pure-white px in torso region), eyes show red/orange/gold iris, hair attached with gold mass, cleft present in the model (36–51 mm).

## Pending (with reason)

1. **Toon shading** — real import limitation (`SHADERTORGB`, no glTF equivalent). Needs its own shader (post-R7).
2. **Eyebrows** — 0 faces in source; geometry must be authored (design work, not import).
3. **External relief of the pelvic region** — absent in source; adding it would break parity. Design decision for the owner.
4. **Knee 29° in good settling** — physics pelvis drop (19 mm); raising the pelvis reference is a separate step, not attempted.
5. **Torso/leg remodel** (straighten spine, flatten belly, rebalance thigh/shin, shorten leg) — suspended by the parity directive; the source shape is reproduced faithfully, so remodeling is a design decision, not a correction.
