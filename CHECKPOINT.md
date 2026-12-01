# ROSE 1.3.5.1.5 · Physical Contact & Cloth Architecture

Branch `rose/physical-contact-cloth-architecture-1.3.5.1.5`. Baseline `a5a01916ae1b2480273da51a00a07bfa86ee513c`. [Checkpoint da 1.3.5.1.4](https://github.com/greenspyder/Blender/blob/a5a01916ae1b2480273da51a00a07bfa86ee513c/CHECKPOINT.md).

## Estado recuperado

O HEAD recuperado foi `5df14d36d1b9f2e784508b196417323ddda9a191`, oito commits à frente da baseline. A árvore remota continha o ajuste de volumes rígidos à pele para os dois perfis, a amostragem separada da malha e dos colisores contra piso/plataforma, a retenção de postura regional após apoios intermitentes, a retirada isolada dos nós da peça desprendida e o cache das massas de contato e costura do XPBD. Os candidatos experimentais de contato no torso estão no histórico da branch. Os rigid bodies e a autoridade motora do Active Body continuam sendo a base da implementação.

O [ensaio de integração](https://github.com/greenspyder/Blender/actions/runs/46652142587) registrou 161/161 scripts e 58/64 execuções de regressão. O perfil pareado e a importação do ZIP candidato passaram. As [capturas do Godot](https://github.com/greenspyder/Blender/actions/runs/46652142978) e o [perfil de alocações](https://github.com/greenspyder/Blender/actions/runs/46652142592) também passaram nesse SHA.

## Apoio sentado e memória recuperados

A borda dianteira do assento apoiava os volumes mais largos das coxas da Rosé antes que a pelve chegasse ao topo. O assento físico e a malha visual usam a mesma dimensão revisada, proporcional à perna. A referência sentada verifica a cobertura do colisor da pelve na largura e profundidade do assento. O Active Body continua aplicando as forças, e a memória usa o contato físico.

Godot 4.7.2 no Linux aprovou `adaptive_action_test`, `adaptive_pose_control_test`, `gameplay_test`, `physics_postural_integration_test`, `horizontal_leg_release_test` e `full_body_contact_test`. O ensaio de flexão sentado da Rosé passou de 0 para 360 ticks de apoio físico da pelve no assento. Também passaram a sequência ajoelhada–de costas–de bruços nos dois perfis e a retenção da abertura da perna depois de soltar.

## Continuação

1. Corrigir as duas falhas têxteis restantes. A calça solta da BUBUROSTO excedeu o alongamento máximo da malha (1,804× para um limite de 1,5×). A diferença de caimento entre os materiais leve e rígido ficou em 0,189 mm para um mínimo de 0,200 mm.
2. Comparar colisão da roupa com a pele, geometria e perfil com a 1.3.5.1.4. Nos ensaios já feitos, a Rosé melhorou a frequência de interseção no arraste lento e na queda, com picos residuais maiores nesses cenários. A BUBUROSTO melhorou a profundidade no arraste rápido.
3. Consolidar regressões automatizadas, capturas do Godot, comparação pareada e ZIP íntegro com SHA-256. Validar a extração e a inicialização dos dois perfis. A validação no Samsung Galaxy S25 fica com Lucas.
