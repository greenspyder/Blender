# Perna titjob v2 — P3 eixo certo + costura média (2026-12-14)
Scratch `~/workspace/scratch/perna-titjob-v2-2026-12-14/`, sem
integração/commit/push/dose presumida, protegidos/proj-hibana intocados.
Checkpoint kit v3 (gerador identidade-origem, `--validar --estrito` ok,
plan/run; restart da VM no meio do render retomado por hash).
Base preferencial = aplicação P0–P2 (`cage_perna_p012.glb`
`92fb357367d6ae4250862702e88d8ce4af02954e606dd432a57cfdd9c3cee20b`,
RELATORIO `e6b92040…`, folha `0c6e3aa7…`, manifesto `4ae9216f…` 17/17),
sem empilhar GLB da prioridade/W. H16 perfeito/pré-tL/vestido ok
preservados (só dict DEF-thigh + 2 morphs de perna no GLB derivado).
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
V30 f080 parcial, sem equivalente direto de perna inteira/perfil
(declarado nas folhas). Hide só `dress_001*`+`panties_001*` (probe
hidden=11), nunca `body_010*` normativo; DIAG rotulado separado.
45 renders novos (5 tags × 9) + base/stack0,5 da aplicação reusados
(mesmo GLB/dict), 0 SCRIPT ERROR, 1 Godot neste projeto via guard
/proc. GLB v2 byte-idêntico ao importado (`facdda34…`; import 18:28 <
render 18:46 < folha 18:51 UTC; rebuild do checkpoint reproduziu os
mesmos bytes).

## Eixo derivado (o erro do P3 antigo)
Quadril fletido 77,3° (coxa p/ frente): estreitar é adução horizontal
em torno do eixo longitudinal da pelve, não rotação no Z local do
DEF-thigh (Y do osso é ao longo do osso; roll ≠ eixo anatômico).
Eixo no mundo = coluna Z do pai ORG-spine `(0,-0.732,-0.681)`,
convertido p/ espaço do pai (`q_local' = q_eixo_pai ⊗ q_local`),
espelhado L/R. Candidatos medidos stack0 (largura/virilha max/p99
perna): localZ antigo −5° 1,210/2,700/1,656 (alarga, reproduz o
rejeitado); mundoZ −5° 1,096/2,411/1,628 (joelho quase não entra,
tornozelo desce demais); pelveAP +5° 1,187 (alarga); swing sagital 5°
1,159 (joelho entra, pé fica); **longitudinal +5° 1,097/2,368/1,600;
+10° 1,024/2,215/1,575** — único que estreita joelho+pé e melhora o
stretch. Referências em `REFERENCIAS.md`.

## Números (`out/metricas.json` `1735cd8b…`)
| variante | largura | virilha p99/max | perna p99/max |
|---|---|---|---|
| base P0P2 stack0 | 1,163 | 2,146/2,579 | 1,645*/3,035 |
| base stack0,5 | 1,163 | 2,164/5,893 | 1,653/5,893 |
| P3long5 stack0 | 1,097 | 2,067/**2,368** | **1,600**/2,857 |
| P3long5 stack0,5 | 1,097 | 2,116/5,451 | 1,608/5,451 |
| P3long10 stack0 | 1,024 | 2,029/**2,215** | **1,575**/2,674 |
*legmask por dom do p012; aplicação publicou p99 1,656 com dom
original — mesma malha, declarado. Portões no P3 stack0: virilha
max <3 ✓, perna p99 ≤1,65 ✓ (fecha o 0,006 que faltava), largura
menor ✓. Joelho x 0,279→0,247/0,214; tornozelo x 0,460→0,435/0,408,
y 0,083→0,062/0,043 (pé desce — Lucas confere contato); desvio
sagital 24,2°→19,8°/15,3°; flexão joelho 113,5° inalterada.
Stack0,5 reabre max (5,451) mesmo com P3 — recomendo stack0.

## Costura média / artefato escuro
Diagnóstico: P0–P2 já zerou faces viradas na virilha (agree
normal×face 0,90, flips 0; base cage tinha 6,2% flips); textura é
pele plana e COLOR_0 é branco — o diamante escuro é vão/sombra da
parte inferior entre as coxas + centro fundido, não costura de peso.
Morph `protoPerna_seamnormal` (normal → geométrica suavizada, máscara
virilha) + `protoPerna_v2knee` (rótula 6 mm + canela 5 mm) no GLB
derivado `proj/cage_perna_v2.glb` `facdda344f4b56ca5da8737842bd9f2e966aa08b0794aeac3d49fd5ff7302509`,
renderizados como full5: no olho, efeito sutil e o diamante persiste
(menor no P3long10 pelo fechamento do vão). **Não declarar artefato
resolvido**; fechar de vez pede geometria/desenho da pelve (frente
pelve) ou dose P3 maior, decisão do Lucas.

## Visual (olhado, `out/julgamento.md` `e679da73…`)
P3 estreita de verdade frontal/quarter/zoom sem rasgo novo; 10° lê
menos sapo que 5°, ainda larga; perfil sem regressão, canela fina e
joelho liso continuam, manchinhas/linha rosa persistem, braços atrás
do tronco (frente própria). Não está igual ao V30 (sem equivalente
de perna) nem "perna corrigida" — é dose p/ Lucas julgar:
**base stack0 × stack0,5 × P3long5 × P3long10 (+full5)** nas folhas.

## Folhas
`folha_v30_perna_v2.png` `5ddbcdb694baac8303738d6b97e685fa80e7ecb0f060f29b1c1a27bdd416d133`,
`folha_perfil_perna_v2.png` `23655de5e9ae70d02a59d45e8b3b5b832e9d6e630d118b69d5a8bfd18bb15d4a`,
`folha_zoom_perna_v2.png` `6f9ffae0cfd6de78a5855189dabd6769df3fc29175c5462ff68504f231144c1f`.
Dicts `proj/dicts/depoisO1_p3long5.json` / `depoisO1_p3long10.json`.
Manifesto integral `MANIFESTO.sha256` (exceto `.godot/`/`__pycache__/`).

## Aprendizado
1. Com quadril fletido, o eixo que aduz é o longitudinal da pelve;
   eixo local do DEF e eixo AP anatômico alargam ou não movem o pé.
   Medir largura+joelho+tornozelo+stretch por candidato antes de render.
2. Estreitar no eixo certo melhora o `max_local` (menos abdução =
   menos estiramento da virilha) e fecha o p99 que a suavização não fechou.
3. Artefato escuro ≠ costura: sem flips e com textura plana, é
   vão/sombra — normal morph não resolve; geometria da pelve resolve.
Próximo passo único: Lucas julgar base×stack0,5×P3long5×P3long10;
se aprovar dose, integrar dict+stack0 e atacar pelve/canela. Lucas/PC/S25 final.
