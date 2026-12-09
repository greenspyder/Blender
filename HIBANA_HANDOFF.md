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
