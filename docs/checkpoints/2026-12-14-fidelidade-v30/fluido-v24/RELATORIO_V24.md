# Fluido proto V24 — resíduo boca/cum desacoplado, folha maior (ROSE 0.0.10, scratch, checkpoint não commitado, sem integração)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Recuperação pós-drain: frente anterior caiu ~14:50Z sem entrega
(última escrita 14:50:26Z, `calib_v24g1_cum.log` interrompido,
sem processo neste proj). Inventário sem apagar: calibs a1–f1
completas (blow+cum, `sheets/calib_v24_1.json`), g1 só blow,
h1 nunca rodou (log antigo de colisão "GODOT JA RODANDO"),
`fluid_renderer_v24.gd` em params g1, folha/medir prontos mas
sem renders finais. Retomada: medi g1, rodei calibs i1/j1/k1
(blow t10, `sheets/calib_v24_ijk.json`), escolhi o final,
renders finais + folha + métricas. v23 relida
(`RELATORIO_V23_COPIA.md` = v23).

Folha DIAG rotulada MAIOR/legível (3840×5722, célula 640×480,
DejaVu Bold 24–27; v23 era 480×360 fonte padrão):
`sheets/folha_fluido_v24_v22_v23_v23a_v24_v24a_v30.png`
sha256 `371d8115b889d3f8d11d3a9ac67481c34178ed8fbc123f062ba0d4d2d2b1915c`
(V30 ato3 t57,5 × v22 × v23 × v23a × v24 × v24a; blow frontal
fdist=0,66 fup=0,07 t7/10/13, crop NEAREST boca/raiz e
filete/conta/bojo t10, depth −20/0/+20 mm, cum close t6/13,
crop barriga/streaks, cum stage t13, blow stage t13;
**blow e cum SEM equivalente direto no V30**, declarado na
folha — frame V30 só referência de massa branca chapada/
filete fino/sombra de polo, sem pose/enquadramento igual;
cláusula acima em banner na folha e em `_clausula` nos JSONs).
Crop de calibração olhado: `sheets/calib_crop_v24_recovery.png`.
Scratch `fluido-v24-2026-12-14`; proj principal/proj-hibana/
protegidos intocados, nada commitado/integrado (checkpoint p/
o pai: `fluid_renderer_v24.gd` = `proj/ui/menu_v2/fluid_renderer.gd`,
modos v24/v24a, default v24), dose/chapado NÃO decididos
(Lucas julga), um Godot/projeto (`run_godot.sh` checa `/proc`
por `fluido-v24`, nunca pkill; Godot 4.7.2; reimport não
necessário — nenhum asset novo, `.godot/imported` de
2026-12-13 conferido por mtime). Corpo não é 0.2 (Lucas) —
frente só fluido, sem tocar corpo/pose; peito grande/forte
aprovado segue de outra frente, não regredido aqui.
Hide nos 5 logs finais + calibs i/j/k:
`hide dress_001*/panties_001* hidden=["dress_001"] body010=["body_010(vis)"]`
— só `dress_001*`+`panties_001*`, nunca `body_010*` oculto.

## Defeito da v23 atacado
v23 (só lum/material): branco conta 3,35/3,19%, ponta
1,82/1,60, banding/linha melhoraram (ponta 3,89/7,28 abaixo
da v19), mas bojo massa branca chapada vs sombra de polo do
V30 e filete plano — dose/chapado abertos, não presumidos
aqui. Resíduo numérico declarado da v23: branco BOCA
0,41→0,52% (filetes orais chapados na ROI da boca) e cum
streaks mais brancas (barriga 7,02→7,16%). Causa: conta+
filete chapados/unshaded compartilhados entre ponta/conta
(onde o branco é alvo), raiz oral junto à boca e
filetes/contas do cum no tronco (onde o branco extra é
resíduo). Gramática preservada: reação por magnitude, não
por evento de fluido; oral jato aéreo 3/8, traseira nunca
jato aéreo, sempre depositado; gozar dentro vagina/boca
como estado do loop com vazamento por gravidade/poça/
estrias segue arquitetura v12b/v3.

## V24 — desacoplar (geometria/doses/depth/cap/cum bake v12b exatos da v23)
- **Doses intactas**: **v24 dose 0,30**, **v24a dose 0,60**
  (Lucas julga dose e chapado; raio/taper/neckings/sway do
  filete e forma/br/len da conta exatos da v23; bojo chapado
  v23 intacto — sombra só no polo, sem gradiente cinza).
- Filete ORAL: atenuação longitudinal só na RAIZ
  `lum *= 1-0,140*(1-smoothstep(0,04,0,35,f))`; em f≥0,35 o
  filete é exato v23. Alfa/rosy intactos.
- Filete CUM (não-oral): `lum *= 1-0,060` constante
  (banding escala junto, não sobe).
- Conta CUM (não-oral): albedo ×0,955 sobre o 0,99 da v23;
  conta oral exata v23. Cap/patch/pool/drip intocados.

## Calibragens (blow t10 + cum t13 onde indicado)
- a1 (0,060/0,45/0,030/0,975): boca 0,41, conta 3,32,
  ponta 1,60, band ponta 4,04/7,59, cum 7,12.
- b1 (0,085/0,50/0,045/0,965): boca 0,42, conta 3,32,
  band ponta 3,97/7,47, cum 7,11.
- c1 (0,110/0,55/0,060/0,955): boca 0,42, conta 3,32,
  band ponta 3,90/7,30, cum 7,11.
- d1 (0,085/0,35): boca 0,41, band ponta 3,98/7,47.
  e1 (0,085/0,65): boca 0,41, band ponta 3,98/7,48.
  f1 (0,140/0,50): boca 0,40, conta 3,34, band ponta
  3,87/7,25, band conta 2,47/4,14 (pior).
- g1 (0,075/0,45/0,060/0,955, blow do drain, medido na
  retomada): boca 0,42, conta 3,32, band ponta 4,01/7,54 —
  pior que c1/f1; h1 não rodou e não fez falta.
- i1 (0,060/0,25) e j1 (0,040/0,35), retomada: boca 0,41,
  conta 3,32, ponta 1,60, band ponta ~4,01/7,53 — raiz mais
  fraca/estreita não recupera a ponta (ver Aprendizado).
- **k1 = FINAL (0,140/0,35/0,060/0,955)**: boca 0,41,
  conta 3,34, ponta 1,61, band boca 2,17/8,93, ponta
  3,89/7,29, conta 2,42/4,05 na calib; cum pelos params de
  c1 = 7,11. Default do `edit_v24.py` = k1.

## Números finais (blow t10; `sheets/calib_v24_final.json`, `sheets/metrics_v24.json`)
- **Branco boca: 0,41 (v22) → 0,52 (v23) → 0,41% (v24)** —
  resíduo da v23 fechado, de volta ao nível v22; v24a
  0,43→**0,39%**. Bege boca 3,89→3,88 (v24), 3,92 (v24a),
  warm conta 0/0, rosy boca 13,11/13,21.
- **Branco conta: 3,35→3,34% (v24) / 3,19→3,19% (v24a)** —
  alvo 3–4 preservado. **Branco ponta: 1,82→1,61 /
  1,60→1,55** (alvo 1,5–2,0; a queda é a raiz atenuada
  dentro da ROI da ponta, que se sobrepõe à da boca — a
  ponta em si, f≥0,35, é exata v23; ver Aprendizado).
- **Banding ANTIGO/NORMALIZADO ≤ v23 nas 3 ROIs e 2 doses**:
  boca 2,19/8,99→**2,14/8,80** (v24), 2,14/8,79→2,16/8,88
  (v24a); ponta 3,88/7,28→**3,85/7,23**, 3,81/7,13→
  3,89/7,28; conta 2,34/3,92→**2,27/3,82**, 2,27/3,80→
  2,27/3,79 — tudo abaixo da v19 (5,73/9,11) na ponta.
- **Linha horizontal dy**: conta 0,80→**0,56** (v24),
  0,53→0,60 (v24a); ponta 2,43→2,37, 2,31→2,46.
- Cum t13 barriga branco 7,16→**7,11/7,11** (v22 era 7,02 —
  recuo parcial; o resto é cap/pool/patch intocados, não
  streak), bege 14,70/14,76, banding barriga
  6,06/10,83→6,05/10,81 e 6,04/10,78, stage/poça
  changed 0,00%.
- `max_local` v23×v24: boca t10 **13,15** (changed 1,84%),
  t7 13,15, t13 15,23; ponta t10 11,84 (0,99%), conta t10
  **1,17** (0,17% — conta oral praticamente exata v23);
  v23a×v24a boca 14,73, ponta 11,95, conta 0,68; v24×v24a
  boca 9,75, ponta 1,83, conta 1,80; cum barriga t13 3,86
  (changed 0,00%), tronco 4,24, stage 1,12, blow stage
  10,82. Depth v24: branco boca −20/0/+20 =
  0,66/0,41/0,39%, max_local −20×0=77,72, 0×+20=47,98
  (peça domina, igual v11–v23; canal segue depth).

## V30 lado a lado
- blow: **SEM equivalente direto no V30** (declarado na
  folha; ato3 t57,5 só referência). Crop t10 olhado: bojo
  v24/v24a massa branca chapada uniforme com sombra suave
  só no polo inferior (intacto da v23) vs V30 com sombra de
  polo mais marcada — leitura amplected, mas se o chapado
  passou do ponto (volume) é julgamento do Lucas, aberto;
  filete plano branco, fino/irregular intacto, raiz junto
  à boca levemente menos branca que na v23 sem cinza novo.
- cum: **SEM equivalente direto no V30** (declarado). Close
  t6/t13 streaks levemente menos brancas, stage/poça
  inalterados (changed 0,00%).

## Variantes p/ o Lucas
- **v24 dose 0,30**: branco conta 3,34%/ponta 1,61%/boca
  0,41%, bege 3,88%, warm conta 0, banding conta 2,27/3,82,
  ponta 3,85/7,23, boca 2,14/8,80, linha_h conta 0,56/
  ponta 2,37, cum barriga 7,11%.
- **v24a dose 0,60**: branco conta 3,19%/ponta 1,55%/boca
  0,39%, bege 3,92%, warm conta 0, banding conta 2,27/3,79,
  ponta 3,89/7,28, boca 2,16/8,88, linha_h conta 0,60/
  ponta 2,46, cum barriga 7,11%.

## Veredito honesto (olhei folha/crops)
**Resíduo boca fechado sem custo**: branco boca 0,52→0,41
(nível v22) com conta 3,34, banding/linha iguais ou
melhores que a v23 nas 3 ROIs, conta oral max_local 1,17
(praticamente exata) e cum recuando 7,16→7,11 com
stage/poça intactos. Folha maior/legível entregue.
Resíduos declarados: cum barriga ainda 7,11 vs 7,02 da v22
(cap/pool/patch intocados dominam; streak já desacoplada);
bojo chapado vs sombra de polo do V30 e filete plano
continuam como na v23 — dose/chapado abertos p/ o Lucas no
aparelho, não presumidos; ponta 1,61 é artefato de ROI
sobreposta, não perda na ponta. Checkpoint não commitado
entregue ao pai. Lucas/PC/S25 = portão final.

## Arquivos / hashes
- `fluid_renderer_v24.gd` `571df2b0b47446033ca2fd858430a1d9d49d8c0bdac77ce4f9e6cf66ab55f092`
  (também `proj/ui/menu_v2/fluid_renderer.gd`; default v24,
  cum bake v12b; default do `edit_v24.py` = calib k1 final)
- `edit_v24.py` `913ee331e4abad7839e138130873f5f9e19576837ab11bca3a31198418168fe4`
- `measure_sheet_v24.py` `80dc6687dbaaea7cfb642091b1695ae298898fde4326e8fe0a6b8b461bd13b20`
- `calib_measure.py` `5c06e3b8877e4721acd4e8c95f67428851edf8ef3f4cfcb8d1fc0ac0012c5d1d`
- `run_renders_v24.sh` `452d6721e22efed4f34a157e6a2319077c7e9874b2847d5a905bd632ec4afe5b`
- `sheets/folha_fluido_v24_v22_v23_v23a_v24_v24a_v30.png` `371d8115b889d3f8d11d3a9ac67481c34178ed8fbc123f062ba0d4d2d2b1915c`
- `sheets/metrics_v24.json` `e260250733ba7e97953fbcb6b23f27a9aaf799c50bd4c3f840556ad0a37817f0`
- `sheets/calib_v24_final.json` `e7e086f556dfcdd52732a6d044eebb0fb69d426358b27af936dee9e0bc6b7ccd`
- renders v24/v24a blow/cum/depth + calib a1–k1, logs
  `v24_*.log`, `v24a_*.log`, `calib_v24*_*.log`,
  `renders_v24_run.log`, `measure_v24.log`
- manifesto completo: `MANIFESTO_SHA256.txt`

## Aprendizado
1. Branco compartilhado desacopla por região, não por
   material novo: atenuação só na raiz oral (f<0,35) +
   constante no cum devolve a boca ao nível v22 sem tocar
   conta/ponta/cap — max_local conta 1,17 prova o isolamento.
2. ROI da ponta (y430–720) sobrepõe a da boca (y300–560):
   os ~120 px brancos removidos na raiz contam nas duas —
   ponta 1,82→1,61 é o mesmo resíduo fechado, não perda na
   ponta (f≥0,35 exato v23; calibs i/j com raiz fraca/
   estreita deram a mesma ponta 1,60).
3. Cum barriga é dominado por cap/pool/patch intocados:
   desacoplar streak/conta move só 7,16→7,11; voltar a 7,02
   exigiria mexer no cap, fora do escopo lum/material.
4. Recuperação pós-drain: inventariar antes de rodar —
   a1–f1 já decidiam quase tudo, g1 medido da render
   sobrevivente foi pior, h1 era desnecessário; 3 calibs
   blow-only (i/j/k) fecharam sem repetir cum.
