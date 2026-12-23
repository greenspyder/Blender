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

## Como rodar (e o que falta pra ser reproduzível)

```bash
python3 docs/phase-2-2/malha-limpa/malha34/bake_rosto_glb.py <A> <OUT.glb>
# A = estreitamento da mandíbula. VIGENTE: 0,22 (gate 2026-12-22
# abaixo). 0,13 era o final da malha34 e NÃO reproduz a árvore.
```

**Lacuna honesta (2026-12-22):** o bake NÃO é reproduzível só do
repo. `SRC`/`PATCH` são parametrizáveis por `BAKE_SRC`/`BAKE_PATCH`
(default = scratch local histórico
`~/workspace/scratch/malha34-2026-12-17/hibana.base.glb` +
`base_92ee802e/patch_posed.json`; o `WT` morto foi removido), mas a
base em si não está versionada. Quem roda o bake depende do scratch
local — não declare o caminho ausente sem conferir
`git ls-tree -r HEAD <caminho>` (sparse-checkout engana).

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

Md5 vigente do GLB da árvore (2026-12-22 rosto-silhueta dose 2:
escala pura FACE9 1,6 deu platô mandíbula 0,776 sem esvaziar
bochecha mas testa só 0,873; 2,0 cria degrau t.28→.33. Curva
extra `HF_FACE9_DOSE2=1,0` dentro do bloco FACE9: mandíbula
nível 1,6 suave (−6 mm/lado pico), testa/topo −8,5 mm/lado
pico, maçã sai 1 mm; platô mandíbula 0,83→0,773, testa
0,90→0,851 (alvos ≤0,80/≤0,86 batidos), máximo na maçã
t=0,375, altura 204,0 mm intacta, bochecha cheia na folha
dose1×d2w×d2. Gate A=0,22: default == d2 aprovada,
`HF_FACE9_DOSE2=0` reproduz dose 1 `5663cd2d…` e
`HF_FACE9=0` reproduz `bf23ebbc…`, `cmp` limpo nos dois;
blow funda 150,9 mm `no_limite`/retirada 45,9 mm, lateral
0,0, dobra 90,0/2,48°; testes da área + mixer FAILURES 0,
0 SCRIPT ERROR; residuais: parede plana olho–boca, boca
oval rosa, focinho perfil, bolsas, selo pouco legível):
`4f85b2d9ffc86ac23895b3778378cedc`, 23.127.580 bytes.
Anterior (2026-12-22 rosto-silhueta dose 1:
Lucas julgou rosto cada vez mais quadrado; causa medida vs
facelab r4 = largura máxima nossa na mandíbula baixa t=0,175
platô mandíbula 0,87, dele na maçã t=0,375 platô 0,66, testa
nossa platô 0,90. Bloco novo pós-FACE8 `HF_FACE9=1,0` dose 1
de duas: recua só borda lateral (|x|>45 mm, z baixo) faixas
baixas até −10 mm/lado na altura da boca, máximo sobe pra maçã
t=0,375 (+1,5 mm/lado olho), testa/topo afunilam −2 a
−7 mm/lado, massa redistribui p/ cima (domo maçã +3 mm z),
banda escura da bolsa clareia; sem comprimir altura, boca/olho
intactos. Platô mandíbula 0,87→0,83, testa 0,90→0,90 (alvos
dose 2: ≤0,80 / ≤0,86); gate A=0,22: default == v10 aprovada
e `HF_FACE9=0` reproduz `bf23ebbc…` byte-idêntico, `cmp` limpo;
blow funda 150,9 mm `no_limite`/retirada 45,9 mm, lateral 0,0,
dobra 90,0/2,48°; testes da área + mixer FAILURES 0, 0 SCRIPT
ERROR; residuais: bolsas menores mas presentes, parede plana,
boca oval, focinho perfil, selo pouco legível):
`5663cd2d8840111d7c01dced0f83aa03`, 23.127.584 bytes.
Anterior (2026-12-22 rosto-maca2 anti-quadrado:
Lucas julgou rosto cada vez mais quadrado; causa medida =
compressão vertical PROP3 1,45 + FACE7_DY 1,15 (altura olho-queixo
81,1 mm em 8b8ed8c -> 59,8 mm em 108e328, largura ~190 mm igual,
razão largura/altura 2,31 -> 3,18) + massa lateral baixa
FACE6/7_JAW_X/CHIN_X. Reversão: `HF_PROP3=0,25`, `FACE7_DY=0,2`,
JAW_X 0, CHIN_X 0,001, COLs menores; bloco novo FACE8 (domo da
maçã + vale nasolabial + prateleira recua, sem massa baixa p/
fora: LOW_X 0), boca larga/achatada (SX 0,70, GRAD_S 0,66,
desat 0,55/deep 0,65, LINE 2,8, LOOP0_SKIN 0) e canto fundido
(`HF_LIP_CORNER_TUCK=1,5` z+cor; sonda esconder skin.lips provou
risquinho branco = canto claro do rim). Altura olho-queixo volta
a 77,0 mm, razão 2,44; gate A=0,22: default == t2 aprovada e env
antiga completa (FACE8=0 PROP3=1,45 FACE7_DY=1,15 JAW/CHIN/COL
antigos + boca antiga) reproduz `d134b2a7…` byte-idêntico, `cmp`
limpo nos dois sentidos; blow funda 150,9 mm `no_limite`/retirada
45,9 mm, lateral 0,0, dobra 90,0/2,48°; testes da área + mixer
FAILURES 0, 0 SCRIPT ERROR; residuais: bolsas de bochecha ainda
largas/escuras, parede olho-boca ainda plana, selo pouco legível):
`bf23ebbcbf6d98bd803872de783e40f2`, 23.127.572 bytes.
Anterior (2026-12-22 rosto-focinho: bloco
novo pós-FACE6 `HF_FACE7=1,0` remap vertical na fonte
(`FACE7_DY=1,15`: boca sobe 5,5 mm, queixo 7,5 mm p/ o nariz —
rampa focinho encurta; centros de boca/blush/nariz/morphs/
legado/canal somam `_f7_dy`), massa lateral baixa/maçã/parede
olho-boca com cor quente (`FACE7_COL=1,3`, `FACE7_JAW_X=0,002`;
0,0045 prateleira hamster, rejeitada), boca com forma
(`HF_LIP_FORM2=1,4` canto sobe/afina, cupido dois picos,
inferior cheio, superior achatado; desat 0,65/deep 0,45 contra
o oval rosa); gate A=0,22: default == v7 aprovada e
`HF_FACE7=0 HF_LIP_FORM2=0 HF_MOUTH_LIP_DESAT=0,50
HF_MOUTH_LIP_DEEP=0,62` reproduzem `daa1109c…` byte-idêntico,
`cmp` limpo nos dois sentidos; blow funda 150,9 mm
`no_limite`/retirada 45,9 mm, lateral 0,0, dobra 90,0/2,48°;
testes da área + mixer FAILURES 0, 0 SCRIPT ERROR; residuais:
parede olho-boca ainda plana no frontal, boca ainda oval rosa
(menos), prateleira lateral leve, selo da funda pouco legível):
`d134b2a77e7ababdcd1fc23bdf420974`, 23.127.568 bytes.
Anterior (2026-12-22 rosto-topo: bloco novo
pós-FACE5 `HF_FACE6=1,2` remap da curva de perfil na fonte
(SX 0,032/KZ 1,5: rampa sob o nariz recua, massa do lábio
inferior, queixo recua/alarga/desce em arco — reverte a prateleira
z135>boca z120 —, massa lateral baixa p/ fora sem afunilar,
cor/sombra da maçã COL 0,8 quebrando a parede olho-boca), boca
larga/achatada (`MOUTH_SX_FIX=0,66`, `REST_SY=0,04`, desat
0,50/deep 0,62) contra o oval rosa; gate A=0,22: default == v6
aprovada e `HF_FACE6=0` + boca antiga reproduzem `a28df316…`
byte-idêntico, `cmp` limpo nos dois sentidos; blow funda
150,9 mm `no_limite`/retirada 45,9 mm, lateral 0,0, dobra
90,0/2,48°; testes da área + mixer FAILURES 0, 0 SCRIPT ERROR;
residuais: rampa ainda longa no perfil, parede olho-boca ainda
plana no frontal, boca ainda oval rosa): `daa1109c7d6803994737a623af9b27f1`,
23.127.568 bytes.
Anterior (2026-12-22 rosto-perfil2: bloco
novo pós-FACE4 `HF_FACE5=1,2` domo largo/baixo da maçã
(apple_z 4,5 mm), rampa olho-boca recua (slope 3,0 mm; 6,0+
boca oval frontal, rejeitado), filtro recua 6,0 mm, queixo
avança/desce com massa larga (chin_z 7,0 mm), massa baixa da
bochecha + canto da mandíbula sobe/entrar (arco, não triângulo);
mechas em C `HF_LOCKCURVE=1` (x 11 mm, abraça a bochecha e a
ponta abre; dose 1,5 cobre a bochecha, rejeitada); massa labial
em z menor (`LIP_MASS=0,95` nos dois defaults, rest + delta do
morph, `MOUTH_LIP_Z=0,001`) contra o focinho no perfil; gate
A=0,22: default == v11 aprovada e `HF_FACE5=0 HF_LOCKCURVE=0
HF_LIP_MASS=1,45 HF_MOUTH_LIP_Z=0,0018` reproduzem `e1b4c4ab…`
byte-idêntico, `cmp` limpo nos dois sentidos; blow funda
150,9 mm `no_limite`/retirada 45,9 mm, lateral 0,0, dobra
90,0/2,48°; testes da área + mixer FAILURES 0, 0 SCRIPT ERROR;
residuais: rampa do focinho e prateleira do queixo no perfil,
parede olho-boca ainda plana, boca oval rosa no frontal):
`a28df31679a20833f553b3563a930d18`, 23.127.572 bytes.
Anterior (rosto-maca: bloco novo
pós-PROP3 `HF_FACE4=0,55` domo/oco da maçã, afunilar lateral,
queixo avança/desce, filtro recua, cor quente/sombra COLOR_0;
maçã `HF_FACE3_APPLE_Z=0,008`/`HF_CHEEK_GEO=1,3`, blush
concentrado na maçã (cx 42/cy 1,624/rx 25/ry 17 mm, alpha 0,20),
boca sem placa (`MOUTH_SX_FIX=0,58`, `LIP_MASS=1,45`,
desat 0,32/deep 0,52, loop0 cor de pele `HF_LOOP0_SKIN=1`),
mechas sem pilar cinza (`MINT_LOCK_TONE=0,9`, stripe 0,38,
`LOCKWAVE=2,1`), focinho/queixo (muzzle 5,2/coluna 0,9/
chin_z 4,2 mm); gate A=0,22: default == v9 aprovada e envs
antigos + `HF_FACE4=0 HF_LOOP0_SKIN=0` reproduzem `77aad15d…`
byte-idêntico, `cmp` limpo; blow funda 150,9 mm
`no_limite`/retirada 45,9 mm, lateral 0,0, dobra 90,0/2,5°;
rejeitadas: FACE4=1,0 queixo triangular, lockwave forte borda
recortada, loop0 pálido halo branco; parede/focinho residuais):
`e1b4c4abe8174f638f4828b151652562`, 23.127.572 bytes.
Anterior (rosto-prop3: proporção
fonte `HF_PROP3=1,45` remap vertical ancorado no olho 1,645
comprime terços médio/inferior — boca +11,1 mm, queixo +16,0 mm,
nariz/blush/cavidade/dente/língua/canal sobem juntos, buraco da
pele sobe com a pele, queixo avança 3,6 mm —, mechas laterais
`HF_LOCKWAVE=1,8` onda/recuo, boca menor `MOUTH_SX_FIX=0,64`;
gate A=0,22: default == v3 aprovada e `HF_PROP3=0 HF_LOCKWAVE=0
HF_MOUTH_SX_FIX=0,72` reproduz `8d8a98b3…` byte-idêntico, `cmp`
limpo; blow funda 150,9 mm `no_limite`/retirada 45,9 mm, lateral
0,0, dobra 90,0/2,5°; rejeitadas: dose 0,75/1,0 ganho menor,
parede olho-boca e focinho seguem residuais):
`77aad15dabc3fd8494066409eec105b1`, 23.127.588 bytes.
Anterior (rosto-arco: franja em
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
- Base versionada + md5 conferido por rebake limpo (lacuna acima).
