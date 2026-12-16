# Erecao por atrito + lubrificacao — porte ao palco

Data: 2026-12-16. Pedido Lucas: peca dura igual em blow (la lia
murcha); mecanismo em que fica duro com o atrito e a lubrificacao.
Sem diminuir o tamanho normal duro (teto = autorado da pose).

## Modelo (`ui/menu_v2/erection_model.gd`)
Porte das equacoes simuladas em scratch
(erecao-atrito-2026-12-16/modelo_erecao_atrito.py): estado
hardness h e lubrificacao L; estimulo mu(L)*pressao*|v_axial|*
fracao_contato, mu seco 0,45 -> lubrificado 0,12, velocidade
sustentavel 0,45+0,55*L (seco agarra/trava; lubrificado desliza
rapido e fundo, trabalho de atrito/s sobe). Geometria relativa
ao autorado: comprimento x lerp(0,72,1,ease(h)), diametro
x lerp(0,78,1,ease(h)), dobra autorada -> rigida 4deg por ease(h).
h0: blow 0,55 (murcho), ride 0,90, amazon 0,88, ass 0,88,
titjob 0,80, boner 0,15 gradual, cum 0,97 segurado (climax).

## Fiacao (`pose_stage.gd`)
- Velocidade axial do ciclo da pose (freq/v_pico do modelo) com
  portao pelo contato real medido (profundidade/lateral do canal
  ou garganta, aperto medio); titjob: seios+maos, bombeamento
  dela 2,4 Hz como proxy declarado, aperto do jogador sobe a
  pressao. A profundidade medida e quase estatica no palco, por
  isso a velocidade nao vem da derivada dela.
- Escala DEF-Bone = base autorada x track da fase x
  (diametro, comprimento, diametro). Track segue alcance/
  engajamento; erecao e rigidez sobre ele. Boner: curva de
  crescimento do root ja e o visual; estado acompanha sem dobrar.
- Ponta dinamica no canal: murcho alcanca menos fundo; duro a
  glande volta ao alvo autorado (blow 55 mm na garganta).
- Lubrificacao entra em friccao/satisfacao (internal_anatomy).
- Status mostra rigidez %; `erection_state()` p/ sonda/teste.

## Medido (Godot real, base bff73f8)
- Teste novo `tests/erection_model_test.gd` PASS: curvas blow
  t95=3,1 s, ride 1,4 s, amazon 1,8 s, titjob 4,7 s, boner
  h(20s)=0,56, repouso 30 s h=0,41; palco blow h 0,55->0,99 em
  6 s, escala Y da haste 0,961->1,090 (autorado), glande 55 mm;
  ride h_min 0,91 no ciclo (nao murcha).
- Regressao: internal_anatomy_test PASS, teste_controles_02
  0 falhas. 0 SCRIPT ERROR nos renders.
- Folha raio-X/perfil antes/depois (ref V16/V17/V18 em cima):
  scratch erecao-integracao-2026-12-16/folha_erecao_atrito.jpg,
  lida: blow antes curta/dobrada fora da garganta magenta,
  depois longa dentro dela; ride/amazon ja duras, mudanca
  pequena; titjob peca ciano legivel no perfil.

## Limites
- Tubo do canal projeta curto/descolado em perfil nas poses
  flexionadas (defeito conhecido da pose do tubo, nao da erecao);
  masculino cobre parte do perfil ride/amazon.
- Elevacao (queda da haste) nao e girada no root p/ nao quebrar
  o aim peca x canal; murcho le por comprimento/diametro/dobra.
- Sem prova no S25; 0.1 segue aberto p/ julgamento do Lucas.
