# Loop 2bab18f — massa menor, bandas mais redondas

Base: `2bab18f`. Lucas: formato das nádegas não legal, não
redondinho, imenso derretido, muita massa; olhar b1/81 com atenção.
Critério: só sobe se visivelmente mais redondinho e menos derretido
atrás/perfil/palco, sem regredir patch/mãos/canal.

## Variantes renderizadas e descartadas

- Escala `DEF-ass` leve (0,92/0,88/0,78) + coxa 1,14: mudou
  0,8–1,5% dos pixels, prateleira quase igual.
- Tilt menor + cintura por escala: perfil melhor, patch menos
  apresentado atrás.
- Escala `DEF-ass` forte (0,80/0,78/0,70): perfil menor, mas o
  patch partiu em dois lóbulos vermelhos e o ânus sumiu — descartada.
- Geometria força 1,5: trás mais redonda, mas degrau na cintura de
  perfil e mãos flutuando fora da massa menor — descartada.

## Variante aceita (folha base × candG)

- `hibana.glb` via `editar_massa_redonda.py` força 1,0 (script
  versionado ao lado, reproduz a partir da base): casca + roupa,
  fora patch/canal/centro baixo; lateral estreita embaixo/topo,
  profundidade da prateleira (topo) e da face inferior vem para a
  frente mantendo a coroa, massa baixa levanta 28 mm no pico —
  underside redondo em vez de derreter na coxa. Base + morph
  `opening` juntos. 4.210 vértices >1 mm, máx. 45,3 mm.
  Profundidade posterior (z mín.): y0,82 −104→−65 mm,
  y0,90 −152→−133, y0,98 −158→−146, y1,06 −145→−130.
- `hibana_opening.gd`: tilt da pelve 22°→~19,5°, puxão ao abrir
  0,08→0,06 e cintura mais cheia só nesta pose
  (`DEF-spine.001/.002` escala 1,10/1,0/1,10).
- `pose_stage.gd`: alvo das mãos acompanha a massa menor
  (x 132→128 mm, y 945→950, z −95→−92); pontas abertas
  x 130–133 mm, y 936–950 mm.

Leitura da folha inteira: atrás as bandas leem mais estreitas e
redondas, menos sino derretido; perfil sem a prateleira do topo,
transição cintura→coroa mais suave; patch/ânus intactos, mãos na
coroa. Residuais honestos: massa baixa ainda funde com a coxa,
mãos pálidas/fragmentadas no zoom, fio preto sob o patch segue,
palco ainda mostra patch deslocado na vista 3/4. Não é fechamento
de bunda/vagina/ânus.

## Medidas/testes

Canal igual à base: ride 88 mm/lateral 2,5 mm; amazon 55/13,7;
ass 42/9,6; boner 66/25,1. Base/ride/amazon/ass/boner sem roupa
renderizadas e lidas: sem regressão visível nova (pair quebrado
pré-existente).
PASS: `internal_anatomy`, `teste_controles_02`, `blow_grossa_xray`
(FAILURES 0), `male_body_toggle`, `v4_contact_limit`;
0 `SCRIPT ERROR` nos renders.
Sem prova no Galaxy S25; 0.1 segue aberto.
