# H12 arco H11A/D na base/rest + driver 8 poses + crease recuperado + cunha tuck novo — variantes p/ Lucas julgar (scratch)

ROSE 0.0.10 · Fidelidade V30 · 2026-12-14. Continuação H11: Lucas aprovou
peito/domo (direção), estender p/ base. Defeito H11: base sem correção do
domo (cap blob baixo/lateral 53×44 mm, bicos 167 mm, prateleira fundida,
perfil cônico pico z183), perfil alongado/cunha, crease p95 piorou
(25,4/28,5°), torpedo 1,22–1,40, subida prateleira 19,8–21,3.
**Scratch novo apenas** (`helper-domo-h12-2026-12-14/`): sem
commit/push/integração, `proj-hibana`/protegidos intocados, força **não
decidida** (H12A/C de H11A moderado; H12B/D de H11D underside/arco).
Protótipo scratch não é 0.1.
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
Hide Godot somente `dress_001*` + `panties_001*` (só `dress_001` existe na
cena; log `[hide] dress_001` ×4), nunca `body_010*` no normativo. DIAG
`body_010` oculto só separado/rotulado (`_DIAGsemBody010.png`, zoom).

## Referências pesquisadas antes de construir

- Corrective/pose-space: correção é delta sobre a malha deformada
  (Delta = forma corrigida − forma deformada), sculpt na pose que falha:
  https://studio.blender.org/blog/rig-with-shape-keys-like-never-before/ —
  aqui o inverso controlado: o delta de base entra no rest e sai do morph
  corretivo, preservando a pose corrigida aprovada.
- glTF morph: posição = base + Σ peso×delta, deltas aplicados antes do
  skinning (bind space): https://dev.to/charlotte_nelson_9aadde70/skeleton-based-scaling-or-morph-targets-building-height-weight-chest-and-hip-sliders-for-a-3d-d17
  — é o que torna a compensação exata: `bind+Δ` com morph `delta−Δ` dá a
  mesma soma em qualquer pose com peso 1, e `bind+Δ` sozinho nas de peso 0.
- Taubin (+λ/−μ): low-pass sem drenar volume, ao contrário do Laplaciano
  puro: https://alleninstitute.github.io/serra/accuracy/ e
  https://cstopics.com/encyclopedia/graphics/geometry-processing/mesh-algorithms/mesh-smoothing-laplacian-taubin
  — fairing dirigido ao crease com máscara estreita (a larga piorou, medido).
- Relatório H11 lido integral (GLBs A `dcefe834…d1b1`, D `c5cf5bac…c4c3a`,
  hashes conferidos na carga). Frames V30 `f_080`/`f_083` na folha.

## O que foi construído (`gerar_h12.py`, de H11A/D)

**Não é driver-all** (medido: helper peso 1 na base colapsa bicos
167→20,7/18,5 mm — o morph é o aperto titjob inteiro, não só o arco).
Mecanismo = **bake no rest + compensação no morph**:

- Arco autorado em coords **base posadas** (centro domo y1323, bicos
  x±83,5 z187,9): medial p/ ±77/±74 (gate z>138, vale protegido), lift
  +4/+6, topo enche +5/+8 (rampa→curva), prateleira frontal recua
  6/9 + sobe 4/6, underside atrás enche 4/6 + desce 2/3, flanco
  +3/+5, polo recua 2/3,5; fairing Taubin mascarado 18/26 it. (linha
  média protegida). Cap: herda campo atenuado + escala xy 0,72/0,65
  (y √s) + fit baixa-freq + fairing + re-assenta saia 3D + normal
  analítica feathered. Dress herda ×1,05, `body.010` ×0,85.
- `POSITION bind += A_base⁻¹·disp_base`; morph `helper_domo_titjob −=`
  o mesmo delta_bind. Normal idem (bind novo p/ normal desejada base;
  morph compensa p/ normal titjob exata). **Titjob peso 1 preservado
  exato nas puras** (disp offline 0,0 mm corpo/cap/body.010/cabeça);
  base e demais poses peso 0 herdam o arco transportado pelo LBS.
- **Crease (H12A/B)**: fairing Taubin dirigido, máscara estreita
  (A: y>640/z>150, 25 it. λ0,45; B: y>660/z>170, 50 it. λ0,40) como
  extra no morph; cap/dress seguem por vizinho mais próximo. Varredura
  (`explore2.py`): máscara larga/todo-domo e adaptativa por ângulo
  **pioram** o p95; estreita recupera.
- **Cunha (H12A/B)**: tuck **direcional novo** sob o domo
  (−x4/−y6/−z8 mm na janela y500–720/z0–220/|x|35–150, suavizado nos
  únicos). Testados e piores (`explore_wedge.py`): shrinkwrap ao corpo
  (exposto 1296→1286, flips 185→607), coluna frontal (→1244, flips
  908), relax da herança (flips caem p/ 11–46 mas exposto sobe p/
  1936). Direcional é o único que baixa exposto sem explodir flips.
- Variantes: **H12A** mod base+crease/cunha · **H12B** forte(D)
  base+crease/cunha · **H12C** mod base puro (controle, titjob = H11A)
  · **H12D** forte base puro (titjob = H11D). Sparse compactado, órfãos 0.

## Medições (`medir_h12.py`/`medicoes_h12.json`, LBS+morph offline, defs. H11 + base novo)

Base (helper peso 0):

| base | bicos | vão z>150 | largura z>150 | pico z | vale prof. | subida prateleira | cap bbox | cap resíduo anel | saia p10/med | bico/anel |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| H11A/D | 167,0 | 39,9 | 237,6 | 183,4 | 45,5 | 33,1 | 53×44×49 | 2,50 | 5,7/8,9 | 7,2 |
| **H12A/C** | **154,5** | 58,2 | 241,6 | 177,9 | 39,9 | **38,0** | **48×34×37** | **1,70** | 4,4/6,7 | 8,2 |
| **H12B/D** | **148,3** | 49,4 | 243,5 | 176,7 | 38,6 | **40,2** | **48×32×31** | 1,94 | 4,9/8,1 | 8,4 |

Titjob (helper peso 1):

| titjob | bicos | vão z>260 | largura | pico z | torpedo | subida | underside | crease méd/p95 | exposto | flips |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| H11A | 129,4 | 4,5 | 222,2 | 306,0 | 1,377 | 19,8 | 284,6 | 10,93/25,43° | 1296 | 185 |
| **H12A** | 127,4 | 4,5 | 218,0 | 306,0 | 1,404 | 19,8 | 284,6 | **10,28/23,88°** | **1262** | 226 |
| H11D | 126,3 | 2,8 | 243,4 | 297,0 | 1,220 | 21,3 | 281,6 | 12,10/28,53° | 1296 | 159 |
| **H12B** | 126,7 | 2,8 | 239,4 | 298,5 | 1,247 | 21,3 | 281,6 | **11,47/26,84°** | **1275** | 212 |
| H12C/D puras | = H11A/D | = | = | = | = | = | = | = H11 | 1296 | 185/159 |

Crease **recuperado abaixo do H10** (A 23,88 < H10A 24,19; B 26,84 <
H10D 27,73), subida/underside preservados; custo: torpedo +0,027
(fairing levanta o pico/largura cai 4 mm) e flips +41/+53 do tuck.
Disp vs fonte: base corpo máx 9,9/14,3 mm, cap 13,4/19,0; titjob puras
**0,0 mm** em tudo; H12A/B titjob corpo máx 4,7/9,0 (só crease),
body.010 11,1 (tuck), cabeça 0,0. GLB 14.122.000–14.122.452 B
(+~12 KB vs H11), órfãos 0/0; residente não medido no S25.

Driver `breast.*` 8 poses (H12A renderizado): titjob 16,14/16,14°→w=1,0;
blow 55,03/51,55→0,0; cum 10,93/3,29→0,0; ass 0,0/0,96→0,0; demais 0,0.
Bake presente nas 8: distância de bicos H11 167,0→H12A 154,5 (base/
ride/amazon/boner), ass 167,4→154,9, cum 219,4→204,1, blow
232,7→218,0, titjob 129,4→127,4 (só crease). Driver vs manual 8 poses
× front/chestfront: **`max_local` 0, 0 px >12 nos 16 pares**. Não
integrado; transição contínua não testada.

## Visual olhado (98 renders err=0, 0 SCRIPT ERROR, import/render exit=0)

Folha `sheets/folha_h12_h11x12_base_titjob_v30.png`: H11A|H12C|H12A|
H11D|H12D|H12B × base chestfront/chesttq/chestsidewide, titjob front/
chesttq/chestsidewide/face + V30 f_080/f_083 lado a lado com crops
declarados. Zoom `sheets/zoom_h12_base_crease_cunha.png`, driver
`sheets/folha_h12_driver_8poses.png`.

- **Base frontal/3-4: melhorou de verdade.** Cap menor, centrado e mais
  alto (blob lateral do H11 sumiu, zoom 1ª linha); domo mais redondo/
  cheio, vale mais suave, underside com sombra de arco; H12B o mais
  cheio, H12A o mais contido. Borda do cap ainda irregular/orgânica.
- **Base perfil: melhorou, ainda cônico.** Underside sobe em arco
  (B > A), mas o topo continua rampa inclinada até a ponta — projeção
  pontuda não sumiu, só encurtou (pico 183→178/177).
- **Titjob:** puras idênticas ao H11 no olho; H12A/B topo mais liso no
  3/4 (crease), perfil continua alongado como H11; cunha cinza ainda
  visível sob/ao lado do domo, levemente mais tucked — limite da roupa
  `body.010` com número acima, nunca escondida no normativo.
- **Rosto:** idêntico (face `max_local` ≤5, 0 px >12).
- **V30 f_080/f_083: SEM equivalente direto pleno** — close de baixo com
  mãos/peça, pele morena × clara, enquadramento sem rosto; só família
  frontal titjob comparável. Base/perfil/face: sem equivalente direto.

## Portão max_local (`comparador_max_local.json`)

Puras vs fonte: titjob quase idêntico (2–75 px >12 em borda de silhueta
por arredondamento float32/sparse, face 0; geometria offline 0,0 mm),
base diff grande e esperada (arco/cap, 126.918–136.649 px no
chestfront), face base 0 px. H12A/B titjob: diff do crease/cunha
(1.454–18.182 px). Driver vs manual H12A: 0 em tudo.

## Fila Godot

Sem janela global após 120 s via `/proc/*/exe` (load ~26, outras
frentes) — rodado isolado neste projeto scratch, 1 Godot/projeto,
nunca pkill/tocar alheio; import/render exit=0, 98 renders err=0.

## Hashes integrais (sha256)

- H12A GLB `3d3f9919ad9c33ffa4d72430cc32d88908c54a8edbb8c5d92a7ac9baee70435e`
- H12B GLB `f91ba858f5a328e0d2fd7df66f24fb179f5d240f1b5ab04351e43c4998eb23fc`
- H12C GLB `6423f32f9f53d2f82165df3965535f35e115562d8193d567fe7d22fc0a24c647`
- H12D GLB `907993292a83caa30a5f733f7054bf9af2b53a76bae28d72a0538507a3e4e155`
- Folha `7e86e778c0c1035997322fc0a3f5977b34b140e75fd546d1333ee382e4f79635`
- Folha driver `79c87006f52322f4361c804967149991799129e1582614e9e59f4fdb57de89a0`
- Zoom `b8e3933599b9448e6fac3b957a9e946f10802e5cbcd602d8fa43bf8cf661e1e2`
- `medicoes_h12.json` `096922e2929ebba552c50977ce68583a004a02c7fce200e27b313f8f6539f872`
- `comparador_max_local.json` `c54934c5efeaf79de755673d3bf2d6daceedaf037fea65cae7f343e9b9144a71`
- `h12_report.json` `6c24fb01e92b3ca7cec96a14dbbfc9b4b7126124572934a462441bd218a865b1`
- Fontes H11 conferidas: A `dcefe834c91af5ed75a066bcf1ab5dad28ea6eaba6906cc25958fa366059d1b1`
  / D `c5cf5bac1c029ce978ff0dead63ea63d644649a79f43c25dec5bc2c5ee1c4c3a`
- Manifesto completo (todos os arquivos): `MANIFESTO_H12.json`

## Veredito honesto e aprendizado

H12 entrega o eixo pedido com número e olho: arco na base/rest sem
tocar o titjob aprovado (puras disp 0,0 mm, driver 8 poses
`max_local` 0, bake nas 8 poses bicos 167→154/148), cap base de blob
53×44 p/ 48×34/32 centrado, subida base 33,1→38,0/40,2, crease
recuperado abaixo do H10 (23,9/26,8°), cunha exposto 1296→1262/1275.
**Não fecha o V30 nem é 0.1**: perfil base ainda cônico/rampa, titjob
ainda alongado, cunha cinza visível (flips +41/+53 é o custo do tuck),
torpedo +0,027, mãos/peça ausentes. Aprendizado: (1) estender correção
p/ base é bake+compensação, nunca driver-all — o morph é o aperto
inteiro; (2) crease só recupera com máscara estreita — fairing largo
cobra no p95; (3) cunha saturou em 4 famílias de tuck, direcional é o
menos pior. Próximo: Lucas julgar H11×H12 na folha (H12A mod × H12B
forte, puras como controle); PC/S25 antes de qualquer integração.
Nada integrado/commitado/pushado.

Arquivos: `gerar_h12.py`, `medir_h12.py`, `make_sheet.py`,
`helper_common.py`, `cache_posed.py`, `explore2.py`, `explore3.py`,
`explore_wedge.py`, `proj/render_h12.gd`, `run_godot.sh`,
`h12_report.json`, `medicoes_h12.json`, `comparador_max_local.json`,
`MANIFESTO_H12.json`, `renders/` (98 PNG), `sheets/`, `logs/`.
GLBs de `proj/`, cache `.godot` e caches posados apagados
(duplicatas regeneráveis via `cache_posed.py`/`run_godot.sh`).
