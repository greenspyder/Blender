# v28 squeeze rebase offline sobre GLB coordenado candidato v11 (scratch, sem commit/integração, dose/Q18/tdose NÃO decididos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Checkpoint kit v3 desde o nascimento (gerador identidade-origem, `--raiz
~/workspace/scratch`, validar estrito ok com 1 aviso declarado: frente de
corpo sem etapa manual de julgamento visual — porque NÃO houve render nesta
frente, render depois das prioridades perna/braços/mãos/rosto/círculo;
plan/run, biblioteca única). H16 perfeito não iterado; bico pré-tL
(`areola_bico_autorado`) e vestido preservados; `proj-hibana`/protegidos
intocados. Sem folha nova (sem render); folhas v27 seguem a referência
visual (cap tdose suave gradiente difuso, topo V/caroço/casaco DIAG restam).

## Pergunta e resposta
Existe GLB coordenado H16+titjob+unificado compatível? **Candidato sim,
drop-in não.** Corpo-unificado v11 `v11_unificado.glb` sha256
`f18f018a72d6ef445980e3f023794fbadf1b356cb989d43f0d526579c3df677f`
(confere `receita.json` da frente, que declara squeeze `nao_incorporado`;
frente sem RELATORIO, renders só base/ride, titjob ainda não renderizado
pela dona). Compatibilidade estrutural provada offline: joints 931 mesma
ordem da cage `5d7bb3dd…a41e62`; dict `titjob_OH` difere de `depoisB`
(v27) só em `DEF-hand.L/R` (>1mm); morphs `helper_domo_titjob` +
`protoV6_sulco` + `areola_bico_autorado` presentes. Ressalva: `weights`
de `body.011_nova` tem 19 valores para 21 targets — conferir com a frente
unificado antes de render.

## Medição (offline LBS+morph, `out/rebase_v28.json`, `rebase_v28.py`)
Ordem glTF morph→skinning; driver RBF replicado (corr breast l 0,0122 /
r 0,0078 / torso 0,0; helper=1, sulco=1, protoV3=0). Eixo da peça é o
provisório da cage — folga/clip contra eixo real do v11 pendentes.
- Ápice cage sem campo (90,4; 709,9; 206,3); v11/H16 sem campo
  L (94,3; 647,8; 276,0) R (−89,0; 655,3; 278,0): helper_domo já é a forma
  espremida (+61z/−53y vs sem morph), assimétrico L/R.
- Campo v27 nas coordenadas cage sobre H16: B dose1 `max_local` **19,57**
  (dose0,5: 9,78); A (bulge osso+canal) 17,7; C 19,61. Pior aresta
  `body.011_nova` 45,7mm em (62,773,193)→(69,798,156), dz do pillow
  25,5→6,9: gate frontal `smoothstep z140–220` cai sobre a superfície H16.
- Shift de frame z+70: B dose1 11,51 (teto de dose medido p/ max≤10 ≈0,85,
  **não** decisão); shift ápice completo pior (18,61).
- Ápice não se move em nenhuma variante B: centros pillow (ax50/y735) não
  alcançam o ápice H16 (ax94/y648) — a camada dose agiria só medial-superior.
- Baseline v11 sem campo: folga −4,9mm/clip 2 contra eixo provisório cage
  (não é claim contra a peça real; re-medir eixo no frame v11).

## Interface braços v7 / mãos v16 (offline, sem empilhar)
Ao conferir: braços v7 sem relatório v7 (só ref v6), mãos v16 sem relatório
(out vazio). Contrato em `receita_campo_v28.json`: centros indent/strip da
interface cage re-medidos contra palma/dedos reais no frame H16 quando os
dicts fecharem com hash; nenhum decurl empilhado; caroço das mãos dela
residual declarado.

## Referências
- Ordem morph→skinning glTF 2.0 §3.7.2.2 (deltas antes de skinning):
  https://dev.to/charlotte_nelson_9aadde70/skeleton-based-scaling-or-morph-targets-building-height-weight-chest-and-hip-sliders-for-a-3d-d17
- Squish mútuo/volume/máscara regional: http://superhivemarket.com/products/squishyfx?search_id=50752267
- Volume/Poisson bulge: https://gamecrew.ai/techniques/godot/xpbd-softbody-elasticity

## Veredito / próximo passo
Rebase não é troca de GLB: é re-autoria de centros da camada dose ancorada
no ápice H16 medido, sem shelf/bulge/canal sobre o helper, gates largos,
eixo da peça re-medido — receita completa em `receita_campo_v28.json`.
Render/julgamento (sem roupa, V30 lado a lado, hide só
`dress_001*`+`panties_001*`, `body_010` visível/DIAG rotulado) depois das
prioridades e do fechamento v11/v7/v16. Lucas/PC/S25 portão final.

## Aprendizado
1. H16 já contém o squeeze estático: campo dose da cage duplica gradiente
   onde o gate frontal encontra a superfície nova (19,57 vs 9,71 v27).
2. Shift de frame não re-centra forma: ápice imóvel prova centros errados,
   não só coordenadas erradas.
3. Dict OH≈depoisB (só mãos) torna a comparação cage×v11 limpa — a
   diferença é morph/fundação, não pose.
