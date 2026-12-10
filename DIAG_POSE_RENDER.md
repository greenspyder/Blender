# Diagnóstico visual — poses Menu V2 retorcidas (DIAG_POSE_RENDER)

Data: 2026-12-09 ~15:32–15:55 (America/Sao_Paulo). Branch `rose/menu-v2`, base `c2e207c`.
Método: render headless real (Xvfb + Godot 4.7.2, `PoseStage` de verdade) + medição
independente no Blender. Regra do dono (15:40): verificação só-numérica NÃO basta —
renderizar e comparar com o render Blender. Este relatório faz isso.

## Resultado visual (o fato central)

| Captura | Arquivo | O que se vê |
|---|---|---|
| `base` | `pose_render_check/base.png` | **CORRETA.** Personagem em pé, de frente, vestido branco, casaco escuro com listras azul-claras, cabelo branco, olhos azuis. Normal. |
| `ride` (base+movimento) | `pose_render_check/ride_t0.png` | **RETORCIDA.** Mesma desordem dos prints do Lucas: massas beges (coxas/nádegas) contorcidas, vestido aberto em ângulos, cabelo em massa escura, mão espalmada solta. |
| `ride` só-base (movimento DESLIGADO, `_process` off, `_time`=0) | `pose_render_check/ride_baseonly.png` | **RETORCIDA, idêntica.** O movimento NÃO é a causa. O problema está no `BASE_POSE` em si ou na aplicação dele. |
| `amazon` | `pose_render_check/amazon_t0.png` | **RETORCIDA** (mesmo padrão). |
| `ride` de frente / de lado / traseira-alta | `pose_render_check/ride_baseonly_cam_front.png`, `..._cam_side.png`, `..._cam_rear_high.png` | **RETORCIDA de todos os ângulos.** Não é enquadramento de câmera. De lado, a figura é um agachamento com as coxas como dois tubos horizontais enormes e o vestido espalhado como lençol. |

Conclusão visual: só a `base` (sem `BASE_POSE`) está certa; toda pose com
`BASE_POSE` sai retorcida — exatamente como o Lucas relatou (só a `base` correta).

## O que foi medido (e descartado)

1. **Esqueleto certo, um só.** Só existe 1 `Skeleton3D` no palco
   (`/root/PoseStage/Model/chars/ArmatureHibana/Skeleton3D`, 927 ossos) e é ele
   que o palco posa (`stage._skeleton` = mesmo caminho). Hipótese "dois
   esqueletos" descartada.
2. **Os 173 ossos DEF estão certos.** Comparação independente (Blender,
   `hibana_ride.blend` frame 241, script próprio, sem reutilizar
   `measure_base_pose_v2.py`) × globais do Godot (só-base): pior erro de
   posição **0,05 mm**; pior erro de rotação **2,54°** (DEF-teeth.B/T, dente —
   irrelevante visualmente). **0 ossos acima de 5 mm / 5°.** A verificação
   numérica anterior NÃO era circular — os ossos estão genuinamente certos.
   Ex.: DEF-spine Godot (0,0216; 0,3757; 0,0162) vs Blender centrado
   (0,0215; 0,3758; 0,0162); quats idênticos.
3. **Movimento descartado.** `ride` só-base (sem `sample(t)`) continua retorcida.
4. **`set_bone_pose_*` é absoluto** (substitui o rest). Teste empírico:
   DEF-thigh.L com rotação identidade + posição zero vai parar exatamente no
   global do pai (distância 0,0000 m). Não há composição com o rest.
5. **Escala = 1,0 em tudo.** Local/global/rest dos 173 DEF: nenhum desvia de 1.
6. **Skin descartada como causa.** Os 927 binds do Skin têm `bone_idx = -1`
   (anomalia real), mas a ordem dos binds casa exatamente com a ordem dos ossos
   (0 divergências) e o renderer resolve por índice/nome. Prova: corrigir os
   8.343 binds (por nome, em 9 meshes) + re-adicionar as meshes ao esqueleto
   (forçar o RenderingServer a recriar as instâncias) produz render
   **pixel-idêntico** (`ride_baseonly_skinfixed_readd.png`, mesmo sha256).
   Skin exonerada.
7. **Um osso só funciona.** Rotacionar só o DEF-thigh.L 90° sobre X (posição de
   rest mantida) levanta a perna de forma limpa, sem torção
   (`single_bone_thigh90.png`). O mecanismo pose+skin funciona; o problema
   aparece só com a pose completa.
8. **Re-aplicar a base em runtime não muda nada.** Chamar `_apply_base_pose()`
   de novo, já com o palco na árvore, dá render idêntico. Não é timing de `_ready`.
9. **Mudanças em runtime propagam.** Esconder `body_011` (`visible=false`) faz
   as massas beges sumirem (`prop_test.png`, non_bg 959→667). Logo os testes de
   skin acima são válidos — não é artefato de sonda.

## Achado novo (a hipótese da tentativa): ossos não-DEF com peso de malha

O palco só posa os 173 DEF. Mas a malha tem peso em ossos **não-DEF** que ficam
em repouso no Godot — no Blender eles se movem com a pose (constraints do rig):

| Mesh | verts com peso não-DEF | peso total não-DEF | ossos |
|---|---|---|---|
| `body_011` (27.161 v) | 1.181 | **763,0** | `breast.L.004` 245,8; `breast.R.004` 245,4; `breast.R.002` 135,9; `breast.L.002` 135,9 |
| `dress_001` (3.839 v) | 1.109 (29%!) | **843,7** | `breast.L.002` 231,1; `breast.R.002` 230,4; `breast.L.004` 191,3; `breast.R.004` 190,8 |
| `body_010` | 330 | 0,3 (irrelevante) | `breast.*.004` |
| demais meshes | 0 | 0 | — |

Hierarquia: `DEF-breast.L → breast.L.004 → breast.L.002` (idem R). Ou seja, ~65–76%
do peso dos vértices afetados está nesses ossos: o peito/vestido fica em repouso
enquanto o resto do corpo posa — rasgo/distorção no peito e no vestido.

## Tentativa 1 (commitada, SÓ a `ride`) — `b4edd4b`

- **Commit:** `b4edd4b395a20ad8d601f4d5e42b3e91ee6ad768` — "Pose non-DEF breast bones
  in ride base pose" (push para `origin rose/menu-v2`, verificado por `ls-remote`).
- **Mudança:** só `DynamicInteraction/game/poses/hibana_ride.gd` (+9 linhas):
  adicionados `breast.L.002`, `breast.L.004`, `breast.R.002`, `breast.R.004` ao
  `BASE_POSE`, medidos no frame 241 como os DEF (locais calculados como
  `pai_global⁻¹ × global_Blender`, pai-primeiro).
- **Verificação headless:** sintaxe exit 0; os 4 ossos agora chegam aos globais do
  Blender com erro **0,00 mm** a partir do `BASE_POSE` (sem posing manual).
- **O que o Lucas deve observar no PC:** abrir a `ride` e olhar o **peito e o
  vestido** — se o rasgo/distorção nessas regiões diminuiu. 
- **Ressalva honesta:** no render headless, posar os 4 ossos NÃO mudou a imagem
  de lado de forma visível (`ride_baseonly_breastfixed_cam_side.png` ≈ igual à
  anterior). É um fix de correção real (esses vértices estavam errados), mas
  **não é prova de que resolve a torção inteira** — a torção maior (coxas,
  arranjo geral) persiste no headless. Se no PC continuar retorcida, a próxima
  tentativa precisa mirar noutra coisa (o diagnóstico acima descarta pose,
  movimento, skin, esqueleto, escala e câmera; resta investigar o skinning do
  GLB no renderer com a pose completa, p.ex. comparar vértices deformados
  Godot × Blender).

## Imagens (todas em `~/workspace/rose-1.4.10/phase-2-2/pose_render_check/`)

`base.png`, `ride_t0.png`, `amazon_t0.png`, `ride_baseonly.png`,
`ride_motion.png`, `ride_baseonly_skinfixed.png`,
`ride_baseonly_skinfixed_readd.png`, `single_bone_thigh90.png`,
`ride_unskinned.png`, `ride_body011_unskinned.png`, `prop_test.png`,
`ride_baseonly_cam_front.png`, `ride_baseonly_cam_side.png`,
`ride_baseonly_cam_rear_high.png`, `ride_baseonly_markers_side.png`,
`ride_baseonly_breastfixed_cam_side.png`, `ride_baseonly_breastfixed_cam_rear.png`,
`ride_reapply_before.png`, `ride_reapply_after.png`.
(Os `*_t055.png` saíram cinza sólido — captura do viewport principal sem foco;
o método confiável foi SubViewport `UPDATE_ALWAYS`.)

## Tentativa 2 (agente, 2026-12-09 ~16:15) — base no frame NEUTRO 231, não no extremo 241

Commit **`a46bf39`** "Re-measure ride base pose at neutral cycle frame 231 not
thrust extreme 241" (só `poses/hibana_ride.gd`, +155/−155, push
`b4edd4b..a46bf39` em `rose/menu-v2`).

### Hipótese
A base da `ride` era medida no frame 241, meio do foco 221–261. Medindo o
quadril (`DEF-spine`) em todos os frames do ciclo no Blender, o 241 é o
**extremo** do thrust — quadril no ponto mais baixo (z=0,4086, dist. 0,052 da
média do ciclo) — enquanto os frames **231 e 251 são os neutros**
(dist. 0,001 da média; quadril z=0,4595). A base num extremo do ciclo dá uma
postura estática extrema, e o skinning exagera as coxas. Re-medir a base no
frame neutro 231 (pelve 0,428 m em vez de 0,376 m) deveria dar uma base
menos extrema. `BASE_PHASE` ajustado de 0,5 → 0,25 (o 231 é a fase 0,25 do
ciclo 221–261; o `_chan_dev` re-referencia o cosseno, então a animação
continua consistente). Os 4 ossos não-DEF do peito foram re-medidos no 231
também.

### Verificação visual (OBRIGATÓRIA, feita) — NÃO MELHOROU
Render headless da `ride` só-base com a nova base, câmera de lado e de
frente (`ride_f231_side.png`, `ride_f231_front.png`): **a personagem
continua retorcida** — as duas coxas seguem como tubos horizontais enormes,
o vestido espalhado como bandeja, o torso amassado. A figura senta um pouco
mais alta (pelve 0,428 m), mas o defeito fundamental não mudou. **O frame da
base NÃO é a causa.** Commit feito mesmo assim por ordem do dono (Lucas
queria algo para testar no PC agora); reportado honestamente aqui que o
headless não melhorou.

### O que foi provado nesta tentativa (números novos)
- **Ossos provadamente corretos (independente, não circular):** globais
  (posição E rotação, quaternions) do Godot batem com o Blender a 4 casas
  decimais — `DEF-spine (0.7377, 0.0084, 0.6744, 0.0283)`, `DEF-thigh.L
  (0.6491, 0.6072, 0.3912, 0.2387)`, `DEF-shin.L`, `DEF-pelvis.L`,
  `DEF-spine.006` — verificados por script Blender independente
  (`/tmp/spine_rot_check.py`) e por sonda Godot (`/tmp/quat_check.gd`).
  A conversão `C` está certa (armadura sem rotação, só escala 1,0205;
  `DEF-spine` e `DEF-thigh.L` conferidos à mão a partir do `pb.matrix`).
  A raiz Godot em repouso confere com a hipótese do script
  (pos (0, 0,0557, 0), −90° X). **A pose está certa; o problema NÃO está
  nos dados da pose nem na aplicação.**
- **Vértices deformados divergem do Blender (hipótese c, medida):**
  CPU skinning (pesos do GLB + globais) × malha deformada do Blender
  (OBJ do frame 241, espaço Godot): mediana **15,8 mm**, p90 58,6 mm,
  máx. **139,4 mm**; 41% dos vértices > 20 mm, 13,7% > 50 mm. Por família:
  coxa 47 mm (47% > 50 mm), pelve 47 mm, canela 34 mm, coluna 26 mm,
  peito 29 mm, braço 16–22 mm, mão 13 mm, pé 16 mm. Piores vértices nas
  canelas (joelho, 139 mm). **O skinning deforma errado mesmo com os
  ossos certos** — o erro é maior no núcleo (coxa/pelve) e menor nas
  extremidades. (Ressalva: parte da mediana pode ser o delta do bake da
  malha GLB vs `.blend`; mas 47 mm na coxa e 139 mm no joelho são demais
  para serem só bake.)
- **Esferas nos globais dos ossos (`spheres_side/front.png`):** as esferas
  caem sobre as partes do corpo correspondentes (ombro, mão, coxa) — osso
  e malha estão alinhados; a pose do esqueleto é uma cavalgada coerente
  (de frente para −X, inclinada para a frente, pernas abertas em Z).
- **Sem esqueleto duplicado, sem AnimationPlayer (confirmado na cena
  viva):** 1 `Skeleton3D`, 0 `AnimationPlayer` no viewport do palco.
  As 2 armadilhas do validador do Claude (que passam no número e erram na
  imagem) NÃO se aplicam aqui.
- **Ordem de aplicação descartada:** o Claude provou que a ordem não
  importa para `set_bone_pose_*` (só `set_bone_global_pose` exige
  pai-primeiro). Hipótese (a) encerrada.
- **Não-DEF esgotado:** em TODAS as 9 malhas, os únicos ossos não-DEF com
  peso são os 4 do peito (`breast.L/R .002/.004`) — `dress_001` 19,6% do
  peso neles, `body_011` 4,1%. A tentativa 1 já os posa. Não há mais osso
  não-DEF para posar.
- **Pelve normal:** rotação relativa pelve×coluna é 172,8° em REPOUSO e
  151,4° na pose — a rotação grande já existe no repouso, não é bug.
- **Tronco-só "pernas para cima" explicado (não é bug):** a rotação
  global da coluna mapeia o "baixo" local em quase reto para cima no
  mundo ((0,026, 0,998, −0,053)) — é a consequência correta da rotação
  de ~177° da coluna nesta pose; com as pernas em repouso elas apontam
  para cima. Não indica erro.
- **FOV do palco é 50°** (os renders de referência do OBJ usavam 75°):
  explica 1,65× do tamanho aparente, mas NÃO a proporção/torção.
- **Bbox CPU vs Blender:** Godot x[−0,639, 0,121] y[0,002, 0,749]
  z[−0,418, 0,494] vs Blender x[−0,659, 0,036] y[0,010, 0,713]
  z[−0,359, 0,478] — próximos, mas o bbox só mede extremos; a distorção
  está no interior (coxas).
- **CPU-static = GPU:** renderizar a malha deformada por CPU como malha
  estática dá a mesma estrutura retorcida — CPU e GPU concordam; o
  renderer não é o culpado isolado.

### Próxima hipótese (para a tentativa 3)
O problema está no **skinning/malha do GLB, não na pose**: com ossos
certos, os vértices saem 16–47 mm errados, pior nas coxas/joelho. Candidatos:
(a) pesos do GLB divergem dos vertex groups do Blender (bake/export);
(b) a forma de repouso da malha GLB difere da do `.blend` (bake de forma
do viewport) — comparar a malha em repouso GLB × `.blend` vértice a
vértice; (c) as matrizes de bind de algum osso da cadeia da perna. O
diagnóstico deve mirar a malha/skin, não mais a pose. Uma tentativa
possível: medir a deformação com a malha do `.blend` (não o GLB) para
separar "peso errado" de "forma de repouso diferente".

### Imagens novas (em `pose_render_check/`)
`spheres_side.png`, `spheres_front.png`, `obj_f241_side_fixed.png`
(Blender deformado, referência correta), `godot_body011_side.png`,
`cpu_static_side.png`, `obj_f241_side.png`, `obj_f241_front.png`,
`ride_f231_side.png`, `ride_f231_front.png`.

## Tentativa 3 (2026-12-09 ~16:30–16:55) — DELTA sobre o repouso + escala por osso — FUNCIONA

Commit **`123fa88`** "Apply ride base pose as delta over rest pose with
per-bone scale" (só `poses/hibana_ride.gd` + `ui/menu_v2/pose_stage.gd`,
push `a46bf39..123fa88` em `rose/menu-v2`, remoto verificado por
`ls-remote`).

### A causa raiz (ideia do Lucas, provada)
O bake `e800a7d` congelou a forma do frame 2 na malha do GLB (mediana
**0,00 mm** vs frame 2). Skinning e bind estão certos. O problema era
aplicar a pose **ABSOLUTA** do Blender num GLB cuja malha já está noutra
forma: a deformação do frame 2 era aplicada **DUAS vezes** — por isso os
ossos estavam certos e os vértices deformados erravam até 139 mm. O fix
(ideia do Lucas): aplicar só o **DELTA** (pose − repouso) por cima da
`base`, que já funciona — preservando a forma do GLB e adicionando só a
mudança da pose.

### Números (investigação da tentativa 3, `compare_delta_deform.py`)
- Absoluto: mediana **15,94 mm**, 41% > 20 mm.
- Delta com escala (matrizes completas): mediana **4,01 mm**, 0,6% > 20 mm,
  **0,0% > 50 mm**.
- Delta via locais (como o palco aplica): mediana **12,36 mm**, **0,0% >
  50 mm**. Pior que via matrizes (a composição local perde parte do
  shear), mas o visual é o que decide — e o visual está coerente.
- `set_bone_pose_scale` é o caminho: a escala sobrevive ao `_drive_motion`
  (que só toca rotação/posição); `set_bone_pose_rotation/position`
  descarta o shear.

### O que mudou no código
- `poses/hibana_ride.gd`: `BASE_POSE` regenerado a partir de
  `/tmp/delta_base.json` — 177 ossos, agora cada um com `"scale"` (transcrição
  verificada: erro 0,0 vs o JSON). Comentário documenta o delta e o motivo.
- `ui/menu_v2/pose_stage.gd`: `_apply_base_pose()` aplica
  `set_bone_pose_scale` quando o osso tem `"scale"` e guarda a escala em
  `_base_pose` — **retrocompatível**: poses sem `"scale"` não mudam.

### Verificação (fechamento, caminho real do palco)
- Sintaxe dos 2 arquivos: exit 0 (Godot 4.7.2 `--check-only`).
- Re-render **pelo caminho real** (pose resolvida via `PoseRegistry`,
  `PoseStage` instanciado com meta `pose_id`/`pose_script_path`, sem
  sobrescrever a pose com JSON): `ride_stagecheck_side.png` e
  `ride_stagecheck_front.png` são **byte-idênticos** aos renders da sonda
  (`ride_delta_side/front.png`, mesmo sha256). Olhei as duas imagens:
  **cavalgada coerente** — figura agachada/inclinada para a frente, cabeça
  baixa, perna dobrada com joelho à frente e sapato de salto, vestido
  branco; sem os tubos horizontais nem o vestido-bandeja da versão
  quebrada.
- Motion ON por 60 frames: `DEF-spine` mantém a escala
  `(1.086875, 1.073832, 1.073832)` — **a escala sobrevive ao
  `_drive_motion`**; `ride_stagecheck_motion.png` mostra a figura coerente
  em outra fase do ciclo.
- O palco aplicou a base do arquivo: 177 ossos, `DEF-spine` com scale.

### O que ficou de limite (honesto)
- **Só a `ride` foi corrigida.** As outras poses (`blow`, `amazon`, `ass`,
  `boner`, `cum`) ainda têm `BASE_POSE` absoluto — o mesmo defeito de
  dupla aplicação presumivelmente se aplica a elas; cada uma precisa do
  mesmo tratamento de delta (medir o delta no frame base de cada uma e
  regenerar o `BASE_POSE` com escala).
- Julgamento no PC/S25 ainda pendente — o headless está correto, mas só o
  Lucas no PC confirma.
- A mediana via locais (12,36 mm) é pior que via matrizes (4,01 mm): há
  perda de shear na composição local. Se o visual no PC mostrar
  distorção residual, o próximo passo é investigar essa perda.

### Imagens novas (em `pose_render_check/`)
`ride_delta_side.png`, `ride_delta_front.png` (sonda, delta aplicado por
JSON), `ride_stagecheck_side.png`, `ride_stagecheck_front.png`
(código commitado, byte-idênticos aos da sonda),
`ride_stagecheck_motion.png` (motion ON, ~1 s).

## Correção delta nas demais poses (2026-12-09 ~17:00–17:30) — as 5 restantes

A `ride` foi **CONFIRMADA no PC do Lucas (16:56, com print): a torção
sumiu, a pose está coerente.** O método delta foi aplicado às 5 poses
restantes, um commit por pose, cada uma com verificação visual pelo caminho
real do palco (`PoseRegistry` → `PoseStage`, sem sobrescrever a pose com
JSON). Ferramentas generalizadas da tentativa 3, agora duráveis em
`phase-2-2/delta-tools/` (o `/tmp` foi limpo por um reinício do serviço no
meio do trabalho — os scripts e insumos foram reescritos e regenerados lá):
`neutral_frame.py`, `dump_pose_frame.py`, `dump_base_frame2.py`,
`compute_delta_pose.py`, `gen_delta_pose.py`, `compare_delta_pose.py`,
`export_deformed.py`, `parse_glb.py`, `render_pose_check.gd`, mais os
insumos `glb_body011.npz` (937 nós, 927 juntas, `pos_0` 27.161 v) e
`blend_body011.json` (927 ossos, frame 2). Método por pose: (1) medir o
frame neutro do ciclo (quadril `DEF-spine` mais próximo da média);
(2) dumpar o frame; (3) computar o delta
(`G = M_pose × inv(M_bake) × G_rest`, locais pais-primeiro, com `"scale"`);
(4) regenerar o `BASE_POSE` (177 ossos: 173 DEF + 4 não-DEF do peito);
(5) ajustar `BASE_PHASE` quando o frame base muda; (6) sintaxe
(`--check-only` exit 0); (7) render pelo palco real e OLHAR a imagem
(lado + frente + movimento 60 frames); (8) commit só do arquivo da pose +
push. O `pose_stage.gd` já tinha o suporte a escala (commit `123fa88`) e
não foi tocado. **Lição de invocação:** o render precisa rodar **SEM
`--headless` sob Xvfb** — com `--headless` o processo fica parado (o
renderizador vira "dummy" e a cena não avança); sem ele, o mesmo script
termina em ~10–15 s.

**Resultado geral: as 5 poses ficaram coerentes.** Em todas, a torção
sumiu (sem tubos horizontais de coxa nem vestido-bandeja), o corpo está
inteiro e a escala sobrevive ao `_drive_motion` (60 frames, `DEF-spine`
idêntico antes/depois). Nenhuma pose precisou ser deixada de fora.

### amazon — commit `e244d60`
- Frame neutro **686** (dist. 0,0039 da média; a base antiga 690 estava a
  0,1075 — longe do neutro). `BASE_PHASE` 0,5 → **0,3** (fase de 686 no
  ciclo 680–699).
- Delta: 177 ossos; desvio de escala máx. 0,875 (`DEF-spine.001`,
  SV [1,875, 1,81, 0,587]); 20 ossos com escala fora de [0,95, 1,05].
- Comparação NN (referência OBJ com 6.533 v — gaiola base sem SUBSURF,
  então os valores absolutos estão inflados pelo vão de tesselação; só a
  melhora relativa por osso vale): coxa 57→18 mm, pelve 44→12 mm, canela
  29→17 mm; mediana global 28,47→27,82 mm (dominada pelo vão de
  tesselação, não pelo erro de pose).
- **Visual: COERENTE.** Lado: amazona inclinada para a frente, rosto
  visível, casaco/vestido no lugar, pernas dobradas com sapatos. Frente:
  inclinada, perna dobrada com joelho à frente, braço estendido.
  Movimento: coerente noutra fase do ciclo. Antes (`amazon_t0.png`):
  massa destroçada com espinhos, membros espalhados, vestido como
  espinho branco. Melhora dramática e inequívoca.
- Imagens: `amazon_delta_side.png`, `amazon_delta_front.png`,
  `amazon_delta_motion.png`.

### ass — commit `6a7042d`
- Frame neutro 63 (dist. 0,0013) vs base atual 80 (dist. 0,0076) — a base
  80 **já era neutra** (7,6 mm da média); **mantido o frame 80 e o
  `BASE_PHASE` 0,5** (trocar por 63 ganharia 6 mm e mudaria a fase para
  0,075 sem necessidade).
- Delta: 177 ossos; desvio de escala máx. 1,068 (`DEF-spine.001`,
  SV [2,068, 1,946, 1,123]); 16 ossos com escala fora de [0,95, 1,05].
  `DEF-spine` com escala (1,717, 1,631, 1,614) no palco.
- Comparação NN (referência com SUBSURF forçado, 105.371 v — nível 2,
  mais densa que o GLB, então o vão de tesselação é pequeno): mediana
  16,29→**13,48 mm**, p90 81,56→52,01, máx. 484→106 mm; coxa 66→12 mm,
  pelve 44→18 mm, canela 12→11 mm; `DEF-spine` 32→37 mm (piorou
  levemente — resíduo de shear na cadeia da coluna, ver limites).
- **Visual: COERENTE.** Lado: figura curvada para a frente, pernas
  estendidas para trás com saltos, vestido fluindo atrás; corpo inteiro,
  sem tubos. Frente: cabeça baixa, braços para baixo, pernas dobradas.
  Movimento: coerente noutra fase. A escala 1,7× da coluna NÃO produz
  torso visivelmente esticado — o torso está proporcional.
- Imagens: `ass_delta_side.png`, `ass_delta_front.png`,
  `ass_delta_motion.png`.

### boner — commit `bce2ffa`
- Frame neutro **230** (dist. 0,0170; a base antiga 240 estava a 0,0636 —
  era o extremo oposto do ciclo, cos = −1). Frame 230 = fase **0,25**
  (cos = 0): os canais de movimento da `boner` são valores absolutos
  (`amp × cos`), não desvios — com a base no neutro, base+movimento
  reproduz o Blender exatamente nos canais do quadril; com a base 240, a
  composição ficava deslocada de −0,5× a amplitude o ciclo inteiro. Sem
  `BASE_PHASE` nesta pose (não existe); a correção veio só do frame.
- Delta: 177 ossos; desvio de escala máx. 0,221 (`DEF-upper_arm.L`) —
  o menor das 5 poses; 15 ossos com escala fora de [0,95, 1,05].
  `DEF-spine` com escala (1,086874, 1,073831, 1,073831) — **idêntica à
  da `ride`**: a escala da coluna é dominada pelo bake (frame 2), não
  pela pose — consistência do método.
- **Visual: COERENTE.** Lado: figura agachada de costas, casaco/vestido
  no lugar, pernas dobradas embaixo. Frente: inclinada para a frente,
  perna dobrada com joelho à frente e salto, braço estendido, cabelo
  fluindo. Movimento: coerente noutra fase. Postura de thrust traseiro
  como a da `ride` (quadril quase idêntico: rotX 13,94° vs 13,9°).
- Imagens: `boner_delta_side.png`, `boner_delta_front.png`,
  `boner_delta_motion.png`.

### blow — commit `b77ac07`
- Frame neutro: o quadril (`DEF-spine`) **não se move** no foco 630–690
  (y/z idênticos em todos os frames, dist. 0,0000) — o corpo está
  estático; só a mandíbula e a peça se movem. **Mantido o frame 660.**
- Delta: 177 ossos; desvio de escala máx. 0,568 (`breast.L.002`,
  SV [1,568, 1,421, 1,328]); 24 ossos com escala fora de [0,95, 1,05].
  `DEF-spine` com escala (1,184, 1,170, 1,170).
- **Visual: COERENTE.** Lado: ajoelhada, inclinada para a frente, cabeça
  baixa em direção ao chão, braços para a frente/baixo, vestido branco,
  casaco escuro. Frente: ajoelhada, pernas dobradas embaixo, braços para
  a frente, cabeça baixa. Postura oral ajoelhada como no render.
  Movimento: coerente (o rótulo passa a "fluido 100%" após 60 frames,
  como esperado).
- **O que falta (trabalho separado, NÃO feito aqui): os canais do corpo.**
  O `blow` ainda só move a mandíbula (~10° no `DEF-jaw`). O re-diagnóstico
  mediu 15 ossos se movendo localmente no foco — mão 68,5°,
  braço 55,6° / 37,1 mm, coluna 21,3°, peito 45,1 mm — que não têm canal
  nenhum no palco. O delta deixa a **postura base** coerente; o movimento
  do corpo durante o vaivém continua ausente. Também pré-existe a
  dupla contagem da mandíbula: a base em 660 já tem a boca ~8° aberta e
  o palco soma `jaw_angle_deg(660)` ≈ 8,1° por cima (≈16° no total em
  vez de ~8°) — mesmo defeito de composição existe na `boner`
  (resolvido lá pela base neutra) e precisa de um fix próprio
  (subtrair o valor da base nas funções de movimento).
- Imagens: `blow_delta_side.png`, `blow_delta_front.png`,
  `blow_delta_motion.png`.

### cum — commit `3612650`
- Corpo congelado no foco (ação da personagem termina em 775); **mantido
  o frame 760** (meio do foco 740–780).
- Delta: 177 ossos; desvio de escala máx. 0,574 (`DEF-thumb.02.R`,
  SV [1,574, 1,352, 1,349]); 25 ossos com escala fora de [0,95, 1,05].
  `DEF-spine` com escala (1,281, 1,249, 1,245).
- **Visual: COERENTE.** Lado: reclinada de costas, casaco/vestido no
  lugar, pernas dobradas com sapatos. Frente: reclinada/supina, rosto
  em perfil, braços para a frente, pernas dobradas com joelhos para
  cima, vestido branco. Postura reclinada/supina vaginal como no render.
  Sem movimento de osso (só fluido como estado, como projetado).
- Imagens: `cum_delta_side.png`, `cum_delta_front.png`,
  `cum_delta_motion.png`.

### Commits (cadeia completa, `rose/menu-v2`, remoto verificado)
- `123fa88` ride (tentativa 3) — confirmada no PC do Lucas.
- `e244d60` amazon — "Apply amazon base pose as delta over rest pose with per-bone scale".
- `6a7042d` ass — "Apply ass base pose as delta over rest pose with per-bone scale".
- `bce2ffa` boner — "Apply boner base pose as delta over rest pose with per-bone scale".
- `b77ac07` blow — "Apply blow base pose as delta over rest pose with per-bone scale".
- `3612650` cum — "Apply cum base pose as delta over rest pose with per-bone scale".
- HEAD remoto: `3612650dcc232cbac974ef6b44d82c877199ca6c`.

### Limites honestos
- Julgamento no PC/S25 ainda pendente para as 5 — o headless está
  correto em todas, mas só o Lucas no PC confirma (como fez com a `ride`).
- A mediana NN via locais (12–13 mm nas poses medidas) é pior que via
  matrizes completas (4,01 mm na `ride`): há perda de shear na
  composição local, concentrada nas extremidades (dedos, rosto). Se o
  visual no PC mostrar distorção residual, o próximo passo é investigar
  essa perda (ou bakear o shear na malha).
- A comparação NN por pose ficou ruidosa porque a malha de referência
  do Blender varia de resolução conforme o SUBSURF (gaiola 6,5k vs nível
  1 ~26k vs nível 2 105k); o visual (render pelo palco real) foi o
  critério decisivo em todas, como manda a regra do dono.
- Ficam para trabalho separado: canais do corpo do `blow` (braços/mãos),
  a dupla contagem da mandíbula do `blow` (e o equivalente genérico nas
  funções de movimento por frame), a roupa (o Lucas já disse que a roupa
  meio bugada na `ride` pode se resolver com a simulação de tecido).

## Correção do movimento e da cabeça da amazon (2026-12-09 ~17:35–19:00) — queixas do Lucas no PC

Queixas (Lucas, PC, 2026-12-09 17:33, depois da correção delta, HEAD
`3612650`): (1) o movimento das nádegas e dos peitos não aparece em
vários casos; (2) a `amazon` ficou estranha — a cabeça dela parece
esticar de tamanho.

### Queixa 2 — cabeça da amazon: CAUSA PROVADA E CORRIGIDA (commit `901c2a4`)

**Causa raiz (medida, não hipótese).** A decomposição da matriz local
delta por norma de coluna (`scale = |colunas de L|`, tentativa 3)
interpreta o *shear* da cadeia da coluna como escala anisotrópica.
A `amazon` (tronco fletido ~90°) é a única pose com shear forte na
cadeia — as demais têm escala quase uniforme (ride ~1,0; ass 1,7×
uniforme; blow 1,18; boner 1,09; cum 1,28) e por isso não distorcem.

Medido no palco real (`measure_motion.gd`, `PoseRegistry` →
`PoseStage`, fase neutra t=0,25), escala GLOBAL dos ossos (antes):
- `DEF-spine.006` (cabeça): **(1,207; 2,076; 1,010)** — estica 2,08× num eixo.
- `DEF-breast.L/R`: **(1,130; 2,292; 0,915)** — estica 2,29×.
- `DEF-eye.L`: (1,239; 1,032; 2,047); `DEF-chin`: (1,207; 1,563; 1,699).
- `DEF-spine.001`: (1,875; 0,587; 1,810); `DEF-spine.002`: (1,639; 0,870; 2,558).

A deformação ALVO (o que a malha precisa, `D = M_pose × inv(M_bake)`,
Blender f686 vs frame 2) é **rígida** nesses ossos: cabeça
(1,02; 1,02; 1,02), peitos (1,00; 1,00; 1,00), olhos ~1,03. Ou seja,
o palco injetava 2,1–2,4× de estiramento anisotrópico onde o alvo é
rígido. Confirmação no `analyze_head_stretch.py`: `D_stage` vs
`D_target` — cabeça alvo (1,02) vs palco (2,11; 1,19; 0,97);
`DEF-spine.003` alvo (1,00) vs palco (2,36; 1,14; 0,71).

**Por que a norma de coluna erra.** O local verdadeiro `L` da cadeia
tem shear (ex.: `DEF-spine.001` SV (1,456; 1,455; 0,472), det=1,000 —
cisalhamento puro, volume preservado; `DEF-spine.003` SV (2,023; 0,647;
0,638)). A norma de coluna transforma shear em escala. A decomposição
polar (SVD: rotação `U·Vt`, escala uniforme `det^(1/3)`) extrai a
rotação mais próxima e preserva só a mudança de volume — e reproduz o
alvo EXATAMENTE na cabeça: `DEF-spine.003` (1,00; 1,00; 1,00),
`DEF-spine.006` (1,02; 1,02; 1,02). Comparação das decomposições
(`test_decomp.py`, 177 ossos): erro de razão de escala (log) mediana
A (norma de coluna) 0,780 vs B (polar + uniforme) **0,000**; C (polar +
escala 1) 0,000. B foi escolhida (preserva o volume, det≠1 em
`DEF-spine.002/003`).

**Correção (commit `901c2a4`, só `hibana_amazon.gd`, 22 ossos).**
Regenerado o `BASE_POSE` da `amazon` com a decomposição B, com limiar:
só os 22 ossos cuja rotação/escala muda >0,01 foram reescritos (cadeia
da coluna `DEF-spine`…`DEF-spine.006`, coxas, canelas, pés, dedos,
antebraços, mãos, braços); os outros 155 mantêm os valores da tentativa
3. Ex.: `DEF-spine.001` local passa de escala (1,456; 0,472; 1,456)
para **(1,000; 1,000; 1,000)**; `DEF-spine.006` para (1,021; 1,021;
1,021) uniforme. `CHANNELS`, `BASE_PHASE` (0,3) e `sample()` intactos.

**Verificação (palco real, sonda + render).** Depois da correção,
escala global na fase neutra: cabeça (1,021; 1,021; 1,021), peitos
(1,000; 1,000; 1,000), olhos (1,021; 1,021; 1,021),
`DEF-spine.001` (1,258; 1,258; 1,258) uniforme. Render lado/frente
(`amazonB_t0.250_side/front.png`, `amazonB2_t0.250_*` — o arquivo com
limiar difere do B completo em 0,02% dos pixels, só antialiasing):
a cabeça está proporcional (menor, rosto compacto, sem o alongamento
vertical do `amazon_delta_side/front.png`), o tronco fica mais
inclinado para a frente (a pose "por cima" correta). A `ride` NÃO foi
tocada (confirmada no PC).

### Queixa 1 — movimento das nádegas/peitos: INVESTIGADO E MEDIDO (sem commit de canal)

Hipóteses testadas, nesta ordem:
- **(c) canais não rodam — REFUTADA.** Os canais rodam em todas as
  poses medidas. Amplitude GLOBAL da coluna (palco real, neutro →
  pico): amazon 116 mm (Blender 111 mm); ride −46 mm (Blender −46 mm,
  exato); boner peitos ~48 mm, nádegas ~30 mm; ass ciclo completo
  104 mm (coluna) / 105 mm (nádegas) / 49 mm (peitos).
- **(b) escala da base amortecendo — PARCIAL.** Na `amazon` a escala
  anisotrópica distorcia os quadros dos pais e, com eles, a composição
  do movimento; a correção B acima melhora a composição do movimento
  da `amazon` junto com a cabeça (pixel-diff neutro→pico 6,82% lado /
  7,43% frente — o movimento mais forte das poses medidas). Nas demais
  poses a escala é quase uniforme e não explica o amortecimento.
- **(a) composição base+offset — CONFIRMADA como causa de 2ª ordem.**
  Os canais estão CORRETOS no nível local do Blender: ride
  `DEF-ass.L` desvio local (0,7; −19,4; 4,6) mm = canal −19,4 mm em Y;
  `DEF-ass.R` +15,2 mm = canal +15,5 mm; coluna global ride coincide
  com o Blender (+13,4; −45,7; +4,2) vs (+12,1; −45,6; +4,3) mm.
  Mas o movimento RELATIVO (nádega − coluna) sai amortecido/desviado:
  ride (nádega−coluna) Godot (+11,4; +4,2; +0,9) mm vs Blender
  (−4,2; +28,6; −0,9) mm — o componente vertical do jiggle da nádega
  (29 mm) cai para ~4 mm. A origem: os offsets foram medidos no quadro
  do pai do Blender e são aplicados no quadro do pai delta (rotação e
  escala do bake-removal diferem), então o vetor do offset aponta para
  a direção errada no global. Corrigir exige re-derivar os offsets no
  quadro delta (re-ajuste dos canais) — não é um ajuste de amplitude.

**Casos medidos (pixel-diff neutro→pico, palco real):**
- amazon (B): 6,82% lado / 7,43% frente — visível.
- ride: 2,22% lado / 4,04% frente — presente, mas sutil de costas
  (peitos fora do enquadramento, nádegas cobertas pelo vestido).
- ass: 2,17% lado / 1,26% frente — o mais fraco; renders neutro vs
  pico quase idênticos. O ciclo completo tem 104 mm, mas o 2º pulso
  (fase 0,375) sai invertido no modelo: coluna global Y Godot 0,6692
  em t=0,625 vs 0,6837 na base, enquanto no Blender f75 (0,7142) é
  MAIOR que f80 (0,6986). O ajuste de Fourier de 2 harmônicos da `ass`
  tem resíduo de 36,5 mm na coluna (documentado no próprio arquivo) —
  o modelo não captura o 2º pulso.
- blow: **sem canais de corpo** — só a mandíbula move; o corpo fica
  estático no foco inteiro. É o caso mais claro de "movimento não
  aparece" e já estava listado como trabalho separado (15 ossos medidos:
  mão 68,5°, braço 55,6°/37,1 mm, coluna 21,3°, peito 45,1 mm).
- boner: movimento presente (peitos ~48 mm, nádegas ~30 mm).

**O que fica (trabalho separado, medido aqui):**
- Re-derivar os offsets de movimento no quadro delta (ou corrigir a
  composição no `_drive_motion`) para recuperar o jiggle relativo das
  nádegas/peitos na `ride`/`ass` — os canais em si estão certos.
- Re-ajustar o canal da `ass` (2º pulso invertido; resíduo 36,5 mm) —
  medido aqui com dumps f60–f100 (`assfit_f*.json`) e ajuste
  (`fit_ass_channels.py`): o movimento dominante da coluna é em Y
  (faixa 141 mm; harmônicos ~37 mm pico 0,902 e ~40 mm pico 0,434).
- Adicionar os canais de corpo do `blow` (15 ossos) — sem eles o corpo
  não se move.
- A roupa cobre nádegas/peitos na `ride`/`ass` e não acompanha o jiggle
  (vestido rígido); o movimento só fica plenamente visível com a roupa
  desligada ou com a simulação de tecido (prompt do Claude já criado).

### Ferramentas e arquivos desta correção (fora do repo do jogo)
- `delta-tools/measure_motion.gd` — sonda de amplitude/escala global
  pelo palco real (tempos arbitrários).
- `delta-tools/render_motion.gd` — render neutro vs pico pelo palco real.
- `delta-tools/compare_motion.py`, `analyze_head_stretch.py`,
  `test_decomp.py`, `regen_amazon_B.py`, `fit_ass_channels.py`.
- Dumps: `amazon_f686/690/692.json`, `ride_f231/238.json`,
  `ass_f80/75.json`, `assfit_f60..100.json`.
- Renders: `pose_render_check/amazonB_t0.250/0.417/0.500_*`,
  `amazonB2_t0.250_*`, `rideM_t0.417/0.708_*`, `assM_t0.833/0.625_*`.
- Backup da `amazon` anterior (norma de coluna):
  `delta-tools/hibana_amazon_A_colnorm.gd`.

### Commit desta correção
- `901c2a4` "Fix amazon head stretch via polar base-pose decomposition"
  — só `DynamicInteraction/game/poses/hibana_amazon.gd` (22 ossos),
  push para `origin rose/menu-v2`. Julgamento no PC do Lucas pendente
  (cabeça e movimento da `amazon`).

## Nádegas quadradas e cintura menor na `ass` (2026-12-09 ~18:05–19:30) — queixa do Lucas no PC, com print

Queixa (Lucas, PC, 2026-12-09 18:03, HEAD `901c2a4`, print
`image-dbc2d382.png`): na pose `ass` (e em outras), **as nádegas estão
quadradas** (blocos, sem o arredondamento dos renders), **a cintura
parece menor**, e **a personagem ficou diferente dos renders**.

### Reprodução (palco real, ângulo do print)

Renderizei a `ass` pelo caminho real do palco (`PoseRegistry` →
`PoseStage`), câmera traseira em close nas nádegas (mesmo ângulo do
print do Lucas), roupa ON e OFF (`render_rear_close.gd`):
- `ass_rear_rear_close.png` (roupa ON) e
  `ass_rear_rear_close_noclothes.png` (roupa OFF).
- **Reproduzido:** com roupa OFF as nádegas são dois blocos quadrados
  com faces planas e arestas vivas, cintura estreita — igual ao print do
  Lucas. Com roupa ON o vestido cobre parte, mas a forma quadrada
  continua visível nas bordas.
- **Hipótese (c) REFUTADA — não é a roupa.** Com a roupa OFF (toggle do
  palco) as nádegas continuam quadradas. O defeito está na malha do
  corpo (`body_011`), não no vestido.

### Referência Blender (mesmo ângulo, mesmo renderer)

Renderizei a malha deformada do Blender no frame 80
(`body011_ass80.obj`, 105.371 v) como malha estática no Godot, mesma
câmera (`render_obj_ref.gd`): `obj_ass80_rear_close.png`,
`obj_ass80_rear_full.png`.
- **O Blender tem as nádegas REDONDAS** no frame 80 — duas massas
  curvas com fenda, sem aresta viva entre topo e traseira.
- **Hipóteses (d) e (e) REFUTADAS:** o frame 80 está certo e a forma do
  GLB (bake do frame 2) está certa — a deformação no Godot é que
  diverge da referência.

### Medidas da forma (CPU-skinning × malha deformada do Blender, frame 80)

`measure_ass_shape.py` (regiões por peso > 0,25 no osso):

| Região | Blender f80 | Godot atual (A, `6a7042d`) |
|---|---|---|
| Cintura (DEF-spine.001/.002) largX / altY / profZ | 417,0 / 350,2 / 311,6 mm | 432,9 / 368,8 / 298,7 mm |
| Pelve (DEF-pelvis.L/R) largX / altY / profZ | 431,0 / 225,9 / 279,6 mm | **461,0 / 264,8 / 335,7 mm** |
| Coxa L (DEF-thigh.L) largX / altY / profZ | 259,0 / 273,0 / 452,1 mm | 294,2 / 292,1 / 482,8 mm |
| Pelve redondeza XZ (1,00 = quadrado; ~0,78 = redondo) | **0,76** | **0,69** |
| Coxa redondeza XZ | 0,70 | 0,65 |

- A região da pelve no Godot está **+30 mm em X (+7%), +39 mm em Y
  (+17%), +56 mm em Z (+20%)** e menos redonda (0,69 vs 0,76).
- A cintura no Godot é na verdade **mais larga** (+16 mm), não menor —
  a "cintura menor" é relativa: as massas do quadril/nádegas estão
  aumentadas e quadradas, então a cintura parece pinçada por comparação.
  É um problema de proporção quadril/cintura, não de cintura isolada.

### Causa: os ossos das nádegas estão EXATOS — o defeito é no skinning

**Os ossos que movem as nádegas estão certos (medido, não hipótese).**
Comparação posição global alvo (Blender, `M_pose × inv(M_bake) ×
G_rest`, centrado) × palco real, frame 80:

| Osso | erro de posição | erro de rotação |
|---|---|---|
| DEF-spine, DEF-spine.001 | **0,0 mm** | 0,00° / 0,12° |
| DEF-pelvis.L/R, DEF-ass.L/R, DEF-thigh.L/R | **0,0 mm** | 0,04° / 0,05° |
| DEF-spine.002 | 1,4 mm | 3,10° |
| DEF-spine.003 | **37,2 mm** | 5,22° |
| DEF-spine.004 | **82,1 mm** | 5,18° |
| DEF-spine.005 | **99,1 mm** | 5,22° |
| DEF-spine.006 (cabeça) | **117,7 mm** | 5,21° |
| DEF-breast.L/R | 79,7 / 85,3 mm | 5,22° / 5,21° |

- **DEF-ass.L/R têm PESO ZERO** — no GLB (`max_w = 0,00`, 0 vértices
  > 0,01) **e** no `.blend` (`hibana_ass.blend`, grupos `DEF-ass.L/R`
  vazios). São ossos mortos para o skinning; as nádegas são movidas
  por DEF-pelvis + DEF-thigh + cadeia DEF-spine. A escala 0,59 do
  `DEF-ass` no `BASE_POSE` não tem efeito nenhum na malha.
- O erro real está na **cadeia superior da coluna (.003 → .006) e nos
  peitos**: erro de rotação ~5,2° constante e deriva de posição
  37→118 mm ao longo da cadeia — o mesmo artefato de shear da
  decomposição por norma de coluna que causou a cabeça da `amazon`.
- **O defeito é GERAL, não só da `ass`** (razão SV alvo × palco):
  ride spine.003 1,00 × 1,21 / spine.006 1,00 × 1,21; boner 1,00 ×
  1,13; ass 1,00 × 1,84 (o pior); amazon-A 1,00 × 2,08 (a cabeça).
  A `ass` é o pior caso porque o tronco fletido gera mais shear.

### Tentativa de correção: decomposição polar (B) — TESTADA E REJEITADA

Apliquei o mesmo fix da `amazon` (decomposição polar + escala uniforme
`det^(1/3)`, `regen_ass_B.py`, 20 ossos) à `ass`. Com o dump certo
(`ass80.json`, com a translação da raiz — ver armadilha abaixo), a
cadeia .003+ passa a bater com o alvo (D 1,00 × 1,00) e a rotação
mediana cai de 5,21° para 1,88°. **Mas a malha como um todo fica MUITO
PIOR:**

| | A (colnorm, atual) | B (polar-uniforme) |
|---|---|---|
| NN mediana × Blender f80 | **13,48 mm** | **37,89 mm** |
| NN p90 | 52,01 mm | 86,34 mm |
| > 20 mm | 34,7% | 72,5% |
| > 50 mm | 10,7% | 40,5% |

- **Por quê:** a deformação alvo da `ass` tem shear REAL
  (DEF-spine.001 alvo 2,07/1,95/1,12; DEF-pelvis 1,75/1,61/1,60) —
  diferente da cabeça da `amazon`, cujo alvo era rígido (1,02). A
  polar descarta o shear e perde deformação real (spine.001 fica
  1,65 uniforme em vez de 2,07/1,95/1,12). O visual em close melhora
  só sutilmente e os números pioram drasticamente.
- **Decisão: B REVERTIDA, sem commit.** O arquivo `hibana_ass.gd`
  voltou ao estado `6a7042d` (`git checkout`). O backup da tentativa
  está em `delta-tools/hibana_ass_B.gd` (não commitar sem reavaliar).
- **Conclusão: NÃO HÁ fix por ajuste de pose para as nádegas
  quadradas.** Os dados da pose estão exatos; a distorção vem do
  skinning — pesos do GLB × grupos do `.blend` (pesos máximos do GLB
  sistematicamente inflados: pelve 1,00 vs 0,90; coluna 0,86 vs 0,70 —
  consistente com truncamento a 4 influências + renormalização na
  exportação) e/ou do shear residual que a API `set_bone_pose_*` não
  representa. O fix é no nível do GLB/exportação (preservar pesos,
  ou bakear o shear na malha), não no `BASE_POSE`.

### Armadilha encontrada (afeta a `amazon` já commitada!)

Os dumps de pose existem em **duas variantes**: `ass80.json` (do agente
do delta, **com** a translação da raiz: `(-0,783; -0,578; 0,015)`) e
`ass_f80.json` (do agente de movimento, com a raiz **zerada**). A
centragem do palco (`T = -t_root`) depende da raiz. O `regen_ass_B.py`
inicialmente usou o dump errado e gerou `DEF-spine` com pos
`(-0,776; -0,081; 0,643)` em vez de `(0,023; 0,510; 0,628)` — a
personagem inteira deslocada ~0,8 m. Corrigido usando `ass80.json`
(a pos do `DEF-spine` ficou idêntica à original).
- **O `regen_amazon_B.py` usou `amazon_f686.json`, que TAMBÉM tem a
  raiz zerada.** O commit `901c2a4` da `amazon` tem o mesmo defeito:
  `DEF-spine` pos `(-0,135; 0,039; 0,462)` em vez de
  `(0,127; -0,028; 0,425)` — **a personagem inteira deslocada ~0,26 m
  para o lado** (e −0,067 m em Z). O fix da cabeça está certo, mas o
  enquadramento está deslocado. **Próximo passo:** re-dumpar o frame
  686 do `hibana_amazon.blend` com a raiz preservada e regenerar a
  `amazon` B com o dump certo (mesmo procedimento desta seção).

### Ferramentas e arquivos desta análise (fora do repo do jogo)
- `delta-tools/render_rear_close.gd` — close traseiro pelo palco real,
  roupa ON/OFF.
- `delta-tools/render_obj_ref.gd` — referência Blender (OBJ) como malha
  estática, mesma câmera.
- `delta-tools/analyze_ass_buttocks.py` — SVs D_alvo × D_palco (cadeia
  pelve/nádegas).
- `delta-tools/measure_ass_shape.py` — larguras/alturas/redondeza por
  região, Godot × Blender.
- `delta-tools/compare_ass_AB.py` — NN Godot × Blender para dois
  arquivos de pose (A × B).
- `delta-tools/regen_ass_B.py` — regeneração polar da `ass` (rejeitada).
- `delta-tools/check_ass_weights.py` — grupos de vértices no `.blend`.
- `delta-tools/dump_blend_weights.py` — dump dos grupos do `.blend`.
- `delta-tools/hibana_ass_A_colnorm.gd` (backup da versão atual),
  `hibana_ass_B.gd` (tentativa rejeitada).
- Renders: `pose_render_check/ass_rear_rear_close*.png`,
  `ass_rear_rear_full*.png`, `assB_rear_rear_close*.png`,
  `obj_ass80_rear_close.png`, `obj_ass80_rear_full.png`.
- Dumps: `/tmp/ass_frame2.json` (frame 2 do `hibana_ass.blend` —
  idêntico ao do base: diff máx. 0,0000 em 927 ossos).

### O que fica (trabalho separado, medido aqui)
- **Nádegas quadradas / cintura:** fix no nível do GLB/exportação
  (pesos e/ou bake do shear na malha), não por ajuste de pose.
  Nenhum commit de pose resolve — a pose está exata.
- **Cadeia superior da coluna (.003 → .006) e peitos:** erro ~5,2° /
  37–118 mm em todas as poses (ride 1,21; boner 1,13; ass 1,84;
  amazon-A 2,08). A polar corrige onde o alvo é rígido e piora onde
  o alvo tem shear real — precisa de uma decomposição por osso (polar
  só onde o alvo é rígido; colnorm onde o alvo tem shear real), não
  de uma troca global.
- **Amazon B (`901c2a4`):** corrigir a centragem (personagem
  deslocada ~0,26 m) regenerando com o dump de raiz preservada.

### Correção da centragem da `amazon` — CONCLUÍDA (2026-12-09 ~18:25)

- **Causa provada:** o `dump_frames.py` sobrescreve a chave `"root"` com `arm.matrix_world` (identidade, pois o objeto armature está na origem nos dois arquivos) — apagando a matriz do **osso** `root`, que é a translação que a centragem (`T = -t_root`) precisa. No `hibana_amazon.blend` o osso `root` no frame 686 está em `(-0,257; 0,066; 0,037)`; no `hibana_ass.blend` em `(-0,783; -0,578; 0,015)` — idêntico ao `ass80.json` (o dump certo) e diferente do `ass_f80.json` (raiz zerada). **Regra: dumps para o método delta têm que vir do `dump_pose_frame.py` (que preserva o osso `root`), nunca do `dump_frames.py`.**
- **Fix:** re-dump do frame 686 com `dump_pose_frame.py` → `amazon_f686_root.json` (raiz `(-0,25714; 0,06562; 0,036779)`), regen B com o dump certo. **Só 1 osso mudou: `DEF-spine` pos `(-0,135; 0,039; 0,462)` → `(0,127; -0,028; 0,425)`** (exatamente o valor A, deslocamento de 0,262 m); rotação e escala idênticas ao B commitado em todos os 177 ossos — o fix da cabeça (polar, escala uniforme 1,258273) está intacto.
- **Render (palco real, `amazonC_*`):** cabeça proporcional, sem alongamento; personagem no lugar certo — centroide da silhueta na vista frontal x=472,6 (centro 480) vs x=393,4 no B deslocado; escala do `DEF-spine` sobrevive a 60 frames de motion.



### Ligação do lineart no palco — FEITA E VERIFICADA, COMMITADA (`cfc8fa6`) e depois SUBSTITUÍDA pelo lineart em tempo real (`4dc7f31`) (2026-12-09 ~18:50–19:30)

**Atualização (2026-12-09 19:04):** a ligação foi commitada como `cfc8fa6`
("Attach baked Hibana lineart in Menu V2 pose stage", push
`1d3c7ed..cfc8fa6`), só 1 arquivo, só o lineart (`pose_stage.gd`,
+10/−3 — os 3 hunks exatos), via plumbing (`hash-object` +
`update-index --cacheinfo`), sem tocar na árvore (que tinha o trabalho
do híbrido e do masculino). Verificação só com os hunks do lineart:
sintaxe exit 0; renders `base` e `ride` frontais — contorno preto
acompanha o corpo, sem figura em pé flutuante.

**Atualização (2026-12-09 19:11–19:30):** o Lucas mandou um print
(`image-571cf80f.png`) — na pose curvada, os traços bakados estão
deslocados/flutuando ao redor da cabeça/cabelo. Decisão dele: lineart
em tempo real, que desenha justamente a visão que o usuário está
vendo. O bake foi removido do palco no commit `4dc7f31` (ver a seção
seguinte); o GLB bakado e o `lineart_loader.gd` ficam no projeto (não
apagados), mas sem ligação no palco.

- **O que foi feito:** o `pose_stage.gd` passa a chamar
  `LineartLoader.attach_lineart(_model, _skeleton)` no `_setup`, logo
  depois do patch da pelve, com o gate que já existia na interface das
  poses: `if _pose.has_method("lineart_available") and
  _pose.lineart_available()`. Hibana retorna
  `ResourceLoader.exists(LINEART_PATH)` (true, o GLB existe); o
  masculino retorna `false` — o loader não é chamado para ele. Só
  `pose_stage.gd` foi tocado (preload + chamada + comentário de
  cabeçalho desatualizado). O `lineart_loader.gd` e o GLB não mudaram.
- **Verificação visual (palco real, `PoseRegistry` → `PoseStage`,
  Xvfb, sem `--headless`):** as 7 poses renderizadas — frente
  (`lineart_<pose>_front.png`), lado e motion. Em todas: o loader
  registra `skin remapped: 927 binds -> character skeleton (0
  missing)` e `lineart attached to Skeleton3D`. O contorno preto
  acompanha o corpo posado, sem a figura em pé flutuante e sem
  deslocamento. A `base` frontal (enquadramento cheio,
  `lineart_base_full_front.png`) é limpa: cabelo, rosto, braços,
  vestido e pernas contornados, igual ao probe do agente do lineart
  (`lineart_base3_front.png`). O render da `ride` pelo palco é
  idêntico ao probe (`lineart_ride4_front.png`) — mesma pose, mesmo
  contorno, mesmo aglomerado de traços na cabeça baixa. O motion da
  `ride` (60 frames) mostra o lineart seguindo o corpo em movimento,
  sem soltar.
- **Limites conhecidos (do bake, não da ligação):** o bake é frontal
  do frame 2 — de lado os traços ficam ~5 cm à frente da superfície
  (`stroke_depth_offset=0,05`): na vista lateral da `base`
  (`lineart_base_full_side.png`) a gaiola do contorno do rosto flutua
  à frente da face. Nas poses curvadas (ride/amazon/ass/boner/blow/
  cum) os traços do cabelo/cabeça ficam mais espalhados ao redor da
  cabeça baixa — igual no probe, é a dependência de pose do bake.
  Per-pose bake é trabalho separado, fora desta tarefa.
- **NÃO COMMITADO — motivo:** o `pose_stage.gd` da árvore contém
  trabalho NÃO commitado de outros dois agentes rodando em paralelo
  (o híbrido e o masculino nas poses): preload e setup do
  `hybrid_controller.gd`, `_load_male()` / `_load_penis()` e o uso de
  `_pose_skeleton` no `_apply_base_pose`. O diff vs HEAD é de 204
  inserções / 14 deleções, e só ~15 linhas são do lineart. Commitar o
  arquivo agora levaria o trabalho inacabado deles junto. Pior: o
  `hybrid_controller.gd` (novo, untracked) tem um erro estático real —
  usa `ActiveBodyScript.MASS_SEGMENTS` e `NECK_BONES`, mas essas
  constantes vivem no `character_profile.gd`, não no `active_body.gd`
  (que só lê `profile.MASS_SEGMENTS`) — por isso a compilação headless
  de scripts (`--headless --script`) falha com "Cannot find member
  MASS_SEGMENTS in base res://rig/active/active_body.gd". Os renders
  sob Xvfb funcionam (a cena carrega pelo cache do editor), mas o
  commit levaria um arquivo com erro de compilação. **Sequência
  recomendada:** deixar o híbrido e o masculino terminarem e
  commitarem o trabalho deles primeiro; depois commitar só a ligação
  do lineart por cima (ou cherry-pick só os hunks do lineart).
  Os hunks do lineart, exatos:
  - `const LineartLoaderScript := preload("res://ui/menu_v2/lineart_loader.gd")`
    (depois do preload do `PelvisPlaneLoaderScript`);
  - no `_setup`, depois de `PelvisPlaneLoaderScript.attach_pelvis_plane(_skeleton)`:
    o bloco com o comentário "Lineart (bake do GPencil...)" e o `if
    _pose.has_method("lineart_available") and _pose.lineart_available():
    LineartLoaderScript.attach_lineart(_model, _skeleton)`;
  - comentário de cabeçalho atualizado (peça ainda não mostrada no
    palco; lineart anexada quando a pose a tem).
- Ferramentas: `delta-tools/render_lineart_check.gd` (render frontal/
  lateral com o enquadramento do palco — a `render_pose_check.gd`
  corta a cabeça da `base` em pé) e `delta-tools/probe_male_stage.gd`
  (sonda de carga do masculino — não concluída por causa do erro do
  `hybrid_controller.gd`, ver acima; o gate `lineart_available() ==
  false` do masculino dispensa a chamada do loader, e o preload já
  foi provado pelos 7 renders da Hibana).
- Renders: `pose_render_check/lineart_<pose>_{side,front,motion}.png`
  (7 poses) + `lineart_base_full_{front,side}.png`.

### Lineart em tempo real (screen-space, profundidade) — COMMITADA (`4dc7f31`, 2026-12-09 ~19:11–19:30)

- **O que o Lucas pediu (19:11):** print `image-571cf80f.png` — a
  personagem agachada (pose curvada) com os traços bakados deslocados/
  flutuando, principalmente ao redor da cabeça/cabelo. Decisão dele:
  "precisamos de uma lineart que desenha justamente a visao que o
  usuario está vendo" — qualquer pose, qualquer ângulo de câmera. O
  bake por pose não resolveria: os traços seriam sempre da pose
  bakada, não da visão atual.
- **Pesquisa (antes de construir):** (a) **inverted hull** (godotshaders
  "Simple Inverted-Hull Outline", MIT Agentica; TinyLanternDev
  "Gap-free inverted-hull outlines in Godot 4"; supermatrix.studio
  guia de shader anime) — Next Pass, `unshaded, cull_front`, extrusão
  ao longo das normais; funciona em Forward+, Mobile e Compatibility;
  dá **só a silhueta**, sem linhas interiores; arestas duras racham
  nos cantos (exige normais suavizadas em CUSTOM0). (b) **detecção de
  borda em screen-space (profundidade + normal)** — shader do Roystan
  portado ao Godot (godotshaders "Post-Process Outline
  (Depth/Normal)", ERInteractive; roystan.net/articles/outline-shader):
  quad fullscreen com `hint_screen_texture`,
  `hint_normal_roughness_texture`, `hint_depth_texture`, Roberts cross;
  dá silhueta + dobras + interseções — o mais próximo do Line Art do
  Blender. **Mas `hint_normal_roughness_texture` é Forward+ only —
  erro de compilação em Mobile ou Compatibility** (skill
  scenario-godot-shaders, zachsimms.com). **O projeto usa
  Compatibility** (`renderer/rendering_method="gl_compatibility"` no
  `project.godot`) — o port completo do Roystan **não compila aqui**.
- **Abordagem escolhida: (b') detecção de borda em screen-space
  SÓ DE PROFUNDIDADE.** Roberts cross na profundidade linearizada
  (near/far da câmera do palco; branch `#if CURRENT_RENDERER ==
  RENDERER_COMPATIBILITY` — profundidade OpenGL 0=perto/1=longe,
  senão reverse-Z 1=perto/0=longe; `CLIP_SPACE_FAR` é −1,0 em
  Compatibility vs 0,0 em Forward+/Mobile). Calculada a cada frame a
  partir da imagem renderizada — desenha exatamente as bordas que o
  usuário vê: silhueta + oclusão/interseção. **Teto honesto:** dobras
  interiores onde a profundidade é contínua mas a normal vira NÃO são
  detectáveis em Compatibility via screen-space; a silhueta — o
  defeito do print do Lucas — é corrigida só com a profundidade.
  Espessura: `line_width_px = 1.5` (Roberts ±1,5 px → ~3 px, igual à
  espessura 3 do Line Art do Blender); `depth_threshold = 0.01` (1%
  da distância local ≈ 24 mm a 2,4 m).
- **Arquivos:** `ui/menu_v2/realtime_lineart.gdshader` (spatial,
  `unshaded, blend_mix, depth_draw_never, depth_test_disabled,
  cull_disabled, fog_disabled, shadows_disabled`; quad fullscreen em
  clip space; compõe preto sobre `SCREEN_TEXTURE`) e
  `ui/menu_v2/realtime_lineart.gd` (`class_name RealtimeLineart`,
  `static attach(camera: Camera3D)`: carrega o shader, copia near/far
  da câmera, QuadMesh 2×2, `extra_cull_margin = 16384.0` — sem ele o
  renderer descartaria o quad, que vive em clip space — filho da
  câmera). Padrão dos loaders (`PelvisPlaneLoader`/`LineartLoader`).
- **Ligação no palco:** `pose_stage.gd` — preload trocado
  (`LineartLoaderScript` → `RealtimeLineartScript`); o bloco do bake
  no `_setup` trocado por `RealtimeLineartScript.attach(_camera)`;
  comentário de cabeçalho atualizado. **O GLB bakado
  (`assets/hibana_lineart.glb`) e o `lineart_loader.gd` NÃO foram
  apagados** — ficam no projeto sem ligação no palco. O outline cobre
  tudo na viewport (Hibana, masculino, peça, patch), então não há
  gate `lineart_available()` — o método continua nas poses, sem uso.
- **Verificação visual (palco real, Xvfb, sem `--headless`,
  `delta-tools/render_rtlineart_check.gd` — frente, lado −X (ângulo do
  print do Lucas), lado +X, motion após 60 frames; renders em
  `pose_render_check/rtlineart_<pose>_{front,sideL,sideR,motion}.png`,
  todas OLHADAS):**
  - `base`: frente/lado/motion limpos — contorno ~2–3 px acompanha
    cabelo, rosto, braços, vestido, pernas, sapatos, sem deslocamento,
    sem gaiola flutuante. A vista lateral — pior caso do bakado (gaiola
    da face 5 cm à frente) — agora está exata sobre o corpo. Zoom 3×:
    linhas limpas na cabeça (frente e lado); no lado, uma franja escura
    onde fios finos de cabelo se sobrepõem ao rosto (muitas pequenas
    bordas de oclusão juntas — comportamento correto de borda de
    profundidade, lê-se como franja de cabelo).
  - `ride`: frente/lado/motion — contorno segue o corpo; sem gaiola
    ao redor da cabeça (comparar `lineart_ride_front.png` /
    `lineart_only_ride_front.png` do bake, que mostram a gaiola densa
    flutuando ao redor da cabeça). Motion: o contorno segue o corpo em
    outra fase do ciclo.
  - `amazon`, `ass`, `boner`, `blow`, `cum`: frente/lado/motion —
    contorno segue Hibana E o masculino, limpo, sem gaiola flutuante.
    Na `ass`, as faixas diagonais esticadas (geometria do trabalho do
    masculino, em andamento) são contornadas — correto, estão na
    viewport.
  - **Ressalva (não é defeito do lineart):** as poses em si estão em
    fluxo na árvore (integração do masculino + híbrido, não
    commitados) — `ride`/`amazon`/`ass`/`boner`/`blow`/`cum` aparecem
    diferentes dos renders verificados do bake (masculino presente,
    corpos em outras posições, geometria esticada). O lineart desenha
    corretamente o que está na viewport. **Blob escuro no topo-centro
    das vistas frontais** (todas as poses com o masculino; ausente na
    `base`, sem masculino): geometria 3D do trabalho do masculino em
    andamento, num ponto fixo do mundo — aparece também em
    `hidetest_nolineart.png` (sem lineart). O lineart o contorna
    corretamente; a correção do posicionamento é do agente do
    masculino.
- **Commit `4dc7f31`** ("Replace baked Hibana lineart with real-time
  screen-space depth outline", push `875c585..4dc7f31`, remoto
  `4dc7f31a1072ae5f09e7909bddd90ca1bde64ca9`). Só 3 arquivos, só o
  lineart: `ui/menu_v2/realtime_lineart.gdshader` (novo),
  `ui/menu_v2/realtime_lineart.gd` (novo), `ui/menu_v2/pose_stage.gd`
  (+14/−9 — os 3 hunks exatos). O pai é `875c585` (commit da pelve do
  outro agente, que NÃO tocou o `pose_stage.gd` — diff vazio nesse
  arquivo, então a reconstrução a partir de `cfc8fa6` não clobberou
  nada). O `pose_stage.gd` foi reconstruído a partir do HEAD + os 3
  hunks e stageado via plumbing (`hash-object` + `update-index
  --cacheinfo`), sem tocar no arquivo da árvore — o trabalho do
  híbrido e do masculino continua intacto e não commitado. Os renders
  usaram a árvore (mesma fiação do lineart); o arquivo commitado difere
  da árvore só pelo trabalho dos outros agentes.
- **Limites conhecidos:** (1) sem dobras interiores (só profundidade
  — ver o teto acima); (2) franja de ruído em cabelo fino de lado
  (bordas de oclusão legítimas, próximas demais); (3) espessura 1,5
  mantida — subir para 2,0 pioraria a franja; (4) `lineart_available()`
  nas poses ficou sem uso (não removido — fora do escopo).

## Movimento estranho da `boner` — DIAGNOSTICADO (2026-12-09 ~19:30–23:00) — queixa do Lucas no PC

**Queixa (Lucas, 2026-12-09 19:28):** "cum e blow estao paradas e boner faz um movimento estranho, é essa a intenção mesmo?"

**Resposta curta:** não, não é a intenção. A `cum` parada **é** a intenção (corpo congelado no source, só o fluido anima, três ondas). O `blow` só tem mandíbula porque os canais de corpo estavam faltando (o agente de movimento adicionou em `d3c0d82`). A `boner` tem um **bug provado** — os eixos de subida/profundidade estão **trocados** no `_set_hips` — mais uma limitação (só a `DEF-spine` é movida, como pêndulo rígido). O movimento pretendido (Blender) é um balanço diagonal forte: pelve sobe e balança para o lado; o que o Godot faz é uma investida horizontal com um balancinho vertical.

### O que se vê no palco (renders, caminho real `PoseRegistry` → `PoseStage`, Xvfb, sem `--headless`)

- A personagem está agachada, tronco dobrado para a frente, cabeça baixa (de costas para +X). O ciclo é de 40 frames (0,6 Hz), pico no frame 220, vale no 240, neutro no 230.
- **De frente (perfil esquerdo):** pico e vale parecem quase a mesma pose — a cabeça desce/sobe um pouco e a perna/vestido mudam levemente. O movimento de frente é quase invisível, porque ele está todo no eixo Z (profundidade, que a câmera frontal não vê).
- **De lado (por trás):** a personagem balança para frente/trás como um bloco rígido — o tronco inteiro (cabeça incluída) vai e volta horizontalmente, enquanto a pelve quase não sobe.
- Pixel-diff pico→vale: lado 4,42% dos pixels mudam >10 (3,15% >40); frente 7,52% >10 (5,61% >40). O movimento existe e é visível — mas é o movimento errado.
- Imagens: `pose_render_check/boner_diag_t0.833_side.png` (pico), `boner_diag_t1.667_side.png` (vale), `boner_diag_t0.833_front.png`, `boner_diag_t1.667_front.png`, `boner_diag_t1.250_*.png` (neutro).

### Números: Godot vs Blender (mesmo tempo do ciclo, coordenadas Godot, mm)

**Canal-fonte (osso de controle `hips` no `hibana_boner.blend`, local):** locZ ±30,65 mm (vertical), locY ±6,3 mm (para frente), locX ∓2 mm; rotX ±6,97° (faixa 13,94°). Período 40 frames, pico f220, vale f240, neutro f230. Cíclico (f200=f240, f210=f250, f220=f260). Os três canais são cossenos em fase.

**`DEF-spine` global, neutro (f230) → pico (f220):**

| | X (lateral) | Y (vertical) | Z (frente/trás) |
|---|---|---|---|
| Blender | −15,1 | **+44,0** | −5,1 |
| Godot (palco) | 0 | **+6,3** | **−30,6** |

**`DEF-spine` global, vale (f240) → pico (f220):**

| | X (lateral) | Y (vertical) | Z (frente/trás) |
|---|---|---|---|
| Blender | −91,7 | **+127,7** | −9,3 |
| Godot (palco) | 0 | **+12,6** | **−61,3** |

**Cabeça (`DEF-spine.006`) global, vale → pico:**

| | X (lateral) | Y (vertical) | Z (frente/trás) |
|---|---|---|---|
| Blender | **−167,9** | −29,2 | +1,2 |
| Godot (palco) | −64 | **−117** | −46 |

**Outros ossos no Blender, vale → pico (não existem no Godot — seguem passivamente):** peito `DEF-breast.L` (−156,9; +15,7; −1,4); nádega `DEF-ass.L` (−75,8; +96,9; −11,5); mandíbula `DEF-jaw` (−152,7; −26,9; +1,8).

**Fase: CORRETA.** Pico no f220 e vale no f240 nos dois. O ciclo não está defasado.

### Causa 1 (principal, provada): eixos trocados no `_set_hips`

`pose_stage.gd:509-516` (idêntico no HEAD e na árvore):

```gdscript
func _set_hips(pitch_rad: float, rise_m: float, depth_m: float) -> void:
    var base: Dictionary = _base_of("DEF-spine")
    _pose_skeleton.set_bone_pose_rotation(idx, base["rot"] * Quaternion(Vector3.RIGHT, pitch_rad))
    _pose_skeleton.set_bone_pose_position(idx, base["pos"] + Vector3(0.0, rise_m, depth_m))
```

`set_bone_pose_position` posiciona no quadro local do **pai** (`root`), e o `root` carrega a conversão de −90° em X. Medido na sonda: **local Y = mundo −Z (horizontal)** e **local Z = mundo +Y (vertical)**. A convenção da `ride` prova: o componente grande dela (`amp_pos.z = 0,05132`, do locZ 51,2 mm) está no Z local — que é o vertical.

Ou seja, o código põe `rise` (o locZ de 61,3 mm, que é vertical) no Y local → vira horizontal; e põe `depth` (o locY de 12,6 mm, que é horizontal) no Z local → vira vertical. **Os 61,3 mm vão para frente/trás e os 12,6 mm vão para cima/baixo — exatamente o inverso do pretendido.** O comentário na linha 475 (`# Boner: quadril (pitch em rotX, subida em Y, profundidade em Z)`) registra a suposição errada: trata o quadro local como se fosse o quadro do mundo.

Os comentários do próprio `hibana_boner.gd` estão certos ("Blender Z (altura) -> Godot Y", "Blender Y (profundidade) -> Godot Z") — quem inverte é o `_set_hips`.

### Causa 2 (limitação, não bug de eixo): só a `DEF-spine` é movida, como pêndulo rígido

No Blender, a `DEF-spine` tem local zero e o `root` é estático — o movimento dela vem por **constraint do osso de controle `hips`** (rig Rigify: o DEF segue o controle). A rotação do `hips` (±6,97°) balança a `DEF-spine`, que está ~0,26 m deslocada da origem do `hips` — isso amplifica o vertical (de ±30,7 mm do canal para +44 mm neutro→pico na `DEF-spine`) e produz o balanço lateral (−92 mm vale→pico na pelve, −168 mm na cabeça).

No palco, a rotação é aplicada **na própria `DEF-spine`, no lugar** — ela gira mas a origem dela não se desloca pela rotação. Consequências medidas:

- **Vertical da pelve 10× menor:** +12,6 mm vale→pico no Godot vs +127,7 mm no Blender (mesmo depois do fix da troca, serão +61,3 mm — ~70% do Blender — porque falta a amplificação rotacional).
- **Balanço lateral inexistente:** 0 mm no Godot vs −91,7 mm (pelve) e −167,9 mm (cabeça) no Blender. O `HIPS_LOCX_RANGE_MM` (4,1 mm) está definido mas **nunca é usado** — não há função `hips_lateral_mm` nem parâmetro lateral no `_set_hips`.
- **Cabeça como pêndulo:** a rotação de ±6,97° na `DEF-spine` balança a cadeia inteira (cabeça a ~0,6 m) como alavanca rígida: −117 mm vertical vale→pico no Godot vs −29,2 mm no Blender (4× maior), e −46 mm em Z vs +1,2 mm no Blender (espúrio). No Blender a coluna **flexiona** (cada vértebra tem seu movimento via constraint): a pelve sobe 128 mm enquanto a cabeça **desce** só 29 mm e balança 168 mm para o lado.

Isto **não** é o problema geral de composição delta da `ride`/`ass` (offsets medidos no quadro do pai do Blender, aplicados no quadro do pai delta). A base da `boner` é neutra (frame 230, canais absolutos, cos=0 na base) e a fase está certa. É um bug de eixo próprio + a limitação de mover um só osso.

### Fix proposto (não commitado — aguardar confirmação do dono)

**Fix imediato e seguro (1 linha, só a `boner` via `_set_hips`):** em `pose_stage.gd:516`, trocar

```gdscript
base["pos"] + Vector3(0.0, rise_m, depth_m)
```

por

```gdscript
base["pos"] + Vector3(0.0, depth_m, rise_m)
```

Isto põe o `rise` (61,3 mm) no Z local (= mundo +Y, vertical) e o `depth` (12,6 mm) no Y local (= mundo −Z, horizontal), como os comentários da pose e a convenção da `ride` pedem. **Os dois sinais foram verificados corretos com a troca pura (sem negação):** no pico (f220), `rise_m` = +30,65 mm → mundo Y +30,65 mm (Blender: locZ no máximo, para cima ✓); `depth_m` = +6,3 mm → mundo Z −6,3 mm (Blender: locY no máximo, para frente = Godot −Z ✓). Resultado esperado após o fix, `DEF-spine` neutro→pico: (0; +30,65; −6,3) mm — vertical 30,65 mm (Blender 44 mm, ~70%) e horizontal −6,3 mm (Blender −5,1 mm, certo). **Re-renderizar e re-medir depois do fix** — o pêndulo da cabeça continua (menor em Z, ainda errado em Y). Corrigir também o comentário da linha 475.

**Follow-up maior (não para este commit):** re-derivar os canais da `boner` no quadro delta como o agente de movimento fez para `ride`/`ass`/`blow` — mover a `DEF-spine` **e** a cadeia da coluna (`DEF-spine.002`–`.006`) com canais próprios medidos, mais o lateral X, para a pelve chegar aos +44 mm verticais e −15 mm laterais (neutro→pico) e a cabeça parar de balançar como pêndulo. Aplicar também o `locX`. O balanço da haste (`Bone` 51,71°, `Bone.002` 37,40°, `Bone.001` 25,98° — canais existem em `hibana_boner.gd` mas não são aplicados no palco, porque a peça ainda não está no palco — trabalho do híbrido).

### Ferramentas e arquivos deste diagnóstico (fora do repo do jogo)

- Sonda: `delta-tools/measure_motion.gd` (7 tempos, saída em `/tmp/boner_probe2.log`); cópia limpa do HEAD `4dc7f31` em `boner_diag/` (410 MB, `git archive` + cache `.godot` + 4 texturas `hibana_emit_*.png` — sem elas o `hibana.glb` não carrega; a primeira sonda travou ~11 min por falta delas).
- Renders: `delta-tools/render_motion.gd` (`boner` 0.8333/1.25/1.6667) → `pose_render_check/boner_diag_*.png`.
- Dumps do Blender: `delta-tools/dump_boner_motion.py` (frames 200–260 passo 10, `hips` + `DEF-spine` + seguidores, espaço do mundo) → `delta-tools/boner_motion_blender.json`; `delta-tools/dump_boner_root.py` (`root` + cadeia da `DEF-spine`) → `delta-tools/boner_root_blender.json`. Blend: `blender-models/hibana_boner.blend` (252 MB), ação `kat.001`.
- **Não commitado, não tocado:** `cum`, `blow`, poses, `project.godot`, `pose_registry.gd`, lineart, pelve, peça, trabalho não commitado dos outros agentes (híbrido, masculino, movimento, método bind, lineart tempo real, tecido). Nenhuma suíte de testes rodada.
