# Harness render malha limpa Hibana (2026-12-15)

Scratch apenas, sem commit/push. Um comando quando o GLB limpo existir:

```bash
cd ~/workspace/scratch/malha-limpa-2026-12-15/harness && ./render.sh base
# 8 poses: ./render.sh todas   |   controle: ./render.sh base ambas atual
```

`render.sh` auto: usa `../export/hibana_limpa.glb` se existir (rótulo
`limpa`), senão GLB atual ce3b786 como controle (rótulo
`controle-ce3b786-semcorretivo`). Saídas `folha_<rótulo>_jogo/`,
`folha_<rótulo>_forma/` (5 vistas/pose: posterior/perfil/tresquartos/
frontal/zpost, 640×800) + montagem `folha_<rótulo>_base_blender-jogo-forma.png`
(base: Blender Eevee prova-v1 | jogo | forma) ou `folha_<rótulo>_poses.png`.

## Base verificada

- Remoto `rose/menu-v2` = `ce3b786aad950f3b688bcfd9efe4d1aef17035e7`
  (ls-remote, sem clone); objeto local idêntico.
- Worktree sparse detached `wt/` nesse commit, só `DynamicInteraction/`
  (+ arquivos raiz do cone), 412 MB, repo comum
  `rose-1.4.10/phase-2-1-2/proj-5802/.git`.
- GLB atual: `assets/hibana.glb` 16.204.268 bytes, sha256
  `348dce878072dfc9d307c08ee9d7577b00dd6b7c4c31bbb266624365a09101ea`
  (difere do `799d8380…` de 2f86350: bake da fonte nadegas7 92567fa).
- Godot 4.7.2 xvfb, um por vez: flock `/tmp/godot.lock` + mkdir
  `~/workspace/scratch/.godot-render.lock` (intertrava com nadegas6/7/prova).

## Corretivos desligados — exatamente o quê e como

Patch scratch `desligar_corretivos.patch`, aplicado **só na wt/**
(`pose_stage.gd`, 5 chamadas comentadas com marcador `LIMPA-OFF`,
reaplicado pelo render.sh se faltar; código do jogo fora da wt intacto):

1. `_apply_amazon_buttock_fix()` — `buttock_corrective_<pose>.json` +
   `amazon_buttock_corrective.json`
2. `_apply_buttock_clothes_fix()` — `buttock_corrective_<pose>_clothes.json`
3. `_apply_hair_front_fix()` — `hair_front_corrective_<pose>.json`
4. `ButtockRoundnessScript.apply_to_model(...)` — `buttock_roundness.gd`
5. `ButtockFlexionScript.apply_to_model(...)` — `buttock_flexion.gd`
   (+ cinto `ButtockFlexion.enabled=false` no `render_limpa.gd`)

`_apply_chest_fix()` já estava comentado em ce3b786 (linha 443) — nada a
fazer, `chest_corrective_*.json` não aplica. Prova nos logs: grep de
`buttock fix|hair front|chest fix|ButtockRoundness|ButtockFlexion` = vazio.

Mantidos de propósito: cola ORG=DEF do rosto (chamada explícita no
render, motion OFF não roda `_drive_motion`; log `LIMPA cola ORG=DEF
aplicada`), `_apply_appearance_fixes` (albedo/sapatos/dedos, não é
corretivo de malha), guarda-roupa (roupa oculta na folha), lineart do jogo.
Sem roupa de verdade: oculta `body_006/009/010`, `dress_001`,
`panties_001` (+ variantes dress_/panties_), masculino, peça, UI,
affordances, fluido, PelvisPlane. Forma = sem cabelo + luz lateral de
volume, mesmas câmeras do nadegas6. Motion OFF, postura base.

Troca de GLB: render.sh copia o limpo sobre `wt/.../assets/hibana.glb`
(sha em `glb-usado.sha256`), stamp de import por hash força reimport.
Restaurar wt: `git -C wt checkout -- DynamicInteraction/game/ui/menu_v2/pose_stage.gd DynamicInteraction/game/assets/hibana.glb`.

## Prova executada (export ainda não existia)

`export/hibana_limpa.glb` ausente às 00:17 BRT → controle ce3b786 sem
corretivos, base jogo+forma, 10 PNG + folha montada e **olhada**:

`folha_controle-ce3b786-semcorretivo_base_blender-jogo-forma.png`

Defeitos lidos no controle (o que os corretivos mascaravam / a malha
velha é sem eles — alvo do que a limpa tem de não repetir):
- Cabelo explodido em lâminas/farpas laterais (jogo posterior/perfil/
  tresquartos/zpost): é o `hair_front_corrective` desligado revelando a
  mecha crua; forma sem cabelo lê limpa.
- Posterior/zpost: nádega massa única fundida, sulco central estreito e
  profundo até o períneo, prateleira no topo do quadril, cintura
  pinçada, painel de coxa reto — silhueta "saia" vs Blender liso.
- Forma: bandas escuras de sombreamento na dobra nádega×coxa e laterais.
- Perfil: barriga projetada, nádega pontuda; frontal: quadril de topo
  reto, coxas retas, seios separados.
- Blender base f2 é pose de trabalho (braços abertos), câmera não
  equivalente — coluna prova forma da fonte, não igualdade de pose.
  V30 sem equivalente direto nesta câmera/pose.

Quando `export/hibana_limpa.glb` aparecer: `./render.sh base` gera
`folha_limpa_jogo/forma` + montagem Blender|jogo|forma direto.
