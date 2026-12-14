# Titjob protótipo G — polegares/dedos, bolas/glande, aréola cap, volume variantes, coxas (2026-12-14)
Scratch novo sobre o F, sem commit/push/integração, proj intocada.
Base F (RELATORIO_F_ref sha 54c8d6be…, folhas ffbc85a1…/faa9fd4b… conferidas).
Hide somente `dress_001*`+`panties_001*` (11 malhas), nunca `body_010*`; casaco/mangas
`body_*` continuam visíveis (declarado). Godot 4.7.2 Xvfb, 1 instância minha por vez
neste projeto, nenhum processo alheio morto.
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo
ou declarar sem equivalente direto; print isolado não basta; portão `max_local`;
Lucas/PC/S25 portão final.
Equivalência V30 f080 = PARCIAL declarada (como no F): mesmo close de torso; vídeo tem
mangas, peitos enormes com bico rosa definido e peça rosa grande abaixo dos peitos;
jogo sem roupa com casaco residual, peitos menores, aréola rosa difusa, peça escura
entre os peitos. Volume G é PROVISÓRIO em 3 variantes, sem decisão do Lucas.

## O que mudou no G (só cópias scratch)
- Grip `proj/dicts/depoisG11.json` sha 9568659f…: sobre depoisF6 — base do polegar
  −24°/30° (oposição: ponta desce e enrola p/ trás), curl polegar .02 ×1,65 e
  rotação .03 (−20°/15°), spread dedos −6° eixo z, curl diferencial por dedo
  (index 0,97/middle 1,05/ring 1,11/pinky 1,18), translação fora/trás 2/2 mm.
  Busca em grade (search_g/grid_g/grid_g2/grid_g3, ~400 candidatos) com penalidade
  de horizontalidade do polegar, separação de pontas e clip. Rejeitados no olhar:
  G1 (polegar ainda barra), G6/G9 (idem + clip 5), tscale polegar (clip 20–42).
- Peça `proj/penis_hibana.glb` sha 8c7a74e1…: bolas redondas curtas — compressão
  vertical p/ o pescoço ×0,58, largura −24% x; sulco central de dois lobos; pinça
  de pescoço 18%. Glande fronteira SUAVE sem split de triângulo: UV custom
  (u=θ, v=altura) + textura gradiente ondulada (`penis_gradient.png`, transição
  ~14 mm). COLOR_0 na peça foi testado e IGNORADO pelo import Godot (peça branca
  no G1) — por isso textura; cor de vértice interpolada evitaria a serrilha, mas
  não chegou ao render nesta malha.
- Peito: morphs `protoG_breast_a/b/c` (cage sha a72689c4…) = volume F ×1,0/1,45/1,9
  + clivagem (parede medial p/ fora, canal p/ a haste) + polo inferior redondo +
  slope superior anti-prateleira + cap aréola/bico em GEOMETRIA (perfil cosseno
  C1, derivada zero na borda/centro; aréola r24 mm/h3,5 mm, bico r10,5 mm/h9 mm).
  Aréola SEM textura-alvo: cor por vértice sutil (sRGB; linear escurecia a pele
  no Godot) em material clonado `skin.001_G_vcol`, textura do F removida.
- Coxa/virilha: morph `protoG_thigh` corretivo de topologia (não repintura) —
  encolhe a seção ao redor do eixo do fêmur (20% proximal → 7% joelho), abre a
  medial 5 mm, sulco inguinal 5 mm, suavizado no grafo.

## Medições (LBS sem AUX, mesmo método F×G)
- Dedos×peça G11: dentro da elipse e<1,0: **0/920** (e<0,85: 0, deep 0);
  distância mínima 3,1 mm (F 3,3), p10 15,2 mm; contato (0,8–9 mm) **34**
  (F 29), oclusão frontal 113 (F 167 — dedos menos na frente da haste).
- Polegares: ponta L y 0,708 → **0,663** (−41 mm vs base; F +4 mm), R y 0,648 →
  **0,605** (−47 mm); pontas x +0,046/−0,062 (não cruzam o centro, enrolam na
  lateral inferior do peito/haste). Pontas dos dedos espalhadas em x e y
  (L x 0,023–0,050, R x −0,080…−0,021).
- Bolas posed: ymin 0,541 → **0,572**, largura 0,069 → 0,071, altura <0,62:
  0,079 → **0,048** (redondas/curtas); ponta ymax 0,794.
- Peito: frente z F 0,241 → a 0,244 / b **0,251** / c 0,258; folga peito×peça
  mín 1,2–1,6 mm nas 3 variantes (anti-clip).
- max_local: F global 6,150 → a 6,096 / b **6,192** / c 6,289 (custo do volume
  declarado); perna 4,638 → **4,797** (custo do corretivo de coxa, declarado);
  p99 torso b 3,074.
- Rosto: `G11b_face.png` byte-idêntico ao `F_face.png` (cmp). Probe G11b:
  applied 931, hidden 11, driver 0,500/0,299/0,699 + protoD 1,0/1,0 +
  protoE_wrap 1,0 + protoF_breast 0,0 + protoG_breast_b 1,0 + protoG_thigh 1,0.

## Veredito visual (olhado: frontal, quarter, perfil, close grip, f080, rosto, virilha)
MELHOROU, sem fechar: (1) polegares — barras horizontais longas do F sumiram;
polegares curtos/diagonais apoiam na lateral inferior dos peitos e os dedos da
direita leem separados/diagonais; ainda há um segmento horizontal curto no centro
e os dedos da esquerda agrupam embaixo. (2) Bolas — redondas/curtas, sem o saco
alongado do F. (3) Glande — fronteira suave, serrilha sumiu. (4) Aréola — alvo
chapado sumiu, mas virou mancha rosa difusa e o cap/bico quase não lê no frontal
(só leve relevo no perfil); longe do bico definido do V30. (5) Peitos b maiores,
prateleira menor, canal de clivagem visível; variantes a/b/c na folha p/ o Lucas.
(6) Coxas — sulco de virilha mais legível, mas as coxas continuam enormes no
frontal (pose + malha; corretivo não resolve proporção). NÃO está igual ao V30.
Folhas: `folha_v30_C_D_E_F_G.png` 63f3e1e6…, `folha_C_D_E_F_G_vistas.png`
e6395e67…, `folha_variantes_volume_G.png` 5c83aaac…

## Pesquisa (citada)
- Grip cilíndrico: dedos flexionam ao redor do objeto e o polegar faz
  contra-pressão/oposição (abdução+flexão+rotação medial do metacarpo) — base da
  rotação de oposição + curl diferencial: https://fremma.tech/notes/hand-grip e
  modelo cinemático de mão p/ power grasp cilíndrico:
  https://www.sciencedirect.com/science/article/pii/0021929092902723
- Cor por vértice interpola suave entre vértices (sem linha dura de material),
  resolução atrelada à densidade da malha — por isso aréola difusa nesta malha:
  https://immersion-3d.com/tech/vertex-color-baking/
- Blend shapes/morph targets como corretivos de pose no glTF/Godot:
  https://www.npcmotion.com/glossary/blend-shapes

## Aprendizado
1. COLOR_0 float na peça é ignorado pelo import Godot aqui (branca); no corpo
   funciona, mas exige valores sRGB (linear escurece/satura). Fronteira suave
   confiável = UV custom + gradiente. 2. Polegar-barra é o segmento distal:
   oposição na base + curl .02 alto + rotação .03 quebra a barra sem clip;
   encurtar por escala de osso clipa. 3. Cap C1 em malha grossa (tris ~11 mm)
   não lê sem cor definida — geometria e cor precisam subir juntas, ou a
   reconstrução traz topologia de bico. 4. Corretivo de coxa melhora o sulco,
   não a proporção frontal.

## Próximo passo único
Lucas julgar a variante de volume (a/b/c) e o grip G11 nas folhas; se aprovar,
integrar como corretivos da pose titjob (protoG_breast_X + protoG_thigh +
depoisG11 + peça G, peso 0 fora da pose). Mãos/bico/coxas definitivos ficam p/ a
reconstrução da malha. Lucas/PC/S25 = portão final. Nada anunciado como pronto.
