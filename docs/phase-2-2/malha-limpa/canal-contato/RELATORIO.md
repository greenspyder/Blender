# Canal vaginal: calibre por contato, nao por alargamento estatico

- Base: `2e1cc60e` (rose/menu-v2), 2026-12-17. Frente da R19:
  alargar so a secao profunda / tabela raio x profundidade por anel,
  sem encolher a peca, variantes medidas, so ganho claro.
- Sonda: ride fases t00/25/50/75, bins peca + superficie
  `canal.vaginal` posados no Godot real, cruzamentos
  triangulo x triangulo vetorizados (mesma semantica do `cross.py`,
  pares de triangulos). Base: **1134/997/1024/1129 pares, media
  1071/fase**.

## Perfil real medido (anel a anel, UV v, 48 aneis)

Raio mediano por anel: boca 11 mm -> 22 (v=0,17) -> 34 (0,34) ->
38-44 (meio) -> 35 (0,68) -> 29-33 (fundo). Haste real: secao
eliptica ~44x62 mm (raio 22-31 mm), nao 48 mm — o canal ja e mais
largo que a haste; o cruzamento vem do offset (lateral 14-25 mm no
ciclo ride) e do cone fundo vazio, nao do calibre estreito.

## Variantes estaticas no GLB (simuladas sobre os bins posados)

| Variante | Pares/fase (media) | Veredito |
|---|---|---|
| Base | 1071 | — |
| D uniforme 53 mm (controle R19) | 1696 | pior, confirma R19 |
| A fundo 50 mm (v>0,55) | 1204 | pior |
| C fundo 44 mm | 1150 | pior |
| B tabela completa 20/30/42/48/50/46 | 1333 | pior |
| E tabela fundo 54 mm | 1456 | pior |

Parede larga encontra flanco/base/testiculos porque a peca nao esta
coaxial. Alargar estatico nao fecha; nao aplicado no GLB.

## Variante aplicada: parede por contato (runtime)

`ui/menu_v2/canal_wall.gd` (novo) + 15 linhas em
`pose_stage_core.gd::_update_canal`. A superficie `canal.vaginal`
(1153 verts/2280 tris) e extraida para copia deformavel em mundo; a
original fica invisivel. Cada frame: skinning CPU, deslocamento
radial em relacao ao segmento base->meio->ponta da peca ate a
tabela de raio por profundidade (31 mm base -> 32 haste -> 36
glande -> 34 ponta), suavizacao pelas arestas, fade pela
profundidade inserida e guarda lateral (amazon com par fora do
furo nao arrasta a parede; opening/blow nao criam parede). Expande
onde aperta, recolhe onde sobra cone vazio — fisica de contato,
peca intacta no tamanho autorado.

Medido na implementacao real (bins da copia deformada):
**433/269/333/558 pares, media 398/fase (-63% vs base)**.
Raio-X ride perfil: cone magenta vazio some, parede abraça a haste;
render normal sem canal vazando. Residuais: parede ainda passa um
pouco da glande no fundo, glande fura a lateral em t25 (aim, nao
calibre), borda inferior da parede serrilhada perto da base.

Poses: ride/amazon/ass/boner/cum com parede (amazon guarda lateral
zera a deformacao), opening/blow_grossa/base sem parede. Sem prova
no S25; 0.1 aberto.

## Loop c61 (residuais: fundo/glande t25/borda)

Variantes simuladas nos bins ride (pares/fase, alem da ponta):
A atual 384/56mm; B tampa fundo 326/26; C glande larga 377/42;
D borda suave 276/48; E tampa+glande+borda+floor 272/30;
**F E sem floor 242/24 (aplicada)**. Tampa: verts alem da ponta
recolhem p/ cupula raio 34mm centrada 10mm atras da ponta;
tabela glande 40/38mm; fade base 0,12-0,37; suavizacao 6x0,4.
Aim t25: lateral da ponta 4,7mm (eixo osso); deslocar a peca
p/ o eixo corta pares 220->196 (k=1); follow ride 0,90->1,0.
Raio-X: parede menor abraçando, borda inferior mais lisa.
Residual: glande ainda visivel a esquerda no t25 perfil;
parede ainda 24mm alem da ponta no pior vertice.

## Loop 124aeb98 (aim eixo glande t25 + fundo 24 mm)

Sonda fresca ride 4 fases sobre `124aeb98` (rebase `08d3ac71`):
pares 482/180/196/546 (media 351), alem da ponta 28/19/24/22 mm,
lateral t25 13,6 mm, profundidade t25 118 mm (`alem_do_limite`,
capacidade 115). Variantes medidas no Godot real (bins + tri x tri):

| Variante | Pares/fase | Lateral t25 |
|---|---|---|
| Base 124aeb98 | 351 | 13,6 mm |
| Cupula fundo r28/cen16/tampa total | 334 | 13,6 |
| + follow ride 1,0->0,35 | 149 | 14,3 |
| + rot aim ride 1,0->0,35 (sem follow) | 315 | 6,6 |
| + dyn aim ride 0,35 (sem follow) | 203 | 25,1 |
| follow 0,35 + rot 0,2 | 82 | 10,4 |
| **follow 0,35 + rot 0 (aplicada)** | **66** | **9,5** |
| follow 0,35 + dyn 0,35 | 149 | 22,0 |
| dyn 1,0 | 672 | 44,6 (rejeitada) |

Aplicado: `PAIR_FOLLOW_GAIN ride 0,35`, `AIM_ROT_FRAC ride 0`
(peca mantem o angulo autorado; o solver ainda translada a glande
ao alvo), cupula do fundo r28 mm/centro -16 mm/tampa total.
Alem da ponta ~11 mm no pior vertice. Folha raio-X lida: parede
magenta menor e dentro da pelve em t00/t25, sem vazar pelo topo;
render normal sem canal vazando. Residual: glande palida ainda
visivel a esquerda da parede no t25 perfil; profundidade t25
118 mm segue `alem_do_limite` (capacidade 115); staging normal da
ride segue quebrado (masculino sob o piso, pre-existente).

## Loop 823842a8 (staging ride + limite 115 + glande a esquerda)

Base reproduzida no Godot real, corpo dele ON, sem roupa dela
(inclusive `body_010`): profundidade t00/t25/t50/t75
92,9/118,8/111,7/92,9 mm, lateral 9,3/9,5/19,7/9,5 mm, pares
peca x parede 0/154/110/0 (media 66/fase). O masculino nao estava
inteiro sob o piso: bounds min y -7,0 mm; o defeito era apoio/
orientacao/cobertura — sem cadeira, tronco reclinado cobrindo as
nadegas dela na traseira e pernas diagonais sob a mesa.

Variantes de staging renderizadas na mesma camera/luz/fase:
cadeira so; cadeira+tronco ereto; +pernas recolhidas (pe a
-190 mm, rejeitada); reclinado sob ela+encosto baixo; reclinado
mais forte; giro lateral do tronco +/-0,45 rad (braco cruzava,
rejeitado). Aplicada a reclinada: cadeira com assento topo
0,24 m sob a pelve final (0,29 m), encosto baixo, coluna
-0,121/-0,109/-0,081 rad sem mover pelve/peca, maos ao lado das
coxas e giro de canela -0,035 rad. Bounds min y t00 -7,0 ->
+3,7 mm (t25 -1,0 mm com a cedencia axial). Folha lida: apoio
le no perfil; tronco dele ainda cobre as nadegas na traseira.

Limite por contato: quando a profundidade prevista passa da
capacidade vaginal (115 mm), peca+masculino recuam juntos so o
excesso ao longo do eixo da haste (teto 25 mm), sem encolher a
peca nem retracao seca de 25 mm. Follow medido: 0,20 media
54,5 pares mas lateral t25 11,4 mm; 0,35 media 61/lat 9,2;
0,50 lat t25 7,4 mas t00/t75 11,7/11,9; 0,65 pior; rot 0,10 e
dyn 0,15 piores. Aplicado follow da ride subindo 0,35 -> 0,50
entre 95 e 115 mm de profundidade (contato fundo segue mais a
entrada; meta de sonda fixa ganho exato p/ reproduzir variantes).

Final: profundidade 92,9/**115,0**/111,8/92,8 mm
(`no_limite` em t25), lateral 9,3/**7,4**/18,3/9,5 mm, pares
0/134/112/0 (media 61,5/fase). Raio-X t25 lido: parede magenta
abracando, mas glande palida ainda visivel a esquerda da parede;
lateral t50 segue 18,3 mm. Testes SceneTree: canal_wall,
internal_anatomy (ride 115 mm/lat 7 mm), v4_contact_limit,
male_body_toggle, pose_registry_contract, erection_model e
teste_controles_02 PASS.
Sem prova no S25; 0.1 aberto.

## Verificacao 19e94e1c no tip 3ae8fe99 (ride)

O commit da ride ja estava no remoto (dc926c53 pousou sobre
19e94e1c). Reproduzido no Godot real, sem roupa dela, dele ON:
profundidade 92,9/115,0/111,8/92,8 mm, lateral
9,3/7,4/18,3/9,5 mm, pares 0/134/112/0 (media 61,5/fase),
bounds dele min y +3,7 mm t00 e -1,0 mm t25. Cadeira/apoio leem
no perfil; tronco dele ainda cobre as nadegas na traseira e a
glande palida ainda aparece a esquerda da parede no raio-X t25.

Variantes novas (metas de sonda `ride_deep_gain` e
`ride_stage_variant=2`, padrao inalterado): deep 0,65 lateral
t25/t50 6,2/17,1 mm mas pares 158/119; deep 0,80 lateral
6,2/16,1 mas pares 156/127; deep 1,0 lateral 7,9/15,2
(overshoot t25). Todas piores em cruzamentos que deep 0,50
(134/112) — rejeitadas, padrao segue 0,50. Reclinacao x1,7:
costas mais estreitas/pontudas na traseira, cabeca mais baixa
no perfil, nadegas seguem cobertas — sem ganho claro, rejeitada.
Folha em scratch ride-loop-19e94e1c-2026-12-17. Sem prova no
S25; 0.1 aberto.
