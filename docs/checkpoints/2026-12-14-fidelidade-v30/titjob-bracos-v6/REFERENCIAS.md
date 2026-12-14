# Referências profissionais (pesquisa 2026-12-14, v6)

## Dentro/fora na malha (substitui proxy elipse `palm_clip_e1`)
- Winding number generalizado (Jacobson, Kavan, Sorkine-Hornung,
  SIGGRAPH 2013): soma dos ângulos sólidos assinados / 4π; ~1 dentro,
  ~0 fora, 0,5 na superfície; robusto a furos, gaps e
  auto-interseção — o teste de dentro/fora para malha quebrada.
  https://igl.ethz.ch/projects/winding-number/robust-inside-outside-segmentation-using-generalized-winding-numbers-siggraph-2013-compressed-jacobson-et-al.pdf
  https://algorithm.tamnd.com/generalized-winding-number/
  https://hwan-h-heo.github.io/blogs/posts/generalized-winding-number/
- Paridade de raio falha com buraco/cascas duplicadas/sobrepostas;
  winding assinado degrada graciosamente e mede confiança.
  https://axiomsim.normetry.com/wiki/en/a/winding-numbers-and-volumetric-repair-of-non-watertight-meshes

## Oclusão / projeção visível
- Visibilidade de um objeto da câmera = fração projetada não-ocluída;
  método clássico: raycast da câmera aos pontos do objeto — ponto com
  interseção entre câmera e ele está ocluído; alternativa depth-buffer
  ortográfico comparando depth do vértice com o depth rasterizado.
  https://patents.justia.com/patent/20230281918
  https://patent.fyi/US20260388172/
- Aplicação v6: raycast câmera→vértices de palma/mão contra
  triângulos oclusores (corpo sem a própria mão + manga `body.010*` +
  peça), nas câmeras reais `f080close`/`gripclose` do render;
  métrica = fração visível + células projetadas visíveis por lado.
  A primeira versão por depth-buffer de vértices mentiu (palma L
  0,98 "visível" atrás do peito — vértices oclusores esparsos deixam
  buracos); triângulo é o mínimo honesto.

## Mão/dorso (herdado v5, reverificado)
- Dorso é plano amplo que se divide em tendões p/ os nós; palma é
  côncava com pads thenar/hypothenar; gesto primeiro: linha
  antebraço→punho→palma→cascata de dedos; silhueta legível.
  https://sarahclaritystudios.com/chapter-1-hand-block-ins-and-common-grips/
- Dedos agrupados (médio/anelar/mindinho juntos, índice levemente
  solto), curl escalonado (mindinho fecha primeiro), espaçamento
  uniforme lê artificial; agrupar reduz espaço negativo e lê a
  silhueta. https://blog.animschool.edu/2025/06/13/posing-hands-for-animation-2/
  https://blog.animschool.edu/tag/animating-hands/
- Polo define o plano do cotovelo; twist/pronação é do antebraço,
  não do punho (detalhe em `REFERENCIAS_v5_ref.md`).

Aplicação v6: alvo de projeção visível do dorso/palma medido por
oclusão real (não contato), winding p/ clip de palma na malha,
mantendo clip de dedos 0/contato/`max_local`; sem empilhar decurl
de dict de mãos v15/squeeze sobre o dict de braços (frentes
separadas: forma da mão e squeeze não entram neste dict).
