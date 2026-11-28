# ROSE 1.3.3.2.3 · Ações adaptativas e figurinos

## Abrir no Android ou no PC

Extraia o ZIP completo em uma pasta nova. No gerenciador de projetos do Godot, escolha **Importar**, selecione o `project.godot` dessa pasta e execute o projeto. A cena principal abre na personagem vestida. Selecione **Ações** no menu para experimentar as combinações abaixo. As capturas do guia foram feitas no Godot 4.7.2 para Linux.

## Experimentar Agachar

Escolha a postura no primeiro seletor e **Agachar** no seletor de ações. Ative **Repetir** para manter o ciclo ou desligue essa opção para executar uma vez. Toque em **Ativar**. Use **Amplitude** para dosar a excursão, **Intensidade** para dosar a contribuição da ação e **Ritmo** para ajustar sua velocidade entre 0,1× e 3×.

| Postura escolhida | O que observar |
|---|---|
| Em pé | Os joelhos dobram, a pelve desce e os pés sustentam o retorno. |
| Sentada | Aguarde a personagem acomodar no banco. A pelve sobe no espaço permitido e retorna ao assento. |
| Agachada | A personagem varia a profundidade dentro da margem que ainda resta nos joelhos. |
| Personalizada | Capture ou carregue uma pose, altere a cabeça ou o tórax e ative o ciclo. Ao encerrá-lo, confira o retorno à referência editada. |
| Inclinação e Caminhada | O movimento usa o apoio disponível. A contribuição pode diminuir durante a troca de pé ou se o tronco se afastar da vertical. |

Com Agachar ativo, selecione **Olhar ao redor** e ative a segunda ação. Experimente ritmos diferentes. **Pausar** congela a fase selecionada. Desligar **Ativar** retira sua contribuição gradualmente. A lista de ações exibe quais continuam ativas. A opção **Ritmo da base / caminhada** controla a base separadamente.

Se o painel indicar falta de apoio, limite de curso ou estado muscular insuficiente, confira o contato dos pés e do banco. Após uma queda, use a recuperação postural e aguarde a personagem recuperar apoio. Uma ação já ligada pode aguardar sustentação e continuar de onde parou.

[Sentada em repouso](validation_adaptive/depois/assento_repouso.jpg) · [Durante a elevação](validation_adaptive/depois/assento_acao.jpg)

## Tocar no tecido e trocar o conjunto

1. Escolha o modo de interação **Vestuário**. No celular, toque e arraste diretamente sobre uma alça, uma barra ou o cós. No PC, pressione e arraste com o mouse. A região visível mais próxima acompanha o gesto dentro do curso permitido.
2. Solte e observe o ajuste que permanece e a acomodação ao redor. Faça o mesmo gesto com a personagem em movimento. Para desfazer os ajustes, use **Preferências → Alisar vestuário**.
3. Abra **Personalizações → Tecidos**. Alterne entre **Original · blusa e short** e **Passeio · túnica e bermuda**. **Restaurar figurino original** recupera o conjunto inicial e alisa os ajustes. A escolha do figurino é lembrada ao reabrir o jogo.
4. Compare **Leve**, **Natural**, **Elástico** e **Rígido** durante a caminhada. Use massa, complacência, amortecimento e atrito para editar o tecido. Complacência maior permite mais deformação. O perfil da peça diferencia a resposta da parte superior e da inferior.
5. Toque também no pano independente ao lado da personagem. Para economizar processamento, desmarque **Simular pano independente**. A roupa vestida continua simulada.

[Conjunto Original em movimento](validation_adaptive/depois/roupa_caminhada.jpg) · [Conjunto Passeio](validation_adaptive/depois/figurino_passeio.jpg)

## Conferir no celular

O Android inicia em **Econômico** em uma instalação limpa. Em **Personalizações → Tecidos**, compare com **Equilibrado** e **Detalhado**. A densidade da roupa e o número de iterações mudam por nível. A atualização visual da malha tem limites de 15, 24 e 30 Hz, respectivamente. O corpo mantém sua frequência física.

Para uma comparação no aparelho, mantenha o mesmo enquadramento, a mesma postura, o mesmo figurino e o mesmo material. Repita uma vez com o pano independente ligado e outra com ele suspenso. Observe o tempo de resposta ao arraste, a continuidade ao sentar e o retorno da roupa após soltar. Os testes automatizados de toque usam eventos injetados no desktop. A resposta tátil, o custo da GPU móvel e a estabilidade térmica ainda precisam de medição no aparelho.

[Auditoria e comparativo](AUDITORIA_ADAPTATIVA_1_3_3_2_3.md) · [Contratos dos sistemas](ARQUITETURA_ADAPTATIVA_1_3_3_2_3.md)
