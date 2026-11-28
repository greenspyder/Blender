# ROSE 1.3.3.2.3 · Auditoria de ações e vestuário

Base reproduzível `cd2a9a3b969197d5d6f2755096e3d3f5ed8b7f6b`. O projeto abre em `gameplay/main.tscn`. A comparação parte da mesma importação do projeto, em Godot 4.7.2, com dados de usuário isolados.

| Sistema | Observação na base | Decisão |
|---|---|---|
| Action Library / Composer | Quatro índices de base vetam Agachar antes de consultar qualquer contato. A troca de base desliga camadas. Os relógios das ações já são independentes. | Manter os relógios e a curva de 2 rad/s. Avaliar a sustentação, a orientação corporal e a margem das pernas durante o gesto. |
| Pose Library / Full Body Pose | A biblioteca guarda ângulos e deslocamento por papel. Na personalização, o jogo apaga a contribuição da pelve. O solver de pernas já aceita alvos de sola. | Aplicar a contribuição sobre uma cópia da referência e resolver o apoio na camada de referência. Preservar a pose salva. |
| Active Ragdoll / Ground Balance | O núcleo conhece contatos físicos, centro de massa, banco e limites musculares. O chão é consultado por pé. O modo livre e o estado passivo cedem o peso ao mundo físico. | Usar essas observações para limitar o movimento. Conservar forças, massas, amortecimento e recuperação. |
| XPBD / Worn Layer | O pano independente tem dois pontos de ancoragem e topologia própria. Na roupa, as peças compartilham células espaciais. Todas as partículas recebem a mesma mola de 450 s⁻² e um curso de 0,028 comprimento de perna. As arestas recalculam o repouso a partir da skin em cada passo. | Separar as ligações por peça, distinguir sustentação e folga local e permitir que parte do comprimento de repouso resista à extensão. |
| Fit Region / Dynamic Surface / Surface Picker | O gesto já entra no XPBD e o envio parcial mantém o ArrayMesh. O desenho descarta a deformação em toda borda aberta, inclusive onde a peça poderia pender. | Conservar os pontos de ajuste, a seleção por superfície e o envio parcial. Distinguir costura compartilhada, área de suporte e borda solta. |
| Character Profile / figurinos | O perfil identifica as malhas e seis zonas de ajuste. O jogo usa uma configuração material comum. | Descrever peças e conjuntos com recursos de dados, validar a compatibilidade antes de trocar e expor o estado para a interface. |

## Validação postural

Os 34 testes originais passaram na base. Na revisão nova, duas expectativas sobre vetos por nome foram atualizadas em `foundation_motion_test.gd` e `gameplay_test.gd`. Os limites de excursão, contato, deriva e separação das juntas continuam exercitados. O ensaio adicional mede a pelve física, confere o retorno à pose personalizada por osso e a recuperação após o estado passivo. [Medições por postura](validation_adaptive/adaptive_action_test.log)

## Resultado corporal

As distâncias abaixo foram medidas na pelve do corpo físico durante um ciclo com **Olhar ao redor** ativo. “Passo” é a maior variação vertical entre dois ticks consecutivos. “Retorno” é a diferença para a altura inicial ao final da janela.

| Base | Excursão vertical | Retorno | Maior passo | Ticks com apoio de pé |
|---|---:|---:|---:|---:|
| Em pé | 23,83 cm para baixo | 1,80 mm | 1,91 mm | 445/445 |
| Sentada | 6,95 cm para cima | 1,66 mm | 1,29 mm | 445/445 |
| Agachada | 8,29 cm para baixo | 0,04 mm | 0,98 mm | 445/445 |
| Personalizada | 23,87 cm para baixo | 0,44 mm | 1,94 mm | 445/445 |

Na base sentada houve contato direto entre pelve e assento em 160 dos 445 ticks. A ação original em pé repetiu, nas duas versões, 23,8 cm de descida, 8,3 mm de deriva e apoio nos 405 ticks da regressão histórica. A maior flexão física medida na nova sequência ocorreu na base agachada, com 117,30°. A referência é limitada a 116° e a junta física admite pequena ultrapassagem transitória. A maior separação das juntas nas quatro bases foi 0,42 mm. A referência personalizada retornou dentro de 2 mm na raiz e 0,004 rad por rotação. Inclinação e Caminhada tiveram contribuição sustentada em 369 dos 400 ticks observados em conjunto. [Ensaio postural](validation_adaptive/adaptive_action_test.log) · [Agachamento original](validation_adaptive/foundation_motion_test.log)

## Roupa vestida e pano independente

| Propriedade | Na Foundation | Nesta revisão |
|---|---|---|
| Distribuição e resolução | O pano tem topologia própria. A roupa agrupa vértices por célula espacial. | Grade individual por peça e densidade definida pelo nível de qualidade. O pano conserva as 88 partículas. |
| Distância e flexão | A roupa acompanha o comprimento ditado pela skin a cada passo. | Parte do comprimento de autoria entra no repouso das arestas. As complacências estrutural e de dobra são específicas da peça e do material escolhido. |
| Gravidade, ancoragem e amortecimento | Gravidade atua em ambos. A mola uniforme e o curso curto da roupa limitavam o caimento nas áreas livres. | Faixa de apoio mais firme e mola mais suave nas áreas soltas, com curso limitado e amortecimento por material. |
| Atrito e colisão | Projeção contra superfícies e atrito no solver compartilhado. | A roupa seleciona os colisores por papel e calcula o atrito da peça. O assento acompanha o estado real da cena. |
| Aceleração e toque | O pano responde diretamente aos alvos de toque. Na roupa, a skin e as regiões de ajuste restringem o deslocamento. | A aceleração dos alvos gera movimento secundário. O gesto entra na simulação e a região ponderada preserva o ajuste após soltar. |
| Transferência para a malha | Atualização parcial no modo gráfico e leitura de superfícies em testes. | Os representantes pertencem à mesma peça. Posição e normais são atualizadas e os testes conferem textura, UV, índices, pesos e costura. |

Na sequência de movimentos idêntica, a leitura dos vértices do **ArrayMesh no Godot com OpenGL** produziu os resultados abaixo. O pico é o maior deslocamento em relação ao bind. O RMS inclui todos os vértices amostrados. A variação temporal é a maior diferença entre dois deslocamentos amostrados.

| Malha vestida | Foundation | Adaptativa |
|---|---:|---:|
| Pico | 23,404 mm | 34,423 mm |
| RMS | 8,687 mm | 9,008 mm |
| Variação temporal máxima | 35,314 mm | 51,277 mm |
| Diferença máxima entre duplicatas de costura medidas | 0,000 mm | 0,000 mm |

O principal ganho apareceu nos deslocamentos locais de pico. A mudança do RMS global foi de 0,321 mm. No ensaio específico das áreas soltas, o RMS médio foi 9,140 mm com Leve e 8,693 mm com Rígido. As restrições de cobertura e a densidade da grade ainda limitam dobras finas. A simulação independente reproduziu nas duas versões a extensão máxima de 0,1606 a 30 e 60 FPS e 0,1611 a 120 FPS. [Malha antes](validation_adaptive/antes/malha_x11.log) · [Malha depois](validation_adaptive/depois/malha_x11.log) · [Materiais e figurinos](validation_adaptive/wardrobe_integration_test.log) · [Pano na base](validation_adaptive/antes/cloth_physics_test.log) · [Pano atual](validation_adaptive/cloth_physics_test.log)

No ensaio de toque, a malha deslocou 7,71 mm na alça e 16,72 mm no cós. Após soltar, permaneceram 3,26 mm e 16,51 mm, respectivamente. A leitura da malha coincidiu com o deslocamento esperado no teste local. Outra dupla de capturas, feita com o mesmo enquadramento e tick em duas execuções, registrou 19,43 mm de diferença máxima nos 116 vértices amostrados da alça. [Ajuste via X11](validation_adaptive/ajuste_x11.log) · [Alça em repouso](validation_adaptive/depois/alca_repouso.jpg) · [Alça durante o arraste](validation_adaptive/depois/alca_toque.jpg) · [Amostras da comparação](validation_adaptive/depois/alca.json)

## Capturas de jogo

As imagens vêm do viewport da cena principal no Godot 4.7.2, usando OpenGL Compatibility e Mesa llvmpipe no Linux. No ensaio do banco, a versão base registrou a recusa do pedido e a nova aceitou a elevação. A qualidade física é Econômico, com o mesmo enquadramento e a mesma sequência de ticks.

| Situação | Foundation | Adaptativa |
|---|---|---|
| Repouso no banco | [Antes](validation_adaptive/antes/assento_repouso.jpg) | [Depois](validation_adaptive/depois/assento_repouso.jpg) |
| Agachar na base sentada | [Antes](validation_adaptive/antes/assento_acao.jpg) | [Depois](validation_adaptive/depois/assento_acao.jpg) |
| Figurino original em caminhada | [Antes](validation_adaptive/antes/roupa_caminhada.jpg) | [Depois](validation_adaptive/depois/roupa_caminhada.jpg) |
| Figurino Passeio | — | [Conjunto completo](validation_adaptive/depois/figurino_passeio.jpg) |

## Desempenho

Três pares de execuções alternadas, com dados de usuário novos, nível Econômico, pano independente ligado e relógio fixo de 60 FPS no desktop Linux. Em cada postura, foram descartados 180 ticks físicos antes de medir os 180 seguintes. Cada célula mostra a mediana das três execuções, no formato Foundation → Adaptativa. O tempo de host é tempo de parede por tick. O custo visual é o tempo dos envios da malha observados pelo probe.

| Base | Host (ms/tick) | Física têxtil (ms/tick) | Física têxtil P95 (ms) | Visual mediano (ms) | Memória estática de pico (MiB) |
|---|---:|---:|---:|---:|---:|
| Em pé | 2,65 → 2,37 | 1,75 → 1,59 | 1,81 → 1,70 | 0,18 → 0,16 | 60,01 → 60,37 |
| Sentada | 3,24 → 3,15 | 1,98 → 1,80 | 2,04 → 1,87 | 4,51 → 5,16 | 60,03 → 60,39 |
| Agachada | 2,59 → 2,43 | 1,79 → 1,72 | 1,84 → 1,93 | 0,16 → 0,15 | 60,02 → 60,38 |
| Caminhada | 2,39 → 2,38 | 1,25 → 1,10 | 1,65 → 1,55 | 4,23 → 5,04 | 60,02 → 60,38 |

O trabalho visual se concentra nos envios das peças em movimento. Uma segunda passagem com janela X11 e renderização em software mediu durante a caminhada 4,57 → 5,19 ms de atualização visual mediana. O custo físico P95 dessa passagem foi de 1,84 → 1,68 ms. O custo visual merece acompanhamento em GPU móvel. As medições do desktop não estabelecem a taxa de quadros no Android. [Amostras dos seis ensaios headless](validation_adaptive/comparativo.json) · [Passagem gráfica anterior](validation_adaptive/antes/grafico.json) · [Passagem gráfica atual](validation_adaptive/depois/grafico.json) · [Três níveis de qualidade](validation_adaptive/cloth_cost_test.log)

Em Econômico, a grade acomodada reutiliza o resultado enquanto os alvos e os colisores ficam dentro da tolerância. No ensaio de 500 passos com corpo estático o solver pulou 499. Ao mover um colisor voltou a simular no passo seguinte. Os coeficientes das restrições e as listas de candidatos a contato são reutilizados. A troca de nível é explícita. [Teste de suspensão e retomada](validation_adaptive/cloth_settling_test.log)

## Reproduzir e conferir

1. Execute `python3 tools/validate_gameplay.py` dentro do projeto. O runner importa recursos, verifica a sintaxe e roda cada teste com preferências isoladas.
2. Execute `ROSE_AUDIT_OUTPUT=validation_adaptive python3 tools/audit_foundation.py` para conferir recursos, dependências, modelos e inicialização das cenas.
3. Para medidas equivalentes, rode `godot --headless --fixed-fps 60 --path . --script tools/foundation_probe.gd -- /caminho/absoluto/saida bench` em ambas as revisões, usando um diretório de dados de usuário novo por execução.
4. Com sessão gráfica, rode `godot --rendering-method gl_compatibility --fixed-fps 60 --path . --script tools/adaptive_capture.gd -- /caminho/absoluto/capturas`. Para a base, passe o caminho absoluto da mesma sonda externa e abra o projeto do commit base.

Foram aprovados 34/34 testes na base e 37/37 nesta revisão, incluindo três novos cenários. Os 106 scripts passaram na verificação de sintaxe e as 15 cenas do inventário abriram. Os testes de toque usam eventos Godot no desktop. A validação em aparelho Android físico permanece pendente. [Suíte da base](validation_adaptive/antes/results.json) · [Suíte atual](validation_adaptive/results.json) · [Sintaxe](validation_adaptive/syntax.json) · [Inventário](validation_adaptive/inventory.json)

[Tutorial de uso](GUIA_ACOES_TECIDOS_1_3_3_2_3.md) · [Arquitetura e contratos](ARQUITETURA_ADAPTATIVA_1_3_3_2_3.md)
