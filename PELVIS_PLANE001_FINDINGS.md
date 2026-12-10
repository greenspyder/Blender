# Plane.001 — pelvis drawing, verified headless (2026-12-09, 21:17 UTC)

## Correction that changes the path

Lucas (2026-12-09 18:12 local): in `hibana_base.blend` there is NO
vagina/anus. In `hibana_ride.blend` it is the object **`Plane.001`**,
inside collection **`chars`**. The earlier pelvis investigation looked
in the wrong file and the wrong place (the `skin.001` material bake,
`PELVIS_BAKE_REPORT.md`), so its "blocked" verdict does not apply to
this object. The step-by-step sent to Lucas at 21:06 UTC telling him
to open `hibana_base.blend` and bake the skin is therefore obsolete —
do not follow it.

## Verified in hibana_ride.blend (Blender 4.0.2, headless, this run)

- Object name is `Plane.001` (capital P — a case-sensitive lookup for
  `plane.001` returns nothing).
- Collection `chars` contains exactly: `RIG-Armature.001`, `penis.001`,
  `Plane`, `Plane.001`.
- Type MESH, 82 verts / 48 faces / 122 edges, 1 UV layer (`UVMap`).
- Parent: armature `rig.002`, parent type BONE, parent bone **`hips`**
  — so it follows the hips bone (rig.002 has 924 bones).
- Location (-0.001, -0.0974, 0.4713), scale (1,1,1), rotation (0,0,0).
  World extent x -0.005..0.183, y -0.081..0.099, z 0.416..0.533 —
  a ~18 x 18 x 12 cm patch at pelvis height.
- Materials (faces): `Material.001` skin tone RGB (0.708, 0.468, 0.309)
  — 22 faces; `Material.004` pink RGB (0.825, 0.458, 0.517) — 23 faces;
  `glare.014` — 3 faces. No image textures; all three are plain RGB /
  node materials (glare.014 also has ShaderToRGB + ColorRamp nodes).
- Modifiers: only `Subdivision` (SUBSURF). No Armature modifier, no
  shape keys, no drivers. One vertex group (`1`).
- Visible: hide / hide_viewport / hide_render all False, in scene.

## Scope check — other pose files

`Plane.001` (exact name) does NOT exist in `hibana_ass.blend`,
`hibana_base.blend` or `hibana_blow.blend` (checked headless this run).
So the patch is ride-file-specific: either each pose file carries its
own version, or only ride has one. The ass/blow/etc. equivalents still
need to be found in their own files — do not assume this one object
covers all poses. (`Plane`, 28 verts / 6 faces, parent rig.001 bone
hips, is a different object — not this one.)

## Export test (this run)

Script `export_plane001.py` (same folder) exports only `Plane.001`
from `hibana_ride.blend` to GLB: `/tmp/plane001_ride.glb`, 108 KB.
Re-imported in Blender: `Plane.001` comes back as 2844 verts /
1432 faces (Subsurf applied on export) with the same 3 materials.

Caveats on the export:
- The GLB also contains an extra `BezierCircle.003` mesh (144 verts,
  Material.003) that is not a child of Plane.001 and is not its bevel
  object — strip it before use, or find why the exporter pulls it in.
- The exported mesh has NO bone parent (parent is None on re-import)
  and NO skin weights — it is a plain mesh. In Godot it must be
  attached to the `hips` bone (or to the pelvis node) to follow the
  pose; it will not deform with the rig, it will move as a rigid patch.
  Whether that is enough (the render's opening is the rig opening the
  skin, this patch riding the hips) is a visual judgement on the PC.
- The Subsurf level applied on export inflates 82 -> 2844 verts;
  consider exporting with the modifier at level 1 or unapplied and
  letting Godot / the importer decide.

## What this changes

- No skin bake, no new UV map, no Eevee render is needed to get the
  drawing out: it is a separate mesh object, exportable headless.
- The old PELVIS_BAKE_REPORT conclusions about `skin.001` (no drawing
  in EMIT/DIFFUSE, UV unusable, Eevee blocked) are about the wrong
  object and do not block this path.
- Open question, not yet verified: what Plane.001 looks like visually
  (which faces are the pink genital area vs skin, and whether it reads
  as vagina + anus from behind). That needs a render on Lucas's PC
  (Eevee, ride file, rear view) or a Godot import of the GLB above.

## Corrected PC steps (replaces the 21:06 UTC steps)

1. Open `hibana_ride.blend` (NOT `hibana_base.blend`).
2. In the Outliner, collection `chars` -> select `Plane.001`.
   Solo it (hide the rest) and look at it from behind: it should be
   the small patch at the pelvis, skin + pink.
3. Eevee, rear view, F12: confirm the pink faces read as the two
   openings. Send that render back — it settles what the object is.
4. If it is the drawing: the GLB above (`/tmp/plane001_ride.glb`,
   regenerate with `export_plane001.py`) is the import candidate for
   the Menu V2 stage, parented to the hips bone.
