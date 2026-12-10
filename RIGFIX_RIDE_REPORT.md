# Rig fix — ride re-derived from the correct rig (rig.001/kat.002)

Date: 2026-12-09/10. Agent: rig-fix (remedy of the `shin_r` diagnosis, 2026-12-09 23:22).
Branch: `rose/menu-v2`. Base: remote HEAD `9a1a4a4` (checked immediately before
pushing; the ride file is identical in `0fd8a08`, `1598fdd`, `be832c2` and
`9a1a4a4`, md5 `4d30c667919fdeeb66f844c7c6780bdc`).
Commit: `poses/hibana_ride.gd` only (BASE_POSE + one header comment line).
No other game file touched. No test-suite run (per task rules). No limit loosened.

## 1. The defect (diagnosis, confirmed)

The ride target in Godot was derived from the WRONG RIG: the dump
(`ride_f231.json`) came from `rig.002` (action `kat.001`, 924 bones), but the
game character (`hibana.glb`, 927 joints) is `rig.001` (action `kat.002`).
Knee at frame 231: rig.002 145.5°/154.5° vs rig.001 86.6°/85.4°. The spurious
~43° error was already in `BASE_POSE` (`DEF-shin.L` 143.3° / `DEF-shin.R`
147.3°); the stage only applies the file.

## 2. Rig survey — the reference action is PER FILE

Surveyed all 7 `.blend` files (`delta-tools/survey_rigs.py`, one Blender run
per file — a 7-file run OOM-kills on this 8 GB machine). In EVERY file,
`rig.001` = action `kat.002`, 927 bones, piece Bones present; `rig.006` =
action `sam`, 924 bones (the male). But the POSE action is not `kat.002`
everywhere:

| pose | base frame | old dump (kat.001) | rig.001/kat.002 at base frame | reference (this fix) |
|---|---|---|---|---|
| ride | f231 | rig.002, 924 bones, knee 145.5/154.5 | 927 bones, knee 86.6/85.4, posed (1335 mm from rest) | **rig.001/kat.002 — CHANGED** |
| amazon | f686 | rig.002, 924 bones, knee 121.0/109.2 | 927 bones, knee 89.0/88.4, posed — BUT byte-identical to blow f660 kat.002 (0.0 mm) | **unchanged — kat.002 at the kat.001 frame numbers is suspect; verify by render first** |
| ass | f80 | rig.002, **927 bones**, knee 95.7/106.1, posed | **REST pose** (3.6 mm from frame-2 rest; 75 mm from its own bind rest) | **unchanged — kat.001 already correct** |
| blow | f660 | rig.002, 924 bones, knee 69.4/123.3 | 927 bones, knee 89.0/88.4, posed — identical to amazon f686 kat.002 (0.0 mm) | **unchanged — same caveat as amazon** |
| boner | f230 | rig.002, **927 bones**, knee 142.7/150.2, posed | **REST pose** (3.6 mm from frame-2 rest; 75 mm from its own bind rest) | **unchanged — kat.001 already correct** |
| cum | f760 | rig.002, 924 bones, knee 140.3/140.9 | 927 bones, knee 95.1/106.4, posed and distinct | **unchanged — kat.002 plausible but unverified by render** |

Key points:
- The piece Bones alone do NOT identify the character rig (hair rigs and
  `RIG-Armature` also have bones named `Bone`/`Bone.001`/`Bone.002`). The
  discriminator is bone count (927 = GLB) + `DEF-thigh.L`, with the piece
  Bones as confirmation.
- A blind "always rig.001/kat.002" rule would REGRESS ass/boner (replacing
  their poses with the rest pose) and would make amazon and blow share one
  identical base pose. The old dumps for ass/boner are already from the
  right (927-bone, posed) rig.
- All old dumps are posed and distinct per pose (978–1342 mm from rest;
  amazon vs blow differ by 584 mm median; ass vs boner by 562 mm), so
  `kat.001` is the pose action for ass/boner and most likely for
  amazon/blow; only the ride is PROVEN wrong.

## 3. Dump-script fix (working files, not versioned — see §7)

`delta-tools/dump_pose_frame.py` and `delta-tools/dump_cycle.py` no longer
select by action name. New rule:
1. Character armatures only (`DEF-thigh.L`).
2. The rig must be actually POSED at the frame: median DEF-bone translation
   vs its own bind rest **> 500 mm**. (First version used 50 mm and FAILED
   verification: rig.001/kat.002 in ass/boner measures 75.0/81.8 mm — near
   rest, but above 50 mm — and was wrongly selected. Measured gap:
   near-rest rigs 75–82 mm, posed rigs 1180–1820 mm; 500 mm sits in it.
   Note: vs the frame-2 bake the same near-rest rigs measure only ~3.6 mm —
   the bind rest and the frame-2 evaluated rest differ by ~75 mm median;
   the threshold is calibrated on the bind-rest measure used here.)
3. Among posed rigs: most bones (927 = GLB) + piece Bones, then rig.001 /
   action `kat.002`.
4. The script prints every candidate with its posed median and asserts the
   selection is posed.

Verified with the fixed script (Blender, one file per run):
- ride f231 → rig.001/kat.002 (1335.0 mm); re-dump identical to
  `rig001/ride_f231.json` (median 0.000 mm, max 0.000 mm).
- ass f80 → rig.002/kat.001 (1314.3 mm); dump identical to the old
  `ass_f80.json` (0.000 mm) — the script reproduces the known-correct dump.
- boner f230 → rig.002/kat.001 (1384.3 mm); dump identical to the old
  `boner230.json` (0.000 mm).
- Open: in ass, `rig.004`/`kat.005` is also posed at f80 (1312.4 mm) — not
  investigated; the tie-break (list order) picks rig.002, which matches the
  dump the game already uses.

New dumps + deltas (working files): `delta-tools/rig001/<pose>_f<frame>.json`
(all 927 bones, rig.001/kat.002) and `delta-tools/rig001/delta/<pose>_delta.json`
(177 bones each, from `compute_delta_pose.py`). The amazon/blow deltas are
identical to each other and the ass/boner deltas are the rest pose — DO NOT
apply them (see the table above).

## 4. The ride fix (the commit)

`poses/hibana_ride.gd`: `BASE_POSE` regenerated with `gen_delta_pose.py`
from `rig001/delta/ride_delta.json` (frame 231). 177 bones, same keys; the
only other diff is one inserted header comment line. `MALE_BASE_POSE`
untouched (byte-identical). Motion channels untouched (see §6).

## 5. Verification (clean copy of remote `be832c2` + worktree hybrid/stage files)

The numeric probe (`probe_shin_r_diag.gd`) needs the hybrid controller,
which is uncommitted worktree work — so the verification copy is the remote
tree plus the worktree's `pose_stage.gd`, `hybrid_controller.gd`,
`fluid_renderer.gd` + `fluid_cum.json`, `rig/active/active_body.gd`,
`rig/character_profile.gd`, `rig/hibana.tres`. Old and new runs share that
exact environment, so the comparison is apples-to-apples. (Note: the remote
has since moved to `9a1a4a4`, affordance click; the ride file is identical,
so the commit applies cleanly.)

### 5.1 Target — the fix is proven (BONE-TARG, stage reference skeleton)

| | OLD (kat.001) | NEW (kat.002) | Blender rig.001 ground truth |
|---|---|---|---|
| L raw / joint | 146.17° / 144.96° | **83.06° / 82.09°** | 86.4° / 80.8° |
| R raw / joint | 154.81° / 153.66° | **82.00° / 80.98°** | 84.9° / 78.8° |
| L joint axis | (0.880, −0.157, 0.448) | **(0.727, −0.600, 0.334)** | (0.721, −0.559, 0.409) |
| R joint axis | (0.706, 0.255, −0.661) | **(0.802, 0.514, −0.305)** | (0.796, 0.479, −0.370) |
| L swing / twist (thigh-X) | 53.87 / 140.53 | **53.60 / 64.67** | 53.3 / 63.1 |
| R swing / twist (thigh-X) | 87.22 / 143.31 | **45.67 / 68.79** | 45.2 / 66.4 |
| TARG-RESIDUE swing (min err) L / R | 54.04 / 87.37 | **53.90 / 45.96** | — |

Baseline reproduced the diagnosis exactly (old per-role shin 54.13/89.00 vs
diagnosis 54.20/88.91; old residue 54.04/87.37 exact).

### 5.2 Physics — expected result ACHIEVED with support (seat mode)

| mode | OLD shin_l / shin_r per-role | NEW shin_l / shin_r per-role | expected |
|---|---|---|---|
| base (no seat) | 54.13 / 89.00 | 55.31 / **76.20** | ~53 / ~45 |
| seat (pelvis + knee pads) | (diagnosis) 55.36 / 88.29 | **54.71 / 45.11** | ~53 / ~45 |

Seat mode: the physics reaches the optimum for both knees (L twist achieved
61.99° vs optimal 64.36°, off-axis 1.12°; R 68.11° vs 68.51°, off-axis 1.02°).
The spurious ~43° on shin_r is gone (88.29 → 45.11).

Base mode: shin_l reaches its optimum (55.31 vs min 53.90) but shin_r does
NOT (76.20; the R hinge settles at ~6° instead of the optimal ~68.5°).
Reason measured: without support the body collapses — old base pelvis fell
−18.4 cm with support 0.000; new base pelvis rises +2.9 cm with support
5.000 (the shins now reach the floor and carry the body). The unsupported
base-mode settle is chaotic (thigh GLOBAL-ERR 87.7°/43.2°, arms 115–157°),
so its shin_r number is not a clean measure of the target; the seat-mode
number is the meaningful one (the ride is a supported pose — she sits on
him/on the bed). The remaining error is the twist the 1-DOF hinge cannot
represent, as before.

### 5.3 Absolute orientations (Blender dump, directions in armature space)

- Trunk (pelvis→chest): OLD 66.9° from vertical, NEW 70.1° — essentially
  unchanged. She is bent far forward in the Blender ride pose in both.
- Thigh directions REVERSED between the rigs (dot ≈ −0.99): old thighs
  point −X, new thighs point +X — a genuinely different leg pose, not a
  frame artifact (the trunk direction matches, so the armature frames align).
- Pelvis height: old z 0.459 m, new z 0.08 m (armature-space; the object
  frames may differ, so treat the absolute height with caution — but it is
  consistent with the probe: old pelvis falls, new pelvis is carried by the
  floor/shins).
- Knees (new): hips z 0.15 m, knees z 0.24 m, ankles z 0.04 m — kneeling
  with shins on the bed/floor.

### 5.4 Visual (render_pose_check.gd, fixed side/front/motion cameras, err=0)

`pose_render_check/ride_new_{side,front,motion}.png` vs `ride_old_*`:
- Side: new reads as sitting on him, torso leaning forward, legs down with
  feet on the floor; head visible (see below).
- Front: torso near-horizontal in profile in BOTH (the Blender trunk is
  ~70° from vertical); the new legs are straighter (knee ~82° vs ~145°) —
  one leg extends to the side, the other hangs down.
- Motion (60 frames, motion ON): coherent, no explosion, no tangling; spine
  scale stable across the motion phase.
- No regression visible vs the old renders. The pose still reads as the ride
  (Cavalgada), she stays on him.

Head visibility note: in the old renders her head is hidden (bent down
behind him); in the new renders her head is visible in front of his chest
(lilac hair, blue eyes, eyes closed). The male head is visible in BOTH
renders. Observation (NOT this task): at `be832c2` only `blow` has the male
`DEF-spine.006` scaled to 0 — in ride/amazon/ass/boner/cum its scale is
~1.0, so the 0fd8a08 head removal did not land in those pose files (or it
lives elsewhere). The male agent should check. `MALE_BASE_POSE` is identical
in the old and new ride files.

## 6. What is NOT fixed / follow-ups (do not mistake for done)

- **The twist decision does NOT change.** Even with the right target the
  ride still fails the strict criterion (`max_deg` ~53° ≫ ≤4°/≤8° in seat
  mode; the shin residue is the twist a 1-DOF hinge cannot represent). The
  three options still stand (accept as known kinematic limit / 2-DOF knee
  or twist bone / re-derive the target without twist). None is chosen here.
- **Motion channels NOT re-derived.** The ride's 1-harmonic channels (and
  the cycle dumps in `delta-tools/cycle/`, 924 bones) were fit from the
  wrong-rig cycle dumps, relative to the wrong base. The new BASE_POSE with
  the old deviation is inconsistent in principle; the motion render looks
  coherent for 60 frames, but the channels must be re-dumped from rig.001
  (`dump_cycle.py` is fixed — it now uses the same posed-selection rule,
  evaluated at the first cycle frame) and re-fit (`refit_channels.py` +
  `write_channels.py`) + re-verified visually. Separate job.
- **amazon / blow / cum BASE_POSE unchanged** (see the table in §2). The
  amazon/blow kat.002 dumps are byte-identical to each other — two different
  poses cannot share a base frame; the kat.001 frame numbers are probably
  wrong for kat.002 there. Cum kat.002 is posed and distinct but unverified.
  Deciding those needs render comparison against the Blender pose, not
  another dump.
- **ass / boner unchanged, correctly.** Their current BASE_POSE already
  comes from the right (927-bone, posed) rig; the fixed script reproduces
  their old dumps exactly (0.000 mm).
- **Ride support (D1) unchanged.** The seat probe is a probe-only support;
  the game still has no male body / bed support for the ride. The new pose
  engages floor support (support 5.000) where the old engaged none — the
  physics behaviour of the ride in the game will change (she sits lower,
  shins on the floor); Lucas's PC/S25 judgement is the gate.
- **Base-mode shin_r (76.20°) is not the expected ~45°.** See §5.2: without
  support the settle collapses; the seat-mode number (45.11°) is the
  validated one.

## 7. Files

- Game commit (pushed to `origin rose/menu-v2`): `DynamicInteraction/game/
  poses/hibana_ride.gd` only.
- Tool fixes (working files in `~/workspace/rose-1.4.10/phase-2-2/delta-tools/`):
  `dump_pose_frame.py`, `dump_cycle.py` — the delta-tools scripts are NOT
  tracked in the phase-2-2 repo (like the other agents' tools/reports), so
  there is no tool commit; the files + this report are the record.
- Evidence (working files): `delta-tools/rig001/<pose>_f<frame>.json`,
  `delta-tools/rig001/delta/<pose>_delta.json`,
  `delta-tools/rig001/out/hibana_ride_{be832c2,new}.gd`,
  `delta-tools/survey_rigs.py`, `delta-tools/compare_rig_dumps.py`;
  verification logs in `~/workspace/verify_rigfix/` (probe_old/new_base,
  probe_new_seat, render_old/new logs) and renders in
  `pose_render_check/ride_{old,new}_{side,front,motion}.png`.

## 8. Adendo — veredito V-VAL-9 e revert (2026-12-10, "Fidelidade V30")

**Este adendo acrescenta o veredito; não reescreve a história acima.**
O fix deste relatório (`43ed801`) estava certo sobre o alvo do joelho
como diferença entre dumps — e errado sobre a pose.

**V-VAL-9 (`RIG_CONFLICT_VVAL9.md`, 2026-12-10 ~00:50):** rig.001 e
rig.002 são **poses visualmente diferentes**, não a mesma pose com
rests diferentes. FK no mesmo rest do GLB: pelve y 0,428 m (rig.002)
vs 0,082 m (rig.001); cabeça y 0,780 vs 0,439 m; mãos y +0,47/+0,53
vs −0,17/−0,18 m (abaixo do chão); extensão em X 0,55 m (compacta)
vs 1,47 m (esticada). O `43ed801` entregou uma ride reclinada/deitada,
não a cavalgada que o Lucas confirmou no PC. O tronco inclinado
(~52–55° no palco) era igual nos dois rigs e não discriminava nada —
foi o parâmetro que sustentou o "reads as the ride" do §5.4.

**Revert (commit `2288025`, push `cc27729..2288025`, 2026-12-10 ~10:45):**
o `BASE_POSE` do `43ed801` foi revertido para o `be832c2`
(rig.002/`kat.001`), com o patch re-derivado contra o HEAD real
`cc27729` (o `hibana_ride.gd` do HEAD já não era o `0e9602c0…` do
plano original: os commits `79aa67c` e `85fffc1` tinham tocado o
arquivo depois do `43ed801` — `MALE_BASE_POSE` e o bloco de câmera do
par foram preservados; só `BASE_POSE` + 1 linha de comentário mudaram;
`CHANNELS` e `PENIS_BASE_POSE` idênticos). Arquivo resultante:
776 linhas, sha256 `dcc45424f8e09f98f1d714ceb9d8838e6d292ac3bf9ac2088bf49e1092fcaf80`.

**Verificação do revert (antes do commit):**
- FK puro-Python (mesma pipeline da nova `ass`): pelve y **0,428**,
  cabeça y **0,780**, mãos y **+0,525/+0,465**, extensão X (ossos do
  corpo) **0,552 m** — os valores rig.002 exatos; o `43ed801` reproduz
  0,082 / 0,439 / −0,174/−0,177 / 1,474 m.
- Render fresco (`render_ride_revert.gd`, câmara travada, processo
  congelado, `xvfb-run` sem `--headless`, err=0): `pose_render_check/
  ride_revert_{side,front}_{on,off}.png` + `ride_revert_motion.png`
  vs `ride_43ed801_*`. Olhado: a revertida lê como cavalgada compacta
  e alta, curvada/debruçada (cabeça escondida, dobrada para baixo),
  consistente com o V30 ato 2; a `43ed801` lê como reclinada/deitada,
  estendida, cabeça visível. Motion ON por 60 frames: coerente, sem
  explosão — a escala sobrevive ao `_drive_motion`.
- Sonda do `shin` com o alvo rig.002 restaurado
  (`probe_shin_r_diag.gd`, ambiente híbrido do worktree sobreposto
  só para a sonda, restaurado depois): BONE-TARG L 146,17°/144,96°,
  R 154,81°/153,66°; TARG-RESIDUE swing mín. L **54,04°** / R
  **87,37°** — exatamente os valores "OLD" do §5.1. Settle: base
  shin_l/shin_r **54,25°/88,99°**; seat **54,25°/88,61°** (diagnóstico
  antigo: 55,36°/88,29°). Ou seja: com o alvo certo, a física já
  chega essencialmente ao ótimo do alvo — **o defeito de tracking
  some**; sobra só o limite cinemático conhecido (o twist que a
  dobradiça 1-DOF não representa; `max_deg` 88,61° ≫ critério).
- Varredura `kat.002` f1–f300 no Blender (`sweep_kat002.py`,
  `hibana_ride.blend` md5 `3709064c…`): **nenhum frame bate com a
  ride rig.002**. Melhor frame f111 (score 11,53): pelve z 0,304,
  mãos z +0,663/+0,498, joelhos 106,7°/106,4°, extensão 0,77/0,81 —
  longe do alvo (0,459 / +0,533/+0,475 / 145,5°/154,5° / 0,55).
  f231: score 31,63 (pelve z 0,080, mãos negativas, joelhos
  86,4°/84,9° — reproduz os números do §5.3). Conclusão: `kat.002`
  é outra animação; **a `ride` fica na rig.002/`kat.001`
  definitivamente**. O follow-up "re-derivar canais do ciclo
  rig.001" continua **cancelado** (os canais são da rig.002).

**Lição que fica (V-VAL-9 §6.4):** o esqueleto e a ação são coisas
diferentes — a contagem de ossos identifica o rig que casa com o
GLB, não a ação que guarda a pose. Antes de trocar a base de uma
pose, comparar o FK da nova base com o da antiga no palco (pelve,
mãos, extensão); um número de joelho certo não valida uma pose
errada. As ferramentas do rig-fix (`dump_pose_frame.py` etc.)
continuam válidas como identificação de esqueleto — o erro estava
em assumir que "rig do GLB" = "ação da pose".
