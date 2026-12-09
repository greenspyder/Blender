# AUDIT_COMPARE.md — generic side-by-side image comparison tool (`imgcompare`)

Date: 2026-12-09. Delivery audited: ZIP
`~/workspace/user/files/imgcompare.zip` (26,213 bytes,
SHA-256 `6573999aaa15d667e7f77449e80c2379a93515596e7358f311e5e16d927389f7`),
extracted to `~/workspace/sandbox-ragdoll-compare/` (6 files + 2 directories:
`tools/imgcompare/imgcompare.py`, `selftest.py`, `README.md`, `HANDOFF.md`,
`examples/manifest.example.json`, `examples/landmarks.example.json`).
Handoff `~/workspace/user/files/HANDOFF.md` (3,846 bytes) matches the
`HANDOFF.md` inside the ZIP.
Environment: Python 3.12.3, Pillow 10.2.0, NumPy 1.26.4 (system packages;
no venv needed). Claude reported Python 3.13, Pillow 13.0.0, NumPy 2.5.3 —
the numbers below reproduce exactly on the older stack, so no version
sensitivity was observed for the arithmetic. Code read in full:
`imgcompare.py` (816 lines), `selftest.py` (337 lines), `README.md`,
`HANDOFF.md`, both example JSONs.

Tolerances were read from `selftest.py` **before** running anything
(angles ±0.5°, positions ±0.5 pp, lengths ±1 %; 62 checks). No limit was
changed.

## Verdict: VERIFIED WITH CAVEATS

Every central claim reproduces exactly: the self-test passes **62/62** in
two independent invocations (exit 0), on different Python/Pillow/NumPy
versions than Claude's; the two internal tool runs are byte-identical
(16 files, run.log excluded); trunk 0° vs 30° gives delta **+30.0°** exactly,
the ±170° wrap-around gives **+20.0°** (not 340°); the ranking top is
`trunk/angle.thigh`, norm **7.5**; the report links **9** images (5 composites
+ 4 diff views) and `report.html` embeds all 9; grid and divider are
visibly two-tone on a white background (measured pixels: grid dark line
`[199,199,199]`, divider `0 | 255 | 0`); FOV is keyed by axis and a
horizontal FOV is never differenced against a vertical one; neutrality holds
(0 occurrences of ROSE / BUBUROSTO / greenspyder / Blender / Hibana /
Burnice in code and docs — only cited sources in the README). The caveats
are: (1) the shipped examples are format-only — the images they reference
do not exist, so running the tool on them as-is skips both pairs (exit 0
non-strict, exit 2 with `--strict`, both as documented); (2) the tool
measures 2D image-space projections, not 3D joint angles, and every
landmark is caller-supplied, so a pose comparison is only as good as the
landmarks fed to it — both declared limits, but they bound what the tool
can prove about a Menu V2 pose; (3) composite-pixel determinism is
same-machine only (same font + Pillow version, both logged), which is the
declared scope, not a defect.

## 1. Claim-by-claim verdicts

| # | claim (handoff / README) | measured (Python 3.12.3, Pillow 10.2.0, NumPy 1.26.4, this audit) | verdict |
|---|---|---|---|
| 1 | Self-test **62/62 PASS** from the clean ZIP | Invocation 1: `SELFTEST: PASS — 62/62 checks passed`, exit 0. Invocation 2 (independent): same, exit 0. | **CONFIRMED** (exact; on older versions than Claude's) |
| 2 | Usage `python3 tools/imgcompare/imgcompare.py MANIFEST.json --landmarks LANDMARKS.json --out SAIDA` | Ran on the self-test manifest (exit 0) and with a `--config` file (exit 0); `--strict` returns 2 when a pair is skipped, 0 otherwise. | **CONFIRMED** |
| 3 | Per pair: composite (A left, B right, id + labels in header, thirds grid, divider), difference view (50 % blend + \|A−B\|, same size only) | `selftest_work/out1/`: 5 composites, 4 `_diff.png`, 4 `_blend.png` (5th pair `nolm` has different dimensions → no diff view, reason logged). Composite width 1600 px as configured. | **CONFIRMED** |
| 4 | Outputs `report.md`, `report.html` (images embedded), `measurements.json`, `run.log` | All four present in every run. `report.md` has 9 image links, all existing; `report.html` has 9 `data:image/png;base64,` embeds. `run.log` records version, Python/Pillow/NumPy versions, font path, config, input SHA-256s, processed/skipped pairs. | **CONFIRMED** |
| 5 | Measurements: framing %, landmark positions, trunk angle, 2- or 3-point angles, camera table with frame size = 2·d·tan(FOV/2) | `measurements.json`: box A 30/50/15 % (width/height/occupancy), box B 40/80/32 % (norm units), circle A 28.125/50/14.0625 %, frame height (60°, 3 m) 3.464102 m, (40°, 4 m) 2.911762 m, (h-FOV 90°, 2 m) width 4.0 m / height 3.0 m. All exact to the 6th decimal. | **CONFIRMED** (exact) |
| 6 | Deltas B − A: signed, absolute, relative, larger side, normalised magnitude | `measurements.json` deltas carry `diff`, `abs`, `rel_pct`, `larger`, `norm`, `wrapped`. Box height delta +30 pp, rel +60 %, norm 3.0; distance 3→4 m norm 2.5. | **CONFIRMED** |
| 7 | Ranking normalisation: 1.0 = 10 pp, 10° or 10 % size change; same rule for all pairs | Code: `NORM_PP = 10.0`, `NORM_DEG = 10.0`, `NORM_REL = 0.10`; `measurements.json` records the same triple. Ranking sorted descending by norm; top `trunk/angle.thigh` 7.5. | **CONFIRMED** |
| 8 | Trunk 0° vs 30° → delta exactly +30°; 170° vs −170° → +20° (not 340°) | `measurements.json`: trunk A 0.0, B 30.0, delta 30.0; wrap A 170.0, B −170.0, delta 20.0. | **CONFIRMED** (exact) |
| 9 | Two runs byte-identical (16 files, except run.log) | Self-test determinism check PASSES (16 files compared); second independent self-test invocation also 62/62 with identical output. | **CONFIRMED** |
| 10 | Review fix: grid/divider invisible on white → two-tone lines | Code: grid drawn as adjacent dark (`(0,0,0,56)`) + light (`(255,255,255,72)`) 1 px lines; divider dark \| white \| dark. Pixel check on `composites/box.png` (white background): grid lines `[199,199,199]` at x=266 and x=532, divider `[0,0,0] / [255,255,255] / [0,0,0]` at x=798/799/800. | **CONFIRMED** (measured pixels) |
| 11 | Review fix: FOV compared across axes → keyed by axis | Code: metric key `camera.fov_{axis}`; self-test check "horizontal FOV (A) is not differenced against vertical FOV (B)" PASSES; `measurements.json` has `camera.fov_horizontal` in A only and `camera.fov_vertical` in B only for the box pair. | **CONFIRMED** |
| 12 | Review fix: report image count 9, not 6 | Self-test check "report links every composite and they exist (5 + 4 diff views)" PASSES with 9 links; `report.html` embeds 9. | **CONFIRMED** |
| 13 | Limits declared: no detection; 2D angles; metric sizes assume subject on the plane at the given distance; diff view only for identical dimensions; composite pixels repeat only with same font + Pillow version | All present in code (`LIMITS` list, rendered in the report's Limits section) and in `README.md`/`HANDOFF.md`. Behaviour matches: `nolm` pair (no landmarks) marks trunk angle and subject box absent; different-size pair gets no diff view with the reason logged. | **CONFIRMED** |
| 14 | Neutrality: zero product / character / game / project names; only cited sources in README | `grep -rniE "rose|buburosto|greenspyder|blender|hibana|burnice"` over `*.py`, `*.md`, `*.json`: **0 matches** (exit 1). Third-party names in README are only the cited sources (scikit-image, imgdiff, Araxis Merge, Diffchecker, Argos, Vitest, Unity manual, Gordon College) with URLs. | **CONFIRMED** |
| 15 | Existing sandbox suites untouched; ZIP clean (no `.git`, no engine-cache dir, no `__pycache__`, no `selftest_work`) | `unzip -l`: 8 entries (6 files + 2 dirs), none of the excluded names. Nothing in `~/workspace/sandbox-ragdoll/` was touched; the tool is standalone and was run only in its own directory and `/tmp` outputs. | **CONFIRMED** |

## 2. Examples run (format-only)

The shipped `examples/manifest.example.json` references
`images/p01_a.png` etc., which do not exist in the ZIP (the examples
document the manifest/landmarks formats). Running the tool on them:

- Non-strict: exit 0, `processed 0 pair(s)`, both pairs skipped with
  `image_a not found: images/p01_a.png` / `images/p02_a.png`, reasons in
  `run.log` and `report.md`.
- `--strict`: exit 2 (as documented), same skips.

This is not a defect — the examples are format examples, not a runnable
demo — but a user who runs the examples as-is gets an empty report. A
runnable demo would need the example images (or the self-test fixtures
reused as examples).

## 3. Caveats

1. **Examples are format-only** (see §2). No example images ship, so the
   first end-to-end run a user does is the self-test fixtures, not the
   examples.
2. **2D projections only, landmarks caller-supplied.** The tool cannot
   prove a 3D joint angle or a pose's correctness by itself: it proves
   framing, 2D trunk lean and 2D landmark angles *in the rendered image*,
   given landmarks someone supplied. For Menu V2 pose verification this is
   the right scope (render vs Godot screenshot, same camera), but the
   landmark quality — and the camera parameters — are the caller's
   responsibility. Both limits are declared in the handoff and the report.
3. **Pixel determinism is same-machine.** Numbers are exact across
   Pillow 10.2.0 → 13.0.0 (this audit vs Claude's run); composite *pixels*
   repeat only with the same font file and Pillow version, both logged in
   `run.log`. No reference composites were delivered, so cross-machine
   pixel equality was not (and cannot be) checked here.
4. **No regression matrix applies.** The tool is a new standalone addition
   (Python, not Godot); it does not touch the sandbox suites, so there is
   nothing to regress. The sandbox was not modified.

## 4. Ready for use? Yes, with the caveats above.

The tool does what it claims, deterministically, with exact arithmetic.
For the intended Menu V2 use — compare a Godot pose screenshot against
the Blender render frame, same camera, landmarks supplied by the caller —
it is ready: manifest + landmarks + camera parameters in, `report.md` /
`report.html` / `measurements.json` out, with the ranking pointing at the
largest gaps first. What it will not do is detect the landmarks, judge
likeness, or measure a 3D angle; those stay manual (or a later tool).
Before first real use, supply the pair images and landmarks — the shipped
examples cannot be run as-is (§2).
