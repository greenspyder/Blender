# Skills — Godot 4.7 (ROSE)

Five skills for working on this Godot 4.7.2 project. Read the one that fits the task before you start, and follow it.

| Skill | When to use it |
|---|---|
| `godot-physics/` | Rigid-body and joint work: collisions, forces, supports, posture |
| `godot-debugging/` | A test or a device run fails: headless logs, profiler data, measured reproduction |
| `godot-gdscript-patterns/` | Writing or reviewing GDScript: typed signals, composition, explicit resource loading |
| `godot-code-review/` | Before a change is approved: physics callback misuse, hardcoded paths, signal leaks, memory issues |
| `godot-headless-workflow/` | The edit → validate → test → package loop, run headlessly without the editor |

Notes:
- A path like `~/workspace/rose-1.4.10/AGENTS.md` inside a skill means the repo's `AGENTS.md` (repo root). Read it and the docs it orders first.
- A reference to `/opt/muse/skills/...` is a Muse-only path and does not exist here; ignore it or adapt it to a web search.
- ROSE rules win over the generic guides in these skills. ROSE tests are SceneTree tests, not gdUnit4. Packaging is only via `DynamicInteraction/package_integration.py`.
