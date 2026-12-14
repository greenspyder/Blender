# Blender 5.0 Geometry Nodes — Reference

Complete node catalog for Blender 5.0: approximately 373 distinct node implementations across 16 top-level categories. This document is the index; the full per-node tables live in the detail files listed at the end. Open the detail file for the category you need instead of reading the whole catalog.

Scope note: this catalog is the 5.0 baseline. Blender 5.1 additions documented in `SKILL.md` (Bone Info outputs, String to Curves Font/Word fields, UV Minimum Stretch, expanded Grid/Clip nodes) may not be fully reflected here — check `SKILL.md` for 5.1-specific behaviour.

## Socket data types

Float, Vector, RGBA, Boolean, Rotation, Matrix, Integer, String, Object, Geometry, Collection, Image, Material, Menu, Bundle, Closure, Font

New in 5.0: **Bundle** (heterogeneous named data container), **Closure** (deferred, callable sub-graph), **Font** (font data-block), **Matrix** (4×4 transform).

## Geometry domains

- **Point**: vertices (mesh), control points (curves), points (point cloud)
- **Edge**: mesh edges only
- **Face**: mesh faces only
- **Face Corner**: mesh face corners (loops)
- **Spline**: individual curves within a curves component
- **Instance**: top-level instances
- **Layer**: Grease Pencil layers

A field stored on one domain cannot be read on another without transfer (e.g. Evaluate on Domain, Capture Attribute) — most "attribute shows 0" bugs are domain mismatches.

## Finding a node

| Looking for | Detail file | Sections |
|---|---|---|
| Constants, Scene/Object Info, Import, Group Input/Output, Viewer, attributes, general geometry ops, materials | `node_reference_core.md` | 1 Input, 2 Output, 3 Attribute, 6 Geometry |
| Curves, Grease Pencil, mesh read/write/ops/primitives/topology/UV | `node_reference_mesh_curve.md` | 4 Curve, 5 Grease Pencil, 7 Mesh |
| Instancing, point clouds, volumes/SDF grids, Simulation Zone | `node_reference_instances_points_volume.md` | 8 Instance, 9 Point, 10 Volume, 11 Simulation |
| Color, textures, math/vector/rotation/matrix/bundle/closure/list/flow-control utilities, layout, 5.0 new-features summary | `node_reference_utilities.md` | 12 Color, 13 Texture, 14 Utility, 15 Layout, New Features |

Search tips: grep "Mesh" / "Curve" / "Instance" / "Grid" / "SDF" / "Distribute" in the relevant detail file. Node type strings for scripting (`GeometryNode…`, `ShaderNode…`, `FunctionNode…`) are in `python_api.md`, not here.

## Blender 5.0 systems worth knowing first

- **Bundle**: Combine / Separate / Get / Store / Join Bundle pass multiple named values through one socket.
- **Closure**: Closure Zone + Evaluate Closure define a reusable sub-graph evaluated later with given inputs.
- **Matrix**: full 4×4 math — combine, separate, multiply, invert, transpose, determinant, SVD, transform point/direction, project point.
- **For Each Element Zone**: runs a sub-graph once per element (point, face, spline, instance).
- **Grid/SDF volume ops**: advect, curl, divergence, gradient, laplacian, clip, dilate/erode, mean/median, prune, voxelize, SDF boolean/fillet/offset.
- **Import nodes**: CSV, OBJ, PLY, STL, Text, VDB read directly in Geometry Nodes.
- **Gizmo nodes** (Tool mode only): Dial, Linear, Transform gizmos for viewport input.
- **Also new**: Gabor Texture, Radial Tiling, Bit Math, Integer Math (separate from float Math), Hash Value, Format/Match/Find-in String, Field Average/Min-Max/Variance, List (Field to List, List Get Item, List Length), Camera Info, Warning, Enable Output.

The full 5.0 new-features list is in `node_reference_utilities.md`.

## Notes and traps

- **Legacy volume conversion**: Mesh to Volume and Volume to Mesh are legacy — prefer the Grid nodes.
- **Circle and Line exist twice**: as Curve primitives (curve geometry) and as Mesh primitives (edge ring / filled disc, straight line). Check the section heading for which one you are wiring.
- **Tool-mode-only nodes**: Dial/Linear/Transform Gizmo, Mouse Position, Tool Selection, Tool Active Element, Tool Set Selection, Set Face Set. They do nothing in a regular modifier context.
- **Simulation Zone** is a single node type whose state persists frame to frame (frame N output feeds frame N+1, with a Delta Time output) — see `SKILL.md` for its gotchas (Group Input defaults, frozen attributes, Set Position after the zone).

## Detail Files

- `references/node_reference_core.md` — Full tables for §1 Input (Constant, Gizmo, Group, Import, Scene), §2 Output, §3 Attribute, and §6 Geometry (Read/Sample/Write/Operations/Material). Socket types and domains are in this document, above. Open with `muse.read` when wiring inputs/outputs, storing or capturing attributes, or looking up general geometry and material nodes.
- `references/node_reference_mesh_curve.md` — Full tables for §4 Curve (Read/Sample/Write/Operations/Primitives/Topology), §5 Grease Pencil, and §7 Mesh (Read/Sample/Write/Operations/Primitives/Topology/UV). Open when working with splines, mesh topology, extrusion, booleans, subdivision, or UVs.
- `references/node_reference_instances_points_volume.md` — Full tables for §8 Instance, §9 Point (distribution, points-to-curves/volume), §10 Volume/Grid/SDF, and §11 Simulation. Open when scattering, distributing points, or working with volume grids and simulation state.
- `references/node_reference_utilities.md` — Full tables for §12 Color, §13 Texture, §14 Utility (Math, Text/String, Vector, Field, Rotation, Matrix, Bundle, Closure, List, Flow Control), §15 Layout, and the Blender 5.0 new-features summary. Open when looking up math/vector/rotation/matrix/string nodes or checking what is new in 5.0.
- `references/python_api.md` — Python API patterns for building node trees with `bpy` (node type strings, socket types, linking, modifiers). Pre-existing companion file; open when scripting a tree instead of looking up a node.
