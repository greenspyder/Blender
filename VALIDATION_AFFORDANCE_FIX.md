# Validação do fix do affordance — Menu V2

**Data:** 2026-12-10 00:16 (America/Sao_Paulo)
**Commit:** `9a1a4a401a658f74ea39d224e2b1a9fe0150457e` (`9a1a4a4`)
**Pai / remoto anterior:** `16a5f53` — push `16a5f53..9a1a4a4`, remoto agora `9a1a4a4`
**Branch:** `rose/menu-v2`
**Arquivos (só esses dois, via Git plumbing):**
- `DynamicInteraction/game/ui/menu_v2/pose_stage.gd` (+21/−5)
- `DynamicInteraction/game/ui/menu_v2/affordance_layer.gd` (+74/−17)

**Validação:** sonda `delta-tools/validate_afford_fix.gd`, cópia limpa do remoto
`16a5f53` + os dois arquivos do fix, import `exit=0`. **7/7 poses com
0 falhas.** Renders lidos (`val_afffix_blow_balls.png`,
`val_afffix_base_line.png`) antes do push.

## O que foi corrigido

### D1 — o clique real na bolinha não fazia nada (7 poses)
`pose_stage.gd` ganhou `_unhandled_input` que encaminha o clique esquerdo
para `_affordances.handle_click(btn.position)` **antes** de qualquer outra
coisa. Se acertar uma bolinha, o clique é marcado como tratado e a órbita
livre **não** começa. Se errar, a órbita livre começa (quando não travada).
Toque também: `InputEventScreenTouch` (pressionado) chama `handle_click` e
o flag `_touch_on_ball` impede que o arraste seguinte orbite. O arraste da
peça está desligado desde o `bb032b4`, então não há prioridade de peça.
Validado com clique **real** (`_vp.push_input` com `InputEventMouseButton`
de verdade na posição da bolinha, medindo `selected_id()`), não só
`handle_click` direto.

### D2 — a bolinha da boca no `blow` estava ~85% oculta pelo cabelo (72 px)
- Primeira tentativa (âncora `DEF-jaw`, `fwd` 0,15): **piorou — 0 px** (a
  bolinha caiu dentro do ombro/cabelo com a cabeça curvada).
- Versão final: de volta à âncora da cabeça (`DEF-spine.006`), offset
  (0, 0,20, 0), `fwd` 0,20 — a bolinha fica acima e à frente da cabeça,
  fora da massa de cabelo. **282 px azuis (antes: 72).**
- A bolinha da **peça** no `blow` também estava invisível (0 px): a ponta
  fica dentro da boca (engajada), então a bolinha ficava dentro da cabeça.
  Fix: `fwd` 0,30 + offset (0, 0,08, 0) na bolinha da peça (o cabelo comprido
  cobre a boca por frente no `blow`, por isso o `fwd` é maior que o do
  quadril/peito). **312 px azuis (antes: 0).**

### D3 — a linha do quadril na `base` era invisível (branca sobre vestido branco)
A linha continua **branca** (a V1 diz "linha branca"). O contraste vem de um
contorno azul-marinho escuro (`LINE_OUTLINE = Color(0.02, 0.05, 0.2)`,
largura 7,0, `AffordanceLineOutline`) atrás da linha branca — um halo de
~2 px de cada lado, legível sobre fundo claro ou escuro. Novo
`_set_line_visible()` liga/desliga as duas linhas juntas; `_update_line()`
atualiza os pontos das duas. **Medido no render da `base`:** o contorno
forma um traço de **232 px azul-marinho, 57×6 px (x 451–508, y 352–358)**,
sobre o vestido branco (88% branco na região) — antes era branco sobre
branco, invisível. Lido no render, não só medido.

### Bug da âncora da peça (achado pelo diagnóstico, não estava no relatório)
`_anchor_point` usava `skeleton.get_bone_global_pose(idx).origin` **sem**
multiplicar por `skeleton.global_transform`. O esqueleto da Hibana tem
`global_transform` identidade (as bolinhas dela estavam certas), mas o da
peça tem escala **0,415777** + offset (0,000055, −0,06366, −0,012471) (a
escala de rest do GLB do fix de mira). No `blow`, a ponta da peça em espaço
do esqueleto era (0,994, 1,302, −1,187) e no mundo é (0,413, 0,478, −0,506)
— a bolinha da peça estava **~0,9 m fora do lugar** (tela (729, 149) em vez
de perto da boca). Corrigido em `_anchor_point` (origens dos ossos e
fallback), `_bone_basis` (agora retorna a base no mundo) e `_line_ends`
"piece_axis" (ponta/base). Isso também corrige as pontas da linha da peça.

### Clique na bolinha errada quando duas bolinhas se sobrepõem (achado na validação)
`handle_click` retornava a **primeira** bolinha dentro do raio de 40 px, na
ordem da tabela — na `amazon` e na `cum` a peça está engajada e a bolinha
dela fica a < 40 px da do quadril, então o clique na bolinha da peça
selecionava o quadril (primeiro da tabela). Fix: agora pega a bolinha
**mais próxima** dentro do raio. Não é afrouxamento de limite — é o
comportamento que o usuário espera (clicar na bolinha que ele vê).

### Correção da sonda (artefato, não bug do jogo)
O teste "arraste no vazio em Livre orbita" falhava porque o palco está
congelado (`set_process(false)`) e `_update_camera()` roda em `_process` —
a câmera nunca se movia depois do arraste. A sonda agora chama
`_stage.call("_update_camera")` direto após o arraste. Também removidos os
`set("_cam_mode", ...)` (o seletor de câmera não existe mais desde o
`776185a` — a livre é a única).

## Números da validação final (remoto `16a5f53` + fix, 0 falhas em 7/7)

Pixels azuis medidos no render, perto da posição da bolinha (limite > 20 px;
boca > 200 px):

| Pose | Bolinha | px azuis | Clique real | Falhas |
|------|---------|----------|-------------|--------|
| `blow` | mouth | **282** (antes 72) | seleciona `mouth` ✓ | **0** |
| `blow` | piece | **312** (antes 0) | seleciona `piece` ✓ | |
| `base` | hips | 380 | ✓ | **0** |
| `base` | chest | 469 | ✓ | |
| `ride` | hips | 1400 | ✓ | **0** |
| `ride` | piece | 2120 | ✓ | |
| `amazon` | hips | 1241 | ✓ | **0** |
| `amazon` | piece | 1581 | ✓ (antes FAIL) | |
| `ass` | hips | 1266 | ✓ | **0** |
| `ass` | piece | 1425 | ✓ | |
| `boner` | hips | 1559 | ✓ | **0** |
| `boner` | piece | 1622 | ✓ | |
| `cum` | hips | 2705 | ✓ | **0** |
| `cum` | piece | 3721 | ✓ (antes FAIL) | |

Em todas as poses, o que a sonda verifica além dos pixels: a bolinha
existe e está visível; a linha começa escondida; o clique real seleciona e
a bolinha some + a linha aparece; o contorno da linha existe e está visível;
a linha tem 2 pontos na tela; o clique fora dispensa e a bolinha volta;
o clique na bolinha em Livre **não** orbita (câmera parada) e seleciona;
o arraste no vazio em Livre **orbita** (câmera moveu de
(−0,123, 0,409, 2,266) para (−0,803, 0,409, 2,163) no `blow`).

## Renders lidos antes do push
- `pose_render_check/val_afffix_blow_balls.png` — as **duas** bolinhas azuis
  visíveis: a da boca no topo da cabeça e a da peça sobre a cabeça/rosto
  (antes só a da boca aparecia, e antes do fix a da peça nem existia no
  lugar certo).
- `pose_render_check/val_afffix_base_line.png` — a bolinha do peito visível
  e o traço escuro da linha do quadril legível sobre o vestido branco.

## Re-bases durante o trabalho
O remoto andou três vezes enquanto eu validava: `776185a` → `0fd8a08`
(cabeça do masculino removida, 9 linhas em `_load_male()`) →
`1598fdd` (repeso da saia da `ass`, só o GLB) → `be832c2` (fix da peça
flutuante na `amazon`, só `hibana_amazon.gd`) → `3931ebf` (boca da `blow`,
só `hibana_blow.gd`) → `16a5f53` (crescimento da peça na `boner`, 7 linhas
em `_drive_motion()` de `pose_stage.gd`). Cada re-base foi aplicado no meu
`pose_stage.gd` e o commit final foi feito a partir do `16a5f53`. O
`affordance_layer.gd` não mudou no remoto em nenhum desses passos.

## Incidente: `/tmp` apagado no meio do trabalho
O `/tmp` (tmpfs) foi limpo por um restart do serviço enquanto eu validava —
o diretório `/tmp/aff/` com os meus arquivos sumiu. Recuperei os dois
arquivos da cópia de verificação (`~/workspace/verify_afford_fix/`, que
tinha os fixes) para `~/workspace/aff_fix/` (durável) e reapliquei o hunk
do `16a5f53` (crescimento da peça na `boner`). A validação final (7/7,
0 falhas) foi feita **depois** dessa recuperação, sobre os arquivos
recuperados — nada foi empurrado sem revalidar.

## O que falta / limites
- O affordance continua sendo **só um indicador visual** (confirmado pelo
  Lucas 2026-12-09 23:08): clicar numa bolinha esconde ela e mostra a linha
  de direção, mas não há interação real ainda (não dá para agarrar/mover ela
  nem controlar a peça pelo toque). A mecânica de interação (híbrido,
  controle da peça em linha reta, fluido) é trabalho separado.
- A bolinha da peça no `blow` fica flutuando ~0,30 m à frente da boca (fora
  do cabelo) — é um indicador, não um objeto físico; a distância é o preço
  da visibilidade com o cabelo comprido por frente.
- Na `amazon`, a bolinha da peça e a do quadril continuam próximas na tela
  (peça engajada); o clique agora acerta a mais próxima, mas as duas
  bolinhas podem se sobrepor visualmente em alguns ângulos da órbita livre.
- Não rodei a suíte de testes (regra da tarefa). Só verificação de sintaxe
  dos dois arquivos (sem erro novo — só os preloads pré-existentes fora do
  projeto) + a sonda de validação.
- Validação headless, não no S25. O julgamento do Lucas no PC/S25 continua
  sendo o portão final.
