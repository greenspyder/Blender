# Godot Headless Workflow for ROSE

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

- Use this skill when you edit, validate, test or package ROSE code headlessly.

- Use it for import, parse checks, SceneTree tests and smoke runs in `DynamicInteraction/game`.

## Run the ROSE headless loop

- Confirm the Godot version once per session with `godot --version` and expect Godot 4.7.2.

- Run a full import after asset or scene changes with `godot --headless --path . --import` and never touch `.godot/`.

- Parse check each changed script with `godot --headless --check-only --script res://path/file.gd`.

- Run the ROSE SceneTree tests from `DynamicInteraction/game/tests/` and let each script end by itself.

- Do not pass `--quit-after` to a ROSE SceneTree test script.

- Run one Godot process at a time in the same project.

- Read the full upstream guide in `references/upstream-SKILL.md` and the testing and exporting references before you cite a step that is not in this file.

## Divergences from the upstream guide

- ROSE does not use gdUnit4 and you must not add the gdUnit4 addon or standardize ROSE tests on it.

- ROSE tests are SceneTree scripts and not GdUnitTestSuite suites.

- Do not use the upstream `verify.sh` as written and do not use `--quit-after 300` for ROSE SceneTree tests.

- Do not package ROSE with a generic `godot --export-release` command and use `DynamicInteraction/package_integration.py` from a clean commit instead.

- RevenueCat is excluded entirely and you must not install or configure it for ROSE.

- The upstream MCP bridge tools are not installed and you must not use them.

## Available connectors

- Use `muse.connector_search` to find other connectors and `muse.skill_search` to find related skills.

- If nothing here fits, look on the web for a maintained API or MCP server and set it up with [Custom Connectors and MCPs](/opt/muse/skills/custom-connector-setup/SKILL.md), or build a custom connector.
