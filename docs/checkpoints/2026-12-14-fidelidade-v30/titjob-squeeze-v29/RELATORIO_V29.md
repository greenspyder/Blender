# v29 squeeze centros re-autorados sobre ápice H16, offline (scratch, sem commit/integração, dose/Q18/tdose NÃO decididos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Checkpoint kit v3 desde o nascimento (gerador identidade-origem,
`--raiz ~/workspace/scratch`, `--validar --estrito` ok sem avisos,
plan/run, biblioteca única). **Correção auditoria infra 1s:** a v28
nasceu sem etapa manual de julgamento visual (validador 63/64); a v29
inclui `04_julgamento_visual` manual no plano mesmo offline,
declarando "sem render/sem julgamento visual nesta rodada, render
depois das prioridades" — marcada só após olhar
`out/campo_v29.json`+receita (sem folha/render para olhar).
H16 perfeito não iterado; bico pré-tL e vestido preservados; sem
render competir com perna/braços/mãos/rosto/círculo; protegidos
intocados.

## Pergunta e resposta
Centros indent/strip/gates re-autorados no ápice H16 passam no portão
sem shelf/bulge/canal? **Sim, offline, com amplitude do extra
re-escalada:** escala_extra 0,7 (maior com `max_local`≤10; 1,0=13,76
estoura sobre o helper já espremido), dose1 comparação
`max_local` **9,69**, dose0,5 4,85. Gate estreito 120–210 estoura
(10,25); gate largo 140–280 adotado; muito largo 100–320 = 9,14
(variante sem render). Campo alcança o domo: ápice body.011 disp
L (−3,1;+4,9;+10,2) R (+6,6;+10,1;+5,1) mm — na v28 o ápice era
imóvel (centros cage errados). Ápice da aréola imóvel é preservação
do bico pré-tL (campo só em `body.011`), não centro errado.

## Centros (receita completa em `receita_campo_v29.json`)
Âncora ápice H16 L (94,3;647,8;276,0) R (−89,0;655,3;278,0),
assimetria preservada. Indent palma L (104,3;577,8;265,0) /
R (−99,0;585,3;267,0), dedos L (72,3;597,8;280,0) /
R (−67,0;605,3;282,0) — offsets relativos ao ápice herdados da
interface cage; depth 8,5, sigmas 60/45, exclusão do cap por
distância xy ao ápice (32–60). Pillow ax54/cy673 sigmas 60/150,
upil cax59/ucy753 usy160 sigma60 ugate ax20–75, close8/pillow16/
dz17/dy6,5/udx7,5 × escala 0,7. Strip AO ax32 sigma26 amp0,6
(sigma17: gradiente 0,82/aresta na malha H16; sigma26: 0,403),
y gates 558/638/818/898. Ablação dose1: indent só 8,13, extra só
9,51. Superfície z dose1 vs sem: domo 261,2→274,7, centro
263,4→281,3, topo 250,9→273,2, underside 271,9→272,2.

## Eixo da peça re-medido (provisório, sem claim)
Fonte completa no v11: `penis_G.glb` (skinned, LBS rest) +
`PENIS_POS(19,−592,513)` rotX−24 escala1,12 de `render_v11.gd`.
Eixo A (−1,8;572,9;165,1) → B (5,6;787,5;171,1), comprimento
p2–p98 214,9mm, raio terço central p50 23,8 / p90 39,7 (p90 inclui
base). Folga/clip dose1 idênticos ao sem-campo nos três eixos
(re-medido r23,8: −2,4/clip1; r21: +0,4/clip0; cage v28 r21:
−4,9/clip2): o campo não piora nem resolve o clip pré-existente.
Titjob do v11 ainda não renderizado pela dona — eixo não validado.

## Interface trio (contrato offline)
Ao conferir: braços v7 sem RELATORIO v7 (só ref v6), mãos v16 sem
relatório (out vazio), unificado v11 sem RELATORIO (titjob não
renderizado, squeeze `nao_incorporado`, weights body.011 19/21
ressalva). Trio não fechou durante a frente: nenhum GLB/decurl
empilhado; quando fecharem com hash, re-medir indent contra
palma/dedos reais no frame H16 antes de empilhar.

## Referências
- Contato macio limitado/máscara regional: https://arxiv.org/html/2611.09693
- Corretivos com máscara de localidade: https://www.emergentmind.com/topics/corrective-blend-shapes-mechanism
- Volume/Poisson bulge: https://gamecrew.ai/techniques/godot/xpbd-softbody-elasticity
- Squish mútuo/volume: http://superhivemarket.com/products/squishyfx?search_id=50752267

## Veredito / próximo passo
Receita v29 pronta p/ shader/render quando as prioridades liberarem
e o trio fechar: render sem roupa (hide só
`dress_001*`+`panties_001*`, `body_010` visível/DIAG rotulado),
V30 lado a lado mesma pose, reimport/mtime conferidos, julgamento
visual manual de verdade. Lucas/PC/S25 portão final.

## Aprendizado
1. Re-centrar não basta: amplitude cage sobre helper já espremido
   estoura (13,76); escala 0,7 + sigmas/gates largos financiam 9,69.
2. Ápice aréola imóvel ≠ centro errado quando o bico é pré-tL
   preservado — medir o ápice body.011 separadamente.
3. `penis_G.glb` é skinned: eixo só sai com LBS rest + transform
   declarado; vértice cru cai 700mm fora do peito.
