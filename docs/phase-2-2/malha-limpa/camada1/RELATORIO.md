# Camada 1 malha limpa Hibana — H16 + rosto emit + hair_back (2026-12-15 noite)

Scratch apenas, sem Godot, sem commit. `export/hibana_limpa.glb` (v0,
`65dcf9e8…`) intacto; variante em `camada1/hibana_limpa_v1.glb`.

## Entrega

- `hibana_limpa_v1.glb` — 11.282.916 bytes, sha256
  `1efeb596128ae88b29606bab7d47341ab6c4bdc2f0e7bea4907ef49642177666`
  (determinístico: 2 execuções, mesmo sha).
- `build_camada1.py` — reproduzível:
  `git -C ../harness/wt show HEAD:DynamicInteraction/game/assets/hibana.glb > /tmp/hibana_ce3b786.glb`
  e `python3 build_camada1.py --atual /tmp/hibana_ce3b786.glb`
  (limpa e patch H16 têm default; `--atual` é o GLB ce3b786
  `348dce87…`, fonte das texturas/UV emit).
- `validar_camada1.py` — 34/34 checks OK (parse independente).
- `metricas_camada1.json` — números da construção.
- Render (pai, um Godot por vez):
  `cd ../harness && ./render.sh todas ambas ~/workspace/scratch/malha-limpa-2026-12-15/camada1/hibana_limpa_v1.glb`

## 1. Seios H16 transplantados à limpa

Fonte: `retomada4-seios-2026-12-15/hibana_patch_h16.glb` (`5dd461c3…`),
prims 1/2 do `body.011` (superfície H16 3609 verts/6941 tris + aréola/bico
autorado 770/1440). Nota: o GLB atual ce3b786 já contém esse patch, mas a
prim de pele foi editada depois (1099/3609 verts diferem >1 mm, região
underbust y<1,41 — bake posterior); usei o patch histórico julgado, como
pedido. Aréola é idêntica nos dois.

- Corte na limpa com a caixa histórica (centroide y1,04–1,52, |x|<0,26,
  z>−0,02): 7606/51956 tris removidos, 44350 ficam. Prims limpos
  `glare.014`/`skin.nipple.005`/`glare.003` do body.011 removidos (como no
  histórico; o glare de torso y0,88–1,48 sai junto).
- Assento de borda: distância geodésica à borda do patch (281 verts),
  blend smoothstep de 35 mm (667 verts na banda) para o ponto mais próximo
  da superfície limpa restante. Borda estava a med 7,6 mm / p95 32,3 /
  máx 49,9 mm da pele limpa (pior: borda inferior y≈0,99, patch dentro da
  barriga limpa); após assento, borda a máx 0,07 mm da pele. Interior
  intacto: 2964/3609 verts sem deslocamento — forma H16 preservada
  (projeção z máx 0,175 contra 0,129 do peito limpo em y≈1,35).
- Pesos: helper do patch preservados no interior (spine/breast.002/.004/
  DEF-breast); na banda de 35 mm, blend para os pesos do vértice limpo
  restante mais próximo (costura acompanha a pele nas poses). Ordem de
  juntas idêntica nos 3 GLBs (927, hash de nomes igual) — sem remapeamento.
- Normais do patch recalculadas (área); aréola verbatim (posições/normais/
  pesos); albedo `skin.nipple.005` = 0,86/0,30/0,40. **Sem COLOR_0** em
  nenhum prim (o histórico tinha branco porque o corpo velho tinha; a
  limpa não tem e o patch não precisa).

## 2. Rosto emit

- UV limpa **incompatível direta**: é a UV da fonte Blender (ex.: olhos
  u −0,43..0,44 contra 0,33..0,88 da emit; duv mediano 0,86). Aplicar a
  textura direto borraria o desenho.
- Alternativa medida que funcionou exata: posições dos 4 prims do
  `head.002` (eye.white/eyelashes/skin.face/eyes) são idênticas às do GLB
  atual (nearest 0,0 mm) e os conjuntos de triângulos por posição são
  iguais (1024/1248/528/2784 tris). UV emit transplantada por
  correspondência de canto de triângulo: 0 conflitos, 0 ambiguidade,
  diff final 0,0 contra a UV do atual. TEXCOORD_0 e _1 recebem a UV emit
  (no atual são iguais nesses prims).
- 4 PNGs embutidas copiadas byte a byte do GLB atual (= arquivos
  `assets/hibana_emit_*.png`, sha conferidos), `baseColorTexture` sem
  factor nos 4 materiais, sampler do atual (linear/mipmap). Casa com o
  `_override_skin_hair_albedo` do jogo (skin.face.002 texturizada, albedo
  branco × textura).

## 3. hair_back reconstruído (não verbatim)

Verbatim do atual **explodiria na folha**: bbox de repouso x±0,33,
y1,256–1,895, z−0,595..−0,018 com pesos spine.001–.006; sem o
`hair_front_corrective` (harness desliga) é a lâmina da folha controle
ce3b786 (base perfil/posterior). O corretivo é chaveado por posição do
GLB velho e não é camada da malha limpa.

Reconstrução medida: folha `hair.front.004` limpa (2 prims, mesmos
materiais hair.sam.007/.009 do hair_back atual) espelhada em z sobre o
plano z=0,045 — âncora: costas do cap `head.002` p4 zmin=−0,043; folha
resultante z −0,085..−0,049 (logo atrás do cap), y1,407–1,848, x±0,139.
Winding invertido, normais espelhadas, UV copiada. Pesos rígidos
`DEF-spine.006` (regime do cap: 82% spine.006; rígido não rasga nem
estica diferencialmente com a escala da coluna nas 8 poses). Nó
`hair.back.001` sob `ArmatureHibana`, skin 0 — mesmo nome/posição do
atual, então guarda-roupa/forma do harness tratam igual.

## Validação

34/34: parse, juntas 927 ordem/nomes/IBM idênticas à v0, pesos somam 1
(erro <1,2e-7), normais unitárias, índices válidos, sem COLOR_0, borda do
patch sobre a pele (máx 0,07 mm), interior H16 intacto, aréola verbatim,
UV do rosto = emit do atual (diff 0), imagens PNG íntegras, hair_back
atrás da cabeça com peso rígido. Accessors órfãos dos prims removidos
permanecem no arquivo (inofensivos; limpeza é camada de exportação).

## Riscos que a folha deve mostrar (não provado sem render)

1. Costura do patch na axila/ombro e underbust (banda deslocou até
   49,9 mm na borda inferior) — frontal/perfil/três-quartos base+titjob;
   resíduo leve na axila já existia no histórico.
2. Patch × casaco `body.010`/vestido (z máx casaco 0,174 ≈ projeção H16
   0,175): clipping vestida possível; folha sem roupa não julga isso.
3. Rosto: íris/blush/cílios devem voltar; conferir se a textura não lê
   espelhada/deslocada (UV é exata por construção, mas só o render prova
   a leitura) e o tom skin.face.002 × pele do corpo.
4. hair_back espelhado: leitura posterior/perfil (folha plana atrás do
   cap, pontas até y1,407 nos ombros), clipping no torso em blow/cum/ass
   (rígido com a cabeça), e se lê como cabelo ou como placa — é a peça
   mais inventada da camada; se ler mal, alternativa é autorar na fonte.
5. Titjob sem morph helper: aperto deliberado continua 0.2 (mãos dele),
   como no histórico.
