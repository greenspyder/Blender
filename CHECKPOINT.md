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

## Estado da entrega

Próxima verificação é a suíte integral seguida da comparação pareada e das capturas reais. Gerar um único ZIP desta versão a partir do commit validado e registrar seu SHA-256.
