# Godot Code Review for ROSE

Source: https://github.com/vl4dt/godot-skills at commit 1ae280d35f2cc3931d4d8eb63f4bac82d6acf4a0, license MIT, Godot 4.0 to 4.7 with Godot 4.7.2 as the ROSE target. The full upstream text is preserved in `references/upstream-SKILL.md`.

## ROSE rules first

- Read the ROSE house rules in `~/workspace/rose-1.4.10/AGENTS.md` and the docs it orders before you apply any pattern from this skill.

- Read `CHECKPOINT.md`, `GUIDELINE.md`, `ARCHITECTURE.md`, `VALIDATION.md` and `TECHNICAL_DEBT.md` in that order and only what the task needs.

- Treat ROSE rules as higher than this skill when they conflict and treat the code as higher than ROSE docs when they diverge.

- Keep BUBUROSTO as the priority character and treat Rose as legacy.

- Do not reuse Rose anatomical parameters for BUBUROSTO and verify the individual anchors of the character before you use them.

- Keep Active Body as the sole motor authority for the body.

- Do not alter `cloth/xpbd.gd`, the colliders of `active_body.make_segment` or the body and joint structure without a request that cites a measured defect.

- Do not call `_lift_pelvis`, `_lean_along`, `_lean_chest` or `_open_thighs`.

- Do not start Phase 3 and do not implement a correction without a new request that names it.

- Preserve the three NEXT_STEPS files and every architectural decision already documented.

- Treat Android on the Samsung Galaxy S25 as the decider and treat headless Godot 4.7.2 as the development tool.

- Run one Godot process at a time for tests and let SceneTree test scripts end by themselves.

- Do not declare Android validation without the device.

## When to use

- Use this skill when you review a ROSE change, a test failure that points at code structure or a proposed edit to `gameplay`, `rig/active` or `mechanics`.

- Use it as a checklist and report each finding with file, function and measured evidence.

## Review in order

- Check that physics movement lives in `_physics_process` and that non physics updates live in `_process`.

- Check that node paths use `@onready` and that hardcoded `get_node` strings are flagged.

- Check that every signal connection has a matching lifetime and that lambda connections are disconnected in `_exit_tree`.

- Check that every `queue_free` has matching cleanup and that large resources are unloaded when they are no longer needed.

- Search with `grep` for `_process`, `get_node(`, `.connect(` and `queue_free` in the changed files and report the hits you found.

- Read the full upstream guide in `references/upstream-SKILL.md` before you cite a pattern that is not in this file.

## Divergences from the upstream guide

- Follow the indentation of the existing ROSE file and do not reformat it to the upstream 4 space rule.

- ROSE is GDScript only and the upstream C# style section does not apply.

- Apply the upstream Godot 4.7 checklist items only when the task touches HDR, AreaLight3D, VirtualJoystick or `tween_await`.

- The upstream MCP bridge tools are not installed and you must not use them.

- The upstream references to `references/gdscript-styleguide.md`, `references/performance-checklist.md` and `references/memory-patterns.md` do not exist in the package at the pinned commit, so do not cite them as files you read.

## Available connectors

- Use `muse.connector_search` to find other connectors and `muse.skill_search` to find related skills.

- If nothing here fits, look on the web for a maintained API or MCP server and set it up with [Custom Connectors and MCPs](/opt/muse/skills/custom-connector-setup/SKILL.md), or build a custom connector.
