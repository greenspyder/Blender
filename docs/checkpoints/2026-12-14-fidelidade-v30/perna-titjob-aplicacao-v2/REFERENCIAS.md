# Referências — perna titjob aplicação v2 / P4 (2026-12-14)

Pesquisa antes de aplicar (fontes citadas; aplicação declarada):

- Perda de volume/estreitamento do joelho dobrado é o defeito principal a
  corrigir no skinning da metade inferior; pesos misturam ossos vizinhos
  ao redor da junta.
  https://download.autodesk.com/us/3dsmax/2012tutorials/files/GUID-4F676CAA-1C0A-465F-BD0E-19AF4B1F0B14.htm
- Fan/helper bones seguram volume copiando meia rotação de cada lado da
  junta (pelve/coxa no exemplo; aqui AUX-knee entre coxa e canela, já
  existente no rig com driver swing/twist) e Corrective Smooth depois do
  Armature como acabamento.
  https://blenderartists.org/t/how-do-you-create-a-leg-that-blends-smoothly-with-the-torso-when-it-moves/1381835/5
- Delta mush / corrective smooth: suaviza a malha posada e devolve o
  detalhe do rest; corrige crumpling e perda de volume do LBS em
  joelhos/cotovelos/ombros; máscara por peso torna a correção local e a
  correção pode ser bakada em morph targets.
  https://algorithm.tamnd.com/delta-mush/
  https://meshmorpher.com/docs/studio-and-graph/geometry/delta-mush-experimental
  https://superhivemarket.com/products/jointforge/docs
- Corretivo (shape key) chaveado pelo ângulo da junta é a solução padrão
  onde peso não resolve: joelho = restaurar rótula/reduzir pinch;
  quadril = suavizar dobra. Driver pela flexão, dose não presumida.
  https://bitsoulhosting.com/marketplace/blog/corrective-shape-keys-blender-game-characters
  https://polycount.com/discussion/167515/3dsmax-skinning-how-do-i-fix-the-hip-area-when-thigh-bends-up-and-out
- Da base verificada (aplicação P0–P2, RELATORIO e6b92040…): P4 =
  alargar faixa do AUX-knee + corretivo de rótula; fechar p99 pede P4 ou
  corretivo de coxa único, não mais suavização de pesos (40–80 it piora
  o top-4). Receita do diagnóstico em
  `../perna-titjob-diagnostico-2026-12-14/RECEITA.md` (P4: AUX-knee
  y rest ~0,60–0,72 com fade + volume frontal do joelho 4–8 mm).

Aplicação aqui: sonda mostrou as arestas >1,65 concentradas na coxa
alta/virilha (y 0,90–1,00), com joelho p99 1,388/max 2,043 e canela
max 2,043 segurando o percentil da perna. P4 aplicado = transferência
autorada de peso coxa/canela → AUX-knee (perfil peak 0,35, y 0,55–0,78
com fade suave, top-4 só na máscara) + morph `protoPerna_rotula`
(bulge frontal 6 mm, gaussiana na patela) + morph corretivo de coxa
único `protoPerna_legfix` (corrective-smooth posado bakado, máscara
coxa alta fora da linha média) entregue em dose 0 com variante
renderizada — dose é do Lucas. AUX-hip alargado foi testado como
diagnóstico e descartado (virilha max 4,64–6,26).
