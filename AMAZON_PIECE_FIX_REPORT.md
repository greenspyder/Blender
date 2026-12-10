# Peça flutuando na `amazon` — fix (2026-12-09/10)

**Commit:** `be832c2` — "Connect penis to male pelvis in amazon"
(push `3931ebf..be832c2`, remoto `be832c2`; 1 arquivo,
`DynamicInteraction/game/poses/hibana_amazon.gd`, 3 linhas no
`MALE_BASE_POSE` da `amazon`).

## O defeito (medido no palco, cópia limpa do remoto)

| medida (m) | antes | depois |
|---|---|---|
| base da peça → pelve DELE (DEF-spine) | **284,0 mm** | **77,9 mm** |
| ponta da peça → pelve DELA | 76,7 mm | 76,7 mm (inalterada) |
| pelve dela → pelve dele | 442 mm | 242 mm |
| base → ponta da peça | 100,0 mm | 100,0 mm |

Posições no palco (antes): pelve dele (0,189; 0,038; 0,040);
pelve dela (0,127; 0,480; 0,028); base da peça DEF-Bone
(0,130; 0,316; 0,039); ponta DEF-Bone.002 (0,118; 0,413; 0,063).

## Causa (medida, não suposta)

- **O Blender também flutua.** Em `hibana_amazon.blend` f686
  (rig.006/sam + RIG-Armature.001, medido direto): base da peça
  281 mm acima da pelve dele; ponta 85 mm da pelve dela — o jogo
  reproduz a fonte com fidelidade (284 / 77 mm). Não é erro de
  colocação no Godot.
- **Só mover a peça é geometricamente impossível.** A pelve dela
  está 442 mm acima da dele e a peça tem 124 mm — ela não alcança
  os dois ao mesmo tempo. Mover a base para a pelve dele
  desengajaria a ponta dela (~318 mm de falta). Por isso o fix
  **levanta a pelve dele** até a peça (ele "empina"/thrust, como
  numa amazona), em vez de mover a peça.
- A peça fica no lugar (engajada nela, ponta a 76,7 mm da pelve
  dela, como antes); quem se move é ele.

## O fix (3 linhas, só `amazon`)

`MALE_BASE_POSE` da `amazon`, pelve dele levantada +200 mm em Y
e alinhada em X com a peça/her (delta global (−0,059; +0,200; 0)):

- `DEF-spine`: pos (0,188904; −0,040385; 0,038478) →
  (0,130000; −0,040385; 0,238478).
- `DEF-pelvis.L`: pos (0,097561; −0,208373; −0,881924) →
  (0,099710; −0,148747; −0,682149).
- `DEF-pelvis.R`: pos (−0,417783; −0,343362; −0,733681) →
  (−0,320080; −0,241644; −0,580131).

Só `pos`; `rot`/`scale` intactos. Os dois `DEF-pelvis.*` tiveram
de ir junto: eles são filhos de `ORG-pelvis.*` (cadeia ORG/MCH,
raiz `MCH-torso.parent`, separada do `root` do `DEF-spine`) —
mover só o `DEF-spine` deixaria a pelve dele esticada entre os
dois referenciais. Os novos locais foram calculados pela inversa
da base global do `ORG-pelvis.*` (verificado: o método reproduz
os locais antigos a <0,01 mm). Depois do fix os três ossos da
pelve dele coincidem em (0,130; 0,238; 0,040) — pelve coerente,
sem esticamento. Pernas/braços/cabeça dele acompanham o
`DEF-spine` (filhos dele); os pés dele já estavam no ar
(y 0,58–0,73), então o levantamento não tira apoio do chão.

## Verificação visual

Renders do palco (cópia limpa, `amzfix2_*` em
`phase-2-2/pose_render_check/`), lado + frente, roupa ON e OFF,
todos `err=0`:

- **Lado OFF:** a peça (haste + glande + bolas) está em pé entre
  as pernas dela e as bolas/base repousam sobre a pelve dele —
  sem vão, sem flutuar. A ponta continua dentro dela.
- **Frente OFF:** ele deitado abaixo dela, pelve levantada até
  ela, peça conectada; corpo dele coerente, sem deformação visível.
- **Roupa ON:** pose lê corretamente; o masculino fica oculto
  pelo vestido como antes.
- **Sem regressão nas outras 5 poses:** só a `amazon` foi tocada
  (o commit tem 1 arquivo, 3 linhas); `ride`/`blow`/`boner`/`cum`/
  `ass` intactas.

## O que falta / limites (para o Lucas julgar no PC/S25)

- **O julgamento final é do Lucas no PC/S25** (o fix desvia do
  Blender: lá ele está no chão e a peça flutua; aqui ele está
  com a pelve levantada para conectar — é o que o Lucas pediu:
  peça conectada a ele anatomicamente).
- O ciclo da `amazon` (1,2 Hz) move a pelve dela; a peça e ele
  são estáticos, então a conexão peça↔ele é constante no ciclo e
  o engajamento peça↔ela varia com o balanço dela (pré-existente,
  não alterado por este fix).
- As mãos/pernas dele continuam sob o agente dedicado (Lucas,
  23:41/23:46 — prioridade mãos/braços); este fix não as toca.
- A `ass` (D-ASS-2, peça nunca engaja) é outro problema — vai
  para a nova pose (agente separado, autorizado 23:52), não é
  este fix.
