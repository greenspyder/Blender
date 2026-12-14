# Referências profissionais (pesquisa 2026-12-14)

- Two-bone IK: solução analítica (lei dos cossenos) fixa a flexão do
  cotovelo; o polo resolve a ambiguidade de rotação em torno do eixo
  ombro→punho — o plano (ombro, punho, polo) é o plano do cotovelo.
  https://blog.littlepolygon.com/posts/twobone/
  https://masterallarts.com/learn/threejs-from-zero/s3-04-inverse-kinematics/
  https://interactiveprimer.com/concepts/computer-science/computer-animation/kinematics/analytic-two-bone-ik
- Braço humano: pronação/twist é do antebraço, não do punho; cotovelo é
  dobradiça (flexão só p/ frente), punho tem limites de flexão/twist
  próprios — alvo fora dos limites deve ser trazido p/ dentro.
  https://engine.kreative-kompas.com/docs/reference/cpp/AnimRig.html
- Pole target: não é "p/ onde o cotovelo aponta" diretamente; depende do
  eixo local e do pole angle, e bend em dois eixos gera twist indesejado
  no antebraço/ombro. https://blenderartists.org/t/elbow-is-not-pointing-towards-pole-target/1452321/6
- Mão natural: dedos não retos/paralelos — arco suave, agrupamento
  (middle/ring/pinky juntos, index levemente solto), curl escalonado
  (mindinho fecha primeiro), curvatura nas juntas 1–2, junta 3 só sob
  tensão; simetria/espaçamento uniforme lê artificial.
  https://blog.animschool.edu/2025/05/09/hand-posing-basics/
  https://blog.animschool.edu/2025/06/13/posing-hands-for-animation-2/
- Controles de pose de mão separam curl (fecha/abre plano), spread
  (fan abre/junta) e thumb tuck — três eixos independentes.
  https://docs.blazeanimation.com/autopose/fingers/

Aplicação v5: polo próprio do lado alto (plano do cotovelo L separado do
R), twist de pronação no antebraço compensado no punho, fan pequeno com
dedos agrupados, curl escalonado moderado, alvo de palma medido
(distância/normal), sem copiar parâmetros de outra personagem/pose.
