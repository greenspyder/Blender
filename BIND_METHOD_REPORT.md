# Método bind — RELATÓRIO FINAL (agente substituto)

**Data:** 2026-12-10 ~02:00 (America/Sao_Paulo)
**Agente:** substituto do método bind (o anterior, 18bd03d8, terminou sem relatório/commit/GLB)
**HEAD base:** `f483e6f` (`rose/menu-v2`); remoto andou para `d71f882` durante a noite
**Veredicto: O MÉTODO BIND NÃO PASSA NA VERIFICAÇÃO — NÃO COMMITAR A TROCA DO GLB/POSES.**
Só o fix do validador foi commitado (objeto local, sem push — ver §6).

## 1. O que foi retomado e construído

- Intermediário do agente anterior em `delta-tools/` (scripts `build_bind_glb*.py`,
  `compute_absolute_pose*.py`, `verify_bind_abs.py`, dados `*_abs_v3.json`, etc.).
- `build_bind_glb2.py` re-rodado (exit 0, ~412 s): `/tmp/hibana_bind_v2.glb`
  (8.673.940 bytes, 116.092 vértices corrigidos; NN mediano à malha frame-2 do Blender 0,032 mm).
- `build_bind_glb3.py` (re-parenting para a hierarquia Blender): `/tmp/hibana_bind_v3.glb`
  (8.598.476 bytes, 85 juntas re-parentadas, globais inalterados, máx 6,57e-07).
  Re-parseado de volta: nós/filhos/juntas/IBMs/malha de bind **idênticos** ao `glb_body011_v3.npz`
  do agente anterior (diff 0,0).
- Malha de bind verificada como a malha de repouso real do Blender: NN 0,000 mm vs
  `mesh_rest/body.011_rest.obj`.
- Gerador de poses absolutas: `delta-tools/write_abs_pose.py` (substitui BASE_POSE pelos
  `*_abs_v3.json`, 228 ossos; insere BASE_POSE + `base_pose()` na `hibana_base.gd`).

## 2. Verificação numérica — frame 2 (base) PASSA

Bind GLB + locais absolutos do frame 2 vs GLB atual (`verify_bind_abs.py`,
`measure_bind_abs_shape.py`):
- Pelve (DEF-pelvis.L/R): **383,3 / 229,8 / 175,3 mm** vs referência 381,1 / 238,0 / 175,0
  (**+2,2 mm X, −8,2 mm Y, +0,3 mm Z**); redondeza **0,68 vs 0,69**.
- Cintura: 253,6 mm X vs 249,6 (+4,0); coxa L: 235,2 vs 234,5 (+0,7).
- Erro de vértice NN: **mediana 2,60 mm, p90 11,09 mm, máx 92,13 mm** (>20 mm: 5,24%).

## 3. Verificação numérica — pose `ass` (f80), o defeito-alvo: NÃO CORRIGE

Método: `delta-tools/measure_bind_ass.py` — regiões por peso > 0,25, quadro mundo Godot,
mesmo método do diagnóstico (`GLB_BUTTOCKS_FIX_REPORT.md`); referência `body011_ass80.obj`
(calibração: OBJs já estão em coords Godot; só o offset de raiz +55,6 mm em Y).

| Pelve (DEF-pelvis.L/R) | largX | altY | profZ | redondeza XZ |
|---|---|---|---|---|
| Blender f80 (referência) | 429,2 | 270,8 | 259,0 | **0,76** |
| Godot delta (atual, 6a7042d) | 461,0 | 264,8 | 335,7 | 0,69 |
| **Godot bind + absolutas** | **465,3** | **260,3** | **314,6** | **0,66** |

- Pelve bind vs Blender: **X +36 mm, Y −11 mm, Z +56 mm**; redondeza 0,66 (pior que o delta 0,69).
- Coxa L bind: X 374,1 mm vs Blender 255,8 (**+118 mm**; delta +38 mm).
- Cintura bind: 427,7 / 344,4 / 295,8 vs Blender 426,2 / 364,0 / 281,1 (comparável ao delta).
- Distância NN à referência Blender — geral: **bind mediana 7,83 mm vs delta 27,11 mm**
  (3,5× mais perto); pelve: **bind 22,37 mm vs delta 37,92 mm**.
- Conclusão numérica: o bind melhora muito a forma geral, mas **não corrige as métricas
  exatas do defeito** (largura/profundidade/redondeza da pelve).

## 4. Teste decisivo: a decomposição TRS NÃO é o gargalo

`delta-tools/measure_bind_ass_full.py` — locais absolutos como matrizes 3×3 completas
(sem decomposição quat/escala), mesmos pais compostos:
- Pelve full-matrix: **467,4 / 261,1 / 313,4 mm, redondeza 0,66** — idêntica à TRS
  (465,3 / 260,3 / 314,6, 0,66).
- Logo, a perda de cisalhamento na decomposição TRS **não** explica a pelve alargada.
- Globais dos ossos (vs dump Blender, `ass_f80.json`): DEF-spine exato (dBasis 0,0000),
  DEF-pelvis.L/R ~0,02, mas DEF-spine.002 0,41, DEF-spine.003 1,36, DEF-thigh 0,35–0,42
  (cisalhamento por osso, absorvido pelo truque v3 mas ainda presente).
- Causa restante mais provável (não provada): inconsistência de quadro entre o dump da pose
  (matrizes em espaço de mundo, translação de raiz ~993 mm) e os IBMs/repouso (espaço da
  armadura) — o `compute_absolute_pose_v3.py` centra por `t_root` do osso `root`
  (matriz diag 1,020522, sem translação), que não remove a translação de mundo.

## 5. Verificação VISUAL — FALHA DECISIVA (palco real, cópia isolada)

Cópia do projeto em `~/workspace/verify_bind/DynamicInteraction/game/` (árvore de trabalho
intacta), GLB v3 + 7 poses absolutas, `render_pose_check.gd` (motion OFF lado/frente,
depois motion ON). Renders em `phase-2-2/pose_render_check/bind_*.png` (err=0):

| Pose | Bind (estágio) | Delta (audit_head_*, HEAD f483e6f) |
|---|---|---|
| `ass` lado | **corpo todo emaranhado** — tronco ereto em vez de curvado, pernas cruzadas/dobradas, vestido para o lado | curvada, coerente, perna estendida |
| `ride` lado | **emaranhado** — braços esticados em T, tronco torcido, pernas dobradas sob o corpo | ajoelhada/cavalgando, coerente |
| `base` lado | **dobrada/curvada** — não está em pé ereta (deveria ser a pose de referência em pé) | em pé, ereta, de frente |

- `_base_pose`: 228 ossos; escala de `DEF-spine` aplicada: ass (2,602, 1,581, 1,598),
  ride (1,647, 1,052, 1,052), base (1,515, 0,980, 0,980); sobrevive a 60 frames de motion.
- A composição Python (mesmos locais, mesmos pais) dá NN 7,83 mm vs Blender — ou seja,
  **a aplicação no palco diverge da composição Python**. Hipóteses (não provadas):
  (a) o palco aplica a pose no esqueleto de referência do híbrido (`_pose_skeleton =
  _hybrid.reference`, `pose_stage.gd:208`) e o Active Body não acompanha a referência
  com escalas de até 2,6× e ancestrais ORG/MCH que ele não modela; (b) a pose de osso do
  Godot é livre de cisalhamento (precedente: o fix dos braços, `d71f882`, que re-derivou
  os braços sem cisalhamento pelo método "walking").
- O `ERR_CANT_OPEN` em cada invocação headless é pré-existente (audit §2.2), não é do bind.

## 6. Commits

- **NENHUM commit de GLB/pose.** A troca (GLB v3 + 7 BASE_POSE absolutas) falha na
  verificação numérica do defeito e na verificação visual — e quebraria a `ride`
  confirmada no PC do Lucas. Não empurrar.
- **Commit local (objeto, SEM push): `bc0b5a8`** — "Allow Rigify ORG ancestors in hierarchy
  validation", 1 arquivo (`rig/character_profile.gd`, +25/−1), pai `f483e6f`.
  Só os hunks do validador (via plumbing com índice temporário; a árvore tem trabalho
  não commitado de outros agentes e o índice real já tinha um staged de outro agente).
  Push bloqueado: o conteúdo remoto foi sinalizado por checagem de risco de execução
  (não processar sem aprovação) e o remoto andou para `d71f882` — o rebase/push fica
  para o agente pai, como os commits-objeto da coluna (`460cbfa`/`705668d`/`5201012`).
- **Fix do validador (verificado):** `descends_from_org_family()` — aceita ancestral ORG
  da mesma família da espinha (`ORG-`+base, com/sem `.NNN`) como equivalente ao osso DEF
  do papel. Validador real no GLB v3: **PASS, zero erros**; sem o fix, FAIL com exatamente
  os 4 erros previstos (`upper_l`, `upper_r`, `thigh_l`, `thigh_r`). Personagens sem
  ossos ORG não mudam. Pré-requisito para qualquer tentativa futura com a hierarquia Blender.

## 7. O que fica preservado (para o follow-up)

- GLB bind v3: `~/workspace/verify_bind/DynamicInteraction/game/assets/hibana.glb`
  (8.598.476 bytes) e `/tmp/hibana_bind_v3.glb`; v2 em `/tmp/hibana_bind_v2.glb`.
  Rebuild: `delta-tools/build_bind_glb2.py` + `build_bind_glb3.py` (+ `blender_parent.json`).
- Poses absolutas: `delta-tools/*_abs_v3.json` (228 ossos) + `base_f2_abs_v3.json`.
- Cópia de teste completa: `~/workspace/verify_bind/DynamicInteraction/game/`
  (GLB v3 + 7 poses absolutas já aplicadas; renders `bind_*.png`).
- Scripts novos: `delta-tools/write_abs_pose.py`, `measure_bind_ass.py`,
  `measure_bind_ass_full.py`; sonda ` /tmp/probe_bind_validator.gd`.
- Arquivos temporários removidos do projeto real: `assets/hibana_bind_v3.glb` e
  derivados (não deixar lixo na árvore).

## 8. Próximo passo recomendado

Não reenviar o bind como está. O caminho mais promissor é o precedente dos braços
(`d71f882`): **re-derivar a pose absoluta sem cisalhamento** — método "walking"
(pai-primeiro, preservando comprimentos de segmento e ângulos exatos, prendendo ao
ombro/quadril do palco), em vez de carregar a escala anisotrópica (até 2,6×) na pose
do osso. Em paralelo, resolver a consistência de quadro do dump da pose vs IBMs
(§4). Só então re-verificar por pose (pelve + render) antes de qualquer commit.
A `ride` delta confirmada no PC fica intacta até lá.
