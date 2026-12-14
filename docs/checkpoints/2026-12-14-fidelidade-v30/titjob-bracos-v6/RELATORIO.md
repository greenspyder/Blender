# Titjob braços dela v6 — oclusão/projeção visível + palm_clip na malha (2026-12-14)

Scratch `~/workspace/scratch/titjob-bracos-v6-2026-12-14/`, sem
integração/commit/push/fetch/clone, sem decidir OH/OJ nem alta/baixa,
`proj-hibana`/protegidos intocados. Versão segue 0.0.10 (não 0.1/0.2).
Peito H16 perfeito/estacionado não tocado: mesma cage_O20_taper/
breast b2 da v5, nenhum morph de peito alterado (disp. do peito = 0
nesta frente; bico tL rejeitado/pré-tL e vestido ok são de outras
frentes). Coordenação mãos v15/squeeze: nenhum decurl de dict de
mãos/squeeze empilhado sobre o dict de braços — curl/fan aqui são os
de braço da v5 (escala), forma da mão e squeeze são frentes separadas
(rodando em paralelo, não tocadas).
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
Hide normativo só `dress_001*`+`panties_001*` (hidden 11, probe
applied 931), nunca `body_010*`; DIAG com `body_010*` oculto separado/
rotulado NÃO normativo (hidden 21). Reimport conferido: `.scn` do
cage_O20_taper (2026-12-14 17:22Z) mais novo que o GLB (10:23Z).
Um Godot por projeto conferido via `/proc` (só este `proj`); 42
renders v6 novos, 0 SCRIPT ERROR nos 6 logs de render v6. Mão dela
própria ligada ao braço (IK dois ossos), nunca flutuante/procedural;
mãos dele POV escuras intactas.

## Recuperação pós-restart (reconciliação antes de reutilizar)
Parcial encontrado NÃO era entrega: spec kit v3 válida
(`front.json` sha256
`c390d41e6dec971fea33b6b59d37ab3642d731001c7cfa8946ac1890c40cd4c2`)
mas sem `checkpoint.json` — etapas rodaram à mão e o agente morreu no
finalize (`logs/finalize.log` parava em "viaveis 3 de 64", sem
metrics/folhas). Base v5 conferida por hash integral: RELATORIO
`18c7c5069155e55c80603bd9b23124fdc112484fe77b52d974b2477263417639`,
folha V30 v5
`6c7e53a04c0f81c255f57762e6976a0dccd7b0cd2e8a127d019068d7cbade488`,
manifesto v5 286 linhas. Retomada pela biblioteca única de checkpoint
(`infra-checkpoint-frentes`, sem fork/cópia): `run` executou
01–06 e parou na manual 07 (exit 4). Como os sweeps são semeados, a
reexecução provou o parcial: sweep1/2/3 refeitos byte-idênticos aos
do parcial reconciliado (`130b11af…`, `674ae939…`, `e2f487bf…`;
registro em `out/reconciliacao_pre_retomada.sha256`) e o dict OHv6
final tem o mesmo hash do parcial (`d444cfce…`).

## Referências profissionais (detalhe em `REFERENCIAS.md`)
Dentro/fora robusto em malha não-estanque = winding number
generalizado (Jacobson, Kavan, Sorkine-Hornung, SIGGRAPH 2013): soma
dos ângulos sólidos assinados/4π, ~1 dentro, ~0 fora, 0,5 na
superfície; paridade de raio falha com buraco/cascas duplicadas.
https://igl.ethz.ch/projects/winding-number/robust-inside-outside-segmentation-using-generalized-winding-numbers-siggraph-2013-compressed-jacobson-et-al.pdf
https://algorithm.tamnd.com/generalized-winding-number/
Visibilidade da câmera = fração projetada não-ocluída (raycast
câmera→pontos contra triângulos oclusores; depth-buffer de vértices
esparsos mente). Dorso é plano amplo que se divide em tendões; palma
côncava com pads; dedos agrupados (médio/anelar/mindinho juntos,
índice solto), curl escalonado (mindinho fecha primeiro),
espaçamento uniforme lê artificial.
https://sarahclaritystudios.com/chapter-1-hand-block-ins-and-common-grips/
https://blog.animschool.edu/2025/06/13/posing-hands-for-animation-2/

## O que a v6 fez (`build_v6.py`, sweeps 1–3 semeados, 64 candidatos)
Métrica nova de oclusão/projeção visível: raycast das câmeras reais
`f080close`/`gripclose` aos vértices de palma/mão contra triângulos
oclusores (corpo sem a própria mão + manga/casaco `body.010*` +
peça; mãos dele fora do modelo offline, declarado) — fração visível
+ células projetadas visíveis por lado. `palm_clip` dentro/fora na
malha da peça por winding (substitui o proxy elipse `palm_clip_e1`,
mantido só p/ comparação). Score6 premia visibilidade/células e
penaliza palma dentro da malha, mantendo clip de dedos/contato/
cover/`max_local` sem afrouxar. Só 3/64 viáveis no portão
(clip 0, contato ≥50, dedos ≥9, cover_hi ≥350, maxloc ≤7,8):
v6 = interpolação âncora v5→candidato de visibilidade t=0,5
(`s3_s2_3_0.5`); v6b = t=0,8 (`s3_s2_3_0.8`, tradeoff: mais
visibilidade/menos palma dentro, dedos com contato 7 — declarado,
não escondido). Polo R OH/OJ herdados, abertos.
- `proj/dicts/depois_bracosOHv6.json` `d444cfcea090b617355eaaed134ca7af8d1f5f4ab9458568f6209c7b902d7fd1`
- `proj/dicts/depois_bracosOJv6.json` `f55a6cf922dc02afa08878cdd5d88b5825f2df011366e7af89ad8f0c2a2a7801`
- `proj/dicts/depois_bracosOHv6b.json` `9e0d7867768e8fa9bfdad16b558cb7e49718194dcd82eed07a16d2a421069a70`
- `proj/dicts/depois_bracosOJv6b.json` `c9a1e84a25901d9bdf95d00eda379a4e9def35af4c1877dfa2e943e32d6db6b6`
- `metrics_v6.json` `4fb2d6021003c543c1b2c0ecfee483a376ebd4ab79161011c8606f907ff9bb93`

## Medições (LBS sem AUX, mesmo método v5 + oclusão/winding; `metrics_v6.json`)
| variante | clip dedos (proxy/winding) | contato | dedos c/ contato | cover frente/alta | palma dentro malha L/R (winding) | palma contato L/R · mín mm | vis. palma f080 L/R | vis. palma grip L/R | células f080 L/R | fan máx L/R | peito_in | cotovelo fora L/R mm | flexão punho L/R | max_local global/p99 braço+mão |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| OH v5 | 0/0 | 60 | 10/10 | 823/464 | 24/34 | 52/49 · 0,7/1,4 | 0,317/0,254 | 0,302/0,230 | 35/28 | 21,9/18,2 | 232 | 74/138 | 70,4/81,8 | 7,274/2,283 |
| **OH v6** | 0/0 | 53 | 9/10 | 835/**476** | **6/27** | 47/41 · 0,7/1,7 | **0,365/0,325** | **0,357/0,302** | 37/39 | **20,4/16,8** | **208** | 77/135 | 68,4/79,6 | **7,227/2,310** |
| OJ v6 | 0/0 | 53 | 9/10 | 835/476 | 6/28 | 47/42 · 0,7/1,7 | 0,365/0,325 | 0,357/0,302 | 37/39 | 20,4/16,8 | 209 | 77/135 | 68,4/82,4 | 7,227/2,287 |
| **OH v6b** (tradeoff) | 0/0 | 54 | 7/10 | 824/474 | **0/23** | 40/38 · 1,1/2,0 | **0,373/0,365** | 0,357/**0,333** | 41/43 | 19,8/16,1 | 208 | 78/134 | 67,0/78,4 | **7,190/2,326** |
| OJ v6b (tradeoff) | 0/0 | 54 | 7/10 | 824/474 | 0/25 | 40/38 · 1,1/2,0 | 0,373/0,365 | 0,357/0,333 | 41/43 | 19,8/16,1 | 209 | 78/135 | 67,0/81,1 | 7,190/2,293 |
- Melhorou vs v5: visibilidade da palma f080 0,317/0,254→0,365/0,325
  (v6) e 0,373/0,365 (v6b); grip idem; palma dentro da malha
  24/34→6/27 (v6b 0/23) — o proxy elipse superestimava (36/39), mas
  **palma dentro NÃO zerou**, declarado sem afrouxar; cover_hi
  464→476; peito_in 232→208; fan menor; `max_local` 7,274→7,227
  (v6b 7,190), ainda acima da v3 garra (7,111, que tinha cover_hi 0
  e contato 43 — não viável).
- Cobrou: contato 60→53 e dedos com contato 10→9 (v6b 7); palma
  contato 52/49→47/41 (v6b 40/38). É troca visibilidade×contato
  medida, não ganho grátis: tirar a palma de trás do peito afasta
  dedos/palma da haste nesta geometria (joelho do sweep3).

## Veredito visual (olhado: 3 folhas + gripclose/f080close/front/quarter/profile; `out/julgamento.md`)
NÃO fecha e **sem decidir OH/OJ nem alta/baixa** (Lucas julga no
print). Ganho numérico real, ganho visual pequeno: dedos um pouco
mais juntos/paralelos, mas **ainda não lê dorso/palma plano
empilhado do V30** — palma escondida atrás de peito/manga, centro é
feixe de dedos entrelaçados flanqueado pelas mãos escuras dele,
empilhamento ilegível, manga/cotovelo L horizontal persiste.
v6/v6b/OH/OJ quase indistinguíveis no olho. DIAG sem `body_010`
mostra antebraços nus mas a mão segue feixe de dedos: gargalo é
forma/orientação da mão + oclusão do peito, não só a manga.
Equivalência V30 = **PARCIAL** declarada: mesmo close de torso;
vídeo com mangas justas, peitos/peça maiores e rosa; jogo sem roupa
com casaco residual, peça escura/estreita, mãos dele escuras.
Folhas: `sheets/folha_v30_bracos_v6.png`
`eb65655190e841ea53df2a53da3c933090dc148ed897c8fd045bcb7adf940db7`,
`sheets/folha_variantes_bracos_v6.png`
`1f971dda58f6f167badaac4f5c69d047a3b0d3a784a0b29bfd54b09f21b53c76`,
`sheets/folha_diag_bracos_v6.png`
`231e54383389d7cf4d6d5820e60c3f8c7b67c9247f36264fbe3f09abbdee71b5`.
Manifesto integral em `MANIFESTO.sha256` (exceto `proj/.godot/` e
`__pycache__/`, caches regeneráveis).

## Aprendizado
1. Oclusão por triângulo mede o que contato não media: palma
   encostada (contato 52/49 na v5) estava só 25–32% visível. Mas
   otimizar visibilidade de vértices de palma não cria leitura de
   dorso plano — projeção visível ≠ silhueta legível; falta métrica
   de forma projetada (área convexa/contorno do dorso), não só
   fração de vértices.
2. Winding corrigiu o proxy: palma dentro 36/39 (elipse) → 24/34
   reais na v5; ainda assim não zera sem perder contato — a palma
   "encostada" está parcialmente dentro da haste, e sair dela custa
   contato de dedos (60→53, 10→9). Clip de palma e contato são o
   mesmo orçamento nesta peça estreita.
3. Checkpoint sem `checkpoint.json` não prova nada: o parcial só
   virou reutilizável porque sweeps semeados refeitos saíram
   byte-idênticos. Etapa rodada à mão fora do `run` é dívida de
   recuperação (26 min de reexecução para provar).

## Próximo passo único
Lucas julgar na folha V30: v6 vs v6b vs v5 (f080close + gripclose +
front) — se a troca visibilidade×contato vale; v7 só com métrica de
silhueta do dorso projetado + coordenação com forma da mão v15/
squeeze (sem empilhar decurl neste dict) ou peça/peito maiores,
não mais varredura de nó/polo. Nada anunciado como pronto, sem
commit/push/integração; continuar corpo, não 0.2.
