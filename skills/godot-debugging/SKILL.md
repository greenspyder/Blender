# Godot Debugging for ROSE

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

- Use this skill when a ROSE test fails headlessly, a scene fails to load, a signal fails to connect or an Android run behaves differently from the headless run.

- Use it to reproduce a failure with the smallest run that shows it before you change code.

## Debug in order

- Read the full headless log first and record the file, line and exact error text before you guess a cause.

- Use `print` for general output, `push_warning` for non fatal issues and `push_error` for failures that must be visible.

- Check every `load` result for null before you use the resource.

- Use the editor debugger panel and the profiler only when the headless log does not settle the cause.

- Use Perfetto tracing for Android performance questions on the Galaxy S25 and report frame time, physics time and draw calls with the numbers you measured.

- Read the full upstream guide in `references/upstream-SKILL.md` before you cite a pattern that is not in this file.

## Divergences from the upstream guide

- The upstream `Network.multiplayer` example is stale for Godot 4 and you must verify the multiplayer peer API in the project before you cite it.

- The upstream `printf` example is not a GDScript builtin and you must use `print` with `%` formatting instead.

- The upstream MCP bridge tools are not installed and you must not use them.

- The upstream references to `references/debugging-workflow.md`, `references/profiler-guide.md` and `references/network-debug.md` do not exist in the package at the pinned commit, so do not cite them as files you read.

## Available connectors

- Use `muse.connector_search` to find other connectors and `muse.skill_search` to find related skills.

- If nothing here fits, look on the web for a maintained API or MCP server and set it up with [Custom Connectors and MCPs](/opt/muse/skills/custom-connector-setup/SKILL.md), or build a custom connector.
