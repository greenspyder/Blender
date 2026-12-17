# Blow loop sobre c86f4e13 — franja nivelada, anel fechado, tronco reto

Base: `c86f4e13`, refs `blow_novas/d9988248` e `5edcd3fc`.
Folha: `~/workspace/scratch/blow-loop8-c86f4e13-2026-12-17/folha_ref_antes_depois.jpg`
(ref topo-esquerda; antes/depois mesma fase/camera).

## Diagnostico
- Franja: perfil da borda medido no GLB centro 1,727 e +-0,04 m em
  1,691 (pontas) — arco com pontas = zigue-zague/entalhe lidos.
- Anel: arco superior fino e cor de pele sumia contra o rosto; so o
  arco inferior branco lia, nao anel fechado da ref.
- Tronco diagonal no retrato: torcao TORSO_YAW 0,14/vertebra +
  ORG-spine.003 0,34 inclinava ombros/peitos.

## Variantes renderizadas no Godot real e lidas inteiras
- A (ficou) nivelar franja no GLB (script nivelar_franja.py, alvo
  1,698, 2504 verts): borda reta baixa, pontas somem.
- B mechas laterais sem colapso (limiar 0,045->0,068): massa preta
  embaixo a direita, entalhe igual — rejeitada/revertida.
- C descer lateral da franja p/ fechar entalhe: quase igual e
  silhueta do topo pior — rejeitada, GLB restaurado p/ A.
- D (ficou) anel: tubo superior 0,078->0,105, cor superior menos
  pele (0,38->0,12), fator vertical 0,84->0,93 na funda: anel
  fechado em elipse na rasa, arco superior legivel na funda.
- E tronco yaw 0,05/ORG 0,22: tronco reto mas massa dele atras do
  pescoco — rejeitada.
- F (ficou) tronco yaw 0,09/ORG 0,28: ombros/peitos mais retos no
  retrato, paisagem sem regressao.

## Medidas
Funda 126,0 mm, lateral 0,0; rasa 67,4 mm, lateral 0,2; dobra 6.
Testes PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
teste_controles_02, male_body_toggle, v4_contact_limit;
0 SCRIPT ERROR nos renders e testes.

## Residual honesto
Entalhe de pele a direita da franja ainda existe (menor); massa
marrom do interior da boca no centro do anel na funda; perna dele
domina a esquerda na paisagem. Sem prova no S25; 0.1 aberto.
