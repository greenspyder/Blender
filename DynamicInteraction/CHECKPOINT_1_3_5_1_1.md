# ROSE 1.3.5.1.1 · Colisão corporal e recuperação do figurino

Base 78216b8edb428088a15db468b9baa21a2bb59183. Escopo integral em ESCOPO_1_3_5_1_1.md.

## Auditoria e plano arquitetural

A 1.3.5.1 mediu extensão das arestas e distância ao piso. O teste de restauração do conjunto emitiu diretamente o sinal do botão. Esses resultados não medem a distância à pele nem a entrega do toque ao catálogo.

1. Comparar a pele deformada, os volumes do ragdoll e os contatos da peça. Registrar profundidade e frequência com arraste e movimento real, usando as mesmas cenas para as duas versões. O jogo já avança o Active Body antes do tecido. Os volumes de contato do tecido atualmente reproduzem as formas de junta. As amostras baricêntricas cobrem só um subconjunto da superfície e o teste de corpo é discreto.
2. Reproduzir remoção e restauração por eventos de tela em orientação vertical, tanto por camada como por conjunto. Auditar os dados do figurino ativo, as camadas individuais e a liberação da pega durante a reconstrução.
3. Manter o XPBD e o rig existentes. Ajustar os volumes à pele de cada perfil e usar movimento relativo e margem de material para os contatos. Reaproveitar geometria de contato e distribuir as correções pelos pesos da peça. Comparar custo e extensão na malha desenhada.
4. Concentrar no controlador de vestuário a reconciliação entre seleção, visibilidade e instância solta. A interface deve ler o estado efetivo. Validar toque real no controle da cena por eventos emulados, cancelamento, persistência e dez trocas de personagem.
5. Gravar o Godot, executar regressões e uma sessão prolongada, empacotar e verificar a importação a partir da extração. Registrar separadamente resultados Linux, toque emulado e disponibilidade de dispositivo Android.

## Catálogo

Na base, a seleção do conjunto descartava uma camada solta sem reativá-la. “Restaurar figurino” retornava ao padrão de criação, que desliga as peças externas. Cada personagem passou apenas 2/4 operações de toque representativas. O controlador agora reconcilia peças do conjunto e camadas individuais, verifica as malhas efetivamente visíveis e retira imediatamente da árvore a instância solta descartada. O botão de restauração usa o conjunto selecionado. A suíte na cena principal, em orientação vertical, verificou os controles por toque, liberação da instância, skin, material e visibilidade em 20/20 ciclos para cada perfil.

## Instrumentação na cena principal

O ensaio compara os vértices desenhados com os triângulos deformados da superfície corporal principal de cada perfil. Duas direções de raio classificam pontos interiores. Para estes, a distância mínima aos triângulos candidatos é calculada numa grade espacial independente do XPBD. O ensaio mede entradas acima de 5 mm, tempo do controlador e razão de comprimento das arestas. Os cenários exercitam arraste lento, inversão rápida com joelhos flexionados e perturbação de queda. A sessão prolongada alterna peças e restaurações com o mesmo controlador da cena. A captura grava os quadros do viewport e só termina após confirmar a peça restaurada e visível.
