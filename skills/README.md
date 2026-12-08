# Skills — Godot 4.7 and Blender 5.x (ROSE)

Skills for working on this Godot 4.7.2 project and its Blender source files. Read the one that fits the task before you start, and follow it.

## Godot

| Skill | When to use it |
|---|---|
| `godot-physics/` | Rigid-body and joint work: collisions, forces, supports, posture |
| `godot-debugging/` | A test or a device run fails: headless logs, profiler data, measured reproduction |
| `godot-gdscript-patterns/` | Writing or reviewing GDScript: typed signals, composition, explicit resource loading |
| `godot-code-review/` | Before a change is approved: physics callback misuse, hardcoded paths, signal leaks, memory issues |
| `godot-headless-workflow/` | The edit → validate → test → package loop, run headlessly without the editor |

## Blender

Source: `ra100/blender-claude-plugin` (MIT). These skills target Blender 5.x; this project inspects files with Blender 4.0.2, so the core `bpy` API applies but 5.x-only features may not exist here. They are MCP-first (official Blender Lab MCP server, Blender 5.1+); without a live MCP connection, fall back to generating runnable `bpy` scripts — that fallback is how this project works (headless `blender -b -P script.py`).

| Skill | When to use it |
|---|---|
| `blender-animation-rigging/` | Keyframes, FCurves, drivers, constraints, IK/FK, NLA — the character rig and its animations |
| `blender-python-scripting/` | Writing `bpy` scripts: operators, panels, add-ons, inspecting `.blend` files headlessly |
| `blender-modeling-modifiers/` | Modifiers, bmesh API — what changes the mesh before GLB export |
| `blender-shader-nodes/` | Materials and node trees: PBR, procedural textures, the eye/skin materials |
| `blender-scene-rendering/` | Renders and import/export — including exporting a character as glTF with animations |
| `blender-physics-simulation/` | Rigid body, cloth, fluid, soft body, particles, baking |
| `blender-geometry-nodes/` | Procedural modeling with geometry nodes |
| `blender-compositing-nodes/` | Compositor nodes: denoise, color grading, keying |

Notes:
- A path like `~/workspace/rose-1.4.10/AGENTS.md` inside a skill means the repo's `AGENTS.md` (repo root). Read it and the docs it orders first.
- A reference to `/opt/muse/skills/...` is a Muse-only path and does not exist here; ignore it or adapt it to a web search.
- ROSE rules win over the generic guides in these skills. ROSE tests are SceneTree tests, not gdUnit4. Packaging is only via `DynamicInteraction/package_integration.py`.
