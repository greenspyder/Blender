# Reshape das nádegas por pose, Blender-first (GLB) — Corpo Redondo, agente 1

**Data:** 2026-12-10 ~09:00–13:05 (America/Sao_Paulo). **Tema:** Fidelidade V30.
**Base:** `rose/menu-v2`, worktree limpa
`~/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-reshape-pose/`,
detached `c1e5cd9`, rebasado sobre `12a75ce` (ride engagement) antes de commitar.
**Commit:** `2fd5d1d` — "Round Hibana buttocks in GLB (Fidelidade V30)",
**PUSHED** (remoto `12a75ce..2fd5d1d`). 1 arquivo: `DynamicInteraction/game/assets/hibana.glb`.

## 1. Veredito

**O reshape v5 está provado e commitado.** Na pior pose (`base`, a que lia
quadrada no V-VAL-21) as nádegas agora leem como globos redondos distintos
— equador +14 mm de cada lado, traseira +16 mm, razão bochecha/coxa
1,11 → 1,21 — com P-1 preservado em 0,50/0,50, períneo intacto (0,00 mm),
fenda preservada e nenhuma regressão nas outras 6 poses (números + renders
`base`/`ass`/`amazon` antes/depois). Não é o V30 f_077 pleno (os globos lá
são maiores), mas é um passo visível e limpo na direção certa, sem quebrar
nada — e o método (campo paramétrico + medição por pose) fica para o
próximo agente continuar, se o dono quiser mais.

## 2. Diagnóstico (medido, não herdado)

- **P-1 já estava cumprido na Hibana:** cada nádega = 0,50/0,50 do quadril
  na `base` (métrica geométrica, §4). O defeito NÃO é largura — é forma.
- **A bochecha é mais comprida que larga:** cada bochecha tem ~231 mm de
  largura e ~300 mm de altura (y 0,70–1,00); o contorno lateral é quase um
  arco contínuo joelho(155) → coxa(207) → equador(231) → cintura(141) e a
  bochecha só ultrapassa a coxa em 24 mm (razão 1,12). Por isso lê como
  coluna vertical, não como globo (V30 f_077: globos compactos, bem mais
  largos que a coxa, vinco inferior marcado, face traseira convexa).
- **A métrica do quadro da coluna (agente 1) é cega a este fix:** a massa
  da bochecha tem peso dominante nas coxas (`DEF-thigh.L/R.001`), não na
  pelve — a região `DEF-pelvis.L/R, peso > 0,25` é só o alto da nádega /
  lombar. A redondeza XY dela (0,647 na `base`) não se move com o reshape
  do equador; a métrica certa para forma é a silhueta do corpo inferior
  em quadro de jogo (`silhouette2.py`) + renders.
- **Atenção, armadilha de quadro (achado novo):** a frente da personagem
  é **+Z** (`hibana_base.gd`); a traseira é **−Z**. O v2 empurrou a barriga
  +12 mm por inverter o Z — detectado pela silhueta (`z_max` subiu,
  `z_min` parado) e corrigido no v3/v4 com gates de Z por componente.

## 3. Método

Patch direto do GLB (padrão `delta-tools/patch_breasts.py`, sem re-export):
campo posicional suave (C1, zero na borda da caixa) em quadro de jogo da
malha de repouso (frame 2), simétrico por construção (usa |x|). Componentes
(knobs finais em `knobs_v5.json`):
- (a) globo lateral: +22 mm no equador, −12 mm no topo (cintura),
  −18 mm embaixo (vinco);
- (b) cheio traseiro: −16 mm em Z no centro da bochecha (face convexa);
- (c) vinco inferior: −10 mm Z / −12 mm X na linha y 0,70–0,78;
- (d) arco do topo: +6 mm em Y no centro de cada bochecha.
Aplicado ao skin (`Plane.017` prim0) e arrastado junto no vestido
(`Plane.010`) e na jaqueta (`Plane.007`) dentro da caixa, para não criar
clipping novo. Normais recalculadas SÓ nos vértices movidos (o resto da
malha fica intacto). Deslocamento máx 23,0 mm; 1.155 vértices > 1 mm.

Iterações: v1 (quadro da coluna) FALHOU — o equador em quadro de jogo
(y~0,87) cai em v~0,30 do quadro da coluna; puxou a cintura, plateau
piorou 0,10 → 0,20 e o vão da fenda alargou em amazon/cum. v2 acertou o
lateral mas inverteu o Z (barriga +12 mm). v3 corrigiu o Z mas o gate único
matou o lateral (borda externa em z~+0,03). v4 = gates por componente
(lateral +10 mm, traseira −12 mm, barriga intacta). v5 = v4 mais forte
(+14 mm / −16 mm / vinco mais marcado) — o commitado.

## 4. Números (base, quadro de jogo, corpo inferior)

| Medida | Antes (c1e5cd9) | Depois (v5) |
|---|---|---|
| Equador da bochecha (x_max, y 0,85–0,90) | 231,0 mm | **245,0 mm** (+14,0/lado; quadril 462 → 490 mm) |
| Traseira (z_min, y 0,85–0,90) | −96,0 mm | **−111,9 mm** (−15,9) |
| Frente (z_max, mesma banda) | +100,4 mm | +100,4 mm (barriga intacta) |
| Coxa abaixo do vinco (y 0,70–0,75) | 207,5 mm | 202,8 mm |
| Razão bochecha/coxa | 1,11 | **1,21** |
| P-1 (cada nádega/quadril, `base`) | 0,50/0,50 | 0,50/0,50 (alvo §2.5.10) |
| P-2 (separação de centros/quadril) | 0,469 | 0,469 |
| Vão na linha media (topo) | 30,7 mm | 30,7 mm |

Por pose (métrica quadro-da-coluna + P-1 geométrico, `measure_v5.json`):
nenhuma regressão em nenhuma das 7 poses — redondeza XY/XZ/YZ, plateau,
cleft, P-1 e vão dentro de ±0,003 do baseline em todas
(`base` 0,647/0,866/0,627; `ass`/`ride` 0,805; `amazon` 0,67; `boner` 0,786;
`cum` 0,668; `blow` 0,637). Efeitos colaterais (`check_side_effects.py`):
períneo 0,00 mm; faixa da fenda máx 1,16 mm; vão vestido–pele mín
3,7 → 3,1 mm (sem interseção; mediana 29,6 → 30,8 mm).

## 5. Renders (palco real, worktree, antes/depois)

`renders/` no worktree (40 imagens: baseline/v4/v5 × base/ass/amazon):
- `*_base_off_rear_close.png` e `*_base_off_rear34_close.png`: a melhora
  é visível — as ancas alargam no equador, a silhueta faz S (afunila
  abaixo do equador), as bochechas leem como massas redondas distintas.
  v5 > v4 > baseline, sem artefato.
- `*_base_off_side_close.png`: a lateral é obstruída pelo braço/mão e
  pelo ponto azul; o bojo traseiro cresce um pouco. Ângulo inconclusivo.
- `v5_ass_off_rear.png` vs `baseline_ass_off_rear.png`: `ass` preservada,
  nádega levemente mais cheia; sem distorção.
- `v5_amazon_off_rear.png` vs `val2_amazon_rear_off.png`: `amazon`
  preservada, nádega mais cheia; sem distorção (tom de pele difere porque
  o val2 é pré-correção de aparência — a forma é o comparável).

## 6. O que NÃO foi feito / limites

- **Espelho no `.blend` pendente** (mesmo split do `c1e5cd9`): o
  `hibana_base.blend` local continua com a forma antiga; o próximo
  re-export apagaria o fix. Receita: aplicar o mesmo campo (quadro de
  jogo → quadro do `.blend`, Z-up) na gaiola `body.011` via
  `mirror_blend.py`, e o commit do `.blend` depende do LFS (bloqueado no
  `V30FIX_APPEARANCE_FINAL_REPORT.md` §5 — re-testar o push).
- **Não chega ao V30 f_077 pleno:** os globos lá são maiores que estes;
  empurrar mais exigiria quadril > 500 mm e arriscaria o vão do vestido
  (mín 3,1 mm) e a proporção cintura/quadril (hoje 351/490 = 0,72).
- **A métrica de redondeza do quadro da coluna continua cega à bochecha:**
  quem for medir forma de nádega deve usar a silhueta do corpo inferior
  (`silhouette2.py`), não a região por peso de pelve.
- **Risco conhecido para o agente da `ride`/clipping:** a pele da pelve
  move-se até ~16 mm na traseira do equador; a âncora vaginal em si não
  se moveu (períneo 0,00 mm), mas o engajamento da peça na `ride` deve
  ser re-validado sobre este HEAD (o fix do `12a75ce` foi medido sobre o
  GLB antigo).
- **Linha de vinco horizontal** visível no meio das nádegas nos renders
  (pré-existente no baseline — não é do reshape; parece costura de
  normal/UV da malha). Não investigada.
- Sem validação no Galaxy S25 (headless não é aprovação).

## 7. Artefatos (worktree `corpo-redondo-reshape-pose/`)

- Scripts: `reshape_buttocks.py` (campo + patch), `knobs_v5.json`,
  `measure_buttocks.py` (+ `measure_*.json`), `silhouette2.py`,
  `check_side_effects.py`, `check_cover.py`, `explore_pelvis.py`,
  `parse_glb.py` (cópia do agente 1), `inspect_glb.py`.
- Dados: `glb_rest_c1e5cd9.json`, `glb_rest_reshaped_v{1..5}.json`,
  `hibana_reshaped_v{1..5}.glb`, `hibana_c1e5cd9_backup.glb`.
- Renders: `renders/` (baseline/v4/v5 base, baseline/v4/v5 ass,
  v5 amazon; 5 ângulos × roupa ON/OFF). `render_reshape.gd` foi removido
  da árvore antes do commit (era scratch).
- O commit tem SÓ o GLB. A worktree ficou com os scratch files (não
  versionados) e a árvore versionada limpa.

## 8. O que aprendi (durável)

- **A bochecha não é a pelve:** a massa visível da nádega tem peso de
  coxa (`DEF-thigh.*.001`), não de pelve — qualquer métrica ou campo
  definido só na região de pelve erra o alvo. Medir a forma na silhueta
  do corpo inferior, em quadro de jogo.
- **Frente é +Z.** Verificar o sinal de Z no `hibana_base.gd` (ou no
  render) antes de escrever qualquer campo com Z — um sinal trocado
  empurra a barriga em vez da bunda, e os números de "Z extent" não
  denunciam sozinhos (é preciso separar `z_min` traseiro de `z_max`
  frontal).
- **O quadro da coluna não é o quadro do escultor:** o equador da
  bochecha muda de coordenada entre quadros; o campo de reshape tem que
  ser desenhado no quadro onde a forma é legível (jogo, no repouso) e
  medido no mesmo quadro.
- **NN unidirecional e métricas de região escondem o defeito** (lição
  herdada do agente 2, confirmada aqui: a redondeza XY da pelve não se
  moveu 0,001 com um reshape visível de 14 mm).
- **Cuidado com `find -name "*.uid" -delete`:** apaga `.uid` versionados
  junto com os gerados pelo import — 194 arquivos restaurados com
  `git checkout --` antes do commit. Limpar só os caminhos do import.
- **O `hatch-git` falha de forma intermitente** (`no repository at
  origin`): `ls-remote`/`fetch`/`push` às vezes falham e funcionam na
  tentativa seguinte — repetir, não assumir que o remoto caiu.
