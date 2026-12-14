# VARIANTE J — dose intermediária do nariz (0,40/0,60/0,80) + diagonal da bochecha (2026-12-14)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Scratch novo `rosto-varianteJ-2026-12-14/`, sem commit/push/integração,
sem decidir dose/base pelo Lucas, proj-hibana/protegidos intocados.
Contexto: peito/domo aprovado 2026-12-14 06:26, 0.1 não fecha; rosto H
moderada t=0,55 / HF forte t=1,0; I dose cheia apagou o nariz frontal
(risco "nariz invisível", sobretudo HF) e a diagonal de bochecha do
perfil cum restou fora da máscara I.

144 renders novos 800×800 = 6 variantes J × 8 poses
(base/ride/blow/amazon/ass/boner/cum/titjob) × frontal/3-4/perfil,
Godot 4.7.2, 0 SCRIPT ERROR (import1/import2/render/render2), hide só
nós `dress_001*`+`panties_001*` (hidden=11 nas 48 combinações),
`body_010*` nunca escondido — casaco/gola visíveis, declarado. Material
sem override via `import_vc.gd`, probe
`vertex_color_use_as_albedo=true` conferido nos logs. Renders H/I
reutilizados nas folhas como extremos dose 0 / dose 1,0.

**Desvios declarados:** (1) fila `/proc` com 5–9 Godots de outras
frentes; aguardados 240 s e rodado no `proj/` scratch próprio, sem
matar processo alheio (nunca pkill). (2) O serviço reiniciou no meio do
render (81/144 prontos); retomado só com `--only=J40F,J60F,J80F` no
mesmo projeto/import, fechando 144/144. `probe_J.json` final cobre só a
retomada; os probes das 48 combinações estão em
`logs/render.log`+`logs/render2.log` (hidden=11 em todas).

## O que a J faz (zero geometria, sem presumir dose/base)

Só normais + vertex color locais da primitiva `skin.face.003.vc`;
posição/ossos/pesos/morphs intactos, olho/cílio/lábio/boca primitivas
intocadas. 6 botões: J40M/J60M/J80M sobre H75S (moderada) e
J40F/J60F/J80F sobre H75SF (forte).

- **Nariz:** máscara I idêntica (|x|≤~16 mm, y1,6465–1,660 feather
  3 mm, z>~100 mm), dose d escala a camada inteira: normais
  0,90·d p/ proxy achatado (ny×0,04) e lift de cor 0,80·d.
  d=0,40 → 0,36/0,32; d=0,60 → 0,54/0,48; d=0,80 → 0,72/0,64.
  H = dose 0 e I75S/I75SF = dose 1,0 são os extremos nas folhas.
- **Bochecha (todas as J, máscara separada dose baixa):** diagnóstico
  novo — bochecha lateral |x|30–60 mm, y1,64–1,66 tinha ny média
  −0,29..−0,42 (mín −0,55) e `COLOR_0` lum 0,94–0,97, fora da máscara
  I: é a diagonal do perfil. Máscara: |x| entra 18→28 mm, sai
  52→68 mm; banda y1,642–1,658 feather 4 mm; z>55 mm feather;
  866 vértices w>0,1. Normais mistura 0,45·w p/ proxy achatado; cor
  lift 0,35·w só onde lum<0,97.
- **Peso zero medido** (`metricas_J.json`, as 6 variantes): nariz
  w=0,0 em y≤1,6435 (lábio/filtrum) e y≥1,663 (olho); bochecha w=0,0
  em |x|≤18 mm (lábio/filtrum) e y≥1,663 (olho).

GLBs: J40M `31f9c9c5a734baffdb6158b94f343fafa7df6c3cd41873e4a13c304bb26bc5b4`,
J60M `817b79446379f263a0233fa26f0a910ec5925d8f770a60258e271a8dc99570bc`,
J80M `ca96cb55dcf04ec26336cf04de6b5cb7a4783c61b714162a1c1c77f98cadb9f9`,
J40F `6c94320664ab90112a9159cede7f32a7b4b8aa1347051b3db623feb062ba44b6`,
J60F `a35da4fa71fc5654fe633a91587b257fae3ad3dc0e442b94978131006b6ba060`,
J80F `f84ec16a0be33b29c994d0d7b02e03d79e9a07d6ec872e9e3656857fb5e3982d`.
Bases: H75S `2bb3aab7e020e7799def69ce5ce8a41fe1d4b0ee1ab36b2a17743ffd8a7c7ebf`,
H75SF `8eca4297cf303dfceb101eb95c48490ac29c178081a30136e52a316540f3d9aa`;
contrapartes I75S `78f047b63bb94b72eadb6bd32e8acdd2bc7ca44f1a31e54b31f4d9c31b41530e`,
I75SF `15bc131e231d3e5c7bd9e340571b347dedf6e753e9baaee284a195b26e630842`
(os mesmos dos relatórios H/I).

## Medições (`metricas_J.json` + `diff_imagem_J.json`)

- **Olho/lábio preservados:** 20,26 mm / 9,76 mm nas 6 J;
  `max_local` vs base H **e** vs contraparte I = 1,000/1,000 (máx/p99)
  em face, lábios, boca, olhos e pescoço — zero geometria.
- **Underside (ny média / cor lum média):** H −0,209/0,916 →
  J40 −0,143/0,934 → J60 −0,107/0,944 → J80 −0,070/0,953 →
  I −0,033/0,962 (moderada; forte quase igual). Gradiente monotônico.
- **Bochecha:** ny média −0,377→−0,239, ny mín −0,551→−0,418, cor lum
  média 0,959→0,966 (igual nas 6 J; a dose do nariz não a afeta).
- **Nariz frontal p5 (caixa fixa, base):** H 186,3 → J40 202,7 →
  J60 210,3 → J80 216,7 → I 222,0 (forte +0,3). Cum: 171,3 → 179,7 →
  184,0 → 189,0 → 191,7. Titjob: 187,3 → 203,3 → 211,3 → 218,0 →
  222,0. Dose legível em número, sem salto.
- **Perfil triângulo (só pele, média):** base H 209,1 → J40 211,8 →
  J60 212,3 → J80 212,7 vs I 211,6; titjob H 210,0 → J 213,2–214,1
  vs I 212,5 — a bochecha clareia o perfil além da I mesmo com dose
  de nariz menor. Cum: H 181,5 → J 183,0–184,3 vs I 184,7 (ainda
  abaixo da I cheia). p5 da caixa não muda (contaminado por
  lábio/cabelo, como na I — vale média + olho).
- **Íris idêntica:** ciano frontal igual à base H em cada pose
  (−0,1% a −0,4% vs E12). **Peito:** fração lum>240 = 0,000 em todas
  as J (base/cum/titjob), igual H/I; E12 base 0,041.

## Folhas (olhadas)

- `sheets/folha_J_frontal_8poses.png` sha `84a0d37ba094deffa3717a1b09a15ace6a9a66a401ffcb42b71ea2a927290a63`
- `sheets/folha_vistas_J60_8poses.png` sha `72589048185a48373ee010a0ffa80b030b571f5ffaa68cca8f5c39acf9c5ee23`
- `sheets/folha_J_perfil_8poses.png` sha `04d14cebbb3d24cca7d68272a7c0bf329b7cf304d09aa0e2519981f4deaecd80`
- `sheets/folha_zoom_nariz_J.png` sha `f8bc7c750c1892492b5ffecdeda5c775aaddba50b4a235ebb6c796d99de0c23d`
- `sheets/folha_blow_J_vs_V30_f040.png` sha `242211300199ba89c7183cfc240544eaa56378d1a0cb1f5d4e1bbc2e5b9b2b62`

V30: só `blow` tem close de rosto (f_040) — lado a lado, **boca
oclusa pela peça**, enquadramento 3/4 fechado de cima **sem
equivalente direto** na câmera facial do jogo (inclusive sem
equivalente de perfil); demais 7 poses **sem equivalente direto de
close facial no V30** (declarado). Comparação é de
proporção/tom/cabelo/sombra. No V30 o nariz frontal também é só hint
suave — dose intermediária não foge da referência.

## Veredito honesto (olhado, sem decidir pelo Lucas)

- **Nariz: o gradiente funciona e é legível no zoom.** Dose 0 =
  pontinhos marcados; 0,40 = hint claro de narina, bem mais suave que
  H; 0,60 = hint suave, nariz ainda presente frontal; 0,80 = quase
  apagado, perto da I; 1,0 = apagado. Na cum (underside exposto) o
  hint sobrevive até 0,80. Moderada × forte quase não muda o nariz —
  a diferença H/HF está no resto do rosto, não nesta camada.
- **Diagonal da bochecha: clareou, NÃO sumiu.** No perfil cum a
  diagonal sob a ponta continua lendo em todas as J (mais suave que
  H, comparável à I); base/blow/titjob perfil sem cunha. A dose baixa
  (0,45) + banda y1,642–1,658 não basta p/ a cum — resíduo declarado.
  Próxima alavanca, se o Lucas quiser apagar: dose de bochecha maior
  e/ou banda mais baixa/larga, sabendo que achatar demais apaga a
  forma da bochecha no frontal (866 vértices já é área grande; no
  frontal J não lê chapado nem lavado — blush preservado).
- **Sem artefato novo** de filtrum/lábio/olho nas 8 poses × 3 vistas;
  amazon/ass cabelo espetado/farpas e casaco continuam (defeito
  conhecido, fora do escopo). Pontinha do lábio no perfil continua.
- Comparar: dose 0 / 0,40 / 0,60 / 0,80 / 1,0 lado a lado nas folhas
  (moderada à esquerda, forte à direita); dose e base continuam
  decisão do Lucas, J não presume nenhuma.

## Referências

Método não é novo (mesma camada proxy da H/I, só dose escalada +
máscara lateral): face-proxy com achatamento vertical e máscara p/
preservar detalhe onde se quer (ex.: nariz) —
https://tools.fondant.gg/custom-normals/face-proxy-params/ ;
normais custom de proxy mascarado exportáveis via glTF —
https://www.agskills.dev/EL4CTEO/blender-skills/blender-stylized-npr ;
recessos como camada autorada separada da geometria —
https://studiotakuetsu.itch.io/anime-cel-shading-3d
(nenhum asset copiado).

## Aprendizado

1. Escalar a camada inteira (normal+cor juntas) dá gradiente limpo e
   monotônico em p5/ny — dose é botão contínuo, não interruptor.
2. A diagonal do perfil era normais laterais p/ baixo fora da máscara
   central; máscara lateral clareia a média do perfil além da dose
   cheia central, mas a cum expõe o limite da dose baixa.
3. Retomada pós-restart com `--only` no mesmo import fecha o lote sem
   re-renderizar o que já estava pronto — conferir contagem por
   variante antes de retomar.

Arquivos: `build_varianteJ.py`, `make_sheets_J.py`, `metricas_J.json`,
`diff_imagem_J.json`, `probe_J.json`, `renders/` (144), `sheets/` (5),
`proj/varianteJ*.glb` (6), `proj/render_J.gd`, `proj/import_vc.gd`,
`run_godot.sh`, `logs/`, `MANIFESTO_J.sha256`.
