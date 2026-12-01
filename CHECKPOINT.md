# ROSE 1.3.5.1.5 · Physical Contact & Cloth Architecture

Branch `rose/physical-contact-cloth-architecture-1.3.5.1.5`. Baseline `a5a01916ae1b2480273da51a00a07bfa86ee513c`. [Checkpoint da 1.3.5.1.4](https://github.com/greenspyder/Blender/blob/a5a01916ae1b2480273da51a00a07bfa86ee513c/CHECKPOINT.md).

## Estado recuperado

O HEAD recuperado foi `5df14d36d1b9f2e784508b196417323ddda9a191`, oito commits à frente da baseline. A árvore remota continha o ajuste de volumes rígidos à pele para os dois perfis, a amostragem separada da malha e dos colisores contra piso/plataforma, a retenção de postura regional após apoios intermitentes, a retirada isolada dos nós da peça desprendida e o cache das massas de contato e costura do XPBD. Os candidatos experimentais de contato no torso estão no histórico da branch. Os rigid bodies e a autoridade motora do Active Body continuam sendo a base da implementação.

O [ensaio de integração](https://github.com/greenspyder/Blender/actions/runs/46652142587) registrou 161/161 scripts e 58/64 execuções de regressão. O perfil pareado e a importação do ZIP candidato passaram. As [capturas do Godot](https://github.com/greenspyder/Blender/actions/runs/46652142978) e o [perfil de alocações](https://github.com/greenspyder/Blender/actions/runs/46652142592) também passaram nesse SHA.

## Apoio sentado e memória recuperados

A borda dianteira do assento apoiava os volumes mais largos das coxas da Rosé antes que a pelve chegasse ao topo. O assento físico e a malha visual usam a mesma dimensão revisada, proporcional à perna. A referência sentada verifica a cobertura do colisor da pelve na largura e profundidade do assento. O Active Body continua aplicando as forças, e a memória usa o contato físico.

Godot 4.7.2 no Linux aprovou `adaptive_action_test`, `adaptive_pose_control_test`, `gameplay_test`, `physics_postural_integration_test`, `horizontal_leg_release_test` e `full_body_contact_test`. O ensaio de flexão sentado da Rosé passou de 0 para 360 ticks de apoio físico da pelve no assento. Também passaram a sequência ajoelhada–de costas–de bruços nos dois perfis e a retenção da abertura da perna depois de soltar.

## Integridade do vestuário no piso

A projeção final identifica a maior penetração na malha visível usando os pesos baricêntricos já armazenados. Distribui uma parte do deslocamento pelo reticulado antes da projeção local dos pontos que ainda tocam o piso. A peça usa o mesmo XPBD, as mesmas partículas e as mesmas costuras. O ajuste vestido parte da mola de autoria, sensível à densidade do material ativo, preservando o comportamento de referência no material Natural.

Passaram `loose_integrity_test` e `cloth_skin_sweep_test` nos dois perfis e `wardrobe_integration_test`. Na calça da BUBUROSTO, o alongamento máximo final passou de 1,804× para 1,326×, o P99 ficou em 1,111× e o tecido manteve 4 mm de distância mínima do piso. A diferença de caimento medido entre os materiais Leve e Rígido passou de 0,189 mm para 0,269 mm. O catálogo restaurou 20/20 peças por perfil nos gestos emulados.

## Transições no chão

A [regressão da revisão anterior](https://github.com/greenspyder/Blender/actions/runs/46697432852) aprovou 63/64 execuções. A BUBUROSTO ainda podia travar na transição para de bruços quando já vinha da sequência ajoelhada e de costas. A orientação intermediária mudava o extremo do colisor após o primeiro ajuste ao piso. O compositor agora recalcula a altura de apoio depois da interpolação das posturas deitadas, antes do Active Body aplicar as forças. A segunda correção só eleva o necessário, aproveitando a folga já prevista na primeira passagem.

A sequência original passou em Linux na revisão corrigida. Também foram executadas variações de fase inicial, o teste de retenção regional da perna e o ensaio separado da pele e dos volumes no piso. As próximas capturas usam uma grade visual de 25 cm no piso da cena e ocultam o acessório que bloqueava parte do enquadramento. Essa apresentação só é ativada no script de captura.

## Continuação

Consolidar a regressão, as capturas em Godot, o perfil pareado contra a 1.3.5.1.4 e a validação do ZIP final. Conferir a frequência e os picos de penetração residual por cenário, o custo físico, as alocações e a integridade do pacote extraído nos dois perfis. A validação no Samsung Galaxy S25 fica com Lucas.
