# ROSE 1.3.5 · Controle corporal adaptativo

## Experimentar no Godot

Extraia o ZIP em uma pasta nova e importe o `project.godot` da raiz no Godot 4.7.2. Execute a cena principal e abra **Personagem** para alternar entre Rosé e BUBUROSTO. As duas usam os mesmos gestos.

| Experimento | Como fazer | O que observar |
|---|---|---|
| Suspender | De frente, segure o centro do tórax e arraste para cima até os pés perderem contato. Mantenha e solte. | O tronco conserva a orientação, a cabeça acompanha a postura e os pés aterrissam quando o apoio da mão termina. |
| Usar duas mãos | Encoste um dedo em cada antebraço. Arraste em direções diferentes e solte só um dedo. | O lado solto recupera resistência gradualmente. O outro continua preso ao ponto de toque. |
| Deslocar o peso | Em pé, puxe o tronco para o lado e solte. Repita com outra intensidade. | Uma perturbação pequena permite compensar com o tronco. Com deslocamento maior, um pé pode avançar. Uma queda depende da velocidade, da direção e do apoio. |
| Mudar de postura | Em **Ações → Postura**, experimente **Sentada**, **Agachada**, **Ajoelhada**, **Deitada** e **De bruços**. Para levantar, escolha **Em pé**. | Aguarde a transferência do peso e a acomodação dos membros. De joelhos para deitada, a personagem abre espaço para a rotação do tronco. |
| Combinar ações | Em **Ações**, ative o movimento de braços e o de olhar. Abra os ajustes de cada cartão para alterar ritmo, intensidade ou amplitude. | A contribuição muda progressivamente. Ações que exigem apoio entram em espera quando o apoio se perde. |
| Editar uma referência | Em **Postura → Personalizada**, capture a postura atual e ajuste uma articulação. | A pose orienta os músculos e também responde a puxões e contatos. |
| Mover a câmera | Arraste a partir do cenário livre. Use dois dedos nessa região para ajustar o zoom. No PC, use também o botão direito e a roda. | Dois dedos que começam sobre membros distintos pertencem à manipulação corporal. A mira restaura a câmera. |

Para ajustar roupas, entre em **Vestuário → Ajustar tecido por toque**. Volte ao modo corporal antes de testar os membros. Na BUBUROSTO, a região dotada de deformação localizada preserva a pressão sustentada e o impulso breve ao toque rápido da 1.3.4.1.

## Como o controle funciona

**Uma referência, um controlador físico.** A postura e o Action Composer constroem a referência anatômica no Full Body Rig. O Ground Contact e a IK ajustam alvos dos pés. O Active Body mede o estado dos corpos e é o ponto de aplicação dos motores. As pegas externas têm identificador, ponto local, plano de arraste e alvo próprios. O esqueleto exibido recebe a orientação física depois desse cálculo.

**Manipulação e suspensão.** Uma pega reduz progressivamente a resistência do segmento e de seus vizinhos. A soltura recupera a autoridade muscular. Quando a mão sustenta peso pelo tórax, região lombar ou pelve, ela também transmite um momento limitado. Em suspensão pelo tronco, os motores articulares compensam o peso com torques opostos no filho e no pai. O pescoço usa também a orientação da referência. Os ganhos seguem o estado muscular e os limites por grupo. Quando todos os contatos somem, a força de translação que dependia do chão vai a zero.

**Equilíbrio.** A projeção do centro de massa inclui a velocidade média ponderada pela massa e a escala de tempo da perna sob gravidade. O controlador compara essa projeção com o polígono das solas em contato, desloca o tronco, flexiona as pernas e pode levantar um pé para compensar. O pé percorre um arco contínuo antes de pousar. Em perda grave de equilíbrio, a tração diminui e os braços entram em proteção. O ensaio de passo usa a cena principal e lê os contatos reais dos dois pés no fim.

**Posturas no chão.** A referência usa as dimensões dos colisores e a altura da superfície para posicionar a pelve. A orientação global da raiz admite decúbito. As juntas continuam limitadas pelo perfil. Para retornar de uma postura baixa, o estado de recuperação aumenta gradualmente a força. Os identificadores das posturas já existentes foram preservados.

**Perfis.** O núcleo utiliza papéis anatômicos, massas, medidas do esqueleto, colisores e limites resolvidos pelo perfil carregado. O segundo rig usado na regressão de integração tem ossos renomeados e outra massa. Um personagem futuro precisa expor o mesmo contrato para participar do controle.

[Resultados de validação](validation_1_3_5/RESULTADOS.md) · [Vídeo da Rosé](validation_1_3_5/rose.mp4) · [Vídeo da BUBUROSTO](validation_1_3_5/buburosto.mp4)
