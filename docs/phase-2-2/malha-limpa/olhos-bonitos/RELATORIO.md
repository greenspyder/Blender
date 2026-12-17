# Olhos mais bonitos aqui primeiro (2026-12-17, antes GLM/Kimi)

Base `fb250e82`. Ref `blow_novas` d9988248: olho fenda semicerrada,
cilios escuros, iris mal aparece. Jogo: esclera triangular palida
enorme + iris oval baixa.

## Variantes renderizadas/lidas (Godot real, zoom rosto)
- B cobertura tom de pele + fresta de iris: patch eliptico visivel,
  ancora alta. Rejeitada.
- C palpebra -0,55 rad: abre mais, esclera branca maior. Rejeitada
  (sinal errado).
- D palpebra +0,35/-0,15: triangulo some, iris redonda castanha com
  linha de cilios. Ficou.
- E +0,45 + cilios 5,8 mm caindo nas pontas + sobrancelha desenhada
  fora (duplicava a da malha). Final.

## Aplicado
`hibana_blow_grossa.gd`: lid top -0,22 -> +0,45 rad, bot +0,10 ->
-0,15 (sinal que fecha de verdade). `pose_stage_core.gd`: arco de
cilios mais grosso/escuro com pontas caidas, sobrancelha desenhada
desligada.

Medidas inalteradas: funda 142,0 mm, rasa 63,3 mm, lateral
0,0/0,2 mm, dobra 6 graus. Testes PASS: blow_grossa_xray
(FAILURES 0), internal_anatomy, male_body_toggle,
pose_registry_contract.

Residual: sobrancelha triangular da malha (hair.sam.007, mesma
superficie da franja) e iris ainda grande vs ref; rosto bonito
completo segue papel do Kimi/GLM. Renders em
~/workspace/scratch/olhos-2026-12-17/ (base/, candB-E, folha).
