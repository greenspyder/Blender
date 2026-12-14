# Perna titjob aplicação v4 — cauda0/0,5/1 + fusão P3long5/10×P5 (2026-12-14)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Estado: SCRATCH, sem integração/commit/push/dose presumida; protegidos e
`proj-hibana` intocados. Nascimento pelo kit v3 (gerador identidade-origem,
`--validar --estrito` ok, plan/run; biblioteca única via PYTHONPATH).
H16 perfeito/fechado 13:08 não iterado (peito disp 0,0 mm em todas as
variantes); cap/bico tL rejeitado 13:29 fora; vestido ok.

Cronologia da fusão: ao nascer a v4 (16:05 BRT) a frente fusão P3+P4
(`perna-titjob-v3`) estava viva em 03_render, sem DONE — não duplicada:
v4 renderizou primeiro a comparação de cauda no dict base e mediu a fusão
numericamente. Ela fechou 19:07 UTC durante a v4 (RELATORIO
`879915364813c45761984d4af391c91e6ac9117ea0419e3be872942be178155e`,
MANIFESTO `854c93115a72deb0eb2bb9a758800fdc83cc569fb6a046b484fbaa7bc5a7afdc`
139 OK + 2 estado vivo checkpoint/eventos) — só então a v4 renderizou a
fusão (etapa 03b), por receita/dict, sem empilhar GLBs vivos.

Base P5 fechada conferida integral: RELATORIO
`ef94d81cd841c8a11459f6d3596cfc6d1229c855ee0e78e2690b9fdee20e8774`,
MANIFESTO `c7e5bdb53ba33a4bc494ed92b21ab4b16f36b3fb8668b2501eb81581ba51c4ef`
20/20, GLB `6151b5898c81626d41579e2bfaa578dcdeb8e7aebd0f8bf1ef5087ea8f0649ba`,
folhas `e0122909…`/`6f97a577…`/`2eb4e9cf…`, checkpoint `31db48ea…`,
DONE `ac82baff…` (integrais em out/fontes.json). Receita: GLB P5 pinado
(morph canela amp0,16+taper, morph coxacauda, AUX-knee +0,05) × dict
base/`depoisO1_p3long5` `ccb930ad…`/`depoisO1_p3long10` `5a5e90e0…`
(só DEF-thigh.L/R diferem, provado), canela1 rótula1 legfix0 stack0,
cauda0/0,5/1. Controle P4×P3 reproduz a fusão P3+P4 ao milésimo
(F5 p99 1,6201, F10 1,5944) e a base reproduz o P5 — harness validado.

## Números (gate; refForma em out/metricas.json)
| variante | largura | perna p99/max | margem | virilha p99/max | coxa p99 | joelho p99/max | canela p99/max |
|---|---|---|---|---|---|---|---|
| P5 base cauda0 | 1,163 | 1,648/3,035 | 0,0021 | 2,146/2,579 | 1,946 | 1,290/1,324 | 1,455/1,634 |
| P5 base cauda0,5 | 1,163 | 1,648/3,155 | 0,0023 | 2,117/2,638 | 1,937 | idem | idem |
| P5 base cauda1 | 1,163 | 1,647/3,265 | 0,0027 | 2,108/2,699 | 1,941 | idem | idem |
| P5+F5 cauda0 | 1,097 | 1,623/2,857 | 0,0272 | 2,067/2,368 | 1,909 | idem | idem |
| P5+F5 cauda0,5 | 1,097 | 1,624/2,961 | 0,0257 | 2,069/2,417 | 1,918 | idem | idem |
| P5+F5 cauda1 | 1,097 | 1,628/3,055 | 0,0222 | 2,029/2,466 | 1,899 | idem | idem |
| P5+F10 cauda0 | 1,024 | 1,600/2,674 | 0,0497 | 2,029/2,215 | 1,879 | idem | idem |
| P5+F10 cauda0,5 | 1,024 | 1,601/2,762 | 0,0495 | 1,983/2,191 | 1,872 | idem | idem |
| P5+F10 cauda1 | 1,024 | 1,606/2,839 | 0,0438 | 1,983/2,230 | 1,874 | idem | idem |
Portões todas: perna p99 ≤1,65 ✓, virilha max <3 ✓, nenhuma aresta >6 ✓,
peito disp 0,0 ✓. Leitura: o P3 abre margem (8–18× a da base) e amortece
o custo da cauda — sob F10, cauda1 custa só +0,006 de p99/+0,165 de max e
melhora coxa p99 (1,879→1,874) e virilha p99; na base custava +0,231 de
max. Dose continua de Lucas, não presumida. Canela extensão mantida na
fusão (y0,35 0,132→0,130/0,129 m; y0,45 0,155→0,154/0,153; tornozelo
y0,15 0,076→0,074/0,073). Joelho x 0,279→0,247/0,214; tornozelo
(0,460;0,083)→(0,435;0,062)/(0,408;0,043); pé y_min +0,005→−0,021/−0,043 m
(penetra o chão y=0 — corrigir contato na integração, não desfazer o P3).

## Centro fundido / diamante (diagnóstico)
Vão interno (p5, y-rest 0,85–0,95) 0,123→0,109/0,093 m; distância mínima
L–R 57,6→52,8/47,8 mm; banda 0,95–1,05: vão 0,070→0,064/0,059 m. Mas os
24 verts do centro (|x|<10 mm na virilha) são os mesmos em base/F5/F10 e
em cauda0/0,5/1 — nem P3 nem cauda mexem o centro; no print o diamante
escuro e o centro sem desenho persistem (menor no F10). Confirma
vão/sombra + geometria da pelve, não costura nem dose: fechar pede
geometria/desenho da pelve (frente pelve), não mais dose de perna.

## Visual (6 folhas olhadas; out/julgamento.md)
V30 f080 sem equivalente direto de perna inteira (declarado); f080close
parcial. F5/F10 estreitam de verdade sem rasgo novo, F10 menos sapo mas
ainda larga, pés ainda virados; cauda0/0,5/1 indistinguível a olho em
frontal/zoom/groin/perfil; canela cheia/joelho definido mantidos; rosto/
peito intactos; braços atrás e centro fundido persistem. Hide só
dress_001*+panties_001* (hidden_n=11, 10 tags), nunca body_010*, sem
DIAG; 90 renders, 0 SCRIPT ERROR, 1 Godot/projeto via guard /proc;
mtime GLB 19:06 < .scn 19:12 < render 19:24 < folha 19:26 UTC.

## Hashes (integral em MANIFESTO.sha256)
- GLB proj/cage_perna_p5.glb `6151b5898c81626d41579e2bfaa578dcdeb8e7aebd0f8bf1ef5087ea8f0649ba` (pinado, sem GLB novo)
- out/metricas.json `8bc570d84661d98a5959caee5b80594d95594856418bfb69f38daf05773fbfd9`
- out/receita_fusao.json `dc3b8ac4647b79321c1298ed1a0c52f260be506bde2f5cfc1a1b9a6e271355dd`
- sheets/folha_v30_cauda_v4.png `2b40739a3a3c1645676643189815879689bceaedda659bc450415a8b86c6ee63`
- sheets/folha_v30_fusao_p3p5_v4.png `ddba41d5e64415a197ccc60df0227c5621dc632bfd63b8527fa16e113156c7b4`
- sheets/folha_fusao_cauda_groin_v4.png `0be3e4c241ae3900509e3351e08d54f72d0e292f994409015d68d09136cd354d`
- sheets/folha_zoom_fusao_v4.png `d6c8e0bba03b3a3abfb087978e115a325007e94ea8362db233f3f47dd49d4b45`

Pendentes: dose P3long5×10, dose cauda0/0,5/1 (Lucas, no print);
Q34 dose stack 0/0,5/1 (stack0 medido; 0,5/1 reabrem na base e na fusão
P3+P4 — preferência registrada stack0, não presumida); Q35 dose
rótula/legfix 0×1 (rótula1/legfix0 medidos; legfix1 já não reabre p99
sob P3 na fusão P3+P4, gate max piora — dose de Lucas). Contato do pé
(−21/−43 mm) e centro fundido são das frentes integração/pelve.

Aprendizado: (1) frente viva que fecha durante a sua vira fonte pinada e
destrava a etapa seguinte sem duplicar — registrar a cronologia e hashear
só depois do DONE; (2) margem aberta pelo eixo (P3) muda o preço das
doses de morph (cauda) — julgar dose na base fundida, não na base larga;
(3) centro fundido é invariante a dose de perna (24 verts) — parar de
gastar dose nele, é pelve; (4) controle que reproduz a frente vizinha ao
milésimo valida o harness antes de confiar no número novo.
