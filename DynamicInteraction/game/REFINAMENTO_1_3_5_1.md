# ROSE 1.3.5.1 · Personagens, física e estabilidade

## Jogar no Godot 4.7.2

Extraia o ZIP em uma pasta nova, abra o gerenciador de projetos, importe o `project.godot` da raiz e execute o projeto. Na primeira abertura, aguarde a importação dos modelos. A cena principal é `gameplay/main.tscn`. A identificação interna do diretório de preferências é a mesma das versões anteriores.

1. Em **Personagem**, escolha Rosé ou BUBUROSTO. Em **Ações**, selecione **Em pé**. O botão mostra a postura desejada. A indicação de estado da cena acompanha o corpo durante a manipulação, a queda e a recuperação.
2. Feche o menu. Segure o tronco e levante até os dois pés perderem o contato. Solte sobre uma área livre. Experimente soltar na vertical e com o corpo inclinado. Uma aterrissagem sobre os pés pode estabilizar diretamente. Quando a personagem cai deitada, observe os braços, a flexão do tronco, a reorganização dos apoios e a subida da pelve.
3. Toque em um braço durante a recuperação e solte. Com dois dedos, mantenha uma pega enquanto solta a outra. No PC, o mouse exerce a pega individual. O arraste fora do corpo controla a câmera.
4. Em **Vestuário**, selecione o conjunto e ative **Ajustar tecido por toque**. Arraste uma peça por uma borda. Após se desprender, a peça conserva o ponto sob o dedo e pode ser pega outra vez. Uma calça pode continuar apoiada na perna ou no pé. Arraste-a para uma região livre para observar a queda completa.
5. Toque novamente no conjunto para vestir suas peças e recolher as peças soltas. As camadas individuais e **Restaurar figurino** continuam disponíveis. Use **Voltar ao corpo** para retomar a manipulação corporal.

## Controle e recuperação

O Action Composer conserva a intenção. O observador lê altura da pelve em comprimentos de perna, orientação pelve–tórax, velocidade vertical, segmentos apoiados e pegas externas. O Active Body continua aplicando as forças e os torques. Um contato do pé no primeiro quadro do impacto ainda pode representar aterrissagem.

A constatação de queda sustentada inicia a recuperação na posição horizontal do impacto. A referência parte da postura física medida e mistura progressivamente a reorganização dos braços, a flexão do tronco e a postura solicitada. A confirmação de recuperação exige apoio, alinhamento e estabilidade por um intervalo contínuo. Uma nova pega interrompe a tentativa e devolve a autoridade local à interação. Após duas tentativas limitadas a personagem pode aguardar apoio. Uma nova manipulação ou escolha de postura permite tentar novamente. Os modos Livre, Relaxado e Passivo conservam sua intenção.

A referência vertical da IK tem seu próprio integrador. Se as sondas perderem o piso enquanto segmentos físicos ainda tiverem apoio, o controlador usa o ponto e a normal desse contato para reconciliar a altura da referência. Essa correção age na referência, preservando velocidade, gravidade e continuidade dos corpos físicos.

## Tecido e isolamento de falhas

A peça vestida usa a topologia do modelo e sua simulação ligada ao rig. No desprendimento, a cena amostra sua superfície na posição física atual e vincula cada vértice desenhado a quatro pontos de um reticulado esparso. Os pesos baricêntricos preservam a malha de desenho, os índices e os canais UV presentes no original. Os materiais acompanham a superfície e as normais usam a transformação local de cada célula.

O XPBD da peça solta integra a até 60 Hz. As restrições estruturais limitam extensão, as diagonais permitem flexão e uma faixa de volume protege as células contra inversão. A autocolisão usa vizinhança espacial. Os contatos com o corpo usam amostras baricêntricas da superfície. No piso, a última passagem considera os vértices reais de cada célula que alcança o plano. A atualização de desenho reutiliza buffers nas superfícies com suporte a escrita parcial. A topologia imutável da peça vestida é reaproveitada na mesma cena.

O catálogo trata peça vestida, guardada, solta e em manipulação. Ao cancelar a primeira remoção, restaura a peça vestida. Ao trocar o conjunto, termina a pega e libera as instâncias soltas. Uma partícula com coordenada inválida recupera a última posição finita e registra diagnóstico. Uma falha residual na peça pode suspender apenas seu solver. O catálogo permite recolocá-la. Segmentos rígidos registram valores inválidos e limitam velocidades excepcionais. Os avisos incluem o segmento ou a partícula, com contadores para acompanhar recorrências.

## Registrar uma sessão no próprio Android

No editor Godot, abra `tools/medir_sessao.tscn` e use **Executar cena atual**. O medidor abre o jogo habitual e continua ativo nas trocas de personagem. A saída do Godot mostra o caminho do CSV em `user://ROSE_1_3_5_1_…csv`. Uma linha por segundo registra o dispositivo informado pelo sistema, FPS e pior quadro do intervalo, custos de processo, física, tecido e malha, memória estática do motor, recursos, contatos, toques e contadores de falha. Esses contadores consideram os recursos ativos da personagem selecionada. A execução normal do projeto abre diretamente o jogo.

Para comparar duas sessões, conserve personagem, figurino, orientação, qualidade e resolução. Registre também se o aparelho estava carregando e o momento do gesto que produziu uma pausa. O medidor foi exercitado no Linux. O ensaio e a revisão visual em Android físico continuam pendentes.

[Relatório comparativo e evidências](validation_1_3_5_1/RESULTADOS.md) · [Contrato de integração Blender–Godot](GUIA_MODULAR_1_3_4.md)
