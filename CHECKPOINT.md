# ROSE 1.3.5.1.5 · Physical Contact & Cloth Architecture

Branch `rose/physical-contact-cloth-architecture-1.3.5.1.5`. Baseline `a5a01916ae1b2480273da51a00a07bfa86ee513c`. [Checkpoint da 1.3.5.1.4](https://github.com/greenspyder/Blender/blob/a5a01916ae1b2480273da51a00a07bfa86ee513c/CHECKPOINT.md).

## Estado recuperado

O HEAD recuperado foi `5df14d36d1b9f2e784508b196417323ddda9a191`, oito commits à frente da baseline. A cópia local da sessão anterior conservava o mesmo HEAD com exclusões em massa no índice. A retomada usou a árvore íntegra do HEAD remoto. A árvore remota continha o ajuste de volumes rígidos à pele para os dois perfis, a amostragem separada da malha e dos colisores contra piso/plataforma, a retenção de postura regional após apoios intermitentes, a retirada isolada dos nós da peça desprendida e o cache das massas de contato e costura do XPBD. Os candidatos experimentais de contato no torso estão no histórico da branch. Os rigid bodies e a autoridade motora do Active Body continuam sendo a base da implementação.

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

## Comparação pareada com a 1.3.5.1.4

Os ensaios usaram a baseline indicada e a revisão de código `12c85cac9065d6ba1021ebc12ee4b8291c8ac7a2`, com o mesmo executor Linux e Godot 4.7.2. O ensaio corporal mede o P95 por janela da maior profundidade de cada amostra em relação ao plano de apoio. A sonda da malha skinned e a sonda dos volumes físicos são independentes. [Perfil pareado e regressão](https://github.com/greenspyder/Blender/actions/runs/46700576808)

| Personagem | Cenário | Pele P95, mm | Volume físico P95, mm |
|---|---|---:|---:|
| Rosé | Em pé | 0,00 → 0,00 | 1,72 → 1,73 |
| Rosé | Transição para de costas | 106,34 → 24,91 | 2,23 → 9,31 |
| Rosé | Repouso de costas | 107,66 → 3,95 | 1,67 → 1,65 |
| Rosé | Transição para de bruços | 124,77 → 20,22 | 2,29 → 2,60 |
| Rosé | Repouso de bruços | 124,17 → 11,53 | 3,56 → 1,93 |
| Rosé | Arraste perto do chão | 119,54 → 11,84 | 1,73 → 2,01 |
| Rosé | Queda e recuperação | 0,00 → 0,00 | 1,72 → 1,74 |
| Rosé | Plataforma elevada | 169,02 → 6,77 | 1,68 → 1,87 |
| BUBUROSTO | Em pé | 6,76 → 7,46 | 1,72 → 2,37 |
| BUBUROSTO | Transição para de costas | 73,46 → 13,66 | 4,02 → 7,02 |
| BUBUROSTO | Repouso de costas | 68,29 → 14,73 | 1,70 → 1,49 |
| BUBUROSTO | Transição para de bruços | 93,25 → 14,33 | 14,28 → 2,51 |
| BUBUROSTO | Repouso de bruços | 21,02 → 8,64 | 16,42 → 3,60 |
| BUBUROSTO | Arraste perto do chão | 65,31 → 10,32 | 19,57 → 6,45 |
| BUBUROSTO | Queda e recuperação | 5,98 → 2,75 | 1,86 → 2,96 |
| BUBUROSTO | Plataforma elevada | 96,32 → 13,12 | 2,60 → 3,59 |

O ensaio do tecido solto mede a superfície desenhada contra os triângulos da pele. As contagens mostram amostras com profundidade acima de 5 mm e quadros com ao menos uma dessas amostras. O alongamento é o pior P99 de razão entre a aresta desenhada e sua medida inicial.

| Personagem | Gesto | Amostras acima de 5 mm / total | Quadros com interseção / total | Pico, mm | Alongamento P99 |
|---|---|---:|---:|---:|---:|
| Rosé | lento | 385 → 104 / 11.820 | 26 → 5 / 30 | 91,28 → 104,35 | 1,16 → 1,12 |
| Rosé | rápido | 172 → 175 / 35.296 | 32 → 32 / 32 | 35,62 → 36,30 | 1,15 → 1,15 |
| Rosé | queda | 392 → 161 / 12.608 | 18 → 6 / 32 | 87,94 → 93,62 | 1,64 → 1,19 |
| BUBUROSTO | lento | 119 → 186 / 3.751 | 31 → 31 / 31 | 27,62 → 22,47 | 1,21 → 1,18 |
| BUBUROSTO | rápido | 128 → 116 / 4.000 | 17 → 17 / 32 | 63,87 → 46,04 | 1,25 → 1,28 |
| BUBUROSTO | queda | 77 → 84 / 3.872 | 15 → 16 / 32 | 45,35 → 41,63 | 1,29 → 1,14 |

A comparação anterior ensaiou o mesmo XPBD com cápsulas e com planos adicionais para o torso. Os planos melhoraram alguns contatos, elevaram o custo em vários cenários e mantiveram a falha de alongamento da calça. A versão publicada mantém as cápsulas elípticas e o encaixe rígido separado. O experimento está disponível para reprodução. [Comparação de cápsulas e planos do torso](https://github.com/greenspyder/Blender/actions/runs/46651010985)

## Desempenho

Seis gestos com restauração por perfil e 720 ticks amostrados por edição. Os tempos são em ms e o deslocamento abrupto é o maior passo de uma partícula entre amostras, em mm.

| Personagem | Tick médio | Tick P95 | Tick P99 | Tecido P95 | Contato P95 | Desprendimento máximo | Preparação P95 | Passo máximo, mm |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Rosé | 14,23 → 11,57 | 23,52 → 21,40 | 25,18 → 22,12 | 22,21 → 20,33 | 13,53 → 11,78 | 102,90 → 44,31 | 43,68 → 42,60 | 59,71 → 95,96 |
| BUBUROSTO | 14,68 → 14,51 | 36,07 → 36,87 | 39,23 → 40,03 | 35,02 → 35,00 | 24,54 → 25,17 | 99,76 → 43,16 | 41,98 → 42,56 | 96,40 → 84,22 |

O custo P95 de atualização dos volumes foi 1,58 → 1,57 ms na Rosé e 2,47 → 2,56 ms na BUBUROSTO. O ragdoll ficou em 0,76 → 0,62 ms e 0,79 → 0,81 ms. A coluna de memória mostra amostras da memória estática do processo Godot, em MB.

| Personagem | Partículas soltas | Restrições de distância | Tetraedros | Partículas e restrições vestidas | Memória inicial | Memória final |
|---|---:|---:|---:|---:|---:|---:|
| Rosé | 114 → 107 | 504 → 471 | 238 → 196 | 88 / 345 | 72,19 → 72,40 | 73,52 → 73,73 |
| BUBUROSTO | 196 → 203 | 804 → 847 | 379 → 414 | 60 / 252 | 86,26 → 86,48 | 87,67 → 87,90 |

Em seis segundos com renderização por software no Linux, na revisão de vestuário `51a57f1`, foram medidas 14.141 → 9.926 chamadas de alocação por quadro na Rosé e 8.711 → 10.949 na BUBUROSTO. O contador inclui renderização e física. O FPS observado nesse executor foi 3,16 → 3,23 na Rosé e 5,60 → 5,06 na BUBUROSTO. [Perfil gráfico e de alocações](https://github.com/greenspyder/Blender/actions/runs/46697432966)

## Validação e distribuição

- **Automatizada em Linux.** O Godot 4.7.2 aprovou 64/64 execuções de regressão e 161/161 verificações de scripts. A suíte cobre contato em pé, no chão e em plataforma, queda, equilíbrio, memória postural, toque emulado, sessão de 90 s físicos por perfil, 20 recuperações de figurino por perfil, alternância de personagens e reinicialização da cena. [Execução da suíte](https://github.com/greenspyder/Blender/actions/runs/46700576808)
- **Visual em Linux.** Capturas de repouso de costas e de bruços, com a mesma configuração de câmera e a grade de 25 cm na baseline e na candidata. Os vídeos de vestuário têm 232 quadros em 480 × 800 por perfil. [Capturas da Rosé](https://github.com/greenspyder/Blender/actions/runs/46700576273/artifacts/15516566545) · [Capturas da BUBUROSTO](https://github.com/greenspyder/Blender/actions/runs/46700576273/artifacts/15515382368) · [Vídeo da Rosé](https://github.com/greenspyder/Blender/actions/runs/46700576273/artifacts/15515881771) · [Vídeo da BUBUROSTO](https://github.com/greenspyder/Blender/actions/runs/46700576273/artifacts/15515342966)
- **ZIP.** 223 entradas únicas e 40.452.460 bytes. CRC e bytes extraídos conferidos. Uma importação limpa do ZIP iniciou Rosé e BUBUROSTO na cena principal, com o catálogo e a memória postural ativos. Abra o `project.godot` na raiz. [Download do ZIP](https://github.com/greenspyder/Blender/actions/runs/46700576808/artifacts/15516931934)
- **Android físico.** A validação no Samsung Galaxy S25 fica com Lucas.

SHA-256 do ZIP

`13b972e0a831c35d882083cc559ceaa062009289e179dd4bfb3c811bc95c8e49`

## Limitações observadas

A pele ainda apresentou penetração de até 24,91 mm durante a transição de costas da Rosé, com profundidades menores no repouso. O tecido ainda apresentou interseções com a pele. Na blusa da Rosé, os picos no arraste lento e na queda aumentaram, enquanto a frequência caiu. Na BUBUROSTO, houve mais amostras acima de 5 mm no arraste lento e na queda, com picos menores. O P95 de física no Linux permaneceu acima de 16,67 ms nos dois perfis neste ensaio. Na Rosé, o maior passo de partícula aumentou e, na BUBUROSTO, cresceram as alocações por quadro no ensaio gráfico. A aprovação da resposta visual e do desempenho no aparelho segue pendente.
