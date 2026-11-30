# ROSE 1.3.5.1.1 · Colisão corporal e recuperação do figurino

Base 78216b8edb428088a15db468b9baa21a2bb59183. Escopo integral em ESCOPO_1_3_5_1_1.md.

## Auditoria e plano arquitetural

A 1.3.5.1 mediu extensão das arestas e distância ao piso. O teste de restauração do conjunto emitiu diretamente o sinal do botão. Esses resultados não medem a distância à pele nem a entrega do toque ao catálogo.

1. Comparar a pele deformada, os volumes do ragdoll e os contatos da peça. Registrar profundidade e frequência com arraste e movimento real, usando as mesmas cenas para as duas versões. O jogo já avança o Active Body antes do tecido. Os volumes de contato do tecido atualmente reproduzem as formas de junta. As amostras baricêntricas cobrem só um subconjunto da superfície e o teste de corpo é discreto.
2. Reproduzir remoção e restauração por eventos de tela em orientação vertical, tanto por camada como por conjunto. Auditar os dados do figurino ativo, as camadas individuais e a liberação da pega durante a reconstrução.
3. Manter o XPBD e o rig existentes. Ajustar os volumes à pele de cada perfil e usar movimento relativo e margem de material para os contatos. Reaproveitar geometria de contato e distribuir as correções pelos pesos da peça. Comparar custo e extensão na malha desenhada.
4. Concentrar no controlador de vestuário a reconciliação entre seleção, visibilidade e instância solta. A interface deve ler o estado efetivo. Validar toque real no controle da cena por eventos emulados, cancelamento, persistência e dez trocas de personagem.
5. Gravar o Godot, executar regressões e uma sessão prolongada, empacotar e verificar a importação a partir da extração. Registrar separadamente resultados Linux, toque emulado e disponibilidade de dispositivo Android.
