# ROSE 1.3.5.2 · Adaptive Physical & Cloth Refinement

Branch `rose/adaptive-physical-cloth-refinement-1.3.5.2`. Base `6cad99403ea010c144c78a20a0d3ba2a3907d4b3`. O teste físico da 1.3.5.1.5 no Galaxy S25 reportou roupa atravessando o corpo durante o arraste e pés suspensos após a soltura. [Checkpoint da baseline](https://github.com/greenspyder/Blender/blob/6cad99403ea010c144c78a20a0d3ba2a3907d4b3/CHECKPOINT.md)

## Acomodação da perna após soltar

A memória horizontal da baseline gravava a cadeia inteira quando qualquer parte do corpo estava apoiada. Uma perna sustentada no ar pela pega podia permanecer sustentada pela referência depois de soltar. Agora cada perna tem uma memória provisória própria. A confirmação exige baixa velocidade e apoio distal, ou abertura perto da altura da referência atual com o corpo apoiado. Diante de elevação, a memória verifica apoio distal e o esforço de joelho. Apoio insuficiente persistente reduz gradualmente a influência da captura. O Active Body continua fornecendo forças e torques pelo alvo corrente, com gravidade e limites articulares do rig. As poses personalizadas continuam guiadas pela Dynamic Pose Reference.

Em um segundo ensaio, só voltar à altura de referência deixava a Rosé de costas com o pé no ar, pois essa referência já ficava acima do piso. Na perna deliberadamente elevada pelo jogador, o Active Body reduz temporariamente a autoridade apenas daquela cadeia, com sua rampa normal de ganho. A gravidade acomoda o membro e a memória recaptura a configuração quando o contato distal está estável. Ao fim da janela de acomodação, a cadeia retoma a autoridade prevista pela postura atual.

O teste de toque emulado elevou a perna nas posturas de costas e de bruços. A candidata terminou com folga de até 4,1 mm entre colisor do pé e piso nas quatro combinações. O maior passo do pé foi 12,8 mm por tick. A abertura lateral intencional foi preservada nos quatro cenários do ensaio existente, e passou a sonda de contato da pele e dos volumes.

## Contato e arraste do vestuário

O alvo do dedo já era limitado pelo raio da câmera, mas a passagem para peça solta recolocava um deslocamento calculado em relação à posição do toque inicial. O controlador agora passa o alvo no mundo para a pega baricêntrica do XPBD e respeita a normal do piso e a espessura do material. A transferência continua usando a superfície apresentada e a velocidade da peça vestida.

Cada iteração do XPBD ainda distribui a correção local pelos pesos da superfície. Agora os vetores de contato com a pele também produzem uma pequena translação comum do reticulado. Direções opostas se cancelam. O limite por iteração usa o mesmo comprimento relativo ao reticulado que a correção localizada. A translação conserva a forma já resolvida. A ordem de acabamento de costura e projeção no piso e a quantidade de iterações foram conservadas.

Passaram os ensaios direcionados de pele, integridade e 20 restaurações por perfil. A contagem combinada acima de 5 mm caiu de 440 para 336 na Rosé e de 386 para 332 na BUBUROSTO. Os picos ainda subiram na queda da Rosé e no arraste rápido da calça da BUBUROSTO. A matriz pareada registra frequência, profundidade e desempenho por cenário.

### Alternativas testadas

- Varredura contínua após a última redistribuição reduziu interseções, mas o alongamento P99 excedeu 2× em vários cenários. Manteve-se a varredura em espaço relativo na primeira iteração.
- Reduzir apenas a velocidade da pega aumentou o pico de penetração em parte dos casos. Aumentar a frequência de reajuste das cápsulas de 18 para 30 ou 60 Hz teve resultados mistos. A etapa mantém o relógio existente, sem aumentar substeps ou a densidade da malha.
- A solução usa aproximações elípticas por região, ajustadas por amostras da superfície skinned. Picos residuais pedem cobertura geométrica melhor ou uma prova de contato local baseada na malha apresentada, avaliada com o mesmo ensaio antes de ampliar o contato para o corpo inteiro.

## Contratos para continuidade

| Módulo | Responsabilidade |
|---|---|
| `rig/active/active_body.gd` e `segment.gd` | Contactos físicos e limites dos segmentos. O Active Body aplica forças e torques e publica o esqueleto apresentado. |
| `gameplay/gameplay.gd`, Action Composer e Dynamic Pose Reference | Selecionam e compõem a referência postural. A memória regional ajusta apenas a referência automática após o compositor. A pose personalizada segue a intenção selecionada. |
| `rig/active/postural_memory.gd` | Confirma ou reduz o peso de uma referência de perna por lado. Usa altura em relação à intenção atual, contato, velocidade e esforço. Os ângulos passam pelos limites de captura e aplicação. |
| `cloth/body_envelope.gd` | Usa a pele apresentada para atualizar os volumes têxteis. Mantém transform atual e histórico para a varredura relativa. Os volumes rígidos do corpo são ajustados na inicialização. |
| `cloth/controller.gd`, `worn_layer.gd` e `loose_garment.gd` | Mantêm estados vestido, solto e restaurado. A mesma pega do usuário acompanha a transição. Apenas a peça desprendida é retirada da simulação vestida. |
| `cloth/xpbd.gd` | Integra partículas, massa por área, arestas, volumes, costuras e contatos. Resolve tecido vestido e solto sem escrever nos ossos. |

Para estender, mantenha entrada e perfil independentes do personagem. Exercite `unsupported_leg_release_test`, `horizontal_leg_release_test`, `full_body_contact_test`, `cloth_skin_sweep_test`, `loose_integrity_test` e `wardrobe_recovery_touch_test`. O perfil `mobile_physics_profile.gd` usa toque emulado e mede tempo de CPU do host. FPS e coerência percebida no S25 exigem validação física.

## Comparação no Godot 4.7.2

A comparação executou a 1.3.5.1.5 e o código `e675d86c0e78b64c9999e247b45fa8256d5cfd38` no mesmo runner Linux. Os gestos foram emulados pela entrada de tela da cena principal. [Execução e dados brutos](https://github.com/greenspyder/Blender/actions/runs/46720790802)

A folga mede a distância assinada do colisor do pé ao piso, 3,5 s após soltar. Valor negativo indica penetração. O maior passo mede o deslocamento do pé entre ticks de física durante a acomodação.

| Personagem | Postura | Folga final, mm | Maior passo, mm |
|---|---|---:|---:|
| Rosé | De costas | 480,14 → -1,67 | 6,44 → 11,11 |
| Rosé | De bruços | 422,37 → 0,85 | 6,32 → 12,72 |
| BUBUROSTO | De costas | 364,53 → -1,80 | 7,93 → 12,00 |
| BUBUROSTO | De bruços | 405,88 → 4,04 | 5,75 → 11,91 |

No tecido, frequência é a contagem de amostras acima de 5 mm sobre a superfície skinned. A coluna de entradas conta transições de amostras previamente fora da pele. O alongamento é o pior P99 da razão entre o comprimento da aresta desenhada e o seu comprimento inicial.

| Personagem | Gesto | Amostras acima de 5 mm | Quadros acima de 5 mm | Entradas | Pico, mm | Alongamento P99 |
|---|---|---:|---:|---:|---:|---:|
| Rosé | lento | 104 → 97 / 11820 | 5 → 3 / 30 | 43 → 38 | 104,35 → 95,69 | 1,12 → 1,12 |
| Rosé | rápido | 175 → 142 / 35296 | 32 → 32 / 32 | 21 → 18 | 36,30 → 33,36 | 1,15 → 1,15 |
| Rosé | queda | 161 → 97 / 12608 | 6 → 4 / 32 | 100 → 42 | 93,62 → 98,69 | 1,19 → 1,13 |
| BUBUROSTO | lento | 186 → 166 / 3751 | 31 → 31 / 31 | 25 → 14 | 22,47 → 22,21 | 1,18 → 1,17 |
| BUBUROSTO | rápido | 116 → 89 / 4000 | 17 → 9 / 32 | 19 → 10 | 46,04 → 51,61 | 1,28 → 1,27 |
| BUBUROSTO | queda | 84 → 77 / 3872 | 16 → 18 / 32 | 29 → 30 | 41,63 → 30,80 | 1,14 → 1,14 |

Os números de tempo são em ms, medidos em 720 amostras por perfil com seis gestos e restaurações. O passo máximo da partícula está em mm. Os valores abrangem trabalho do host Linux e a atualização da física com toque emulado.

| Personagem | Tick médio | Tick P95 | Tick P99 | Tecido P95 | Contato P95 | Desprendimento máximo | Maior passo da partícula, mm |
|---|---:|---:|---:|---:|---:|---:|---:|
| Rosé | 11,55 → 11,38 | 21,42 → 21,52 | 22,43 → 22,28 | 20,41 → 20,53 | 11,56 → 11,60 | 43,51 → 46,87 | 95,96 → 115,41 |
| BUBUROSTO | 14,93 → 13,62 | 39,53 → 36,73 | 42,12 → 39,79 | 37,66 → 35,02 | 27,34 → 24,94 | 43,10 → 42,41 | 84,22 → 87,81 |

## Entrega e limitações

- **Automatizada em Linux.** 65/65 execuções e 162/162 verificações de scripts. Inclui sessão prolongada, contato com piso e plataforma, toque emulado, retenção da abertura e restauração do catálogo. [Relatórios](https://github.com/greenspyder/Blender/actions/runs/46720790802/artifacts/15527114682)
- **Visual em Linux.** Capturas reais da cena principal durante o arraste e antes/depois de soltar a perna. [Pés na 1.3.5.1.5](https://github.com/greenspyder/Blender/actions/runs/46722491528/artifacts/15529290306) · [Pés na 1.3.5.2](https://github.com/greenspyder/Blender/actions/runs/46722491528/artifacts/15528465144) · [Vestuário na 1.3.5.1.5](https://github.com/greenspyder/Blender/actions/runs/46720790802/artifacts/15527541205) · [Vestuário na 1.3.5.2](https://github.com/greenspyder/Blender/actions/runs/46720790802/artifacts/15527470743)
- **Pacote.** O ZIP de `e675d86c0e78b64c9999e247b45fa8256d5cfd38` tem 223 arquivos e 40.455.640 bytes. Conferi CRC, bytes e importação em um projeto extraído do zero. A cena principal abriu nos dois perfis. O `project.godot` fica na raiz. Para reproduzir, execute `python3 DynamicInteraction/package_integration.py --refinement --ref e675d86c0e78b64c9999e247b45fa8256d5cfd38`.
- **Android físico.** A revisão 1.3.5.1.5 recebeu teste físico em um Galaxy S25. A validação desta edição fica com Lucas.

O pico de tecido aumentou na queda da Rosé (93,62 → 98,69 mm) e no arraste rápido da BUBUROSTO (46,04 → 51,61 mm). A BUBUROSTO registrou mais quadros com interseção na queda, com pico menor. O maior passo de uma partícula aumentou nos dois perfis. O P95 físico da BUBUROSTO no runner Linux foi 36,73 ms. A coerência visual e a percepção de resposta no S25 permanecem critérios de aprovação.

SHA-256 do ZIP

`f1f4f27a329b883108fc8edb57a7e0ef8a2b9d5cc32b79b297fd0c08a781e0a0`

## Retomada da validação de vestuário

As evidências acima pertencem à primeira candidata da 1.3.5.2. A memória postural, a regressão de contato corporal e as capturas dos pés já foram verificadas. A candidata têxtil permanece aberta porque houve dois picos maiores e o maior deslocamento das partículas aumentou. O pacote com o SHA-256 acima é o da candidata anterior.

O perfil de continuidade localizou o maior deslocamento da Rosé na blusa em contato com o tronco e o da BUBUROSTO na calça em contato próximo do piso. A troca isolada do histórico temporal dos proxies, a projeção do dedo pela malha apresentada e um limite cumulativo para a translação comum reproduziram os picos com variação pequena. Subtrair toda a translação comum da velocidade reduziu parte da resposta, mas aumentou a frequência de interseções. A etapa seguinte restringe a propagação do movimento e mede novamente os mesmos gestos.


### Continuidade da peça solta

A integração agora limita quanto o reticulado todo pode avançar em um tick, antes de reconstruir as velocidades, a partir da escala espacial da peça. Se um ponto excede esse curso, todos os pontos avançam pela mesma fração do deslocamento. Isso preserva uma trajetória contínua e evita cortar apenas a partícula mais rápida ou esconder a correção no desenho.

Ensaios locais de cena principal passaram nos dois perfis. O maior passo caiu para 92,60 mm na Rosé e 71,26 mm na BUBUROSTO, abaixo de 95,96 mm e 84,22 mm da 1.3.5.1.5. As contagens acima de 5 mm foram 340/440 (candidata/base) na Rosé e 314/386 na BUBUROSTO. Passaram também a integridade das peças e 20 restaurações de catálogo por perfil. A solução com subpassos sob carga aumentou o passo máximo e o custo em parte dos ensaios e foi descartada.

Pendente na revisão publicada: executar a suíte final do código e capturar a cena com o novo tratamento. Os picos transitórios de profundidade continuam documentados abaixo da prioridade de continuidade e frequência. Comparar o novo pacote e registrar a revisão validada depois do CI.
