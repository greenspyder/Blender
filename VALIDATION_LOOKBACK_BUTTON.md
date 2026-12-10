# Validação — Botão "Olhar" manual + câmera (commit `cfd9e51`)

**Base validada:** `cfd9e51` ("Make N2 look-back a manual view switch on the Olhar button"), cópia limpa via `git archive` + texturas `hibana_emit_*`, import Godot 4.7.2 exit 0. A cópia inclui `e3c190b` (botão/câmera) + `bbd781a` (lineart v2) + `aa7c833`/`6c15b5a`/`b80f51e` (escala da coluna). **Não é a validação do `e3c190b` isolado** — é a validação do comportamento manual no remoto atual (`cfd9e51`).

**Referência:** vídeo completo da Hibana (`@Code_Arct`, frames em `reference_frames/hibana_code_arct_main/`) + V15 (olhar para trás) + renders Blender. Critério estrito (Lucas, 2026-12-09 21:59): defeito = qualquer falta de semelhança com os renders/referências, por mínima que seja.

**Método:** script `delta-tools/render_lookback_check.gd` (caminho real `PoseRegistry` → `PoseStage`, câmera do palco SEM sobrescrever, Xvfb). 7 visões principais + corte N2 em `ass`/`ride`/`boner` (botão ON) + sonda do botão. Medição de enquadramento com `delta-tools/measure_framing.py` (bbox dos pixels não-fundo, excluídas as faixas da UI). Renders em `pose_render_check/lb_*.png` (13 PNGs, todos `err=0`), lidos um a um.

## Veredito geral: FAIL pelo critério estrito

O comportamento manual funciona (todos os checks de comportamento PASS) e a câmera AABB é uma melhora clara (O1 corrigido nas traseiras; D2 corrigido nos 3 close-ups). Mas há discrepâncias vivas: **blow longe demais na visão principal, D4 (mãos da `ride` no close-up), O2 (massa escura no close da `ass`)**, mais 3 menores. Detalhes abaixo.

## Check 1 — Visão principal, câmera AABB (7 poses)

| Pose | Altura do quadro | Largura | Veredito | Observação |
|---|---|---|---|---|
| base | 0,77 | 0,39 | **PASS** | Câmera explícita (`camera_eye`/`camera_look`), inalterada; enquadramento bom, nada cortado. AABB degenerada (X 0,1 mm — `_bone_index` só tem os 4 extras, sem `bone_names`/`base_pose`), mas NÃO usada por `base`. Fragilidade latente, não defeito aqui. |
| ride | 0,77 | 0,62 | **PASS** | Enquadramento bom, nada cortado, pés/sapatos visíveis. |
| blow | **0,45** | 0,57 | **FAIL** | **Longe demais.** Personagem pequena, grandes faixas vazias acima/abaixo. Câmera a 2,29 m, dominada pelo fit de largura (AABB X 1,59 m) + termo de profundidade (`aabb.size.z * 0,5` = +0,67 m). AABB melhorou (antes: 2,61 m, olhando para y=1,0 quando ela está a y~0,3), mas continua longe. Cuidado: aproximar sem critério cortaria o comprimento dela (pose horizontal). |
| amazon | 0,71 | 0,72 | **PASS** | Enquadramento bom, nada cortado. |
| ass | 0,75 | 0,48 | **PASS*** | Enquadramento bom (O1 corrigido: antes 25–40% da altura; agora 75%). *Menor: o vestido/saia é cortado na borda inferior — a peça estende além da AABB dos ossos usada no enquadramento. |
| boner | 0,77 | 0,68 | **PASS** | Enquadramento bom, nada cortado. |
| cum | 0,77 | 0,71 | **PASS*** | Close-up por desenho (câmera explícita `camera_pos`, inalterada). *Menor: topo da cabeça levemente cortado na borda superior — pré-existente, da câmera explícita, não deste commit. |

Câmeras medidas (olho principal): ride (−0,325; 0,503; −1,352), blow (−0,111; 0,409; 2,291), amazon (−0,023; 0,622; 1,683), ass (−0,087; 0,658; −2,002), boner (−0,429; 0,482; −1,303). `base` (0; 1,0; 2,4) e `cum` (−0,544; 0,946; −0,23) usam câmeras explícitas, não a AABB.

## Check 2 — Close do N2 com o botão ON (ass/ride/boner)

| Pose | Rosto 3/4, os dois olhos | D2 (topo do cabelo) | Veredito |
|---|---|---|---|
| ass | sim, rosto grande e claro, cabeça+ombros no alto | **CORRIGIDO** — topo do cabelo dentro do quadro (antes, em `ef998c2` com 0,70, saía pela borda) | **PASS*** — *O2 persiste: massa escura à esquerda (~40% do quadro, cabelo/uniforme em sombra). Não bloqueia o rosto, mas desequilibra o close. Já sinalizado na validação do N2. |
| ride | sim, os dois olhos, cabeça+ombros no alto | **CORRIGIDO** — topo do cabelo dentro do quadro | **FAIL (D4)** — **mãos enormes no primeiro plano**: a mão esquerda (dedos abertos, palma para a câmera) domina o canto inferior esquerdo (~25% da largura); a direita também aparece sobre o peito/barriga. Não bloqueia o rosto, mas domina o primeiro plano — no V15 nenhuma mão aparece no close do rosto. Causa: posição das mãos da pose + câmera do close (não é bug do código N2). O agente de melhoria do N2 já está nisso (enquadramento por pose). |
| boner | sim, os dois olhos, cabeça+ombros no alto | **CORRIGIDO** — topo do cabelo dentro do quadro | **PASS*** — *mão visível embaixo à direita (menos proeminente que na `ride`) + massa da coxa no canto inferior esquerdo, perto da lente. |

Olhos do close medidos: ass (−0,831; 0,877; −0,744), ride (−1,304; 0,629; −0,226), boner (−1,500; 0,581; −0,187). O close em t=10 com o botão ON é idêntico ao de t=2 — o tempo não importa mais (prova do manual).

## Check 3 — Botão "Olhar" manual

| Check | Resultado |
|---|---|
| Botão existe embaixo do "Roupa" | **PASS** — `LookBackButton`, offset_top 64 / offset_bottom 104; "Roupa" 16–56; `olhar_abaixo_da_roupa=true`. Visível nos renders ("Olhar: OFF" nas visões principais, "Olhar: ON" nos close-ups). |
| Padrão é a visão normal ("Olhar: OFF") | **PASS** — `_lookback_on=false` por padrão; `N2_CYCLE_S`/`N2_CUT_S` ausentes (0 ocorrências no arquivo). |
| OFF: a visão NÃO muda sozinha com o tempo | **PASS** — `ass` em t=2,0 / 10,0 / 22,0 (janelas do antigo timer): `in_cut=false` nas três, `cam_eye == _main_eye` exato. |
| Clicar ON: close na hora | **PASS** — `_on_lookback_pressed()` chama `_update_n2_camera()` no mesmo frame; `in_cut=true`, câmera no close. |
| Clicar OFF: volta na hora | **PASS** — `in_cut=false`, `cam_eye == _main_eye` exato (`voltou=true`). |
| Pose frontal (`blow`) com o botão ON: sem corte | **PASS** — `n2_applies=false`, `in_cut=false`, `cam_eye == _main_eye`. |

## Check 4 — Sem regressão

**PASS.** As poses estão certas, sem deformação nova, sem corpo quadrado. Os braços deformados visíveis nos renders são o defeito pré-existente (delta com cisalhamento), **já corrigido em `d71f882`** (6 commits, remoto atual) — depois da base desta validação (`cfd9e51`); não é regressão deste commit. As linhas finas de cabelo ao redor da cabeça em `ride`/`boner` são o resíduo documentado do lineart v2 (mecha frontal >6 px); a validação do lineart é outro agente — não duplico o veredito aqui.

## Discrepâncias vivas (para melhoria)

1. **blow — visão principal longe demais** (altura 0,45 do quadro). Causa provável: fit de largura + termo `aabb.size.z * 0,5` empurrando a câmera para 2,29 m numa pose horizontal. A correção precisa não cortar o comprimento dela.
2. **D4 — mãos da `ride` no close-up** (mão esquerda ~25% da largura no primeiro plano). Já com o agente de melhoria do N2 (enquadramento por pose).
3. **O2 — massa escura no close da `ass`** (~40% esquerdos do quadro, cabelo/uniforme em sombra).
4. **ass — vestido cortado na borda inferior da visão principal** (peça além da AABB dos ossos). Menor.
5. **boner — mão + coxa no primeiro plano do close-up.** Menor.
6. **cum — topo da cabeça levemente cortado na visão principal.** Menor, pré-existente (câmera explícita `camera_pos`, não deste commit).

## Não é defeito deste commit

- **D3** (sem torção do tronco no corte, só câmera): trabalho de pose (~135°, cabeça+tronco), futura pose Blender-first — não é fix de câmera.
- **D1** (janelas uniformes vs irregulares do V15): sem efeito — o ciclo automático foi removido pelo Lucas no `cfd9e51`.
- Braços deformados: pré-existente, corrigido em `d71f882`.
- Rabisco de lineart: escopo do agente de validação do lineart.

## Renders (evidência)

`pose_render_check/`: `lb_base_main.png`, `lb_ride_main.png`, `lb_blow_main.png`, `lb_amazon_main.png`, `lb_ass_main.png`, `lb_boner_main.png`, `lb_cum_main.png`, `lb_ass_close.png`, `lb_ride_close.png`, `lb_boner_close.png`, `lb_ass_back.png`, `lb_blow_on.png`. Scripts: `delta-tools/render_lookback_check.gd`, `delta-tools/measure_framing.py`. Cópia limpa de verificação: `~/workspace/verify_lookback/` (mantida; `cfd9e51` + overlay verificado: `N2_CYCLE_S` 0 ocorrências, `_lookback_on=false`, "Olhar: OFF").

## Limites

- Nada aqui é aprovação no S25 — a avaliação que vale é a do Lucas no aparelho.
- O `ERROR: ERR_CANT_OPEN` aparece em cada invocação headless antes do primeiro render (pré-existente, registrado na auditoria §2.2); os PNGs saem com `err=0`.
- A validação é do `cfd9e51`. O remoto já andou para `d71f882` (braços); os braços nos meus renders são os antigos (pré-`d71f882`).
