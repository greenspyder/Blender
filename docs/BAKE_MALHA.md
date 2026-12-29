# Bake da malha fonte (Hibana)

Estado: vigente (2026-12-22, morph de pálpebra semicerrada como default sobre `0404664a`).
Dono de: como `DynamicInteraction/game/assets/hibana.glb`
(`res://assets/hibana.glb`) é gerado, o que é durável e o que
não é reproduzível só do repo. Decisão malha×remendo mora em
[`phase-2-2/CRITERIO_MALHA_VS_REMENDO.md`](phase-2-2/CRITERIO_MALHA_VS_REMENDO.md);
regras gerais em [`phase-2-2/GUIA_IA_CODIGO.md`](phase-2-2/GUIA_IA_CODIGO.md).

## Regra dura

Forma durável entra no bake, nunca editando o GLB na mão: rebake apaga
edição manual. Contato (selo, bochecha seguindo a boca, garganta/canal)
é física runtime e nunca congela em forma assada.

## Onde mora

- `docs/phase-2-2/malha-limpa/malha34/bake_rosto_glb.py` (~1.458
  linhas) — bake principal: olho/sobrancelha/nariz/franja/mecha/blush
  como primitivas skinned no GLB, mandíbula/bochecha estreitas na
  fonte, cabelo preto e lábio no material. Relatório de origem:
  `malha34/RELATORIO.md`.
- `docs/phase-2-2/malha-limpa/malha34/fix_face_source_005hf.py`
  (~858 linhas) — etapa final durável (buracos da pele do rosto,
  bico/testa/olhos, cabelo Mint limpo). Roda sozinha no fim do bake;
  sem ela o rebake regenera os defeitos antigos e apaga o ganho.
- `malha34/cabelo_mint_cc0.glb` + `cabelo_mint_cc0_LICENCA.md` —
  cabelo Mint CC0 usado pela etapa final.
- A docstring gigante no topo de `bake_rosto_glb.py` é o histórico de
  doses por rodada (0.0.5gq…hh): leia a cauda antes de mexer num
  default, o valor atual já é o «final moderado» de várias rodadas.

## Como rodar (reproduzível só do repo desde 2026-12-23)

```bash
python3 docs/phase-2-2/malha-limpa/malha34/bake_rosto_glb.py <A> <OUT.glb>
# A = estreitamento da mandíbula. VIGENTE: 0,22 (gate 2026-12-22
# abaixo). 0,13 era o final da malha34 e NÃO reproduz a árvore.
```

**Base versionada (2026-12-23):** o bake é reproduzível só do
repo. A base mora ao lado do script:
`docs/phase-2-2/malha-limpa/malha34/hibana.base.glb` (17 MB, md5
`9d53def9225b871bbbda538a928cc0a7`) +
`docs/phase-2-2/malha-limpa/malha34/base_92ee802e/patch_posed.json`
(md5 `9800e634cf5b7452b6141a060910be19`). `SRC`/`PATCH` seguem
parametrizáveis por `BAKE_SRC`/`BAKE_PATCH`; o default é relativo
ao diretório do script, sem caminho absoluto nem scratch. Gate
provado na commitagem: rebake limpo `A=0,22`, env vazia, só
defaults do repo, byte-idêntico ao GLB da árvore
(`73392187bcbffa12094d90e488ffac21`, `cmp` limpo; md5 anterior
`8d8a98b3…` = mesmo bake com `BUTT_ARC=0`, provado 2026-12-23).
**min/max determinístico (2026-12-23, gate f5753017):** o rebake
`A=0,22` tinha o mesmo BIN que `0d5d318d` e o JSON divergia na
última casa do `min`/`max` de um accessor do sulco (mesmo
`float32`). O bake agora relê `min`/`max` do buffer quantizado.
Rebake duplo byte-idêntico `f575301745680b5eeb7baafc3ef82bd3`;
BIN idêntico a `0d5d318d`; folha dois drives idêntica à da
árvore anterior.
**`boca.anel` (2026-12-23, selo-eixo):** massa labial com
topologia própria (7 loops × 48 seg, centro −4 mm = eixo real
medido na funda, repouso recolhido atrás da `boca.fonte`,
morph `boca_haste` emerge no raio da haste, rígida no osso da
cabeça — peso de pele rasgava, material próprio
`rosto.boca.anel`). Donut frontal da varG era morph cheio além
da seção comprimida da funda, não haste fora do centro:
deslocar a mira +11 mm centrava o `SEALFRAME` mas lateral
0,14→10,65 mm e a massa marrom voltava a cobrir a boca.
Correção é contato runtime: dose do morph cai com a
profundidade medida (funda ×0,85, retirada cheia,
`HASTE_DEEP=1` = dose cheia). Rebake `A=0,22` default
byte-idêntico ao GLB da árvore
(`5d2d620b8da279a8fd137b7e3e0d43de`);
`HF_MOUTH_RING=0` reproduz `f5753017…` byte-idêntico
(gate dois sentidos).
**`BEAUTY5` (2026-12-23, massa34-beleza):** parede relevo/cor
mais legível (maçã/vale/oco/ponte), olho maior (semicerrado
segue morph de contato), nariz mais macio/estreito, blush
difuso largo, franja mechas mais separadas — sem compressão/
maçã/dose de silhueta/afunilar. Rebake `A=0,22` default
byte-idêntico ao GLB da árvore
(`0e8ca96e069e1c996131b81db0ae55f5`); `HF_BEAUTY5=0`
reproduz `5d2d620b…` byte-idêntico (gate dois sentidos).
Contato runtime da mesma rodada: toco externo da funda
recolhido (compressão axial 0,75 + cap radial 28 mm + centro
labial, só profundidade; stretch 1,8/2,2 cobria mais a boca,
rejeitados) e cordão raio-X desce 14 mm ao meio da haste.
**`BEAUTY6` (2026-12-23, selo-toco):** anel/boca emergem sobre
o toco recolhido (anel z +10 mm e ry ×0,94, boca z +6 mm e
escala ×0,96, centros +3/+7 mm no morph de contato; repouso
intacto), língua centra/recua só no morph, mucosa da bolsa
aprofunda (crescente rosa frontal era bolsa, não língua —
esconder língua = idêntico), parede/olho/franja/blush/nariz
com mais relevo sem compressão/maçã/dose/afunilar. Rebake
`A=0,22` default byte-idêntico ao GLB da árvore
(`bf63235cac4006ac025677f0bf1afdd3`); `HF_BEAUTY6=0`
reproduz `0e8ca96e…` byte-idêntico (gate dois sentidos).
Contato runtime: seção centrada atravessando o plano do selo
(`ROOT_CENTER_IN_MM=20`; 0 volta), bojo no plano
(`SEAL_BOJO=0,10`; 0 volta) e dose funda 0,85→0,95
(`HASTE_DEEP`; 1,0 espinhos no 3/4, rejeitado). Medidas
151,0/46,0 mm, lateral 0,09, dobra 90/2,51; testes
FAILURES 0. Residual: massa cobre a boca no 3/4, barra/cunha
no perfil, crescente de mucosa frontal menor, parede longa,
franja placa no topo, olho fenda na funda.
**`BEAUTY7` (2026-12-23, cadeia7):** blush largo da referência
sobe pra maçã alta (cy +10 mm), estreita leve (rx 44→42 mm,
ry 30,5→28 mm), alpha 0,26→0,34, falloff 1,3→1,5, tom mais
rosa — neutra/retirada leem blush, funda lê selo rosa sem
máscara (alpha 0,45/rx 50 mm rejeitado: máscara sobre olho/
boca; parede/franja por dose na mesma rodada sem ganho
legível, fora; massa 3/4: 7 variantes de contato sem ganho
claro, teto da família). Rebake `A=0,22` default =
`e6446ca0a2f753415b197767c33eea0c` (igual à variante julgada,
diff só poeira float); `HF_BEAUTY7=0` reproduz `bf63235c…`
byte-idêntico (gate dois sentidos).
**`WALL5` + franja cheia (2026-12-24, rodada86 sobre `86de45a`):**
sonda na fonte `e6446ca0` — faixa y1,57–1,60 |x|<50 mm com
`COLOR_0` médio 0,83/0,78/0,77 (min 0,64) e normal proxy
ny=−0,43: a luz wrap sombreava a faixa como mancha cinza larga
ao redor da boca e a parede olho–boca lia longa/plana.
`WALL5` levanta a faixa pra quente pálido e sobe a normal proxy
na máscara (posição/boca/olho/queixo intactos; sem compressão/
maçã/afunilar). Franja: `MINT_FRINGE_SEP` 0,70→0,35,
`FRINGE3_TIP` 0,010→0,004, `MINT_FRINGE_TRIM` 0,006→0,003 —
mechas fundem, borda inferior mais reta/cheia sem placa preta
nem escalpo aberto. Folha base×combo mesma câmera: mancha
cinza some (neutra/fala/3-4/retirada), boca legível, franja
cheia, selo funda e opening intactos. Rebake `A=0,22` default
byte-idêntico ao GLB da árvore
(`31335e0037fac0c46ad94c2edb74cc48`); `HF_WALL5=0
HF_MINT_FRINGE_SEP=0.70 HF_FRINGE3_TIP=0.010
HF_MINT_FRINGE_TRIM=0.006` reproduz `e6446ca0…` byte-idêntico
(gate dois sentidos). Medidas 151,0/46,0 mm, lateral 0,09,
dobra 90/2,51; testes mínimos + mixer FAILURES 0. Rejeitados
na rodada: blush ponte largo (sutil), massa 3/4 lift/dome/
stretch (quase iguais, teto da família), dedo opening escala
1,28 (balão + riscos pretos, revertido). Residual: parede
longa no perfil, massa secundária sob a bochecha na funda 3/4,
mãos opening garra fina.
**Parede rampa + olho recuado (2026-12-24, Helium rota C sobre
`2cce48c`, correção local):** `WALL8` elimina a prateleira
convexa olho-boca (rampa monotônica, recuo máx. 15,5 mm, olho/
nariz/boca/queixo travados 0,00 mm) e `EYE_RECESS` achata o
domo do globo acima de z=0,140 (escala 0,55, X/Y intactos).
Como veio (GLB `f55ad373`), o relax Laplaciano de 12 iterações
dobrava a borda da máscara: rachadura fina nas duas bochechas
em neutra/funda/retirada — rejeitado na folha; isolamento
provou dono (olho sozinho limpo, WALL8 sozinho racha,
`NBLEND=0`/dose 0,5 seguem rachando). Correção local:
`WALL8_RELAX_IT` default 0 mantém a rampa sem rachadura.
GLB da árvore `bdebe4be0010b585732388b86157e098`; rebake
`A=0,22` default byte-idêntico e `HF_WALL8=0 HF_EYE_RECESS=0`
reproduz `a6b227c1…` (gate dois sentidos). Folha base×final:
perfil parede mais reta/menos saliente, frontal intacta, olho
grande, funda/retirada/opening sem regressão. Medidas funda
151,0/retirada 45,9 mm, lateral 0,05, dobra 90/2,49; testes
mínimos 7/7 FAILURES 0. Residual: parede ainda longa, lasca
funda, franja domo, massa mandíbula.
**Formato rosto round17 (2026-12-24, Helium sobre `9b67c83`):**
`FACE_SHAPE` geometria pura no `fix_face_source_005hf.py` (zero
cor/normal/blush): afunila bochecha/mandíbula só em X (1234
vértices, máx. 12,07 mm; olho/nariz/boca/queixo travados),
centraliza cílios (-4,24 mm) e recua domo da franja (zmax
198,5→183,4 mm). GLB da árvore
`e6b7d4a8c642eef87e93f0020e60a2b9`; rebake `A=0,22` default
byte-idêntico e `HF_FACE_SHAPE=0` reproduz `bdebe4be…`
(`9b67c83`, gate dois sentidos). Folha Godot real base×atual:
mandíbula menos quadrada/mais afunilada na neutra e na funda,
franja menos viseira, olho grande intacto, opening diff 0,00%.
Medidas funda 151,0/retirada 45,9 mm, lateral 0,05, dobra
90/2,49; testes mínimos 7/7 FAILURES 0. Residual: parede
olho–boca longa/plana, disco/lasca na funda, boca repouso
mancha rosa, massa sob mandíbula.
**Massa redonda bochecha/mandíbula (2026-12-24, sobre `fe251c1`;
Lucas: rosto esquelético, sem reverter o round17):** `FACE_MASS`
geometria pura no `fix_face_source_005hf.py` (zero cor; blush
conforma pelo mesmo campo): arco lateral convexo com pico em
y≈1,597 (dx máx. 7,7 mm; zero no queixo y≤1,572 e nas maçãs/olho
y≥1,630 — sem quadrado, sem hamster), bojo frontal da bochecha
+Z máx. 6,3 mm (centro |x|=52 mm, y=1,612; nariz/boca/olho
travados) e borda inferior da mandíbula −2,0 mm em arco lateral
(queixo não avança nem desce). Variantes na folha Godot real:
dose 0,6 sutil e 1,0 moderada rejeitadas; 1,4 (default) ganho
claro — mandíbula/bochecha redondas e macias na neutra/3-4 e na
funda/retirada, perfil mais cheio, olho grande intacto, opening
diff 0,00%. GLB da árvore `0494eed8ec680fe5b58aa44051f74687`;
rebake `A=0,22` default byte-idêntico e `HF_FACE_MASS=0`
reproduz `e6b7d4a8…` (`fe251c1`, gate dois sentidos). Medidas
funda 151,0/retirada 45,9 mm, lateral 0,05, dobra 90/2,49,
shaft_r 28,9; testes mínimos+mixer FAILURES 0. Residual:
parede olho–boca ainda longa, disco/lasca na funda, boca
repouso mancha rosa, queixo pequeno.
**Ponte no vinco zigomático (2026-12-24, round20 Helium sobre
`751445f`):** `HF_FACE_OVAL_BRIDGE=1` geometria pura no
`fix_face_source_005hf.py`: ponte lateral +X em y=1,625 (máx.
+5,80 mm, 1118 verts `skin.face.003`) + arredondamento +Z máx.
4,29 mm atrás do plano frontal — preenche o vinco
zigomático/esquelético entre maçã e mandíbula, silhueta mais
oval/redonda na neutra/3-4 e na funda/retirada (folha Godot
real dois drives, diff>12: neutra 0,69–1,25%, funda
1,06–2,30%, retirada 0,91–2,60%, opening 0,00%). GLB da árvore
`260ccb172cd0edd61001e3da642dcd4e`; rebake `A=0,22` default
byte-idêntico e `HF_FACE_OVAL_BRIDGE=0` reproduz `0494eed8…`
(`751445f`, gate dois sentidos). Medidas funda 151,0/retirada
45,9 mm, lateral 0,05, dobra 90/2,49; testes mínimos+mixer
FAILURES 0, 0 SCRIPT ERROR. Residual: parede olho–boca
longa/plana, disco/lasca marrom na funda, franja dentada,
queixo pequeno, boca repouso mancha rosa.
**Rosto redondo bochecha+queixo (2026-12-24, residual sobre
`cec4cdb`, ordem fresca de Lucas: bochecha/queixo nada redondos;
refs `blow_novas` d9988248/5edcd3fc — maçã cheia convexa, curva
contínua maçã→mandíbula→queixo redondo com massa):**
`HF_ROUND_FACE=1` geometria pura no `fix_face_source_005hf.py`
sobre FACE_MASS/OVAL_BRIDGE preservados: arco lateral +11,0 mm
centrado y=1,586 (queda medida 93,6→82,0→38,7 mm em
y=1,60/1,58/1,57), bojo frontal da maçã +6,0 mm, almofada de
queixo desce −7,4 mm efetivo/alarga +4,5 mm (zero avanço +Z),
borda da franja puxada ao arco FRINGE3 (lift máx. 14,6 mm);
travas olho y≥1,642 e boca |x|≤40 mm no bojo, blush conforma
pelo mesmo campo. Folha ref/base/atual Godot real dois drives:
neutra bochecha mais larga/redonda e franja mais reta, funda/
retirada rosto visivelmente mais redondo/cheio, perfil maçã
mais convexa, opening diff 0,00% (diff>12 neutra 1,23%, funda
2,48%, retirada 2,26%). Rejeitadas: dose fraca queixo/franja
só (quase igual), LAT16/FWD9 (hamster/bojo). GLB da árvore
`6e1cbbaa8d3ed0ba494d5ed10226dbd8`; rebake `A=0,22` default
byte-idêntico e `HF_ROUND_FACE=0` reproduz `260ccb17…`
(`cec4cdb`, gate dois sentidos). Medidas funda 151,0/retirada
45,9 mm, lateral 0,05, dobra 90/2,49, shaft_r 28,9; testes
mínimos+mixer 7/7 FAILURES 0, 0 SCRIPT ERROR. Residual:
queixo ainda pequeno vs referência, parede olho–boca longa,
disco/lasca marrom na funda, boca repouso mancha rosa,
mãos opening garra/pálidas, lateral ride/amazon.
**Oval cheio terço médio (2026-12-24, round24 Helium sobre
`381627c`, independente do round23 queixo/franja/boca — esse
chegou só relatório, zip pendente):** `HF_FACE_MID_FULL_ROUND=1`
geometria pura no `fix_face_source_005hf.py`: contorno externo
do terço médio +8,0 mm/lado máx. (2395 verts `skin.face.003`,
y≈1,628; maçã 90,4→98,3 mm em y=1,624) + volume +Z máx.
10,32 mm atrás do plano frontal (avanço global +Z 0,0), travas
y≤1,592/y≥1,656/|x|≤44 mm, blush conforma. Folha base/atual
Godot real dois drives: neutra/3-4 e funda/retirada com terço
médio visivelmente mais cheio/redondo, menos pera/sino, sem
hamster/quadrado (diff>12 neutra frente 0,47%, funda frente
0,96%/perfil 1,59%, retirada 0,78%, opening 0,00%). GLB da
árvore `5c93d414798aa039cd46ffb66e717f4b`; rebake `A=0,22`
default byte-idêntico e `HF_FACE_MID_FULL_ROUND=0` reproduz
`6e1cbbaa…` (`381627c`, gate dois sentidos). Medidas funda
151,0/retirada 45,9 mm, lateral 0,05, dobra 90/2,49, shaft_r
28,9; testes mínimos+mixer 7/7 FAILURES 0, 0 SCRIPT ERROR.
Residual: parede olho–boca longa/plana, queixo pequeno,
disco/lasca marrom na funda, boca repouso mancha rosa, franja
placa/dentada, mãos opening garra/pálidas.
**Queixo/franja/bolsa local (2026-12-24, pós-round24 sobre
`3220777`; round23 Helium só relatório, rota refeita aqui):**
`HF_FACE_CHIN_FRINGE=1` geometria pura: queixo desce −6,7 mm
máx. e alarga +7,2 mm/lado (zero avanço +Z), domo da franja
zmax 183,4→174,2 mm, borda da bolsa da boca (`boca.fonte`)
zmax 116,3→110,8 mm atrás do lábio. Folha base/atual Godot
real dois drives: queixo mais cheio/redondo neutra/3-4/perfil
e funda, franja de perfil menos viseira, opening 0,00%
(diff>12 neutra frente 0,42%/3-4 0,74%, funda frente 0,59%).
GLB da árvore `b9abeb6958bdda20689372f3fd57cbb5`; rebake
`A=0,22` default byte-idêntico e `HF_FACE_CHIN_FRINGE=0`
reproduz `5c93d414…` (`3220777`, gate dois sentidos).
Residual: parede olho–boca longa/plana, disco/lasca marrom na
funda, boca repouso mancha rosa, franja ainda placa.
**Parede/arco redondo local (2026-12-24, sobre `7cd6193`, Lucas:
Helium não melhora o rosto, melhorar local):**
`HF_FACE_ROUND_WALL_ARC=1` geometria pura no
`fix_face_source_005hf.py`: diagnóstico medido — largura já
~198 mm, mas parede olho–boca plana (centro/focinho ~26 mm à
frente da bochecha em y=1624) e degrau de silhueta
42→75→96 mm entre y=1568–1584. Arco mandíbula–queixo
+15,0 mm/lado máx. fecha o degrau (51→86→101 mm), maçã
+4,0 mm Z/−1,5 mm Y com teto z=148 mm; travas olho
(y≥1652), centro nariz/boca no dz, queixo sem avanço +Z,
zero cor/normal (blush conforma). Variantes rejeitadas na
folha: maçã +16 mm Z (lobo/focinho hamster de perfil) e
+8 mm Z (vinco). Folha base/atual Godot real dois drives:
frente/3-4/funda/retirada visivelmente mais redondas,
opening 0,00%. GLB da árvore
`6199281df338039c35af1efb723a2127`; rebake `A=0,22` default
byte-idêntico e `HF_FACE_ROUND_WALL_ARC=0` reproduz
`b9abeb69…` (`7cd6193`, gate dois sentidos). Residual:
parede ainda longa, disco/lasca marrom na funda, boca
repouso mancha rosa, franja placa/dentada, mãos opening
garra/pálidas, lateral ride/amazon.
**Arco queixo–mandíbula cheio local (2026-12-24, sobre
`e1d8e92`, Lucas autorizou sem parar):**
`HF_FACE_CHIN_ARC=1` geometria pura no
`fix_face_source_005hf.py`: medido queixo estreito
(xmax 27–29 mm em y=1540–1550) vs bochecha 101 mm em
y=1590 e degrau 60→99 mm entre y=1570–1580 — queixo
pequeno/pontudo descolado do arco das refs. Dose 1,8:
dx máx. 28,2 mm/lado no arco queixo–mandíbula, dy −5,3 mm,
queixo nunca avança +Z, trava olho y≥1652, zero
cor/normal. Maçã dz larga (+5/+8 mm, e +2 mm dose 0,4)
REJEITADA na folha: risco branco vertical na bochecha e
olho semicerrado torto — default `HF_FACE_CHIN_ARC_CHEEK=0`
(teto provado da maçã à frente, não repetir). Folha
ref/base/atual Godot real dois drives: terço inferior
visivelmente cheio/redondo frente/3-4/funda/retirada,
queixo fundido sem quadrado/hamster, olho intacto,
opening 0,00% (diff>12 neutra 0,98%, funda frente 1,89%,
retirada 0,95%). GLB `ca594e2bbb25ebcc69fee59e7056313c`;
rebake `A=0,22` default byte-idêntico (duas vezes) e
`HF_FACE_CHIN_ARC=0` reproduz `6199281d…` (`e1d8e92`,
gate dois sentidos). Medidas funda 151,0/retirada
45,9 mm, lateral 0,05, dobra 90°/2,49°, shaft_r funda
28,9 mm intactas; testes 7/7 PASS FAILURES 0, 0
SCRIPT ERROR. Residual: parede olho–boca ainda longa,
disco/lasca marrom na funda, boca repouso mancha rosa,
franja placa/dentada, mãos opening garra/pálidas,
lateral ride/amazon. Sem S25, 0.1 aberto.
**Bochecha baixa cheia local (2026-12-24, sobre
`621a79b`, Lucas: rosto redondo pelas refs, formato no
bake, Helium nao melhora o rosto):**
`HF_FACE_LOW_CHEEK=1` geometria pura no
`fix_face_source_005hf.py`: residual parede olho-boca
longa/plana; medido olho y=1635-1660, boca ~1584-1600,
bochecha z~142 mm vs centro/nariz z~160 mm em y=1620,
largura ja 98-101 mm (alargar mais = quadrado) e maca
ALTA dz e teto provado. Rota: massa da bochecha BAIXA
junto a boca como nas refs, campo cortado y<=1632
(abaixo do olho): dose default 1,25 = dz +10,0 mm,
dx +7,5 mm/lado, dy +2,5 mm, trava olho y>=1632,
centro nariz/boca |x|<=28 mm sem dz, teto z=152 mm,
zero cor/normal (blush conforma). Dose 0,75 sutil e
1,75 bojo/perfil pesado rejeitadas na folha. Folha
ref/base/atual Godot real dois drives: bochecha
visivelmente cheia/redonda frente/3-4/funda/retirada,
parede menos plana, olho intacto sem risco branco,
opening 0,00% (diff>12 neutra 0,87%, funda frente
1,99%, retirada 1,63%). GLB
`00049eef6082287f67eb678e7cb56fc5`; rebake `A=0,22`
default byte-identico (duas vezes, igual a variante
julgada) e `HF_FACE_LOW_CHEEK=0` reproduz
`ca594e2b...` (`621a79b`, gate dois sentidos). Medidas
funda 151,0/retirada 45,9 mm, lateral 0,05, dobra
90/2,49, shaft_r funda 28,9 mm intactas. Residual:
parede ainda longa (menor), disco/lasca marrom na
funda, boca repouso mancha rosa, franja placa/dentada,
maos opening garra/palidas, lateral ride/amazon. Sem
S25, 0.1 aberto.
**Olho baixo compacto local (2026-12-25, sobre `2d7264c`,
Lucas autorizou continuar sem parar; Helium nao melhora
o rosto, frente local):** `HF_FACE_EYE_LOW=1` geometria
pura no bloco final do `fix_face_source_005hf.py`:
residual parede olho-boca longa/plana, medido olho
y=1635-1660 e boca ~1584-1600 = 46 mm de parede vazia
(quase 2x a altura do olho); lift de massa na parede
(dy+8/dz+5 mm) foi sutil na folha e rejeitado, maca
alta/alargar sao tetos provados. Rota: complexo do olho
(socket/eye/lash/brow) desce 9 mm sem escala/deformacao,
blush desce 7 mm (bochecha corada ate perto da boca,
como nas refs) e borda da franja desce 8 mm com peso
suave (segue a sobrancelha, sem abrir testa); parede
46->37 mm, boca/queixo/contato runtime intocados, zero
cor/normal. Rejeitados: olho -6/-10 sem franja (abre
testa), olho/franja -6/-5,5 mm (ganho menor). Folha
ref/base/atual Godot real dois drives: rosto visivelmente
mais curto/compacto frente/3-4/funda/retirada, olho
grande/semicerrado intacto, opening 0,00% (diff>12
neutra 3,59%, funda frente 5,39%, retirada 5,89%).
GLB `e6a169e42bae58082ca97ec8a5999741`; rebake `A=0,22`
default byte-identico (duas vezes) e `HF_FACE_EYE_LOW=0`
reproduz `00049eef...` (`2d7264c`, gate dois sentidos).
Medidas funda 151,0/retirada 45,9 mm, lateral 0,05,
dobra 90/2,49, shaft_r funda 28,9 mm intactas; testes
7/7 PASS FAILURES 0, 0 SCRIPT ERROR. Residual: parede
ainda presente (menor), disco/lasca marrom na funda,
boca repouso mancha rosa, franja placa/dentada, maos
opening garra/palidas, lateral ride/amazon. Sem S25,
0.1 aberto.
**Queixo oval + franja em mechas local (2026-12-25, sobre
`f3b524a`, Lucas autorizou continuar sem parar nomeando a
ponta):** `HF_FACE_OVAL_CHIN_FRINGE=1` geometria pura no
bloco final do `fix_face_source_005hf.py`: residual terco
inferior quadrado/caixa (largura ~204 mm em y=1590-1600,
~201 mm em y=1580, queixo plano largo) + franja placa
retangular; refs blow_novas com bochecha cheia e taper
oval so abaixo da boca, franja com mechas pontudas. Rota:
cantos mandibula/queixo recuam -20 mm/lado (peso cheio
y<=1578, zero y>=1606; bochecha/olho/boca intocados,
centro |x|<=40 mm travado, queixo sem avanco +Z), canto
inferior sobe (max. +3,2 mm efetivos) e borda da franja
ganha mechas pontudas -9 mm, periodo 30 mm, so na faixa
da borda; blush conforma, zero cor/normal, contato
runtime intacto. Rejeitados na folha: taper ate y=1600
-12/-18 mm (pinca a bochecha na altura da boca) e
-26 mm (queixo estreito/prateleira). Folha ref/base/atual
Godot real dois drives, mesma camera, sem UI, body_010
oculto: queixo/mandibula visivelmente ovais e franja sem
placa frente/3-4/funda/retirada, olho grande/semicerrado
intacto, opening 0,00% (diff>12 neutra 1,55%, funda
frente 2,88%, funda 3/4 3,04%, retirada 2,77%). GLB
`22b0ee002df648c4ecac178d15eab522`; rebake `A=0,22`
default byte-identico (duas vezes, render igual a
variante julgada, diff max. 0,002%) e
`HF_FACE_OVAL_CHIN_FRINGE=0` reproduz `e6a169e4...`
(`f3b524a`, gate dois sentidos). Medidas funda
151,0/retirada 45,9 mm, lateral 0,05, dobra 90/2,49,
shaft_r funda 28,9 mm intactas; testes 7/7 PASS
FAILURES 0, 0 SCRIPT ERROR. Residual: parede olho-boca
ainda presente (menor), disco/lasca marrom na funda,
boca repouso mancha rosa, franja ainda dentada nas
laterais, maos opening garra/palidas, lateral
ride/amazon. Sem S25, 0.1 aberto.
**Bochecha vira + mecha lateral local (2026-12-25, sobre
`11b03e1`, Lucas autorizou continuar sem parar nomeando a
ponta):** `HF_FACE_CHEEK_TURN_HAIR=1` geometria pura no
bloco final do `fix_face_source_005hf.py`: residual parede
olho-boca plana ate a borda (z lateral 131-145 mm em
y=1590-1640, largura ~200 mm = placa larga) + mecha lateral
em cortina dentada; refs blow_novas com bochecha cheia no
centro virando pra tras na borda e cabelo emoldurando junto
ao rosto. Rota: borda lateral da bochecha recua -22 mm em Z
e -5 mm em X (peso |x|55->95 mm, faixa y=1578-1678,
centro/nariz/boca/olho intocados, queixo sem avanco) e mecha
lateral afunila -12 mm pra dentro, ponta sobe ate +4,2 mm;
blush conforma, zero cor/normal, boca.fonte/contato runtime
intocados. Rejeitados na folha: bochecha -14 mm (ganho
menor), -30 mm + cabelo -18 mm (oco/degrau no 3/4), boca de
repouso alargada em mouth/skin.lips (diff 0, invisivel) e
boca.fonte x1,15/y1,25 (mexe no selo: shaft_r retirada
25,3->22,8 mm). Folha ref/base/atual Godot real dois drives,
mesma camera, sem UI, body_010 oculto: rosto visivelmente
oval/menos placa e cabelo emoldurando frente/3-4/funda/
retirada/perfil, olho grande/semicerrado intacto, opening
0,00% (diff>12 neutra 2,29%, funda frente 2,65%, perfil
3,18%, retirada 2,76%). GLB
`54b6d23f39799ea5fdb6e9e6dd93a4c5`; rebake `A=0,22`
default byte-identico (duas vezes, render igual a variante
julgada, diff max. 0,073% na funda) e
`HF_FACE_CHEEK_TURN_HAIR=0` reproduz `22b0ee00...`
(`11b03e1`, gate dois sentidos). Medidas funda
151,0/retirada 45,9 mm, lateral 0,05, dobra 90/2,49,
shaft_r funda 28,9 mm intactas; testes 7/7 PASS FAILURES 0,
0 SCRIPT ERROR. Residual: parede olho-boca ainda presente
(menor), disco/lasca marrom na funda, boca repouso mancha
rosa, franja ainda dentada nas laterais, maos opening
garra/palidas, lateral ride/amazon. Sem S25, 0.1 aberto.
**Oval domo + bochecha baixa local (2026-12-25, sobre
`3c3991f`, Lucas autorizou noite toda sem parar; Helium nao
melhora o rosto, frente local):** `HF_FACE_OVAL_DOME=1`
geometria pura no bloco final do `fix_face_source_005hf.py`:
residual rosto nao redondo frente/perfil antes/depois da
insercao; medido franja/testa z=167-174 mm a frente do nariz
(160 mm) em y=1680-1740 (domo-placa vertical) e bochecha mais
larga na boca (xmax 99 mm y=1580-1620) que no olho (92 mm
y=1660), degrau 70->98 mm entre y=1560-1580 (caixa); refs
blow_novas com cranio/franja oval recuando e bochecha cheia no
olho/blush afunilando continuo ate o queixo. Rota dose 1: franja
recua -24 mm em Z subindo (peso z>85 mm, y=1660-1760, borda
intocada), topo do cabelo afunila -12 mm/lado, testa recua
-13,2 mm sob a franja, bochecha baixa afunila -14 mm/lado (peso
|x|62-92 mm, y=1562-1645, centro boca/nariz intocado); blush
conforma, olho grande/semicerrado intacto, queixo sem avanco,
boca.fonte/contato runtime intocados, zero cor/normal.
Rejeitados na folha: so domo (sutil), domo -32 mm (testa
afundada/mancha clara), preencher mandibula +9 mm (quadrado),
taper -11 mm (ganho menor). Folha ref/base/atual Godot real dois
drives, neutra/funda/retirada frente/perfil/3-4, mesma camera,
sem UI, body_010 oculto: rosto visivelmente oval frente/funda/
retirada e franja recuando no perfil, opening 0,00% (diff>12
neutra frente 1,51%, 3/4 1,65%, funda frente 1,75%, funda
perfil 2,76%, retirada frente 1,67%, retirada 3/4 3,05%). GLB
`d7b23689dc51ad0d27136719335eb530`; rebake `A=0,22` default
byte-identico (duas vezes, render igual a variante julgada) e
`HF_FACE_OVAL_DOME=0` reproduz `54b6d23f...` (`3c3991f`, gate
dois sentidos). Medidas funda 151,0/retirada 45,9 mm, lateral
0,05, dobra 90/2,49, shaft_r funda 28,9 mm (limite 29,8 mm fora
na insercao maxima aceito por Lucas) intactas; testes 7/7 PASS
FAILURES 0, 0 SCRIPT ERROR. Residual: parede olho-boca ainda
presente (menor), disco/lasca marrom na funda, boca repouso
mancha rosa, franja ainda dentada nas laterais, maos opening
garra/palidas, lateral ride/amazon. Sem S25, 0.1 aberto.
**Moldura + têmpora oval local (2026-12-25, sobre `65e3cb4`,
Lucas autorizou noite toda sem parar; frente local):**
`HF_FACE_FRAME_TEMPLE=1` geometria pura no bloco final do
`fix_face_source_005hf.py`: residual moldura de cabelo larga na
altura do olho (xmax 110 mm y=1620-1640 vs rosto 95 mm) e
prateleira de largura 87->95 mm entre y=1600-1620; refs
blow_novas com cabelo emoldurando junto ao rosto e silhueta oval
continua. Rota dose 1: mecha lateral frontal entra -14 mm/lado
(peso |x|88-108 mm, y=1560-1715, z>30 mm), bochecha alta/têmpora
afunila -11 mm/lado (peso |x|66-90 mm, y=1605-1692) e recua
-12 mm em Z na borda; blush conforma, olho/boca/queixo sem
avanco e contato runtime intocados, zero cor/normal. Rejeitados:
so cabelo (ganho menor), cabelo -20 mm (mecha sobre a bochecha),
taper -7 mm (menor). Folha ref/base/atual Godot real dois drives,
neutra/funda/retirada frente/perfil/3-4: rosto emoldurado/oval
frente/3-4/funda/retirada, opening 0,00% (diff>12 neutra frente
1,08%, 3/4 1,17%, funda frente 1,31%, funda perfil 1,68%,
retirada frente 1,31%). GLB `3fbfc25a1c9b64db8810e8ffadcb49f3`;
rebake `A=0,22` default byte-identico (duas vezes) e
`HF_FACE_FRAME_TEMPLE=0` reproduz `d7b23689...` (`65e3cb4`, gate
dois sentidos). Medidas funda 151,0/retirada 45,9 mm, lateral
0,05, dobra 90/2,49, shaft_r funda 28,9 mm intactas; testes 7/7
PASS FAILURES 0, 0 SCRIPT ERROR. Residual: parede olho-boca
ainda presente (menor), disco/lasca marrom na funda, boca
repouso mancha rosa, franja dentada nas laterais, maos opening
garra/palidas, lateral ride/amazon. Sem S25, 0.1 aberto.
**Olho junto + mecha de têmpora local (2026-12-25, sobre
`f52c1e9`, Lucas autorizou noite toda sem parar; frente local):**
`HF_FACE_EYE_FRAME=1` geometria pura no bloco final do
`fix_face_source_005hf.py`: residual olhos afastados (borda
externa |x|=63 mm num rosto de 89 mm) e têmpora exposta entre
franja e mecha lateral; refs blow_novas com olho grande junto ao
centro e mecha emoldurando a têmpora. Rota dose 1: complexo do
olho entra -4 mm/lado sem escala/deformacao, mechas laterais da
franja descem -12 mm junto a têmpora (peso |x|65-115 mm, z>95 mm,
y=1640-1740); boca/queixo sem avanco e contato runtime intocados,
zero cor/normal. Rejeitados na folha: domo extra -12 mm (sutil,
diff <=0,16%), bojo de bochecha +7 mm (olho aperta, focinho no
perfil), olho -6,5 mm (vesgo na funda). Folha ref/base/atual
Godot real dois drives, neutra/funda/retirada frente/perfil/3-4:
rosto mais compacto/emoldurado, olho grande/semicerrado intacto,
opening 0,00% (diff>12 neutra frente 1,37%, 3/4 1,51%, funda
frente 1,80%, retirada frente 2,03%). GLB
`9915721ab9617509daeb5f60812531d7`; rebake `A=0,22` default
byte-identico (duas vezes) e `HF_FACE_EYE_FRAME=0` reproduz
`3fbfc25a...` (`f52c1e9`, gate dois sentidos). Medidas funda
151,0/retirada 45,9 mm, lateral 0,05, dobra 90/2,49, shaft_r
funda 28,9 mm intactas; testes 7/7 PASS FAILURES 0, 0 SCRIPT
ERROR. Residual: parede olho-boca ainda presente (menor),
disco/lasca marrom na funda, boca repouso mancha rosa, franja
dentada nas laterais, maos opening garra/palidas, lateral
ride/amazon. Sem S25, 0.1 aberto.
**Oval frente/perfil local (2026-12-25, sobre `71344ed`, Lucas
autorizou noite toda; rosto ainda nao redondo antes/depois da
insercao):** `HF_FACE_OVAL_PROFILE=1` geometria pura no bloco final
do `fix_face_source_005hf.py`: medido testa/bochecha xmax 88-89 mm
com lados verticais, queixo xmax 55 mm em y=1540 e testa/franja
z=165-169 mm a frente do nariz (160 mm). Dose 1,2 julgada na folha:
moldura cabelo -7,2 mm/lado, franja -14,4 mm Z, testa -9,6,
mandibula -7,2 e queixo -18 mm/lado, testa -12 mm Z, nariz -7 mm Z,
arco mandibular +6 mm Z sem avancar a ponta do queixo, olho escala
1,08 (sobrancelha 1,04); blush conforma, boca/contato runtime
intocados, zero cor/normal. Rejeitados: dose 1,0 (ganho menor),
1,45 (queixo longo/estreito), olho 1,16 + arco de franja (testa em
M), nariz -10 + mandibula +10 Z (perfil invertido). Folha ref/base/
atual Godot real dois drives: oval claro frente/perfil/3-4 na neutra,
funda e retirada, opening 0,00% (diff>12 neutra frente 3,00%,
perfil 1,67%, 3/4 4,01%; funda frente 3,51%; retirada frente
3,67%). GLB `abf791866bce39a4bf86d202a231f841`; rebake `A=0,22`
default byte-identico (duas vezes) e `HF_FACE_OVAL_PROFILE=0`
reproduz `9915721a...` (`71344ed`, gate dois sentidos). Medidas
funda 151,0/retirada 45,9 mm, lateral 0,05, dobra 90/2,49,
shaft_r funda 28,9 mm intactas; testes 7/7 PASS FAILURES 0,
0 SCRIPT ERROR. Residual: parede olho-boca menor, disco/lasca
marrom na funda, boca repouso mancha rosa, franja dentada nas
laterais, maos opening garra/palidas, lateral ride/amazon. Sem
S25, 0.1 aberto.
**Rosto redondo 3 local (2026-12-25, sobre `3ce10fd`, Lucas
autorizou palavra fresca continuar na ponta sem parar; varB dose
1,4 julgada em scratch e integrada):** `HF_FACE_ROUND3=1`
geometria pura no bloco final do `fix_face_source_005hf.py`:
medido tempora xmax 89 mm em y1620-1660 era o ponto mais largo
com lados verticais (bochecha 83), queixo 44 mm em y1540
achatado = caixa, testa z_c 162 mm a frente do nariz 153.
Dose 1,4: tempora -15,4 mm/lado, moldura cabelo -9,8, franja
-14 Z, testa -16,8 Z, bochecha +4,2 mm x e +9,8 Z (arco vira o
ponto mais largo: 84 mm em y1600), mandibula -5,6, queixo
-11,2/lado, sublabial +7 Z sem avancar a ponta do queixo,
sobrancelha x*0,97; blush conforma, boca/contato runtime
intocados, zero cor/normal. Rejeitados: dose 1,0 (ganho
menor), franja retificada (pico central em M, feio), dose 1,8
(hamster leve + queixo estreito). Folha ref/base/atual Godot
real dois drives: oval claro frente/3-4/funda/retirada sem
hamster/quadrado/esqueletico, opening 0,00% (diff>12 neutra
frente 2,68%, perfil 3,21%, 3/4 3,80%; funda frente 3,76%;
retirada frente 3,91%). GLB `50d0f2a3ed6f1b6c91a2702f9927d44c`
(geometria identica a varB scratch `0a599f97`, maxdiff 0,0 mm);
rebake `A=0,22` default byte-identico (duas vezes) e
`HF_FACE_ROUND3=0` reproduz `abf79186...` (`3ce10fd`, gate dois
sentidos). Medidas funda 151,0/retirada 45,9 mm, lateral 0,05,
dobra 90/2,49, shaft_r funda 28,9 mm intactas (limite 29,8 fora
aceito, nao encolhido); testes 7/7 PASS FAILURES 0, 0 SCRIPT
ERROR. Residual: perfil nariz pontudo saliente + testa alta,
parede olho-boca plana menor, disco/lasca marrom na funda,
boca repouso mancha rosa/pequena, franja dentada em M, maos
opening garra/palidas, lateral ride/amazon. Sem S25, 0.1
aberto, nao perfeito.
**Massa do perfil reconstruida (2026-12-25, sobre `656ec44`, Lucas
autorizou palavra fresca nomeando a ponta; varK julgada em
scratch/rosto-midface-2026-12-25 e integrada):** `HF_FACE_MIDFACE=1`
geometria pura no bloco final do `fix_face_source_005hf.py`, zero
cor/normal. Medido na base `50d0f2a3`: parede centro/bochecha
z155-162 mm em y1580-1660, labios z113, queixo z133, nariz prim
z153 x+-5 = focinho longo no perfil, labio/queixo 40 mm atras da
parede (dose perfil/franja <=1,5 sutil, >=suavizar franja feia: teto
da rodada rosto-perfil3). Parede recua 28 mm em Z com largura X
frontal preservada (redondo de frente intacto), nariz prim curto/
largo com massa (z153->127, x*2), sobrancelha -10 Z, olho -4 Z
(grande/semicerrado intacto), blush conforma; cabelo/franja, boca e
contato runtime intocados, queixo nao avanca. Rejeitados: 18 mm
(focinho residual), cabelo -12 Z (testa exposta/laco preto), testa
-8/-14 Z (mancha coracao na testa), locks descendo (faixa preta
ondulada). Folha ref/base/atual Godot real dois drives: focinho some
no perfil/3-4, olho grande de frente, opening 0,00% (diff>12 neutra
frente 1,50%, perfil 6,10%, 3/4 3,17%; funda frente 4,49%; retirada
3/4 5,68%). GLB `3afb90fb8944ee16a1c100b3bd686379` (geometria
identica a varK scratch `b3725c53`, maxdiff 0,0 mm); rebake `A=0,22`
default e `HF_FACE_MIDFACE=0` reproduz `50d0f2a3...` (`656ec44`)
byte-identico (gate dois sentidos). Medidas funda 151,0/retirada
45,9 mm, lateral 0,05, dobra 90/2,49, shaft_r funda 28,9 mm
intactas (limite 29,8 fora aceito, nao encolhido); testes 7/7 PASS
FAILURES 0, 0 SCRIPT ERROR. Residual: franja dentada/vao da testa,
parede olho-boca menor, disco/lasca marrom na funda, boca repouso
mancha rosa/pequena, maos opening garra/palidas, lateral
ride/amazon. Sem S25, 0.1 aberto, nao perfeito.
**Cap de franja assado (2026-12-25, sobre `c45c423`, Lucas autorizou
continuar sem parar; varD julgada em scratch/rosto-franja-arco-2026-12-25
e integrada):** `HF_FACE_FRINGE_CAP=1` massa de cabelo autorada no bloco
final do `fix_face_source_005hf.py` (rota malha43, cap de escalpo sob os
locks; nao dose de lock: J/L faixa preta ondulada, teto provado). Medido
na base `3afb90fb`: locks frontais z155-160 com vaos entre mechas expondo
a testa pele z153 em toda a altura (franja dentada/vao central palido);
ponta y1661-1667, sobrancelha y1657-1667, olho topo y1652. Cap de 406
verts segue a testa (skin_z+9 mm, piso z apos suavizar), borda em arco
y1660 centro -> y1674 laterais, x+-75, topo y1772, material/pesos do
cabelo Mint; olho/sobrancelha/boca/contato runtime intocados. Rejeitados:
A borda reta y1670+3 mm e B arco+5 mm (vao palido residual), C arco+7 mm
(furos palidos). Folha ref/base/atual Godot real dois drives: franja
solida em arco frente/perfil/3-4/funda/retirada, opening 0,00% (diff>12
neutra frente 1,67%, perfil 0,75%, 3/4 1,50%; funda frente 1,72%;
retirada frente 2,01%). GLB `77a9c388fbf368c6cad203e82fbd06f0` (cap
identico a varD scratch `f3422376`, maxdiff 0,0 mm); rebake `A=0,22`
default byte-identico (duas vezes) e `HF_FACE_FRINGE_CAP=0` reproduz
`3afb90fb...` (`c45c423`) byte-identico (gate dois sentidos). Medidas
funda 151,0/retirada 45,9 mm, lateral 0,05, dobra 90/2,49, shaft_r funda
28,9 mm intactas (limite 29,8 fora aceito, nao encolhido); testes 7/7
PASS FAILURES 0, 0 SCRIPT ERROR. Residual: borda da franja em faixa
reta (detalhe de mecha menor), parede olho-boca menor, disco/lasca
marrom na funda, boca repouso mancha rosa/pequena, maos opening
garra/palidas, lateral ride/amazon. Sem S25, 0.1 aberto, nao perfeito.
**Borda da franja em mechas (2026-12-25, sobre `7a9612b`, Lucas
autorizou continuar sem parar nomeando a ponta; varD julgada em
scratch/rosto-mecha-borda-2026-12-25 e integrada):**
`HF_FACE_FRINGE_STRAND=1` geometria pura no bloco do cap em
`fix_face_source_005hf.py`, zero cor: ponta de mecha desce
6 mm (tri^1.5, periodo 24 mm) desvanecendo nas 4 primeiras
linhas -- vale fica no arco atual, borda nunca sobe acima dele,
vao palido nao reabre -- mais crista Z +1,5 mm nas colunas de
ponta desvanecendo em 6 linhas (separacao por relevo, nao dose
de lock). Rejeitados na folha Godot real dois drives: A amp
4 mm (invisivel, diff 0,00%), B amp 6 sem crista (ganho menor
no perfil), C amp 8/periodo 20 mm (serrilhada/coroa). Folha
ref/base/atual, mesma camera, body_010 oculto: borda deixa a
faixa reta/capacete e le pontas de mecha frente/3-4/funda/
retirada, sobrancelha/olho intactos, opening 0,00% (diff>12
neutra frente 0,18%, perfil 0,22%, funda frente 0,32%,
retirada frente 0,31%). GLB `05eb10c1555131e792cea31f5d025f80`
(cap maxdiff ~0,0 mm vs varD scratch `27dc36b2`); rebake
`A=0,22` default byte-identico (duas vezes) e
`HF_FACE_FRINGE_STRAND=0` reproduz `77a9c388...` (`7a9612b`)
byte-identico (gate dois sentidos). Medidas funda
151,0/retirada 45,9 mm, lateral 0,05, dobra 90/2,49, shaft_r
funda 28,9 mm intactas (limite 29,8 fora aceito, nao
encolhido); testes 7/7 PASS FAILURES 0, 0 SCRIPT ERROR.
Residual: parede olho-boca menor/plana, blush pontual, disco/
lasca marrom na funda, boca repouso mancha rosa/pequena, olho
neutro redondo, maos opening garra/palidas, lateral
ride/amazon. Sem S25, 0.1 aberto, nao perfeito.
**Bochecha+queixo+macã (2026-12-25, sobre `32eef6c`, Lucas:
"o rosto ta quebrado", foco bochecha/queixo/maca sem hamster):**
defeitos da folha inteira: parede plana sem arco continuo
maca->bochecha->mandibula, terco inferior retangular palido
(boca y1584-1606, queixo y1532 fundo chato z133), discos de
blush de borda dura cobrindo olho-nariz (mascara), nariz prim
y1633-1651 na altura do olho e z120-127 atras da parede z130
(invisivel), franja capacete, disco/lasca na funda.
`HF_FACE_CHEEK_CHIN=1` no bloco final do
`fix_face_source_005hf.py`: arco LATERAL em X puro (zero +Z na
maca -- teto provado risco branco/olho torto/focinho), maca
+7 mm/lado (sino y1620), bochecha baixa +3,5 mm, canto
mandibular -6 mm, cantos do queixo sobem 9 mm, ponta do queixo
sobe 5 mm sem avancar, terco inferior recua 6 Z; nariz desce
22 mm/projeta +8 Z; disco do blush desce 12 mm/sai 6/achata
Y x0,78/conforma pelo arco, alpha COLOR_0 so suaviza borda do
detalhe (0,34*(1-r2)^1,2). Olho/boca.fonte/lips/contato
runtime intocados (bochecha de contato segue runtime).
Folha Godot real dois drives: rosto redondo continuo
frente/perfil/3-4/funda/retirada, mascara some, nariz legivel,
sem hamster/quadrado/esqueletico (diff>12 neutra frente 3,21%,
perfil 3,40%, 3/4 3,13%, funda frente 4,50%, retirada frente
4,85%, opening 0,00%). Rejeitados: dose arco 1,5 (bojo lateral
hamster), taper mandibula -10/dose 1,4 (esqueletico), arco sem
suavizar borda do blush (manchas). GLB
`573544b6eae7f8534f0561d4d4e10e7e`; rebake `A=0,22` default
byte-identico duas vezes e `HF_FACE_CHEEK_CHIN=0` reproduz
`fa0ab261...` (`32eef6c`) byte-identico (gate dois sentidos).
Medidas funda 151,0/retirada 45,9 mm, lateral 0,05, dobra
90/2,49, shaft_r funda 28,9 mm intactas (29,8 fora aceito, nao
encolhido); testes 7/7 PASS FAILURES 0, 0 SCRIPT ERROR.
Residual: queixo ainda longo/palido, boca repouso rosa/pequena,
franja capacete, disco/lasca funda, blush agora discreto,
maos opening, lateral ride/amazon. Sem S25, 0.1 aberto, nao
perfeito.
**Moldura lateral do cabelo (2026-12-25, sobre `6393a06`
autorizado por Lucas, foco boca/disco/parede/franja, um residual):**
defeitos da folha inteira: franja capacete sem moldura lateral
(ref emoldura a bochecha ate a mandibula; jogo expoe parede
larga/palida, cabelo lateral atras do ombro), boca repouso
rosa/pequena, disco/lasca marrom na funda, parede olho-boca
plana/manchada. Entra `HF_FACE_SIDE_FRAME=1` (bloco final do
`fix_face_source_005hf.py`, massa de cabelo autorada na fonte,
familia do cap aceito): painel por lado seguindo a pele
(skin_z+9 mm), ponta de mecha interna descendo a y1530 ao lado
da bochecha (LEN 1,2), ZLIFT 0,025 poe a mecha a frente do
plano da bochecha (zmax 130); olho xmax 61 fora do painel
(xin 62), boca/contato runtime intocados. Folha Godot real dois
drives: moldura limpa frente/3-4/funda/retirada, sem lasca
(diff>12 neutra frente 0,80%, perfil 0,46%, 3/4 0,96%, funda
frente 0,34%, retirada frente 0,39%, opening 0,00%).
Rejeitadas: painel atras da bochecha sutil 0,52%; LEN 1,4 barra
preta; XIN 66 sutil; ZLIFT 0,04 lascas pretas furando a
bochecha na funda; `HF_FACE_SKIN_SMOOTH_PCT` 65/92 (suavizar
COLOR_0 da pele) sutil 0,07%/0,19% -- mancha e o disco de
blush, nao a pele; default 0. GLB
`e442fafb2447c43590e7bb386f9f9ade`; rebake `A=0,22` default
byte-identico duas vezes e `HF_FACE_SIDE_FRAME=0` reproduz
`43185ab5...` (`6393a06`) byte-identico (gate dois sentidos).
Medidas funda 151,0/retirada 45,9 mm, lateral 0,05, dobra
90/2,49, shaft_r funda 28,9 mm intactas (29,8 fora aceito, nao
encolhido). Testes SceneTree 7/7 FAILURES 0, 0 SCRIPT ERROR.
Residual: boca repouso rosa/pequena, disco/lasca funda, parede
plana/manchada (blush), franja capacete residual, maos opening,
lateral ride/amazon. Sem S25, 0.1 aberto, nao perfeito.
**Curva continua 3 -- alvo suave sem nos + wrap (2026-12-25,
sobre `27c358b` autorizado por Lucas: ainda rosto quadrado,
pontes retas, degraus -- redondo, curva continua; folha em
scratch/rosto-curva3-2026-12-25):** diagnostico medido
(skin.face.003): dx/10mm acelera +8,9/+11,0/+14,2 em
y1580-1600 e para brusco +3,1/+2,6/+1,5 (quina da bochecha),
plato vertical xmax 78,7-82,9 y1610-1640, plato de tempora
xmax ~65 constante y1690-1710, fundo do queixo plano ymin
1538 em |x|<25 com salto +22 mm em |x|30, moldura do cabelo
reta x54-98, franja reta com ponta central em V, parede da
bochecha plana. Mecanismo diferente de OVAL_CURVE/CURVE2:
alvo analitico suave sem nos (gaussiana assimetrica max
80 mm y1638; interp linear entre nos = pontes retas) como
escala multiplicativa da secao, `HF_FACE_CURVE3=1` geometria
pura no bloco final do `fix_face_source_005hf.py`, mais wrap
cilindrico da bochecha (lados recuam dz ate -12 mm com
|x|^3, blush conforma), fundo do queixo em U parabolico
(cantos +14 mm, centro -2 mm; queixo nunca avanca +Z),
moldura afunilando nas duas pontas (dx ate 11 mm), franja
em arco 9 mm sem ponta em V, testa/franja recuam 10 mm em
perfil, underside do maxilar em arco concavo 8 mm. Olho/
boca/nariz/morphs e contato runtime intocados, zero cor/
normal. Folha Godot real dois drives: oval continuo frente/
3-4/retirada, quina e plato somem, sem hamster/esqueletico,
olho grande semicerrado intacto, opening 0,00% (diff>12
neutra frente 1,71%, perfil 1,76%, 3/4 1,79%, funda 2,28%,
retirada 2,17%). Rejeitadas: A dose 0,7 (ganho menor), C
dose 1,25/chin18/wrap16 (pinca na bochecha, cunha na
tempora). GLB `4db0f1bace4962b582b93c6a147aa943`; rebake
`A=0,22` default byte-identico duas vezes e
`HF_FACE_CURVE3=0` reproduz `107f7e91...` (`27c358b`, gate
dois sentidos). Medidas funda 151,0/retirada 45,9 mm,
lateral 0,05, dobra 90/2,49, shaft_r funda 28,9 intactas
(29,8 fora aceito, nao encolhido). Testes SceneTree 7/7
FAILURES 0, 0 SCRIPT ERROR. Residual: franja capacete
residual, perfil parede/espinho de queixo, boca repouso
rosa/pequena, disco/lasca marrom na funda, parede/blush
retangular, maos opening garra/palidas, lateral ride/
amazon. Sem S25, 0.1 aberto, nao perfeito.
**Curva continua 4 -- moldura superior + rosto curto/redondo
(2026-12-25, sobre `b0ef18c` autorizado por Lucas: ainda rosto
quadrado, pontes retas, degraus -- redondo; folha em
scratch/rosto-curva4-2026-12-25):** diagnostico medido
(skin.face.003): ombro dx/10mm +8,6/+8,7/+7,5 ate y1610 e para
brusco +0,8/+1,6/-2,2, pinca de tempora -5,3/-8,7 y1670-1680
com salto +2,9/+5,2 y1700-1710, parede da testa plato z143-145
y1660-1680, franja x+-75 z158 prateleira com borda inferior
reta, moldura lateral x54-98 reta. `HF_FACE_CURVE4=1` geometria
pura no bloco final do `fix_face_source_005hf.py`: wrap
cilindrico da franja (laterais recuam dz ate -30 mm com |x|^2),
borda inferior em arco escalopado (sobe ate ~16 mm), moldura
lateral em oval (pontas pra dentro dx ate 9,9 mm) com wrap z,
ombro/tempora pra alvo gaussiano C-infinito faixa y1585-1735
(dose 1,3, dx ate 10,2 mm, blush conforma), testa em arco
convexo de perfil (recuo ate -4,7 mm medido), rosto inferior
mais largo (+9 mm na borda, janela seno y1535-1645) e queixo
sobe 10 mm sem avancar +Z (rosto curto/redondo). Olho/boca/
nariz/morphs e contato runtime intocados, zero cor/normal.
Folha Godot real dois drives: frente/3-4/perfil mais redondos,
franja sem linha reta, olho grande semicerrado intacto,
opening 0,00% (diff>12 neutra frente 1,91%, perfil 2,02%,
3/4 2,14%, funda frente 2,54%, funda perfil 3,52%, retirada
frente 2,31%). Rejeitadas: A/B/C so moldura superior sutil
(diff 0,3-1,2%); E forte demais (bochecha hamster, xmax
92 mm). GLB `4ddf7d3c88b774bf7716ccc144df92a4`; rebake
`A=0,22` default byte-identico ao julgado (env da variante D
== defaults, cmp limpo) e `HF_FACE_CURVE4=0` reproduz
`4db0f1ba...` (`b0ef18c`, gate dois sentidos). Medidas funda
151,0/retirada 45,9 mm, lateral 0,05, dobra 90/2,49, shaft_r
funda 28,9 intactas (29,8 fora aceito, nao encolhido). Testes
SceneTree 7/7 FAILURES 0, 0 SCRIPT ERROR. Residual: disco/
lasca marrom na funda, boca de repouso rosa/pequena, blush
retangular, perfil espinho de queixo, franja capacete
residual, maos opening garra/palidas, lateral ride/amazon.
Sem S25, 0.1 aberto, nao perfeito.
**Blush oval assado na pele (2026-12-25, sobre `f2fbcd1`
autorizado por Lucas: rosto redondo curva continua; folha em
scratch/rosto-blush-oval-2026-12-25):** diagnostico medido:
blush era placa decalque `rosto.blush` 350v/prim (97x42 mm,
alpha pico 0,339 em x38/y1614) -- triangulacao grossa
interpolando alpha linear = mancha retangular com bordas retas
e degraus na neutra/funda (remendo planar). Detalhe de
superficie e bake na malha: `HF_BLUSH_OVAL=1` bloco final do
`fix_face_source_005hf.py`, campo oval analitico C-infinito no
COLOR_0 da `skin.face.003` densa (dois gaussianos sob os olhos,
centro +-36/1616, rx17,5 ry10,5 mm, tilt 0,18, dose 0,9 pico
0,551, rosa 0,97/0,58/0,58 misturado sobre a pele), alpha da
placa -> 0. Geometria/morphs/contato runtime intocados (blush
segue a bochecha por skinning/morph da pele); olho/boca/nariz
fora do campo. Folha Godot real dois drives: retangulos e
degraus somem frente/perfil/3-4/funda/retirada, blush oval
difuso como a referencia, olho grande semicerrado intacto,
opening 0,00% (diff>12 neutra frente 0,85%, perfil 0,86%,
3/4 0,82%, funda frente 2,23%, retirada frente 2,12%).
Rejeitadas: A/B/C campo largo rx34 (mascara rosa no rosto
inteiro), D rx19/dose1,0 (banda suave larga/forte), E
rx16/dose0,8 (discreto demais). GLB
`afc625c71f5614e8d58b1934a722a224`; rebake `A=0,22` default
byte-identico duas vezes e ao julgado (cmp limpo) e
`HF_BLUSH_OVAL=0` reproduz `4ddf7d3c...` (`f2fbcd1`, gate dois
sentidos). Medidas funda 151,0/retirada 45,9 mm, lateral 0,05,
dobra 90/2,49, shaft_r funda 28,9 intactas (29,8 fora aceito,
nao encolhido). Testes SceneTree 7/7 FAILURES 0, 0 SCRIPT
ERROR. Residual: disco/lasca marrom na funda, boca de repouso
rosa/pequena, franja capacete residual, perfil espinho de
queixo, maos opening garra/palidas, lateral ride/amazon. Sem
S25, 0.1 aberto, nao perfeito.
**Franja principal em arco de mechas (2026-12-25, sobre
`bcdcf46` autorizado por Lucas: rosto redondo curva continua;
folha em scratch/rosto-residual-2026-12-25):** diagnostico
medido: a franja capacete era a massa principal do cabelo
(HAIRF prim0, 11992v) com borda inferior frontal RETA
y1645-1651 em x-55..55, z155-160 -- rodadas anteriores so
moldaram a prim1 de mechas. `HF_FACE_FRINGE_MAIN=1` bloco
final do fix: borda da prim0 em arco (sobe 16 mm nas laterais)
+ escalope de mecha 10 mm + wrap cilindrico z -25 mm nas
laterais, espinho central da prim1 sobe 10 mm; geometria pura,
zero cor/normal, olho/boca/pele/morphs/contato runtime
intocados, franja nunca desce sobre o olho. Folha Godot real
dois drives: linha reta do capacete some frente/3-4/perfil/
funda/retirada, testa/temporas abertas, olho grande
semicerrado intacto, opening 0,00% (diff>12 neutra frente
1,51%, 3/4 1,46%, perfil 0,96%, funda 2,46%, retirada 2,96%).
Rejeitadas: arco de mandibula A/B/C (sutil a quadrado, teto
round26), franja D (modesta) e F (testa exposta/escalpo).
Sondas: lascas pretas da bochecha persistem sem cabelo e com
solda de duplicados -- buracos na pele (loop de fronteira
x+-65/y1596), rota futura costura topologica. GLB
`f4e3670d157de290cc438663bbec68ca`; rebake `A=0,22` default
byte-identico duas vezes e ao julgado (cmp limpo) e
`HF_FACE_FRINGE_MAIN=0` reproduz `afc625c7...` (`bcdcf46`,
gate dois sentidos). Medidas funda 151,0/retirada 45,9 mm,
lateral 0,05, dobra 90/2,49, shaft_r funda 28,9 intactas
(29,8 fora aceito, nao encolhido). Testes SceneTree 7/7
FAILURES 0, 0 SCRIPT ERROR. Residual: disco/lasca marrom na
funda, lascas pretas/buracos na bochecha, boca de repouso
rosa/pequena, perfil espinho de queixo, maos opening
garra/palidas, lateral ride/amazon. Sem S25, 0.1 aberto, nao
perfeito.
**Lascas pretas da bochecha = cabelo atravessando a casca
(2026-12-25, sobre `912e8b7` autorizado por Lucas: casca continua
OU moldura abraca; folha em scratch/bochecha-casca-2026-12-25):**
sondas: fairing laplaciano da faixa dobrada da `skin.face.003`
(y1592-1600, x+-65, 791 verts/10 mm contra ~340) nao remove as
lascas; sem cabelo elas somem, sem blush persistem; projecao
frontal sem gap e pesos/morphs dos 582 duplicados identicos --
nao e buraco da pele, e cabelo (HAIRF prim0 massa 375 verts +
prim2/3 mechas laterais 61+61 na caixa da bochecha, z55-130)
furando a casca por dentro. `HF_CHEEK_HAIR_CLEAR=1` bloco final
do fix (rota moldura): cabelo lateral recua atras da casca
(dz -26 mm, dx +4 mm p/ fora, campo suave |x|>42/y1552-1652/
z>48), franja prim1 intocada; pele/olho grande semicerrado/
boca/queixo sem avanco/morphs/contato runtime intocados, rosto
redondo curva continua sem quadrado/hamster. Folha Godot real
dois drives: lascas somem neutra frente/perfil/3-4, funda e
retirada; opening 0,00% (diff>12 neutra frente 0,40%, 3/4
1,74%, perfil 0,56%, funda frente 0,18%, retirada 3/4 1,88%).
Rejeitadas: fairing A/B da casca (lascas persistem), moldura
larga D (dz-16/dx+10, cabelo pesa na frente). GLB
`4fd8f06edd0048230b971558e3974ddf`; rebake `A=0,22` default
byte-identico duas vezes e ao julgado (cmp limpo) e
`HF_CHEEK_HAIR_CLEAR=0` reproduz `f4e3670d...` (`912e8b7`, gate
dois sentidos). Medidas funda 151,0/retirada 45,9 mm, lateral
0,05, dobra 90/2,49, shaft_r funda 28,9 intactas (29,8 fora
aceito, nao encolhido). Testes SceneTree 7/7 FAILURES 0, 0
SCRIPT ERROR. Residual: disco/lasca marrom na funda, fenda
marrom triangular na retirada 3/4, boca de repouso rosa/pequena,
perfil espinho de queixo, maos opening garra/palidas, lateral
ride/amazon. Sem S25, 0.1 aberto, nao perfeito.
**Volume redondo 3D + cobertura frontal do flare (2026-12-25,
sobre `d6b7e5d` autorizado por Lucas: rosto amassado achatado
estranho, degraus, nao redondo -- volume redondo manda,
cobertura so sem achatar; folha em
scratch/bochecha-flare-2026-12-25):** diagnostico medido
(skin.face.003, GLB `4fd8f06e`): frente da bochecha e placa
plana (z frontal 115-128 mm de x0 a x70 em y1595-1625, penhasco
pra 57 mm em x80), xmax salta 49,6->88,3 mm de y1570 a y1610
(prateleira), queixo centro z121,5 em y1570 contra z60,4 em
y1560 (espinho). `HF_FACE_VOLUME3D=1` bloco final do fix,
geometria pura: wrap elipsoidal da casca frontal (z recua
56 mm x |x/85|^2,4, fade sob o olho, centro/boca/nariz
intactos), silhueta afunila pra oval continua (taper 1,2, alvo
por faixa y), espinho do queixo recua 8 mm (nunca avanca).
Runtime `COL_FWD_MM=10` em `_blow_cavity`: contato projeta a
bochecha p/ frente (-axis) ao redor do anel/flare, peso
gaussiano no selo, gate inclui retirada; neutra byte-igual a
variante sem fwd, nada congelado em forma. Folha Godot real
dois drives: neutra frente/perfil/3-4 oval redonda sem placa,
funda bochecha abraca o anel com manchas menores, retirada
redonda, opening 0,00% (diff>12 neutra frente 1,25%, perfil
2,39%, 3/4 1,66%, funda frente 3,37%, retirada frente 2,16%).
Rejeitadas: wrap32 sem taper (sutil), fairing laplaciano
posicao+cor (riscos pretos na bochecha, feio), COL_FWD=20
(degrau na bochecha), wrap64/taper1,4 (estreito demais, fenda
retirada mais escura). GLB `f23d82193c4858d147a2f4558fd66b4e`;
rebake `A=0,22` default byte-identico ao julgado (cmp limpo) e
`HF_FACE_VOLUME3D=0` reproduz `4fd8f06e...` (`d6b7e5d`, gate
dois sentidos); `COL_FWD_MM=0` volta a cobertura radial.
Medidas funda 151,0/retirada 45,9 mm, lateral 0,05, dobra
90/2,49, shaft_r funda 28,9 intactas (29,8 fora aceito, nao
encolhido). Testes SceneTree 7/7 FAILURES 0, 0 SCRIPT ERROR.
Residual: disco marrom na funda (menor, nao fechou), linha de
degrau horizontal na bochecha, fenda marrom na retirada, boca
de repouso linha rosa, espinho de queixo no perfil, parede
menor/plana, maos opening garra/palidas, lateral ride/amazon.
Sem S25, 0.1 aberto, nao perfeito.
**Oval continua 2 (2026-12-25, sobre `572d3f1` autorizado por
Lucas: rosto amassado/achatado/degraus/nao redondo/feio; folha em
scratch/rosto-curva-continua-2026-12-25):** diagnostico medido
(skin.face.003, GLB `f23d8219`): xmax salta 64,9->73,1->82,4 mm
de y1590 a y1610 (prateleira na altura da boca) e fica reto
82-84 mm ate y1670 (lados retos); z frontal x60-75 salta
39,8 (y1600) -> 91,4 mm (y1605), degrau horizontal.
`HF_FACE_OVAL2=1` bloco final do fix, geometria pura zero
cor/normal: silhueta remapeada pra oval continua (xmax alvo por
faixa y, S=1,25, mandibula/bochecha baixa mais estreitas,
centro/boca/olho intactos) + wrap gradual da borda da bochecha
16 mm x (|x|/80)^2. Contato runtime intacto, queixo sem avanco.
Folha Godot real dois drives: funda/retirada contorno inferior
redondo sem placa quadrada, neutra/perfil/3-4 sem regressao,
opening 0,00% (diff>12 funda frente 2,38%, funda perfil 3,36%,
retirada frente 1,91%, neutra frente 0,72%). Rejeitadas:
S=0,55 (sutil), S=1,0 sem/com wrap10 (ganho menor que D).
GLB `c246acc3738f62efe4cfe8df599c7632`; rebake `A=0,22` default
byte-identico ao julgado e `HF_FACE_OVAL2=0` reproduz
`f23d8219...` (`572d3f1`, gate dois sentidos). Medidas funda
151,0/retirada 45,9 mm, lateral 0,05, dobra 90/2,49, shaft_r
funda 28,9 intactas. Residual: linha de degrau horizontal
(banda de cor y1595), disco marrom na funda, fenda marrom na
retirada, boca de repouso linha rosa, espinho de queixo no
perfil, parede menor/plana, maos opening garra/palidas, lateral
ride/amazon. Sem S25, 0.1 aberto, nao perfeito.
**Domo redondo 3D da bochecha (2026-12-25, sobre `e811bbe`
autorizado por Lucas mesmo com aviso: rosto amassado/achatado/
estranho, degraus, nao redondo, feio -- volume sem achatar;
folha em scratch/rosto-redondo3d-2026-12-25):** diagnostico
medido (skin.face.003, GLB `c246acc3`): frente da bochecha
x40-60 e placa vertical z~100-103 mm de y1585 a y1640; lateral
x60-75 so aparece a frente em y1615 (z20,5 em y1610 -> 75,9 mm),
penhasco/degrau horizontal na bochecha baixa, casca lateral
recuada e silhueta estreita embaixo (xmax 53,9 em y1595 ->
72,5 mm em y1615). `HF_FACE_DOME3D=1` bloco final do fix,
geometria pura zero cor/normal: domo convexo da bochecha
16 mm (centro/boca/olho/queixo com fade), preenchimento da
casca lateral recuada 30 mm em y~1603, alargamento da
bochecha 5 mm + bochecha baixa 7 mm -- volume soma, nada
achata/recua, queixo nunca avanca, contato runtime intacto.
Folha Godot real dois drives: neutra frente/3-4 contorno
inferior redondo com massa, funda bochecha abraca o anel mais
larga/redonda, retirada 3/4 massa continua, opening 0,00%
(diff>12 neutra frente 1,00%, perfil 1,28%, 3/4 0,96%, funda
frente 2,52%, funda perfil 5,45%, retirada frente 2,30%,
retirada 3/4 2,69%). Rejeitadas: A dome8/fill14/out2 (sutil),
B dome13/fill22/out4 e C dome18/fill30/out6 (ganho menor que
F, sem alargar a bochecha baixa), D fill30 faixa z larga
(sonda), E = B+outlow7 (ganho menor que F). GLB
`690888b3f791490b5905f55255ee2c15`; rebake `A=0,22` default
byte-identico duas vezes e ao julgado (cmp limpo) e
`HF_FACE_DOME3D=0` reproduz `c246acc3...` (`e811bbe`, gate
dois sentidos). Medidas funda 151,0/retirada 45,9 mm, lateral
0,05, dobra 90/2,49, shaft_r funda 28,9 intactas (29,8 fora
aceito, nao encolhido). Residual: linha de degrau horizontal
ainda visivel na bochecha (mais fraca), disco marrom na funda,
fenda marrom na retirada, boca de repouso linha rosa fina,
espinho de queixo no perfil, parede olho-boca menor/plana,
maos opening garra/palidas, lateral ride/amazon. Sem S25, 0.1
aberto, nao perfeito.
**Curva continua 2 -- fundo em U + taper eliptico (2026-12-25,
sobre `1dc7c5e` autorizado por Lucas: rosto ainda quadrado,
pontes retas, degraus; folha em
scratch/rosto-curva2-2026-12-25):** diagnostico medido
(skin.face.003): plato vertical xmax 81-84 mm y1600-1630,
degrau +9,8 mm y1590->1600, queda -4,0 y1640; fundo do queixo
trapezoidal (ymin mais baixo nos cantos |x|20=1532 que no
centro); moldura lateral do cabelo reta vertical x54-98
emoldurando quadrado; borda da franja reta. `HF_FACE_CURVE2=1`
geometria pura no bloco final do `fix_face_source_005hf.py`:
contorno redistribuido pra elipse alvo T2(y) (max 82 mm y1640,
taper continuo forte abaixo da maca, dose 0,8; blush conforma,
olho/boca/nariz intocados), fundo do queixo em U (cantos sobem
20 mm em arco quadratico, centro desce 3 mm; queixo nunca
avanca +Z), moldura lateral afunila pra ponta embaixo (escala
0,55 rumo a borda interna, dx ate 16,1 mm), borda da franja em
arco 10 mm com pontas de mecha. Folha Godot real dois drives:
fundo trapezoidal vira U continuo frente/3-4/funda/retirada,
lados curvam sem plato, sem hamster/esqueletico, olho grande
semicerrado e blush intactos, opening 0,00% (diff>12 neutra
frente 1,75%, perfil 1,36%, 3/4 1,97%, funda 1,84%, retirada
1,38%). Rejeitadas: A dose 0,5 (ganho menor), C dose 1,1/
chin26 (queixo pontudo, pinca na bochecha). GLB
`107f7e917a4bcdb4fa4ab01769413736`; rebake `A=0,22` default
byte-identico e `HF_FACE_CURVE2=0` reproduz `58e8db2f...`
(`1dc7c5e`, gate dois sentidos). Medidas funda 151,0/retirada
45,9 mm, lateral 0,05, dobra 90/2,49, shaft_r funda 28,9
intactas (29,8 fora aceito, nao encolhido). Testes SceneTree
7/7 FAILURES 0, 0 SCRIPT ERROR. Residual: franja capacete com
ponta central em V, perfil queixo em espinho/parede, boca
repouso rosa/pequena, disco/lasca marrom na funda, parede/
blush retangular, maos opening garra/palidas, lateral
ride/amazon. Sem S25, 0.1 aberto, nao perfeito.
**Silhueta oval continua (2026-12-25, sobre `d9d96b8`, Lucas:
rosto ainda quadrado, pontes retas, degraus -- prioridade
silhueta curva continua frente/perfil na fonte; folha em
scratch/rosto-silhueta-2026-12-25):** diagnostico medido
(skin.face xmax/faixa Y): degrau mandibula->bochecha +21,3 mm
y1580-1590, plato vertical 90,8-91,3 y1600-1610 (mais largo na
boca), pinca tempora -7,3 y1640; perfil parede franja z153
plato. `HF_FACE_OVAL_CURVE=1` geometria pura no bloco final do
`fix_face_source_005hf.py`: contorno frontal redistribuido pra
curva oval alvo T(y) (max 85 mm y1625, taper progressivo sem
salto, peso ate a borda; olho/boca/nariz intocados, blush
conforma), moldura lateral conforma o oval, canto da
mandibula sobe 18 mm em arco, borda da franja em arco
(laterais +7 mm) e franja/testa recuam em arco no perfil
(dz ate -15,8 mm, so y>1650; queixo nunca avanca, contato
runtime intocado). Dose 1,35/perfil 1,3. Folha Godot real dois
drives: oval continuo frente/perfil/3-4/funda/retirada, sem
quadrado/hamster/esqueletico, opening 0,00% (diff>12 neutra
frente 1,88%, perfil 1,18%, 3/4 2,64%, funda 1,70%, retirada
1,63%); degrau maximo do contorno 21,3->9,8 mm, xmax sino
continuo max 84,3 mm y1630. Rejeitadas: so contorno/+perfil
(moldura cobria, ganho menor), D corner14/arc12 (cunha palida
na tempora). GLB `58e8db2f7076b4874836b1b8643c60dc`; rebake
`A=0,22` default byte-identico duas vezes e
`HF_FACE_OVAL_CURVE=0` reproduz `e442fafb...` (`d9d96b8`, gate
dois sentidos). Medidas funda 151,0/retirada 45,9 mm, lateral
0,05, dobra 90/2,49, shaft_r 28,9 intactas (29,8 fora aceito,
nao encolhido). Testes SceneTree 7/7 FAILURES 0, 0 SCRIPT
ERROR. Residual: boca repouso rosa/pequena, disco/lasca funda,
parede/blush retangular, franja capacete residual, maos
opening, lateral ride/amazon. Sem S25, 0.1 aberto, nao
perfeito.
**Queixo oval curto (2026-12-25, sobre `e77f4e4` autorizado
por Lucas, foco queixo/boca/disco/parede, um residual):**
defeitos da folha inteira: queixo longo/palido/retangular
(placa sob a boca), boca repouso rosa/pequena, disco/lasca
marrom cobrindo a boca na funda, parede olho-boca menor/plana,
franja ainda capacete, maos opening garra/palidas, lateral
ride/amazon. Entra `HF_FACE_CHIN_MOUTH_CHIN=1,8` (bloco final
do `fix_face_source_005hf.py`, geometria pura): parede
mandibular abaixo de y1585 entra 14,4 mm, fundo do queixo
sobe 14,4 mm centro/25,2 mm cantos e recua 7,2 mm Z (queixo
nunca avanca) -- placa vira oval curto fundido frente/3-4,
pescoço aparece; diff>12 neutra frente 1,14%, perfil 1,67%,
3/4 1,41%, funda frente 2,33%, retirada frente 1,42%,
opening 0,00%. Rejeitadas: dose 1,0 sutil (0,71% neutra
frente); dose 2,6 queixo pontudo/pequeno, mandibula some no
3/4 (perto do taper esqueletico -- teto). Boca/disco/parede
sem dose nova nesta rodada (tetos MOUTH/parede/lasca valem).
GLB `43185ab56dbf750a69d40561a9fae23c`; rebake `A=0,22`
default byte-identico duas vezes e
`HF_FACE_CHIN_MOUTH_CHIN=0` reproduz `aade4689...`
(`e77f4e4`) byte-identico (gate dois sentidos). Medidas
funda 151,0/retirada 45,9 mm, lateral 0,05, dobra 90/2,49,
shaft_r funda 28,9 mm intactas (29,8 fora aceito, nao
encolhido). Testes SceneTree 7/7 FAILURES 0, 0 SCRIPT ERROR.
Residual: boca repouso rosa/pequena, disco/lasca funda,
parede olho-boca menor/plana, franja capacete, maos opening,
lateral ride/amazon. Sem S25, 0.1 aberto, nao perfeito.
**Franja em mechas (2026-12-25, sobre `a26b401`, Lucas: rosto
quebrado, queixo/boca ou franja/disco pelo maior ganho, um
residual):** defeitos da folha inteira: queixo longo/palido/
retangular, boca repouso rosa/pequena, franja capacete de
borda reta, disco/lasca marrom na funda, parede olho-boca
menor, maos opening garra/palidas, lateral ride/amazon.
`HF_FACE_CHIN_MOUTH` bloco final do `fix_face_source_005hf.py`,
geometria pura, tres doses julgadas separadas na folha Godot
real (neutra frente/perfil/3-4 + funda/retirada dois drives):
entra SO `HF_FACE_CHIN_MOUTH_FRINGE=1,8` -- borda frontal do
cap mint desce 12,6 mm + pontas de mecha 9 mm (periodo 36 mm)
desvanecendo pra cima, sem dose de lock; testa/capacete
encurta frente/perfil/3-4/funda/retirada, olho semicerrado
intacto (diff>12 neutra frente 1,89%, perfil 2,52%, funda
frente 4,13%, retirada frente 4,16%, opening 0,00%).
Rejeitadas: CHIN solo dose 1 (parede -8 mm, fundo sobe
8/14 mm, recua 4 Z -- limpo, medidas intactas, mas ganho
menor 0,71% neutra frente; dose default 0, proxima rodada);
MOUTH dose 1 (boca.fonte x1,14/x1,55, labio +5 Z, pos+dp
invariante -- boca repouso vira mancha rosa maior, perfil
labio saliente, shaft_r funda 28,9->27,9 mm, lateral
0,05->0,16; dose default 0, nao repetir assim); franja dose
1,0 sutil demais. Contato segue runtime, nada congelado.
GLB `aade4689c637b1763133472e9de013fc`; rebake `A=0,22`
default byte-identico duas vezes e `HF_FACE_CHIN_MOUTH=0`
reproduz `573544b6...` (`a26b401`) byte-identico (gate dois
sentidos). Medidas funda 151,0/retirada 45,9 mm, lateral
0,05, dobra 90/2,49, shaft_r funda 28,9 mm intactas (29,8
fora aceito, nao encolhido). Residual: queixo longo/palido,
boca repouso rosa/pequena, disco/lasca funda, parede menor,
maos opening, lateral ride/amazon. Sem S25, 0.1 aberto, nao
perfeito.
**Olho neutro semicerrado (2026-12-25, sobre `03fda2f`, Lucas
priorizou rosto quebrado/folha inteira/sem dose sutil; so o olho
da Round25 do Gemini, sem boca/blush R25 -- blush local ja
resolvido):** defeitos da folha inteira: olho neutro redondo/
arregalado, parede olho-boca plana com faixa de blush de borda
dura, nariz invisivel de frente/pontudo no perfil, boca repouso
rosa/pequena, queixo/mandibula quadrados, franja capacete,
disco/lasca marrom na funda. `HF_FACE_EYE_R25=1` (dose
`HF_FACE_EYE_R25_W=0,36`) no bloco final do
`fix_face_source_005hf.py`: bake parcial de
`palpebra_semicerrada` em socket/eye/lash, target escalado por
(1-w) = pos+dp invariante, posicao fechada de contato
preservada; geometria pura, zero cor/normal, boca/blush/contato
runtime/queixo intocados. Altura olho 26,64->20,33 mm (socket
21,49->16,12, lash 21,01->16,02). Folha Godot real dois drives:
semicerrado claro frente/perfil/3-4/funda/retirada, olho grande
marrom visivel sem torto/bege, opening 0,00% (diff>12 neutra
frente 0,85%, perfil 0,92%, 3/4 0,84%, funda frente 1,03%,
retirada frente 1,13%). w=0,50 rejeitado: sonolento demais,
iris cortada. GLB `fa0ab261b42fb13d6ecad016e2dae5c3`; rebake
`A=0,22` default byte-identico duas vezes e
`HF_FACE_EYE_R25=0` reproduz `caf392b9...` (`03fda2f`)
byte-identico (gate dois sentidos). Medidas funda
151,0/retirada 45,9 mm, lateral 0,05, dobra 90/2,49, shaft_r
funda 28,9 mm intactas (29,8 fora aceito, nao encolhido);
testes 7/7 PASS FAILURES 0, 0 SCRIPT ERROR. Residual: parede
plana/faixa blush, nariz, boca rosa/pequena, queixo quadrado,
franja capacete, disco/lasca funda, maos opening, lateral
ride/amazon. Sem S25, 0.1 aberto, nao perfeito.
**Blush rosa de verdade (2026-12-25, sobre `97a0f1c`, Lucas
autorizou continuar sem parar nomeando a ponta; varG julgada em
scratch/rosto-residual-2026-12-25 e integrada):** causa do blush
pontual/palido provada na fonte -- COLOR_0 rgb=1,1,1 no disco e o
runtime usa vertex_color_use_as_albedo com albedo branco alpha
0,5, anulando o rosa do material (lia mancha branca; dose de
alpha so piorava a mascara, varA/B/C brancas rejeitadas).
`HF_FACE_BLUSH_PINK=1` no bloco final do
`fix_face_source_005hf.py`: rgb do COLOR_0 vira o rosa linear do
material (0,955/0,296/0,307), alpha em plato largo
0,40*(1-r2)^0,45 (media 0,06->0,126, faixa sob o olho ate o nariz
como a ref) e disco +2 mm em Z p/ a pele nao furar o plato.
Rejeitados: D so rgb (pontual), E plato sem lift (furado
branco), F faixa 0,50/rosa forte (mascara vermelha, teto
BEAUTY7), H alpha original x1,3 (ganho menor). Folha ref/base/
atual Godot real dois drives, mesma camera, body_010 oculto:
blush rosa largo frente/perfil/3-4/funda/retirada sem mascara
nem placa, olho grande/semicerrado intacto, opening 0,00%
(diff>12 neutra frente 2,65%, perfil 3,34%, 3/4 2,67%, funda
frente 2,71%, retirada frente 3,29%). GLB
`caf392b9cd2689bba960156061a260bc`; rebake `A=0,22` default
byte-identico duas vezes e `HF_FACE_BLUSH_PINK=0` reproduz
`05eb10c1...` (`97a0f1c`) byte-identico (gate dois sentidos).
Medidas funda 151,0/retirada 45,9 mm, lateral 0,05, dobra
90/2,49, shaft_r funda 28,9 mm intactas (limite 29,8 fora
aceito, nao encolhido); testes 7/7 PASS FAILURES 0, 0 SCRIPT
ERROR. Residual: parede olho-boca menor/plana, disco/lasca
marrom na funda, boca repouso mancha rosa/pequena, olho neutro
redondo, maos opening garra/palidas, lateral ride/amazon. Sem
S25, 0.1 aberto, nao perfeito.
**Franja fundida + repouso fino (2026-12-24, fonte98 sobre
`98ea818`):** `MINT_FRINGE_SEP` 0,35→0,15, `FRINGE3_TIP`
0,004→0,002, `MINT_FRINGE_TRIM` 0,003→0,0015 (dentes da franja
fundem, borda mais reta sem placa) e `MOUTH_REST_GRAD_S`
0,80→0,66 (repouso da boca vira linha, não placa rosa larga;
fala/funda/retirada/opening sem regressão na folha, lasca da
funda menor). Rebake `A=0,22` default byte-idêntico ao GLB da
árvore (`a6b227c19a88653407364a84a7f10ee6`);
`HF_MINT_FRINGE_SEP=0.35 HF_FRINGE3_TIP=0.004
HF_MINT_FRINGE_TRIM=0.003 HF_MOUTH_REST_GRAD_S=0.80` reproduz
`60cc8bfe…` byte-idêntico (gate dois sentidos). Medidas funda
151,0/retirada 45,9 mm, lateral 0,05, dobra 90/2,49; testes
mínimos 7/7 FAILURES 0. Rejeitados na rodada: massa de
bochecha à frente `COL_FWD_MM` 10/18 (lasca igual/maior,
vinco), cap de quadrante da seção `SEC_QCAP_MM` 30/24 (lasca
maior, feedback da origem), parede-prateleira dose
`WALL3_*` +60% (neutra quase igual, selo instável), franja
sozinha sutil, `MOUTH_REST_GRAD_S=0,55` (entalhe rosa no toco).
Residual: lasca marrom funda frente/3-4 (teto da família:
toco largo à frente da bochecha), parede olho-boca longa,
marrom sob mandíbula, lateral ride ~15/amazon ~13 só métrica,
ponta medial amazon, vão sulco cum, rosto estranho. Sem S25,
0.1 aberto.
**`COXA_NEUT=1` etapa final (2026-12-24, rodada27e, manchas
vermelhas da coxa):** sonda esconder pós-drive + unshaded com/sem
vertex color provou o dono — `COLOR_0` da `skin.001`, faixa
central pelve/coxa interna y0,85–0,97 |x|<0,09 com cor
0,82/0,56/0,57 (excesso vermelho 0,262; tronco 0,0, sem textura);
patch/lineart/canal escondidos não tiravam. Na opening os verts
centrais esticam pra coxa interna levando o tint. Etapa final
(depois de `PATCH_CACOS`; no meio do bake as etapas de casca
regeneravam a cor — variantes A/B quase iguais, rejeitadas)
neutraliza o matiz mantendo o nível do canal R, máscara suave
y0,72–1,02 |x|<0,17 z<0,13 (areola y1,35 fora). Folha
base×final mesma câmera: faixa vermelha some na base/opening,
entrada/frente/amazon/ass intactas; resta sombra marrom de
forma/normal na dobra. Rebake `A=0,22` default byte-idêntico ao
GLB da árvore (`60cc8bfedc4ffb98d5206fde53aa0d2f`);
`COXA_NEUT=0` reproduz `31335e00…` byte-idêntico (gate dois
sentidos).
**Etapa final `BUTT_ARC=1,5` (2026-12-23, nádegas perfil):** arco de
perfil só em z por altura de repouso (x/y intocados = frente/trás
preservadas), depois do `FACE_FIX`; `BUTT_ARC=0` é sonda.
**Etapa final `SULCO_LOOPS=1` (2026-12-23, vagina presa ao corpo):**
subdivisão local (loops) da prim0 do `body.011` no canyon do sulco
(29.191→34.141 verts, aresta central ~22→~5 mm) + relevo sulco/
lábios + cor de vértice na própria pele, pesos/morph `opening`
interpolados, compactação de accessors/bufferViews órfãos
(GLB 23,1→14,1 MB, render provado igual). Rebake `A=0,22` default
byte-idêntico ao GLB da árvore (`1ac04fd0e7fd4e8760e96e43f2fc1ad8`);
`SULCO_LOOPS=0` reproduz o gate anterior `73392187…` byte-idêntico.
**`SULCO_TINT=0,45` default (2026-12-23, perfil5):** tinta do sulco
pela metade apaga as cunhas rosas nas paredes (cum trás, opening/
titjob baixo) sem apagar a vagina da pele; GLB da árvore
`8e1d90a942bf2f017c55eddd14170741`, `SULCO_TINT=1` reproduz
`1ac04fd0…` e `SULCO_LOOPS=0` reproduz `73392187…` (gate dois
sentidos). `SULCO_RELIEF` (default 1) escala o relevo; 1,9 sem
ganho visível, rejeitado.
**Etapa final `BUTT_ARC2=1` (2026-12-23, pesos/perfil):** arco de
perfil largo só em z (máscara nz até −0,02, |x| até 0,24, coroa
cheia/sulco 0,55, enche ombros y0,80/1,16 e recolhe pico y1,00)
+ normais da banda recalculadas das faces (blend 0,7), in-place;
GLB da árvore `e9c4cdf104f97bbd6751a288dc3258b3`, `BUTT_ARC2=0`
reproduz `8e1d90a9…` byte-idêntico. Pesos sondados e rejeitados
na mesma rodada (difusão geodésica, shift p/ DEF-ass, ambos:
perfil quase igual — diagonal é forma+pose, não transição).
Desenho runtime segue emoldurado pela pele; contato/abertura
seguem runtime, nunca congelados.
**Etapa final `BUTT_MASS=1` (2026-12-23, nadega-massa):** massa
da banda posterior remodelada em y/x (compressao y p/ coroa
yc 0,99 ky 0,30, coroa x +6 mm/ombros -5 mm, sulco 0,45,
normais blend 0,7) -- amazon/ass perfil convexo mais curto,
frente/tras preservadas; y0,18 sutil e y0,42 pinca (rejeitadas
na folha). GLB da arvore `0c9e947ad621aa5a4ddafaa380c4c168`,
`BUTT_MASS=0` reproduz `e9c4cdf1...` byte-identico.
**Morph `nadega_massa` + `SULCO_DEEP=1` (2026-12-23, fonte-morph):**
massa assimetrica cum/amazon sai do campo runtime por pose e vira
morph autorado na fonte (centro baixo 0,94, ky_up 0,48/ky_low 0,16
x0,90 no delta, tuck/kz, mascara nz/sulco protegido, x intocado;
body.011+dress.001, delta de normal das faces). Runtime so dirige
peso (cum 1,0, amazon 0,72, resto 0); contato segue runtime.
`BUTT_MORPH=1,3` default (folha varB: cum/amazon perfil mais
curto/convexo, ponta menor, tras sem pinca/cratera, frente
preservada; 1,0 replica sutil). `SULCO_DEEP=1`: relevo/tinta do
centro do sulco mais fundos/estreitos na pele (parede intacta,
anus mais pele/sem alvo), desenho runtime encurta. GLB da arvore
`a47970916cd1f869568bf9afc31d2702`; `BUTT_MORPH=0 SULCO_DEEP=0`
reproduz `0c9e947a...` byte-identico (gate dois sentidos).
**Morph centro baixo + `SULCO_DEEP=1,5` (2026-12-23,
nadega-morph2):** centro/mascara do morph parametrizados
(`BUTT_MORPH_CY/KYUP/KYLOW/MASKX/MASKW/CROWN/TUCK/SACRAL`),
defaults varB da folha: CY 0,87, KYUP 0,66, KYLOW 0,06, MASKX
0,11, MASKW 0,085, CROWN 0,88, TUCK 0,72, SACRAL 1,09 -- cum
diagonal menor, amazon ponta menor, frente preservada, bandas
laterais, sem cratera (varA CY 0,90 sutil). `SULCO_DEEP=1,5`:
relevo centro -7,4 mm, labios +3,9 mm na pele; desenho runtime
encurta de novo (interior/labios/lineart/fenda), pele carrega
meio/profundidade, anus sem alvo. GLB da arvore
`f4580a7131908b58b09f188a87f1bcd1`; valores ef37c4a
(CY 0,94/KYUP 0,48/KYLOW 0,16/MASKX 0,09/MASKW 0,10/CROWN
0,95/TUCK 0,79/SACRAL 1,16 + `SULCO_DEEP=1`) reproduzem
`a4797091...` byte-identico (gate dois sentidos).
**Massa sacral no morph (2026-12-23, nadega-sacral2):** novo
`BUTT_MORPH_SACVOL` (volume sacral em z, gaussiana larga no
centro `SACRAL`) troca parte do esmagamento vertical que
facetava cum/amazon: defaults KYUP 0,38, SACRAL 1,04,
SACVOL -0,016 (demais iguais) -- arco sacral mais cheio/liso
no perfil, ponta amazon menor, tras sem papel amassado,
frente/opening preservados (varA KYUP 0,50/SACVOL -0,010
sutil; varC CY 0,90/CROWN 0,92 ponta serrilhada, rejeitadas).
GLB da arvore `2d6d99557b652f82440bba0b741bfca8`; valores
29c4e0a (KYUP 0,66/SACRAL 1,09/SACVOL 0) reproduzem
`f4580a71...` byte-identico (gate dois sentidos).
**Tinta do centro do sulco `SULCO_CENTER_TINT=1,2` (2026-12-23,
sulco-tinta):** reforco de tinta so no centro (u<0,38, decaindo
p/ a parede intacta) p/ a pele carregar a fenda/profundidade sem
cunhas rosas nas paredes; folha var c0,6 sutil, c1,2 entrou
(paredes internas cum/opening baixo legiveis, sem mancha/badge),
c2,0 so avermelha. GLB da arvore
`ba4cfddae5640326d345eb105ca841ee`; `SULCO_CENTER_TINT=0`
reproduz `2d6d9955...` byte-identico (gate dois sentidos).
**Morph suave `BUTT_MORPH_SMOOTH=30` default (2026-12-23,
diagonal-cum):** a mascara do morph depende do nz por vertice
(normal facetada) -> delta ruidoso -> vincos diagonais em X no
cum tras e estrela facetada na coroa amazon (sonda dono: peso
massa 0 liso, 0,5 meio, 1,0 diagonal; flexion/sulco desligados
nao mudam). Suavizacao laplaciana do campo delta sobre a
topologia (duplicados fundidos por posicao) + reescala dy/dz
p/ somas originais (massa conservada, media dy -23,3 mm
intacta): cum tras sem X, amazon tras sem estrela, perfil arco
liso; SMOOTH=12 sutil (rejeitado). GLB da arvore
`3e1f02798a40cc0fb7d71ff2183b37c1`; `BUTT_MORPH_SMOOTH=0`
reproduz `ba4cfdda...` byte-identico (gate dois sentidos).
**Fade superior do morph `BUTT_MORPH_TOPFADE=1,02` default
(2026-12-23, vinco-sacro):** o fade superior do envelope era
smooth(1,26,1,40) mas o corte duro e y>=1,28 -- delta quase
cheio logo abaixo e zero acima = prateleira horizontal sob o
sacro no cum tras/perfil (sonda pares: massa 0 apaga,
flexion/sulco off com massa 1,0 mantem; SMOOTH=80 sutil).
TOPFADE antecipa o fade p/ 1,02-1,16, o delta morre antes do
corte: cum tras sem prateleira, perfil sem dobra, amazon arco
liso; 1,14/1,08 sutil, 0,96 traz a linha de volta nas coroas.
GLB da arvore `233973be32df331c585f9b673296e50f`;
`BUTT_MORPH_TOPFADE=1,26` reproduz `3e1f0279...`
byte-identico (gate dois sentidos).
**Fenda do opening apresenta no morph `OPENING_PRESENT=0,060`
+ `OPENING_PART=0,018` (2026-12-23, fenda-opening):** no pico
as bandas partem (coroa dx med 24 mm) mas o fundo tingido do
sulco (y0,86-0,94, cor 0,83/0,57) ficava a z~+0,01 com delta
0 -- sulco aberto vazio/palido, so a ponta do desenho sob o V
(sonda lineartoff). Etapa final nova: delta do morph
`opening` apresenta o fundo p/ tras (dz graduado) e a parede
interna parte lateral (sem cratera), so ao abrir; desenho
runtime apresenta junto x amt (escala +0,25, oz +25 mm,
centro +10 mm no pico; fechado/contato amt 0 intactos).
Folha comboA: fenda legivel no pico presa na ponta do V,
perfil/frente limpos, t1,0 igual, outras poses identicas;
fundo sozinho 0,04-0,10 sutil atras, desenho dose maior
(oz+40/sc+0,30) vira gota pendurada. GLB da arvore
`11c09f24e04636681476824b46bc9c7a`; `OPENING_PRESENT=0`
reproduz `233973be...` byte-identico (gate dois sentidos).
Residual: sulco acima da fenda segue crista palida, anus so
ponto no zoom; proximo cacos topo coroas cum.
**Cacos topo coroas `TORSO_SHELL=1` default (2026-12-23,
cacos-cum):** a estrela facetada no topo das coroas
(cum/opening/amazon; persiste morphoff/flexoff/sulcooff/
boneroff) e a casca do tronco (`body.011` prim1, borda
inferior y0,97) cortando a prim0 -- no repouso 3 mm dentro,
mas pesos spine dela divergem dos da coroa (ass/thigh) na
pose e ela fura a superficie (sonda sem prim1 apaga a
estrela e estreita a cintura). Etapa final: banda inferior
da prim1 herda pesos do vertice prim0 mais proximo (pleno
y<=1,14, fade 1,36; 1934 verts) + banda traseira recolhe
8 mm na normal (fade y1,08-1,24, so costas). Folha varD:
estrela opening some, amazon/cum topo liso, frente/blow
preservados; reweight fraco (1,04-1,24) e normal suavizada
sutis, rejeitados. GLB da arvore
`9b381fa597e9c65328083f6ef6573666`; `TORSO_SHELL=0` reproduz
`11c09f24...` byte-identico (gate dois sentidos). Residual:
cacos altos no ride, sulco acima da fenda crista palida.
**Cacos altos ride `SHELL_SUBDIV=1` default (2026-12-23,
cacos-ride):** a casca prim1 e grossa (aresta mediana 14 mm
costas/lateral y1,05-1,40 contra 2,4 mm da prim0) e le
facetada nos flancos do ride e topo do cum perfil; sem prim1
o prim0 por baixo e liso. Reweight estendido sutil, tuck
10/18 mm piora (expoe a peca), rejeitados. Etapa final apos
`TORSO_SHELL`: subdivisao midpoint 1x dos tris prim1 com
centro y0,96-1,44 e z<0,06 (3896 tris, 3609->9635 verts;
frente/peito intocados, atributos/morphs interpolados) +
normais suavizadas soldadas 8 iteracoes na mascara
costas/lateral; accessors anexados (antigos orfaos). Folha:
ride tras flanco liso (diff>25 1533), cum perfil topo liso
(3672), frente/blow preservados. GLB da arvore
`a74d843a890c74af980cb7670d010dc8`; `SHELL_SUBDIV=0`
reproduz `9b381fa5...` byte-identico (gate dois sentidos).
Residual: peca rosa furando flanco direito do ride
(clipping, outro dono), estrela serrilhada opening/amazon,
sulco acima da fenda crista palida, anus ponto.
**Estrela coroas `SHELL_CONFORM=1` default (2026-12-23,
coroas-lat):** sonda pintando a prim1 de vermelho mostra patch
lateral grande de borda serrilhada sobre o topo das coroas
(opening/amazon/ride; persiste flexoff/sulcooff/morphoff, some
sem prim1 com coroa prim0 lisa). Tuck lateral/costas-alto e
reweight estendido nao movem a estrela (so estreitam silhueta);
corte da banda (`SHELL_CUT_Y`, default 0) apaga a estrela mas
abre buraco preto no perfil/frente -- rejeitado. Etapa final:
verts prim1 da banda (y<1,22 fade 1,34, z<0,08, |x|>0,03;
3593 verts) projetam no vertice prim0 mais proximo +1,5 mm na
normal prim0 herdando normal/pesos + laplaciano soldado 16
iteracoes (sem suavizar amassa a coroa amazon). Folha: estrela
opening some, amazon/ride topo liso, frente/perfil sem buraco,
blow ruido <=95, medidas canal intactas. GLB da arvore
`04e01c375e9a91111edeb47c487dd7ca`; `SHELL_CONFORM=0` reproduz
`a74d843a...` byte-identico (gate dois sentidos). Armadilha:
quota cheia faz o `--import` falhar silencioso e o render julga
cache velho (diff repetido exato) -- conferir mtime do `.scn`
e apagar temporarios `hibana.glb-*.scn-*` do imported.
**Arco facetado coroa `SHELL_MORPH=1` + `SHELL_MORPH_SMOOTH=24`
default (2026-12-23, arco2-amazon):** o arco/estrela facetado
na coroa amazon e o delta do morph `nadega_massa` amostrado na
casca prim1 grossa (pre-subdiv) dobrando o patch sobre a coroa
(sonda surf1red = patch; surf1off coroa prim0 lisa; massa
0,5/morphoff lisos; conform mais alto Y0 1,34/1,42 e OFF
-2,5 mm quase iguais, rejeitados -- base nao manda, delta
manda). Etapa final apos `SHELL_CONFORM`: delta posicao+normal
do morph na prim1 herda o do vertice prim0 mais proximo na
banda costas/lateral (mascara do conform) + laplaciano soldado
24 iteracoes do delta; massa da prim0 intacta, contato runtime
intacto. Folha: amazon tras/perfil sem estrela/arco, cum
perfil topo liso, frente/opening/ride/ass identicos (diff 0),
medidas intactas. GLB da arvore
`d4a049c64cf67d7d76d07731722823b6`; `SHELL_MORPH=0` reproduz
`04e01c37...` byte-identico (gate dois sentidos, A=0,22).
Residual: ponta amazon degrau, dedos contorno preto, lateral
ride 22,2/amazon 16,4, cacos rosa cum. Armadilha: quota cheia
faz bake/import falhar (errno 122) -- GLB/imported em /tmp,
conferir mtime do `.scn`.
**Faixas rosa laterais amazon `HIP_BRIDGE=1` default
(2026-12-23, ponta-amazon):** sonda surf0red = fenda (buraco)
na prim0 no quadril lateral dos dois lados, surf1off/morphoff
mantem a faixa = corte da prim0 entre borda superior y~1,02 e
componente inferior y~0,95-0,98 x~0,21-0,26, coberto pela
casca prim1 no bind e aberto na amazon; rosa = interior
double-sided pela fenda. Ponte de pele na prim0 (grade 3x5 por
z, attrs/pesos/deltas interpolados, recuo
`HIP_BRIDGE_INSET=4` mm, extensao inferior 1,3; ponte
costas/frente pousou acima da faixa com espinhos, rejeitada;
sonda vermelha localizou). Folha: faixas somem amazon
tras/perfil, frente/blow diff 0, opening/ride/cum/ass sem
regressao visivel, medidas intactas. GLB da arvore
`7f775a2d...`; `HIP_BRIDGE=0` reproduz `d4a049c6...`
byte-identico (gate dois sentidos, A=0,22). Residual: ponta
amazon degrau, dedos contorno preto cum, lateral
ride 22,2/amazon 16,4, cacos rosa cum.
**Boca refeita na fonte `HF_MOUTH_ANAT=1` default
(2026-12-23, boca-fonte-local):** repouso/fala intactos; novo
morph `boca_haste` na `boca.fonte` (10 loops concentricos
superelipse, ordem radial preservada em todo peso: flips
1/240 w1,0 contra 39/240 do `boca_abre` em 0,85; rx recolhido
e canto com fade p/ pele + recuo z -- rx cheio lia placa
vermelha vertical no perfil, sonda esconder boca.fonte;
`MOUTH_ANAT_S=0,86`: 1,0 caverna ao lado da haste, 0,92 labio
inferior pendurado) + morph `boca_haste` na pele (push radial
limitado dy16/dx10 mm gaussiano, bojo bochecha; push
proporcional inflava o rosto, rejeitado) + lingua/dentes
recuam. Cores: labio saturado loops1-3, bolsa gradiente
mucosa->fundo e material da bolsa branco (fator escuro
multiplicando COLOR_0 lia caverna). Runtime: mixer dirige
`boca_haste` por contato (sem somar `boca_abre`), retire dos
standins tambem apos `_refresh_blow_mouth` (refresh pos-canal
re-escondia a fonte na funda e reabria manga/pads -- causa da
fonte oculta deep>90), saliva runtime fora com selo na fonte,
mira volta ao centro do loop com `boca_haste` (um centro
fenda/loop/mira; mira na fenda media lateral 4,7 mm funda,
no loop 0,08). Folha base x atual mesma camera: neutra/
sorriso/fala boca legivel com massa, funda/retirada fonte
visivel envolvendo a haste sem caverna/oval/donut/bolinha/
barra/espinho, opening diff 0 na rodada (251 px tras = ponte
quadril da outra cadeia). Medidas meu script: funda 151,00
`no_limite` retirada 45,96 lateral 0,08/0,07 dobra 90/2,50
(base mesmo script 150,83/45,83/4,64/3,80/90/2,44). GLB da
arvore `3d15ca58e95a506d89da2d12d8e5f49a`;
`HF_MOUTH_ANAT=0` reproduz `7f775a2d...` byte-identico (gate
dois sentidos, A=0,22). Residual: fenda escura canto direito
na retirada frente/3-4, labio inferior vermelho um pouco
pendurado na funda frente, parede olho-boca segue.
**Degrau polo inferior amazon `POLE=1` default (2026-12-23,
degrau-amazon, rebase sobre boca 879ae99):** sonda surf0red
cobre ponta+furo do perfil, morphoff/flexoff/sulcooff mantem
= prim0 fonte; envelope posterior salta y0,84 z-0,106 ->
y0,86 z-0,155, polo esparso (2-4 verts/faixa). Etapa final
smooth laplaciano soldado `POLE_MODE=1 POLE_ITER=16` na
mascara polo inferior (|x|0,035-0,21, y0,74-0,97, z<-0,05;
sulco/massa protegidos, normais recalculadas na regiao).
Rejeitados: lift (achata), pesos coxa<->ass (ponta mais
aguda), mascara medial (cacos no sulco). Folha: amazon
perfil furo/degrau somem e borda arredonda, tras dobra mais
lisa (ponta medial residual), opening/cum/ride polo mais
redondo, frente/ass/blow ~diff 0, medidas intactas. GLB da
arvore `56b44ae6...`; `POLE=0` reproduz `3d15ca58...`
byte-identico (gate dois sentidos, A=0,22). Residual: ponta
medial amazon tras, dedos contorno preto cum, lateral
ride 22,2/amazon 16,4, cacos rosa cum.
**Boca fonte rodada2 (2026-12-23, boca-fonte-local2):** sondas
esconder-elemento/superficie provaram donos -- fenda escura =
buraco da pele aberto alem do rx do labio (fica sem boca.fonte,
some sem head_002); espinho branco funda = prim `skin.lips` da
cabeca sem delta (dentes/canal/face.004/mouth/tongue sondados,
nao sao); labio inferior pendurado = centro do alvo abaixo do
eixo da haste. Defaults novos do morph `boca_haste`:
`MOUTH_ANAT_DX=0,004` (push lateral da pele 10->4 mm),
`MOUTH_ANAT_RXOUT=0,005` (loops externos 0-1 +5 mm cobrem a
borda do buraco sem abrir o selo), `MOUTH_ANAT_CY=0,004` +
`MOUTH_ANAT_BOT=0,90` (centro sobe, labio inferior recolhe),
`MOUTH_ANAT_LIPS_Z=0,035` (sliver recua), dentes/mouth recuam
mais (Y0,010/Z0,016, Z0,020). Folha base x atual mesma camera:
fenda retirada frente/3-4 fechada (linha fina residual),
espinho fora funda frente/perfil/3-4, labio inferior recolhido,
neutra/sorriso diff 0, opening diff 0. Medidas: funda 151,00
retirada 45,96 lateral 0,08/0,07 dobra 90/2,50. GLB da arvore
`51a002299be39eedd7999c5cae58ca5c` (rebase sobre polo amazon
`a4adb36`; boca sozinha `758c342c...`, `POLE=0` reproduz ela
byte-identica, rebake default byte-identico, gate A=0,22). Residual: parede olho-boca longa, picos do labio
superior na funda frente, linha fina canto direito retirada.
**Parede/blush/nariz/franja fonte rodada3 (2026-12-23,
boca-fonte-local3, ordem Grok):** sonda na fonte `d9eef1b` --
plato z131-138mm x30-60mm y1,615-1,645, `COLOR_0` chapado
0,93-0,99, banda lateral dura 0,80, blush alpha max 0,154
invisivel, nariz prim 5mm escura opaca sem ponte na pele.
Bloco novo pos-FACE3 `HF_WALL3=1` (sem compressao vertical/dose
de silhueta/afunilar): maca alta +3,2mm, vale nasolabial
(asa->canto) -1,4mm, oco sob maca -1,2mm (volume conservado),
ponte do nariz em relevo na pele + vales laterais, cor
gradiente quente (`WALL3_SHADE=0,5`; 1,0 sujava cinza,
rejeitada), teto <1 no plato, banda lateral suavizada, normal
geometrica misturada 0,5 na mascara; blush alpha 0,30/falloff
2,2 sobre a maca (le macio, sem disco), material do nariz
clareado p/ fundir na pele, franja mechas (SEP 0,45, dente
17mm/7mm, curl 9mm). Folha base x atual mesma camera:
neutra/sorriso/fala frente/perfil/3-4 modelam (blush, mechas,
nariz, maca), selo funda/retirada preservado, opening diff 0.
Medidas: funda 151,06 retirada 46,01 lateral 0,15/0,13 dobra
90/2,52; testes minimos + mixer FAILURES 0. GLB
`c3a0300628d4c241da90c62d155c8bfd`; gate A=0,22 dois sentidos
(default == variante B, `HF_WALL3=0` == `51a00229...` da
rodada2 byte-identico). Residual: parede ainda longa (proporcao
intocada), picos labio superior funda frente, linha fina canto
direito retirada, rosto ainda estranho.
**Cacos rosa cum (2026-12-23, PATCH_CACOS):** dono sondado
escondendo elemento = surf3 `patch.mesh.anatomica` (folha sagital
|x|<4,8mm, alpha MASK cutoff 0,35, franja clara especular) --
cacos rosa ao lado da peca no cum, selo/bandas runtime intactos
sem ela. Variantes: cutoff 0,5 sutil rejeitada; cutoff 0,65+
dessatura virou lasca azul-acinzentada feia rejeitada; alpha 0
na fonte (default `PATCH_CACOS=2`) cacos somem, amazon limpa,
resto igual -- entrou. Rebase sobre parede/blush/nariz/franja
`4723aa4` + rebake fundindo boca+nadegas: GLB
`9de4f6b2931078d2969494ded3b643e2`; gate A=0,22 dois sentidos
(default == arvore, `PATCH_CACOS=0` == `c3a03006...` da
`4723aa4` byte-identico). Residual: lavanda do sulco cum
(tinta surf0), ponta medial amazon, lateral ride 22,2,
marcas triplas opening.
**Picos/canto/filtro rodada4 (2026-12-23, boca-fonte-local4):**
picos rosa em W sobre a haste (funda frente) eram o canto
superelipse dos loops externos do alvo `boca_haste` + paleta
saturada; linha fina do canto direito (retirada) era a parede
do canto. Defaults novos no fix: `MOUTH_ANAT_TOPOUT=0,88`
(massa externa superior recolhe graduado ate o loop 3 do selo,
centro/selo intactos), `MOUTH_ANAT_P=1,05` (canto arredonda),
`MOUTH_ANAT_RXOUT=0,0035`, `MOUTH_ANAT_CORNER_Z=0,024`,
`MOUTH_ANAT_LIPSOFT=0,7` (paleta labial macia; placa neon da
neutra e lasca branca do loop0 somem). Coluna central:
`HF_WALL4=1` filtro por cor/normal (cristas, sulco, sombra sob
nariz/cupido) com `WALL4_ZSCALE=0` -- sonda provou que dz na
pele perto da boca muda o contato (`mouth_phys` 0,896->0,870,
haste afina 29,7->27,9mm); posicao intocada, normal da forma
deslocada. Variantes A/B (recolher demais) perderam a leitura
do selo no perfil e foram rejeitadas. Folha base x atual mesma
camera: picos quase fora, linha do canto palida, selo
preservado, neutra/sorriso/fala mais macios, opening igual.
Medidas identicas a base: funda 151,06 retirada 46,01 lateral
0,15/0,13 dobra 90/2,52, `mouth_phys` 0,896/0,762; testes
minimos + mixer FAILURES 0. GLB
`a5be3e55c836a69f80e7f3a0798c0cae` (rebase sobre `abe876a`
cacos rosa, rebake fundindo boca+nadegas); gate A=0,22 dois
sentidos (default == arvore; envs antigos `HF_WALL4=0
HF_MOUTH_ANAT_TOPOUT=1 HF_MOUTH_ANAT_P=0,85
HF_MOUTH_ANAT_CORNER_Z=0,018 HF_MOUTH_ANAT_RXOUT=0,005
HF_MOUTH_ANAT_LIPSOFT=0` == `9de4f6b2...` de `abe876a`
byte-identico). Residual: parede ainda longa (proporcao
intocada), ponta rosa pequena sobre a haste, linha palida do
canto, nariz ainda gancho grafico, rosto ainda estranho.
**Boca-fonte local5 (2026-12-23, sobre `b078c71`):**
`NOSE3_SX=0,85 NOSE3_SY=1,1` (gancho do nariz menor, sem
mexer posicao/proporcao), `MOUTH_ANAT_TOPOUT=0,75
MOUTH_ANAT_P=1,2 MOUTH_ANAT_CORNER_Z=0,034
MOUTH_ANAT_RXOUT=0,0015 MOUTH_ANAT_LIPSOFT=1,0` -- ponta/
triangulo rosa sobre a haste na funda quase fora (frente e
3/4), neutra mais macia, selo preservado, opening igual.
Rejeitadas: blush alto/largo (sutil), `HF_WALL4=1,8` (sulco
do filtro le mancha vertical na parede), sem CORNER_Z/
RXOUT (triangulo do canto fica). Parede olho-boca segue
longa sem tocar proporcao (proibido 22/12); linha palida do
canto segue (geometria da dobra, nao cor). Medidas: funda
151,05 retirada 46,01 lateral 0,14/0,14 dobra 90/2,52;
`mouth_phys` 0,875/0,828 (era 0,896/0,762 -- alvo labial
menor muda a leitura do contato; haste funda 28,25mm de raio
era 29,70, retirada 26,58 era 24,39; profundidade igual).
Testes minimos + mixer FAILURES 0, 0 SCRIPT ERROR. GLB
`0d5d318d5491c0a42258315f5d7f1bd9`; gate A=0,22 dois
sentidos (default == arvore; envs local4 `HF_NOSE3_SX=1.2
HF_NOSE3_SY=1.35 HF_MOUTH_ANAT_TOPOUT=0.88
HF_MOUTH_ANAT_P=1.05 HF_MOUTH_ANAT_CORNER_Z=0.024
HF_MOUTH_ANAT_RXOUT=0.0035 HF_MOUTH_ANAT_LIPSOFT=0.7` ==
`a5be3e55...` de `b078c71` byte-identico). Residual: parede
longa, linha palida do canto, nariz ainda grafico pequeno,
rosto ainda estranho; sem prova S25, 0.1 aberto.
**Teto do relevo do sulco (2026-12-23, sulco-relief):**
`SULCO_RELIEF` 1,6/2,2 e largura do assento `SULCO_HW`
1,4/1,7 (novo env, default 1 = gate `ba4cfdda...`
byte-identico) renderizaram folha quase igual a base --
profundidade/largura do assento na fonte nao sao o gargalo
da fenda pequena; desenho runtime fino (a009570) e abertura
mandam. Nao repetir dose de relevo sem mudar outra camada.
Armadilha provada: rebuild de malha sem copiar `blend_shape_mode`
(RELATIVE do glTF) colapsa morph (delta vira posicao absoluta) --
flexion/roundness/pose_stage_core corrigidos. Não declare o
caminho ausente sem conferir `git ls-tree -r HEAD <caminho>`
(sparse-checkout engana).

## Env vars: o padrão, não a lista

São 494 ocorrências de `E('NOME', default)` no bake e 80 de
`E("NOME", default)` no fix (conferido na ponta `fda54382`) —
parâmetro de dose por env, default = valor vigente. Não copie a
lista pra cá: ela apodrece. Para achar um parâmetro,
`grep -n "E('NOME" bake_rosto_glb.py` (no fix, aspas duplas) e confira a docstring.

Três regras que mordem:

1. **Etapa final só enxerga `HF_*`.** O bake chama o fix com env
   isolado: só variáveis com prefixo `HF_` (prefixo removido) +
   `ORIG_GLB=SRC` + `PATH`. Env do bake (`MINT_*`, `EYE_*`…) sem
   prefixo **não alcança** o fix — sintonia «que não fez nada»
   costuma ser isso.
2. **`FACE_FIX=0`** desliga a etapa final (sonda: reproduz o estado
   pré-fix). Nunca entregue GLB gerado assim.
3. **`SKIP=nome1,nome2`** pula nós cujo nome contém o trecho
   (sonda de esconder elemento). Só diagnóstico.

## Prova de rebake

Md5 vigente do GLB da árvore (2026-12-22 noite, REVERSÃO por
ordem de Lucas — "você destruiu o rosto dela" sobre `b403493`:
folha comparativa mesma câmera/luz `64500ab`×`92d5812`×
`8b8ed8c`×`c1e160d`×`b403493` provou a atual a pior — rosto
comprimido, bochecha rosa inchada com banda sob os olhos,
boca minúscula no fundo do bojo, focinho em cunha no perfil;
`c1e160d` (rosto-arco) é a menos destruída. GLB + fonte
`fix_face_source_005hf.py` restaurados de `c1e160d`, perdendo
as rodadas aa32da5..b403493; gate A=0,22 rebake default ==
GLB restaurado byte-idêntico, `cmp` limpo. Descrição original
da base restaurada a seguir. 2026-12-22 rosto-arco: franja em
arco/mechas na fonte `HF_FRINGE3=1` arco 20 mm/dente 4,5 mm +
`MINT_FRINGE_SEP=0,25` ponta afunila (era placa -0,7), massa
vertical olho-boca `HF_FACE3=1` maçã +5 mm/focinho lateral
-3,5 mm/coluna central +2 mm/ponte nariz relevo 1,2 mm +
`HF_NOSE3=1` linha SY1,35, queixo comprime K0,20, canto
mandíbula arredonda; boca lê boca `MOUTH_SX_FIX=0,72`
`MOUTH_LIP_DESAT=0,55`, blush `BLUSH_ALPHA_MAX=0,16`; gate
A=0,22: default == v3 aprovada e envs antigos reproduzem
`6c16421f…` byte-idêntico, `cmp` limpo; blow funda 150,9 mm
`no_limite`/retirada 45,9 mm, lateral 0,0, dobra 90,0/2,5°;
rejeitadas: dente serrilhado 7 mm + ponte linha rosa forte,
cabelo estreito `MINT_SX=1,0` expõe canto quadrado):
`8d8a98b3e0fee2fc56e25e84de1202ab`, 23.127.576 bytes.
Anterior (rosto-redondo): folha
rosto-redondo: veredito Lucas rosto esqueletico/quadrado sobre
`92d5812`; bloco novo pós-TOPO_COL `HF_ROUND2=1,6` — massa
lateral macia fora+frente preenchendo o oco bochecha/mandibula,
bojo da maca alta recua, testa estreita, queixo sobe em arco e
fundo estreita —, olho maior/mais junto/baixo
`EYE_X=0,041 EYE_Y=1,645 EYE_SY=0,72`, boca menor/palida
`MOUTH_SX_FIX=0,60 MOUTH_LIP_DESAT=0,85`, blush discreto
`BLUSH_ALPHA_MAX=0,10`, cabelo sobe `MINT_Y=1,784` +
`MINT_FRINGE_TRIM=0,004` — testa/sobrancelha aparecem; gate
A=0,22: rebake default == variante aprovada e envs antigos
reproduzem `e624f949…` byte-identico, `cmp` limpo; blow funda
150,9 mm `no_limite`/retirada 45,9 mm, lateral 0,0, dobra
90,0/2,5°; rejeitadas: boca subindo 4 mm, franja trim forte,
reverter afunilamentos sozinho quase igual):
`6c16421f50ee2c955a3fd8b4ba76b00c`, 23.127.576 bytes.
Anterior: `e624f949f51ffaff5b8d494a66cf0c81`, 23.127.576 bytes
(silhueta-redonda/topologia-coluna); antes dele:
`8edfb55b9e5f90f620ca87908738e86a`, 23.127.580 bytes
(material-coluna); antes dele:
`2cc67d530fe782772ba6570058873994`, 23.127.580 bytes
(prop2-terco); antes dele:
`88967bd7550bb01bf1f188c583652ed5`, 23.127.580 bytes
(coluna-queixo); antes dele:
`247446f944ab0ca471763a800cf4a97d`, 23.127.584 bytes
(parede-selo); antes dele:
`ecf4bfcff5ba88814a25219e8c245971`, 23.127.576 bytes
(oval-espinho); antes dele:
`1920dc572e314f9349b22a61b1ef2ec9`, 23.127.588 bytes
(selo-coluna); antes dele:
`8255befabfe4a7a612121bb34d14e3f9`, 23.127.580 bytes
(cena neutra perfil-queixo); antes dele:
`baa8a079d6dbf86f757e724d8494e21f`, 23.127.580 bytes
(cena neutra bochecha-massa); antes dele:
`8149cd7a0d41c10f1c36c85e062bd762`, 23.127.584 bytes
(cena neutra proporção); antes dele:
`fede09ec33df17e33988c34b91bb3005`, 23.127.588 bytes
(cena neutra sombreada).
Anterior: `c1195fdbb6c1434f4f75991d3dc5dec0`, 23.127.536 bytes
(cena neutra 4). Defaults novos no fix: `HF_MOUTH_UP_OPEN=0,55`,
`HF_MOUTH_DN_OPEN=0,70`, `HF_SKIN_MOUTH_UP=0`,
`HF_MOUTH_LOOP0_TINT=1`, língua legada `HF_TONGUE_S=1,6`
`HF_TONGUE_DY=-0,012` `HF_TONGUE_DZ=0,012` tinta 0,62/0,30/0,30,
`HF_SOFT_CHEEK_Z=0,007`, `HF_CHEEK_LOBE_Z=0,005`,
`HF_CHEEK_GEO=0,9`, `HF_CHEEK_COLOR=1,25`. Mixer: preset fala
0,26 × envelope (0,45+0,75env), pico ~0,31 (era 0,52).
Anterior: `b32d0d3d06feb77df2218f2e25b0e91f`, 23.127.548 bytes
(cena neutra 3); antes dele: `0efa5ef5017879db7574d7de3e53782f`, 23.127.508 bytes
(cena neutra 2); antes dele: `f370056adbdaf9685497275f562d222e`, 22.813.776 bytes
(cena neutra 1); antes dele: `aa8f8d6d3e831fc66cf8460a1c40b806`, 22.493.852 bytes
(lobo de bochecha baixo + cor + retreat); antes dele:
`2b1649d284732849e7504393e023b6c6`, 22.493.744
bytes (blush radial + morph de bochecha); antes dele: `5831929d97c6a422bcb982ec69087705`, 22.179.700
bytes (morph de pálpebra); antes dele:
`eb7822074b6e881ce40cc8cbe37db4aa`, 21.865.512 bytes (repouso
graduado); `236933674d7ca5a3c6724c37e8f934cf` (0.0.5il).

**Morph `palpebra_semicerrada` (2026-12-22, default vigente):**
olho/socket/lash assados têm peso 100% `DEF-spine.006` e zero nos
ossos `DEF-lid.*` — osso de pálpebra não move olho assado, por isso
semicerrado é morph na fonte (`HF_LID_MORPH=1` default no fix;
`=0` reproduz `eb782207…` byte-idêntico, provado). Delta nas prims
olho/socket/lash da mesh `Plane.011` (demais prims delta zero,
+314 KB), linha da pálpebra desce comprimindo a íris em cima com
cantos quase fixos. Runtime: mixer aplica
`max(lid_half, contato)` × 0,85 (blink 0,9 por cima); contato vem
do `lid_close_fraction` da pose com piso 0,45 (ref semicerrada o
ciclo inteiro). Folha: dose 0,35–0,55 semicerra com íris visível,
0,75 apaga o olho (rejeitada); funda dose ~0,60, retirada ~0,38.

**Blush radial + bochecha de contato (2026-12-22, default
vigente):** primitiva antiga era faixa 44×77 mm com alpha médio
0,027 centrado baixo (y 1,592) — x6 lia risco diagonal + mancha
baixa. Redesenho na fonte (`HF_BLUSH_RADIAL=1` default no fix;
`=0` + `HF_CHEEK_MORPH=0` reproduz `5831929d…`): mesmo nº de
vértices/índices (targets válidos), mapa afim p/ disco largo
sobre a maçã (centro ±37 mm, y 1,620, rx 30/ry 21 mm) + alpha
radial `(1-r²)^1,6 × 0,58` (médio 0,097, máx 0,568), tint
0,98/0,50/0,52. Folha: lê macio e largo funda+retirada, sem
risco/mancha. Morph `bochecha_contato` default ligado (12 mm
fora/9 frente), dirigido runtime pelo mixer a partir da
profundidade medida (retirada 46 mm → 0,45; funda 151 mm →
0,85; contato manda, nunca fase). Bojo geométrico sozinho quase
não lê unshaded — quem lê é o blush acompanhando + selo abaixo.
**Selo labial radial de contato (runtime, `pose_stage.gd`):**
toro/pads/língua ficam atrás da parede plana da bochecha (dose
rim/pad/língua = diff 42–1.005 px, saturada). Disco shader de
frente p/ câmera centrado na junção haste/bochecha, gradiente
radial lábio→pele, raio segue diâmetro de contato, dose segue
`mouth_phys` (`SEAL_A=0` desliga). Depth-off vaza faint de
costas/perfil (residual); depth-on volta a esconder o selo
(provado). **Defaults combo1 (2026-12-22, folha boca-variantes):**
`SEAL_A=0,35 SEAL_S=0,65 SEAL_AXIS=1,0 SEAL_UP=0`, língua
3,5×/cam 0,7 (ponta rosa legível sob a haste na retirada), piso
do `contato_lid` 0,8 (olho semicerrado com íris visível o ciclo
inteiro; 1,0 apaga). Pad 0,78.

**Bochecha na fonte: env-gates novos, defaults NÃO mudaram
(2026-12-22, sonda bochecha-fonte + folha Godot real):** parede
plana é COLOR_0 99% branco (clear da testa no fix apaga a sombra
do bake; rosto UNSHADED só lê cor assada), focinho é o lobo
gaussiano `HF_CHEEK_LOBE_Z=0,036` (crista z161 na altura da boca
vs canto 154,6), canto da boca é lâmina de 17,4 mm em z, morph
`bochecha_contato` do blush desregistrado pelo redesenho radial.
Novos env no fix (defaults byte-idênticos provados: rebake
A=0,22 = md5 da árvore acima, `cmp` limpo): `HF_CHEEK_COLOR`
(sombra COLOR_0 depois do clear), `HF_SOFT_CHEEK_CX/CY`,
`HF_MOUTH_CORNER_RETREAT` (só morph aberto),
`HF_CHEEK_MORPH_FIX` (target do blush na posição final).
Variantes renderizadas e **rejeitadas como default**: cor 0,65
sozinha quase igual na folha (branco puro 99%→40%, sem leitura);
lobo 0,018/0,024/0,028 + soft cheek na maçã derruba a crista
(160,9→149,4/151,8) e a boca lê na retirada, mas expõe buraco
preto triangular da cavidade na funda (persiste com `SEAL_A=0`,
selo grande só mancha) e mancha preta no perfil oposto;
morphfix faz o blush acompanhar mas vira mancha rosa forte com
ponta rosa junto à boca.
**Cena neutra boca/bochecha (2026-12-22, folha
boca-bochecha-neutra):** trapézio preto sobre a boca era a bolsa
`rosto.boca.bolsa` vazando acima do rim em repouso (sonda esconder:
some sem bolsa, persiste sem nariz/blush/lineart/dentes) — bolsa
contida em repouso (`HF_MOUTH_BAG_REST_S=0,72`,
`HF_MOUTH_BAG_REST_Z=-0,009`, morph compensa e abre igual),
repouso menor (`HF_MOUTH_REST_GRAD_S=0,68`, shape p 0,70), lábio
saturado/largo nos loops 1–3. Blush: alpha máx 0,40, falloff 2,0,
disco 34×24 mm em y1,614, zoff 2,2 mm (mancha era disco afundando
na pele; diagonal rosa do perfil era o blush subindo a encosta do
focinho — some com alpha macio). Maçã: `SOFT_CHEEK_Z=0,020` em
y1,605, lobo baixo 0,018, `CHEEK_COLOR=0,95`. Morph `sorriso`
novo na fonte (boca.fonte cantos +6,3 mm a dose 0,8, Plane.011
maçã sobe) dirigido pelo sinal smile do mixer — sorriso lia igual
à neutra antes. Fala preset `boca_abre` 0,30→0,42. Residual
honesto: boca ainda fina/anel pálido em repouso, fala com interior
pálido (banda do rim esticada + fenda da pele pequena), bochecha
frontal ainda parede, focinho em bloco no perfil.

**Cena neutra 2 boca/bochecha (2026-12-22, folha
boca-bochecha-neutra2):** causas provadas por sonda esconder. (1)
O buraco da boca na pele só removia triângulos com z>145 mm
(zmax da pele na boca ~147) — a parede da pele cobria a
`boca.fonte`: miolo pálido no repouso, fala sem interior (some
escondendo `skin.face.003`, que mostra a boca abrindo escura).
Corte vigente `HF_MOUTH_HOLE_Z=0,10`, buraco alinhado ao centro
da boca (cy 1,5865, rx 20/ry 5 mm). (2) A bolsa tinha winding
p/ fora e o runtime força `CULL_BACK` em `rosto.boca.*`: interior
culled, fala lia a parede interna pálida da pele pelo buraco —
`HF_MOUTH_BAG_FLIP=1`. (3) Morph `boca_abre` novo na pele
(`HF_SKIN_MOUTH_MORPH=1`, borda do buraco sobe 15/desce 11 mm):
mixer aplica o mesmo sinal em `boca.fonte`+`Plane.011`, mas em
contato a dose da pele fica contida (0,22; abrindo cheio expunha
anel vermelho ao redor da haste na funda) e `_boca_mi` da
contenção é só a `boca.fonte` (senão some o rosto inteiro).
Repouso com massa: loops externos altos (`GRAD_S=0,95`),
internos na linha de encontro (`REST_INNER_S=0,18`), bolsa
achatada atrás (`BAG_REST_S=0,40`), lábio mais fundo
(`LIP_DEEP=0,45`), boca mais estreita (`SX=0,70`); preset
sorriso `boca_abre` 0,08→0,03. Bochecha: maçã/lobo recuados
(`SOFT_CHEEK_Z=0,011`, `CHEEK_LOBE_Z=0,009`, crista do focinho
cai), vinco mais fundo (`CREASE_Z=0,012`), sombra `COLOR_0`
1,25 (1,7 sujava de cinza — rejeitada; variantes v1/v3/v4 com
crescente preto da bolsa também rejeitadas). Blow sem regressão
na folha (retirada/funda ≈ base, funda 150,9/retirada 45,9 mm,
lateral 0,0). Residual: fala ainda redonda/preta com triângulo
branco no topo, sorriso com banda preta, bochecha frontal ainda
parede rosada (só menos), focinho menor mas presente, transição
bochecha-queixo ainda fraca.

**Cena neutra 4 boca/bochecha (2026-12-22, folha
boca-bochecha-neutra4):** sondas esconder provaram que linha
branca no topo da fala, arco fino acima da boca e aba clara no
perfil eram `skin.lips` (loop externo esticado), não dente (dente
só aparece escondendo a bolsa) e que a língua legada (11 mm,
z 85–95 mm) não lia nada (esconder = idêntico). Causa da aba:
morph abria pra cima (`UP 0,92 × DN 0,55`) + buraco da pele
subindo 6 mm. Vigente: `UP 0,55/DN 0,70`, `SKIN_MOUTH_UP=0`,
loop0 tingido cheio, língua S1,6 recuada/escura lendo no fundo
da fala sem vazar em repouso/sorriso (S2,4 vazava bloco branco —
rejeitada; UP 0,45/DN 0,80 no pico antigo expunha bloco de dente
— rejeitada), mixer fala pico 0,52→0,31. Bochecha: maçã/lobo
recuados, `CHEEK_GEO=0,9`, cor 1,25 — parede frontal e focinho
do perfil só suavizam, seguem residuais (topologia/material
sombreado/cor rica é a próxima rota, não dose). Blow sem
regressão na folha (funda 150,9/retirada 45,9 mm, lateral 0,0).

**Cena neutra sombreada rosto/bochecha/perfil (2026-12-22, folha
rosto-sombreado):** parede rosada frontal era teto do material:
`skin.face.*`/`skin.lips`/`rosto.*` forçados UNSHADED no runtime
+ COLOR_0 cinza (bochecha 0,884, queixo 0,832). Sondas: sombrear
com as normais da fonte não muda a folha (média frontal
ny=0,74/nz=0,65, cone pra cima; sonda Godot ~base mais cinza);
UV do rosto sobreposto (área UV total 2,13>1) não permite mapa
SDF/textura. Vigente na fonte (`HF_FACE_SHADE=1` default no fix;
`=0` + defaults antigos reproduz o anterior): normais proxy
elipsoide (centro y1,632/z0,038, raios 82/118/108 mm) + esferas
maçã/nariz/queixo com máscara suave, blend 0,78 sobre normal
geométrica (frontal vira ny=-0,03/nz=0,80); COLOR_0 quente rico
dose 1,45 (sombra quente r>g>b: lateral/oco sob maçã/mandíbula/
têmpora/nasolabial/lado do nariz; luz maçã/ponte/testa/queixo —
queixo cinza some); perfil geo dose 1,0 (bochecha baixa -6 mm,
mandíbula -4, queixo +7,2, nariz +3,5, filtro -1,5, maçã +3).
Runtime (`pose_stage_core._override_skin_hair_albedo`):
`skin.face.*` sombreado per-pixel lambert-wrap, albedo
0,95/0,77/0,69×0,98, roughness 0,7, especular 0,15;
`skin.lips` sombreado albedo branco (COLOR_0 manda; tom rosa por
cima saturava placa vermelha), roughness 0,8/especular 0,08;
olho/blush/bolsa seguem unshaded. Blush alpha máx 0,22/falloff
3,2 (disco lia redondo sobre pele modelada), lábio
`MOUTH_LIP_DEEP=0,55`, língua achatada `TONGUE_SY=0,55` tinta
0,50/0,22/0,24 (bolha da fala some). Rejeitadas: albedo 0,82
(cinza), 1,12 (estoura testa/queixo), diffuse toon (mancha
branca no queixo), geo forte 1,6+queixo 2,2 (queixo triângulo,
focinho maior). Folha: bochecha modela, queixo/mandíbula leem,
lábio rosa sem placa vermelha, sorriso/fala/olho semicerrado
sem regressão; blow funda 150,9/retirada 45,9 mm lateral 0,0.
Residual honesto: nariz frontal ainda fraco, boca de repouso
ainda placa rosa fina, perfil com focinho + queixo longo
diagonal, rosto largo embaixo — proporção/topologia é a
próxima rota, não dose de cor.

**Cena neutra proporção rosto (2026-12-22, folha
rosto-proporcao):** gate antes de mexer: rebake default A=0,22
byte-idêntico ao anterior (`fede09ec…`, `cmp` limpo). Medido na
fonte: largura frontal (z>90 mm) y1,62=150 y1,59=129 y1,58=117
y1,57=95 y1,56=61 mm (taper brusco = triângulo diagonal longo),
queixo frontal y1,552 (terço inferior boca→queixo 34,1 mm),
nariz relevo centro×lateral 8–10 mm mas decalque
`rosto.face_nose` 4,5 mm atrás da pele e ponta 44 mm enterrada
(causa do nariz frontal invisível), rim da boca plano conformado
na pele (placa rosa). Vigente na fonte: `HF_PROP=1` (estreita
mandíbula/bochecha baixa com gate |x|>30 mm — buraco da boca
intacto —, sobe queixo/jaw 7 mm sem mover centro da boca, recua
queixo 4 mm no perfil; largura y1,59 129→113, y1,58 117→95,
terço inferior 34,1→27,1 mm, perfil z y1,565 119,6→114,9),
`HF_NOSE_ZOFF=0,0008`/`HF_NOSE_TIP_ZOFF=0,0006` (linha+ponta
sobre a pele: nariz lê frontal/¾ sem bico),
`HF_MOUTH_LIP_Z=0,0028` (bojo labial em z, inferior mais cheio:
repouso com massa, menos placa). Rejeitadas: `HF_PROP=1,25/1,6`
pinça a mandíbula e expõe mancha branca sob o queixo; recuo de
perfil extra (cheek/chin/soft) não salvou a dose forte. Folha:
nariz legível, boca com massa, terço inferior mais curto/estreito,
sorriso/fala/olho semicerrado/blush sem regressão; blow funda
150,9/retirada 45,9 mm, lateral 0,0, dobra 90/2,5°. Residual
honesto: focinho de perfil ainda presente (bochecha/massa da
boca), bochecha frontal ainda parede rosada larga, queixo ainda
apontado — proporção melhorou, não fechou.

**Cena neutra bochecha-massa (2026-12-22, folha
bochecha-massa):** dose env saturou (SOFT_CHEEK/CHEEK_GEO/
FACE_CHEEK_REC/FACE_COLOR fortes = folha ~base, focinho pior —
rejeitadas). Sonda na fonte: platô z x30–50 mm 134–146 mm plano
em y1,59–1,62 + normal proxy uniforme + COLOR_0 parede 0,94 vs
maçã 1,00 = parede rosada frontal; coluna x40 z144 mm na altura
da boca (focinho); queixo largura z>110 mm só 18 mm (apontado);
lábio cor média 0,835/0,396/0,383 (placa vermelha). Vigente na
fonte: bloco novo pós-PROP `HF_CHEEK_MASS=1,2` (domo da maçã
alto y1,618, oco sob a maçã, vale nasolabial, transição
mandíbula, queixo alargado; cor quente sombra/luz e normal
proxy local maçã convexa/oco côncavo acompanhando; boca/blush
conformam depois), `HF_MOUTH_LIP_DESAT=0,4` (repouso rosa-pele
com massa, sem placa), blush discreto sobre a maçã
(`BLUSH_ALPHA_MAX=0,16`, `BLUSH_CY=1,618`), focinho recua
(`SOFT_CHEEK_Z=0,004`, `CHEEK_LOBE_Z=0,002`). Gate: rebake
default byte-idêntico à variante aprovada; env-gated com
valores antigos reproduz `8149cd7a…` byte-idêntico. Folha:
parede quebra (maçã clara/oco/vale), sorriso/fala/olho/nariz
sem regressão, perfil bojo redondo em vez de bloco + lábio
vermelho pendurado; blow funda 150,9/retirada 45,9 mm, lateral
0,0, dobra 90/2,5°. Residual honesto: focinho/projeção do
perfil ainda presente, queixo ainda apontado/recurado, parede
frontal ainda rosada larga (menos) — bochecha melhorou, não
fechou.

**Cena neutra perfil/queixo (2026-12-22, folha
perfil-queixo):** sonda na fonte (`baa8a079…`): lábio z141,0 em
y1,594 vs queixo z113,9 em y1,558 (27 mm à frente), coluna x40
z144,4 em y1,606 (focinho), queixo largura z>110 mm só 19,6 mm
(apontado/recurado). Vigente na fonte: bloco pós-CHEEK_MASS
`HF_PROFILE_CHIN=1,3` (bochecha baixa x±42 recua 9,1 mm, centro
da boca só 2,0 mm — recuar 9/5 mm soltava o selo da retirada,
rejeitadas; vinco mental, queixo avança 11,0 mm/alarga 23% com
transição de mandíbula, cor/normal proxy do queixo; bolsa recua
2,0 mm + canto 15,6 mm extra — sem isso vazava mancha escura da
bolsa no perfil, sonda esconder provou —, língua/dente recuam
2,6 mm, morph aberto compensa igual, cavidade não abre).
Resultado medido: lábio 137,9, queixo z123,4 (gap 27→14,5 mm),
queixo z>110 19,6→41,6 mm, coluna x40 y1,590 124,0→114,5 mm.
Gate: default == variante aprovada e `HF_PROFILE_CHIN=0`
reproduz `baa8a079…` byte-idêntico. Folha: perfil com queixo
presente e focinho menor, frontal queixo redondo, sorriso/fala/
olho/nariz/blush sem regressão; blow funda 150,9/retirada
45,9 mm, lateral 0,0, dobra 90/2,5°, selo da retirada em anel
mais fino que o blob da base. Residual honesto: focinho/bojo
do perfil ainda presente, parede frontal ainda rosada larga,
lábio de repouso ainda placa rosa — melhorou, não fechou.

**Selo segue a coluna recuada (2026-12-22, folha selo-coluna):**
causa do focinho que não recuava: o snapshot de lábios do runtime
excluía a `boca.fonte` (pin não toca a bolsa) e o `lip_c` era o
`skin.lips` legado retraído (média z115,4 mm, fixo) — mira/selo/
rim/cavidade derivavam dele, não do centro real da boca (rim
z137,9 mm, média z122,5 mm); recuar o centro soltava o selo.
Vigente runtime (`pose_stage.gd`): `_blow_lips_snapshot` lê os
loops `skin.lips` da `boca.fonte` (`SEAL_SRC=0` volta ao legado;
pin segue sem tocar a bolsa), cavidade escondida na funda
(`CAV_DEEP_HIDE=0` volta; com o centro na fonte ela virava cunha
preta na funda — sonda esconder provou —, rim/selo leem e a
retirada mantém o fundo escuro). Vigente na fonte: bloco
pós-PROFILE_CHIN `HF_SEAL_COL=1,0` (coluna centro recua 6,5 mm,
massa sobe pra maçã alta, parede frontal estreita/oco, vinco
mental; bolsa/canto/dente/língua/canal/legado recuam 6,0 mm
junto — profundidade medida não muda), lábio repouso menos placa
(`MOUTH_LIP_DESAT=0,55`, `MOUTH_LIP_Z=0,0018`), fala não projeta
(`MOUTH_RIM_FWD=-0,005`), língua contida (`TONGUE_S=1,35`,
`TONGUE_DZ=0,002`, `MOUTH_BAG_REST_S=0,32`). Medido: perfil
centro y1,598 z135,7→129,8 mm, gap lábio-queixo 12,3→7,8 mm.
Gate: rebake default == variante aprovada (`1920dc57…`) e
`HF_SEAL_COL=0` + envs antigos reproduz `8255befa…`
byte-idêntico. Folha: parede frontal mais estreita com oco,
lábio rosa-pele, perfil focinho menor, sorriso/fala/olho/nariz/
blush sem regressão; blow retirada com boca escura legível ao
redor da haste, funda rosto intacto, funda 150,9/retirada
45,9 mm, lateral 0,0, dobra 90/2,5°. Rejeitadas: dose 1,3/1,6
(oco suja, espinho vermelho no perfil), 0,8 (ganho menor),
cavidade menor/funda (cunha preta persiste menor, retirada perde
leitura), compensação de mira ±7 mm (profundidade ±7,0 mm; o
centro da fonte posado já coincide no eixo). Residual honesto:
bojo do perfil ainda presente, lábio de repouso ainda placa rosa
(menor), espinho vermelho da língua no perfil, oval preto sob o
queixo na funda de perfil — melhorou, não fechou.

**Oval/espinho (2026-12-22, folha oval-espinho):** causas por
sonda esconder elemento a elemento. (1) Oval preto sob o queixo
na funda de perfil NÃO era cavidade/canal/bolsa/pads/anel/selo/
língua (persiste escondendo cada um, diff 0; some sem a peça):
era fundo visível entre haste externa e trecho inserido, que a
curva da garganta com arco L=110 mm (raio ~70 mm) punha fora da
silhueta do pescoço. Runtime vigente: arco `CURVE_L` default
0,045 m (raio ~29 mm, curva na faringe e desce dentro do
pescoço; `CURVE_L=0.110` = anterior, 0,035 expunha dente no
lábio inferior — rejeitado; rim/tubo/língua/selo maiores não
preenchiam o oval — rejeitados). (2) Espinho vermelho do perfil
neutro NÃO era língua (esconder = idêntico): era a lâmina da
bolsa `rosto.boca.bolsa` em repouso (some escondendo a bolsa).
Fonte vigente: `MOUTH_BAG_REST_Z=-0,024` (era -0,009; morph
compensa, aberto igual), `MOUTH_BAG_REST_S=0,22` (0,32),
`MOUTH_LIP_DESAT=0,75`/`MOUTH_LIP_DEEP=0,35` (placa rosa
menor/pálida), `CHEEK_MASS=1,5`/`PROFILE_CHIN=1,45` (domo/oco
quebram a parede, queixo/coluna). Gate A=0,22: rebake default
== variante aprovada (`ecf4bfcf…`) e envs antigos reproduzem
`1920dc57…` byte-idêntico (`cmp` limpo). Folha: oval vira fenda
fina, espinho vira linha fina, fala de perfil sem lâmina,
sorriso/fala/olho/blush sem regressão; blow funda 150,9 mm
`no_limite`/retirada 45,9 mm, lateral 0,0, dobra 90/2,5°,
testes mínimos + mixer FAILURES 0, 0 SCRIPT ERROR. Residual
honesto: bojo do perfil e parede frontal rosada ainda presentes
(menos), placa rosa menor, fenda fina sob o queixo — melhorou,
não fechou.

**Parede/selo (2026-12-22, folha parede-selo):** sondas
esconder: placa rosa some sem `skin.lips` (parede/oco ficam =
pele); selo radial escondido = folha ~idêntica e dose alta vira
mancha vermelha sobre a haste (rejeitada); arco da funda é o rim
(diff 1.896 px). Sonda na fonte (`ecf4bfcf`): domo da maçã
x40–50 z144–145 mm (quase nariz), vale x30 z128–134, cor maçã
1,02 estourada × parede 0,855 × oco 0,63 — contraste de manchas
= parede rosada + bojo; lábio oval uniforme 50 mm, cor média
0,90/0,56/0,52. Vigente na fonte: bloco pós-SEAL_COL
`HF_WALL_FORM=1,0` (domo desce, vale/oco preenchem — volume
conservado —, parede recua leve, cor comprime quente, normal
proxy suaviza; boca/blush conformam depois) e `HF_LIP_FORM=1,2`
(canto afina, superior menor, linha central escura, canto funde
na pele, morph aberto igual), repouso menor/estreito
(`MOUTH_REST_GRAD_S=0,80`, `MOUTH_SX_FIX=0,64`). Runtime:
rim do selo `RIM_S=1,25`/`RIM_OUT=0,020` (arco completo ao
redor da haste na funda; env volta ao anterior). Gate A=0,22:
rebake default == variante aprovada (`247446f9…`) e envs
antigos reproduzem `ecf4bfcf…` byte-idêntico (`cmp` limpo).
Folha: placa menor com linha central, parede frontal limpa
(oco clareou), sorriso natural, fala abre, perfil lábio menor;
blow funda 150,9 mm `no_limite`/retirada 45,9 mm, lateral 0,0,
dobra 90/2,5°, testes mínimos + mixer FAILURES 0, 0 SCRIPT
ERROR. Residual honesto: bojo do perfil e parede rosada ainda
presentes (menos), placa menor, fenda fina sob o queixo —
melhorou, não fechou.

**Coluna centro/queixo + linha labial (2026-12-22, folha
coluna-queixo):** sonda na fonte (`247446f9`): bojo é coluna
x40–50 z135–142 mm em y1,605–1,625 (quase nível do nariz) com
trincheira x30 z105–119; cor maçã/filtro 1,01 estourada × parede
0,74 × queixo 0,95; queixo centro z124 projeta 9 mm sobre o vinco
sublabial 114,6 e quase alcança o lábio 130,2. Vigente na fonte:
bloco pós-WALL_FORM `HF_COL_CHIN=1,8` (coluna lateral recua
7,2 mm, vale preenche, filtro centro recua sem mover o centro da
boca — lábio z130,2→129,4, selo runtime lê os loops e acompanha
sem soltar —, queixo recua 4,5/alarga, vinco mental, cor comprime
quente, normal proxy suaviza; boca/blush conformam depois) e
`HF_LIP_LINE=2,2` (linha central de encontro mais escura/estreita
nos loops 1–2 sem escurecer a placa). Gate A=0,22: rebake default
== variante aprovada (`88967bd7…`) e `HF_COL_CHIN=0 HF_LIP_LINE=0`
reproduz `247446f9…` byte-idêntico (`cmp` limpo). Folha: parede
frontal menos rosada/estourada, maçã definida, queixo menos
branco/apontado no perfil, linha central visível em
repouso/sorriso, fala/olho semicerrado/blush/nariz sem regressão;
blow funda 150,9 mm `no_limite`/retirada 45,9 mm, lateral 0,0,
dobra 90/2,5°, testes mínimos + mixer FAILURES 0, 0 SCRIPT ERROR.
Rejeitadas: dose 0,7/1,0/1,4 (ganho menor, linha central quase
igual no zoom). Residual honesto: bojo do perfil e parede rosada
ainda presentes (menos), placa rosa menor, fenda fina sob o
queixo na funda — melhorou, não fechou.

**Proporção estrutural terço inferior (2026-12-22, folha
prop2-terco):** sonda na fonte (`88967bd7`): coluna lateral
xmax 104 mm em y1,600 / 99 mm em y1,590 colapsa pra 41 mm em
y1,570 (silhueta retângulo até a boca + diagonal brusca);
queixo frente z119,6 em y1,560 com penhasco pra z64,8 em
y1,555 (prateleira); terço inferior ~36 mm vs nariz-boca
38 mm. Vigente na fonte: bloco pós-COL_CHIN `HF_PROP2=1,4`
(remap de proporção, perfil linear em y, sem dose
gaussiana/cor: coluna lateral afunila por faixa — xmax
104→88,6 em y1,600, 99→84,9 em y1,590 —, terço inferior
comprime subindo queixo/mandíbula até 8,4 mm com centro da
boca intacto, prateleira arredonda com frente recuando e
underside avançando; boca/blush conformam depois). Gate
A=0,22: rebake default == variante aprovada (`2cc67d53…`) e
`HF_PROP2=0` reproduz `88967bd7…` byte-idêntico (`cmp`
limpo). Folha: mandíbula afunila, queixo mais curto/redondo,
perfil sem prateleira tão marcada, olho/blush/sorriso/fala/
nariz sem regressão; blow funda 150,9 mm `no_limite`/
retirada 45,9 mm, lateral 0,0, dobra 90/2,5°, testes
mínimos + mixer FAILURES 0/PASS, 0 SCRIPT ERROR. Rejeitadas:
dose 0,7/1,0 (ganho menor, retângulo ainda lê). Residual
honesto: parede frontal rosada e bojo do perfil ainda
presentes, placa rosa menor no repouso, underside do queixo
ainda lê linha reta no perfil — melhorou, não fechou.

**Material/coluna/underside (2026-12-22, folha
material-coluna):** sonda na fonte (`2cc67d53`): parede rosada =
coluna x40–50 z121–134 mm em y1,60–1,61 com `COLOR_0` estourado
1,05/1,05 (acima de 1 = placa rosa sem modelagem) e normal proxy
uniforme ny=-0,33/nz=0,69–0,74; underside do queixo cortado reto
(ymin frontal 1,5642 plano em z95–120 mm, penhasco z116,6 em
y1,564 → z70,5 em y1,562, triângulos longos p/ a camada underside
y~1,568 z60–67 = linha reta no perfil). Vigente na fonte: bloco
pós-PROP2 `HF_MAT_COL=1,0` (massa da coluna redistribui — coluna
recua 6,0/4,8 mm, vale nasolabial preenche, maçã sobe, oco sob a
maçã, volume conservado —, coluna frontal afunila 5,5% em x,
fundo do queixo curva: frente desce 3,2 mm uniforme e underside
desce em arco até 4,5 mm com pico em z~78 mm; cor quente rica
comprimida com teto <1 e sombra quente sob maçã/mandíbula/
underside; normal proxy diagonal da coluna + underside p/ baixo;
boca/blush conformam depois). Gate A=0,22: rebake default ==
variante aprovada (`8edfb55b…`) e `HF_MAT_COL=0` reproduz
`2cc67d53…` byte-idêntico (`cmp` limpo). Folha: parede frontal
modela (maçã/oco diagonal, sem placa rosa estourada), queixo
redondo com underside curvo no perfil, sorriso/fala/olho
semicerrado/blush/nariz sem regressão; blow funda 150,9 mm
`no_limite`/retirada 45,9 mm, lateral 0,0, dobra 90/2,5°,
testes mínimos + mixer FAILURES 0/PASS, 0 SCRIPT ERROR.
Rejeitadas: dose 1,3/1,4 (queixo aponta em triângulo, sombra
suja), 0,7 (ganho menor). Residual honesto: bojo do perfil e
parede rosada ainda presentes (menos), placa rosa menor no
repouso, fenda fina sob o queixo na funda — melhorou, não
fechou.

**Resolvido e default (2026-12-22, folha cavidade-lobo):** o
buraco preto era o elipsoide runtime `OralCavity` furando a
parede quando o lobo baixa (sonda esconder = buraco some).
Contenção runtime: cavidade 0,7×, recuada 12 mm no eixo, sem
deslocamento p/ câmera (`CAV_S/CAV_IN/CAV_CAM`, defaults novos
em `pose_stage.gd`) — base com cavidade contida sem regressão.
Defaults da fonte: `CHEEK_LOBE_Z=0,024`, `SOFT_CHEEK_Z=0,014`,
`CHEEK_COLOR=0,65`, `MOUTH_CORNER_RETREAT=0,006`, SEM
`CHEEK_MORPH_FIX` (mancha). Boca lê na retirada, funda sem
triângulo preto; residual: espinho rosa do nariz, parede da
bochecha ainda plana, selo da funda pouco legível, blush
diagonal forte.

**Repouso graduado da boca (2026-12-22, default vigente):** a
fenda achatada de repouso esticava p99 13,11x/57,37x no morph
`boca_abre`; meia-altura de repouso por loop (rim entreaberto com
massa labial, bolsa já tubo por dentro escondida atrás do rim)
derruba para 4,67x/3,69x. Defaults do fix reproduzem a variante
sem env — equivalente a `HF_MOUTH_REST_GRAD=1
HF_MOUTH_REST_GRAD_V2=1 HF_MOUTH_OPEN_S=0.82
HF_MOUTH_MORPH_NORMAL=1 HF_MOUTH_LIP_PALE=1` no bake `A=0.22`
(provado: bake default == bake com env == rebake, byte-idêntico,
md5 acima; base/patch do pacote verificado `hibana.base.glb`
`9d53def9225b871bbbda538a928cc0a7`, `patch_posed.json`
`9800e634cf5b7452b6141a060910be19`). Contenção runtime da
`boca.fonte` na funda (>90 mm) CONTINUA: desocultar não ganhou
na folha. Lábio pálido por `COLOR_0` nos loops 0–3; morph ganha
target NORMAL.

**Gate de reprodução FECHADO (2026-12-22, frente A local):** a
causa era o `A` da receita, não env nem base. Rebake limpo com
`A=0.22`, env vazia (só `BAKE_SRC`/`BAKE_PATCH` do pacote
verificado por md5), `FACE_FIX` ligado, sai **byte-idêntico** ao
GLB da árvore (md5 `236933674d7ca5a3c6724c37e8f934cf`,
21.859.648 bytes, `cmp` limpo). O `A=0.13` documentado (final da
malha34) gera `4236c74e…`, 21.859.688 bytes: os +40 bytes são
JSON +8 e BIN +32 (bufferView 495 +30 = +15 índices/+5 triângulos
em `skin.face.003`, +2 de alinhamento); nós/malhas/materiais/
skins/imagens idênticos, mas o rosto sai sistematicamente mais
largo (razão X ≈1,13 em dentes/boca/língua/lábios, Δmáx 13,7 mm
em `skin.face.003`) — folha A/B no Godot real confirmou
bochecha/mandíbula largas e bico mais projetado: regressão, não
ruído. A geração 0.0.5ik/il usou `A=0.22` sem registrar; a
receita acima agora registra. Rebake de entrega: `A=0.22`,
defaults, sem env de dose.

**Sonda NORMAL (2026-12-22):** GLB-sonda com NORMAL das prims
.0–.5 de `Plane.011` negado renderizou diff ≈ 0 contra a base
(8 px na funda, 1 px na retirada) — o rosto roda UNSHADED + cor
por vértice (`_override_skin_hair_albedo`), então rebake de
NORMAL sozinho não muda a folha. Normais em cone/nariz pra
trás/winding do olho/`boca_abre` sem NORMAL são correção de
arquivo e pré-requisito de sombreamento futuro; ataque visual é
material/`COLOR_0` proxy + blush, depois do gate de reprodução.

**Facelab r2 verificado aqui (2026-12-22):** import no Godot 4.7.2
limpo (erro de tangentes/UV do r1 sumiu), `tests.tscn` 20 PASSA mas
1 `SCRIPT ERROR` (`golden["chin"]` lido de `golden["head"]`; 2
critérios não rodaram), driver 0,362 ms/passo medido aqui. Sondas
novas no nosso GLB: UV rosto 99,975% sobreposto e corpo 91,8%
(`Plane.011`/`Plane.017.1`), sem `TANGENT`, `stretch` da
`boca.fonte` em `boca_aberta` p99 7,52x com 47 triângulos dobrados,
`seam` rosto×corpo sem anel compartilhado. Porte na fonte (quando o
gate fechar): boca em anéis com bolsa soldada reescalada ao nosso
selo (abertura dele 54,2 mm interincisal; nosso eixo/raio medidos no
runtime), morphs com NORMAL, olho/socket com winding corrigido,
unwrap único não-espelhado antes de mapa SDF/normal. Até lá, a
contenção runtime na funda (>90 mm) esconde `boca.fonte`+pads e o
fundo escuro/rim leem o selo; retirada mantém a boca da fonte.

**FACE_STEP (2026-12-25 local sobre `8146d3b`, Lucas autorizou a
ponta):** linha de degrau horizontal na bochecha — `xmax` saltava
61,6 (y1600) → 74,0 mm (y1610) e z x55–68 saltava 95,9 → 116,3 mm
(y1590→1600), prateleira lateral aparecendo de uma vez. Bloco final
`HF_FACE_STEP=1` (out 14 mm rampa y~1598 + fill 22 mm y~1592,
geometria pura, volume soma sob a prateleira, nada recua/achata)
→ GLB `89221895`; gate dois sentidos: rebake default `A=0,22`
byte-idêntico 2× e ao GLB julgado, `HF_FACE_STEP=0` reproduz
`690888b3` (`8146d3b`). Folha: bochecha baixa mais cheia/redonda,
contorno contínuo, degrau mais fraco (não sumiu); medidas/testes
intactos. Variantes out6/fill10 e out10/fill16 ganho menor.

**FACE_WRAP3D (2026-12-25 local sobre `5285465`, Lucas autorizou a
ponta):** terço inferior placa trapezoidal larga/plana, cantos
pontudos na altura da boca, degrau horizontal — z frontal
~106–114 mm reto de x20 a x68 em y1590–1610 (seção transversal
reta, não arco), xmax 71,5 mm em y1590 sobre queixo 56,0 mm em
y1580. Bloco final `HF_FACE_WRAP3D=1` (wrap elipsoidal: z recua
24 mm progressivo com |x|, canto arredonda 16 mm p/ dentro em
curva contínua, volume +8 mm no meio da bochecha; geometria pura,
zero cor/normal, centro/boca/nariz/olho intactos, queixo nunca
avança, contato runtime) → GLB `3d3d8d42`; gate dois sentidos:
rebake default `A=0,22` byte-idêntico 2× e ao GLB julgado,
`HF_FACE_WRAP3D=0` reproduz `89221895` (`5285465`). Folha:
cantos pontudos somem, terço inferior oval, degrau mais fraco,
funda bochecha abraça em arco; medidas/testes intactos.
Variantes wrap12/corner5/vol4 (sutil), wrap20/corner9/vol7
(ganho menor), wrap28/corner13/vol10 (pinça mais) rejeitadas.

**FACE_ARC3D (2026-12-25 local sobre `0ac5f30`, Lucas autorizou a
ponta):** parede olho-boca placa frontal reta — z ~112–116 mm
constante de x0 a x40 em y1600–1640, penhasco x50 z~94/x60
z~59–85 (seção caixa); `xmax` salta 70,3 (y1600) → 78,5 mm
(y1610) → 82,0 (y1630), prateleira/degrau. Bloco final
`HF_FACE_ARC3D=1` (arco elipsoidal saturante do terço médio: z
recua 26 mm progressivo desde x18, centro/nariz/boca/olho
intactos; prateleira arredonda puxando x 14 mm p/ dentro e massa
desce 10 mm em y~1628, silhueta contínua 57→61→65→67→72→73 mm
sem salto; volume +8 mm no meio da bochecha; geometria pura, zero
cor/normal, queixo nunca avança, contato runtime) → GLB
`614770c9`; gate dois sentidos: rebake default `A=0,22`
byte-idêntico 2× e ao GLB julgado, `HF_FACE_ARC3D=0` reproduz
`3d3d8d42` (`0ac5f30`). Folha: funda bochecha oval (base
trapézio de cantos), neutra contorno contínuo; degrau de cor
ainda visível; medidas/testes intactos. Variantes arc16/shelf6
(sutil), arc26/shelf10 sem drop (silhueta não movia), arc36/
shelf18/drop14 (pinça têmpora) rejeitadas.

**FACE_JAWARC (2026-12-25 local sobre `f5ab81b`, Lucas autorizou a
ponta):** esquina inferior da bochecha placa/prateleira — `xmax`
60,5 (y1590) → 70,2 mm (y1620), z frontal x40 salta 52 (y1580) →
121 mm (y1590), underside do queixo reto (ymin 1575 plano, espinho
no perfil), faixa `COLOR_0` rosa com bordas horizontais duras
(g 0,74–0,80 em y1600–1620 × 0,95 em y1640+). Rejeitadas na folha:
fill-forward do recesso (quadra a mandíbula, bloco retangular) e
esquina entrando/recuando (taper V esquelético + lascas pretas na
funda). Bloco final `HF_FACE_JAWARC=1` (arco convexo da esquina:
massa lateral +10 mm em x na altura da boca sem plano frontal novo,
underside desce 6 mm em arco atrás da ponta — queixo bola, nunca
avança —, degrau de cor suaviza na vertical feather 0,4; centro/
boca/olho intactos, contato runtime) → GLB `6b59f031`; gate dois
sentidos: rebake default `A=0,22` byte-idêntico 2× e ao GLB julgado,
`HF_FACE_JAWARC=0` reproduz `614770c9` (`f5ab81b`). Folha: esquina
mandibular oval/convexa, queixo menos V, degrau mais fraco, funda
bochecha oval sem lasca; medidas/testes intactos. Variantes out16
(mandíbula pesada/trapezoidal), feather0 (≈igual), chin-only
(sutil) rejeitadas.

**FACE_CHEEKOVAL (2026-12-25 local sobre `b325cb1`, Lucas autorizou
a ponta):** placa rosa frontal plana + degrau na bochecha — silhueta
lateral em platô reto (`xmax` 72,7–74,0 mm de y1600 a y1660, lado
vertical = quadrado), seção frontal plana (z 114–120 mm constante de
x10 a x40 em y1600–1640), faixa `COLOR_0` rosa g 0,77–0,82 em
y1590–1620 com borda dura em y1630 (g 0,92). Bloco final
`HF_FACE_CHEEKOVAL=1` (pico oval da silhueta: massa +8 mm em x no
pico y~1628, lados entram 13 mm abaixo/11 mm acima em curva
contínua; seção frontal vira arco: z recua 26 mm saturante desde
x30 + domo de volume +10 mm no meio da bochecha; feather de cor 2D
0,85 apaga a borda dura — detalhe de superfície, forma vem da
geometria; centro/boca/olho intactos, queixo nunca avança, contato
runtime) → GLB `327e8933`; gate dois sentidos: rebake default
`A=0,22` byte-idêntico 2× e ao GLB julgado,
`HF_FACE_CHEEKOVAL=0` reproduz `6b59f031` (`b325cb1`). Folha:
neutra terço inferior oval (placa retangular some), funda/retirada
bochecha oval mais estreita sem lasca, perfil em arco, olho grande
semicerrado intacto; placa rosa e linhas de degrau mais fracas mas
visíveis; medidas/testes intactos. Variantes oval-só, arco-só e
combo moderado ganho menor; feather é coadjuvante.

**FACE_WALLVOL (2026-12-25 local sobre `eb2892a`, Lucas autorizou
a ponta):** placa rosa frontal ainda legível + degraus — parede
olho-boca plana (z 120–131 mm constante x0–40/y1600–1650 em
`skin.face.003`, GLB `327e8933`), degrau vertical +14 mm em
y1650→1660, faixa `COLOR_0` rosa retangular g 0,80–0,85
y1600–1620 → 0,91–0,93 y1630. Bloco final `HF_FACE_WALLVOL=1`
(domo largo de volume +12 mm gaussiana x30/y1630 — não dose
pontual hamster; preenchimento do vale y1652 +8 mm, curva vertical
contínua até a testa; blush redistribuído em oval gaussiano 0,85,
superfície coadjuvante, forma vem do domo; centro/boca/olho/
queixo intactos, contato runtime) → GLB `410d4dd3`; gate dois
sentidos: rebake default `A=0,22` byte-idêntico 2× e ao GLB
julgado, `HF_FACE_WALLVOL=0` reproduz `327e8933` (`eb2892a`).
Folha: placa retangular some, blush oval, degrau horizontal some
na frente/retirada, olho grande semicerrado intacto, sem focinho;
disco funda/fenda retirada/boca repouso seguem residuais.
Variantes: moderada ganho menor, forte (dome16) aperta olho/
projeta bochecha, geometria-só mantém placa rosa.

**FACE_SIDEWRAP (2026-12-25 local sobre `f0b8ee1`, Lucas autorizou
a ponta e corrigiu no meio: «rosto cada vez menor, formato não
redondo, parar de encolher, largura e massa redonda real, reverter
estreitamento»):** parede frontal plana z132–137 mm x0–40/y1580–1650
e penhasco lateral x50→60 (z126→102→68 em y1620) = borda da placa
rosa; `xmax` tinha caído pra 75,3 mm (era 88,3 em y1610 antes dos
tapers). Wrap-z sozinho (14/24/34 mm) foi sutil de frente e
rejeitado. Bloco final `HF_FACE_SIDEWRAP=1` soma massa, nunca
subtrai: bochecha alarga +14 mm pra fora (gaussiana y1622, `xmax`
75,3→84,7 mm), lateral gira pra frente +20 mm fechando o penhasco,
blush da placa suaviza (superfície coadjuvante), cabelo lateral
recua/abre atrás da casca nova (sem lasca preta); centro/boca/
olho/queixo intactos, contato runtime. → GLB `54397386`; gate dois
sentidos: rebake default `A=0,22` byte-idêntico 2× e ao GLB julgado,
`HF_FACE_SIDEWRAP=0` reproduz `410d4dd3` (`f0b8ee1`). Folha: rosto
mais largo/cheio e redondo neutra/3-4/funda/retirada, sem encolher;
disco funda/fenda retirada/boca repouso seguem residuais.
Variantes: wrap-só sutil, wide16 sem recuo de cabelo expõe lascas
pretas, geometria-só mantém placa.

**FACE_BIGROUND (2026-12-25 local sobre `c8b4e5c`, Lucas autorizou
a ponta: «rosto cada vez menor, formato nao redondo» + prioridade
«perfil boca aberta bem feio»):** `xmax` 84,7 mm no pico mas
mandibula y1590 so 71,9/testa y1680 68,1, parede frontal z135-137
constante com penhasco lateral; no perfil funda/retirada a placa
rosa cobre a boca (labio z134 atras da parede z136), queixo
espinho sob o disco, underside diagonal. Bloco final
`HF_FACE_BIGROUND=1` soma massa, nunca encolhe: largura larga
convexa +11 mm (xmax 84,7→94,8, mandibula 71,9→83,5), massa
perioral macia +7 mm (sigma assimetrica, queixo nunca avanca),
arco de mandibula desce 10 mm + queixo bola desce 9 mm atras da
ponta, lateral gira +10 mm fechando o penhasco, cabelo lateral
recua/abre; cor coadjuvante leve. `boca.fonte` NAO move: mover
quebra mira/selo (shaft_r 28,9→29,8-30,9, variantes rejeitadas).
→ GLB `936ed535`; gate dois sentidos: rebake default `A=0,22`
byte-identico 2x e ao GLB julgado, `HF_FACE_BIGROUND=0` reproduz
`54397386` (`c8b4e5c`). Folha: neutra/3-4 maior e redonda, funda
selo preservado, perfil underside/queixo mais redondos; placa/
disco no perfil e faixas seguem residuais. Variantes wide14-16
retangulo/mancha, muzzle14-18 focinho/selo pior rejeitadas.

**FACE_PROFARC (2026-12-25 local sobre `6e4256f`, Lucas autorizou
a ponta: perfil boca aberta feio + massa larga redonda, sem
encolher):** parede frontal z136-139 constante x15-60/y1580-1640
com `boca.fonte` z134 atras = placa rosa cobre boca/selo no perfil
funda/retirada; queixo z133/y1560 com penhasco pra z61/y1540 =
espinho sob o disco; cabelo cobre o olho no perfil. Bloco final
`HF_FACE_PROFARC=1`, largura X intacta (`xmax` 94,8, nao encolhe):
parede da bochecha recua 20 mm fora do centro + parede central
acima da boca recua 14 mm (arco convexo 3D, labio protrui no
perfil), underside desce 9 mm atras da ponta, queixo recua 7 mm
(nunca avanca), cabelo lateral na altura do olho recua 16 mm.
`boca.fonte` nao move. → GLB `c6c12d2f`; gate dois sentidos:
rebake default `A=0,22` byte-identico 2x e ao GLB julgado,
`HF_FACE_PROFARC=0` reproduz `936ed535` (`6e4256f`). Folha: perfil
funda disco/selo protrui da placa, espinho menor, neutra perfil
arco nariz-boca legivel, frente largura intacta; placa/faixas e
olho escondido na funda seguem residuais. Variantes recess12
sutil, recess28/center24 lascas pretas/fenda escura rejeitadas.

**FACE_LIPFRONT (2026-12-25 local sobre `c6e1ea0`):** a placa que
cobre o selo no perfil nao era a parede de y1632. Medido em
`skin.face.003` do GLB `c6c12d2f`: pico no centro da boca y1588
z136 mm, `boca.fonte` zmax 134 e `skin.lips` zmax 120. Penhasco
do queixo y1544 z61 → y1552 z106. Bloco final `HF_FACE_LIPFRONT=1`
so recua, xmax intacto (94,8): placa da boca recua 14 mm
(y1588 z136→122, fonte fica 12 mm na frente), prateleira do
queixo recua no maximo 14 mm (y1552 z106→100); ponta y1544 nao
anda, nariz y1656 nao anda, `boca.fonte` nao move. → GLB
`a5bdc547`; gate dois sentidos: rebake default `A=0,22`
byte-identico 2× e ao GLB julgado, `HF_FACE_LIPFRONT=0` reproduz
`c6c12d2f` (`c6e1ea0`). Folha: perfil neutra/aberta/funda com a
parede atras do selo e o degrau do queixo menor; frente larga
intacta, olho grande. Disco, fenda, barra, cunha, linha rosa e
cordao seguem residuais.
**FACE_PLATE (2026-12-25 local sobre `c6e1ea0`, Lucas autorizou a
ponta: placa/faixas da bochecha no perfil + massa larga redonda,
sem encolher):** bochecha concava no perfil (zmax 125,7 y1580 /
113,5 y1620 / 131,0 y1660), faixa rosa G0,83 y1600-1630 contra
testa G1,0, parede lateral x75-95 cinza-esverdeada escura
(RGB 0,55/0,58/0,55 em y1660) = placa/faixas; morph
`bochecha_contato` enchia plato +8,9z na funda; blush alpha 0
(nao era a placa). Bloco final `HF_FACE_PLATE=1`, largura X
intacta (`xmax` 94,8): domo convexo largo +13 mm preenchendo o
concavo (centro x<15 e parede x>75 fora), delta do morph de
contato escalado 0,7 no mesmo campo (alvo nao volta a plato;
contato segue runtime), blend RGB da faixa/parede pra pele
(0,98/0,93/0,88, so clareia; subir so G verdejava), cabelo
lateral na altura do olho recua 18 mm. `boca.fonte` nao move,
queixo nao avanca. Integrado sobre `8f5c87b` (FACE_LIPFRONT paralelo) → GLB
`f7fb8dca`; gate dois sentidos: rebake default `A=0,22`
byte-identico 2x e ao GLB julgado, `HF_FACE_PLATE=0` reproduz
`a5bdc547` (`8f5c87b`). Folha:
placa/faixas bem reduzidas frente/perfil/3-4, selo/disco
intactos, olho grande marrom intacto; perfil ainda feio, olho
escondido na funda, disco/fenda seguem residuais. Variantes
dome7-10/faixa estreita sutis, faixa so-G mancha verde,
hair24 sem ganho rejeitadas.

**FACE_ROUNDARC (2026-12-25 local sobre `4b10e81`):** penhasco do
queixo ainda y1550 z60 → y1552 z100; xmax 39→53 de y1556 a y1560
com coroa 94,8; a franja que cobre o olho no perfil está em z147
y1660, fora das máscaras antigas (z<72). Bloco final
`HF_FACE_ROUNDARC=1` soma largura, coroa intacta (xmax 94,8):
prateleira do queixo recua até 36 mm (y1552 z100→79, ponta y1544
z61 não anda), mandíbula baixa alarga até +22 mm (y1552 xmax
34→56, y1560 53→74, y1580 78→93), lateral gira +12 mm, franja da
frente do olho recua 22 mm e sobe 12 mm. `boca.fonte` não move.
→ GLB `2bd66619`; gate dois sentidos: rebake default `A=0,22`
byte-idêntico 2× e ao GLB julgado, `HF_FACE_ROUNDARC=0` reproduz
`f7fb8dca` (`4b10e81`). Folha: frente/perfil/boca aberta com
mandíbula mais larga e o degrau do queixo menor; olho no perfil
funda mais visível. Disco, fenda, barra, cunha, linha rosa e
cordão seguem residuais. A dose fraca (cap 28 / wide 14) foi
sutil e não entrou.
**FACE_PROFJAW (2026-12-25 local sobre `4b10e81`, Lucas: perfil
com boca aberta feio, massa larga redonda sem encolher; base ja
contem Grok `8f5c87b` FACE_LIPFRONT via rebase + FACE_PLATE):**
sondas esconder cabelo/labios provaram que olho de perfil e fio
(janela de cabelo back30/44 sem ganho) e a estrela rosa sob o
disco e skin.face.003. Bloco final `HF_FACE_PROFJAW=1`: arco do
queixo (centro recua pra curva y1540 z70 -> y1585 z118, teto
28 mm, nunca avanca) + bola de mandibula larga 8 mm embaixo/fora
(xmax 94,8 mm intacto, nao encolheu). Integrado por rebase sobre
`6dcf4d6` (FACE_ROUNDARC paralelo, mantidos os dois) -> GLB
`e81ba586`; gate dois sentidos: rebake default `A=0,22`
byte-identico 2x e ao GLB julgado, `HF_FACE_PROFJAW=0` reproduz
`2bd66619` (`6dcf4d6`).
Rejeitadas: suavizar deltas boca_haste/bochecha_contato (salto
23,7->6,5 mm mas rasgos escuros na bochecha), bola 16/26 (bloco
retangular de frente), janela de cabelo. Folha: espinho de
queixo do perfil funda some, mandibula larga/redonda de frente,
selo/disco/olho intactos; perfil ainda feio (placa/faixas, disco,
olho fio, slab de cabelo), residual honesto.
**FACE_FORM (2026-12-26 sobre `6976823`, Lucas: o rosto inteiro
está longe do desenho, máscara larga de doses empilhadas):** uma
superfície só, não outra dose local. A placa da frente vai pra uma
curva (pálpebra desce sobre o olho, bico da testa recua, lados
viram), o contorno visível entra numa oval sem descer a coroa
(xmax 94,8 mm), o nariz de 4 mm passa a 13 mm, o olho recua 5 mm
pra assentar, a franja perde o pico central e o degrau da barra.
Normal da pele acompanha a forma. `boca.fonte` não move, ponta do
queixo z 61 não avança. -> GLB `b29b5588`; gate dois sentidos:
rebake default `A=0,22` byte-idêntico 2× e ao GLB julgado,
`HF_FACE_FORM=0` reproduz `e81ba586` (`6976823`). Folha: perfil
neutro e boca aberta com mandíbula/queixo mais em arco e o bico
menor; frente muda menos (nariz e queixo). Disco, fenda, barra,
linha rosa, faixas e cordão seguem. Não está fechado.

**FACE_SIDEARC + BUTT_DOME (2026-12-26 local sobre `41837eb`,
Lucas: perfil boca aberta feio, massa larga redonda sem encolher;
bunda escura/quadrada):** parede lateral plana com quina em
penhasco (xmax 95 plano z30-75, cai a 79 em z90-105) e parede
posterior da nádega plana (zmin -177..-179 constante y950-1050).
Blocos finais geometria pura, massa soma: arco XZ da bochecha
(rotação 0,14 rad em torno de (0,z15), xmax 94,8→102,5, centro e
`boca.fonte` não movem, queixo não avança) + mecha lateral baixa
varrida pra trás 45/fora 14 (no blow o slab é corretivo runtime
de cabelo e sobrescreve — residual) + domo posterior da nádega
22 mm (pico y965, sulco |x|<25 fora, frente intacta). → GLB
`e706ab49`; gate dois sentidos: rebake default `A=0,22`
byte-idêntico 2× e ao GLB julgado, `HF_FACE_SIDEARC=0
HF_BUTT_DOME=0` reproduz `b29b5588` (`41837eb`). Folha nova com
penetração média (t1,17, 104,7 mm) + funda + retirada e bunda
opening/ride/amazon/ass: bochecha larga redonda frente/3-4/perfil
média+funda, nádega perfil mais redonda; disco, fenda, espinho,
slab runtime, olho fio e prateleira da dobra seguem residuais.
Medidas intactas, testes 7/7. Não perfeito, sem S25, 0.1 aberto.


**FACE_TALL (2026-12-26 noite local sobre `85fc68a`, Lucas:
rosto amassado/achatado/menor sem ficar redondo, desenho alvo
oval; cadeia da noite, pontas autorizadas):** medido largura
205 mm (xmax 102,5) x queixo1545->sobrancelha1662 = 117 mm,
razao 1,78 (alvo ~0,85) — rosto CURTO demais pra largura, nao
largo demais. Bloco final no fix: remap vertical coerente
ancorado na boca y1592 (boca/lips/dentes/lingua/canal/
`boca.fonte` nao movem, largura intacta, massa nao some):
acima olho/sobrancelha/franja/coroa sobem `UP36*tanh(dy/60)`,
abaixo queixo/mandibula descem `DOWN26*tanh(-dy/35)`, cabelo
acompanha, normais da pele recalculadas. Olho sobe ~25 mm e
abre, queixo desce ~23 mm. Suavizacao Taubin/Laplacian da pele
rejeitada na folha (lagrimas pretas, buraco no perfil).
-> GLB `ff381f18`; gate: rebake default `A=0,22` byte-identico
2x, `HF_FACE_TALL=0` reproduz `e706ab49` (`85fc68a`). Folha
com penetracao media t1,17 (104,7 mm) + funda/retirada +
raio-X: oval mais alto e menos achatado frente/3-4, olho
assentado aberto; mascara larga, faixas/loops da bochecha,
franja zigue-zague, disco funda, fenda retirada e placa do
perfil seguem residuais. Medidas intactas, testes 7/7. Nao
perfeito, sem S25, 0.1 aberto.


**FACE_HEM (2026-12-26 noite local sobre `de3904d`):** hem da
franja y1671-1708 em zigue-zague cobrindo a sobrancelha
(y1676-1687). Bloco final: hem frontal levantado ate arco
unico (ponta central y1688, laterais y1708), sobrancelha
visivel como no desenho alvo. -> GLB `f6950695`; gate rebake
byte-identico, `HF_FACE_HEM=0` reproduz `ff381f18`. Testes
7/7, medidas intactas. Testa palida grande, faixas da
bochecha, disco/fenda/placa seguem. Sem S25, 0.1 aberto.

**BLUSH2 (2026-12-26 noite local sobre `e936181`, desenho
alvo: blush oval forte sob o olho):** medido pink (R-G) max
0,112 na bochecha do GLB `f6950695` -- gaussiano BLUSH_OVAL
(rx17,5 ry10,5, centro pre-FACE_TALL) cai entre vertices da
malha grossa e o pico some. Bloco final pos-TALL: campo oval
analitico no COLOR_0 da skin.face.003, centro +-42/1632,
rx38 ry24, dose 0,55, rosa (0,98/0,52/0,55). -> GLB
`765df830`; gate rebake byte-identico, `HF_BLUSH2=0`
reproduz `f6950695` (`e936181`). CHEEK_SMOOTH (Laplacian
mascarado na faixa do vinco, teto 4 mm) REJEITADO na folha:
lagrimas pretas sob os olhos -- suavizacao da pele segue teto
mesmo mascarada; vincos da bochecha sao loops, rota futura
subdivisao/reconstrucao da faixa, nao suavizar. Medidas
intactas. BUTT_PROFILE (redistribuir z do repouso pra arco cosseno,
pico preservado) REJEITADO na folha opening: perfil virou
bico angular -- campo runtime da pose amplifica a parede
recolhida; bunda segue residual (prateleira/quadrado), rota
futura no campo da pose/morph, nao so no repouso.
Sem S25, 0.1 aberto.


**ANEL_PERFIL (2026-12-26 noite local sobre `55679fd`, Lucas:
perfil boca aberta bem feio):** sonda pos-drive esconder
`boca_anel` some a placa rosa pendurada do perfil funda/
retirada (arco inferior/lateral do morph `boca_haste` a
30+ mm da bochecha), mas a frente perde o selo (disco nu).
Bloco final: alvo do morph recolhido so no arco inferior
(pull 34 mm, lift 12 mm, peso (abaixo/38,5)^1,5) e lateral
inferior (side 13 mm em z, peso x^2); arco superior, repouso
e contato runtime intactos. Variantes: so inferior 12/4,
20/7, 34/12 = sutil (placa lateral fica); side 26 = placa
some mas selo frontal some junto (disco nu, rejeitada);
34/12/13 vence. -> GLB `dfaebb5f`; gate rebake byte-identico,
`HF_ANEL_PERFIL=0` reproduz `765df830` (`55679fd`). Diff
folha: funda perfil 1,32%, retirada perfil 0,87%, neutra e
opening 0,00%. Medidas intactas, testes 7/7. Residual: disco
funda frontal (selo menor), faixa horizontal da pele no
perfil, vincos, mascara larga. Sem S25, 0.1 aberto.


**BUTT_OPEN_ARC (2026-12-26 noite local sobre `ef74818`,
Lucas: bunda escura/feia/quadrada, prateleira opening):**
medido repouso zmin x40-140: 840:-144 880:-175 920:-192
960:-199 1000:-191 1040:-189 1080:-172 (plato+paredes);
morph opening amplifica pico p/ -209. Mecanismo no campo da
pose (repouso virou bico em BUTT_PROFILE): alvo do morph
`opening` redistribui z, pico y970 recua 38 mm, ombros
875/1075 avancam 26 mm, sulco |x|<35 fora, frente/repouso
intactos. Variantes 14/10 e 24/17 sutis; 38/26 vence
(perfil arco continuo, bandas tras mais cheias; diff opening
perfil 1,11%, tras 0,60%). -> GLB `1b2a0152`; gate rebake
byte-identico, `HF_BUTT_OPEN_ARC=0` reproduz `dfaebb5f`
(`ef74818`). Medidas intactas, testes 7/7. Residual:
prateleira superior, maos garra/palidas, dobra. Sem S25.

**CHEEK_RECON (2026-12-26 noite local sobre `aefd98a`, Lucas:
rosto amassado/degraus/nao redondo, alvo oval continuo):**
reconstrucao da faixa da bochecha, nao dose nem suavizacao
(Laplacian segue teto). Medido: ondas residuais vs superficie
analitica oscilam -2,7/+1,8/-1,4/+2,1 mm por banda y, arestas
p90 17,5 mm aspecto p90 9,7, normais da faixa nz medio
0,08-0,5 (streaks especulares = bigodes dos cantos da boca),
queixo ymin reto 1522 em |x|<40. Bloco final: ajuste analitico
simetrico z(x,y) robusto (911 verts, residuo std 2,83 mm),
projecao so em z (alpha 0,85, teto 6 mm, boca/nariz/olho
fora), normais analiticas da superficie (exclusao da boca
menor que a da posicao), fundo do queixo em arco (+14 mm com
|x|^2, centro intacto, nunca avanca), subdivisao das arestas
>11 mm da faixa 2x (11.117->15.433 verts, novos projetados na
superficie, atributos/morphs interpolados, influencias
JOINTS/WEIGHTS fundidas top-4 -- sem fundir vira espinho no
skinning). -> GLB `e7e324aa`; gate rebake byte-identico,
`HF_CHEEK_RECON=0` reproduz `1b2a0152` (`aefd98a`). Folha:
bigodes/vincos bem menores, bochecha lisa, queixo em arco;
diff neutra 1,92%, funda frente 5,33%, opening 0,00%.
Medidas intactas, testes 7/7. Residual: mascara larga, boca
repouso slab, disco funda, testa palida. Sem S25.

**FACE_NARROW (2026-12-26 noite local sobre `4fe25d0`, Lucas:
mascara larga, menor sem arredondar):** contorno lateral da
fonte recolhido -X (silhueta = malha; rodadas anteriores
somaram massa +X). Medido `skin.face.003` x +-102 mm. Bloco
final: campo -28 mm max no terco medio-baixo (ss |x| 30-92,
banda y1496-1810 com testa 0,45x), boca.fonte/olho/nariz
travados, blush conforma, slab lateral do cabelo 0,5x; bojo
+Z rejeitado (sutil, +0,1% diff). -> GLB `cb7a5f51`; gate
rebake A=0,22 byte-identico, `HF_FACE_NARROW=0` reproduz
`e7e324aa` (`4fe25d0`). Folha: rosto menor/oval, olho
relativamente maior, sem esqueletico; diff neutra 7,26%,
funda frente 10,86%, opening 0,00%. Medidas intactas
(funda 151,0/media 104,7/retirada 45,9/lateral 0,05),
testes 7/7. Residual: disco/selo funda, boca repouso slab,
testa palida, queixo fundo largo. Sem S25.

**JAW_OVAL (2026-12-26 noite local sobre `7772346`, Lucas:
rosto nao redondo, alvo oval):** sonda pos-drive separou o
disco da funda: e a propria peca (sem `penis_001` some; sem
`boca_anel` some so o crescente rosa superior; lingua/mouth/
SuckMark nao mudam) -- selo inferior ja recolhido pelo
ANEL_PERFIL, teto conhecido, sem placa nova. Medido
`skin.face.003` meia-largura: queixo1525:46 mandibula1550:55
boca1575:67 bochecha1625:74. Bloco final: campo -X ate
16 mm so no terco baixo frontal (pico y1540-1590, gate
z45-85, zero bochecha/olho), cantos do fundo do queixo sobem
ate 10 mm (arco, centro intacto, nunca avanca),
boca.fonte/olho/nariz travados, blush conforma, slab cabelo
0,5x. Sem gate z a mandibula estreitada expunha a peca na
media perfil (lasca marrom, varA/B/C 10-22 mm rejeitadas;
varF/G dose maior com gate z: lasca volta). -> GLB
`3011411a`; gate rebake A=0,22 byte-identico,
`HF_JAW_OVAL=0` reproduz `cb7a5f51` (`7772346`). Folha:
mandibula/queixo afunilam oval sem esqueletico; diff neutra
1,30%, media frente 2,74%, funda frente 3,02%, opening
0,00%. Medidas intactas, testes 7/7. Residual: disco/selo
funda (peca), boca repouso slab, blush grande, testa palida,
triangulo marrom pequeno media perfil. Sem S25.

**FACE_ZONE (2026-12-26 noite local sobre `4bb0f80`, Lucas:
mascara rosa, boca repouso sem labio):** sonda: pele
`skin.face.003` e placa continua sobre a boca (z121-130, sem
buraco), anel `boca.fonte` rosa coplanar atras; prims
`rosto.blush` 62x64 mm + rosa assado na pele = mascara.
Recesso da pele 18/30 mm = cratera (teto). Bloco final: blush
recolhido 0,65 (oval sob o olho), rosa assado atenuado 0,60,
leito labial no COLOR_0 da pele (elipse 27x8,5 + linha da
fenda), `boca.fonte` intocado. -> GLB `e8d46d9c` (`5cc5f9e`);
gate rebake A=0,22 byte-identico, `HF_FACE_ZONE=0` reproduz
`3011411a`. Medidas intactas, testes 7/7. Sem S25.

**CHIN_ARC (2026-12-26 noite local sobre `5cc5f9e`, Lucas:
rosto amassado/nao redondo, alvo oval queixo pequeno):**
medido boca y1588 -> queixo ymin1517 = 71 mm contra boca ->
olho 72 mm (alvo ~0,55x); FACE_TALL desceu o queixo 26 mm e
o terco baixo virou trapezio palido longo. Bloco final:
compressao vertical do terco baixo ancorada na boca (+20 mm
no fundo do queixo, zero em y>=1588, `boca.fonte` nao move,
queixo nunca avanca em z), taper lateral da mandibula 0,16,
cabelo lateral conforma 0,4x, normais recalculadas na faixa.
Variantes: 12 mm sutil, 28 mm pinca (queixo some). -> GLB
`2b156607`; gate rebake A=0,22 byte-identico,
`HF_CHIN_ARC=0` reproduz `e8d46d9c` (`5cc5f9e`). Folha:
queixo encurta, pescoco aparece, proporcao arredonda
frente/3-4/blow; diff neutra frente 4,31%, funda frente
4,75%, opening 0,00%. Medidas intactas, testes 7/7.
Residual: placa do perfil, disco/selo funda (peca), queixo
palido, slab cabelo. Sem S25.

**FINGER_FILL (2026-12-26 noite local sobre `a700faa`, Lucas:
maos opening garra/palidas):** dose de pose e teto provado;
dedo fino e geometria na fonte. Bloco final: engrossa radial
ao eixo de cada osso `DEF-f_*`/`DEF-thumb` (ancora no
centroide ponderado dos verts do osso, DEF deslocado da malha
no bind), k 0,75, cap radial 12-25 mm/disp 7 mm, normais
recalculadas. Variantes: k0,4 sutil, k0,75 entrou. Tetos da
rodada: envelope runtime setorial/radial da bochecha no disco
da funda (5 variantes diff <=0,55%, disco intacto — massa do
flare pende abaixo do eixo, centroide up -23..-35 mm) e arco
da testa na fonte (parede z112 y1740-1808; cabelo cobre,
diff <=0,61%). -> GLB `e5f69428`; gate rebake A=0,22
byte-identico, `HF_FINGER_FILL=0` reproduz `2b156607`
(`a700faa`). Folha: dedos mais grossos, menos palito na
opening (diff tras 0,58%, perfil 0,20%, resto ~0). Medidas
intactas, testes 7/7. Residual: disco/selo funda, placa
lateral da bochecha no perfil, espinhos cintura, prateleira
bunda, maos ainda espalhadas. Sem S25.

**WAIST_SMOOTH (2026-12-26 noite local sobre `84ff071`, Lucas:
espinhos cintura opening):** sonda skinning CPU na pose opening
mediu arestas 5-7,8x na faixa y1,12-1,16 (mistura
pelvis/spine/thigh descontínua entre vizinhos = triângulo-
espinho sobre a banda). Bloco final: suaviza pesos no grafo da
malha na faixa cintura/quadril (y0,88-1,24, |x|<=0,21,
dominante pelvis/spine/ass/thigh), alpha 0,7 x12 iter, top4
renormalizado; forma/silhueta intactas, contato runtime.
Variantes 0,85x20 (faixa estreita/larga) tiram o espinho mas
facetam o topo da banda. -> GLB `f2adf29e`; gate rebake A=0,22
byte-identico, `HF_WAIST_SMOOTH=0` reproduz `e5f69428`
(`84ff071`). Folha: espinhos da cintura somem na opening (diff
tras 0,81%, perfil 0,30%, resto ~0), sulco/vagina intactos.
Medidas intactas, testes 7/7. Residual: disco/selo funda,
placa perfil, coxa amassada, prateleira bunda, maos
espalhadas. Sem S25.

**THIGH_NSMOOTH (2026-12-26 noite local sobre `bd186ba`, Lucas:
coxa amassada opening):** sondas zerar morph opening
(tudo/coxa/normal), desligar buttock_sulco, esconder clothes.*,
suavizar delta do morph, Taubin de posicao e pesos de skinning
da coxa = placas persistem (tetos). Causa: normais gravadas
facetadas na triangulacao grossa da coxa posterior (aresta med
9,3 mm, p90 24 mm) leem placa/grade no especular. Etapa final
do bake_rosto_glb.py (no fix as etapas seguintes sobrescrevem
normais, sonda diff 0,03%): suaviza normais base + normal do
morph opening no grafo, faixa posterior y0,52-1,03, alpha 0,6
x60 iter, fade nas bordas; forma/silhueta/contato intactos.
-> GLB `435d85ff`; gate rebake A=0,22 byte-identico,
`THIGH_NSMOOTH=0` reproduz `f2adf29e` (`bd186ba`). Folha:
grade some e a coxa arredonda (opening tras diff 2,23%, perfil
1,25%, resto <=0,08%); prateleira sob a banda fica
(geometria). Medidas intactas, testes 7/7. Residual:
prateleira bunda perfil, maos espalhadas, disco/selo funda,
placa perfil rosto. Sem S25.


**BROW_SHELF (2026-12-26 noite local sobre `924e3fc`, Lucas:
rosto amassado/degraus/nao redondo, olho caido, placa perfil):**
medido `skin.face.003` crista da sobrancelha zmax 148 mm em
y1660-1680 contra testa parede z112 (y1740-1808) = prateleira
de 36 mm cobrindo o topo do olho (olho y1644-1672 atras da
crista) -- o olho caido era pele cobrindo. Bloco final no fix:
crista recolhe gaussiana y1678 (22 mm, so frontal z>70,
|x|<78), testa avanca gaussiana y1750 (10 mm), prim da
sobrancelha recua 13 mm; `boca.fonte`/lips/olho/queixo nao
movem. Variantes 14/6/8 sutil, 22/10/13 vence (olho abre
grande assentado frente/perfil/3-4/media/funda, diff neutra
frente 0,75% perfil 1,50%, opening 0,00%), 30/14/18 olho
salta. Tetos da rodada: mancha coxa interna nao e COLOR_0
(piso 0,985 diff 0,00% -- e sombreamento/concavidade), arco do
morph opening mais forte vira bico no perfil (rejeitado).
-> GLB `c13d600e`; gate rebake A=0,22 byte-identico,
`HF_BROW_SHELF=0` reproduz `435d85ff` (`924e3fc`). Medidas
intactas (funda 151,0 media 104,7 retirada 45,9 lateral 0,05
shaft_r 28,9), testes 7/7. Residual: disco/selo funda, placa
bochecha perfil blow, slab cabelo, boca repouso, prateleira
opening, mancha coxa, maos espalhadas. Sem S25, 0.1 aberto.


**NOSE_PLATE (2026-12-26 noite local sobre `0b2096e`, Lucas:
rosto feio/degraus, desenho alvo distante):** medido nariz =
remendo planar -- prim `rosto.face_nose` fita plana 16x20 mm
assimetrica (x -8..+13, z~128) + `rosto.face_nose_tip` z132-135
sobre pele fonte afundada (z118-122 centro) = retangulo branco
colado frente/3-4/perfil. Bloco final no fix: placas afundam
25 mm pra dentro da pele e a crista nasce na pele fonte
`skin.face.003` (gaussiana 12 mm y1634 sigx5,5 sigy15 + ponta
5 mm y1620, so frontal z>90); `boca.fonte`/lips/olho/queixo nao
movem. Variantes: so afundar = vale liso, crista 8+3 sutil,
12+5 vence (adesivo some, ponta le perfil/3-4, diff neutra
0,28-0,31%, blow 0,34-0,62%, opening 0,00%). -> GLB `56ec8603`;
gate rebake A=0,22 byte-identico, `HF_NOSE_PLATE=0` reproduz
`c13d600e` (`0b2096e`). Medidas intactas (funda 151,0 media
104,7 retirada 45,9 lateral 0,05 shaft_r 28,9), testes 7/7.
Residual: disco/selo funda, placa bochecha perfil blow, boca
repouso slab, queixo/testa palidos, slab cabelo, prateleira
opening, mancha coxa, maos espalhadas. Sem S25, 0.1 aberto.


**EYE_SEAT (2026-12-26 noite local sobre `7abc77c`, Lucas:
rosto amassado/degraus/feio, queixo/testa palidos):** medido
prims do olho placa plana z132-135 sobre pele z115-131 (borda
flutua 15-20 mm) = olho saltado com anel branco; sobrancelha
prim y1686-1697 alta longe do olho; COLOR_0 testa y1720
0,964/0,942 contra bochecha 0,919/0,829 e `skin.face.004`
(queixo) 0,991 = parede palida/degrau. Bloco final no fix:
socket afunda 25 mm, eye/lash recuam 5 mm e assentam,
sobrancelha desce 14 mm, COLOR_0 testa frontal y1670-1740 e
queixo puxam pro tom da bochecha; `boca.fonte`/lips/geometria
do queixo nao movem. Variantes: so socket diff 0,01% (teto),
eye-10 olho menor/triste rejeitado, conjunto vence (diff
neutra frente 0,91% perfil 1,84%, media frente 2,06%,
opening 0,00%). -> GLB `98d964c0`; gate rebake A=0,22,
`HF_EYE_SEAT=0` reproduz `56ec8603` (`7abc77c`)
byte-identico. Medidas intactas (funda 151,0 media 104,7
retirada 45,9 lateral 0,05 shaft_r 28,9), testes 7/7.
Residual: disco/selo funda, placa bochecha perfil blow, boca
repouso slab, slab cabelo, prateleira opening, mancha coxa,
maos espalhadas. Sem S25, 0.1 aberto.


**HAIR_SLAB (2026-12-26 noite local sobre `c6a1078`, Lucas:
rosto horrivel/amassado, desenho alvo distante, slab de
cabelo):** medido placa retangular escura no topo da cabeca
= escalpo `skin.face.003` y>1755 z121 a frente do cabelo
z109-114 (cor 0,168/0,138/0,201); faixa reta da franja =
prim1 HAIRF (406v, x+-75 y1688-1808) cobrindo a franja em
ponta da massa prim0 (borda y1689 centro, 1700-1715
laterais). Sonda esconder-um-a-um: sem prim1 a ponta
aparece como o alvo, perfil identico. Bloco final no fix:
prim1 afunda 250 mm, escalpo recua 35 mm atras do cabelo
(campo y1742-1785), ponta central da franja prim0 desce
22 mm encurtando a testa sem cobrir olho; `boca.fonte`/
lips/olho/queixo nao movem. Variantes: so escalpo com
prim1 = faixa reta fica; ponta sem descer = testa longa;
conjunto vence (diff neutra frente 1,46% 3/4 1,30%, media
frente 1,88%, funda frente 1,79%, opening 0,00%). ->
GLB `3fe300d8`; gate rebake A=0,22, `HF_HAIR_SLAB=0`
reproduz `98d964c0` (`c6a1078`) byte-identico. Medidas
intactas (funda 151,0 media 104,7 retirada 45,9 lateral
0,05 dobra 90/2,49 shaft_r 28,9), testes 7/7. Residual:
disco/selo funda, placa bochecha perfil blow, boca repouso
slab, mechas laterais jagged, prateleira opening, mancha
coxa, maos espalhadas. Sem S25, 0.1 aberto.


**HAIR_WINGS (2026-12-26 noite local sobre `631790d`, Lucas:
rosto horrivel, desenho alvo distante; fila mechas laterais
jagged):** medido massa prim0 HAIRF asas x+-268 mm em
y1400-1600 (referencia cabelo ate o ombro, largura ~cabeca)
+ fios frontais finos z55-77 y1450-1520 descendo sobre o
peito (espinhos). Sonda: esconder prim2/3 nao tira espinho
(e prim0); recolher so / encurtar so = parcial. Bloco final
prim0: teto |x| 268->135 mm rampa y1650-1450 (excedente
comprime 0,15), pontas y<1480 sobem 70 mm, fios frontais
z>20 y<1520 sobem 90 mm e recuam z 40 mm, fios z>30 y<1560
sobem mais 110 mm. Rosto/olho/`boca.fonte`/queixo nao movem.
Variantes: vA recolher, vB +encurtar, vC so encurtar, vD sem
prim2/3 (espinho fica), vE fios, vF conjunto vence (diff
neutra frente 5,37% 3/4 2,52%, media frente 4,65%/perfil
5,92%, funda frente 4,59%, opening 0,00%). -> GLB
`03933f67`; gate rebake A=0,22, `HF_HAIR_WINGS=0` reproduz
`3fe300d8` (`631790d`) byte-identico. Medidas intactas
(funda 151,0 media 104,7 retirada 45,9 lateral 0,05 dobra
90/2,49 shaft_r 28,9), testes 7/7. Residual: disco/selo
funda, placa bochecha perfil blow, boca repouso slab,
orelha palida 3/4, rosto longo, prateleira opening, mancha
coxa, maos espalhadas. Sem S25, 0.1 aberto.



**EYE_ALMOND (2026-12-26 noite local sobre `a78d65b`, Lucas:
rosto horrivel/amassado, desenho alvo distante):** medido olho
prim 47x28 mm por lado (razao 1,68, redondo totalmente aberto)
+ sobrancelha arco grosso y1672-1683 contra alvo amendoado
largo semicerrado (razao ~3, iris visivel, sobrancelha fina
baixa). Bloco final: socket/eye/lash comprimem y 0,70 em
torno de 1658 e alargam x 1,05 em torno de +-37 (olho
49x20, razao 2,5, iris marrom visivel grande), sobrancelha
achata/afina (desvio y 0,65, desce 1 mm); `boca.fonte`/lips/
queixo nao movem, morph palpebra segue runtime. Variantes:
0,58 fenda sonolenta rejeitada, 0,78 ganho menor, 0,70 vence
(diff neutra frente 1,07% media frente 1,93% funda frente
1,87% opening 0,00%). -> GLB `40815369`; gate rebake A=0,22
byte-identico, `HF_EYE_ALMOND=0` reproduz `03933f67`
(`a78d65b`) byte-identico. Medidas intactas (funda 151,0
media 104,7 retirada 45,9 lateral 0,05 dobra 90/2,49
shaft_r 28,9), testes 7/7. Residual: disco/selo funda, placa
bochecha perfil blow, boca repouso slab, orelha palida 3/4,
rosto longo/estreito, prateleira opening, mancha coxa, maos
espalhadas. Sem S25, 0.1 aberto.


**FACE_SHORT (2026-12-26 noite local sobre `2a42aa0`, Lucas:
rosto horrivel/amassado, desenho alvo curto/redondo distante;
fila proporcao longo/estreito do conjunto):** medido olho
y1658, boca y1586 (72 mm), queixo y1523 (63 mm sob a boca) --
terco inferior longo. Remap vertical coerente ancorado na boca
y1592 (`boca.fonte`/lips/dentes/lingua/canal nao movem,
contato runtime intacto, largura intacta): acima
olho/sobrancelha/nariz/blush/franja/coroa descem
16*tanh(dy/60), abaixo queixo/mandibula sobem 13*tanh(-dy/35);
cabelo acompanha, normais da pele recalculadas. Variantes:
12/10 ganho menor, 20/16 achata/alarga, 28/22 engracado
rejeitado; 16/13 vence (diff neutra frente 11,46% perfil
7,78% 3/4 10,98% media frente 16,24% funda frente 16,47%
opening 0,00%). -> GLB `4c3b9f70`; gate rebake A=0,22
byte-identico, `HF_FACE_SHORT=0` reproduz `40815369`
(`2a42aa0`) byte-identico. Medidas intactas (funda 151,0
media 104,7 retirada 45,9 lateral 0,05 dobra 90/2,49
shaft_r 28,9), testes 7/7. Residual: disco/selo funda, placa
bochecha perfil blow, boca repouso slab, orelha palida 3/4,
rosto ainda nao redondo, prateleira opening, mancha coxa,
maos espalhadas. Sem S25, 0.1 aberto.



**CHEEK_ARC (2026-12-26 noite local sobre `46cdd5d`, Lucas:
rosto nao redondo, desenho alvo bochecha larga baixa arco
convexo; fila rosto redondo conjunto pos-FACE_SHORT):** medido
meia-largura bochecha y1620:74,5 boca y1580:60 mandibula
y1560:51,7 queixo y1548:33 -- contorno reto convergente
(trapezoide). Remap multiplicativo em x pico y1595 sigma40
amp0,20, zero olho/testa/fundo do queixo; `boca.fonte`/lips/
mouth/dentes/lingua/canal nao movem nem recolore, contato
runtime intacto, blush conforma, `skin.face.004` 0,6x, slab
lateral cabelo 0,5x, normais recalculadas. Variantes base
limpa: 0,14/1578/36 menor, 0,20/1578/36 bojo baixo,
0,20/1595/40 vence (diff neutra frente 1,32% 3/4 1,66% media
frente 2,83% funda frente 3,51% perfil 2,11% opening 0,00%).
-> GLB `c0b6642e`; gate rebake A=0,22 byte-identico,
`HF_CHEEK_ARC=0` reproduz `4c3b9f70` (`46cdd5d`) byte-identico.
Medidas intactas (funda 151,0 media 104,7 retirada 45,9
lateral 0,05 dobra 90/2,49 shaft_r 28,9), testes 7/7.
Residual: disco/selo funda, placa bochecha perfil blow, boca
repouso slab, orelha palida 3/4, rosto ainda nao redondo,
prateleira opening, mancha coxa, maos espalhadas. Sem S25,
0.1 aberto.


**PROFILE_ARC (2026-12-26 noite local sobre `95b774e`, Lucas:
perfil boca aberta bem feio, placa/focinho; fila placa lateral
bochecha perfil blow + perfil placa/focinho):** medido parede
frontal quase vertical z120-136 testa->boca, ponta do nariz
z110 afundada atras da parede, lips z134. Superficie coerente
do perfil na fonte: ponta avanca 9 mm na pele (y1622), focinho
lateral recolhe 14 mm (y1592, |x|14-78), bochecha lateral
recolhe 8 mm (y1635), testa inclina -7 mm; centro da boca
intocado, `boca.fonte`/lips nao movem nem recolore, queixo nao
avanca, contato runtime intacto, blush conforma 0,9x, normais
recalculadas. Variantes base limpa: pA 8/8/4/4 menor, pB
12/14/8/7 nariz pontudo, pD 9/14/8/7 vence (diff neutra perfil
1,17% frente 0,32% 3/4 0,68% media perfil 2,93% funda perfil
3,03% opening 0,00%).
-> GLB `354ef56e`; gate rebake A=0,22 byte-identico,
`HF_PROFILE_ARC=0` reproduz `c0b6642e` (`95b774e`)
byte-identico. Medidas intactas (funda 151,0 media 104,7
retirada 45,9 lateral 0,05 dobra 90/2,49 shaft_r 28,87),
testes 7/7. Residual: disco/selo funda, placa facetada
bochecha perfil blow, boca repouso slab, orelha palida 3/4,
rosto ainda nao redondo, prateleira opening, mancha coxa,
maos espalhadas. Sem S25, 0.1 aberto.


**JAW_MASS (2026-12-26 noite local sobre `3c2538b`, Lucas:
rosto amassado/nao redondo, desenho alvo distante).** Medido
`skin.face.003`: xmax y1620=82 (bochecha) vs y1580=70
(mandibula) vs y1560=49 -- terco baixo estreito = rosto
longo. Massa lateral soma (nunca taper): dx gaussiano
y1598 sig34 amp14, rampa |x|25-55 cai 78-95, so frontal
z>-20, centro da boca |x|<25 intocado (`boca.fonte`/lips/
queixo nao movem), blush conforma 0,85, normais recalculadas.
Variantes base limpa: 8 menor, 20 hamster, 14 vence (diff
neutra frente 1,40% 3/4 1,99% perfil 0,22% media frente
3,44% funda frente 3,70% opening 0,00%). Teto da rodada:
laplaciano dobra bunda vA-vE piora linha sob a banda atras.
-> GLB `71972ade`; gate rebake A=0,22 byte-identico,
`HF_JAW_MASS=0` reproduz `354ef56e` (`3c2538b`)
byte-identico (cmp limpo). Medidas intactas (funda 151,0
media 104,7 retirada 45,9 lateral 0,05 dobra 90/2,49
shaft_r 28,87), testes 7/7. Residual: disco/selo funda,
placa facetada bochecha perfil blow, boca repouso slab,
orelha palida 3/4, rosto ainda nao redondo, prateleira/
linha opening, mancha coxa, maos espalhadas. Sem S25,
0.1 aberto.

**FACE_OVAL3 (2026-12-26 noite local sobre `c657d19`, Lucas:
rosto nao redondo/amassado).** Medido `skin.face.003`: xmax
y1600-1620=93 (bochecha) vs y1680=64 (tempora) vs y1560=56
(mandibula baixa) -- trapezio. Massa lateral soma nos dois
extremos (nunca taper, centro boca/queixo/olho intocados,
`boca.fonte` nao move): tempora dx gaussiano y1695 sig42
rampa |x|30-55 cai 85-108; mandibula baixa y1568 sig30
rampa |x|20-45 cai 68-92; amp14, blush conforma 0,85,
sobrancelha 0,6, normais recalculadas. Variantes base
limpa: so tempora 16 / so mandibula 12 ganham menos; os
dois a 14 vence (diff neutra frente 2,22% 3/4 2,47% perfil
0,49% media frente 5,70% funda frente 6,21% perfil 2,46%
opening 0,00%). Tetos da rodada: normais de morph (cabeca
sutil, corpo piora placa da coxa no opening) e regularizar
campo dos morphs da bochecha (placa segue, vinco preto
novo) -- placa do perfil e geometria amassada do morph,
nao normal. -> GLB `f4939993`; gate rebake A=0,22
byte-identico, `HF_FACE_OVAL3=0` reproduz `71972ade`
(`c657d19`) byte-identico. Medidas intactas (funda 151,0
media 104,7 retirada 45,9 lateral 0,05 dobra 90/2,49
shaft_r 28,87), testes 7/7. Residual: disco/selo funda,
placa facetada bochecha perfil blow, boca repouso slab,
orelha palida 3/4, rosto ainda nao redondo, prateleira/
linha opening, mancha coxa, maos espalhadas. Sem S25,
0.1 aberto.



**FACE_COHERENT (2026-12-26 noite local sobre `b7369c7`, Lucas:
rosto amassado/placa perfil blow).** Causa medida:
`skin.face.003` nao e uma superficie -- 77 componentes, cascas
sobrepostas (principal 11152, placa frontal 1149 x+-64
y1588-1698 z88-145 sobre buraco da principal, bochechas
laterais 459/451, banda boca 319, banda baixa 216); cada casca
deforma com pesos/morph proprios e a costura le placa amassada.
Sondas: `COL_FACE=0` e fwd/bulge/papada=0 quase identicas (placa
nao e campo runtime), blush oculto diff 0,01%, normais
autoradas = geometricas, pesos por adjacencia 60it regressao
(fenda branca), focinho -18 mm sutil. Mecanismo: superficie
coerente espacial atravessando cascas -- harmonizar pesos de
skinning + deltas de morph (gaussiana espacial r14 sig7, banda
y1552-1666 frontal, boca protegida) e posicao (r22 sig11,
boca/nariz protegidos, move max 10,9 mm), normais recalculadas;
`boca.fonte` nao move, contato segue runtime. Variantes base
limpa: so harmonizar (vJ) ganha menos, +posicao sig8 (vK)
ganha, sig11 (vL) vence (diff neutra frente 1,12% 3/4 1,36%
media frente 3,48% perfil 2,61% funda frente 4,35% perfil
3,24% retirada perfil 2,85% opening 0,00%). -> GLB `143ad51c`;
gate rebake A=0,22 byte-identico, `HF_FACE_COHERENT=0` reproduz
`f4939993` (`b7369c7`) byte-identico. Medidas intactas (funda
151,0 media 104,7 retirada 45,9 lateral 0,05 dobra 90/2,49
shaft_r 28,87), testes 7/7. Residual: disco/selo funda, placa
perfil blow menor mas presente, boca repouso slab, orelha
palida 3/4, rosto ainda nao redondo, prateleira/linha opening,
mancha coxa, maos espalhadas. Sem S25, 0.1 aberto.


FACE_COHERENT2 (2026-12-26 noite local sobre `423b228`): estende a
coerencia espacial as cascas laterais (|x|>50 z<72 y1500-1676, 2880
verts) e banda baixa/queixo (y1478-1572, 78 verts); pesos+morph
r14 sig7, posicao r28 sig14, boca/nariz protegidos, move max
13,1 mm media banda 4,8 mm. vB r22 sig11 sutil, vD vence (diff
media perfil 2,12% funda perfil 1,99% retirada perfil 1,94%
neutra 3/4 0,57% opening 0,00%). -> GLB `1ce85412`; gate rebake
A=0,22 byte-identico, `HF_FACE_COHERENT2=0` reproduz `143ad51c`
(`423b228`) byte-identico. Medidas intactas (funda 151,0 media
104,7 retirada 45,9 lateral 0,05 dobra 90/2,49 shaft_r 28,87),
testes 7/7. Residual: placa perfil blow menor mas presente,
disco/selo funda, boca repouso slab, focinho, orelha palida,
rosto ainda nao redondo, opening prateleira/linha/coxa/maos.
Sem S25, 0.1 aberto.

FACE_SLIM + recorte da peca (2026-12-26, julgamentos de Lucas
sobre `712d981`: "quase la redondinha muito bochechuda",
"testa larga tambem", "peca totalmente dentro garganta
invisivel visao comum so raio-x"): campo oval unico
testa/temporas+bochecha na fonte (banda y1528-1760, lateral
|x|>34, pico 14 mm, xmax 88,0->74,0, trim frontal bochecha
0,35x; vS3 20 mm perde o redondo, rejeitada) -> GLB
`21fb0a9e`; gate A=0,22 rebake default = GLB da arvore,
`HF_FACE_SLIM=0` reproduz `1ce85412` (`712d981`)
byte-identico (cmp limpo). Runtime (pose_stage_core, so
blow): material shader da peca recorta no plano da boca
(entry/axis do contato) — dentro da garganta nao pinta na
visao comum (sem disco/flare/lasca), raio-X mostra o cordao
curvando; margem -8/-20 mm abre casca oca, margem 0 vence;
`PIECE_CLIP=0` volta, `PIECE_CLIP_MM` ajusta margem. Peca nao
encolhe, contato segue runtime. Medidas intactas (funda
151,0 media 104,7 retirada 45,9 lateral 0,05 dobra 90/2,49
shaft_r 28,87), testes 7/7. Residual: placa perfil blow,
boca repouso slab, focinho, orelha palida, secao externa
ainda le disco na frente funda (parte externa real + selo),
opening prateleira/linha/coxa/maos. Sem S25, 0.1 aberto.


CHIN_PRESENCE + MOUTH_NARROW + FACE_SLIM2 (2026-12-26,
julgamento de Lucas sobre `96ed9a1`: "sem queixo melhorar
boca bochechuda testa larga redondinha"): fonte media queixo
so 37 mm abaixo da boca e 18 mm recuado dos labios. Campo
terco baixo desce 18 mm centro/frente (ymin 1553,7->1541,1),
ponta +7 mm z teto 120,8 < labios 134 (queixo nao avanca na
peca), arco mandibula +5 mm, skin.face.003+.004 juntas.
Slab repouso era forma base da boca.fonte (sonda esconder,
neutra boca_abre=0): estreita x0,78 centro/z intactos
(x0,65 shaft_r 32,07 rejeitada; x0,78 shaft_r 28,47). Slim
calibracao +3 mm (xmax 74,0->71,1; total ~17, teto 20).
Zona boca coerente vB sutil isolada, nao entrou. -> GLB
`404dce21`; gate A=0,22 rebake default = GLB da arvore,
tres flags 0 reproduzem `21fb0a9e` (`96ed9a1`) byte-identico.
Medidas funda 151,0 media 104,8 retirada 45,9 lateral 0,05
dobra 90/2,50 shaft_r 28,47, opening diff 0,00%, testes 7/7.
Residual: faixa palida/rugas zona boca-queixo (skin.face.003),
placa perfil blow, focinho, secao externa funda frontal com
selo deslocado (origin enviesado -13,7 mm lateral na funda),
orelha palida, opening prateleira/linha/coxa/maos. Sem S25,
0.1 aberto.

CALIBRA_CONJUNTO (2026-12-26, julgamento de Lucas sobre
`43dcdd0`: "quase la redondinha muito bochechuda/testa larga
reduzir sem perder redondo; sem queixo melhorar boca"):
FACE_SLIM3 diferenciado testa 5 mm banda alta + bochecha
4 mm banda media (xmax 71,1->68,8), CHIN2 desce +8 mm
(ymin 1541,1->1533,1) ponta +3 mm z sob teto 123,8 <
labios 134, MOUTH_NARROW2 x0,90 sobre x0,78 (total ~0,70,
centro/z intactos). Dose forte testa7/bochecha6/queixo11/
boca x0,88 alonga e perde o redondinho -- teto. Runtime:
rim/sleeve/selo ancoram em seal_c (centro da secao da haste
no plano labial, fatia no eixo; SEAL_CENTER=0 volta ao
origin); trocar o origin global quebrou canal/pin (perfil
funda lamina) e fatia centerline CL_BIN_MM=8 nao ganhou
(dentes mais expostos) -- tetos. Sonda esconder provou anel
rosa funda frontal e malha pinada, nao standin runtime.
-> GLB `a13310bf`; gate A=0,22 tres flags 0 reproduzem
`404dce21` (`43dcdd0`) byte-identico. Medidas funda 151,0
media 104,7 retirada 45,9 lateral 0,02 dobra 90/2,48
shaft_r 28,53, peca dentro invisivel comum/raio-X legivel,
opening diff 0,00%, testes 7/7. Residual: faixa palida/
rugas boca-queixo, placa perfil blow, focinho, anel funda
frontal deslocado (pin/centerline), orelha palida, opening
prateleira/linha/coxa/maos. Sem S25, 0.1 aberto.

FAIXA_ZONA (2026-12-26, residual faixa palida/rugas boca-queixo
sobre `9346fb5`): sonda esconder provou dono = skin.face.003
(fica sem boca/lips/canal). Medido: fileiras densas da boca
y1585-1595 ate |x|45 com rosa + crista z, normais nz~0,2 contra
pele nz~0,9, vao y1570-1585 centro sem vertices (borda da placa
do queixo = faixa sorridente + mancha amarela). Superficie
coerente na fonte: crista lateral recua 9 mm (gaussiano y1588,
|xi>16), queixo recua 9 mm (comprimento/arco ficam, labios
intactos), borda sublabial sobe 12 mm ate o labio, cor da zona
vira campo de pele suave (labio centro preservado), normais da
zona viram campo elipsoide frontal, material do rosto fosco
roughness 1,0. Doses HF_FAIXA_ZONA_MM/_QUEIXO_MM/_LIFT_MM/_COR/
_NORM/_ROUGH. Variantes so cor/recesso/normais sutil (faixa
ficava) -- o lift que fecha o vao e o mecanismo. -> GLB
`5d4ce2a6`; gate A=0,22 `HF_FAIXA_ZONA=0` reproduz `a13310bf`
(`9346fb5`) byte-identico, rebake default = arvore. Medidas
funda 151,0 media 104,7 retirada 45,9 lateral 0,02 dobra
90/2,48 shaft_r 28,53, peca dentro invisivel comum/raio-X
legivel, opening diff 0,00%, testes 7/7. Residual: linhas finas
boca-queixo, placa perfil blow, focinho, anel funda frontal,
orelha palida, opening prateleira/linha/coxa/maos. Sem S25,
0.1 aberto.

PERFIL_CASCA (2026-12-26, residual placa perfil blow/focinho/
olho saliente sobre `c802b6e`; Lucas: quase la redondinha,
reduzir sem perder redondo, sem queixo melhorar boca).
Medido: olho/cilio placa plana z125-134 de |x|12 a 62, pele
na altura do olho recua z128 (x20) -> 109 (x50) -> 73 (x60),
borda do olho flutuava 19-55 mm = olho fora da silhueta no
perfil; blush casca z141 centro/118 em x50 sobre pele 95 =
placa rosa do perfil blow; espinho central da pele z142 em
y1610-1630 a frente dos labios z134/testa z120 = focinho;
parede lateral |nx|~0,9 = placa facetada. Superficie
coerente: cascas conformam a curvatura (olho wrap 36 mm so
|x|>38 + base 1,5, brow 0,45x, blush lateral -20/centro -10,
espinho -10, normais parede domo elipsoide 0,85). Boca.fonte/
centro/mira, queixo, contato runtime intactos. Doses
HF_CASCA_OLHO_MM/_OLHO_BASE/_OLHO_INI/_BLUSH_MM/_BLUSH_CENTRO/
_ESPINHO_MM/_NORM. v1 wrap desde |x|26 encolheu olho frontal
(rejeitada); v3 dose forte espinho15/blush26/norm1,0 sem
ganho sobre v2 (teto). -> GLB `b35d623e`; gate A=0,22
`HF_PERFIL_CASCA=0` reproduz `5d4ce2a6` (`c802b6e`)
byte-identico, rebake default = arvore. Medidas funda 151,0
media 104,7 retirada 45,9 lateral 0,02 dobra 90/2,48
shaft_r 28,53, peca dentro invisivel comum/raio-X legivel,
opening diff 0,00%, testes 7/7. Residual: placa perfil blow
(deformacao runtime), linhas finas boca-queixo, anel funda
frontal, orelha palida, opening prateleira/linha/coxa/maos.
Sem S25, 0.1 aberto.

CHEEK_BONE_CASCA (2026-12-26, runtime sobre `e99c249`, Lucas:
quase la redondinha muito bochechuda reduzir sem perder redondo;
placa perfil blow). Medido na fonte: `skin.face.003` tem 107
componentes; cascas laterais da bochecha (459/451 verts,
x+-11..67 y1585-1651) pesam ~0,53 nos ossos DEF-cheek.T/B e a
casca principal (11152) quase nao -- afastar cheek.B 18 mm +
papada osso 10 mm na pose separava as cascas da principal e lia
placa no perfil + hamster na frente. Sondas: `COL_FACE=0` muda
3,1% perfil media mas expoe dentes/piora selo frente (cobertura
fica); morphs boca_haste max 16,3 mm/bochecha_contato 13,6 mm
suaves. Mecanismo fisico x pose: volume de contato fica no campo
runtime de cobertura, osso nao separa casca -- CHEEK_OUT 18->8 mm
e PAPADA_BONE 10->4 mm na blow_grossa (v2 0/0 rejeitada: espinho
na orelha, massa some). Doses CHEEK_OUT_MM/PAPADA_BONE_MM;
=18/10 volta byte-equivalente de pose. GLB intocado `b35d623e`,
gate de bake nao se aplica (sem rebake). Diff base->atual blow
frente funda 2,40% media 1,91%, perfil funda 0,92% media 1,00%,
retirada perfil 0,57%, raio-X 0,45%, opening 0,00%. Medidas
funda 151,0 media 104,7 retirada 45,9 lateral 0,02 dobra
90/2,48 shaft_r 28,54, peca dentro invisivel comum/raio-X
legivel. Residual: placa perfil blow menor na frente mas
presente no perfil (cascas/morph), labio protrui perfil, linhas
boca-queixo, anel funda frontal, orelha palida, opening
prateleira/linha/coxa/maos. Sem S25, 0.1 aberto.

FACE_TONE (2026-12-26, Lucas: quase la redondinha muito
bochechuda/testa larga reduzir sem perder redondo; sem queixo
melhorar boca). Medido: COLOR_0 do rosto mediana
0,933/0,845/0,825 contra corpo 1,0/1,0/1,0 com o mesmo albedo
runtime -- mascara rosa mais escura que o corpo, massa rosa lia
bochecha maior/placa. Sondas: esconder cascas laterais abre
buraco na bochecha (sao a superficie, principal tem buraco),
esconder placa frontal/banda boca nao tira linhas bigode,
arco eliptico forte (Rx56) abre buraco sob a boca no 3/4,
normais espaciais atravessando cascas 0,05-0,14%, difusao
runtime do campo atravessando cascas 0,02%, material fosco
0,0-0,04% -- tetos novos, nao repetir. Mecanismo: campo de
tom de pele na fonte, COLOR_0 converge p/ pele clara da
referencia/corpo com variacao relativa comprimida 0,45x
(blush primitiva/labios/boca.fonte/escalpo/centro da boca
protegidos; geometria/morph/pesos/contato intocados).
Doses HF_FACE_TONE_AMP/_VAR. -> GLB `1c393c64`; gate A=0,22
`HF_FACE_TONE=0` reproduz `b35d623e` (`121a356`)
byte-identico, rebake default = arvore. Diff base->atual
neutra frente 3,16% perfil 4,17% 3/4 4,18%, media frente
6,67% perfil 6,76%, funda frente 6,85% perfil 7,63%,
retirada perfil 6,47%, raio-X 1,84%, opening 0,00%.
Medidas funda 151,0 media 104,7 retirada 45,9 lateral 0,02
dobra 90/2,48 shaft_r 28,53, peca dentro invisivel comum/
raio-X legivel curvando p/ baixo, testes 7/7. Residual:
placa geometrica perfil blow, labio protrui, linhas
boca-queixo, anel funda frontal side -13,5, orelha palida,
opening prateleira/linha/coxa/maos. Sem S25, 0.1 aberto.

FOREHEAD_TAPER+LIP_TUCK+CHIN_PAD+BROW_NARROW+CORNER_SMOOTH
(2026-12-26, Lucas: quase la redondinha muito bochechuda/testa
larga reduzir sem perder redondo; sem queixo melhorar boca).
Medido: tempora skin.face.003 alarga y1700:55,9 -> y1775:68,8
(mais larga que a bochecha 66,7); labio z120,5 x queixo
z101,1. Recolhe -X 13 mm so acima da sobrancelha, pele do
labio -Z 5 mm centro, coxim do queixo +Z 8 mm (teto
z<labios), pontas da sobrancelha x*0,90 (64->57,5),
suavizacao espacial+morph nos cantos da boca (disp max
1,6 mm). Tetos novos: taper sozinho le 0,26% (cabelo cobre a
tempora; testa exposta = sobrancelha/franja); comprimir a
profundidade da boca.fonte skin.lips z134->125 desloca a
calibracao drive/selo (shaft_r retirada 25,7->23,0, diff
blow 8-19%) -- nao repetir; dose forte (taper20/brow0,82/
chin13) sobrancelha curta + prateleira de mandibula,
rejeitada. Ganho moderado/sutil na folha (neutra 0,37-0,70%,
funda perfil 1,78%, opening 0,00%), sem regressao, medidas
exatas funda 151,0/media 104,7/retirada 45,9/lateral 0,02/
dobra 90/2,48/shaft_r 28,53, peca dentro invisivel comum e
raio-X legivel curvando p/ baixo. GLB `b7ccea39`; gate
A=0,22 default byte-identico e as cinco flags HF_*=0
reproduzem `1c393c64` (0d76d68) cmp limpo. Residual: placa
perfil blow, linhas bigode (vinco normal/cor), labio
prateleira boca.fonte, anel side -13,5, orelha palida,
opening prateleira/maos. Sem S25, 0.1 aberto.

CHIN_PAD estreito + CHEEK_NORMAL_FIX (2026-12-26, correcao
de Lucas "queixo aumentou demais lados cuidado reverter
largura queixo" + placa do perfil). Medido antes/depois
(1c393c64 -> b7ccea39): o CHIN_PAD somou dx=0,0 mm em toda
faixa y1525-1615, so +Z frontal (dz+7,2 y1535, +4,7 y1545)
-- a largura julgada era o ombro lateral do coxim (falloff
cheio ate |x|16 morrendo em 40) lendo bochechudo sob os
cantos da boca. Revertido o componente lateral: falloff
|x|6->16 (HF_CHIN_PAD_X0/_X1), presenca central/perfil
mantida; CHIN_PAD=0 apaga o queixo (rejeitada na folha);
taper/brow/lip/corner ficam. Placa rosa facetada do perfil
blow: blush primitiva tem alpha 0 (sonda hidesurf diff
0,02%, placa e a pele); skin.face.003 tem 77 componentes e
na faixa bochecha/mandibula 24% das normais apontam pra
dentro (angulo entre vizinhas p90 142 graus, dominios de
winding virado). CHEEK_NORMAL_FIX: flip radial (centro
0/1615/15) + laplaciano topologico das normais (p90
142->6,9 graus), posicao/morph/contato intocados, centro da
boca e olho protegidos. Tetos novos: suavizacao espacial
entre cascas contamina deltas (max piora); laplaciano de
normais com sinal polariza (p90 177); CHEEK_MORPH_SMOOTH
(deltas laplacianos, p95 boca_haste 2,56->1,11 mm offline)
regrediu na folha com tracos pretos diagonais de lineart
nas bochechas -- default 0, nao ligar sem resolver lineart.
GLB `c81c12ab`; gate A=0,22 default byte-identico,
HF_CHEEK_NORMAL_FIX=0 reproduz `4c8a757c` (so queixo
estreito) e +HF_CHIN_PAD_X0=16/_X1=40 reproduz `b7ccea39`
(cc1be4a) cmp limpo. Diff base->atual neutra 0,20-0,30%,
media perfil 0,83%, funda perfil 1,03%, retirada perfil
1,00%, raio-X 0,35%, opening 0,00%; medidas funda 151,0
media 104,7 retirada 45,9 lateral 0,02 dobra 90/2,48
shaft_r 28,53, peca dentro invisivel comum/raio-X legivel,
testes 7/7. Residual: placa geometrica (dobras da casca),
linhas bigode, labio prateleira boca.fonte, anel side
-13,5, orelha palida, opening prateleira/maos. Sem S25,
0.1 aberto.

FRINGE_ARC2 (2026-12-26, Lucas: testa larga reduzir sem perder
redondo; taper de tempora le 0,26% porque cabelo cobre -- testa
exposta e definida pela borda da franja). Medido em d341e74
(c81c12ab): borda inferior da franja centro y1653 (na
sobrancelha y1658-1665), x+-35 y1670, x+-55 y1680, x+-70 y1690
-- vao de testa exposta cresce pra lateral, triangulos palidos
entre mecha central rombuda e mechas laterais longe (topo
interno x+-50 y1727). Mecanismo no bloco final do fix, so
cabelo: arco de borda autorado desce a franja lateral 16 mm
ate perto da sobrancelha (campo suave em y, morre no domo),
mechas laterais fecham a tempora (8 mm dentro + 6 baixo no
topo interno), ponta central -5 mm afunila o trapezio.
Pele/olho/sobrancelha/boca/queixo (sem realargar)/contato
intocados. Doses HF_FRINGE_ARC2_MM/_LOCK_MM/_POINT_MM; dose
forte 22/12/7 pesa na sobrancelha/olho (capacete) -- teto.
GLB `47b88a50`; gate A=0,22 rebake default byte-identico e
HF_FRINGE_ARC2=0 reproduz `c81c12ab` (d341e74) cmp limpo.
Diff base->atual neutra frente 3,30% 3/4 3,74%, media frente
4,09% perfil 3,97%, funda frente 3,81% perfil 3,83%, retirada
perfil 4,07%, raio-X 2,58%, opening 0,00%; medidas funda
151,0 media 104,7 retirada 45,9 lateral 0,02 dobra 90/2,48
shaft_r 28,53, peca dentro invisivel comum e raio-X legivel
curvando p/ baixo, testes 7/7. Residual: placa geometrica
perfil blow, linhas bigode, labio prateleira boca.fonte, anel
side -13,5, orelha palida, opening prateleira/maos. Sem S25,
0.1 aberto.

## Depois de trocar o GLB

- Cache `.godot/imported` segura GLB velho byte-idêntico:
  reimporte antes de renderizar/testar, senão a folha julga a malha
  antiga (receita em [`RODAR_E_TESTAR.md`](RODAR_E_TESTAR.md)).
- Folha referência/base/atual no Godot real, zoom no rosto,
  funda+retirada, mesma câmera; rosto intacto primeiro, olho
  visível e grande. Variante feia é rejeitada e revertida.
- Testes mínimos da área no guia; commit pequeno só com ganho
  visual claro ou ganho pago interno, sem regressão.

## O que ainda falta neste documento

- Inventário de morphs/primitivas da fonte (`skin.face.003`,
  `boca.fonte`, `head.002`…) e quem gera cada GLB de `assets/`
  além do `hibana.glb`.

INNER_TUCK (2026-12-26, placa geometrica do perfil blow
media/funda; rota nomeada costura das cascas laterais
comp3/4 y1585 provada errada por sonda: coerencia
deltas/pesos/normais + sink 1,2/2,5 mm das laterais le
<=0,37% e a placa fica, esconder laterais abre buraco na
bochecha, esconder faixa comp5 le <=0,35% sem mudar o
bigode). Dono provado escondendo componentes: casca
interna comp1 (1537 verts, y1533-1594) coplanar/fora da
principal comp0 (971/1537 offset radial >0, dist mediana
1,49 mm) com deltas morph ~zero (boca_haste diff p90
0,46/max 3,71 mm) -- no blow a principal se move pelo
contato e a interna fica furando como placa amassada;
esconder comp1 limpa o perfil (diff 0,62-0,72%, neutra
<=0,25% sem buraco). Mecanismo no bloco final do fix, sem
deletar casca: comp1 herda deltas/pesos/normais do vizinho
comp0 (feather dist 3->10 mm) e afunda 8 mm na normal
(feather dist 1,5->10, |x|8->20 protege queixo/pescoco);
sink 2/4 mm nao bastou. Doses HF_INNER_TUCK/_MM. GLB
`8f78a0f9`; gate A=0,22 rebake default byte-identico e
HF_INNER_TUCK=0 reproduz `47b88a50` (07e7530) cmp limpo.
Diff base->atual neutra 0,06-0,08%, media perfil 0,48%,
funda perfil 0,56%, retirada perfil 0,52%, raio-X 0,16%,
opening 0,00%; medidas funda 151,0 media 104,7 retirada
45,9 lateral 0,02 dobra 90/2,48 shaft_r 28,53, peca
dentro invisivel comum/raio-X legivel, testes 7/7.
Residual: linhas bigode (dono nao e casca lateral/faixa;
segue), dobras restantes do perfil, labio prateleira
boca.fonte, anel side -13,5, orelha palida, opening
prateleira/maos. Sem S25, 0.1 aberto.

CORNER_RETOPO (2026-12-26, linhas bigode boca->bochecha;
teto da rodada bigode: fenda comp0 y~1589 + leque longo
aresta max 40 mm + cascas em camadas, dose cor/normal/
coerencia/tuck/fusao/subdivisao nao remove sem achatar).
Retopologia do canto como casca unica coerente no bloco
final do fix: apaga triangulos de todas as cascas com
centroide |x|18-49/y1584-1596/z>50 (1080 tris) e costura
grade regular por lado (|x|15-54 passo 2,8, y1580-1600
passo 2,5, 126 verts/lado), z por MLS linear sigma 4 mm
das cascas 0/2/3/4/5, cor/UV/pesos/deltas morph herdados
por gaussiana kNN (deltas suavizados na grade), normais
geometricas misturadas 0,4 com herdada suavizada, borda
-2 mm feather 7 sob a vizinha, interior +0,3 mm. Canto
|x|<15, queixo (sem realargar), boca.fonte, olho e contato
runtime intocados. Armadilha: COLOR_0 da primitiva e VEC3;
gravar VEC4 desalinhava a cor e clareava o rosto inteiro
(variantes A-D rejeitadas por isso, nao pela forma).
GLB `5f2b3692`; gate A=0,22 rebake default byte-identico
(duplo) e HF_CORNER_RETOPO=0 reproduz `8f78a0f9`
(57ed9bf) cmp limpo. Diff base->atual neutra 0,09-0,14%,
media frente 0,35% perfil 0,26%, funda frente 0,65%
perfil 0,18%, retirada perfil 0,35%, raio-X 0,13%,
opening 0,00%; bigode some na neutra/media e reduz muito
na funda, medidas funda 151,0 media 104,7 retirada 45,9
lateral 0,02 dobra 90/2,48 shaft_r 28,53, peca dentro
invisivel comum/raio-X legivel, testes 7/7. Residual:
dobras do perfil, labio prateleira boca.fonte, boca
repouso slab, opening prateleira/maos. Sem S25, 0.1 aberto.

OPENING_BUNDA_MAOS (2026-12-26, Lucas: bunda escura/feia/
quadrada, prateleira perfil opening, maos garra/palidas).
Sondas: sulco runtime off nao remove prateleira; DEF-ass
1,0 incha; morph opening base+alvo zmin y880-1080 =
-181/-185/-179/-198/-202 (vale y960 + pico baixo y1040 =
degrau) — BUTT_OPEN_ARC 38/26 passava do ponto. Default
peak 15/shoulder 10: domo unico no perfil (0/0 pico baixo,
22/14 entalhe, 55/35 beak, rejeitados). Maos: dono e
_seat_opening_hands (palco), alvo do punho +50mm lateral/
+28mm cima com amt contra superficie da banda +2-3mm no
morph = mao descolava em garra flutuante no pico; alvo
segue a banda (+12/+6/-10mm), palma/dedos agrupados
pressionando cada banda. GLB `7b502ee9`; gate A=0,22
rebake default byte-identico e HF_BUTT_OPEN_PEAK_MM=38
HF_BUTT_OPEN_SHOULDER_MM=26 reproduz `5f2b3692`
(7f39922) cmp limpo. Diff abertura perfil 2,02%, tras
0,51% (so arco; maos base->atual na folha), fechada/
frente/neutra 0,00%, blow funda/media/retirada/raio-X
<=0,03%; medidas funda 151,0 media 104,7 retirada 45,9
lateral 0,02 dobra 90/2,48 shaft_r 28,53, testes 7/7.
Residual: prateleira superior cintura->bunda e linha da
dobra no perfil/tras, dedos ainda espalhados/palidos,
vagina pendurada na fechada, anus pouco legivel. Sem
S25, 0.1 aberto.

WAIST_ARC (2026-12-26 cintura-bunda sobre 5f672bf, Lucas:
bunda escura/feia/quadrada, prateleira superior
cintura->bunda no perfil). Sonda fonte skin.001 prim0 zmin
por banda y20: 1040:-189 1080:-171 1120:-150 1140:-116
1160:-93 1180:-79 1200:-70 -- cliff de 57mm em 40mm de
altura na BASE; morph opening nao move a faixa (zmin
identico y>=1080), sulco runtime/DEF-ass ja sondados
(tetos). Etapa final do bake: gaussiana y1165 sigma58
empurra a cintura posterior p/ tras (prim0+prim1, so z,
normais por delta geometrico), default WAIST_ARC_MM=34:
vale cintura->coroa preenche, arco continuo sem bico,
tras mais cheia/redonda, sulco/bandas/vagina/maos
intactos. Rejeitadas: 22 (vale fica, parcial), 22+crown10
(coroa achata). GLB `ef6881b8`; gate A=0,22 rebake default
byte-identico e WAIST_ARC=0 reproduz `7b502ee9` (5f672bf)
cmp limpo. Diff>12: opening perfil 1,20%, tras 1,65%,
frente/rosto 0,00%, blow <=0,02%; medidas funda 151,0
media 104,7 retirada 45,9 lateral 0,02 dobra 90/2,48
shaft_r 28,53, testes 7/7. Residual: linha da dobra sob a
banda, dedos espalhados/palidos, vagina pendurada na
fechada, anus pouco legivel. Sem S25, 0.1 aberto.

SIDE_JAW_RETOPO (2026-12-26 rosto-perfil sobre 00ca677, Lucas:
perfil feio, bochechuda, queixo largo dos lados, manter
redondinha). Dono: cascas laterais comp3/4 + principal
sobrepostas = placa vertical com dobras no perfil
neutro/media/funda/retirada. Bloco final do
fix_face_source_005hf.py: apaga tris centroide |x|>=42
y1544-1636 z32-106 (12555, camadas duplicadas) e costura
grade (y1538-1642 x z26-112) casca unica por lado, x por MLS
sigma 7,5 das cascas 0/3/4, arco mandibula inset 15mm
baixo/atras + 5mm bochecha (centro queixo intocado, nao
alarga), cor/UV/pesos/deltas herdados kNN suavizados,
normais geometricas 0,4 herdada, borda -2mm feather 8.
Rejeitadas: zona alta y1662/z124 (rasgos pretos sob olho),
jaw9/cheek3 (parcial). GLB `2fdf0ab4`; gate A=0,22 rebake
default byte-identico e HF_SIDE_JAW_RETOPO=0 reproduz
`ef6881b8` (00ca677) cmp limpo. Diff>12: blow perfil
media 3,24% funda 3,15% retirada 3,01%, neutra perfil 1,35%
frente 0,60%, opening 0,00%. Medidas funda 151,0 media
104,7 retirada 45,9 lateral 0,02 dobra 90/2,48 shaft_r
28,53, testes 7/7. Residual: boca slab/notch preto, pontos
sob olho, placa traseira perfil, dobra inferior bunda.
Sem S25, 0.1 aberto.

CHIN_MOUTH_RETOPO (2026-12-26 boca-slab2 sobre b461879,
Lucas: boca melhor, queixo presente sem alargar dos lados,
perfil feio). Dono: pele sob boca/queixo em cascas
sobrepostas (comp5 y1534-1588, faixa rosa comp9, cantos
comp11/12) = slab + notch preto 3-4 + queixo chato vertical
perfil (labio pele z114-118, queixo z107-108); boca.fonte
intocada. Bloco final fix_face_source_005hf.py: apaga tris
|x|<=36 y1532-1600 z>=56 (2087) e costura grade
x-42..42/y1524..1608 passo 3,5 casca unica, z MLS sigma 6
doadores externos (sem internas brancas), queixo +9mm
centro (nao alarga), recesso -10 sob labio, labio pele -3,
heranca kNN, normais 0,4 herdada, borda -2 feather 9.
Rejeitadas: B chin6/recess5 e C chin9/recess7/lip2 (ganho
menor, mesma leitura). GLB `74adb327`; gate A=0,22 rebake
default byte-identico e HF_CHIN_MOUTH_RETOPO=0 reproduz
`2fdf0ab4` (b461879) cmp limpo. Diff>12: neutra perfil
1,47% 3-4 0,88% frente 0,56%, blow perfil ~1,1%, opening
0,00%. Medidas funda 151,0 media 104,7 retirada 45,9
lateral 0,02 dobra 90/2,48 shaft_r 28,53, testes 7/7.
Residual: slab rosa boca.fonte repouso, selo funda
assimetrico/notch, pontos sob olho, placa traseira perfil.
Sem S25, 0.1 aberto.

TEMPLE_RETOPO (2026-12-26 placa-perfil4 sobre c9542ac,
Lucas: perfil feio, testa larga, redondinha sem bochechuda).
Dono: placa traseira/temporal do perfil blow = cascas
comp1/2 (x+-54..65 y1632-1690 z34-72, cor escura) + comp0
lateral sobrepostas com dobras acima da grade SIDE_JAW.
Bloco final fix_face_source_005hf.py: apaga tris
|x|>=48 y1632-1696 z30-90 (6176) e costura grade
y1626-1702/z24-96 casca unica por lado, x MLS sigma 7
cascas 0/1/2/6/8, arco temporal inset 7mm + bochecha alta
3mm (testa nao larga, largura maxima preservada), cor so
de comp0/6/8 (comp1/2 = mancha cinza), heranca kNN,
normais 0,4 herdada, borda -2 feather 8. Rejeitadas:
harmonizar skin.face.004 (0,04%), apagar cascas <100
(buracos), inset dose (esqueletico), grade queixo ao
pescoco (coluna/espinho), jaw11/cheek4 (igual). GLB
`1ddfefff`; gate A=0,22 rebake default byte-identico e
HF_TEMPLE_RETOPO=0 reproduz `74adb327` (c9542ac) cmp
limpo. Diff>12: blow perfil media 1,83% funda 1,78%
retirada 1,62%, neutra frente 0,15% 3-4 0,37%, opening
0,00%. Medidas funda 151,0 media 104,7 retirada 45,9
lateral 0,02 dobra 90/2,48 shaft_r 28,53, testes 7/7.
Residual: boca slab repouso, notch preto funda, pontos
sob olho, placa inferior perfil/franja sob mandibula.
Sem S25, 0.1 aberto.

LOWER_SLIM (2026-12-26 placa-inferior sobre 3d091ff, Lucas:
rosto gordo embaixo, reduzir terco inferior sem alargar
queixo dos lados, manter redondo). Bloco final
fix_face_source_005hf.py: inset lateral gaussiano y1562
sigma34, 9 mm, skin.face.003/.004, centro queixo |x|<18
preservado, largura baixa y1540-1590 61,5->55,0 mm, maxima
67,1->65,5, lift papada leve. Variantes: 6 mm ganho menor,
9 mm entrou; grade inferior y1498-1556 rejeitada (fitas/
espinhos no pescoco), tuck cascas menores sutil (<=0,28%).
Runtime: fade COL_FWD sob o labio (dono do notch preto
provado por sonda COL_FWD_MM=0; media 371->41 px pretos,
funda residual). GLB `d9e1837a`; gate A=0,22 rebake
default byte-identico 2x e HF_LOWER_SLIM=0 reproduz
`1ddfefff` (3d091ff) cmp limpo. Diff>12: neutra frente
0,97% 3-4 1,25% perfil 0,35%, blow frente media 2,19%
funda 1,67%, perfil 1,14-1,46%, retirada 1,23%, raio-X
0,50%, opening 0,00%. Medidas funda 151,0 media 104,7
retirada 45,9 lateral 0,02 dobra 90/2,48 shaft_r 28,53,
testes 7/7 FAILURES 0. Residual: notch funda, boca slab
repouso, pontos sob olho, placa/franja inferior perfil,
slab cabelo. Sem S25, 0.1 aberto.

LOWER_ESCADA (2026-12-26 gordo-inferior3 sobre 36fba1a, Lucas:
rosto gordo embaixo, perfil feio, escada largura queixo-
bochecha uniforme curva continua sem degrau). Medido xmax(y)
skin.face.003/.004 em 36fba1a: plato 1530-1540 (37,5->38,4),
salto 1550 (+5,0), boca y1590 59,0 quase maxima 65,5, plato
bochecha 1610-1640. Bloco final fix_face_source_005hf.py:
remapeia xmax(y) por ancoras (x proporcional, centro/queixo
preservados, maxima 65,5->64,8) p/ escada 28,7@1530 ->
36,5@1550 -> 44,5@1570 -> 52,3@1590 -> 61,3@1610 ->
64,8@1630, passos 2,3-4,6 mm/10mm; blush segue; recessao z
lateral-frontal 7 mm (gauss y1558 sigma48) curva placa
inferior do perfil sem avancar queixo. Variantes: moderada
ganho menor, escada sem recessao perfil placa igual,
rejeitadas. GLB `b13491e3`; gate A=0,22 rebake default
byte-identico 2x e HF_LOWER_ESCADA=0 reproduz `d9e1837a`
(36fba1a) cmp limpo. Diff>12: neutra frente 0,95% perfil
0,89% 3-4 1,16%, blow frente media 1,82% funda 1,57%,
perfil 1,16-1,70%, retirada 1,25%, raio-X 0,58%, opening
0,00%. Medidas funda 151,0 media 104,7 retirada 45,9
lateral 0,02 dobra 90/2,48 shaft_r 28,53, testes 7/7
FAILURES 0. Residual: notch funda, boca slab repouso,
pontos sob olho, placa/franja inferior perfil menor, slab
cabelo, selo assimetrico/disco. Sem S25, 0.1 aberto.

UNIFORM_OVAL (2026-12-26 escada-uniforme sobre da00032, Lucas:
"parece ter uma escada agora do queixo pra bochecha de
largura? Era pra estar tudo uniforme"). Sonda xmax(y)
skin.face.003 em da00032: plato queixo 26,2@1520->30,0@1540,
salto +5,1@1550, rampa reta +3,6..4,9/10mm ate 62,0@1620,
canto p/ plato bochecha 64,8@1630-1640 = tres patamares
(LOWER_ESCADA linearizou). Bloco final
fix_face_source_005hf.py: remapeia xmax(y) p/ curva convexa
suave (Catmull-Rom nas razoes, sem canto de ancora)
34,7@1520 -> 40,0@1540 -> 46,9@1560 -> 52,1@1580 ->
56,3@1600 -> 60,7@1620 -> 62,6@1640, passos decrescendo,
patamares fundidos, boca mais estreita que bochecha, maxima
64,8->62,6, queixo presente sem avancar, blush segue.
Variantes U1/U3 ganho menor rejeitadas; U4 entrou. GLB
`87302c2d`; gate A=0,22 rebake default byte-identico 2x e
HF_UNIFORM_OVAL=0 reproduz `b13491e3` (da00032) cmp limpo.
Diff>12: neutra frente 0,91% 3-4 1,11% perfil 0,81%, blow
frente media 1,68% funda 1,44%, perfil 0,86-1,39%, raio-X
0,45%, opening 0,00%. Medidas funda 151,0 media 104,7
retirada 45,9 lateral 0,02 dobra 90/2,48 shaft_r 28,53,
testes 7/7 FAILURES 0. Residual: placa/franja perfil, boca
slab repouso, notch funda, pontos sob olho, selo
assimetrico/disco. Sem S25, 0.1 aberto.

FACE_SHORT2 (2026-12-26 rosto-curto-perfil sobre 6670385,
Lucas: rosto longo/gordo embaixo, perfil placa). Medido:
olho y1645, boca y1590 (55 mm), queixo y1523 (67 mm sob a
boca); largura maxima caiu 74,5->62,6 desde FACE_SHORT sem
encurtar junto. Bloco final fix_face_source_005hf.py: remap
vertical ancorado na boca y1590, acima desce 9*tanh(dy/55),
abaixo sobe 14*tanh(-dy/32), queixo 1523->1536
(boca->queixo 67->54), boca.fonte/lips/mouth/dentes/lingua/
canal intocados, cabelo acompanha, normais pele
recalculadas. Variantes: S2 7/11 ganho menor rejeitada,
S4 9/14 entrou sem achatar. GLB `68ce1861`; gate A=0,22
rebake default byte-identico 2x e HF_FACE_SHORT2=0
reproduz `87302c2d` (6670385) cmp limpo. Diff>12: neutra
frente 9,57% perfil 8,60% 3-4 9,62%, media frente 13,27%
perfil 11,20%, funda frente 13,21% perfil 10,03%,
retirada 10,79%, raio-X 7,46%, opening 0,00%. Medidas
funda 151,0 media 104,7 retirada 45,9 lateral 0,02 dobra
90/2,48 shaft_r 28,53, testes 7/7 FAILURES 0. Residual:
placa/franja perfil, boca slab repouso, notch funda,
pontos sob olho, selo assimetrico/disco. Sem S25, 0.1
aberto.

JAW_CONNECT (2026-12-26 mandibula-diagonal sobre 36ef7ad,
Lucas: queixo/mandibula desconectados do rosto, rosto nao
redondo como a referencia; perfil placa). Medido na fonte:
fundo do queixo disco chato y1536-38 z55-67 x+-35, parede
frontal salta z62@1540 -> z108@1555 (blob), base da
mandibula horizontal y~1550 z20-110, canto lateral quadrado
y~1570. Sondas pos-drive: sem cabelo a placa piora (dono
skin.face.003), esconder skin.face.004 nao muda. Bloco final
fix_face_source_005hf.py, campo analitico continuo
(superficie unica queixo->mandibula->bochecha, sem escada/
plato): canto da mandibula recolhe 16 mm p/ dentro +12 mm
p/ cima (gauss y1570 s24), parede do queixo recua 10 mm
(gauss y1562 s15; queixo nunca avanca nem alarga), canto
traseiro-inferior sobe 14 mm (diagonal do perfil).
boca.fonte/lips/mouth/dentes/lingua/canal intocados,
contato runtime. Variantes: lift traseiro so quase nada
(cabelo cobre), smoothing laplaciano abre buracos pretos na
mandibula (rejeitado), canto10/queixo7 ganho menor,
canto16/queixo10/lift14 entrou sem esqueletizar. GLB
`ac1d652a`; gate A=0,22 rebake default byte-identico 2x e
HF_JAW_CONNECT=0 reproduz `68ce1861` (36ef7ad) cmp limpo.
Diff>12: neutra frente 0,73% perfil 1,17% 3-4 0,74%, media
frente 1,14% perfil 1,24%, funda frente 1,69% perfil
0,66%, retirada perfil 0,81%, raio-X 0,33%, opening 0,00%.
Medidas funda 151,0 media 104,7 retirada 45,9 lateral 0,02
dobra 90/2,48 shaft_r 28,53, testes 7/7 FAILURES 0.
Residual: placa lateral da bochecha perfil, slab cabelo sob
mandibula, boca slab repouso, notch funda, pontos sob olho,
selo assimetrico/disco. Sem S25, 0.1 aberto.

JAW_OVAL2 (2026-12-26 mandibula-unica sobre 66fbf72, Lucas
autorizou a ponta: queixo/mandibula desconectados, rosto
nao redondo; JAW_CONNECT foi sutil 0,66-1,69% e nao
contou). Sonda xmax(y) skin.face.003 em 66fbf72: coluna
33,9@1540 34,9@1550 34,1@1560 36,5@1570, salto 47,3@1580
48,6@1590 54,1@1600 59,4@1610 62,6@1630 (FACE_SHORT2
comprimiu o terco baixo sem reconstruir a curva). Bloco
final fix_face_source_005hf.py: remapeia xmax(y) p/ oval
convexa continua (Catmull-Rom nas razoes) 35@1540 38@1550
41@1560 44@1570 47,5@1580 50@1590 53@1600 56@1610 58@1620
59@1630 58,5@1640 57@1650 55,5@1660 55@1670 -- preenche a
coluna do queixo, recolhe o pico da bochecha, sem
plato/salto/escada; fundo do queixo disco chato vira arco
(laterais sobem 10 mm, centro fica); diagonal do perfil
(frente do queixo desce 11 mm, underside traseira sobe
9 mm). boca.fonte/lips/mouth/olho intocados, contato
runtime, queixo nao avanca nem alarga a base. Variantes:
dose1,0 entrou; dose1,6 rejeitada (queixo pontudo/longo,
bochecha estreita demais, menos redondo). GLB `915cc37d`;
gate A=0,22 rebake default byte-identico e
HF_JAW_OVAL2=0 reproduz `ac1d652a` (66fbf72) cmp limpo.
Diff>12: neutra frente 0,85% perfil 1,08% 3-4 1,09%,
media frente 1,30% perfil 1,96%, funda frente 1,31%
perfil 0,99%, retirada perfil 1,07%, raio-X 0,44%,
opening 0,00%. Medidas funda 151,0 media 104,7 retirada
45,9 lateral 0,02 dobra 90/2,48 shaft_r 28,53. Residual:
placa lateral da bochecha perfil, slab cabelo sob
mandibula, boca slab repouso, notch funda, pontos sob
olho, selo assimetrico/disco. Sem S25, 0.1 aberto.

PROFILE_SURFACE (2026-12-26 placa-perfil sobre 7478dbf, Lucas
autorizou a ponta e ampliou: rosto muito estranho, melhorar a
forma como for preciso, superficie unica + selo/contato
HyperDeep). Sondas pos-drive: sem cabelo a placa lateral piora
(dono skin.face.003); slab preto sob a mandibula no blow e
mecha lateral (mesh5 prim2/3). Medido: xmax(z) plato 57-59 mm
z40-100 (parede chata), base da mandibula horizontal. Bloco
final fix_face_source_005hf.py, campo continuo: xmax convexo
em z (pico z55 intacto, frente -20% z110, tras -12% z0),
underside da mandibula sobe 30 mm p/ tras (diagonal
queixo->orelha), testa recua 14 mm, parede frontal lateral
recua 10 mm, mechas laterais recuam 10-36 mm p/ tras da
mandibula. boca.fonte/olho intocados, selo/contato runtime,
queixo nao avanca nem alarga. Variantes: so-x dose1,0/2,2
sutil (0,46/0,84% perfil, camera ve contorno z/y) rejeitadas;
dose1,5 flap palido sob orelha rejeitada; v3 entrou. GLB
`adebb41b`; gate A=0,22 rebake default byte-identico e
HF_PROFILE_SURFACE=0 reproduz `915cc37d` (7478dbf) cmp limpo.
Diff>12: neutra frente 1,04% perfil 2,25% 3-4 1,54%, media
frente 1,69% perfil 3,26%, funda frente 1,82% perfil 2,66%,
retirada perfil 2,91%, raio-X 1,71%, opening 0,00%. Medidas
funda 151,0 media 104,7 retirada 45,9 lateral 0,02 dobra
90/2,48 shaft_r 28,53, testes 7/7 FAILURES 0. Residual:
placa palida segue (menor), boca slab repouso, notch funda,
pontos sob olho, selo assimetrico/disco, flap/orelha exposta
no perfil neutro. Sem S25, 0.1 aberto.

MOUTH_SEAT (2026-12-26 boca-superficie sobre 6004bf1, Lucas:
rosto muito estranho, superficie unica + selo/contato HyperDeep).
Sonda pos-drive: hide=boca remove o slab inteiro; dono =
boca.fonte skin.lips z134 flutuando 16 mm a frente da pele
(z116-118 @y1590, sublabial z101-104, queixo z103 = bico rosa
sobre vao de 30 mm). boca.fonte nao move/comprime/recolore
(teto selo); malha fonte: superficie perioral da pele sobe ate
assentar a boca numa superficie unica convexa nariz->labios->
sublabial. Campo continuo de (x,y) sobre as cascas juntas:
monte +15 mm centro sublabial/cantos, halo +7 mm, relevo de
rim 0,42 (dose cheia sem relevo enterrava o labio na frente),
gate y>1548 (base do queixo nao avanca/alarga). Selo/bochecha
contato runtime, nada congelado. Variantes: dose0,7 bico
residual/notch maior; dose1,0 sem relevo labio palido;
v2 entrou. GLB `34876c9f`; gate A=0,22 rebake default
byte-identico e HF_MOUTH_SEAT=0 reproduz `adebb41b` (6004bf1)
cmp limpo. Diff>12: neutra frente 0,28% perfil 1,41% 3-4
0,80%, media frente 0,40% perfil 1,84%, funda frente 1,12%
perfil 1,55%, retirada 1,76%, raio-X 0,83%, opening 0,00%.
Medidas funda 151,0 media 104,7 retirada 45,9 lateral 0,02
dobra 90/2,48 shaft_r 28,53, testes 7/7 FAILURES 0. Residual:
disco/selo assimetrico funda frente, notch funda, pontos sob
olho, placa palida menor, flap/orelha perfil. Sem S25, 0.1
aberto.

ROUND_SEAL (2026-12-26 selo-notch sobre 1249760, Lucas: rosto
muito estranho, selo/notch foco, HyperDeep adaptado ao 3D;
correcao fresca "rosto ta muito fino agora"). Sondas pos-drive:
hide=boca remove o torus do selo mas disco deslocado e notch
sob a mandibula ficam = pele; runtime COL_FWD_MM=22 piora o
notch (queixo separa), PAPADA_MM=16/CHEEK_BULGE_MM=10 sutis
(teto de dose, nao repetido). Classificacao: volume/silhueta
e superficie que assenta o selo = malha fonte; selo/bochecha
de contato seguem runtime, nada congelado. Campo continuo de
(x,y) sobre as cascas juntas: volume convexo 3D bochecha/
mandibula (dx oval maximo 58,9->62,2 mm, dz maca +7/bochecha
baixa +4,5, gate testa y>1672 fora sem testa larga, queixo
centro/base fora sem avancar/alargar dos lados) + monte
sublabial +9/mandibula lateral que fecha o notch e assenta a
metade inferior do selo. boca.fonte/anel/olho intocados.
Variantes renderizadas: dose0,7 ainda fino (xmax 61,2);
dose1,35 enterra a boca/flap sob mandibula (xmax 63,4);
dose1,0 entrou. GLB `19b7ba79`; gate A=0,22 rebake default
byte-identico e HF_ROUND_SEAL=0 reproduz `34876c9f` (1249760)
cmp limpo. Diff>12: neutra frente 0,77% perfil 1,65% 3-4
1,24%, media frente 1,92% perfil 2,47%, funda frente 2,02%
perfil 2,41%, retirada 2,53%, raio-X 1,26%, opening 0,00%.
Medidas funda 151,0 media 104,7 retirada 45,9 lateral 0,02
dobra 90/2,48 shaft_r 28,53, testes 7/7 FAILURES 0.
Residual: disco/selo assimetrico funda frente segue (torus
de um lado), notch menor, placa palida menor, pontos sob
olho, boca frente pequena. Sem S25, 0.1 aberto.

FACE_FORM2 (2026-12-26 rosto-formato sobre f501a00, Lucas:
rosto fino, formato bonito e convincente; perfil sem queixo,
queixo presente sem avancar a mandibula). Medido base: xmax
62,2 mm mas frente le trapezio estreito -- plano da bochecha
z141 enterra olho z128/brow z133/nariz z110 (features
recessadas 13-31 mm), franja espinho central entre os olhos,
queixo centro z120 sem definicao contra underside plana.
Silhueta/proporcao = malha fonte; contato runtime. Campo
continuo sobre cascas juntas: largura oval bochecha/tempora/
mandibula xmax 62,2->70,8 (testa/base do queixo fora, sem
alargar embaixo nem avancar), maca convexa dz +5, features
olho/socket/lash/brow +9 e nariz +14 assentam na superficie,
espinho central da franja sobe 16, queixo perfil pad central
+6 sob o labio (segue atras do labio z134) + underside
lateral sobe 8 = diagonal/ponto de queixo sem avancar a
mandibula. boca.fonte/anel intocados. Variantes: dose0,7
ainda fino (xmax 68,2); dose1,35 largo/franja serrilhada
(xmax 73,8); dose1,0 entrou. GLB `6fc2d925`; gate A=0,22
rebake default byte-identico e HF_FACE_FORM2=0 reproduz
`19b7ba79` (f501a00) cmp limpo. Diff>12: neutra frente
1,96% perfil 2,85% 3-4 2,96%, media frente 4,38% perfil
3,33%, funda frente 4,38% perfil 3,32%, retirada 2,79%,
raio-X 1,30%, opening 0,00%. Medidas funda 151,0 media
104,7 retirada 45,9 lateral 0,02 dobra 90/2,48 shaft_r
28,53, testes 7/7 FAILURES 0. Residual: placa palida do
perfil, disco/selo assimetrico funda frente, notch menor,
pontos sob olho, boca frente pequena, franja reta. Sem
S25, 0.1 aberto.

FACE_FORM3 (2026-12-26 rosto-formato2 sobre 1e35cbf, Lucas:
rosto ainda muito fino de frente, perfil sem queixo, formato
bonito/convincente/redondo, superficie unica, sem dose sutil).
Medido 1e35cbf: xmax 70,8 contra cabelo frente ~125, olho
externo x62 com margem 6-9 mm (olhos nas bordas), boca 36 mm;
perfil queixo rampa z132(y1572)->115(y1556)->96(y1548), 28 mm
atras do labio em y1552, nariz z124 enterrado, underside
lateral y1588 em |x|60 = buraco preto sob mandibula. Campo
continuo: oval pele/blush +9,5 bochecha/tempora xmax
70,8->81,3 e +3,5 mandibula (testa/base do queixo fora,
features nao alargam = margem do olho cresce), maca +4,
queixo centro gaussiana assimetrica amp22 y1549 (sigma22
abaixo/11 acima, x sigma30) plato z127-131 atras do labio,
ponto sem avancar mandibula/alargar lados/sem escada, angulo
da mandibula desce 9 (diagonal, fecha o buraco), nariz +7,
olho/socket/lash/brow +3, franja arqua +10 sobre os olhos.
boca.fonte/anel/labios intocados. Variantes: dose0,75 ainda
fino/queixo fraco (xmax 78,6); dose1,25 quadrada/bochechuda,
queixo blob (xmax 84,0); dose1,0 entrou. GLB `9f0e2f58`;
gate A=0,22 rebake default byte-identico e HF_FACE_FORM3=0
reproduz `6fc2d925` (1e35cbf) cmp limpo. Diff>12: neutra
frente 2,72% perfil 4,53% 3-4 3,96%, media frente 5,55%
perfil 5,38%, funda frente 6,02% perfil 4,68%, retirada
4,75%, raio-X 1,77%, opening 0,00%. Medidas funda 151,0
media 104,7 retirada 45,9 lateral 0,02 dobra 90/2,48
shaft_r 28,53, testes 7/7 FAILURES 0. Residual: placa palida
do perfil, disco/selo assimetrico funda frente, notch, boca
frente pequena/palida, pontos sob olho. Sem S25, 0.1 aberto.

FACE_FORM4 (2026-12-26 rosto-formato3 sobre 7bc1a10, Lucas:
rosto fino de frente, perfil sem queixo, formato bonito/
convincente/redondo superficie unica, sem dose sutil). Medido
7bc1a10: xmax 81,3 bochecha mas terco inferior afunila 75
(y1575)->62 (y1560)->31 (y1545) = frente fina/longa sob a
boca; queixo frente z126 y1556, fundo y1523, underside lateral
plana y1565-82 em todo z = sem diagonal de mandibula; placa
lateral frente z131-34 a 8-10 mm atras do centro z142. Campo
continuo pele/blush: lift terco inferior +14 (dose1,2: +16,8
no fundo y1523->1540) rampando a 0 na boca y1586, fill
mandibula +9x1,2 em y1570 (bochecha/testa/base do queixo
fora), underside lateral sobe +10x1,2 atras (diagonal
queixo->angulo), placa lateral frente recua 8x1,2 (centro do
perfil em relevo). boca.fonte/anel/labios/olho/nariz
intocados, queixo nao avanca (dz centro zero). Variantes:
dose0,8 sutil rejeitada renderizada; dose1,2 entrou (default
HF_FACE_FORM4_DOSE=1,2). GLB `98888b23`; gate A=0,22 rebake
default byte-identico e HF_FACE_FORM4=0 reproduz `9f0e2f58`
(7bc1a10) cmp limpo. Diff>12: neutra frente 0,95% perfil
2,32% 3-4 1,30%, media frente 2,35% perfil 2,69%, funda
frente 3,11% perfil 2,49%, retirada 2,92%, raio-X 0,78%,
opening 0,00%. Medidas funda 151,0 media 104,7 retirada 45,9
lateral 0,02 dobra 90/2,48 shaft_r 28,53, testes 7/7
FAILURES 0. Residual: placa palida do perfil segue, disco/
selo assimetrico funda frente, notch, boca frente pequena/
palida, pontos sob olho, franja reta centro. Sem S25, 0.1
aberto.

FACE_FORM5 (2026-12-26 rosto-formato4 sobre 13d3fff, Lucas:
rosto fino de frente, perfil sem queixo, formato bonito/
convincente/redondo superficie unica, sem dose sutil). Medido
13d3fff: largura ja existe (xmax 81,8 y1580-1620) mas e placa:
parede central do terco medio z142-144 enterra nariz (ponta
z131) e labio (z134); lateral so 7-10 mm atras do centro =
perfil placa sem relevo; xmax igual maca/canto da mandibula
(81,8 y1580 = 81,0 y1620) = canto quadrado, nao oval. Campo
continuo pele/blush juntos, olho/socket/lash/brow so recuo
lateral, nariz relevo: recuo lateral parabolico -20
ss(18,78,|x|) banda y1615, parede central acima da boca -11
(rampa y1582-1606, queixo/labio fora), ponte +5, nariz +8,
oval canto -4 (y1578) maca +3 (y1632), dose1,3 default
HF_FACE_FORM5_DOSE. Resultado xmax 84,2 (y1620) 77,8 (y1580)
64,8 (y1560), ponta do nariz z141,1, lateral z115,7 (y1620).
boca.fonte/anel/labios intocados, queixo nao avanca/recua.
Variantes renderizadas: dose0,7 sutil e 1,0 menor rejeitadas;
1,3 entrou sem cavar. GLB `fee38c72`; gate A=0,22 rebake
default byte-identico cmp limpo e HF_FACE_FORM5=0 reproduz
`98888b23` (13d3fff) cmp limpo. Diff>12: neutra frente 1,02%
perfil 2,52% 3-4 1,88%, media frente 1,93% perfil 4,75%,
funda frente 2,32% perfil 4,42%, retirada 4,06%, raio-X
1,87%, opening 0,00%. Medidas funda 151,0 media 104,7
retirada 45,9 lateral 0,02 dobra 90/2,48 shaft_r 28,53,
testes 7/7 FAILURES 0. Residual: placa palida do perfil
segue menor, disco/selo assimetrico funda frente, notch,
boca frente pequena/palida, mancha cinza do nariz de frente,
pontos sob olho, franja reta, buraco preto sob mandibula.
Sem S25, 0.1 aberto.

FACE_FORM6 (2026-12-26 rosto-formato5 sobre 5cd2674, Lucas:
formato bonito/convincente, fino de frente, perfil sem queixo,
superficie unica, sem dose sutil). Medido 5cd2674 (fee38c72):
ponta do queixo z132 (y1572-80) mas submental colapsa z108
(y1556) -> z70 (y1548), degrau de 52 mm em 24 mm = prateleira
sem transicao, perfil sem queixo e buraco preto sob a
mandibula; frente da bochecha z>90 so |x|63 (y1605) = fino de
frente; lateral z115-124 so 8-17 mm atras do centro = placa.
Campo continuo pele/blush, olho/socket/lash/brow so recuo
lateral 0,85x: curva submental +26 gauss(y1557) com teto
z<=124 (sem teto dose1,3 projetava z143,8 alem da ponta =
papada; ponta intocada, queixo nao avanca), underside lateral
-11y/+5z fechando o vao, frente da bochecha +9 so z>88,
recuo lateral extra -16 ss(30,84,|x|)^1.5 banda y1618, dose
1,3 default FACE_FORM6_DOSE. v1 sem recuo lateral leu sutil
nas doses 0,7/1,0/1,3 e foi rejeitada; 0,75/1,0 menores.
Perfil centro vira curva continua z113/124/126/132/135
(y1549-1589) sem degrau. boca.fonte/anel/labios/nariz
intocados. GLB `e3604598`; gate A=0,22 rebake default
byte-identico cmp limpo e FACE_FORM6=0 reproduz `fee38c72`
(5cd2674) cmp limpo. Diff>12: neutra frente 1,11% perfil
2,40% 3-4 1,60%, media frente 2,64% perfil 2,83%, funda
frente 3,44% perfil 3,10%, retirada 2,29%, raio-X 1,27%,
opening 0,00%. Medidas funda 151,0 media 104,7 retirada 45,9
lateral 0,02 dobra 90/2,48 shaft_r 28,53, testes 7/7
FAILURES 0. Residual: placa palida do perfil segue menor,
disco/selo assimetrico funda frente, notch, boca frente
pequena/palida, mancha cinza do nariz, pontos sob olho,
franja reta, buraco preto menor sob mandibula. Sem S25, 0.1
aberto.

FACE_FORM7 (2026-12-26 rosto-formato6 sobre 9912efd, Lucas:
formato bonito/convincente/redondo, superficie unica, fino de
frente, perfil sem queixo, sem dose sutil). Medido 9912efd
(e3604598): olho zmax139, brow zmax145, lash zmax144 contra
pele central z118 em y1640 = features 21-27 mm a frente da
superficie (focinho no perfil); nariz prim x[-8,13]
centroide x3,7 cor 0,78/0,52/0,44 = retangulo cinza
assimetrico de frente; olho so 16 mm de altura. Bloco final:
olho/lash/brow recuam -14, socket -8, olho/lash/socket
1,28x em y (1638), nariz 0,55x em x centrado -3z cor pele
rosada, ponta 0,7x; dose 1,0 default FACE_FORM7_DOSE (0,7
menor renderizada). boca.fonte/anel/labios/pele/queixo
intocados. GLB efbc47e1; gate A=0,22 rebake default
byte-identico cmp limpo e FACE_FORM7=0 reproduz e3604598
(9912efd) cmp limpo. Diff>12: neutra frente 0,91% perfil
1,57% 3-4 1,30%, media frente 1,25% perfil 0,69%, funda
frente 1,21% perfil 0,64%, retirada 0,74%, raio-X 0,09%,
opening 0,00%. Medidas funda 151,0 media 104,7 retirada
45,9 lateral 0,02 dobra 90/2,48 shaft_r 28,53, testes 7/7
FAILURES 0. Residual: placa palida do perfil, disco/selo
assimetrico funda frente, notch, boca frente pequena/palida,
pontos sob olho, franja reta, buraco preto sob mandibula.
Sem S25, 0.1 aberto.

FACE_FORM8 (2026-12-26 rosto-formato8 sobre a77411f, Lucas:
oval redondo SEM CANTO, nada quadrado/base reta/escada, sem
fino/esqueletico nem bochechuda/testa larga). Medido a77411f
(efbc47e1) xmax(y) pele: 18@1545 59@1555 62@1565 65@1575
77@1585 84@1615-1635 = salto queixo->mandibula + patamar de
bochecha = canto quadrado. v1 afunila+sobe leu quadrado de
novo (xmax 24@1550->59@1560) rejeitada; v2 so remapeio oval
xmax continuo mas fundo largo/chato rejeitada; dose 1,4 da
v1 queixo pontudo rejeitada. v3 julgada: remapeia |x|>30 pra
oval convexa continua alvo 48@1555 55@1565 62@1575 68@1585
73@1595 78@1605 81@1615 83@1625-1635 80@1645 (maximo nao
sobe, centro/boca fora) + afunila frente -10 + fundo lateral
sobe +5 + submental +20 teto z<=118 desce -3 (queixo presente
sem avancar/alargar). xmax v3: 55@1560 62@1570 70@1580
74@1590 78@1600 81@1610 83@1620-1630 79@1640, sem salto nem
patamar. boca.fonte/anel/labios/olho/nariz/cabelo intocados,
contato runtime. GLB 82d0b347; gate A=0,22 rebake default
byte-identico cmp limpo e HF_FACE_FORM8=0 reproduz efbc47e1
(a77411f) cmp limpo. Diff>12: neutra frente 1,03% perfil
1,32% 3-4 1,22%, media frente 2,25% perfil 1,88%, funda
frente 2,80% perfil 1,99%, retirada 1,50%, raio-X 0,82%,
opening 0,00%. Medidas funda 151,0 media 104,7 retirada 45,9
lateral 0,02 dobra 90/2,48 shaft_r 28,53, testes 7/7
FAILURES 0. Residual: placa palida do perfil, disco/selo
assimetrico funda frente, notch, boca frente pequena/palida,
pontos sob olho, franja reta, buraco preto menor sob
mandibula. Sem S25, 0.1 aberto.

FACE_FORM9 (2026-12-26 rosto-oval sobre c0c3e2e, Lucas 20:56:
"rosto meio quadrado de novo", oval redondo superficie unica).
Medido c0c3e2e (82d0b347) xmax(y) bins pele: 26@1550 55@1560
70@1580 74@1590 83@1620 = degrau +29/10mm queixo->mandibula
que o remapeio suave FORM8 nao fechou + tercio inferior largo
lados verticais/fundo reto + canto frente->lateral em penhasco
(zmax bochecha 118@x50-60 ->71@x70-80) = placa quadrada.
Bloco final: remapeia secao inteira |x|>24 pra oval convexa
continua (maximo nao sobe, centro/boca fora) + bevel do canto
frente lateral recua em z com |x| + fundo lateral da mandibula
sobe suave. Variantes renderizadas Godot real: v1 so remapeio
e v2 +bevel quase iguais a base rejeitadas, v3 +lift modesta,
v4 dose1,35/bevel1,4/lift1,6 julgada (defaults FACE_FORM9_*).
xmax v4: 42@1560 48@1570 50@1580 58@1590 71@1600 81@1620.
boca.fonte/anel/olho/nariz/cabelo intocados, contato runtime.
GLB a484f372; gate A=0,22 rebake default byte-identico cmp
limpo e HF_FACE_FORM9=0 reproduz 82d0b347 (c0c3e2e) cmp limpo.
Diff>12: neutra frente 1,08% perfil 1,65% 3-4 1,29%, media
frente 2,01% perfil 2,41%, funda frente 2,27% perfil 2,50%,
retirada 1,89%, raio-X 0,76%, opening 0,00%. Medidas funda
151,0 media 104,7 retirada 45,9 lateral 0,02 dobra 90/2,48
shaft_r 28,53, testes 7/7 FAILURES 0. Residual: placa palida
do perfil segue, disco/selo assimetrico funda frente, notch,
boca frente pequena/palida, pontos sob olho, franja reta,
buraco preto sob mandibula. Sem S25, 0.1 aberto.

FACE_FORM10 (2026-12-26 rosto-oval2 sobre ea80b31, Lucas
20:56 "rosto meio quadrado de novo" + 21:30 "magro embaixo,
mas melhorou" + "um olho maior que o outro, bugando apos
penetracao, fechando um dos olhos"). Medido ea80b31
(a484f372) xmax(y) pele: 42@1560 48@1570 50@1580 58@1590
71@1600 81@1620-30 = salto +13/10mm + plato + terco
inferior a 52-62% da bochecha + penhasco do canto
(zmax bochecha 110@x50-60 -> 71@x60-70). Olho: prims e
morph palpebra_semicerrada simetricos no GLB (dy min
-10,16 os dois lados, morph unico 0,51 na blow); sonda
esconder skin.face na media = olhos simetricos abertos,
sonda lid0 abre os dois mas assimetria fica = dono e a
pele (fill/rim do olho z127,6 a frente do olho z125,5)
deformada por ossos/morphs de contato cobrindo um olho.
Bloco final: remapeia secao inteira |x|>24 pra oval
convexa continua preenchendo abaixo do salto (alvo
46@1565 54@1575 61@1585 67@1595 73@1605, maximo nao sobe
80@1625, apara plato/testa) + bevel do canto + underside
sobe em curva + rim de pele do olho recua em z (elipse
simetrica). Variantes renderizadas Godot real: v1 so
remapeio e v2 dose1,0 (salto ficava), v3 dose0,8 e v4
dose1,0 (olho abre, terco inferior ainda fino), v6
dose1,2/bevel1,2/lift1,2/eye1,3 julgada (defaults
FACE_FORM10_*). xmax v6: 48@1560 54@1570 64@1580 67@1590
78@1600 79@1610 80@1620. Olho marrom px frente: media
direito w32->70, funda w21->58, retirada w25->67 os dois
simetricos, neutra igual. boca.fonte/anel intocados,
contato runtime. GLB b13f466a; gate A=0,22 rebake default
byte-identico cmp limpo e HF_FACE_FORM10=0 reproduz
a484f372 (ea80b31) cmp limpo. Diff>12: neutra frente
0,87% perfil 1,50% 3-4 1,17%, media frente 1,89% perfil
2,20%, funda frente 2,05% perfil 2,51%, retirada 2,31%,
raio-X 0,77%, opening 0,00%. Medidas funda 151,0 media
104,7 retirada 45,9 lateral 0,02 dobra 90/2,48 shaft_r
28,53, testes 7/7 FAILURES 0. Residual: placa palida do
perfil segue, disco/selo assimetrico funda frente, notch,
boca frente pequena/palida, pontos sob olho, franja reta,
buraco preto sob mandibula, olho direito ainda um pouco
menor pelo yaw da pose. Sem S25, 0.1 aberto.

FACE_FORM11 (2026-12-26 rosto-olho2 sobre 82f54f4, Lucas:
"rosto magro embaixo (mas melhorou), um olho maior que o
outro e buga apos penetracao fechando um dos olhos, meio
quadrado antes, formato bonito/convincente redondo/oval
sem canto"). Medido 82f54f4 (b13f466a) xmax(y) pele:
48@1560 54@1570 64@1580 67@1590 78@1600 80@1620 = salto
+11/10mm + terco inferior 60-84% da bochecha. Olho marrom
px frente: neutra 67x36/76x37, media 73x40/74x30, funda
77x38/69x27, retirada simetrica; sonda esconder skin.face
pos-drive = 93x40/93x39 simetrico, morphs unicos
(palpebra 0,51, bochecha_contato 0,85) = pele deformada
por contato cobrindo olho de baixo/fora (rim superior so,
variantes v2/v3, nao mudava altura). Bloco final: remapeia
secao |x|>24 pra oval convexa continua preenchendo terco
inferior (maximo nao sobe 80, testa apara, queixo centro
nao avanca/alarga) + bevel leve + pele ao redor do olho
recua em z em elipse larga simetrica mais forte embaixo/
fora. Variantes Godot real: v2 dose1,0/eye5,5 e v3
dose1,5/eye7/lid1,0 rim estreito rejeitadas (olho igual),
v4 dose1,25/eye7/lid0,25 julgada (defaults FACE_FORM11_*):
media 80x40/89x38, funda 79x38/83x34, xmax 54@1560
61@1570 68@1580 70@1590 77@1600 80@1620. boca.fonte/anel
intocados, contato runtime. GLB fffed9d6; gate A=0,22
rebake default byte-identico cmp limpo e HF_FACE_FORM11=0
reproduz b13f466a (82f54f4) cmp limpo. Diff>12: neutra
frente 0,51% perfil 0,82%, media frente 1,40% perfil
1,85%, funda frente 1,52% perfil 1,64%, retirada perfil
1,51%, raio-X 0,44%, opening 0,00%. Medidas funda 151,0
media 104,7 retirada 45,9 lateral 0,02 dobra 90/2,48
shaft_r 28,53, testes 7/7 FAILURES 0. Residual: placa
palida do perfil, disco/selo assimetrico funda frente,
notch, boca frente pequena/palida, pontos sob olho,
franja reta, buraco preto sob mandibula. Sem S25, 0.1
aberto.

FACE_FORM12 (2026-12-27 rosto-forma12 sobre 7884492, Lucas:
formato bonito/convincente, ganho alto). Defeito: placa
palida plana enorme no perfil/3-4 com canto vivo. Dono
medido 7884492 (fffed9d6): parede lateral x>70 plana
(x medio 77,3 std 2,4 mm, z 23..57 y1620-1640) e penhasco
no canto frente/lado zmax@|x| bochecha y1600-1620 =
114@50-60, 102@60-70, 62@70-80; secao XZ caixa de canto
vivo, nao oval. Bloco final fix_face_source_005hf.py
(antes da escrita do GLB): campo continuo, parede lateral
envolve pra frente em z (convexidade frente-tras, pico
z 52-88, some z>118/z<18, guarda eliptica do olho) + canto
frontal recua em |x| (z 72-130) + borda traseira recua
(z<48); xmax nao sobe (80,3, sem bochechuda), queixo centro
nao avanca/alarga, boca.fonte/anel/olho intocados, contato
runtime. Variantes Godot real: v1 dose12/pull4 sutil
rejeitada (perfil neutra diff 1,58%), v2 dose22/pull8
julgada (defaults FACE_FORM12_DOSE/PULL): placa vira banda
curva de bochecha, diff>12 neutra frente 0,40% perfil
2,80% 3-4 1,09%, media frente 0,75% perfil 4,77%, funda
frente 0,84% perfil 5,46%, retirada perfil 5,10%, raio-X
2,39%, opening 0,00%. GLB 59c2d50b; gate A=0,22 rebake
default byte-identico cmp limpo e HF_FACE_FORM12=0
reproduz fffed9d6 (7884492) cmp limpo. Medidas funda 151,0
media 104,7 retirada 45,9 lateral 0,02 dobra 90/2,48
shaft_r 28,53, testes 7/7 FAILURES 0. Residual: placa
menor mas segue no perfil alto, disco/selo assimetrico
funda frente, notch, boca frente pequena/palida sem blush
(rosto.blush COLOR_0 alpha 0 medido), pontos sob olho,
franja reta, buraco preto sob mandibula. Sem S25, 0.1
aberto.

FACE_BLUSH2 (2026-12-27 blush-boca sobre 5192345, Lucas:
formato bonito/convincente, blush + boca legivel). Dono
medido: placa rosto.blush COLOR_0 alpha 0 e campo oval
assado antes das rodadas de forma lavado (R-G 0,077).
Bloco final fix_face_source_005hf.py: campo oval analitico
nas posicoes finais no COLOR_0 skin.face.003 (centro
|x|34/y1613 rx19 ry11,5 dose 0,65, gate z frontal) +
campo labial na pele + skin.lips aprofundado (lip 0,45),
sem mover boca.fonte, geometria/morphs intocados, contato
runtime. Variantes: v2 dose 0,8 rx23 mancha larga no
perfil rejeitada; v3/final dose 0,65 julgada: blush oval
rosa legivel frente/3-4/media/funda como referencia,
diff>12 neutra frente 2,18% perfil 1,80%, media frente
3,02%, funda frente 2,84%, opening 0,00%. GLB b160d425;
gate A=0,22 rebake default byte-identico e
HF_FACE_BLUSH2=0 reproduz 59c2d50b (5192345) cmp limpo.
Medidas funda 151,0 media 104,7 retirada 45,9 lateral
0,02 dobra 90/2,48 shaft_r 28,53, testes 7/7 FAILURES 0.
Residual: placa palida perfil alto, disco/selo
assimetrico, notch, boca frente pequena, pontos sob
olho, franja reta, buraco sob mandibula. Sem S25, 0.1
aberto.

FACE_MOUTH3 (2026-12-27 boca-legivel sobre 565f2b3, Lucas:
blush/boca/formato bonito e convincente). Defeito base:
boca neutra de frente fenda branca minuscula entre os
blushes, sem labio legivel. Dono medido: boca.fonte
36x15mm intocada (mover/comprimir/recolorir quebra
mira/selo), labio de pele skin.lips so 8x5mm e campo
labial oval unico palido do FACE_BLUSH2 sem separar
labios/sulco. Bloco final fix_face_source_005hf.py:
dois montes labiais na pele skin.face.003/.004 (superior
y1591 +3,2mm, inferior y1580 +4,2mm, dose 1,0) com sulco
central y1586 recuado -1,4mm e escurecido no COLOR_0,
rosa labial no campo, gate z frontal, normais
recalculadas onde deslocou; selo/bochecha contato
runtime, queixo/olho/blush intocados. Variantes: dose
1,35 boca larga/vermelha e bico no perfil rejeitada;
dose 1,0 julgada: labios rosa legiveis neutra frente/3-4
e perfil, media/funda sem regressao de selo, diff>12
neutra frente 0,47% perfil 0,19% 3-4 0,44%, media frente
0,15%, funda frente 0,61%, retirada perfil 0,21%,
opening 0,00%. GLB 31cdb8f7; gate A=0,22 rebake default
byte-identico cmp limpo e HF_FACE_MOUTH3=0 reproduz
b160d425 (565f2b3) cmp limpo. Medidas funda 151,0 media
104,7 retirada 45,9 lateral 0,02 dobra 90/2,48 shaft_r
28,53, testes 7/7 FAILURES 0. Residual: placa palida
perfil, disco/selo assimetrico, notch, pontos sob olho,
franja reta, buraco sob mandibula. Sem S25, 0.1 aberto.

FACE_HAIRCOVER (2026-12-27 placa-perfil sobre c067eaa, Lucas:
selo centrado, formato bonito/convincente). Defeito base:
placa palida enorme no perfil/3-4 com orelha/blob palido e
buraco preto sob a mandibula; disco media/funda sem anel
labial. Doses runtime do selo (HASTE_DEEP 0,5/0,85/1,0,
SEAL_BOJO 0, SEC 0,95/1,05, EXT_UP 0 e combos) ganho sutil
ou disco fragmentado = teto da familia, nada entrou. Sondas
esconder: sem cabelo placa continua (skin.face.003) e
slab/buraco somem; sem skin.face.003 placa some, slab fica;
FORM12 dose 22->38 quase igual (leitura unshaded, nao
secao); lift da mecha baixa vira fio pendurado e shade
lateral sozinho sutil/sujo, rejeitados. Dono: mecha lateral
HAIRF prim0/2/3 atras da parede lateral. Bloco final
fix_face_source_005hf.py: campo continuo |x|55-140
y1520-1720 z-70..85 traz a mecha pra frente dz+42 dy-16
dx+6 (dose 30 parcial, 55 asa horizontal no perfil blow
rejeitada); rosto/olho/boca.fonte/queixo/franja intocados,
selo/bochecha contato runtime. Julgada: metade traseira da
placa coberta por cabelo no perfil neutra/media/funda/
retirada, orelha/blob e buraco somem, frente intacta,
diff>12 neutra frente 2,71% perfil 5,97% 3-4 3,64%, media
perfil 10,37%, funda perfil 10,06%, retirada perfil 10,10%,
xray perfil 6,18%, opening 0,00%. GLB 8ed85d91; gate A=0,22
rebake default byte-identico cmp limpo e
HF_FACE_HAIRCOVER=0 reproduz 31cdb8f7 (c067eaa). Medidas
funda 151,0 media 104,7 retirada 45,9 lateral 0,02 dobra
90/2,48 shaft_r 28,53, testes 7/7 FAILURES 0. Residual:
placa frontal do perfil menor mas presente, disco sem anel
labial, aba pontuda, pontos sob olho, franja reta, boca
repouso pequena. Sem S25, 0.1 aberto, nao perfeito.

FACE_FRINGE_CONFORM (2026-12-27 franja-placa sobre 703cf3d,
Lucas: placa perfil, formato bonito/convincente). Defeito
base: franja em blocos/dentes com triangulos de testa
expostos e sobrancelha flutuando, capacete no perfil.
Medido na fonte (8ed85d91): borda franja prim0 y1657-1672
(sobrancelha y1654-1661, olho topo y1649) mas z125-152,
prateleira 25-34 mm a frente da testa (pele z118 y1660);
dentes x+-36 y1656, vaos x+-24-30 y1670-75. Conform z
sozinho (dose 0,45/0,70/0,95, dz ate -24 mm) ganho sutil
rejeitado. Bloco final fix_face_source_005hf.py: conforma
casca frontal a testa (alvo pele(y)+10, dose 0,7, dz
-17,7 mm, 1439 verts) + fecha vaos descendo faixa da
borda gap16 (gap10 parcial) ate arco continuo; olho/
sobrancelha visiveis, pele/boca.fonte/queixo/contato
runtime intocados. Julgada: triangulos de testa fechados
frente/3-4/media/funda, franja continua e mais perto da
testa no perfil, diff>12 neutra frente 2,11% perfil 1,90%
3-4 2,15%, media frente 2,61% perfil 2,60%, funda frente
2,56% perfil 2,63%, retirada 2,55%, xray 1,61%, opening
0,00%. GLB a0f15d8f; gate A=0,22 rebake default
byte-identico cmp limpo e HF_FACE_FRINGE_CONFORM=0
reproduz 8ed85d91 (703cf3d). Medidas funda 151,0 media
104,7 retirada 45,9 lateral 0,02 dobra 90/2,48 shaft_r
28,53, testes 7/7 FAILURES 0. Residual: placa frontal
perfil, disco sem anel, aba pontuda, pontos sob olho,
boca repouso pequena, slab menor sob mandibula. Sem
S25, 0.1 aberto, nao perfeito.

FACE_FRINGE_ARC3 (2026-12-27 franja-forma2 sobre 10bf7c4,
Lucas: franja, formato bonito/convincente). Defeito base:
franja reta rombuda tipo capacete, faixa alta de testa
palida entre borda e sobrancelha flutuando; referencia
franja mais baixa em arco, testa curta. Medido na fonte
(a0f15d8f): borda prim0 y1651-1662 reta |x|<70, z125-135
centro sobre pele z118 y1660; sobrancelha y1654-1661,
olho topo y1649. Bloco final fix_face_source_005hf.py:
baixa faixa da borda em arco continuo (centro mais,
pontas leves x+-36, laterais sobem, lower14) com taper
pra cima + conforma excesso z a pele(y)+6 (conform
0,5, dz -5,8 mm); olho visivel/simetrico, pele/olho/
sobrancelha/boca.fonte/queixo/contato runtime
intocados. Variantes Godot real: v1 lower9/conform0,35
sutil rejeitada, v3 lower19/conform0,65 cobre topo do
olho/pesada rejeitada, v2 julgada. Diff>12: neutra
frente 1,95% perfil 1,12% 3-4 1,81%, media frente
3,31% perfil 1,35%, funda frente 3,18% perfil 1,31%,
retirada 1,35%, raio-X 0,62%, opening 0,00%. GLB
558dca49; gate A=0,22 rebake default byte-identico cmp
limpo e HF_FACE_FRINGE_ARC3=0 reproduz a0f15d8f
(10bf7c4). Medidas funda 151,0 media 104,7 retirada
45,9 lateral 0,02 dobra 90/2,48 shaft_r 28,53, testes
7/7 FAILURES 0. Residual: placa frontal perfil, disco
sem anel labial, aba pontuda, pontos sob olho, boca
repouso pequena, slab menor sob mandibula, franja
ainda com dentes leves. Sem S25, 0.1 aberto, nao
perfeito.

FACE_FRINGE_STRAND2 (2026-12-27 franja-forma3 sobre 869c346,
Lucas: franja, formato bonito/convincente). Defeito base:
franja capacete rombuda com dentes leves, mechas laterais
em massa larga; referencia mechas pontudas e laterais
estreitas. Medido 869c346 (558dca49): borda prim0
y1640-1656 z125-130, massa lateral ate |x|188, mechas
prim2/3 x49-114. Bloco final fix_face_source_005hf.py:
entalhes x+-18/+-54 sobem notch10, pontas 0/+-36 descem
tip5 sem cobrir olho, taper lateral side14 recolhe massa
baixa; pele/olho/boca.fonte/queixo/contato intocados.
Variantes: v1 6/3/8 sutil, v3 14/7/20 pontas espinhosas
rejeitadas, v2 julgada. Diff>12 neutra frente 6,73%
perfil 5,15% 3-4 5,77%, media frente 7,20%, funda
frente 7,00%, retirada 4,92%, raio-X 1,82%, opening
0,00%. GLB f54a74fe; gate A=0,22 rebake default
byte-identico e HF_FACE_FRINGE_STRAND2=0 reproduz
558dca49 (869c346). Medidas funda 151,0 media 104,7
retirada 45,9 lateral 0,02 dobra 90/2,48 shaft_r
28,53, testes 7/7 FAILURES 0. Residual: placa frontal
perfil, disco sem anel labial, aba pontuda, pontos sob
olho, boca repouso pequena, slab sob mandibula. Sem
S25, 0.1 aberto, nao perfeito.

FACE_FRINGE_LIFT (2026-12-27 rosto-forma13 sobre 03b5c97,
Lucas: franja, formato bonito/convincente). Defeito base:
franja pesada reta cobrindo sobrancelha/topo do olho, placa
perfil, disco media/funda, boca pequena. Variantes placa
FACE_FORM13 rejeitadas (quase iguais). Medido 03b5c97
(f54a74fe): borda franja y1640-1656 sobre olho y1628-1649
e brow y1654-1661. Bloco final: borda sobe arco lift12
centro, laterais menos; pele/olho/boca.fonte intocados.
Variantes: 8 sutil, 17 testa larga rejeitadas, 12 julgada:
brow/testa legiveis, olho simetrico. Diff>12 neutra frente
1,79% perfil 0,95% 3-4 1,64%, media frente 2,92%, funda
frente 2,83%, retirada 0,89%, raio-X 0,32%, opening 0,00%.
GLB a9320e9f; gate A=0,22 rebake default byte-identico e
HF_FACE_FRINGE_LIFT=0 reproduz f54a74fe (03b5c97). Medidas
funda 151,0 media 104,7 retirada 45,9 lateral 0,02 dobra
90/2,48 shaft_r 28,53, testes 7/7 FAILURES 0. Residual:
placa perfil, disco sem anel, pontos sob olho, boca
pequena, slab sob mandibula. Sem S25, 0.1 aberto.

**FACE_FRINGE_SWEEP (2026-12-27 franja-forma4 sobre
dc47d17):** borda da franja em dentes zigzag amplitude
~15 mm (pontas y1645 x+-35, entalhes y1658-62) e mechas
laterais slab x49-100. Bloco final remapeia a borda pra
onda continua amplitude ~6 mm + varredura leve + taper
das mechas; dose 0,6 ainda dentes e 1,4 capacete reto
rejeitadas, 1,0 julgada. GLB 3397ccb8; rebake A=0,22
byte-identico, HF_FACE_FRINGE_SWEEP=0 reproduz a9320e9f
(dc47d17). Medidas funda 151,0 media 104,7 retirada
45,9 lateral 0,02 dobra 90/2,48 shaft_r 28,53, testes
7/7 FAILURES 0. Residual: placa perfil, disco sem anel,
pontos sob olho, boca pequena, slab sob mandibula.
Sem S25, 0.1 aberto.

**FACE_HAIR_NARROW (2026-12-27 franja-forma5 sobre
616a3d8):** franja capacete reta (borda y1652-1659 em
|x|<70) e massa lateral do cabelo em fitas largas
(prim0 |x|174 em y1540, 145 em y1580, cabeca |x|80).
Canais em z na franja (GROOVE 0,35-1,4) abrem triangulos
de testa -- casca ~7 mm sobre a pele -- e diagonal da
borda (DIAG 0,7-1,4) le sutil com entalhe: renderizados
e rejeitados. Bloco final recolhe a massa lateral prim0
|x|>90 pra junto da cabeca (progressivo, mais forte
embaixo, dx_max 31,9 mm, xmax 174->143); dose 0,6
parcial e 1,4 comprimida rejeitadas, 1,0 julgada: cabelo
estreito emoldurando, slab do perfil menor, olho
simetrico/franja/pele/boca.fonte intocados. Diff>12
neutra frente 4,19% perfil 3,45% 3-4 4,05%, media frente
4,11% perfil 2,89%, funda frente 4,11% perfil 2,92%,
retirada 2,90%, xray 1,37%, opening 0,00%. GLB
b3776673; rebake A=0,22 byte-identico cmp limpo,
HF_FACE_HAIR_NARROW=0 reproduz 3397ccb8 (616a3d8).
Medidas funda 151,0 media 104,7 retirada 45,9 lateral
0,02 dobra 90/2,48 shaft_r 28,53, testes 7/7 FAILURES 0.
Residual: franja reta, placa perfil, disco sem anel,
pontos sob olho, boca pequena. Sem S25, 0.1 aberto.

**FACE_HAIR_TIP (2026-12-27 cabelo-forma6 sobre 86989ba):**
massa inferior do cabelo em fitas largas/longas abaixo da
mandibula (prim0 xmax 136-143 em y1460-1580 contra cabeca
|x|80, fundo y1467, 78 mm abaixo do queixo). Bloco final
sobe o fundo progressivo pra fora (dy_max 52 mm), recolhe
|x| so abaixo de y1580 (dx_max 18,5) e recua z da mecha
frontal baixa; franja/olho/pele/boca.fonte/queixo intocados,
contato runtime. Dose 0,7 parcial e 1,3 curta/bloco
rejeitadas, 1,0 julgada: fitas longas somem frente/3-4,
cabelo termina na mandibula, slab do perfil menor. Diff>12
neutra frente 3,68% perfil 4,91% 3-4 4,11%, media frente
2,24% perfil 4,74%, funda frente 2,38% perfil 4,72%,
retirada 5,01%, xray 2,66%, opening 0,00%. GLB 123d289c;
rebake A=0,22 byte-identico cmp limpo,
HF_FACE_HAIR_TIP=0 reproduz b3776673 (86989ba) cmp limpo.
Medidas funda 151,0 media 104,7 retirada 45,9 lateral 0,02
dobra 90/2,48 shaft_r 28,53, testes 7/7 FAILURES 0.
Residual: franja reta, placa perfil, disco sem anel,
pontos sob olho, boca pequena. Sem S25, 0.1 aberto.

**FACE_HAIR_EDGE (2026-12-27 cabelo-forma7 sobre 1cc19fc):**
placa palida plana no perfil/3-4 com borda de cabelo quase
vertical e orelha/blob palido sob a mecha; referencia mecha
lateral diagonal cobrindo tempora/orelha. Medido 1cc19fc
(123d289c): pele lateral |x|>55 y1580-1660 z8..108 xmax80,
cabelo prim0 lateral so alcanca z61-64 em y1580-1620,
mechas prim2/3 z0-28 embaixo. Bloco final avanca a borda
frontal da mecha (prim0 z15..75 dz_max 30, ponta dy-10;
prim2/3 dz_max 22), franja/olho/pele/boca.fonte/queixo
intocados, contato runtime. Dose 0,7 parcial e 1,3 asa na
retirada rejeitadas, 1,0 julgada: placa traseira/orelha
cobertas, borda diagonal, olho simetrico. Diff>12 neutra
frente 2,13% perfil 7,16% 3-4 2,38%, media frente 3,20%
perfil 7,70%, funda frente 3,12% perfil 7,58%, retirada
7,78%, xray 3,57%, opening 0,00%. GLB 3192cc14; rebake
A=0,22 byte-identico cmp limpo, HF_FACE_HAIR_EDGE=0
reproduz 123d289c (1cc19fc) cmp limpo. Medidas funda
151,0 media 104,7 retirada 45,9 lateral 0,02 dobra
90/2,48 shaft_r 28,53, testes 7/7 FAILURES 0. Residual:
franja reta, placa frontal do perfil, disco sem anel,
pontos sob olho, boca pequena. Sem S25, 0.1 aberto.

**FACE_FRINGE_STRAND3 (2026-12-27 cabelo-placa sobre
0ae4864):** franja reta rombuda tipo capacete (borda
y1652-1658 reta em |x|<75, z116-127, sobrancelha
y1654-1661) e placa frontal do perfil; referencia franja
em mechas com ponta central. LIFT/SWEEP achataram as
pontas pra onda ~6 mm. Variantes FACE_HAIR_BACK
0,7/1,0/1,3 renderizadas e rejeitadas (massa traseira
oculta, diff perfil ~0-0,2%). Bloco final curva a borda
em amplitude suave (ponta central -13, entalhes x+-32
+5, pontas laterais x+-58 -5, dz de cobertura no
entalhe/centro, taper pra cima), sem canal em z (teto:
abre testa), olho visivel/simetrico, pele/boca.fonte/
queixo intocados, contato runtime. Dose 0,7 menor e
entalhe +9 com triangulo branco de testa rejeitados;
1,0 julgada: ponta central legivel neutra/3-4/media/
funda sem triangulo. Diff>12 neutra frente 1,73%
perfil 0,65% 3-4 1,45%, media frente 2,83% perfil
0,96%, funda frente 2,65% perfil 0,88%, retirada
1,13%, xray 0,44%, opening 0,00%. GLB f76891f3;
rebake A=0,22 byte-identico cmp limpo,
HF_FACE_FRINGE_STRAND3=0 reproduz 3192cc14 (0ae4864)
cmp limpo. Medidas funda 151,0 media 104,7 retirada
45,9 lateral 0,02 dobra 90/2,48 shaft_r 28,53, testes
7/7 FAILURES 0. Residual: placa frontal do perfil,
disco sem anel labial, pontos sob olho, boca repouso
pequena. Sem S25, 0.1 aberto.

**FACE_HAIR_DIAGONAL (2026-12-27 placa-forma8 sobre
2f54315):** placa frontal do perfil parede palida
vertical testa->bochecha->mandibula, slab inferior
retangular contra borda de cabelo quase vertical
(cabelo prim0 lateral z90-94 em y1580-1640; parede
x>65 normal |x| 0,85-0,88). Variantes
FACE_PROFILE_JAWOVAL 0,7/1,0/1,3 (bordas da parede
recolhem em |x| + fundo lateral sobe) renderizadas e
rejeitadas: quase iguais, perfil 0,61-0,95%, placa
segue. Bloco final avanca so a faixa inferior da
borda da mecha em diagonal (pico y1560-1610, dz_max
16,8 dose 0,7, ponta dy-6,3; prim2/3 dz 6,7), some
no topo/franja; pele/olho/boca.fonte/queixo
intocados, contato runtime. Dose 1,0/1,3 cobrem o
olho no perfil media/funda e viram massa/asa,
rejeitadas; 0,7 julgada: placa/slab cobertos em
diagonal neutra/media/funda/retirada, olho visivel,
frente intacta. Diff>12 neutra frente 1,61% perfil
4,31% 3-4 1,79%, media frente 1,96% perfil 4,06%,
funda frente 1,95% perfil 4,05%, retirada 4,07%,
xray 1,51%, opening 0,00%. GLB 08436ac1; rebake
A=0,22 byte-identico cmp limpo,
HF_FACE_HAIR_DIAGONAL=0 reproduz f76891f3 (2f54315)
cmp limpo. Medidas funda 151,0 media 104,7 retirada
45,9 lateral 0,02 dobra 90/2,48 shaft_r 28,53, testes
7/7 FAILURES 0. Residual: placa frontal menor, disco
sem anel labial, pontos sob olho, boca repouso
pequena, borda inferior da mecha horizontal no blow.
Sem S25, 0.1 aberto.

**FACE_HAIR_STRAND_EDGE (2026-12-27 placa-forma9 sobre
5d1e94a):** borda inferior da mecha horizontal no blow
perfil -- asa/prateleira preta reta sobre bochecha/
mandibula, ponta rombuda pra frente (cabelo prim0
lateral |x|>50 fundo ymin 1519-1558 quase constante
em z20..120, zmax 105-108 em y1520-1640; prim2/3
fundo y1565). Mecanismo novo, nao avancar/recuar a
borda (tetos HAIR_EDGE/DIAGONAL): entalhes ao longo
de z na faixa inferior, vales sobem dy_max 24,0 dose
1,0 e recuam dz-7, pontas em z~45/80/112 ficam baixas
cobrindo o slab, some acima de y1645; pele/olho/
boca.fonte/queixo intocados, contato runtime. Doses
0,7 (sutil) e 1,3 (pontas espinhosas) renderizadas e
rejeitadas; 1,0 julgada: prateleira quebrada em
pontas de mecha media/funda/retirada/neutra perfil,
olho visivel/simetrico, frente intacta, peca dentro
invisivel na vista comum e curvando so no raio-X.
Diff>12 neutra frente 1,60% perfil 3,77% 3-4 2,14%,
media frente 1,32% perfil 4,91%, funda frente 1,33%
perfil 4,91%, retirada 4,89%, xray 1,87%, opening
0,00%. GLB fe26c12c; rebake A=0,22 byte-identico cmp
limpo, HF_FACE_HAIR_STRAND_EDGE=0 reproduz 08436ac1
(5d1e94a) cmp limpo. Medidas funda 151,0 media 104,7
(t1,17) retirada 45,9 lateral 0,02 dobra 90/2,48
shaft_r 28,53, 29,8 fora aceito, testes 7/7
FAILURES 0. Residual: placa frontal menor, disco sem
anel labial, pontos sob olho, boca repouso pequena.
Sem S25, 0.1 aberto.

**FACE_DEFAULT_FEATURES (2026-12-27 rosto-default2 sobre
7a6a6d1):** rosto estranho por default -- mancha branca
vertical do nariz e triangulo branco na boca na neutra.
Dono provado por hidesurf pos-drive (sem face_nose some a
mancha; sem skin.lips some o triangulo; teeth/mouth/
tongue/bolsa/anel nao). Causa medida fe26c12c: prims
rosto.face_nose/_tip (34+26 verts z131-138) e skin.lips
legado da cabeca (656 verts 8x5mm z114-120) sem COLOR_0
com vertex_color_use_as_albedo no runtime = branco puro.
COLOR_0 assado nas tres prims (nariz pele->ponta rosa,
legado rosa labial), geometria/morphs/boca.fonte/selo
runtime intocados. Doses 0,7 sutil e 1,3 faixa vermelha
rejeitadas; 1,0 julgada: nariz rosa/pele legivel neutra
frente/3-4/media/funda, sem regressao. Diff>12 neutra
frente 0,12% perfil 0,04% 3-4 0,12%, media frente
0,07%, funda frente 0,10%, opening 0,00%. Triangulo da
boca segue (face interior da boca.fonte; recolorir =
teto). GLB d56a03d6; rebake A=0,22 byte-identico cmp
limpo, HF_FACE_DEFAULT_FEATURES=0 reproduz fe26c12c
(7a6a6d1) cmp limpo. Medidas funda 151,0 media 104,7
(t1,17) retirada 45,9 lateral 0,02 dobra 90/2,48
shaft_r 28,63 jitter, ciclos skin.face.003 mean
0,105/max 5,2mm sem acumulo, testes 7/7 FAILURES 0.
Residual: triangulo boca, blush largo, queixo fraco,
placa do perfil, disco sem anel, pontos sob olho.
Sem S25, 0.1 aberto.

**FACE_BLUSH3 (2026-12-27 rosto-default3 sobre 0e8209a):**
rosto estranho por default -- dois circulos rosa isolados
e baixos nas bochechas (palhaco/mascara) contra a faixa
difusa alta da referencia. Dono medido: pilha de campos
assados (BLUSH_OVAL dose 0,9 + BLUSH2 + FACE_BLUSH2);
mexer so no FACE_BLUSH2 via env deu diff neutra frente
0,014% (quase igual, rejeitado). Bloco final neutraliza a
saturacao rosa acumulada na zona da bochecha preservando
luminancia (alvo R-G pele 0,055) e reaplica um campo unico
em faixa difusa alta (centro |x|28/y1622 rx26 ry10 dose
0,55; 0,45 lavado e 0,65 forte renderizados e rejeitados),
gate z frontal sem pintar a placa do perfil. Boca/nariz/
olho/queixo/geometria/morphs intocados, contato runtime.
Diff>12 neutra frente 1,18% perfil 1,13% 3-4 1,31%, media
frente 1,54%, funda frente 1,61%, retirada 0,60%, xray
0,33%, opening 0,00%. GLB 5b617c8a; rebake A=0,22
byte-identico cmp limpo e HF_FACE_BLUSH3=0 reproduz
d56a03d6 (0e8209a) cmp limpo. Medidas funda 151,0 media
104,7 (t1,17) retirada 45,9 lateral 0,02 dobra 90/2,48
shaft_r funda 28,63 jitter, ciclos skin.face.003 mean
0,105/max 5,2mm sem acumulo, testes 7/7 FAILURES 0.
Residual: triangulo boca, nariz barra, queixo fraco,
placa do perfil, disco sem anel, pontos sob olho.
Sem S25, 0.1 aberto.

**FACE_JAW_TUCK (2026-12-27 rosto-default4 sobre 63a4b48):**
rosto estranho por default, residual queixo/mandibula --
fragmentos pretos/cinza sob a mandibula no perfil neutra/
media/funda/retirada e laterais de frente, queixo z124
contra boca z142. Dono hidesurf pos-drive: sem
skin.face.004 (726 verts) fragmentos somem nas 4 fases =
casca sobreposta vazando. Bloco final recolhe a .004 pra
dentro (x*0,82, z rumo a 35, y+10) + pad central de queixo
+6mm na .003 sem alargar lados (chin0 so tuck e chin10
renderizados; 6 julgada). Runtime na mesma rodada: saliva
deixa de ser escondida pelo _retire_mouth_standins (peca
seca/sem fio -- Lucas pediu molhada + fios de baba apos
remocao; gloss alpha por canal saliva, ponte/gota/pescoco
visiveis no loop ciclos 2/5) e raio-X cordao 9->5,5mm
raio, alfa 0,8, extensao 35mm ate a boca, veu canal
0,20->0,10 (cordao grosso desconectado nao lia igual ao
exemplo). Diff>12 neutra perfil 0,54%, media/funda/
retirada ~1,4-1,6%, xray 8,29%, opening 0,00%. GLB
12e61cb1; rebake A=0,22 byte-identico cmp limpo e
HF_FACE_JAW_TUCK=0 reproduz 5b617c8a (63a4b48) cmp limpo.
Medidas funda 151,0 media 104,7 (t1,17) retirada 45,9
lateral 0,02 dobra 90/2,48 shaft_r 28,63 jitter, ciclos
skin.face.003 mean 0,106/max 5,1mm sem acumulo, testes
7/7 FAILURES 0. Residual: triangulo boca, nariz barra,
placa do perfil, disco sem anel, pontos sob olho, gloss
molhado ainda discreto no perfil, cordao X segue desenho
esquematico nao a peca. Sem S25, 0.1 aberto.

**FACE_ZERO (2026-12-27, Lucas: "O rosto ta muito destruído...
talvez ate fazer o rosto do 0 com todas as melhorias"):**
auditoria provou a pele prim0 fragmentada em milhares de
cascas pelas doses empilhadas (fonte tinha superficie
continua). Bloco final substitui a pele por superficie unica
de aneis suaves (6.912 verts, 13.632 tris, 1 componente),
curta/redonda (largura max 156mm, queixo y1540, bochecha
y1620), nariz/labio/queixo/maca/orbita como bojos suaves,
blush/labio/nariz em COLOR_0; placas lips/skin.004/nariz/
blush removidas (15->9 prims), olho/palpebra/boca/canal
preservados e reassentados. Morphs refeitos como campos
suaves (bochecha/sorriso/boca_abre/boca_haste), pesos so
cabeca+mandibula. Variantes varA (boca/nariz sumidos, oval
estreito) e varB (boca pequena) renderizadas; final boca/
nariz legiveis sem amassado/placa/degrau. GLB 13841e86;
rebake A=0,22 byte-identico cmp limpo e HF_FACE_ZERO=0
reproduz 12e61cb1 (998768e) cmp limpo -- gate dois sentidos.
Mesma rodada: funda 99,8mm (Lucas: "Pode ser uns 100 mm a
funda"), media 93,7 retirada 41,1 proporcionais, lateral
0,02, ciclos c2/c5 diff ~2% sem acumulo, opening diff
0,00%, testes 7/7 FAILURES 0. Residual: boca de repouso
pequena, nariz fraco de frente, disco sem anel labial
completo, franja capacete, olho bravo/semicerrado, queixo
fraco no perfil. Sem S25, 0.1 aberto.

**FACE_ZERO2+THIN (2026-12-27, Lucas: "Melhorou muito mas o
rosto ta meio gordinho demais agora" + "o penis pode entrar
no maximo 90mm"):** feicoes legiveis na superficie unica
(dois labios+linha, nariz ponte/ponta/narina, queixo, blush
suave, sobrancelha sobe por dentro) e afinamento bochecha/
terco inferior FACE_ZERO_THIN=0,22 (variantes 0,10/0,16
sutis, 0,22 julgada; testa preservada, sem voltar magro/
quadrado). Funda 89,8 media 84,3 retirada 37,0; limiar de
esconder bolas 90->70mm (saco lia massa marrom na media/
funda rasa). GLB 19543a66; rebake A=0,22 byte-identico cmp
limpo e HF_FACE_ZERO2=0 HF_FACE_ZERO_THIN=0 reproduz
13841e86 (b46408c) cmp limpo -- gate dois sentidos. Ciclos
c2/c5 diff 0,3-1,4%, opening diff 0,00%, testes 7/7.
Residual: ponto branco na boca, nariz fraco/mustache leve,
olho ainda bravo, franja capacete, raiz em abas no perfil,
disco sem anel completo. Sem S25, 0.1 aberto.

**FACE_ZERO3 (2026-12-27):** residual da FACE_ZERO2 atacado na
fonte: ponto branco da boca era o labio fonte protrui 6mm da
superficie limpa (sonda hide=boca/skin.lips some, teeth nao) --
frente da boca.fonte recua 6mm, cor rosa mais fundo, specular
do skin.lips morto; sobrancelha/cilio arco suave (dose forte
2,5 virou linha brava, rejeitada); nariz narina/ponta mais
leve (mustache); peso mandibula 0,55->0,35 e degrau de largura
y1605/1620 suavizado (prateleira bochecha). GLB 08acaa4a;
rebake A=0,22 byte-identico cmp limpo e HF_FACE_ZERO3=0
reproduz 19543a66 (2a5529d) cmp limpo -- gate dois sentidos.
Funda 89,9 media 84,4 retirada 37,1 lateral 0,14; ciclos
c2/c5 diff 1,4-1,8% sem acumulo; testes 7/7 FAILURES 0.
Residual: olho ainda bravo/semicerrado, franja capacete,
disco sem anel completo, raiz em abas perfil. Sem S25, 0.1
aberto.

**FACE_ZERO4 + SALIVA_SHELL (2026-12-27 sobre `c27d65f`, GLB
`08acaa4a`):** reaplicacao limpa sem duplicar o que `c27d65f`
ja integrou (`boca.fonte` recuo/tint, specular `skin.lips`,
suavizacao prateleira bochecha, peso mandibula `0,35`, cilio e
dentes/mouth). Sob flag `HF_FACE_ZERO4` (default `1`; `=0`
reproduz `08acaa4a` byte-identico) + `pose_stage_core.gd`:
- sobrancelha `m7 p8`: `c27d65f` aprofundou queda externa para
  `-11,03 mm`; ponta externa (`|X| 30..56 mm`) sobe `+6,00 mm`
  -> queda `-5,03 mm` (preserva arco interno);
- nariz / mustache: `_no149` largo marrom ainda presente em
  `c27d65f` trocado por micro-narinas (`|X|=4,2 mm, Y=1607,5 mm`;
  zona `|X| 7..12, Y 1600..1608` RGB `[0,915,0,738,0,702]` ->
  `[0,985,0,835,0,801]`);
- relevo na superficie unica: ponta nariz `140,31->144,05 mm`
  (`+3,74`), labio inf `+2,52`, fenda `-1,19`, queixo `+2,19`;
- `SALIVA_SHELL` (`pose_stage_core.gd`): limiar morto
  `depth > 0.090` (nunca armava sob cap `89,9 mm`) corrigido
  para `depth > 0.060` + `SALIVA_SHELL_THICK` default `0,0022 m`
  (era `0,0014 m`).
GLB `5d8e0f4786677b4c7b9b1208333cb937`; gate dois sentidos OK:
`HF_FACE_ZERO4=0` reproduz `08acaa4a` (`cmp` limpo) e `=1`
rebake duplo identico (`cmp` limpo). Medidas preservadas
(`internal_anatomy_test`: `90 mm, lateral 0 mm`); testes
SceneTree 7/7 `FAILURES 0`, `0 SCRIPT ERROR`. Residual honesto:
franja capacete, disco sem anel labial completo, folha explicita
real nao renderizada aqui (Muse/Lucas julgam no PC), sem S25.

**FACE_ZERO5 local sobre Gemini 561a407 (2026-12-27):** patch/zip
do Gemini conferem byte a byte (4 arquivos) e aplicam limpo sobre
c27d65f; na folha real o ganho facial dele sozinho foi sutil
(neutro frente diff>12 0,04%, perfil 0,21% -- nariz/labio/queixo
um pouco mais legiveis no perfil), mas a correcao SALIVA_SHELL e
real (limiar 0,090 nunca armava sob funda 89,9; 0,060 + espessura
2,2mm). Lucas: "quero melhoria no rosto em si". FACE_ZERO5 local:
terco inferior retangular/prateleira afina em curva continua
(larguras y1550..1620 -4..-10mm, testa intacta), franja capacete
vira mechas com entalhes, mechas laterais afunilam, sobrancelha/
cilio internos sobem. Variantes so franja 0,6/1,0/1,4 quase
iguais rejeitadas; forma julgada. GLB 5d19107e; gate dois sentidos
cmp limpo (HF_FACE_ZERO5=0 reproduz GLB Gemini 5d8e0f47;
HF_FACE_ZERO4=0+ZERO5=0 reproduz c27d65f 08acaa4a). Folha base x
Gemini x combo: neutro frente diff 1,13%, 3/4 1,03%, media 0,50%,
funda 0,49%, retirada perfil baba 0,61%, xray 0,28%; funda 89,9
media 84,4 retirada 37,1 lateral 0,14; ciclos c2/c5 diff
0,31/0,80% sem acumulo; testes 7/7 FAILURES 0. Residual: olho
ainda bravo/semicerrado, franja ainda pesada, disco sem anel
completo, raiz em abas perfil. Sem S25, 0.1 aberto.

**FACE_ZERO6 + oval Gemini renomeado (2026-12-27 sobre
9b2cb05):** Lucas "quero melhoria no rosto em si". Patch novo
do Gemini 2037255 (FACE_ZERO5 dele sobre c27d65f, sem empilhar
561a407; patch=zip byte a byte nos 3 arquivos) colide de nome
com FACE_ZERO5 local e duplica nariz/labio/queixo/franja ja
integrados (ZERO4/ZERO5 local + SALIVA_SHELL preservada);
ganho unico real dele = oval suave anti-degrau y1590-1620 e
pico interno da sobrancelha mais calmo, integrados renomeados
dentro de HF_FACE_ZERO6 (default 1,4; =0 reproduz 9b2cb05
5d19107e cmp limpo). ZERO6 local: boca legivel de frente
(relevo labio/fenda + cor estreita/forte), blush deixa de ser
mascara rosa larga (sobe, afasta, enfraquece), sombra lateral
do nariz, queixo presente, franja menos capacete. Variantes
0/0,6/1,0/1,4 renderizadas; 0,6 sutil, 1,4 julgada sem virar
palhaco. GLB 2af3196e; gate dois sentidos cmp limpo (default
rebake = final; ZERO6=0 = 5d19107e). Funda 89,9 media 84,4
retirada 37,1 lateral 0,14; ciclos c2/c5 diff 2,0/2,2% sem
acumulo; testes 7/7 FAILURES 0, 0 SCRIPT ERROR. Residual:
olho ainda bravo/semicerrado, franja pesada, disco sem anel
completo, raiz em abas perfil. Sem S25, 0.1 aberto.

**BUTT_ROUND + FACE_ZERO7 (2026-12-27 sobre a8c63f8):**
Lucas "arrume as nadegas" + rosto em si desenho alvo.
Nadegas: plato posterior longo y960-1120 zmin ~-190
(prateleira/quadrado perfil, sulco fraco embaixo) --
ombros 880/1085 recuam 10/14mm, pico 965 avanca 6mm,
bandas partem lateral 4mm, sulco |x|<20 fora, frente
intacta, sem cratera. Doses 0,7/1,0/1,4 renderizadas
tras/perfil/3-4 base+opening; 1,4 julgada (domo unico
perfil, opening pico legivel, maos ligadas sem garra).
Rosto ZERO7: terco inferior comprime 14% abaixo da boca
ancorada, boca menor, sobrancelha interna +3,2mm, ponta
central franja +7mm. GLB 59937d08; gate dois sentidos
cmp limpo (default=final; BUTT_ROUND=0+ZERO7=0 reproduz
a8c63f8 2af3196e). Funda 89,9 media 84,4 retirada 37,1
lateral 0,14; ciclos c2/c5 diff 1,1%; testes 7/7
FAILURES 0. Residual: sulco inferior ainda fraco,
perfil base com degrau alto, olho bravo, franja pesada,
disco sem anel. Sem S25, 0.1 aberto.

**BUTT_CREASE2 + peca original (2026-12-27 sobre af5842b):**
Lucas "arrume as nadegas" residual sulco fraco/degrau alto:
banda zmin salto 62mm em 840-880 e 38mm em 1120-1160;
suaviza transicoes dose 2,0 (0,7/1,0/1,4 menores na folha,
diff perfil 0,98% tras 1,13% opening perfil 1,18%).
GLB 6d1f30d5 gate cmp dois sentidos (default=final;
BUTT_CREASE2=0 reproduz af5842b 59937d08). Lucas 15:17:
peca diminuindo ao penetrar nao pode -- removida escala
oral x0,87/x0,77, glande 0,975/0,93 e afinamento selo/
interno; entrada maxima 110 (funda 109,6 media 95,3
retirada 41,9, shaft_r 35,1 original vs 28,6 antes).
Residual: selo/disco e aba da raiz com peca original,
olho bravo, franja pesada. Sem S25, 0.1 aberto.

**SALIVA_SHELL original (2026-12-27 sobre ac74b23):** peca tamanho
original shaft_r 35,1, entrada maxima 110 (funda 109,6 media 95,3
retirada 41,9). Camada de baba alfa 0,60/piso 0,30/2,2mm lia tubo
cinza solido na retirada; variantes shell0/A 0,18/0,05/1,2mm/B
0,28/0,10/1,6mm renderizadas, B julgada (camada translucida legivel
sem lavar a cor original). GLB intocado 6d1f30d5, gate rebake A=0,22
cmp limpo; ciclos c2/c5 diff 1,1/1,2%; testes 7/7 FAILURES 0.
Residual: aba raiz frontal, disco sem anel completo, olho bravo,
franja pesada, sulco inferior fraco. Sem S25, 0.1 aberto.

**FACE_ZERO8 (2026-12-27 sobre d490bc7):** olho bravo/franja
pesada residuais; sobrancelha interna/externa sobem em arco
calmo, cilio interno sobe, borda da franja sobe com entalhes
fundos, mecha lateral afunila, dose 1,4 (0,6 sutil na folha).
GLB a3ed2310, gate dois sentidos cmp limpo (default=final;
HF_FACE_ZERO8=0 reproduz d490bc7 6d1f30d5). Peca original
shaft_r 35,1, entrada max 110: funda 109,6 media 95,3
retirada 41,9 lateral 0,17; opening diff 0,00%; testes 7/7
FAILURES 0. Sondas selo: SEC_DOME=0/ROOT_GATHER=0/
ROOT_STRETCH=1, EXT_SIDE/UP menores e BALL_HIDE 2/3 piores
ou iguais -- aba raiz frontal segue teto. Residual: aba
raiz, disco sem anel completo, franja ainda pesada, sulco
inferior fraco. Sem S25, 0.1 aberto.

**FACE_ZERO9 (2026-12-27 sobre a931050):** sonda hide=lash
provou que o olho bravo era o cilio (linha diagonal y1653
dentro -> y1642 fora + fio baixo y1632 cruzando a iris),
nao a sobrancelha escondida na franja. Remapeia o cilio
p/ arco calmo acima do olho (dentro 1646/meio 1650/fora
1647, fio baixo sobe), maca/bochecha alargam em curva
continua e franja menos pesada, dose 1,0 (0,6 menor,
1,4 cilio alto demais). GLB f280e713, gate dois sentidos
cmp limpo (default=final; HF_FACE_ZERO9=0 reproduz
a931050 a3ed2310). Peca original shaft_r 35,1 sem
encolher, entrada max 110: funda 109,6 media 95,3
retirada 41,9 lateral 0,16; opening diff 0,00%; ciclos
c2/c5 retirada diff 1,2/1,0%; testes 7/7 FAILURES 0.
Residual: aba raiz frontal, disco sem anel completo,
franja ainda pesada, sulco inferior fraco. Sem S25,
0.1 aberto.

**FACE_ZERO10 + BUTT_CREASE3 (2026-12-27 sobre fa22c64):**
folha neutra ainda lia rosto longo/estreito, boca larga/
chata, franja pesada e sulco inferior fraco no opening.
Maca/bochecha/mandibula alargam em curva continua, boca
estreita/definida, franja menos pesada; dobra inferior
das nadegas recua em curva suave com bandas partindo
lateral, sulco central e frente fora, sem cratera.
Dose 1,4 julgada (0,6 sutil, 1,0 menor). GLB 15c8c0f0,
gate dois sentidos cmp limpo (default=final;
HF_FACE_ZERO10=0+HF_BUTT_CREASE3=0 reproduz fa22c64
f280e713). Peca original shaft_r 35,1 sem encolher,
entrada max 110: funda 109,6 media 95,3 retirada 41,9
lateral 0,16; diff neutra 1,04% media 1,18% funda 1,34%
opening tras 0,32% perfil 0,30%; ciclos c2/c5 retirada
diff 1,81% frente/3,16% perfil (baba/jitter, rosto
estavel); testes 7/7 FAILURES 0. Residual: aba raiz
frontal, disco sem anel completo, franja ainda pesada,
sulco inferior ainda fraco, rosto ainda longo. Sem S25,
0.1 aberto.

**FACE_ZERO11 + BUTT_CREASE4 (2026-12-27 sobre 762cb40):**
folha neutra ainda lia rosto longo, boca larga/chata,
franja pesada e sulco inferior fraco. Bochecha/mandibula
alargam em curva continua, terco inferior encurta, boca
estreita, franja menos pesada; dobra inferior das
nadegas recua em curva suave com bandas partindo lateral,
sulco central e frente fora, sem cratera. Dose 1,4
julgada (0,6 sutil, 1,0 menor). GLB aab87b9c, gate dois
sentidos cmp limpo (default=final; HF_FACE_ZERO11=0+
HF_BUTT_CREASE4_DOSE=0 reproduz 762cb40 15c8c0f0). Peca
original shaft_r 35,1 sem encolher, entrada max 110:
funda 109,6 media 95,3 retirada 41,9 lateral 0,16; diff
neutra 0,98% media 1,53% funda 1,80% opening tras 0,36%
perfil 0,36%; ciclos c2/c5 retirada diff 1,21% frente/
3,04% perfil (baba/jitter, rosto estavel); testes 7/7
FAILURES 0. Residual: aba raiz frontal, disco sem anel
completo, franja ainda pesada, sulco inferior ainda
fraco, rosto ainda longo. Sem S25, 0.1 aberto.

FACE_ZERO12+BUTT_CREASE5+FACE_ZERO13/14/15 (Gemini 9bba29f
portado) sobre fefe734: rosto curto/redondo, mochi-oval,
olho luminoso/amendoado, selo rosa; sulco inferior.
GLB 5f2da551, gate dois sentidos cmp limpo (ZERO12/13/14/15=0
+BUTT_CREASE5=0 reproduz fefe734 aab87b9c; default=final).
Peca original shaft_r 35,1 sem encolher, entrada max 110:
funda 109,6 media 95,3 retirada 41,9 lateral 0,16.
Diff base->final neutra 8,35% media 8,76% funda 9,39%
opening 0,32%. Testes 7/7 FAILURES 0. Residual: franja
pesada, aba raiz frontal, blush forte. Sem S25, 0.1 aberto.

FACE_ZERO16+BUTT_CREASE6 sobre 20193a2: franja M com
entalhes |x|18/48 (franja do Gemini nao portada), blush
difuso sem circulo forte, bochecha afina leve sem voltar
magro; dobra inferior das nadegas recua em curva suave,
bandas partem lateral, sulco central/frente fora. Dose
1,4 julgada (0,6 sutil, 1,0 menor). GLB 7c3aa883, gate
dois sentidos cmp limpo (default=final var1,4;
HF_FACE_ZERO16=0+HF_BUTT_CREASE6=0 reproduz 20193a2
5f2da551). Peca original shaft_r 35,1 sem encolher,
entrada max 110: funda 109,6 media 95,3 retirada 41,9
lateral 0,16. Diff base->final neutra 0,55% media 0,49%
funda 0,79% retirada perfil 1,32% opening tras 0,31%
perfil 0,38%; ciclos c2/c5 retirada diff 1,79% frente/
1,98% perfil (baba/jitter, sem acumulo); testes 7/7
FAILURES 0. Residual: aba raiz frontal, disco sem anel
completo, franja ainda pesada nas laterais, sulco
inferior ainda fraco. Sem S25, 0.1 aberto.

FACE_ZERO17+BUTT_CREASE7 sobre e192457: laterais do cabelo
sobem/afunilam (massa baixa |x|>52), blush difuso, mandibula
afina leve; dobra inferior das nadegas recua forte em curva
suave, bandas partem lateral, sulco central/frente fora.
Dose forte 1,0 julgada (0,6/1,0/1,4 fracas com mascara velha,
2,2 pontas de franja rejeitada). GLB d3801430, gate dois
sentidos cmp limpo (default=final; HF_FACE_ZERO17=0+
HF_BUTT_CREASE7_DOSE=0 reproduz e192457 7c3aa883). Peca
original shaft_r 35,1 sem encolher, entrada max 110: funda
109,6 media 95,3 retirada 41,9 lateral 0,16. Diff neutra
1,04% media 1,46% funda 1,24% opening tras 0,25% perfil
0,35%; ciclos c2/c5 retirada diff 1,24% frente/2,18% perfil
(baba/jitter, sem acumulo); testes 7/7 FAILURES 0. Residual:
aba raiz frontal, disco sem anel completo, sulco inferior
ainda fraco. Sem S25, 0.1 aberto.

FACE_ZERO18+BUTT_CREASE8 sobre 4edb063: pontas laterais do
cabelo sobem/afunilam, borda frontal da franja abre em M,
maca alarga e mandibula afina em curva continua, blush
difuso; dobra inferior das nadegas recua, bandas partem
lateral, sulco central/frente fora. Dose 1,4 julgada
(0,6/1,0 menores). GLB b54b8ce9, gate dois sentidos cmp
limpo (default=final; HF_FACE_ZERO18=0+
HF_BUTT_CREASE8_DOSE=0 reproduz 4edb063 d3801430). Peca
original shaft_r 35,1 sem encolher, entrada max 110: funda
109,6 media 95,3 retirada 41,9 lateral 0,16. Diff neutra
1,10% media 3,19% funda 3,06% retirada perfil 1,35%
xray 1,20% opening tras 0,29% perfil 0,38%; ciclos c2/c5
retirada diff 1,58% frente/4,66% perfil (baba/jitter, sem
acumulo); testes 7/7 FAILURES 0. Residual: aba raiz
frontal, disco sem anel completo, sulco inferior ainda
fraco. Sem S25, 0.1 aberto.

FACE_ZERO19+BUTT_CREASE9 sobre c827b1f: topo do cabelo
achata, franja/laterais abrem, terco inferior encurta
ancorado na boca, maca alarga leve; dobra inferior das
nadegas recua mais, bandas partem lateral, sulco
central/frente fora. Dose 1,4 julgada (0,6/1,0 menores).
GLB 324230b1, gate dois sentidos cmp limpo (default=final;
HF_FACE_ZERO19=0+HF_BUTT_CREASE9_DOSE=0 reproduz c827b1f
b54b8ce9). Peca original shaft_r 35,1 sem encolher, entrada
max 110: funda 109,6 media 95,3 retirada 41,9 lateral
0,16. Diff neutra 2,66% media 2,86% funda 2,82% retirada
perfil 1,96% xray 1,73% opening tras 0,24% perfil 0,35%;
ciclos c2/c5 retirada diff 2,07% frente/1,93% perfil
(baba/jitter, sem acumulo); testes 7/7 FAILURES 0.
Residual: aba raiz frontal, disco sem anel completo,
pontas altas do cabelo, sulco inferior ainda fraco.
Sem S25, 0.1 aberto.

FACE_ZERO20+BUTT_CREASE10 sobre c0cb061: picos do cabelo
x+-61/y1818 (orelha de gato) descem em curva mirado, boca
neutra alarga sem mover centro do selo; dobra inferior das
nadegas recua, bandas partem lateral, sulco central/frente
fora. Dose 1,4 julgada (0,6/1,0 menores). GLB 64df47ee,
gate dois sentidos cmp limpo (default=final;
HF_FACE_ZERO20=0+HF_BUTT_CREASE10_DOSE=0 reproduz c0cb061
324230b1). Peca original shaft_r 35,1 sem encolher, entrada
max 110: funda 109,5 media 95,2 retirada 41,7 lateral
0,01. Diff neutra 0,39% media 3,45% funda 3,66% retirada
perfil 3,66% xray 1,86% opening tras 0,28% perfil 0,43%;
ciclos c2/c5 retirada diff 2,17% frente/3,34% perfil
(baba/jitter, sem acumulo); testes 7/7 FAILURES 0.
Residual: aba raiz frontal, disco sem anel completo,
picos menores do cabelo, sulco inferior ainda fraco.
Sem S25, 0.1 aberto.

FACE_ZERO21+BUTT_CREASE11 sobre dc74e7e: picos menores do
cabelo descem mais largo, boca neutra alarga sem mover centro
do selo; dobra inferior das nadegas recua, bandas partem
lateral, sulco central/frente fora. Dose 1,4 julgada
(0,6/1,0 menores). GLB fcec9fdf, gate dois sentidos cmp
limpo (default=final; HF_FACE_ZERO21=0+HF_BUTT_CREASE11_DOSE=0
reproduz dc74e7e 64df47ee). Peca original shaft_r 35,1 sem
encolher, entrada max 110: funda 109,6 media 95,3 retirada
41,9 lateral 0,18. Diff neutra 0,22% media 2,42% funda 1,95%
retirada perfil 3,53% xray 1,49% opening tras 0,31% perfil
0,53%; ciclos c2/c5 retirada diff 2,28% frente/1,55% perfil
(baba/jitter, sem acumulo); testes 7/7 FAILURES 0.
Residual: aba raiz frontal, disco sem anel completo,
picos menores do cabelo, sulco inferior ainda fraco.
Sem S25, 0.1 aberto.

FACE_ZERO22+BUTT_CREASE12 sobre ef3c4ec: nariz ganha sombra
lateral/ponta e linha da boca na cor da superficie unica,
maca alarga e mandibula afina em curva continua, picos
laterais do cabelo descem; dobra inferior das nadegas recua
mais estreita, bandas partem lateral, sulco central/frente
fora. Dose 1,4 julgada (0,6/1,0 menores). GLB 03c166f5,
gate dois sentidos cmp limpo (default=final;
HF_FACE_ZERO22=0+HF_BUTT_CREASE12_DOSE=0 reproduz ef3c4ec
fcec9fdf). Peca original shaft_r 35,1 sem encolher, entrada
max 110: funda 109,7 media 95,3 retirada 41,9 lateral
0,19. Diff neutra 1,06% media 1,05% funda 1,05% retirada
perfil 0,72% xray 0,71% opening tras 0,43% perfil 0,56%;
ciclos c2/c5 retirada diff 1,51% frente/0,71% perfil
(baba/jitter, sem acumulo); testes 7/7 FAILURES 0.
Residual: aba raiz frontal, disco sem anel completo,
olho semicerrado assimetrico, sulco inferior ainda fraco.
Sem S25, 0.1 aberto.

FACE_ZERO23+BUTT_CREASE13 sobre a72f996: maca alarga e
mandibula afina em curva continua, blush difunde p/ pele,
linha da boca alarga, laterais do cabelo sobem/afunilam;
dobra inferior das nadegas recua estreita, bandas partem
lateral, sulco central/frente fora. Dose 1,4 julgada
(0,6/1,0 menores). GLB 65246ee9, gate dois sentidos cmp
limpo (default=final; HF_FACE_ZERO23=0+HF_BUTT_CREASE13_DOSE=0
reproduz a72f996 03c166f5). Peca original shaft_r 35,1 sem
encolher, entrada max 110: funda 109,7 media 95,3 retirada
41,9 lateral 0,19. Diff neutra 3,70% media 4,97% funda
5,02% retirada perfil 7,15% xray 3,12% opening tras 0,40%
perfil 0,52%; ciclos c2/c5 retirada diff 1,59% frente/4,79%
perfil (baba/jitter, sem acumulo); testes 7/7 FAILURES 0.
Residual: aba raiz frontal, disco sem anel completo,
olho semicerrado assimetrico, sulco inferior ainda fraco.
Sem S25, 0.1 aberto.

REBUILD_ZERO sobre 2225729 (Lucas 2026-12-27 19:51: "Ta tudo
destruido faca do 0"): dose incremental parada. Campos
FACE_ZERO3..23 (exceto ZERO4) e BUTT_DOME/ROUND/CREASE2..13
desligados por default; superficie julgada reconstruida de
fonte limpa num desenho unico: oval curto/redondo desenhado,
franja M entalhes |x|20/55 + laterais afuniladas, blush difuso,
linha da boca, nadegas domo+dobra num campo unico. Dose 1,0
julgada (0,6 menor, 1,4 franja pontuda/dobra funda). GLB
843cd6ea, gate dois sentidos cmp limpo (default=final;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca original
sem encolher, entrada max 110: funda 109,5 media 95,2
retirada 41,7 lateral 0,02. Diff vs 2225729 neutra 10,64%
media 16,47% funda 15,39% retirada perfil 19,06% xray 10,24%
opening tras 2,74% perfil 4,64%; ciclos c2/c5 sem acumulo;
testes 7/7 FAILURES 0. Residual: aba raiz frontal, disco sem
anel completo, franja ainda pesada, boca pequena.
Sem S25, 0.1 aberto.

REBUILD_ZERO v2 sobre 27fbb39 (Lucas: "Ta tudo destruido faca
do 0"; sem dose empilhada, desenho unico redesenhado no mesmo
bloco): mandibula afina em curva continua c/ maca preservada,
queixo ganha profundidade de perfil, franja M abre testa/
sobrancelha, laterais curtas, blush suave/largo, linha da boca
legivel, nadegas domo+dobra campo unico mais redondo. Dose
0,6/1,0/1,4 renderizadas; 1,0 julgada (0,6 menor, 1,4 rosto
fino/franja pontuda). GLB 5f2ff02b, gate dois sentidos cmp
limpo (default=final; HF_REBUILD_ZERO=0 reproduz 2225729
65246ee9). Peca original sem encolher, entrada max 110: funda
109,5 media 95,2 retirada 41,7 lateral 0,02. Diff vs 27fbb39
neutra 4,01% media 6,32% funda 6,34% retirada perfil 5,47%
xray 2,63% opening tras 0,15% perfil 0,27%; ciclos c2/c5 sem
acumulo; testes 7/7 FAILURES 0. Residual: aba raiz frontal,
disco sem anel completo, ponta central da franja, boca mancha,
prateleira/maos opening, domo raio-X. Sem S25, 0.1 aberto.

REBUILD_ZERO v3 sobre 5fdd007 (Lucas: "Ta tudo destruido faca
do 0"; sem dose empilhada, desenho unico redesenhado no mesmo
bloco): queixo/mandibula afunilam em curva unica c/ maca max
preservada, franja sem ponta central (borda em arco continuo,
entalhes rasos), laterais mais curtas/afuniladas, blush sem
faixa rosa, linha da boca estreita/definida, nadegas topo
recolhe em curva larga + dobra inferior definida campo unico.
Dose 0,6/1,0/1,4 bakeadas+renderizadas Godot real; 1,0 julgada
(0,6 menor; 1,4 rosto fino/franja alta). GLB 5533fa50, gate
dois sentidos cmp limpo (default=final; HF_REBUILD_ZERO=0
reproduz 2225729 65246ee9). Peca original sem encolher,
entrada max 110: funda 109,5 media 95,2 retirada 41,7
lateral 0,02 shaft_r ~35,8 funda. Diff vs 5fdd007 neutra
3,00% media 4,92% funda 5,07% retirada perfil 4,57% xray
2,25% opening tras 0,10% perfil 0,28%; ciclos c2/c5 retirada
diff 0,77% frente/2,05% perfil (baba/jitter, sem acumulo);
testes 7/7 FAILURES 0. Residual: aba raiz frontal cobre
metade do rosto media/funda, disco sem anel labial completo,
boca ainda mancha, blush forte no contato, opening
prateleira/maos garra, domo raio-X nao desce. Sem S25,
0.1 aberto.

REBUILD_ZERO v4 sobre 2c63946 (Lucas: "Ta tudo destruido faca
do 0"; sem dose empilhada, desenho unico redesenhado no mesmo
bloco): maca alarga e terco inferior afunila em curva unica,
franja abre em arco continuo sem ponta, laterais mais curtas/
afuniladas, blush bem mais suave, linha da boca estreita/
definida, nadegas topo recolhe mais em curva larga + dobra
inferior definida campo unico. Dose 0,6/1,0/1,4 bakeadas+
renderizadas Godot real; 1,0 julgada (0,6 menor; 1,4 franja
espinhuda/orelha). GLB b3fe12a4, gate dois sentidos cmp limpo
(default=final; HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9).
Peca original sem encolher, entrada max 110: funda 109,5
media 95,2 retirada 41,7 lateral 0,02 shaft_r ~35,8 funda.
Diff vs 2c63946 neutra 2,84% media 4,50% funda 4,37% retirada
perfil 3,54% xray 1,77% opening tras 0,12% perfil 0,24%;
ciclos c2/c5 retirada diff 1,46% frente/3,15% perfil (baba/
jitter, sem acumulo); testes 7/7 FAILURES 0. Residual: aba
raiz frontal cobre metade do rosto media/funda, disco sem
anel labial completo, boca ainda mancha, blush forte no
contato, opening prateleira/maos garra, domo raio-X nao
desce. Sem S25, 0.1 aberto.

REBUILD_ZERO v5 sobre 7ac0d95 (Lucas: "Ta tudo destruido faca
do 0"; sem dose empilhada, desenho unico redesenhado no mesmo
bloco): maca alarga mais e mandibula afunila em curva unica,
franja abre mais em arco continuo sem ponta, laterais mais
curtas/afuniladas, blush bem mais suave/lateral, linha da boca
mais estreita/definida, nadegas topo recolhe mais em curva
larga + dobra inferior mais definida campo unico. Dose
0,6/1,0/1,4 bakeadas+renderizadas Godot real com reimport;
1,0 julgada (0,6 menor; 1,4 franja espinhuda/rosto fino).
GLB c26b7b16, gate dois sentidos cmp limpo (default=final;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca original
sem encolher, entrada max 110: funda 109,5 media 95,2
retirada 41,7 lateral 0,02 shaft_r ~35,8 funda. Diff vs
7ac0d95 neutra 2,74% media 4,31% funda 4,29% retirada perfil
3,74% xray 2,05% opening tras 0,13% perfil 0,23%; ciclos
c2/c5 retirada diff 0,32% frente/1,99% perfil (baba/jitter,
sem acumulo); testes 7/7 FAILURES 0, 0 SCRIPT ERROR.
Residual: aba raiz frontal cobre metade do rosto media/funda,
disco sem anel labial completo, boca ainda mancha, blush
forte no contato, opening prateleira/maos garra, domo raio-X
nao desce. Sem S25, 0.1 aberto.

REBUILD_ZERO v6 sobre cf954bc (Lucas: "Ta tudo destruido faca
do 0"; sem dose empilhada, desenho unico redesenhado no mesmo
bloco): maca e terco inferior mais cheios em curva unica
(rosto mais redondo sem gordinho/magro/quadrado), franja abre
mais em arco continuo sem ponta, laterais mais curtas/
afuniladas, blush bem mais suave/lateral, linha da boca mais
estreita/definida, nadegas topo recolhe mais em curva larga +
dobra inferior mais definida campo unico. Dose 0,6/1,0/1,4
bakeadas+renderizadas Godot real com reimport; 1,0 julgada
(0,6 menor; 1,4 gordinho/franja espinhuda).
GLB cbbb8df4, gate dois sentidos cmp limpo (default=final;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca original
sem encolher, entrada max 110: funda 109,5 media 95,2
retirada 41,7 lateral 0,02 shaft_r ~35,8 funda. Diff vs
cf954bc neutra 3,38% perfil 3,82% media 5,62% funda 5,60%
retirada perfil 4,11% xray 2,36% opening tras 0,13% perfil
0,30%; ciclos c2/c5 retirada diff 1,55% frente/2,04% perfil
(baba/jitter, sem acumulo); testes 7/7 FAILURES 0, 0 SCRIPT
ERROR. Residual: aba raiz frontal cobre metade do rosto
media/funda, disco sem anel labial completo, boca ainda
mancha, blush forte no contato, opening prateleira/maos
garra, domo raio-X nao desce. Sem S25, 0.1 aberto.

REBUILD_ZERO v7 sobre a1f1f6c (Lucas: "Ta tudo destruido faca
do 0"; sem dose empilhada, desenho unico redesenhado no mesmo
bloco): picos altos do cabelo descem em curva, franja abre
mais em arco continuo sem ponta, laterais mais curtas/
afuniladas, maca/terco inferior mais cheios em curva unica,
blush mais difuso/lateral, linha da boca mais estreita/
definida, nadegas topo recolhe mais em curva larga + dobra
inferior mais definida campo unico. Dose 0,6/1,0/1,4
bakeadas+renderizadas Godot real com reimport; 1,0 julgada
(0,6 menor; 1,4 gordinho/olho fechando).
GLB 2ef9d5e2, gate dois sentidos cmp limpo (default=final;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca original
sem encolher, entrada max 110: funda 109,5 media 95,2
retirada 41,7 lateral 0,02 shaft_r ~35,8 funda. Diff vs
a1f1f6c neutra 2,46% perfil 2,85% media 4,00% funda 4,01%
retirada perfil 2,96% xray 2,24% opening tras 0,13% perfil
0,24%; ciclos c2/c5 retirada diff 0,48% frente/0,81% perfil
(baba/jitter, sem acumulo); testes 7/7 FAILURES 0, 0 SCRIPT
ERROR. Residual: aba raiz frontal cobre metade do rosto
media/funda, disco sem anel labial completo, boca ainda
mancha, blush forte no contato, opening prateleira/maos
garra, domo raio-X nao desce. Sem S25, 0.1 aberto.

REBUILD_ZERO v8 sobre 63073ba (Lucas: "Ta tudo destruido faca
do 0"; sem dose empilhada, desenho unico redesenhado no mesmo
bloco): picos altos do cabelo descem mais em curva larga,
franja sobe em arco com menos serrilhado, laterais mais
curtas/afuniladas, maca preservada e mandibula afunila em
curva unica, blush neutraliza mais p/ pele, linha da boca
mais estreita/escura, nadegas topo recolhe mais em curva
larga + dobra inferior mais definida campo unico. Dose
0,6/1,0/1,4 bakeadas+renderizadas Godot real com reimport;
1,0 julgada (0,6 menor; 1,4 olho fechando/rosto lavado).
GLB e30c93ae, gate dois sentidos cmp limpo (default=final;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca original
sem encolher, entrada max 110: funda 109,5 media 95,2
retirada 41,7 lateral 0,02 shaft_r ~35,8 funda. Diff vs
63073ba neutra 1,47% perfil 1,75% media 2,54% funda 2,43%
retirada perfil 2,16% xray 1,59% opening tras 0,10% perfil
0,23%; ciclos c2/c5 retirada diff 2,19% frente/1,29% perfil
(baba/jitter, sem acumulo); testes 7/7 FAILURES 0, 0 SCRIPT
ERROR. Residual: aba raiz frontal cobre metade do rosto
media/funda, disco sem anel labial completo, boca ainda
mancha, blush forte no contato, opening prateleira/maos
garra, domo raio-X nao desce. Sem S25, 0.1 aberto.

REBUILD_ZERO v9 sobre 185dea0 (Lucas: "Ta tudo destruido faca
do 0"; sem dose empilhada, desenho unico redesenhado no mesmo
bloco): picos altos do cabelo descem mais em curva larga,
franja sobe em arco com menos serrilhado, laterais mais
curtas/afuniladas, maca preservada e mandibula afunila em
curva unica, blush neutraliza mais p/ pele, linha da boca
mais estreita/escura, nadegas topo recolhe mais em curva
larga + dobra inferior mais definida campo unico. Dose
0,6/1,0/1,4 bakeadas+renderizadas Godot real com reimport;
1,0 julgada (0,6 menor; 1,4 olho fechando/rosto lavado).
GLB a9826836, gate dois sentidos cmp limpo (default=final;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca original
sem encolher, entrada max 110: funda 109,5 media 95,2
retirada 41,7 lateral 0,02 shaft_r ~35,8 funda. Diff vs
185dea0 neutra 1,55% perfil 1,33% media 1,95% funda 1,79%
retirada perfil 1,80% xray 2,24% opening tras 0,09% perfil
0,22%; ciclos c2/c5 retirada diff 1,48% frente/3,64% perfil
(baba/jitter, sem acumulo); testes 7/7 FAILURES 0, 0 SCRIPT
ERROR. Residual: aba raiz frontal cobre metade do rosto
media/funda, disco sem anel labial completo, boca ainda
mancha, blush forte no contato, opening prateleira/maos
garra, domo raio-X nao desce. Sem S25, 0.1 aberto.

REBUILD_ZERO v10 + peca continua sobre f0a1783 (Lucas
2026-12-27: "Ta tudo destruido faca do 0" e 21:56 penetracao
estranha, peca afinando antes de entrar, desprendendo dentro e
indo pro cerebro): desenho unico redesenhado (picos/franja/
laterais descem/abrem, maca larga e mandibula afunila, blush
suave, boca estreita, nadegas domo+dobra campo unico).
Donos do afinamento/desprendimento no runtime: ROOT_CAP 23 mm
contra haste r35, SEC_DOME 0,85, ROOT_STRETCH 0,75, secao
1,05x0,95 rodada 30 graus e offset EXT 28/32 mm deslocando
centro/ponta p/ cima; curva saturava em 145 mm com s0 46/L45,
ponta na bochecha com entrada max 110. Defaults novos: cap
46 (so leque extremo), dome 0, stretch 1, secao 1x1 sem giro,
EXT 12/14, ROOT_CENTER 0, sem bojos, curva 90 graus satura
em 100 mm, s0 20/L35 descendo antes do pescoco. Dose
0,6/1,0/1,4 bakeadas+renderizadas Godot real com reimport;
1,0 julgada. GLB a86d8975, gate dois sentidos cmp limpo
(default=final; HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9).
Peca original sem encolher, entrada max 110: funda 109,5
media 95,2 retirada 41,7 lateral 0,02 shaft_r ~35,8 funda,
dobra 90/88,6/2,7 graus. Diff vs f0a1783 neutra 2,24
media perfil 7,69 funda 8,72 xray 12,32 retirada 2,70
opening 0,13/0,23 (%); ciclos c2/c5 retirada perfil diff
1,72 sem acumulo; testes 7/7 FAILURES 0, 0 SCRIPT ERROR.
Residual: aba raiz frontal, disco sem anel, xray ainda domo
na mandibula (mais baixo, ponta descendo pouco legivel),
boca mancha, blush contato, opening prateleira/maos garra.
Sem S25, 0.1 aberto.

**REBUILD_ZERO v11 + raio-X por arco (2026-12-27, sobre
5023a83):** desenho unico redesenhado no mesmo bloco (maca
mais larga, mandibula afunila curva unica, franja arco sem
ponta/serrilhado, laterais curtas, picos descem, nadegas
domo+dobra campo unico). Dose 0,6/1,0/1,4 bakeadas+
renderizadas Godot real com reimport; 1,0 julgada (1,4
espinhuda). GLB 8e7aa4ac, gate dois sentidos cmp limpo
(default=final; HF_REBUILD_ZERO=0 reproduz 2225729
65246ee9). Raio-X peca real: sombreamento por comprimento
de arco (along+drop) em vez de projecao reta, raiz some e
ponta descendo escurece (XRAY_CURVE=0 volta); variantes
curva s0/L e alfa/rim renderizadas quase iguais, domo da
secao original 70 mm segue residual. Peca original sem
afinar/encolher antes/dentro (bins along -10..80 rmax
34-47, secao ~70x75), entrada max 110: funda 109,5 media
95,2 retirada 41,7 lateral 0,02 shaft_r 35,8 funda, dobra
90/88,6/2,7. Diff vs 5023a83 media perfil 2,31 funda 2,09
xray 4,47 retirada 2,29 frente 4,63 opening 0,09/0,21;
ciclos c2/c5 retirada 0,96 frente/1,44 perfil sem acumulo;
testes 7/7 FAILURES 0, 0 SCRIPT ERROR. Residual: aba raiz
frontal, disco sem anel, xray domo mandibula ponta pouco
legivel, boca mancha, blush, opening prateleira/garra.
Sem S25, 0.1 aberto.

**REBUILD_ZERO v12 + raio-X faixas iso-arco (2026-12-27, sobre
26eecbc):** desenho unico redesenhado no mesmo bloco (maca
mais larga, mandibula afunila curva unica, franja arco abre
mais sem ponta/serrilhado, laterais curtas, picos descem,
nadegas domo+dobra campo unico). Dose 0,6/1,0/1,4 bakeadas
(HF_REBUILD_DOSE)+renderizadas Godot real com reimport; 1,0
julgada (0,6 menor; 1,4 franja espinhuda sobre os olhos).
GLB 2d88dda1, gate dois sentidos cmp limpo (default=final;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Raio-X peca
real: faixas iso-arco escuras a cada ~26 mm de arco
(along+drop) + calota da ponta avermelhada + centro mais
translucido mostram a descida sem cordao procedural e sem
afinar a peca (XRAY_BAND=0 volta; variantes 0/0,6/1,0/1,4 e
faixa larga renderizadas, 1,0 julgada). Peca original sem
afinar/encolher antes/dentro, entrada max 110: funda 109,5
media 95,2 retirada 41,7 lateral 0,02 shaft_r 35,8 funda,
dobra 90/88,6/2,7. Diff vs 26eecbc media perfil 3,74 funda
3,58 xray 5,58 retirada 3,60 frente 5,28 opening 0,10/0,20;
ciclos c2/c5 retirada 0,86 frente/0,69 perfil sem acumulo;
testes 7/7 FAILURES 0, 0 SCRIPT ERROR. Residual: aba raiz
frontal, disco sem anel, xray ainda domo da secao 70 mm
(ponta mais legivel, nao igual exemplo), boca mancha, blush,
opening prateleira/garra. Sem S25, 0.1 aberto.

**REBUILD_ZERO v13 + raio-X band 1,25 (2026-12-27, sobre
521b3a8):** desenho unico redesenhado no mesmo bloco (maca
mais larga, mandibula afunila curva unica, blush neutraliza,
boca estreita/escura, nadegas domo+dobra campo unico).
Dose 0,6/1,0/1,4 bakeadas+renderizadas Godot real com
reimport; notch72/58 rejeitados por mechas pretas sobre os
olhos, final notch62/peak92 restaura a franja. GLB
0a08d778, gate dois sentidos cmp limpo (default=final;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Raio-X peca
real XRAY_BAND default 1,25 (0,6/1,0/1,4 renderizadas):
faixas iso-arco e calota da ponta mais legiveis, sem cordao
procedural e sem afinar. Peca original continua sem
afinar/encolher antes/dentro, entrada max 110: funda 109,5
media 95,2 retirada 41,7 lateral 0,02 shaft_r 35,8,
dobra 90/88,6/2,7. Diff vs 521b3a8 media perfil 2,36
funda 2,22 xray 1,64 retirada 2,22 frente 2,38/2,19
opening 0,12/0,21; ciclos c2/c5 retirada 1,38 frente/0,66
perfil sem acumulo; testes 7/7 FAILURES 0, 0 SCRIPT ERROR.
Residual: aba raiz frontal, disco sem anel, xray ainda
domo da secao 70 mm, boca mancha, blush contato, opening
prateleira/garra. Sem S25, 0.1 aberto.

**REBUILD_ZERO v14 (2026-12-27, sobre 04befbe):** desenho unico
redesenhado no mesmo bloco (maca mais larga 96, mandibula afunila
em curva unica, profundidade de perfil menor, picos-orelha descem
peak102, blush neutraliza mais, boca estreita/escura, nadegas
domo+dobra campo unico mais definido). Dose 0,6/1,0/1,4 bakeadas
+renderizadas Godot real com reimport; 1,4 espinhuda sobre os
olhos e 1,0a (side126/57 peak118) piorou os picos, rejeitadas;
final 1,0b julgada. GLB 34c69f61, gate dois sentidos cmp limpo
(default=final; HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9).
Peca original continua sem afinar/encolher antes/dentro, entrada
max 110: funda 109,5 media 95,2 retirada 41,7 lateral 0,02
shaft_r 35,8, dobra 90/88,6/2,7. Diff vs 04befbe media perfil
3,20 funda 2,89 xray 1,96 retirada 3,14 frente 3,89/3,55
opening 0,14/0,20; ciclos c2/c5 retirada 0,74 frente/0,87 perfil
sem acumulo; testes 7/7 FAILURES 0, 0 SCRIPT ERROR. Residual: aba
raiz frontal, disco sem anel, xray domo secao 70 mm, boca mancha,
blush contato, opening prateleira/garra. Sem S25, 0.1 aberto.

**REBUILD_ZERO v15 (2026-12-28, sobre 8ec4f19; Kimi parou por
limite do Go sem commit/ganho, rosto horroroso voltou local):**
desenho unico redesenhado no mesmo bloco — diamante longo vira
oval curto/largo (maca 90,6, queixo redondo presente), olho
fenda fechada vira olho marrom visivel semicerrado (escala
prim olho/cilio/sobrancelha em torno do centro), franja sobe
sem dobrar, blush neutraliza, linha da boca mais larga.
Dose 0,6/1,0/1,4 bakeadas+renderizadas Godot real com
reimport; 0,6 julgada (1,0 dobrava a franja zigzag, 1,4
espinhuda/olho fechando) e os valores efetivos da 0,6 foram
assados como desenho dose 1,0, nadegas intactas em 1,0.
GLB 01b56b97, gate dois sentidos cmp limpo (default=final;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca original
sem afinar/encolher, entrada max 110: funda 109,5 media 95,2
retirada 41,7 lateral 0,02 shaft_r 35,8, dobra 90/88,6/2,7.
Diff vs base neutra frente 6,96 perfil 8,95 media frente
3,51 funda perfil 8,86 retirada frente 3,69 opening 0,00 (%);
testes 7/7 FAILURES 0, 0 SCRIPT ERROR. Residual: franja
cartola na camera blow, aba raiz frontal, disco sem anel,
boca mancha, blush contato, opening prateleira/garra.
Sem S25, 0.1 aberto.

**REBUILD_ZERO v16 (2026-12-28, sobre 58d345e; rosto
horroroso local):** desenho unico redesenhado no mesmo bloco —
secao superelipse mais redonda (p 2,25->2,07 efetivo) e rz
limpo menor contra perfil placa rosa, oval mais curto/redondo,
franja em arco sem zigzag/cartola menor, laterais/picos mais
baixos, sobrancelha em arco calmo + cilio externo sobe, blush/
boca/nariz sem mancha (linha da boca fica). Dose 0,6/1,0/1,4
bakeadas+renderizadas Godot real com reimport; 0,6 julgada
(1,0 abria triangulo na testa, 1,4 espinhuda) e valores
efetivos da 0,6 assados como dose 1,0, nadegas intactas
(opening diff 0,00%). GLB 2e165e08, gate dois sentidos cmp
limpo (default=final; HF_REBUILD_ZERO=0 reproduz 2225729
65246ee9). Peca original sem afinar/encolher, entrada max
110: funda 109,5 media 95,2 retirada 41,7 lateral 0,02
shaft_r 35,8, dobra 90/88,6/2,7. Diff vs base neutra frente
4,69 perfil 5,61 media perfil 6,50 funda perfil 6,35 xray
4,46 retirada perfil 6,18 opening 0,00 (%); testes 7/7
FAILURES 0, 0 SCRIPT ERROR. Residual: franja cartola na
camera blow, aba raiz frontal, disco sem anel, boca mancha,
blush contato, opening prateleira/garra, xray domo.
Sem S25, 0.1 aberto.

**REBUILD_ZERO v17 (2026-12-28, sobre c7fdc1e; rosto
horroroso local):** desenho unico redesenhado no mesmo bloco
(dose propria REBUILD_V17=1, nadegas intactas opening diff
0,00%): queixo/mandibula mais cheios em curva unica, testa
estreita, queixo de perfil presente (+12 mm frente embaixo
sem avancar boca), nariz menos bico e mais largo c/ sombra
lateral, dois labios estreitos legiveis sem mancha, olho
maior calmo (sobrancelha arco, cilio externo sobe), franja
sem ponta central, laterais curtas, cartola traseira
(prim1 topo plano) desce/estreita. Variantes dose
0,6/1,0/1,4 bakeadas+renderizadas Godot real com reimport;
1,0 julgada apos desacoplar franja/pick (1,4 testa aberta,
0,6 menor). GLB ff979597, gate dois sentidos cmp limpo
(default=final; HF_REBUILD_V17=0 reproduz c7fdc1e 2e165e08;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca original
sem afinar/encolher, entrada max 110: funda 109,5 media
95,2 retirada 41,7 lateral 0,02 shaft_r 35,8, dobra
90/88,6/2,7. Diff vs base neutra frente 4,07 perfil 4,63
media frente 2,68 funda perfil 3,21 retirada frente 3,37
xray perfil 4,26 opening 0,00 (%); ciclos c2/c5 retirada
1,49/1,02 sem acumulo; testes 7/7 FAILURES 0, 0 SCRIPT
ERROR. Residual: aba raiz frontal, disco sem anel, blush
contato, franja capacete lateral, opening prateleira/garra,
xray domo. Sem S25, 0.1 aberto.


**REBUILD_ZERO v18 (2026-12-28, sobre 64e0349; rosto
horroroso local):** desenho unico redesenhado no mesmo bloco
(dose propria REBUILD_V18=1, nadegas intactas opening diff
0,00%): mandibula afunila em curva unica c/ maca preservada,
prateleira do queixo no perfil recolhe, franja M c/ ponta
central leve e entalhes, laterais mais curtas/afuniladas,
olho maior, sobrancelha/cilio em arco, dois labios mais
estreitos/definidos, nariz mais largo c/ sombra lateral,
blush mais suave. Variantes dose 0,6/1,0/1,4 bakeadas+
renderizadas Godot real com reimport; 1,0 julgada (0,6 menor,
1,4 furo na testa/sobrancelha brava; franja subindo e topo
descendo abriam oval de testa, desacoplado). GLB 7e597d5f,
gate dois sentidos cmp limpo (default=final;
HF_REBUILD_V18=0 reproduz 64e0349 ff979597;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca original
sem afinar/encolher, entrada max 110: funda 109,5 media
95,2 retirada 41,7 lateral 0,02 shaft_r 35,8, dobra
90/88,6/2,7. Diff vs base neutra frente 2,01 perfil 2,63
media frente 3,27 funda frente 3,00 perfil 3,15 retirada
3,05/3,08 xray perfil 2,17 opening 0,00 (%); ciclos c2/c5
retirada 1,39/0,45 sem acumulo; testes 7/7 FAILURES 0, 0
SCRIPT ERROR. Residual: aba raiz frontal, disco sem anel,
boca mancha, blush contato, sobrancelha brava, franja
capacete, opening prateleira/garra, xray domo. Sem S25,
0.1 aberto.

**REBUILD_ZERO v19 (2026-12-28, sobre 02cb74d; rosto
horroroso local):** desenho unico redesenhado no mesmo bloco
(dose propria REBUILD_V19=1, nadegas intactas opening diff
0,00%): oval curto/redondo (maca/mandibula largas em curva
unica, testa estreita, queixo recolhe no perfil), franja
abre em arco e laterais curtas/afuniladas, cartola traseira
desce/estreita, sobrancelha interna sobe (menos brava),
olho mais largo/semicerrado calmo, dois labios mais
estreitos/definidos, nariz mais largo/calmo c/ sombra
lateral, blush neutraliza. Variantes dose 0,6/1,0/1,4
bakeadas+renderizadas Godot real com reimport; 1,0 julgada
(0,6 menor, 1,4 gordinha/olho fechando). GLB 79ca38aa,
gate dois sentidos cmp limpo (default=final;
HF_REBUILD_V19=0 reproduz 02cb74d 7e597d5f;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca original
sem afinar/encolher, entrada max 110: funda 109,5 media
95,2 retirada 41,7 lateral 0,02 shaft_r 35,8, dobra
90/88,6/2,7. Diff vs base neutra frente 1,66 perfil 1,65
media frente 2,82 funda frente 2,68 perfil 2,03 retirada
2,92/1,92 xray perfil 1,03 opening 0,00 (%); ciclos c2/c5
retirada 0,94/1,04 sem acumulo; testes 7/7 FAILURES 0, 0
SCRIPT ERROR. Residual: aba raiz frontal, disco sem anel,
boca mancha, blush contato, sobrancelha brava, franja
capacete, opening prateleira/garra, xray domo. Sem S25,
0.1 aberto.

## Ambiente canonico do bake/gate (2026-12-28)

Gate byte-identico so vale no ambiente canonico; fora dele
1 ULP de COLOR_0 (224 bytes) ja queimou uma rodada externa
inteira (Kimi/Codespace 2026-12-27, limite do Go gasto sem
commit). Antes de gastar executor externo, prove o gate:

- SO/libc: Linux x86_64 glibc 2.39 (container local Muse).
- Python 3.12.3, NumPy 1.26.4. Sem outras dependencias.
- Comando: `python3 docs/phase-2-2/malha-limpa/malha34/bake_rosto_glb.py 0.22 <OUT.glb>`
  com env limpa (sem HF_*), a partir da raiz do repo; base e
  patch sao os versionados ao lado do script. Duracao ~65-72 s.
- Gate dois sentidos: default = GLB da arvore (md5 acima,
  `cmp` limpo); `HF_REBUILD_ZERO=0` = `65246ee9` (2225729).
  Env do fix e isolada: so `HF_*` entra, prefixo removido.
- Se o rebake default divergir em qualquer byte (mesmo 1 ULP
  em COLOR_0), o ambiente NAO e canonico: pare, reporte
  Python/NumPy/libc e nao gaste rodada externa nem "corrija"
  o GLB na mao. Troque pro ambiente canonico ou aceite gate
  por diff quantificado nomeado antes de comecar.
- Troca de GLB pra render exige reimport
  (`godot --headless --path DynamicInteraction/game --import`)
  removendo `.godot/imported/hibana.glb-*`; sem isso a cena
  quebra com depth 0 e SCRIPT ERROR em massa.

**REBUILD_ZERO v20 (2026-12-28, sobre fbcff53):** redesenho
no mesmo bloco unico, dose REBUILD_V20=2,0 julgada na folha
(0,6/1,0 menores; cabelo v20 abria triangulo na testa e foi
zerado). Oval curto/redondo, sobrancelha em arco calmo
(dentro sobe), olho largo/semicerrado, labios estreitos/
definidos, nariz com sombra, blush neutraliza. GLB
a47baf8b, gate dois sentidos cmp limpo (default=final;
HF_REBUILD_V20=0 reproduz fbcff53 79ca38aa;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca original
sem afinar/encolher, entrada max 110: funda 109,5 media
95,2 retirada 41,7 lateral 0,02 shaft_r 35,8, dobra
90/88,6/2,7. Diff vs base neutra 1,52 media 0,54 funda
0,52 retirada perfil 0,31 xray 0,83 opening 0,00 (%);
ciclos c2/c5 retirada 1,64/0,80 sem acumulo; testes 7/7
FAILURES 0, 0 SCRIPT ERROR. Residual: aba raiz frontal,
disco sem anel, boca mancha, blush contato, franja
capacete, opening prateleira/garra, xray domo. Sem S25,
0.1 aberto.

**REBUILD_ZERO v21 (2026-12-28, sobre 3b74c6a):** redesenho
no mesmo bloco unico, dose REBUILD_V21=1,0 julgada na folha
(0,6 menor; 1,4/2,0 abrem mancha de testa na franja).
Maca tinha acumulado rx~96,5 contra testa 41,8 (pera larga/
chata): maca recolhe, testa volta, mandibula afunila em
curva unica, franja sobe em arco/laterais curtas/picos
descem, olho abre semicerrado calmo, sobrancelha arco,
nariz mais definido/estreito, labios estreitos, blush/
mancha neutralizam. GLB 71af7419, gate dois sentidos cmp
limpo (default=final; HF_REBUILD_V21=0 reproduz 3b74c6a
a47baf8b; HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9).
Peca original sem afinar/encolher, entrada max 110: funda
109,5 media 95,2 retirada 41,7 lateral 0,02 shaft_r 35,8,
dobra 90/88,6/2,7. Diff vs base neutra 1,27 perfil 2,46
media 1,70 funda 1,61 retirada perfil 2,25 xray 2,54
opening 0,00 (%); ciclos c2/c5 retirada 1,44/1,12 sem
acumulo; testes 7/7 FAILURES 0, 0 SCRIPT ERROR. Residual:
aba raiz frontal, disco sem anel, boca mancha, blush
contato, franja capacete/mancha testa, opening
prateleira/garra, xray domo. Sem S25, 0.1 aberto.

**REBUILD_ZERO v22 (2026-12-28, sobre e49de17):** redesenho
no mesmo bloco unico, dose REBUILD_V22=1,4 julgada na folha
(0,6/1,0 menores). Pera larga segue, franja capacete c/
mancha de testa, olho fenda brava: maca recolhe forte,
testa volta, mandibula afunila em curva unica, franja desce
fechando a mancha, laterais curtas, olho abre maior
semicerrado, sobrancelha arco calmo, nariz mais definido.
GLB 0d39e8be, gate dois sentidos cmp limpo (default=final;
HF_REBUILD_V22=0 reproduz e49de17 71af7419;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca original
sem afinar/encolher, entrada max 110: funda 109,5 media
95,2 retirada 41,7 lateral 0,02 shaft_r 35,8, dobra
90/88,6/2,7. Diff vs base neutra 1,51 perfil 1,31 media
5,31 funda 4,99 retirada perfil 2,60 xray 2,69 opening
0,00 (%); ciclos c2/c5 retirada 1,24/0,81 sem acumulo;
testes 7/7 FAILURES 0, 0 SCRIPT ERROR. Residual: aba raiz
frontal, disco sem anel, boca mancha, blush contato,
franja capacete, opening prateleira/garra, xray domo.
Sem S25, 0.1 aberto.

**REBUILD_ZERO v23 (2026-12-28, sobre a1af42c):** redesenho
no mesmo bloco unico, dose REBUILD_V23=1,0 julgada na folha
inteira (0,6 menor; 1,4 franja reta capacete rejeitada;
baixar topo criava chifres/escalpo, removido). Franja sobe
em arco abrindo testa, laterais curtas/afuniladas, maca
recolhe e mandibula enche em curva unica, olho abre maior
semicerrado, sobrancelha interna sobe, blush neutraliza.
GLB 38afdb93, gate dois sentidos cmp limpo (default=final;
HF_REBUILD_V23=0 reproduz a1af42c 0d39e8be;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca original
sem afinar/encolher, entrada max 110: funda 109,5 media
95,2 retirada 41,7 lateral 0,02 shaft_r 35,8, dobra
90/88,6/2,7. Diff vs base neutra 1,78 perfil 1,27 media
0,78 funda 0,69 retirada perfil 0,30 xray 0,71 opening
0,00 (%); ciclos c2/c5 retirada 1,06/0,76 sem acumulo;
testes 7/7 FAILURES 0, 0 SCRIPT ERROR. Ganho modesto mas
legivel no zoom; residual: aba raiz frontal, disco sem
anel, boca mancha, blush contato, franja capacete, olho
bravo, opening prateleira/garra, xray domo. Sem S25.

**REBUILD_ZERO v24 (2026-12-28, sobre 4b1d12c):** redesenho
no mesmo bloco unico, dose REBUILD_V24=1,0 julgada na folha
inteira (0,6 menor; 1,4 estreita/brava rejeitada; franja
subindo demais expunha testa, reduzida). Retangulo longo
(rx 58-79 de y1560 a 1650) vira oval: max so na maca,
afunila forte p/ queixo e testa em curva unica, nariz
recolhe/alarga sem bico, topo/laterais descem/afunilam,
sobrancelha interna sobe, blush neutraliza. GLB 3d66e6c5,
gate dois sentidos cmp limpo (default=final;
HF_REBUILD_V24=0 reproduz 4b1d12c 38afdb93;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca original
sem afinar/encolher, entrada max 110: funda 109,5 media
95,2 retirada 41,7 lateral 0,02 shaft_r 35,8, dobra
90/88,6/2,7. Diff vs base neutra 1,61 perfil 1,28 media
2,30 funda 2,09 retirada perfil 1,35 xray 0,69 opening
0,00 (%); ciclos c2/c5 retirada 2,07/0,89 sem acumulo;
testes 7/7 FAILURES 0, 0 SCRIPT ERROR. Residual: aba raiz
frontal, disco sem anel, boca mancha, blush contato,
franja capacete, sobrancelha brava, opening
prateleira/garra, xray domo. Sem S25, 0.1 aberto.

**REBUILD_ZERO v25 (2026-12-28, sobre b5516d5):** redesenho
no mesmo bloco unico, dose REBUILD_V25=1,4 julgada na folha
inteira (0,6/1,0 menores; dentro da sobrancelha +3,5 nao
bastou no zoom, corrigido p/ +9 com pico externo menor).
Sobrancelha brava diagonal, franja capacete c/ furo na
testa, nariz bico perfil/invisivel frente, boca mancha:
dentro da sobrancelha sobe em arco calmo, franja fecha o
furo no centro e abre nas laterais, nariz recolhe/alarga,
mandibula enche redonda c/ maca recolhendo leve, labios
definidos, blush neutraliza. GLB b0132185, gate dois
sentidos cmp limpo (default=final; HF_REBUILD_V25=0
reproduz b5516d5 3d66e6c5; HF_REBUILD_ZERO=0 reproduz
2225729 65246ee9). Peca original sem afinar/encolher,
entrada max 110: funda 109,5 media 95,2 retirada 41,7
lateral 0,02 shaft_r 35,8, dobra 90/88,6/2,7. Diff vs base
neutra 0,95 perfil 0,61 media 2,85 funda 2,47 retirada
perfil 1,48 xray 0,86 opening 0,00 (%); ciclos c2/c5
retirada 1,36/1,09 sem acumulo; testes 7/7 FAILURES 0,
0 SCRIPT ERROR. Residual: aba raiz frontal, disco sem
anel, boca mancha, blush contato, franja capacete c/
mechas na testa, sobrancelha ainda diagonal, opening
prateleira/garra, xray domo. Sem S25, 0.1 aberto.

**REBUILD_ZERO v26 (2026-12-28, sobre 65858a8):** redesenho
no mesmo bloco unico, dose REBUILD_V26=1,4 julgada na folha
inteira (0/0,6/1,0/1,4 bakeadas e renderizadas Godot real
c/ reimport; 0,6/1,0 menores). Sobrancelha diagonal brava,
olho oval enorme, mancha rosa nariz/blush, mandibula/maca:
sobrancelha achata (dentro sobe, fora desce), olho recolhe
leve sem fechar, rosa neutraliza, mandibula enche em curva
unica c/ maca recolhendo, franja centro desce leve. Termos
de cabelo v26 (topo/laterais/picos/franja lados) e testa
alargando foram zerados apos a folha neutra provar escalpo
abrindo -- teto registrado, nao repetir. GLB 755cb63a, gate
dois sentidos cmp limpo (default=final; HF_REBUILD_V26=0
reproduz 65858a8 b0132185; HF_REBUILD_ZERO=0 reproduz
2225729 65246ee9). Peca original sem afinar/encolher,
entrada max 110: funda 109,5 media 95,2 retirada 41,7
lateral 0,02 shaft_r 35,8, dobra 90/88,6/2,7. Diff vs base
neutra 1,04 perfil 0,90 media 1,55 funda 1,42 retirada
perfil 0,84 xray 0,40 opening 0,00 (%); ciclos c2/c5
retirada 1,57/3,28 sem acumulo; testes 7/7 exit 0,
0 SCRIPT ERROR. Ganho modesto mas legivel, nomeado como tal.
Residual: aba raiz frontal, disco sem anel, boca mancha,
blush contato, franja capacete c/ mechas na testa,
sobrancelha ainda diagonal, opening prateleira/garra,
xray domo. Sem S25, 0.1 aberto.

**REBUILD_ZERO v27 (2026-12-28, sobre 0dbb2f3):** redesenho
no mesmo bloco unico, dose REBUILD_V27=1,4 julgada na folha
inteira (0/0,6/1,0/1,4 bakeadas e renderizadas Godot real
c/ reimport; 0,6/1,0 menores). Olho oval enorme/sobrancelha
diagonal, terco inferior longo, franja capacete c/ furo,
boca/nariz mancha: olho recolhe sem fechar, sobrancelha
achata em arco, mandibula/maca enchem redondas e testa
recolhe em curva unica, franja centro fecha o furo,
labios/nariz definem, rosa neutraliza. GLB 0f414134, gate
dois sentidos cmp limpo (default=final; HF_REBUILD_V27=0
reproduz 0dbb2f3 755cb63a; HF_REBUILD_ZERO=0 reproduz
2225729 65246ee9). Peca original sem afinar/encolher,
entrada max 110: funda 109,5 media 95,2 retirada 41,7
lateral 0,02 shaft_r 35,8, dobra 90/88,6/2,7. Diff vs base
neutra 1,42 perfil 1,28 media 2,14 funda 2,06 retirada
perfil 1,26 xray 0,57 opening 0,00 (%); ciclos c2/c5
retirada 1,44/2,66 sem acumulo; testes 7/7 exit 0,
FAILURES 0, 0 SCRIPT ERROR. Ganho modesto mas legivel.
Residual: aba raiz frontal, disco sem anel, boca mancha,
blush contato, franja capacete, sobrancelha ainda diagonal,
opening prateleira/garra, xray domo. Sem S25, 0.1 aberto.

**REBUILD_ZERO v28 (2026-12-28, sobre 69e313f):** redesenho
no mesmo bloco unico, dose REBUILD_V28=1,4 julgada na folha
inteira (0/0,6/1,0/1,4 bakeadas e renderizadas Godot real
c/ reimport; 0,6/1,0 menores). Aro branco sobre o olho,
sobrancelha diagonal brava, furo na franja, terco inferior
retangular: olho recolhe na vertical sem fechar,
sobrancelha achata (dentro sobe, fora desce), franja fecha
o furo no centro e abre nas laterais, terco inferior
afunila em curva unica c/ maca preservada, labios/nariz
definem, rosa neutraliza. GLB 589a7be7, gate dois sentidos
cmp limpo (default=final; HF_REBUILD_V28=0 reproduz 69e313f
0f414134; HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9).
Peca original sem afinar/encolher, entrada max 110: funda
109,5 media 95,2 retirada 41,7 lateral 0,02 shaft_r 35,8,
dobra 90/88,6/2,7. Diff vs base neutra 1,49 perfil 1,28
media 2,38 funda 2,20 retirada perfil 1,28 xray 0,61
opening 0,00 (%); ciclos c2/c5 retirada 2,06/0,56 sem
acumulo; testes 7/7 exit 0, FAILURES 0, 0 SCRIPT ERROR.
Ganho modesto mas legivel, nomeado como tal. Residual: aba
raiz frontal, disco sem anel, boca mancha, blush contato,
franja capacete, sobrancelha ainda diagonal, opening
prateleira/garra, xray domo. Sem S25, 0.1 aberto.

**REBUILD_ZERO v29 (2026-12-28, sobre 29a2f8b):** redesenho
no mesmo bloco unico, dose REBUILD_V29=1,4 julgada na folha
inteira (0/0,6/1,0/1,4 bakeadas e renderizadas Godot real
c/ reimport; 0,6/1,0 menores; passada mais fraca tambem
renderizada e superada). Sobrancelha c/ pico no centro
(dentro subiu demais nas rodadas), franja c/ ponta central
preta, olho-oculos c/ aro branco, mandibula retangular,
queixo recuado no perfil, boca minuscula (campo labial
~4 mm), nariz invisivel: dentro da sobrancelha desce e
fora sobe (arco calmo), franja centro sobe em arco sem
ponta, olho recolhe sem fechar, terco inferior afunila em
curva unica c/ maca preservada, queixo ganha frente no
perfil sem avancar boca/selo, labios alargam, nariz ganha
relevo/estreita, rosa neutraliza. GLB 35359444, gate dois
sentidos cmp limpo (default=final; HF_REBUILD_V29=0
reproduz 29a2f8b 589a7be7; HF_REBUILD_ZERO=0 reproduz
2225729 65246ee9). Peca original sem afinar/encolher,
entrada max 110: funda 109,5 media 95,2 retirada 41,7
lateral 0,02 shaft_r 35,8, dobra 90/88,6/2,7. Diff vs
base neutra 2,33 perfil 2,18 media 3,43 funda 3,20
retirada perfil 2,19 xray 1,02 opening 0,00 (%); ciclos
c2/c5 retirada 1,39/2,25 sem acumulo; testes 7/7 exit 0,
FAILURES 0, 0 SCRIPT ERROR. Ganho claro mas nao alto
fechado, nomeado como tal. Residual: aba raiz frontal,
disco sem anel, boca mancha, nariz fraco de frente,
blush contato, franja capacete c/ furo no topo, risco
preto na bochecha de perfil, opening prateleira/garra,
xray domo. Sem S25, 0.1 aberto.

**REBUILD_ZERO v30 (2026-12-28, sobre 83ef587):** redesenho
no mesmo bloco unico, dose REBUILD_V30=1,4 julgada na folha
inteira (0/0,6/1,0/1,4 bakeadas e renderizadas Godot real
c/ reimport; 0,6/1,0 menores). Franja capacete c/ ponta
central e furo no topo, olho-oculos pequeno c/ aro branco,
sobrancelha diagonal, nariz invisivel de frente, boca
mancha minuscula, mandibula larga retangular embaixo,
blush faixa: terco inferior afunila forte em curva unica
c/ maca/testa preservadas, queixo frente no perfil, franja
centro sobe sem ponta, olho abre maior sem fechar,
sobrancelha achata, nariz relevo/estreita c/ sombra,
labios alargam/definem, rosa neutraliza. GLB 42fca869,
gate dois sentidos cmp limpo (default=final;
HF_REBUILD_V30=0 reproduz 83ef587 35359444;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca
original sem afinar/encolher, entrada max 110: funda
109,5 media 95,2 retirada 41,7 lateral 0,02 shaft_r 35,8,
dobra 90/88,6/2,7. Diff vs base neutra 1,68 perfil 1,35
media 2,45 funda 2,28 retirada perfil 1,59 xray 0,66
opening 0,00 (%); ciclos c2/c5 retirada 0,84/0,96 sem
acumulo; testes 7/7 exit 0, FAILURES 0, 0 SCRIPT ERROR.
Ganho claro mas nao alto fechado, nomeado como tal.
Residual: aba raiz frontal, disco sem anel, boca mancha,
nariz fraco de frente, blush contato, franja capacete c/
furo no topo, risco preto na bochecha de perfil, opening
prateleira/garra, xray domo. Sem S25, 0.1 aberto.

**REBUILD_ZERO v31 (2026-12-28, sobre 81fe8c0):** redesenho
no mesmo bloco unico, dose REBUILD_V31=1,0 julgada no zoom
e na folha inteira (0/0,6/1,0/1,4 bakeadas e renderizadas
Godot real c/ reimport; 0,6 menor, 1,4 bojo na maca/arco
duplo de sobrancelha rejeitada; primeira passada maca +3/
franja centro -12 criava bojo/ponta central e foi corrigida
antes de julgar). Sobrancelha fio solto diagonal, aro
branco olho largo chato, nariz mancha rosa frente/bico
perfil, boca borrao sem linha, franja capacete borda reta
c/ furo, lados verticais/mandibula larga queixo chato:
mandibula afunila curva unica c/ maca preservada, queixo
redondo, testa recolhe, sobrancelha achata (dentro desce/
fora sobe), olho semicerrado menor, nariz recolhe/estreita
c/ mancha neutralizada, labios estreitos c/ linha forte,
franja centro desce leve em arco, blush neutraliza. GLB
6e364e36, gate dois sentidos cmp limpo (default=final;
HF_REBUILD_V31=0 reproduz 81fe8c0 42fca869;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca original
sem afinar/encolher, entrada max 110: funda 109,5 media
95,2 retirada 41,7 lateral 0,02 shaft_r 35,8, dobra
90/88,6/2,7. Diff vs base neutra 1,05 perfil 0,88 media
1,68 funda 1,43 retirada perfil 0,96 xray 0,44 opening
0,00 (%); ciclos c2/c5 retirada 1,96/0,47 sem acumulo;
testes 7/7 exit 0, FAILURES 0, 0 SCRIPT ERROR. Ganho
claro mas nao alto fechado, nomeado como tal. Residual:
aba raiz frontal, disco sem anel, boca ainda mancha,
nariz fraco de frente, blush contato, franja capacete c/
furo no topo, sobrancelha fio, opening prateleira/garra,
xray domo. Sem S25, 0.1 aberto.

**REBUILD_ZERO v32 (2026-12-28, sobre d4e0958):** redesenho
no mesmo bloco unico, dose REBUILD_V32=1,0 julgada no zoom
e na folha inteira (0/0,6/1,0/1,4 bakeadas e renderizadas
Godot real c/ reimport; 0,6 menor, 1,4 sobrancelha em V
brava/mandibula estreita demais rejeitada; primeira passada
c/ termos de topo/laterais do cabelo abria oval de escalpo
na testa e foi zerada antes de julgar). Sobrancelha fio
solto alta destacada do olho, olho largo/chato c/ aro
branco, nariz invisivel de frente/bico perfil, boca borrao
sem linha, terco inferior longo retangular, franja capacete
c/ furo, blush forte no contato: sobrancelha desce p/ perto
do olho em arco calmo, olho mais redondo/menos largo,
mandibula afunila curva unica c/ maca preservada e queixo
redondo, franja centro desce largo sem ponta, nariz recolhe
c/ sombra, linha da boca forte c/ mancha neutralizada, blush
neutraliza. GLB 7097f4cd, gate dois sentidos cmp limpo
(default=final; HF_REBUILD_V32=0 reproduz d4e0958 6e364e36;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca original
sem afinar/encolher, entrada max 110: funda 109,5 media
95,2 retirada 41,7 lateral 0,02 shaft_r 35,8, dobra
90/88,6/2,7. Diff vs base neutra 1,11 perfil 1,01 media
1,77 funda 1,59 retirada perfil 0,91 xray 0,45 opening
0,00 (%); ciclos c2/c5 retirada 0,81/0,55 sem acumulo;
testes 7/7 exit 0, FAILURES 0, 0 SCRIPT ERROR. Ganho claro
mas nao alto fechado, nomeado como tal. Residual: aba raiz
frontal, disco sem anel, boca ainda mancha, nariz fraco de
frente, blush contato, franja capacete c/ furo no topo,
sobrancelha fio, opening prateleira/garra, xray domo. Sem
S25, 0.1 aberto.

v33 (2026-12-28, sobre 31457e8, desenho unico REBUILD_V33=1,0
mesmo bloco; variantes 0/0,6/1,0/1,4 Godot real reimport, 0,6
menor, 1,4 sobrancelha diagonal/ponta franja rejeitada; 1a
passada dentro sobrancelha -10 virava V brava, corrigido p/
-4 antes de julgar): afunilamentos deixaram terco inferior
longo/estreito e rosto comprido, olho meia-lua achatado,
sobrancelha fio alta, franja capacete c/ furo, nariz
invisivel de frente, boca borrao, blush contato: mandibula/
queixo enchem em curva unica (curto/redondo sem gordinho),
testa recolhe leve, olho abre mais redondo, sobrancelha
desce em arco calmo, franja centro desce largo fechando o
furo, nariz ganha relevo, labios/linha definem, rosa
neutraliza. Termos topo/laterais cabelo seguem zerados
(teto escalpo). GLB 9f6ee63d, gate dois sentidos cmp limpo
(default=final; HF_REBUILD_V33=0 reproduz 31457e8 7097f4cd;
HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca original
sem afinar/encolher, entrada max 110: funda 109,5 media
95,2 retirada 41,7 lateral 0,02 shaft_r 35,8, dobra
90/88,6/2,7. Diff vs base neutra 1,07 perfil 0,93 media
1,74 funda 1,51 retirada perfil 0,90 xray 0,41 opening
0,00 (%); ciclos c2/c5 retirada 1,61/0,40 sem acumulo;
testes 7/7 exit 0, FAILURES 0, 0 SCRIPT ERROR. Ganho claro
mas nao alto fechado, nomeado como tal. Residual: aba raiz
frontal, disco sem anel, boca ainda mancha, nariz fraco de
frente, blush contato, franja capacete c/ furo no topo,
sobrancelha fio, opening prateleira/garra, xray domo. Sem
S25, 0.1 aberto.

v34 (2026-12-28, sobre 9f86455, desenho unico REBUILD_V34=1,0
mesmo bloco; variantes 0/0,6/1,0/1,4 Godot real reimport, 0,6
menor, 1,4 mandibula quadrada/sobrancelha fragmentada
rejeitada): olho oval enorme c/ branco lateral, sobrancelha
fio diagonal brava, maca bojo na altura do olho e terco
inferior longo/estreito, franja capacete c/ furo, nariz
invisivel de frente, boca borrao, blush contato: oval curto
(mandibula/queixo cheios, maca recolhe, tempora volta em
curva unica), olho recolhe sem fechar, sobrancelha achata
em arco calmo (dentro sobe/fora desce), franja abre em arco,
nariz recolhe/alarga, labios/linha definem, rosa neutraliza.
GLB e60615cf, gate dois sentidos cmp limpo (default=final;
HF_REBUILD_V34=0 reproduz 9f86455 9f6ee63d; HF_REBUILD_ZERO=0
reproduz 2225729 65246ee9). Peca original sem afinar/
encolher, entrada max 110: funda 109,5 media 95,2 retirada
41,7 lateral 0,02 shaft_r 35,8, dobra 90/88,6/2,7. Diff vs
base neutra 1,41 perfil 0,87 media 2,07 funda 2,06 retirada
perfil 1,00 xray 0,43 opening 0,00 (%); ciclos c2/c5 retirada
1,64/1,05 sem acumulo; testes 7/7 exit 0, FAILURES 0, 0
SCRIPT ERROR. Ganho claro mas nao alto fechado, nomeado como
tal. Residual: aba raiz frontal, disco sem anel, boca ainda
mancha, nariz fraco de frente, blush contato, franja
capacete c/ furo no topo, sobrancelha fio, opening
prateleira/garra, xray domo. Sem S25, 0.1 aberto.

v35 (2026-12-28, sobre aae12d5, desenho unico REBUILD_V35=1,0
mesmo bloco; variantes 0/0,6/1,0/1,4 Godot real reimport, 0,6
menor, 1,4 queixo pontudo/estreito rejeitada): mandibula
retangular de lados verticais e queixo chato/largo, degrau de
maca, sobrancelha fragmentada diagonal, olho c/ branco
lateral, franja capacete c/ furo no topo, nariz ausente, boca
borrao: terco inferior afunila em curva unica c/ maca
preservada e queixo redondo, franja fecha o furo no centro,
olho mais redondo, sobrancelha achata, nariz relevo/estreita,
labios/linha definem, rosa neutraliza. GLB 603ee093, gate dois
sentidos cmp limpo (default=final; HF_REBUILD_V35=0 reproduz
aae12d5 e60615cf; HF_REBUILD_ZERO=0 reproduz 2225729
65246ee9). Peca original sem afinar/encolher, entrada max 110:
funda 109,5 media 95,2 retirada 41,7 lateral 0,02 shaft_r
35,8, dobra 90/88,6/2,7. Diff vs base neutra 1,00 perfil 0,86
media 1,47 funda 1,36 retirada perfil 1,06 xray 0,47 opening
0,00 (%); ciclos c2/c5 retirada 1,14/0,65 sem acumulo; testes
7/7 exit 0, FAILURES 0, 0 SCRIPT ERROR. Ganho claro mas nao
alto fechado, nomeado como tal. Residual: aba raiz frontal,
disco sem anel, boca ainda mancha, nariz fraco de frente,
blush contato, franja capacete c/ furo no topo, sobrancelha
fragmentada, opening prateleira/garra, xray domo. Sem S25,
0.1 aberto.

v36 (2026-12-28, sobre 080aa45, desenho unico REBUILD_V36=1,0
mesmo bloco; variantes 0/0,6/1,0/1,4 Godot real reimport, 0,6
menor, 1,4 mandibula quadrada/sobrancelha triste rejeitada;
primeira passada franja centro descendo criava pico viuva e
dentro da sobrancelha descendo lia brava, corrigidos antes de
julgar): sobrancelha fio fragmentado diagonal, franja capacete
c/ furo de testa, olho c/ aro branco, terco inferior longo,
boca borrao, nariz ausente: sobrancelha dentro sobe/fora desce
em arco calmo, franja centro sobe em arco sem ponta, olho
recolhe sem fechar, mandibula/queixo enchem curtos/redondos c/
maca recolhendo leve, nariz recolhe/alarga, labios/linha
definem, rosa neutraliza. GLB ae6c106c, gate dois sentidos cmp
limpo (default=final; HF_REBUILD_V36=0 reproduz 080aa45
603ee093; HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca
original sem afinar/encolher, entrada max 110: funda 109,5
media 95,2 retirada 41,7 lateral 0,02 shaft_r 35,8, dobra
90/88,6/2,7. Diff vs base neutra 1,16 perfil 0,92 media 1,65
funda 1,64 retirada perfil 1,19 xray 0,49 opening 0,00 (%);
ciclos c2/c5 retirada 1,58/1,20 sem acumulo; testes 7/7 exit 0,
FAILURES 0, 0 SCRIPT ERROR. Ganho claro mas nao alto fechado,
nomeado como tal. Residual: aba raiz frontal, disco sem anel,
boca ainda mancha, nariz fraco de frente, blush contato,
franja capacete c/ furo no topo, sobrancelha fio, opening
prateleira/garra, xray domo. Sem S25, 0.1 aberto.

v37 (2026-12-28, sobre d76bcac, desenho unico REBUILD_V37=1,0
mesmo bloco, variantes 0/0,6/1,0/1,4 Godot real reimport;
0,6 menor, 1,4 mandibula quadrada rejeitada): rosto longo/
estreito retangular, queixo comprido, sobrancelha fio alta,
franja capacete c/ furo no topo, nariz ausente, boca borrao:
mandibula/maca alargam em curva unica (oval curto sem
gordinho), testa recolhe, queixo recolhe no perfil, franja
centro desce fechando o furo largo sem ponta, olho abre leve,
sobrancelha achata, labios/linha definem, rosa neutraliza.
GLB fa0bf4fe, gate dois sentidos cmp limpo (default=final;
HF_REBUILD_V37=0 reproduz d76bcac ae6c106c; HF_REBUILD_ZERO=0
reproduz 2225729 65246ee9). Peca original sem afinar/encolher,
entrada max 110: funda 109,5 media 95,2 retirada 41,7 lateral
0,02 shaft_r 35,8, dobra 90/88,6/2,7. Diff vs base neutra
1,14 perfil 0,89 media 1,59 funda 1,52 retirada perfil 0,95
xray 0,44 opening 0,00 (%); ciclos c2/c5 retirada 1,63/1,35
sem acumulo; testes 7/7 exit 0, FAILURES 0, 0 SCRIPT ERROR.
Ganho claro mas nao alto fechado, nomeado como tal. Residual:
aba raiz frontal, disco sem anel, boca ainda mancha, nariz
fraco de frente, blush contato, franja capacete c/ furo no
topo, sobrancelha fio, opening prateleira/garra, xray domo.
Sem S25, 0.1 aberto.

v38 (2026-12-28, sobre f3e187f, desenho unico REBUILD_V38=1,0
mesmo bloco, variantes 0/0,6/1,0/1,4 Godot real reimport;
0,6 menor, 1,4 estreita/sobrancelha triste rejeitada):
mandibula quadrada/longa embaixo, queixo chato, olho oval c/
branco lateral, sobrancelha fio alta, franja capacete c/
furo, nariz ausente, boca borrao: terco inferior afunila em
curva unica c/ maca preservada, queixo ganha frente no
perfil, olho recolhe sem fechar, sobrancelha achata/desce,
franja sobe em arco, nariz relevo/estreita, labios/linha
definem, rosa neutraliza. GLB 59990151, gate dois sentidos
cmp limpo (default=final; HF_REBUILD_V38=0 reproduz f3e187f
fa0bf4fe; HF_REBUILD_ZERO=0 reproduz 2225729 65246ee9). Peca
original sem afinar/encolher, entrada max 110: funda 109,5
media 95,2 retirada 41,7 lateral 0,02 shaft_r 35,8, dobra
90/88,6/2,7. Diff vs base neutra 0,98 perfil 0,94 media
1,55 funda 1,38 retirada perfil 1,25 xray 0,49 opening 0,00
(%); ciclos c2/c5 retirada 1,24/0,74 sem acumulo; testes 7/7
exit 0, FAILURES 0, 0 SCRIPT ERROR. Ganho claro mas nao alto
fechado, nomeado como tal. Residual: aba raiz frontal,
disco sem anel, boca ainda mancha, nariz fraco de frente,
blush contato, franja capacete c/ furo no topo, sobrancelha
fio, opening prateleira/garra, xray domo. Sem S25, 0.1
aberto.

v39 (2026-12-28, sobre 25b407e, desenho unico REBUILD_V39=1,0
mesmo bloco, variantes 0/0,6/1,0/1,4 Godot real reimport;
0,6 menor, 1,4 olho grande/sobrancelha brava/ponta viuva
rejeitada): mandibula quadrada lados verticais, queixo chato
largo de frente e prateleira pontuda no perfil, sobrancelha
triste dentro alto, olho pequeno oval, franja reta capacete
c/ furo, nariz bico, boca borrao: terco inferior afunila em
curva unica c/ maca preservada, queixo recolhe no perfil,
sobrancelha dentro desce/fora sobe em arco calmo, olho abre
mais redondo, franja centro desce largo sem ponta, nariz
recolhe/estreita, labios/linha definem, rosa neutraliza.
GLB e8d26871, gate dois sentidos cmp limpo (default=final;
HF_REBUILD_V39=0 reproduz 25b407e 59990151; HF_REBUILD_ZERO=0
reproduz 2225729 65246ee9). Peca original sem afinar/encolher,
entrada max 110: funda 109,5 media 95,2 retirada 41,7 lateral
0,02 shaft_r 35,8, dobra 90/88,6/2,7. Diff vs base neutra
1,09 perfil 1,00 media 1,59 funda 1,45 retirada perfil 0,96
xray 0,47 opening 0,00 (%); ciclos c2xc5 retirada 0,81 sem
acumulo, baba camada+fios visiveis; testes 7/7 exit 0,
FAILURES 0, 0 SCRIPT ERROR. Ganho claro mas nao alto fechado,
nomeado como tal. Residual: aba raiz frontal, disco sem anel,
boca ainda mancha, nariz fraco de frente, blush contato,
franja capacete c/ furo no topo, sobrancelha fio, opening
prateleira/garra, xray domo. Sem S25, 0.1 aberto.

v40 residual-donos (2026-12-28, sobre cf34c7d, sem dose de
oval): aba raiz/disco era EXT_SIDE/UP 12/14 subindo a secao
original p/ olho/nariz + leque da raiz; EXT 0/0 centra o
disco sob os labios (olhos livres media/funda), ROOT_CLAMP
45mm/k0,85 recolhe leque alem do plano sem afinar secao.
Cap 38/42, lift0,35, gather0, EXT20 e ROOT_CUT 70/90
renderizados e rejeitados (quase iguais/pior/hollow).
Cap de escalpo assado REBUILD_V40=1,0 (pele y1672-1692 sob
franja -> cor cabelo) fecha furo claro do topo sem mover
franja. GLB 0700c15b, gate cmp limpo (default=final;
HF_REBUILD_V40=0 reproduz cf34c7d e8d26871; ZERO=0
reproduz 2225729 65246ee9). Peca original entrada max110
funda109,5 media95,2 retirada41,7 lateral0,02 shaft_r35,8
dobra90/88,6/2,7. Diff media frente5,69 funda6,32 perfil
4,95 retirada0,98 xray7,38 opening0,00 (%). Testes7/7.
Residual: aba/espinho raiz menor, disco sem anel completo,
boca mancha, nariz fraco, blush contato, franja capacete,
sobrancelha fio, opening prateleira/garra, xray domo.
Sem S25, 0.1 aberto.

v41 residual-donos2 (2026-12-28, sobre a141d82, sem dose de
oval): ROOT_CLAMP 45->30mm/k0,95 recolhe aba da raiz frontal
sem afinar secao (clamp20 encurtava haste, BALL_HIDE 2/3
serrilhava, ROOT_CUT55 hollow, cap36/40 e EXT6 sutis/pior,
renderizados e rejeitados). REBUILD_V41=1,0: cap escalpo
estende (y1658-1682, |x|58/78), labios/linha definem, sombra
lateral nariz, blush/mancha neutralizam, sobrancelha engrossa
(sy+0,28); doses 0,6/1,0/1,4 bakeadas/renderizadas, 1,0
julgada (1,4 sobrancelha grossa/cap faixa preta). GLB
3aa89a27, gate cmp limpo (default=final; HF_REBUILD_V41=0
reproduz a141d82 0700c15b; ZERO=0 reproduz 2225729
65246ee9). Peca original entrada max110 funda109,5 media95,2
retirada41,7 lateral0,02 shaft_r35,8 dobra90/88,6/2,7. Diff
neutra0,76 media1,81 funda2,10 perfil1,60 retirada0,43
xray2,04 opening0,00 (%); ciclos c2xc5 sem acumulo visivel
(diff saliva/jitter), testes 7/7 FAILURES0 0 SCRIPT ERROR.
Residual: aba/espinho raiz menor, disco sem anel completo,
boca mancha, nariz fraco de frente, blush contato, franja
capacete, sobrancelha fio, opening prateleira/garra, xray
domo. Sem S25, 0.1 aberto.

v42 residual-donos3 (2026-12-28, sobre 4a94096): Lucas "ainda
tem algo estranho no rosto, olhe a referencia" -- folha alvo x
atual nomeou 5 diferencas (moldura cabelo capacete/laterais
curtas, olho redondo coruja, rosto largo/queixo fraco, nariz
ausente/boca borrao, blush mascara); maior = moldura: _side
acumulou +146 mm de subida e -62 mm de largura nas v17-v25.
REBUILD_V42=1,0 devolve laterais descendo emoldurando (-58 mm
de subida, +14 mm largura) e ponta central da franja descendo
sobre o cap v40/41; doses 0,6/1,0/1,4 bakeadas/renderizadas,
1,0 julgada (1,4 ponta baixa/lateral cobre bochecha). GLB
b04ef6a0, gate cmp limpo (HF_REBUILD_V42=0 reproduz 4a94096
3aa89a27; ZERO=0 reproduz 2225729 65246ee9). Runtime: leque
da raiz recolhe radial (ROOT_FAN_MM 36 longe do selo, clamp
axial 60; fan38c30/fan36c45/fan40c45/fan36c75/fan34c60
renderizados, fan36c60 julgado) sem afinar secao; baba acumula
por penetracao (_saliva_coat exponencial >60 mm: retirada
c1 0,19 c2 0,36 c5 0,67) e seca fora da boca a 0,008/s
(30 s: -0,24), SALIVA_COAT=0 volta. Peca original entrada
max110 funda109,5 media95,2 retirada41,7 lateral0,02
shaft_r35,8 dobra90/88,6/2,7; testes 7/7 FAILURES0 (teste
baba atualizado p/ criterio gradual). Residual: olho coruja,
disco sem anel, boca mancha, nariz fraco, blush contato,
franja ainda capacete, opening prateleira/garra, xray domo.
Sem S25, 0.1 aberto.

v43 olho-amendoa (2026-12-28, sobre b02b545): proxima maior
diferenca da folha alvo x atual = olho redondo coruja c/ iris
cheia e branco nos cantos (sy do olho tinha acumulado ~1,19).
REBUILD_V43=1,0: escala Y olho/cilio/socket recolhe
(-0,34/-0,30/-0,30), X -0,075, cilio desce 2,6 mm, iris
amendoa repintada nas coordenadas finais (rx9,6/ry5,9, faixa
de cilio pintada cobrindo topo, linha palpebra inferior,
cantos quentes sem branco) + nariz/boca separados (ponta,
narinas, faixa de pele neutralizando rosa entre os dois).
Doses 0,6/1,0/1,4 bakeadas/renderizadas Godot real reimport;
1,0 julgada (0,6 menor, 1,4 olho fechando/sonolento). GLB
d9a83584, gate dois sentidos cmp limpo (default=final;
HF_REBUILD_V43=0 reproduz b02b545 b04ef6a0; ZERO=0 reproduz
2225729 65246ee9). Baba gradual preservada no loop (coat
retirada c1 0,19 c2 0,36 c5 0,67; fora 30 s -0,24, 90 s
0,15), ciclos sem acumulo. Peca original entrada max110
funda109,5 media95,2 retirada41,7 lateral0,02 shaft_r35,8
dobra90/88,6/2,7; diff neutra0,87 media1,62 funda1,39
opening0,00; testes 7/7 FAILURES0 0 SCRIPT ERROR. Residual:
disco sem anel, boca mancha, nariz ainda fraco, blush
contato, franja capacete, sobrancelha fio, opening
prateleira/garra, xray domo. Sem S25, 0.1 aberto.

v44 nariz-boca-blush (2026-12-28, sobre 94c863b): proxima
maior diferenca da folha alvo x atual = nariz/boca fundidos
numa mascara rosa e blush faixa no contato (pintura COLOR_0
acumulada + neutralizacoes parciais). REBUILD_V44=1,0
repinta a zona frontal num desenho unico: pele limpa,
blush oval lateral sob o olho (|x|40/y1617), nariz pequeno
(ponta/narinas/sombra lateral, alarga leve em geometria),
faixa de pele entre nariz e boca, dois labios estreitos +
linha forte. Doses 0,6/1,0/1,4 bakeadas/renderizadas Godot
real reimport; 1,0 julgada (0,6 menor, 1,4 blush mascara
voltando). GLB 37b67543, gate dois sentidos cmp limpo
(default=final; HF_REBUILD_V44=0 reproduz 94c863b d9a83584;
ZERO=0 reproduz 2225729 65246ee9). Baba gradual preservada
no loop (coat retirada c1 0,19 c2 0,36 c5 0,67), ciclos sem
acumulo. Peca original entrada max110 funda109,5 media95,2
retirada41,7 lateral0,02 shaft_r35,8 dobra90/88,6/2,7;
diff neutra1,65 media1,60 funda1,50 perfil0,74 retirada0,53
xray0,35 opening0,00; testes 7/7 FAILURES0 0 SCRIPT ERROR.
Residual: disco sem anel, boca ainda pequena/palida, nariz
fraco, blush contato, franja capacete, sobrancelha fio,
opening prateleira/garra, xray domo. Sem S25, 0.1 aberto.

v45 cabelo-moldura (2026-12-28, sobre a7e2dd9): maior
estranho restante da folha alvo x atual = moldura do cabelo
capacete/cartola, laterais curtas desfiadas. REBUILD_V45=1,0
devolve laterais descendo retas emoldurando ate a mandibula
(_side -40mm subida/-10mm estreitamento acumulados); baixar
topo/picos/cartola abria oval escuro no topo e foi zerado.
Doses 0,6/1,0/1,4 Godot real reimport; 1,0 julgada. Lucas
11:10: referencia 3D de formato = a propria Hibana fonte
neutra (base limpa), boca abrindo/funcionando no jogo; folha
fonte x atual mesma camera em scratch cabelo-moldura --
fonte tem laterais longas, rosto mais largo/redondo, olho
grande; recuperar esse formato sem perder boca/selo/contato/
baba gradual/peca 110. GLB 39c6554f, gate V45=0 reproduz
a7e2dd9 37b67543, ZERO=0 reproduz 2225729 65246ee9. Peca
original max110 funda109,5 media95,2 retirada41,7 lateral
0,02 shaft_r35,8 dobra90/88,6/2,7; diff neutra1,53 media
2,41 funda2,32 perfil3,79 retirada4,10 xray1,75 opening0,00.
Residual: disco sem anel, boca mancha, nariz fraco, blush
contato, franja capacete, sobrancelha fio, opening
prateleira/garra, xray domo. Sem S25, 0.1 aberto.

v46 hibana-fonte (2026-12-28, sobre 9d582c2): Lucas 11:10/
11:22 alvo 3D = propria Hibana fonte, proposta migrar pro
modelo dela + garganta/abertura. Folha fonte x atual mesma
camera (scratch hibana-fonte-v46): fonte ganha rosto largo/
redondo, olho grande azul, cabelo branco longo, boca abre;
perde selo centrado (disco fora do centro, laminas de cabelo
clipam), opening (bandas nao partem, sem sulco/vagina,
maos nao abrem; perfil liso sem prateleira) e peitos H16
(fonte menor, bico ponto rosa; atual maior/redondo estacionado).
Inventario migracao: fonte 939 nodes/37 prims/17,1MB tem
shortened/opening/pulled_down; falta nadega_massa, morphs
cabeca (palpebra/bochecha/sorriso/boca_abre/boca_haste),
boca.fonte/anel, morphs pelve -- portar = refazer bake
inteiro sobre fonte (garganta/canal/selo/baba sao runtime,
portam; morphs/malhas autoradas nao). Nao integrado como
migracao: folha perde opening/peitos/selo. Passo seguro
v46 REBUILD_V46=1,0 recupera largura/redondo/olho da fonte
no bloco atual sem tocar boca; doses 0,6/1,0/1,4 Godot real,
1,0 julgada. GLB ce271e55 gate V46=0 reproduz 9d582c2
39c6554f, ZERO=0 reproduz 2225729 65246ee9. Baba gradual
coat c1 0,19 c2 0,36 c5 0,67 fora30s -0,24. Peca original
max110 funda109,5 media95,2 retirada41,7 lateral0,02
shaft_r35,8 dobra90/88,6/2,7; diff neutra1,39 media2,50
funda2,34 perfil1,89 retirada2,27 xray0,84 opening0,00;
testes 7/7 FAILURES0 0 SCRIPT ERROR. Residual: ainda longe
da fonte (cabelo preto curto, olho marrom pequeno), disco
sem anel, boca mancha, franja capacete, opening prateleira/
garra, xray domo. Sem S25, 0.1 aberto.

**MIGRACAO HIBANA FONTE (2026-12-28, ordem de Lucas):** etapa final
`migra_hibana_fonte.py` no fim do bake: forma da `hibana.base.glb`
intacta (rosto/cabelo longo/peitos/opening da fonte) + funcional
transplantado do GLB pre-migracao (boca.fonte/anel DZ48/SX1,95/DY5
julgados na folha, morphs cabeca/nadega/opening por NN, delta de
repouso peito H16/nadega mascarado, cabelo preto/olho marrom).
Garganta/canal/selo/baba gradual sao runtime e portam. Default
`a73a54ee`; `HF_MIGRA=0` reproduz `ad4d319`/`ce271e55`
byte-identico. Medidas funda 109,6/media 95,3/retirada 41,8,
lateral 0,11, testes 7/7, baba coat c1 0,19/c2 0,36/c5 0,67.
Residual: placa de cabelo longo no perfil blow, boca oval larga,
selo sem anel completo, opening maos palidas.

**MIGRA_V2 cabelo/selo/boca/pele/olho (2026-12-28, sobre `80851fa`,
Lucas 12:30 boca abrindo demais + rosto branco + esclera verde):**
sonda pos-drive provou a placa do perfil = `hair.front.004`
(mesh5, folha plana z~0,165 em toda altura, pesos queixo/
sobrancelha); curva a folha em volta da cabeca (z recua com |x|,
mechas abaixo do queixo recuam/abrem, franja/topo intactos).
Morph do anel abria 132 mm (SX1,95 sobre delta largo) = oval
larga; delta anel x0,55/y0,82, boca.fonte x0,85/y0,75, morphs
cabeca boca_abre x0,55/boca_haste x0,70. Rosto branco: runtime
usa COLOR_0 como albedo em skin.face.*/skin.lips e a fonte nao
tinha COLOR_0; pintado tom da malha anterior + blush oval +
labio rosa. Olho: texturas emit_eye_white/emit_eyes azul-
esverdeadas recoloridas (esclera branca, iris marrom), factor
branco. Doses 0,6/1,0/1,4 Godot real reimport; 1,0 julgada
(0,6 placa/oval residuais, 1,4 boca fechando demais). Default
GLB `1ff13e86`; `MIGRA_V2=0` reproduz `80851fa`/`a73a54ee`
byte-identico, `HF_MIGRA=0` reproduz `ce271e55`. Funda
109,6/media 95,3/retirada 41,8, lateral 0,11; baba coat
c1 0,19/c2 0,36/c5 0,67, fora 30s -0,24; opening/peitos
diff 0,00%; testes 7/7 FAILURES 0. Residual: anel ainda oval
menor, rosto rosado vs corpo, iris ambar, opening maos
palidas. Sem S25, 0.1 aberto.

**MIGRA_V3 anel redondo/rosto/iris (2026-12-28, sobre `47581af`):**
anel cheio media 94,6x54,8mm contra haste ~71,6mm (oval
horizontal sem selo redondo); delta anel x0,34/y1,22 pra
~77x70mm. Rosto rosado vs corpo: base COLOR_0 menos rosa +
blush 0,20->0,12. Iris ambar -> marrom escuro. Doses
0,6/1,0/1,4 Godot real reimport; 1,0 julgada (0,6 menor,
1,4 oval alta demais). Tint de mao bakeado rejeitado: COLOR_0
e mascara do overlay e vira faixa preta no opening; tint
runtime fica, maos palidas residual. Default GLB `8676f867`;
`MIGRA_V3=0` reproduz `47581af`/`1ff13e86` byte-identico.
Funda 109,6/media 95,3/retirada 41,8, lateral 0,11; baba
coat c1 0,19/c2 0,36/c5 0,67, fora 30s -0,24; opening/
peitos diff 0,00%. Residual: anel ainda oval rosa, boca
mancha, maos palidas opening, xray domo. Sem S25, 0.1 aberto.

**MIGRA_V4 selo/anel/boca (2026-12-28, sobre `4fb1736`, Lucas
13:11 boca nao selando):** dono: morph do anel abria pra cima
(centro y1598 vs labio y1580, 77x70mm, x+5,5) = oval rosa acima
da haste com vao; anel z107-118 atras dos labios z138-156.
Topo do morph recolhe x0,55/base desce x1,10, recentra
x-5,5mm, avanca z+8mm (z+24 virou placa branca no perfil,
rejeitado), COLOR_0 anel/labios dessaturado, labio fonte com
linha central em vez de mancha plana. Doses 0,6/1,0/1,4 Godot
real reimport; 1,0 julgada (1,4 anel pequeno/palido). Default
GLB `edfe17d5`; `MIGRA_V4=0` reproduz `4fb1736`/`8676f867`
byte-identico. Funda 109,6/media 95,3/retirada 41,8, lateral
0,11; baba coat c1 0,19/c2 0,36/c5 0,67, fora30s -0,24;
opening/peitos diff 0,00%; testes 7/7 FAILURES 0. Residual:
selo ainda nao anel labial completo, maos palidas opening,
xray domo. Sem S25, 0.1 aberto.

**MIGRA_V5 selo completo (2026-12-28, sobre `117dded`):** dono
medido: anel cheio 77x59mm contra haste ~71,6mm -- topo/base
dentro da peca, so arco lateral palido lia, sem anel labial.
Delta do morph x1,35/y2,0 fecha circulo ~87x93mm ao redor da
haste original e COLOR_0 devolve saturacao labial. Doses
0,6/1,0/1,4 + forte Godot real reimport; forte julgada (arco
labial maior/rosa media+funda, perfil sem placa nova).
Default GLB `bb6d40e8`; `MIGRA_V5=0` reproduz
`117dded`/`edfe17d5` byte-identico. Funda 109,6/media
95,3/retirada 41,8, lateral 0,11; baba coat c1 0,19/c2
0,36/c5 0,67, fora30s -0,24; neutra/opening/peitos diff
0,00%; testes 7/7 FAILURES 0. Residual: base do anel ainda
coberta pela aba da raiz, maos palidas opening, xray domo.
Sem S25, 0.1 aberto.

**MIGRA_V7 placa rosa do perfil (2026-12-28, sobre `0ad767d`):**
sonda hide pos-drive provou o dono = `boca_anel` (sem ele a placa
some e o perfil limpa; sem `boca_fonte` fica; nomes Godot com
underscore). Delta z do morph (+82mm) era calibrado p/ emergir do
repouso pre-migracao; na fonte o repouso ja esta z115-126 (DZ48) e
a dose ~0,85 punha o anel z~190, ~34mm a frente dos labios z156 =
placa/donut flutuando no perfil. Delta z x0,652 (dose 0,6 de 0,58
julgada entre 0,6/0,8/1,0/1,4: 0,8+ enterra o anel e sobra espinho
rosa ao lado do nariz), abertura x/y intacta. Default GLB
`e9743b3f`; `MIGRA_V7=0` reproduz `0ad767d`/`bb6d40e8`
byte-identico. Funda 109,6/media 95,3/retirada 41,8, lateral
0,11; baba coat c1 0,19/c2 0,36/c5 0,67, fora30s -0,24;
neutra/opening/peitos diff 0,00%; testes 7/7 FAILURES 0.
Residual: espinhos rosas pequenos na borda do anel no perfil,
maos palidas opening, xray domo. Sem S25, 0.1 aberto.

**MIGRA_V8 espinhos + mira centro (2026-12-28, sobre `c654b34`,
Lucas 14:56 peca fora do centro de frente):** sonda hide pos-drive
provou o dono das lascas rosas = folha `skin.lips` da boca.fonte
(prim0 z164-171, a frente do plano labial z156; sem ela somem,
sem boca.anel/bolsa ficam; suavizar delta nao removia). Delta do
morph da folha recua 14mm em z (repouso/lip_c intactos). Mira:
centro medido folha y1591 vs anel cheio y1588 vs labios cabeca
y1580-1583 = mira alta; `AIM_CENTER_DY_MM=-6` default desce
entrada+lip_c juntos (0/-3/-6/-9 na folha, -6 julgada, -9 baixo
demais; =0 volta). Doses V8 0,6/1,0/1,4 Godot real reimport;
1,0 julgada. Default GLB `6d54ba55`; `MIGRA_V8=0` reproduz
`c654b34`/`e9743b3f` byte-identico. Funda 109,6/media 95,3/
retirada 41,8, lateral 0,11; baba coat c1 0,19/c2 0,36/c5 0,67,
fora30s -0,24; neutra/opening/peitos diff 0,00%; testes 7/7
FAILURES 0. Residual: lascas menores na borda, maos palidas
opening, xray domo. Sem S25, 0.1 aberto.

**MIGRA_V9 lasca rosa = lingua (2026-12-28, sobre `e19cc24`):**
sonda hide pos-drive provou o dono da lasca rosa ao lado da haste
na funda de frente = lingua da cabeca (mesh7 prim7 tongue, 82mm
contra haste ~72mm; hide boca.fonte/anel/skin.lips a lasca fica,
hidesurf=tongue some; recuar delta da folha/estreitar morph nao
removia). Lingua estreita x0,70, recua 10mm e desce 4mm sob a
haste. Doses 0,6/1,0/1,4 Godot real reimport; 1,0 julgada.
Default GLB `b1d46f50`; `MIGRA_V9=0` reproduz `e19cc24`/`6d54ba55`
byte-identico. Funda 109,6/media 95,3/retirada 41,8, lateral
0,11; baba coat c1 0,19/c2 0,36/c5 0,67, fora30s -0,24;
neutra/opening/peitos diff 0,00%; testes 7/7 FAILURES 0.
Residual: linhas rosas menores na media (folha), maos palidas
opening, xray domo. Sem S25, 0.1 aberto.

**MIGRA_V10 linhas rosas na media (2026-12-28, sobre `04b64c1`):**
sonda hide pos-drive provou o dono = folha `skin.lips` da
boca.fonte + bolsa (sem boca_fonte somem; sem anel/lingua/
skin.lips da cabeca ficam). Morph cheio punha a folha z170/
x+37 assimetrico, a frente do plano labial z156 e fora da
haste = linhas rosas ao lado na media/funda. Delta do morph
das duas prims recua 24mm em z e estreita 0,45 em x
(repouso/lip_c/mira intactos); anel segue selando. Doses
0,6/1,0/1,4 + bolsa Godot real reimport; 1,0+bolsa julgada
(linhas somem media/funda/perfil, retirada igual). Default
GLB `599cc2be`; `MIGRA_V10=0` reproduz `04b64c1`/`b1d46f50`
byte-identico. Funda 109,6/media 95,3/retirada 41,8,
lateral 0,11; baba coat c1 0,19/c2 0,36/c5 0,67, fora30s
-0,24; neutra/opening/peitos diff 0,00%; testes 7/7
FAILURES 0. Residual: maos palidas opening, xray domo.
Sem S25, 0.1 aberto.

**MIGRA_V24+SEAL_V24 selo arcos sem anel completo (2026-12-28,
sobre `abf9bda`):** sonda hide pos-drive provou os arcos =
`boca_anel` (sem ele somem media/funda/perfil). Raio mediano do
anel na dose real media 32,5mm/funda 31mm dentro da haste
34,2/38,7mm = so laterais emergiam; squeeze v22 encolhia a dose
na haste grossa. Bake: centro do anel desce 4mm, delta radial
x+10%/y+14%, COLOR_0 satura p/ labio (dose cheia lia donut
palido). Runtime `SEAL_V24`: dose sobe com a grossura medida,
coeficiente 0,6 = dose julgada (0,3 fraca, 1,0 donut rosa oval
rejeitada). Doses bake 0,6/1,0/1,4 + runtime 0/0,3/0,6/1,0
Godot real reimport; bake 1,0 + runtime julgada. Default GLB
`82909084`; `MIGRA_V24=0` reproduz `abf9bda`/`599cc2be`
byte-identico (cmp), `SEAL_V24=0` volta ao squeeze. Funda
109,6/media 95,3/retirada 41,8, lateral 0,11, peca original/110;
baba coat c1 0,19/c2 0,36/c5 0,67, fora30s -0,24; rosto/
opening/peitos diff 0,00%; testes 7/7 FAILURES 0. Residual:
anel ainda nao e circulo labial perfeito (base coberta pela
haste/raiz), aresta coxa/labio sombra opening. Sem S25, 0.1
aberto.

**MIGRA_V25 base do anel coberta (2026-12-28, sobre `2b7cb34`):**
topo/laterais do anel liam selo, arco inferior ficava atras do
toco externo. Lift maior (0,45-0,65) subia a haste p/ o olho,
fan24 afinava (rejeitados na folha). Bake: so o arco inferior
do delta avanca ao plano labial (+19,6mm no fundo) e abre p/
baixo (+14%), topo intacto sem donut; runtime clamp axial da
raiz 60->30mm encurta o toco. Doses bake 0,6/1,0/1,4 Godot real
reimport; 1,4 + clamp30 julgada (base emerge media/funda,
perfil sem placa, retirada igual). Default GLB `cf0e0280`;
`MIGRA_V25=0` reproduz `2b7cb34`/`82909084` byte-identico (cmp),
`ROOT_CLAMP_MM=60` volta. Funda 109,6/media 95,3/retirada 41,8,
lateral 0,11, peca original/110; baba coat c1 0,19/c2 0,37/
c5 0,67, fora30s -0,24; opening diff 0,000%; testes 7/7
FAILURES 0. Residual: anel ainda nao e circulo perfeito (base
parcial na media), aresta coxa/labio sombra opening. Sem S25,
0.1 aberto.

**SEAL_V26 base parcial na media (2026-12-28, sobre `079a65e`):**
runtime, GLB intocado `cf0e0280`. Clamp15/lift0,42 sem ganho
visivel; dose do selo 1,15/1,25/1,4 na folha Godot real:
1,25 fecha topo/base do anel na media/funda sem donut grosso
(1,4 donut), retirada/perfil iguais. Coeficiente 0,6->0,75
(default = dose 1,25); `SEAL_V24=0,8` volta a dose v24/v25
(gate diff vs base <=0,18% jitter), `SEAL_V24=0` squeeze.
Funda 109,6/media 95,3/retirada 41,8, lateral 0,11, peca
original/110; baba coat c1 0,19/c2 0,36/c5 0,67, fora30s
-0,24; opening/rosto diff 0,000%; testes 7/7 FAILURES 0.
Residual: anel ainda nao e circulo perfeito (base esquerda
coberta pelo toco), aresta coxa/labio sombra opening.
Sem S25, 0.1 aberto.

**MIGRA_V27 placa rosa do perfil (2026-12-28, sobre `9c4328c`):**
maior estranho da folha v26. Sonda hide pos-drive dono=`boca_anel`
(sem ele perfil limpa, sem `boca_fonte` placa fica). Recuar so o
arco inferior (0,6/1,0/1,4) nao moveu; placa e o delta z inteiro.
`MIGRA_V7_DZ` 0,43 julgada (placa afina, selo frontal media
preservado; 0,55 perfil limpo mas anel enterrado/selo some,
rejeitada) = escalar delta z restante x0,874 no bloco MIGRA_V27.
Default GLB `c681accd`; `MIGRA_V27=0` reproduz `9c4328c`/`cf0e0280`
byte-identico (cmp). Funda 109,6/media 95,3/retirada 41,8,
lateral 0,11, peca original/110; baba coat c1 0,19/c2 0,36/c5
0,67, fora30s -0,24; opening/rosto diff 0,000%; testes 7/7
FAILURES 0. Residual: placa ainda legivel no perfil, base
esquerda do anel coberta pelo toco, aresta coxa/labio sombra.
Sem S25, 0.1 aberto.

**MIGRA_V28 placa perfil/base anel (2026-12-28, sobre `6fd8154`):**
maior estranho da folha v27. Medido no GLB: faixa do `boca_anel`
em dose 0,8 tinha espessura radial ~20mm e profundidade ~30mm
(r27-49, z129-167) = placa rosa vertical no perfil. Remapeia o
morph cheio p/ faixa radial estreita ao redor da haste original
(R0 38mm, RK 0,55) e conforma z por angulo (laterais 161mm,
topo/base recuados -13mm); quadrante inferior-esquerdo expande/
avanca so ele. Doses 0,6/1,0/1,4 + z158/z163 + LL forte + RK0,55
bakeadas/renderizadas Godot real reimport: z151 enterrava o selo,
LL forte nao descobria a base e piorava o crescente do perfil,
RK0,55/z161 julgada (placa some, arco labial fino segue selando
media/funda/retirada). Default GLB `007275a4`; `MIGRA_V28=0`
reproduz `6fd8154`/`c681accd` byte-identico (cmp). Funda 109,6/
media 95,3/retirada 41,8, lateral 0,11, peca original/110; baba
coat c1 0,19/c2 0,36/c5 0,67, fora30s -0,24; rosto/opening diff
0,000%, media 1,245%, funda 1,389%, perfil 1,400%; testes 7/7
FAILURES 0, 0 SCRIPT ERROR. Residual: base esquerda do anel
ainda coberta pelo toco, arco fino sem circulo labial completo,
aresta coxa/labio sombra opening. Sem S25, 0.1 aberto.

**MIGRA_V29 base esquerda do anel (2026-12-28, sobre `2c4d463`):**
so o arco direito lia selo; esquerda/base atras do toco diagonal.
Expandir so o quadrante inferior-esquerdo (LL_R 12/18) nao
descobria e LL18 virava loop rosa sob o queixo no perfil; R0 42
engrossava o arco. Avancar o plano do anel z161->169 no bloco
v28 emerge esquerda/topo/base e fecha o circulo na media/funda/
retirada, perfil sem placa; z175 traz linha rosa no perfil,
rejeitada. Default GLB `165f5e82`; `MIGRA_V29=0` reproduz
`2c4d463`/`007275a4` byte-identico (cmp). Funda 109,6/media
95,3/retirada 41,8, lateral 0,11, peca original/110; baba coat
c1 0,19/c2 0,36/c5 0,67, fora30s -0,24; rosto/opening diff
0,000%, media 0,667%, funda 0,633%, perfil 0,622%; testes 7/7
FAILURES 0, 0 SCRIPT ERROR. Residual: arco ainda fino, base
parcialmente atras da haste, aresta coxa/labio sombra opening.
Sem S25, 0.1 aberto.

**MIGRA_V62 fenda labial (2026-12-29, sobre `0a55492`, Lucas: a
boca nem parece abrir):** a pele nao tinha topologia de abertura,
topo e base do labio ficavam dentro da haste. Corta os 48
triangulos que cruzam a linha da boca (altura <6 mm; o repouso
continua uma linha) e o morph `boca_haste` leva a borda pra
dentro da haste (Rx 22 / Ry 24 mm) com o anel seguinte rolando
10 mm pra frente. Nao e placa, anel desenhado nem caverna. GLB
`539a2883`; `MIGRA_V62=0` reproduz o GLB da ponta byte-identico,
rebake default byte-identico 2x. Folha Godot real, mesma camera,
funda 109,3 / media 95,0 / retirada 40,8, lateral 0,0-0,1, dobra
90/88,5/2,0: de frente a media e a funda leem abertura com labio
em volta da haste; a retirada nao vira caverna de dentes. Perfil
da funda muda menos. Queixo nao avanca. Residual: circulo ainda
nao e um lacre perfeito, perfil segue com dentes/espinho, itens
2-6 desta frente (capa do toco, maos, olho em lascas, faceta da
coxa, espinho da folha neutra) nao entraram. Sem S25, 0.1 aberto.
