# Bake do desenho da pelve — patch skinned (rig + deformação): BLOQUEADO, NÃO COMMITAR

Data: 2026-12-10 (sessão do subagente do bake da pelve). HEAD `f483e6f`, branch `rose/menu-v2`.
Nenhum commit feito. O loader foi revertido para o patch rígido (comportamento atual, funcionando).
O JSON e o loader com o caminho skinned estão preservados aqui para trabalho futuro
(ver "Artefatos" no fim).

## Veredito

O patch skinned (desenho da pelve deformado pelo rig) foi construído e integrado,
mas **NÃO passa na verificação visual**: na `ride` ele renderiza como fragmentos
espalhados, enquanto o patch rígido atual renderiza como um decal coeso.
Por isso o caminho skinned **não foi commitado nem empurrado** e o loader foi
revertido para o rígido. O desenho continua vindo da fonte (Plane.001/pussy),
nada foi inventado.

## O que foi provado (não refazer)

- **Coordenadas / escala:** a conversão Blender→Godot para posições de malha é só
  a matriz C `(x,y,z)→(x,z,−y)`, sem escala (altura do corpo: Blender frame 2
  1,4743 m vs GLB 1,478 m, razão 1,0025). O fator 1,0205 é só do delta de pose,
  não de vértice.
- **GLB export OOM:** exportar o patch skinned pelo Blender estoura os 6 GB
  (duas vezes, exit 137) — por isso o caminho passou a ser 100% Godot-side.
- **Posições de bind (rest) — CORRETAS:** patch avaliado no Blender em REST
  (Subdivision em nível de render: ride 2, amazon 3, cum 3), convertido por C.
  Distância NN à pele do jogo: ride média 2,04 cm (mediana 1,70, p90 4,10, máx
  6,34); amazon 2,03 cm; cum 1,79 cm. É o gap conhecido do decal (~2–3 cm).
- **Transferência de pesos — CORRETA numericamente:** nearest-vertex a partir da
  própria malha do jogo (body.011, 27.161 verts). Índices JOINTS_0 do GLB batem
  1:1 com os BONES do Godot (verificado no vértice mais próximo do quadril:
  `[3,2,309,306]` = DEF-spine.002/.001, DEF-breast.R/L, pesos idênticos).
  Ossos dominantes do patch: DEF-pelvis.R/L, DEF-spine, DEF-spine.001.
  Suavização K=8 (inverso da distância) também foi testada — não resolveu.
- **Índices de osso:** Skeleton3D (927 ossos) e Skin (927 binds) têm a mesma
  ordem; `get_bind_bone()` = −1 em todos (o renderer usa o índice direto).
  DEF-pelvis.R/L têm a MESMA origem que DEF-spine (rest e posed) — são
  coincidentes com DEF-spine, não separam.
- **Malha construída — COERENTE no bind:** ArrayMesh por material (ride 3
  superfícies; surf0 379 verts). Arestas: média 3–5 mm, máx 13,2 mm, zero
  arestas > 5 cm. O patch tem 12 componentes desconexas no source (ride) —
  é a estrutura da fonte, não bug do builder.
- **Skinning no rest = identidade:** render do patch skinned no rest é idêntico
  ao render estático (sem skin). O problema só aparece com a pose aplicada.

## O defeito (o que falha)

Na `ride` (quadro base), o patch skinned isolado (só ele visível) renderiza como
fragmentos espalhados ao redor da pelve, enquanto o patch rígido isolado, da
mesma câmera, renderiza como um decal curvo coeso (~100 px). O mesmo acontece
com pesos suavizados (K=8) e com peso 100% num único osso (DEF-spine) — ou seja,
**não é a mistura de pesos**. O patch fica perto da pelve (não a 1,65 m — o
cálculo manual de LBS que deu 1,65 m está errado; o renderer mostra o patch
perto de DEF-spine), mas rasgado/expandido em relação ao rígido.

Renders (em `pose_render_check/`):
- `ride_patch_only_rigid_rear/side.png` — rígido coeso (referência).
- `ride_patch_only_rear/side.png` — skinned fragmentado (atual, com pesos
  suavizados; igual com pesos 100% DEF-spine).
- `patch_restskin_rear/below.png` — skinned no rest = estático (OK).
- `ride_cmp_skinned.png` / `ride_cmp_rigid.png` — vista com corpo, roupa OFF;
  o patch não é distinguível (ocluído na fenda) nas duas.

## Causa provável (não provada)

Inconsistência de referencial entre o bind do patch e o bind do jogo:
- O rest do esqueleto no GLB **não é** o rest do Blender: DEF-spine rest no
  GLB (0; 1,0144; −0,0556) vs cabeça do DEF-spine no rest do Blender
  convertido (0; 1,0621; −0,0532) — **4,8 cm de diferença em altura**.
- O patch foi bakado no rest do Blender; a pele do jogo é a forma do frame 2
  (arquivo base) e o Skin usa o rest do GLB. Com a transformação grande da
  `ride` (pelve desce ~0,7 m, pernas abrem), essa diferença de referencial
  distorce o patch.
- DEF-spine.001 tem escala não-uniforme na pose (1,175; 0,913; 1,167);
  DEF-spine (1,087; 1,074; 1,074). Não é, sozinha, a causa (o teste de osso
  único também fragmenta).

## O que desbloquearia

1. **Medir e corrigir o referencial:** determinar por que o rest do GLB difere
   4,8 cm do rest do Blender (bake `e800a7d`? frame 2 vs rest? escala do
   export?) e bakear as posições de bind do patch **no mesmo referencial do
   Skin do jogo** (ou aplicar a correção medida — offset/escala — às posições
   de bind). Verificação: o patch skinned no rest deve coincidir com o patch
   rígido posicionado por T no quadro base, a < 5 mm.
2. **Alternativa (se 1 falhar):** em vez de transferir pesos da pele, pesar o
   patch analiticamente pelos ossos da pelve/coluna com falloff suave pela
   posição do próprio patch (sem depender do nearest-vertex na fenda), e
   validar o mesmo critério (< 5 mm vs rígido no quadro base + sem rasgo
   no ciclo).
3. **Sem isso, não trocar o rígido:** o rígido está verificado (T constante a
   ~4 mm no ciclo da ride) e é o comportamento atual.

## Artefatos (preservados, fora do jogo)

- `~/workspace/rose-1.4.10/phase-2-2/pelvis_patch_skinned_smoothed.json`
  (766.837 bytes) — posições de bind + triângulos + materiais + joints/weights
  (K=8 suavizado) para ride (854 v), amazon (2125 v), cum (1665 v).
- `~/workspace/rose-1.4.10/phase-2-2/pelvis_plane_loader_skinned.gd.bak`
  — o loader com o caminho skinned (`attach_pelvis_patch_skinned`,
  `_build_skinned_patch_mesh`, `_find_body_skin`, `_patch_materials`).
- Scripts em `~/workspace/rose-1.4.10/phase-2-2/delta-tools/`:
  `probe_skinned_pelvis.gd`, `render_pelvis_skinned_check.gd`,
  `check_pelvis_skinned_num.gd`, `render_pelvis_patch_only.gd`,
  `render_patch_static.gd`, `render_patch_rest_skin.gd`,
  `render_pelvis_cmp.gd`, `check_built_mesh.gd`, `check_bone_map.gd`,
  `check_spine_scale.gd`, `render_patch_rigid_mine.gd`.
- Scripts Blender em `/tmp/` (não persistentes): `patch_rest2.py` (bind em
  REST, Subdivision nível de render), `weight_transfer.py`,
  `weight_smooth.py`, `patch_loc.py`, `patch_mod.py`, `body_h.py`.

## Estado do jogo

- `pelvis_plane_loader.gd` revertido para o HEAD (só patch rígido; zero
  referências a skinned). `pelvis_patch_skinned.json` removido de
  `DynamicInteraction/game/assets/`. Nenhum outro arquivo do jogo foi tocado
  por este agente. Nenhum commit, nenhum push.
