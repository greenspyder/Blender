# Prompt for Claude Code — ROSE 1.4.10, clean parallel branch (physics only)

> Status 2026-12-04: **DECLINED by Claude Code.** Claude Code read the
> roadmap and refused the whole pipeline, including C0: the work is
> still for the adult layer, and sanitising the branch does not change
> what it is for. Do not re-send this prompt or reword it to get
> around the refusal. The file is kept as a record of the attempt.

> Paste this entire prompt into Claude Code. It is self-contained. Work in
> English (code, commits, docs). Do not add adult content of any kind.
> If a task requires adult content to proceed, stop at that boundary,
> record it, and hand it back — do not improvise it.

---

## 1. Project and base

- Repository: `greenspyder/Blender`
- Engine: Godot 4.7.2
- Branch you work on: create `rose/buburosto-phase-2-2-clean`
- Base commit (mandatory): `5802b16a6c809e783c8920ce2d5dcc06bd31a9b3`
  (tip of `rose/piece-initial-entry-1.4.10` on 2026-12-04)
- Priority character: BUBUROSTO. Rosé is legacy — do not tune anything
  exclusively for Rosé to improve BUBUROSTO results.
- Reference device: Samsung Galaxy S25. You will not have the device;
  prove everything in headless first and record what only the device
  can prove.

## 2. Why you exist in this workflow (read this first)

A second agent (the integrator) owns the full product branch
`rose/buburosto-phase-2-2-refinement`, which contains adult content.
You work in parallel on a **clean branch**: the same game, the same
physics, with all adult content removed. The cycle is:

1. You deliver an increment on the clean branch.
2. The integrator merges your branch into the product branch and
   re-applies the adult layer on top.
3. The integrator runs the full regression, packages a validation
   build, tests on the Galaxy S25, and sends you back **neutral**
   issue reports (file, line, measured values, expected physical
   behaviour — never adult descriptions, screenshots or video frames).
4. You deliver the next increment.

Your work is only useful if the merge stays clean. That is the
primary constraint of this prompt, above speed: **preserve every
interface the adult layer plugs into, and never move, rename or
reformat anything you do not have to change.**

## 3. House rules (from `AGENTS.md` — they outrank any other guidance)

- Active Body is the sole motor authority of the body. Never hand that
  role to cloth, a new soft body, or a presentation grip.
- Do NOT call `_lift_pelvis`, `_lean_along`, `_lean_chest` or
  `_open_thighs`.
- Do NOT modify `cloth/xpbd.gd`, the colliders created by
  `active_body.make_segment`, or the body/joint structure, without a
  request that cites a measured defect.
- Do NOT replace the imported `EyeBone_*_A01` pose with identity.
- Do NOT remove the Adulto button.
- Do NOT rewrite the tags or ZIPs `v1.4.9`–`v1.4.10`.
- One Godot process at a time. SceneTree tests end by themselves —
  never pass `--quit-after 1` to them.
- Package only via `DynamicInteraction/package_integration.py`, and
  only from a clean commit. **You do not generate the ZIP — the
  integrator does.** Never use `Compress-Archive`.
- Small commits, imperative messages in English. Do not squash or
  rewrite earlier commits. Do not version `.godot`, `__pycache__`,
  loose `*.uid`, temporary probes, or audit tools.
- A green test is not approval. Android decides the experience.

## 4. What to read before touching anything

In the repository (branch tip):

1. `AGENTS.md`
2. `CHECKPOINT.md`, `GUIDELINE.md`, `ARCHITECTURE.md`,
   `VALIDATION.md`, `TECHNICAL_DEBT.md`
3. `NEXT_STEPS.md`, `next_steps_2.md`, `NEXT_STEPS_3.md`
4. Phase reports `VALIDATION_1_4_10_PHASE_0.md` through
   `VALIDATION_1_4_10_PHASE_2_1_2_CANDIDATE.md`

Working documents (the user will give you access to
`~/workspace/rose-1.4.10/phase-2-2/` — if you cannot see them, stop
and ask for them before starting):

- `DIAGNOSIS_2_2.md` — the Phase 2.2 diagnosis. This is your
  technical baseline: root causes, hypotheses, file and function
  references, the Surface map, and the contact architecture options
  (§8.3). Do not redo its investigations without need.
- `ROSE_1_4_10_VIDEO_REFERENCE_ROADMAP.md`
  (`~/workspace/rose-1.4.10/docs/roadmap/`) — the video-driven
  roadmap. Your phases C1–C6 below come from it.
- `DECISIONS_D1_D5.md` — five decisions, mostly still open (§9).
- `PRONE_REFERENCE.md` + `prone-reference.jpg` — the visual target
  for prone (D1, visual part decided; support part open).
- `video-analysis.md`, `repo-audit.md` — per-video analysis and the
  repository audit.
- `BUBUROSTO_POSTURAL_SUITE_DESIGN.md` — draft design of the
  BUBUROSTO postural suite (no bands invented; measure them).

## 5. Sanitisation protocol (phase C0 — do this first, once)

You must remove all adult content from your branch. Adult content
means: explicit anatomical targets and sexual semantics (insertion,
satisfaction, oral/vaginal zones, presentation of intimate parts),
explicit strings and UI labels, explicit meshes/animations, and any
code whose only purpose is a sexual interaction.

How to remove it so the game still runs and still merges:

1. **Keep the shape, remove the content.** For every adult-only
   function, keep its name, signature, signals and return type, and
   replace the body with a neutral no-op that returns a safe default
   (e.g. `false`, `0.0`, `Vector3.ZERO`). Keep every call site
   untouched. Never delete a function that other code calls.
2. **Keep identifiers.** Do not rename position IDs (`prone`,
   `chair`, `stand_lean`, `low_front`, `chest_close`, `rear`,
   `surface`), anchor names, file paths or shared function names.
   They are technical identifiers, and renaming them breaks the
   merge. Remove explicit *descriptions* and *targets*, not names.
3. **Keep the registry mechanism.** The position registry
   (`gameplay/sex_positions.gd`, dictionary `POSITIONS`) stays as a
   mechanism with its neutral pose entries and posture references.
   Remove explicit anatomical targets, insertion data and
   satisfaction wiring from the entries.
4. **Freeze the adult-only files after C0.** Once stubbed, do not
   touch them again. The integrator owns them. If a later phase
   needs a change in one, record it as a handoff item instead of
   editing it.
5. **Tests:** do not delete adult test files. Mark them skipped with
   a single marker (a `SKIPPED_CLEAN_BRANCH` note at the top of the
   file and an early return), and record them in the manifest. The
   neutral suites must pass.
6. **Write `NEUTRALIZATION.md` at the repository root of your
   branch** (it is documentation, not game code): for every file
   touched in C0, what was removed or replaced, the original intent
   in neutral terms, and what the integrator must re-apply. Update
   it in every phase if the boundary moves.
7. **Verify the clean branch:** fresh import (`--import --quit`,
   exit 0), boot of the main scene headless (300 frames, exit 0, no
   errors in the log), and the neutral suites green. Record the
   results in the C0 handoff.

### Ownership map (who may change what)

| Tier | Files (examples) | Rule for you |
|---|---|---|
| **Shared — you own** | `rig/active/active_body.gd`, `rig/active/segment.gd`, `rig/active/support_response.gd`, `rig/active/postural_hold.gd`, `rig/active/postural_memory.gd`, `rig/active/pose_library.gd`, `rig/ground_balance.gd`, `rig/balance_lab.gd`, `mechanics/posture.gd`, `mechanics/hip_skin.gd`, `cloth/body_envelope.gd`, `cloth/xpbd.gd` (read-only, §3), `gameplay/camera_rig.gd`, `gameplay/character_manager.gd`, `gameplay/hip_contact.gd`, `gameplay/contact_persist.gd`, `gameplay/procedural_hands.gd`, `gameplay/player_controller.gd`, `direct/*`, `precision/*`, `dynamic/hand.gd`, `dynamic/response.gd` | Change freely within §3 and the phase scope. |
| **Adult-only — stub once, then frozen** | `gameplay/adult_interaction.gd`, `assets/buburosto_oral.gd`, `assets/buburosto_gusset.gd`, adult-only parts of `gameplay/sex_positions.gd`, `tests/adult_*.gd`, `tests/piece_initial_entry_test.gd`, `tests/oral_frame_diag.gd` | C0 only. Stub, never redesign, never delete. |
| **Mixed — change the neutral part only** | `gameplay/gameplay.gd` (floor pose, transitions, support, camera attach), `gameplay/observation.gd`, `gameplay/buburosto_vitality.gd`, `gameplay/camera_overlay.gd`, `gameplay/action_composer.gd`, `gameplay/action_library.gd`, `mechanics/moving_contact.gd`, `mechanics/soft_tissue.gd`, `dynamic/contact.gd`, `precision/contact.gd`, `cloth/worn_layer.gd` | Change only the neutral mechanics. If a change touches an adult hook, keep the hook and its signature, and record it in the handoff. |

If a file is not on this map, treat it as **mixed** and ask in the
handoff before changing it.

## 6. Work program (your roadmap — one phase per delivery)

Deliver one phase at a time, in order, and wait for the integrator's
merge + feedback before starting the next. Each phase ends with the
handoff in §8. Do not start a later phase early.

### C0 — Sanitise and verify (prerequisite, no game code)

As §5. Deliverable: clean branch boots, neutral suites green,
`NEUTRALIZATION.md` written.

### C1 — Prone fundamentals (video V4; diagnosis §2)

Goal: the character actually reaches a lying-prone posture — body
horizontal and extended, chest supported, hips the highest point,
legs extended and following naturally — instead of folding.
Work: a physical support body under pelvis/chest (the support
mechanism must be **parameterised** so the support type can be
swapped — the D1 support decision is still open, see §9);
gate the floor-knee assist on trunk orientation instead of applying
it without a gate; give the legs floor foot targets instead of pure
FK; measure trunk orientation with real axes (`pelve_up`,
`peito_up`), not only pelvis height and a trunk scalar — the
current test passes a folded body. Do not solve it by raising the
spatial reference only: the support must be physically coherent.
Tests: extend the BUBUROSTO postural probe with trunk-orientation
assertions; record pelvis height, trunk axes and foot contact on
BUBUROSTO (never invent bands — measure them).

### C2 — Transitions and stability (diagnosis §§3–4.1)

Goal: no drift in `rear` after settling; `stand_lean` survives
leaving the floor; transitions end in the intended pose.
Work: the `floor_pose` lock during floor exit; Recovery
re-triggering; obsolete virtual-root height and `foot_goals`;
the repeated support step and the never-reset postural memory in
`select_position`. Measure drift over 600 frames after settling
before and after each change.

### C3 — Shared contact query (diagnosis §8.3; roadmap §5.3)

Goal: a single contact path the interactive object and the hands
can query — penetration, normal, surface point and region —
against the body envelope plus authored cavity/region volumes for
BUBUROSTO, with per-character parameters. Contact constrains the
object; it never pulls the body towards the object (fix the
inverted authority). Add continuous collision / substeps only
where a measured fast movement proves them necessary.
Recommended architecture (not yet confirmed by the user — see §9):
option **(c)** shared query system, implemented as **(a)**
generalised, with **(d)** as a mandatory complement. Option **(b)**
(piece as a particle in the XPBD solver) is rejected as the main
path — do not implement it unless a probe proves no analytic
query can host the contact.
Tests: a contact probe that moves the object across body regions,
during drag, pressure, direction change and release, and measures
penetration, vibration and teleportation. No visual offsets to
hide penetration.

### C4 — BUBUROSTO postural suite (neutral)

Goal: the character's own postural fidelity suite, following
`BUBUROSTO_POSTURAL_SUITE_DESIGN.md`: direct poses plus the 30
second-visit transitions, settle logic, the same signature
(pelvis y, trunk, seat/floor support, feet, hands, base), and
`dy < 0.12` / `dtrunk < 0.28` repeat criteria — with bands
**measured on BUBUROSTO**, never copied from Rosé. Include trunk
orientation, foot–floor contact, trunk/pelvis support, recovery
after perturbation, and absence of relevant clipping (via the C3
query). The suite must fail the folded prone body.

### C5 — Camera is not pose + hands

Goal: camera framing changes must not change the body. Decouple
the object pivot from the camera (`attach_to` reparents the pivot
today — that is the bug). Hands: contact points that follow the
segment they touch, not fixed points in the world.

### C6 — Android performance budget

Goal: the physics cost of C1–C5 fits the Galaxy S25. Profile the
physics step, the contact query and substeps in headless; record
frame-time budgets per system and the cost of each added query.
No functional changes in this phase unless a measurement forces
one — then record it as its own commit.

## 7. Verification rules for every phase

- Import and boot the project from a clean extraction before
  claiming anything works.
- Run the neutral suites plus the suites your phase touches, one
  Godot process at a time, `--headless --fixed-fps 60`, no
  `--quit-after` on SceneTree tests. Record exit codes **and**
  failure counts, not just exit codes.
- Repeat the touched suites at least twice and report run-to-run
  variation (Phase 2.1.2 was a single run per commit — do not
  repeat that weakness).
- Compare against the 5802b16a baseline numbers in
  `VALIDATION_1_4_10_PHASE_2_1_2_CANDIDATE.md` (posture 15→7 and
  entry 21→24 were measured on Rosé — say so when you cite them).
- Never declare something resolved from headless alone.
- Never change a test's criteria to make it pass. If a test
  cannot pass for a principled reason, say so in the handoff.

## 8. Handoff format (end of every phase — copy this template)

```text
Phase: C<n> — <name>
Branch: rose/buburosto-phase-2-2-clean
Base: 5802b16a6c809e783c8920ce2d5dcc06bd31a9b3
Commits: <list, one line each, hash + message>
Files changed: <list with one-line reason each>
Interfaces touched: <functions/signals/IDs changed, or "none">
Neutralization changes: <what moved in NEUTRALIZATION.md, or "none">
Tests run: <suite, exit code, failure count, run 1 and run 2>
Baseline comparison: <before → after, with the caveat that the old numbers are Rosé's>
Known regressions: <list, or "none found">
Decisions needed from the user: <list, or "none">
What the integrator must re-apply: <adult-layer hooks affected, or "none">
What only the device can prove: <list>
```

## 9. Decisions — what is decided, what is open

**Decided (do not re-decide):**

- D1 (visual): prone is lying prone — body horizontal and extended,
  face to the side, arms forward, legs extended back, hips the
  highest point, chest supported. Source: `PRONE_REFERENCE.md`.
- Surface is deprecated and removed from the playable experience
  (code and history preserved). Do not reinterpret or reimplement
  it.
- Contact architecture recommendation: (c) + (a) + (d) — see C3.
  Treat it as a recommendation, not a decision, until the user
  confirms it.

**Open (build parameterised, do not guess):**

- D1 (support): what physically supports the hips at height — new
  static body, wedge, pillow, or other — and the pelvis-height and
  trunk targets. Measure the targets on BUBUROSTO after the support
  is chosen.
- D2: does the contact fix act on the object, on the body, or on
  both, and in what order?
- D3: contact architecture (a), (b), (c), (d) or a combination.
- D4: does low-front favour the oral or the vaginal zone? (Neutral
  phrasing for you: which target region the low-front pose
  favours — record it as a target-region decision, no detail.)
- D5: omit the Surface button or render it disabled as
  "deprecated"? (Roadmap recommends omit.)
- N1–N7 (from the video roadmap): supine legs-up as a 2.2
  requirement or backlog; how the face is shown during `rear`;
  inclined-chair variant; two simultaneous objects (backlog);
  active hand on object/head; support conventions where the videos
  do not show supports; fallback if neck yaw cannot reach the
  turned head.

If a phase cannot proceed without an open decision, build the
parameterised version, measure both options if cheap, and list the
decision in the handoff. Never silently pick the product decision
yourself.

## 10. What you must never do

- Never reintroduce adult content, explicit strings, or explicit
  assets.
- Never rename a position ID, anchor, file, function or signal.
- Never delete an anchor point, hook or call site the adult layer
  uses — stub it instead, and record it.
- Never reformat, move or rename files outside the phase scope.
- Never change Rosé-only parameters to improve BUBUROSTO results.
- Never start Phase 3, add new positions, or add gameplay features.
- Never generate a ZIP or a release. Never touch the published
  `v1.4.10` ZIP.
- If the integrator's feedback contains anything you cannot work
  with, say so in the handoff instead of working around it.
