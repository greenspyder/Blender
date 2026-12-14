# Fluido proto V19 — conta teardrop pendente, pescoço/necking de gravidade, sombra mais funda e neutra (ROSE 0.0.10, scratch, sem commit/integração)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Folha DIAG rotulada: `sheets/folha_fluido_v19_v15_v17_v18_v19_v19a_v30.png`
sha256 `12fcb3a3be13b8339793b229f0b7dd1f4919639fabab8235ba81feafb7ed6d9c`
(V30 ato3 t57,5 × v15 × v17 × v18 × v19 × v19a mesma câmera/tempo;
blow frontal fdist=0,66 fup=0,07 t7/10/13, crop ampliado 2× NEAREST
filete/conta t10, depth −20/0/+20 mm, cum close/stage t6/13; **blow e
cum SEM equivalente direto no V30**, declarado na folha — o frame V30
entra só como referência de filete fino, sem pose/enquadramento igual).
Crop calib: `sheets/calib_crop_v18_v19cd.png` (v18 × v19c × v19d).
Scratch `fluido-v19-2026-12-14`; proj principal/proj-hibana/protegidos
intocados, nada commitado/integrado, dose não decidida, um Godot/projeto
(`run_godot.sh`, checa `/proc`, nunca pkill).
Hide corrigido nos 9 logs v19/v19a/calib:
`hide dress_001*/panties_001* hidden=["dress_001"] body010=["body_010(vis)"]`
— sem `dress_001` sem `*`, nunca `body_010*` (grep 0 ocorrências).

## Auditoria do parcial (restart drain, não era entrega)
O agente anterior deixou só o rascunho `edit_v19.py` + `run_renders_v19.sh`:
`fluid_renderer_v18_base.gd` não existia (edit quebrava), `run_godot.sh`
e `calib_measure.py` ainda apontavam para `fluido-v18-2026-12-14`,
renderer no proj seguia v18 (`2ace298e…`), zero renders/logs v19, e o
replace global `"v18a"]` do rascunho quebrava os padrões seguintes
(bead.mesh, parênteses do `br`). Corrigido: base copiada da v18 com hash
conferido, caminhos v19, padrões pós-replace, hide do harness normalizado
para `dress_001*`+`panties_001*`. `RELATORIO.md` aqui é cópia da v18
(referência, hash `eb221f7e…`); este é o relatório v19.

## Defeito da v18 atacado
Conta com volume/highlight/borda rosada melhorou (branco conta
3,92/3,83), mas ainda pálida/redonda vs filetes alongados do V30, sombra
inferior rosada clara, warm subiu (conta 0→1,93/3,23; ponta
3,66→4,30/5,53) e log de hide sem o padrão `dress_001*`.

## V19 — a partir da v18/v18a (doses/depth/cap/cum bake v12b preservados)
- **Doses intactas**: **v19 dose 0,30**, **v19a dose 0,60** (Lucas julga;
  cap/cum bake v12b mantidos; reação não é por evento de fluido — nada
  aqui chaveia expressão; gozar dentro vagina/boca como estado do loop
  com vazamento por gravidade/poça/estrias segue a arquitetura v12b/v3,
  só a forma/cor da conta e do filete mudam).
- **Conta teardrop pendente** (`_bead_mesh_v19`, 72×56): esfera unitária
  deformada — pescoço afunilado e estendido no polo −y (raiz, liga no
  filete; xz ×(1−0,58·neck^1,35), yy −0,46·neck^1,6), bojo arredondado
  no polo +y (ponta de baixo, gravidade; yy ×1,16 +0,20 inferior),
  `br` 0,85→0,80 (volume vai para alongamento). Contas do cum com
  len_factor compensado (2,1/1,7→1,55/1,30).
- **Filete com necking gravitacional**: pinch gaussiano de raio em
  f≈0,865 (−34%) antes do bojo — fio afina (pinch-off) e a conta lê
  pendente do filete, não bola colada. Cor do filete menos pálida:
  base/sombra mais fundas (0,625+0,155·smoothstep+0,19·hl^1,65),
  borda rosada cortada (rosy 0,034), alfa de borda menor.
- **Sombra translúcida equilibrada**: vertex color BASE 0,962 +
  0,11·hl^2,6 − **0,44**·inferior (v18: 0,275) − 0,08·trás + dither
  0,009; rosy de borda 0,046 (v18: 0,085) e de sombra 0,18× (v18:
  0,35×), alfa −22% borda/−20% pescoço; material albedo 0,978,
  backlight neutro-rosado (0,085/0,072/0,076 + dose), roughness 0,43,
  specular 0,30, clearcoat 0,18/0,32, rim 0,06 tint 0,40.

## Calibragens rejeitadas (medidas, `sheets/calib_v19_rejeitadas.json`)
- v19a calib (BASE 0,9625/HL 0,12/SH 0,33/NECK 0,52/ELONG 0,38):
  branco conta 4,31 (acima do alvo 3–4), ponta 1,91; rejeitada.
- v19b calib (BASE 0,955/SH 0,38/TUBE 0,615/0,17): branco conta
  2,39/ponta 1,11, abaixo dos alvos (degrau do limiar >235); rejeitada.
- v19c calib (SH 0,36): conta 3,48/ponta 1,57 nos alvos, mas sombra
  inferior ainda clara no crop; substituída pela v19d (SH 0,44).
- v19d = final/default: calib conta 3,34/ponta 1,54/bege 4,12.

## Números (blow t10; `sheets/metrics_v19.json`)
- **Branco conta: 3,92/3,83 → 3,35% (v19) / 3,37% (v19a)** — dentro do
  alvo 3–4, longe do teto. Branco ponta: 1,72/1,70 → **1,54/1,55**
  (faixa 1,5–2,0 ✓, perto do piso, declarado); branco boca
  1,16/1,15 → 1,12/1,11.
- **Warm recua**: conta 1,93/3,23 → **0/0**; ponta 4,30/5,53 →
  **3,01/3,38** (abaixo dos 3,66 da v17); boca 7,55/8,14 → 7,32/7,57.
  Bege boca 4,16/4,27 → 4,21/4,26 (+0,05/−0,01, variância entre runs
  ~0,05; ainda acima dos 4,03 da v13a, declarado). Rosy boca
  13,64/13,86 → 13,74/13,83.
- **Banding ANTIGO/NORMALIZADO**: ponta 6,72/10,69 → **5,73/9,11**
  (v19), 6,61/10,56 → **5,79/9,18** (v19a) — cai nos dois; boca
  3,19/11,32 → 2,87/10,29, 3,16/11,25 → 2,90/10,42 — cai; conta
  3,48/5,08 → 3,48/5,28 (antigo igual, normalizado +0,20, declarado),
  v19a 3,73/5,44 → 3,45/5,09. Barriga cum 6,58/11,70 → 6,64/11,78
  (+0,06/+0,08, declarado; contas do cum alongadas).
- Cum t13 barriga branco 7,13/7,13 → 7,04/7,04, bege 14,68/14,74 →
  14,71/14,77, manga 0%.
- `max_local` v18×v19: conta t10 21,1 (changed 8,33% — teardrop),
  ponta 19,3, boca t10 21,3 (changed 2,95% — contaminado por variância
  entre runs, cabelo/pose, como na v18); v18a×v19a boca 14,9;
  v19×v19a conta 1,3, boca 6,9; cum barriga t13 3,2, stage 0,78,
  blow stage 23,4 (variância). Depth v19: dir=(−0,601;0,799),
  ctr −20 (0,0066;−0,0018), 0 (0;0,007), +20 (−0,0066;0,0158);
  branco boca 1,50/1,12/0,83%, bege 3,61/4,19/5,26%,
  max_local −20×0=77,5, 0×+20=46,3 (peça domina, igual v11–v18).

## V30 lado a lado
- blow: **SEM equivalente direto no V30** (declarado na folha; frame
  ato3 t57,5 só referência). No crop t10, v19/v19a: conta alongada em
  gota pendente com pescoço fino e pinch do filete antes do bojo — não
  lê mais esfera/ovo como a v18; sombra inferior mais funda e neutra,
  warm zerado na conta. Ainda mais pálida e o filete central mais
  grosso/cônico reto que os filetes finos irregulares do V30,
  declarado; Lucas julga a dose.
- cum: **SEM equivalente direto no V30** (declarado na folha). Close
  t6/t13: estrias/contas alongadas sobre barriga/peça sem estourar
  branco; stage: poça discreta (bake v12b mantido).

## Variantes p/ o Lucas
- **v19 dose 0,30**: bege 4,21%, branco conta 3,35%/ponta 1,54%,
  warm conta 0/ponta 3,01, banding ponta 5,73/9,11, conta 3,48/5,28.
- **v19a dose 0,60**: bege 4,26%, branco conta 3,37%/ponta 1,55%,
  warm conta 0/ponta 3,38, banding ponta 5,79/9,18, conta 3,45/5,09.

## Veredito honesto (olhei folha/crops)
Teardrop + necking tiram a conta redonda: gota pendente alongada com
pescoço lê no crop e na folha nas duas doses, branco conta/ponta nos
alvos sem encostar no teto, warm da v18 recua (conta zera), banding de
ponta/boca cai nos dois critérios e o hide saiu corrigido nos logs.
Custos/resíduo declarados: bojo ainda pálido e sombra inferior ainda
leve vs V30 (translucidez + backlight lavam o gradiente), filete
central ainda grosso/cônico, branco ponta perto do piso (1,54/1,55),
banding normalizado da conta +0,20 na dose 0,30, bege boca segue acima
da v13a, max_local da boca/stage contaminado por variância entre runs.
Próximo ataque sugerido: afinar/irregularizar o filete central e
aprofundar a sombra do bojo sem derrubar o branco conta. Lucas/PC/S25
= portão final.

## Arquivos / hashes
- `fluid_renderer_v19.gd` `8d46c85ec019a0cb04a19d5d01a25568ceb6bb26c9a688933fe3129ebf8b27f2`
  (também `proj/ui/menu_v2/fluid_renderer.gd`; `FLUID_MODE`
  off/v2..v18a/v19/v19a, default v19; cum bake v12b)
- `edit_v19.py` `3ad49942c3f3783c455da2cba180ed234df0e58a99cbaf278b42ea6f27a3e785`
- `measure_sheet_v19.py` `5341ec96d4f6a9ce1442eb7d270b199eb9a2f4390cddeab9fdfeeb9f117b820f`
- `run_renders_v19.sh` `bf2c307a9634893d688eb65c658410f7b9fd15ff5a5adb122fa524095f7bc40a`
- `run_godot.sh` `6b9a1dc3e9782823378ecff99211f3a0af676116336a435be7a5535a742b9cc8`
- `proj/fluid_proto_render.gd` `e919b195fa5a340ec7e5b4926fdef61460b30ff208ecefadf7b665943ee5fffa`
- `sheets/metrics_v19.json` `27a44273e6fac2b0faaae1c5e4bb9accddfb961014a5c977773c35ab2e6c61aa`
- renders v19/v19a blow/cum/depth (23 PNGs em `renders/`) + calib v19a–d
- logs `v19_*.log`, `v19a_*.log`, `calib_v19*_t10.log`, `measure_v19.log`
- calibrações: `sheets/calib_v19_rejeitadas.json`,
  `sheets/calib_crop_v18_v19cd.png`
- manifesto completo: `MANIFESTO_SHA256.txt`

## Aprendizado
1. Conta redonda era geometria, não só shading: deformar a esfera em
   teardrop (pescoço −y, bojo +y) + pinch no filete em f≈0,865 faz
   filete+conta lerem um fio contínuo pendente; shading sozinho (v18)
   não alonga silhueta.
2. Warm era tinta, não luz: cortar rosy de borda/sombra ~metade e
   neutralizar o backlight zera warm conta sem perder a borda rosada
   no crop; sombra mais funda pede SHADOW 0,44 (0,275→0,36 ainda lia
   clara — backlight/Lambert Wrap lavam ~metade do gradiente).
3. Parcial de restart drain não é entrega: rascunho sem base, caminho
   do scratch anterior e padrões quebrados pelo replace global só
   aparecem rodando — auditar hash/caminho e executar antes de anunciar.
4. Branco segue degrau do limiar >235: ±0,007 de BASE move conta
   2,39→3,48%; calibrar pelo crop E pelo número, nas duas doses.
