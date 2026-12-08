# GDScript Patterns for ROSE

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

- Use this skill when you write or review GDScript in `DynamicInteraction/game`, especially `gameplay`, `rig/active` and `mechanics`.

- Use it for node composition, typed signals, scene instantiation and resource management questions.

## Apply the GDScript patterns

- Prefer composition of small focused nodes over deep inheritance chains.

- Use `preload` for resources that are always needed and `load` with a null check for conditional resources.

- Declare typed signals with named parameters and connect them in `_ready` with a method reference.

- Use `@onready` for node paths in the scene tree and avoid hardcoded `get_node` strings.

- Use `tween_await` for sequential animation work only when the task touches animation and the API is verified in Godot 4.7.2.

- Do not invent a new autoload, singleton or event bus unless `ARCHITECTURE.md` already lists it.

- Read the full upstream guide in `references/upstream-SKILL.md` before you cite a pattern that is not in this file.

## Divergences from the upstream guide

- ROSE is GDScript only and the upstream C# sections do not apply.

- The upstream MCP bridge tools are not installed and you must not use them.

- The upstream references to `references/gdscript-style.md`, `references/signals.md` and `references/resource-management.md` do not exist in the package at the pinned commit, so do not cite them as files you read.

## Available connectors

- Use `muse.connector_search` to find other connectors and `muse.skill_search` to find related skills.

- If nothing here fits, look on the web for a maintained API or MCP server and set it up with [Custom Connectors and MCPs](/opt/muse/skills/custom-connector-setup/SKILL.md), or build a custom connector.
