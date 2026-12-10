# Roadmap — Claude Code, clean parallel branch (physics only)

Status: **planning document, 2026-12-04 — pipeline DECLINED by Claude Code
on 2026-12-04.** Nothing implemented. Claude Code refused the whole
pipeline, including C0: the work is still for the adult layer, and a
sanitised branch does not change what it is for. Kept as a record; do
not re-send the prompt or reword it to get around the refusal.
Companion to `CLAUDE_CODE_PROMPT.md` (the prompt to paste into
Claude Code). The prompt is the instruction; this document is the
plan, the workflow and the reasoning behind it.

| | |
|---|---|
| Repository | `greenspyder/Blender` |
| Engine | Godot 4.7.2 |
| Base commit (both branches) | `5802b16a6c809e783c8920ce2d5dcc06bd31a9b3` |
| Clean branch (Claude Code) | `rose/buburosto-phase-2-2-clean` |
| Product branch (integrator, adult) | `rose/buburosto-phase-2-2-refinement` |
| Priority character | BUBUROSTO (Rosé is legacy) |
| Reference device | Samsung Galaxy S25 |
| Diagnosis | `phase-2-2/DIAGNOSIS_2_2.md` |
| Video roadmap | `docs/roadmap/ROSE_1_4_10_VIDEO_REFERENCE_ROADMAP.md` |
| Decisions | `phase-2-2/DECISIONS_D1_D5.md` |

## 1. Why two branches

Claude Code does not work with adult content. The product cannot
advance without physics work, and the physics work cannot wait for
the adult layer to be rewritten. So the work splits:

- **Clean branch:** the same game and the same physics, adult
  content removed once (phase C0) and then frozen. This is where
  Claude Code works.
- **Product branch:** the full game. This is where the integrator
  (Muse) merges each clean delivery and re-applies the adult layer.

The split only pays off if the merge stays cheap. Everything in
this plan serves that one goal: the clean branch must keep every
interface the adult layer plugs into, and must never move, rename
or reformat anything outside the phase scope. A delivery that
renames a position ID or deletes a hook costs more in
reintegration than it gains in physics.

## 2. The integration cycle (one loop per delivery)

```
Claude (clean branch)                Integrator (product branch)
─────────────────────                ─────────────────────────────
C<n> delivered + handoff
  (commits, files, tests,
   interfaces, regressions)
        ── merge ──►  merge clean → product branch
                       (merge commit, never rebase clean history)
                       resolve conflicts: Tier A files take the
                       adult version; Tier S/M take the merged
                       version and re-apply adult hooks
                   ──► re-apply adult layer
                       (adult-layer patch set, §4)
                   ──► run full regression
                       (11 suites + BUBUROSTO postural suite)
                   ──► package ZIP via package_integration.py
                       (SHA-256, no release attach)
                   ──► validate on Galaxy S25
                       (roteiro S25_RESULTADO_2_1_2.md)
        ◄── feedback ── neutral issue reports only:
                       file, line, measured values, expected
                       physical behaviour. No adult descriptions,
                       no adult screenshots, no video frames.
Next phase C<n+1>
```

Rules of the loop:

- One phase per loop. Claude waits for the merge + feedback before
  starting the next phase.
- The clean branch is never rebased after C0. The product branch
  absorbs it by merge, so history stays traceable.
- If a merge conflict appears in a Tier A (adult-only) file, the
  adult version wins automatically — Claude must not have changed
  it after C0, so a conflict there means the protocol was broken
  and must be reported, not silently resolved.
- If the integrator finds a regression the clean branch did not
  report, the feedback names the suite, the commit range and the
  measured values, and Claude's next phase starts by reproducing
  it in headless.
- The adult layer is never sent to Claude Code — not as code, not
  as screenshots, not as video frames. Feedback is physical and
  neutral by construction.

## 3. Sanitisation (C0) — what "remove adult content" means here

Adult content, for this plan, is: explicit anatomical targets and
sexual semantics (insertion, satisfaction, oral/vaginal zones,
presentation of intimate parts), explicit strings and UI labels,
explicit meshes/animations, and code whose only purpose is a sexual
interaction.

It is **not**: position IDs (`prone`, `chair`, `stand_lean`,
`low_front`, `chest_close`, `rear`, `surface`), anchor names,
posture references, or the position registry mechanism. Those are
technical identifiers the physics work needs, and renaming them
breaks the merge. The removal is: keep the shape, remove the
content — stub adult-only functions with neutral no-ops that keep
name, signature, signals and return type; keep call sites
untouched; mark adult tests skipped, do not delete them; write
`NEUTRALIZATION.md` at the branch root recording every removal,
its neutral intent, and what the integrator must re-apply.

C0 exit criteria: clean branch imports (`--import --quit`, exit
0), boots the main scene headless for 300 frames (exit 0, no
errors), neutral suites green, `NEUTRALIZATION.md` written.

## 4. The adult layer (integrator-owned, never sent to Claude)

The adult layer is the set of implementations that live only on
the product branch:

- `gameplay/adult_interaction.gd` and the adult branches of
  `gameplay/gameplay.gd` (interaction state, grips, presentation).
- `gameplay/sex_positions.gd` — explicit targets, insertion data,
  satisfaction wiring inside the position entries.
- `assets/buburosto_oral.gd`, `assets/buburosto_gusset.gd`.
- Adult tests: `tests/adult_*.gd`, `tests/piece_initial_entry_test.gd`,
  `tests/oral_frame_diag.gd`, and the adult assertions inside the
  shared suites.
- Explicit strings, labels and assets.

The integrator keeps it as a patch set plus a checklist in the
workspace (outside the repository), re-applied after every merge.
The patch set must stay small and anchored: every patch anchors on
a hook, signal or function signature that the clean branch is
forbidden to move (§5 of the prompt). If a clean delivery moves an
anchor, that is a protocol failure, reported in the handoff, and
the integrator repairs the anchor mapping before the next phase.

## 5. Phases for Claude Code (C0–C6)

Each phase: one delivery, one loop of §2. Do not start the next
phase early.

### C0 — Sanitise and verify

Objective: a clean branch that builds, boots and passes the
neutral suites, with the boundary documented.
References: prompt §5, `NEUTRALIZATION.md`.
Systems: whole tree (read-only audit first, then stub).
Dependencies: access to the phase-2-2 working documents.
Tests: import, boot, neutral suites.
Acceptance: §3 exit criteria.
Risk: over-removal that breaks the build or the merge. Mitigation:
stub, never delete; verify after every file.

### C1 — Prone fundamentals (video V4; diagnosis §2)

Objective: the character actually reaches lying prone — body
horizontal and extended, chest supported, hips the highest point,
legs extended and following naturally.
References: V4 (same scene as `prone-reference.jpg`), diagnosis
§2, `PRONE_REFERENCE.md`.
Systems: `rig/active/active_body.gd` (floor-knee assist),
`gameplay/gameplay.gd` (`place_pose_support`, floor pose),
`rig/active/support_response.gd`, leg FK / foot targets,
trunk-orientation measurement.
Dependencies: C0. D1 visual target decided; D1 support type open
— implement the support mechanism parameterised.
Implementation: physical support body under pelvis/chest; gate
the floor-knee assist on trunk orientation; foot targets for the
legs; trunk orientation by real axes (`pelve_up`, `peito_up`).
Do not solve it by raising the spatial reference only.
Tests: BUBUROSTO postural probe with trunk-orientation
assertions; record pelvis height, trunk axes, foot contact.
Acceptance: direct prone and `chest_close→prone` /
`low_front→prone` end horizontal and extended, stable after
settling; the folded body fails the new assertions.
Risk: changing the shared floor-knee assist moves the oral
regression (the motor is shared). Mitigation: gate, don't retune
the gain blindly; measure before and after.

### C2 — Transitions and stability (diagnosis §§3–4.1)

Objective: no drift in `rear` after settling; `stand_lean`
survives leaving the floor; transitions end in the intended pose.
References: diagnosis §§3–4.1, roadmap §5.2.
Systems: `gameplay/gameplay.gd` (`floor_pose` lock),
Recovery state, virtual-root height, `foot_goals`,
`rig/active/postural_memory.gd`, `rig/active/support_response.gd`.
Dependencies: C0 (C1 helps but is not required).
Implementation: unlock `floor_pose` on floor exit; stop
Recovery from hijacking the turn; reset postural memory in
`select_position`; fix the repeated support step.
Tests: drift over 600 frames after settling, before and after;
`prone→stand_lean` recovery; transition end-state assertions.
Acceptance: drift within the measured tolerance (measured, not
invented); transitions end in the target pose and stay there.
Risk: touching the shared transition path regresses other poses.
Mitigation: measure every pose before and after.

### C3 — Shared contact query (diagnosis §8.3; roadmap §5.3)

Objective: one contact path for the interactive object and the
hands — penetration, normal, surface point, region — against the
body envelope plus authored cavity/region volumes for BUBUROSTO,
with per-character parameters. Contact constrains the object; it
never pulls the body towards the object.
References: diagnosis §8.3 (options a–d), roadmap §5.3.
Systems: `cloth/body_envelope.gd`, `mechanics/moving_contact.gd`,
`mechanics/soft_tissue.gd`, `dynamic/contact.gd`,
`precision/contact.gd`, `gameplay/hip_contact.gd`,
`gameplay/contact_persist.gd`.
Dependencies: C0. Recommended (not yet user-confirmed):
(c) shared query, implemented as (a) generalised, with (d)
CCD/substeps as a mandatory complement. (b) is rejected as the
main path.
Implementation: analytic query against the envelope + authored
volumes; per-character data tables; CCD/substeps only where a
measured fast movement proves them necessary.
Tests: contact probe moving the object across body regions during
drag, pressure, direction change and release; measure
penetration, vibration, teleportation.
Acceptance: no perceptible penetration in the probe; no
vibration or teleportation; object follows the body without
crossing it.
Risk: the largest architectural change; wrong choice here is the
most expensive rework. Mitigation: probe first (§8.5 of the
diagnosis), implement the query before any resolution behaviour.

### C4 — BUBUROSTO postural suite (neutral)

Objective: the character's own postural fidelity suite.
References: `BUBUROSTO_POSTURAL_SUITE_DESIGN.md`, diagnosis §9,
roadmap §6.1.
Systems: new `tests/buburosto_postural_fidelity_test.gd`
(neutral name), reusing the existing suite's structure.
Dependencies: C0, C1 (bands depend on the prone support).
Implementation: direct poses + 30 second-visit transitions,
settle logic, signature (pelvis y, trunk, seat/floor support,
feet, hands, base), `dy < 0.12` / `dtrunk < 0.28` repeat
criteria — bands **measured on BUBUROSTO**, never copied from
Rosé. Trunk orientation, foot–floor contact, trunk/pelvis
support, recovery after perturbation, absence of relevant
clipping via the C3 query.
Tests: the suite itself, run twice, with run-to-run variation
reported.
Acceptance: the suite fails the folded prone body and passes the
reference prone posture; all other poses measured, not assumed.
Risk: the suite may show BUBUROSTO never passed Rosé's criteria
— that is a finding, not a failure. Do not tune the bands to
make it pass.

### C5 — Camera is not pose + hands

Objective: camera framing changes must not change the body;
hands follow the segment they touch.
References: video analysis §1.10 (camera ≠ pose in 6 of 9
videos), V7, V9.
Systems: `gameplay/camera_rig.gd` (`attach_to`),
`gameplay/procedural_hands.gd`, `dynamic/hand.gd`,
`precision/hand.gd`.
Dependencies: C0, C3 (hand contact points use the query).
Implementation: decouple the object pivot from the camera;
hand contact points follow their segment.
Tests: camera moves through the full framing range in a fixed
pose; assert pelvis/trunk/feet unchanged; hand drag probe.
Acceptance: zero body movement from camera motion; hands track
their segment without fixed world points.
Risk: low. Mitigation: none special.

### C6 — Android performance budget

Objective: the physics cost of C1–C5 fits the Galaxy S25.
References: roadmap §6.3.
Systems: physics step, contact query, substeps, cloth.
Dependencies: C1–C5.
Implementation: profile in headless; record frame-time budgets
per system and the cost of each added query. No functional
changes unless a measurement forces one — then as its own
commit.
Tests: headless profiling runs; repeatability.
Acceptance: budgets recorded; any over-budget system named with
its measured cost.
Risk: none functional. This phase is measurement only.

## 6. What the integrator does between loops (not Claude's job)

1. Merge the clean delivery into the product branch (merge
   commit, never rebase clean history).
2. Re-apply the adult layer (§4) and resolve conflicts by the
   tier rules (§2).
3. Run the full regression: the 11 suites plus the BUBUROSTO
   postural suite, on the product branch, twice.
4. Package with `package_integration.py` only, record commit,
   size and SHA-256. Never attach to an old release.
5. Validate on the Galaxy S25 with
   `phase-2-1-2/S25_RESULTADO_2_1_2.md` and the Phase 2.2
   roteiro; record captures with character, outfit, camera and
   graphics settings identifiable.
6. Send Claude neutral feedback in the handoff format (§8 of the
   prompt), and update `DECISIONS_D1_D5.md` if the user decides
   anything in the meantime.

## 7. Decision status (2026-12-04 — what Claude may assume)

Decided: D1 visual target (prone horizontal/extended, hips
highest, chest supported); Surface deprecated; contact
recommendation (c)+(a)+(d).
Open: D1 support type and pelvis/trunk targets (measure after
choosing the support); D2 (object/body/both, in what order);
D3 (architecture); D4 (low-front target region); D5 (omit vs
disabled Surface button — roadmap recommends omit); N1–N7
(supine legs-up; face during `rear`; inclined-chair variant;
two simultaneous objects — backlog; active hand; support
conventions; neck-yaw fallback).
Rule: where a decision is open, build parameterised and measure
both options if cheap. Never silently decide product questions.

## 8. Risks of the parallel model (and mitigations)

| Risk | Mitigation |
|---|---|
| Clean branch drifts from the product branch (merge conflicts grow) | One phase per loop; small commits; frozen Tier A after C0; no renames or moves. |
| Sanitisation removes something the physics needs | Stub, never delete; C0 verification (import, boot, neutral suites). |
| Claude guesses an open product decision | Parameterised implementation + handoff listing; D1–D5/N1–N7 tracked in `DECISIONS_D1_D5.md`. |
| Feedback leaks adult content to Claude | Feedback template is physical and neutral by construction; screenshots/video frames never sent. |
| Shared-motor changes regress the adult layer (e.g. floor-knee assist → oral) | Gate, don't retune blindly; full 11-suite regression on the product branch after every merge. |
| The adult layer patch set rots | Re-apply after every merge; repair anchor mapping immediately when a clean delivery moves an anchor. |
| Two sources of truth for posture bands | Bands are measured on BUBUROSTO, in one place (C4 suite); Rosé bands are never copied. |

## 9. Next step

1. The user gives Claude Code the prompt (`CLAUDE_CODE_PROMPT.md`)
   and access to the repository at `5802b16a` plus the phase-2-2
   working documents.
2. Claude Code runs **C0** and returns the C0 handoff.
3. The integrator verifies the clean branch (import, boot, neutral
   suites), merges it into the product branch, re-applies the
   adult layer, and runs the regression.
4. The loop in §2 repeats for C1–C6.
