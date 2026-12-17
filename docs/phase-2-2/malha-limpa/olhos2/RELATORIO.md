# Olhos rodada 2 (Lucas: olho ainda nao muito bom, 2026-12-17)

Base `4a99986b` (rebase sobre `04b8f04b` parede). Ref blow_novas
d9988248: fenda semicerrada, iris mal aparece, sobrancelha fina
inclinada, franja reta baixa.

## Variantes renderizadas/lidas (Godot real, zoom rosto)
- A palpebra 0,85/-0,35: dobra rosa, iris meia cupula. Rejeitada.
- B palpebra 0,60/-0,22 + escala osso olho 0,72: escala sem efeito
  visivel (removida), palpebra ficou.
- C GLB iris/esclera x0,68/y0,52 + cilios arco: iris menor mas
  palida (esclera lavando), cilios altos. Parcial.
- D ancora cilios sinal errado (subiu p/ sobrancelha). Rejeitada.
- E GLB x0,85/y0,58 + ancora corrigida: cilios no olho, iris lavada.
- F E + esclera/glare alpha 0 so blow_grossa: iris menor escura sob
  cilios, leitura de fenda. Ficou.
- G borda franja nivelada GLB: dentes. Rejeitada/restaurada.
- H sobrancelha malha afundada + arco desenhado: triangulo fica
  (nao e a sobrancelha), arco fino ficou.
- I sobrancelha repesada p/ DEF-spine.006: triangulo fica (mecha/
  malha, teto local). Final = F+H+I.
- Sonda sem hair_front_004: triangulo fica sem franja.

## Aplicado
GLB: iris/esclera x0,85/y0,58, cilios malha y0,75, sobrancelha em
linha repesada p/ cabeca. Pose: palpebra 0,45->0,60/-0,15->-0,22.
Palco: cilios desenhados arco mais curvo/grosso ancorado no olho,
linha rosa inferior fora, arco sobrancelha fino visivel, esclera/
glare alpha 0 so blow_grossa.

Medidas inalteradas: funda 142,0 mm, rasa 63,3 mm, lateral
0,0/0,2 mm, dobra 6 graus. Testes PASS: blow_grossa_xray
(FAILURES 0), internal_anatomy, male_body_toggle,
pose_registry_contract. Sem Venice/Kimi/GLM. Sem prova S25; 0.1 aberto.

Residual: triangulo preto sobre a sobrancelha e franja capacete/
serrilhada continuam (malha/mecha, teto local); rosto bonito
completo segue papel do Kimi quando Lucas mandar. Renders em
~/workspace/scratch/olhos2-2026-12-17/ (base, candA-I, folha).
