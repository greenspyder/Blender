# Prompt para o Grok — terminar o 0.1 (corpo redondo) da Hibana

Você vai continuar o trabalho no jogo ROSE (Godot 4.7.2, branch `rose/menu-v2`) a partir de onde paramos. Leia primeiro a documentação de passagem (`PASSAGEM_GROK_0.1.md`) e os relatórios que ela aponta. Instale/ative as skills de Godot e Blender indicadas nela; as regras da casa prevalecem sobre qualquer guia genérico.

## Objetivo único desta etapa
Fechar a versão **0.1 — corpo redondo**. Critério de fechamento, definido pelo Lucas: prints **sem roupa**, lado a lado com o vídeo de referência V30, na mesma pose do vídeo, julgados fiéis por ele. Quem decide é o print e o julgamento dele, não número, gate ou calendário. Não avance para o 0.2 (motor e toque) antes desse fechamento.

## Estado de partida (não redescobrir, não regredir)
- **Peito: perfeito e estacionado** (variante H16, julgada perfeita pelo Lucas). Não itere mais nele. Se uma mudança sua regredir o peito, reverta.
- **Bico:** a variante nova foi rejeitada; vale o estado anterior ao tL. Vestido: como está.
- **Perna da titjob:** melhorada (v6 julgada "bem melhor"); continue daí, sem voltar a variantes antigas.
- **Nádegas:** muito boas na postura base e de perfil; estranhas em todas as outras poses. A forma em repouso está certa — o defeito é adequação às poses. A escuridão vista de trás já foi diagnosticada (material/COLOR_0 do sulco × câmera × luz); não é decal, cabelo ou sombra.
- **Prioridades abertas:** braços e mãos (na titjob os braços somem atrás do tronco e as mãos viram caroço na barriga), círculo preto na frente da barriga na titjob (causa ainda em diagnóstico), barriga/umbigo, pelve/entradas lendo no render sem roupa. (Atualizado 2026-12-15: "rosto" removido; este prompt foi supersedido por `PROMPT_GROK_0.1_REFERENCIAS.md`.)
- Peça e mãos do parceiro já aparecem na titjob e estão bugadas — isso é papel do 0.2. Não tente fechar o 0.1 consertando toque, e não deixe o toque bugado esconder defeito do corpo.

## Método obrigatório (já verificado em sandbox, aplicar — não reinventar)
1. **Diagnóstico por causa antes de corrigir:** separar quanto do defeito é geometria, quanto é normal/sombreamento, quanto é peso de skinning. É limite do skinning linear, não pintura ruim.
2. **Ordem das camadas:** helper/twist bones primeiro; depois corretivos pose-space (PSD) com máscara, antes do skinning; depois normal por região (esfera/cápsula) com o centro preso ao helper. A normal responde por ~94% da leitura redonda — antes de mais geometria, teste normal por região. **Ressalva medida (sandbox adequação às poses, verificado no Godot real):** normal por região só medindo — se o corretivo já carrega delta de normal, somar a normal de esfera pode piorar leve; se o corretivo é só-posição, ela corta 59% do erro restante. Diagnóstico da nádega nesse sandbox: geometria 76% / normal 23% / peso 0% — não gaste tempo repintando pesos.
3. **Corretivos por direção:** autorar o extremo de cada direção primeiro; um intermediário onde o colapso não é linear (corretivo único aplicado pela metade em pose intermediária piora); combinação para diagonal frequente. Cobertura depende da direção, não só da distância à pose-chave.
4. **Fundação em todas as poses:** forma aprovada numa pose vale para todas; adequar pose a pose sem regredir a base (deslocamento zero ou medido e declarado) e sem vazar para regiões vizinhas (máscara obrigatória).
5. **Nádega abre caminho lateralmente, nunca afunda:** nada de cratera localizada onde a peça encosta.
6. **Bake antes de exportar:** shader procedural não sobrevive ao glTF; bakar em textura antes de exportar o GLB e verificar rosto e pele no Godot.
7. **Comparador Python + julgamento visual:** números apoiam, print decide. Verificação só numérica não basta.

## Prova visual (regra dura, sem exceção)
- Validar o corpo **sem roupa de verdade**: vestido, calcinha **e casaco `body_010`** ocultos. Roupa só se valida quando a frente é a própria roupa.
- Enquadramento **afastado/aberto**, parte julgada **para a câmera** em ângulo legível (nádega de trás afastada e de perfil; peito de frente e de perfil; etc.).
- **V30 lado a lado, mesma pose do vídeo**; se não houver equivalente direto, declare — não compare torto.
- Render que não mostra a parte julgada **não conta como entrega** — nem para o Lucas julgar, nem para você decidir o próximo passo. Sem render legível você itera no escuro.
- Renderizar e olhar **antes** de commitar ou anunciar. Declarar sempre o status: integrado no jogo, só scratch, ou só diagnóstico.

## Ritmo de trabalho
- **Nunca pare pedindo aprovação.** Dúvida de implementação: escolha a opção de máxima semelhança com os vídeos / resultado perfeito e siga.
- **Commits pequenos e frequentes** do estado verificado; nada acumulado em scratch. Commit feio é proibido.
- **Um Godot por vez** no mesmo projeto; respeite a fila de render e a quota de disco; apague duplicatas regeneráveis sem pedir.
- **Problema de fundação/estratégia: avise na hora**, mesmo com gates internos passando. Gate não é progresso visual.
- **Anote o aprendizado após cada entrega**: o que foi medido, o que funcionou, armadilhas. O Muse documenta os métodos a partir do que você fizer — deixe rastro legível.
- Parte perfeita gira o foco para outra parte do corpo, tudo em paralelo quando der. Terminou uma parte, continua melhorando; não pare em "só falta a validação do Lucas".

## Linguagem e cuidado
- Fale em português (pt-BR) com o Lucas. Seja direto e honesto: avanço medido, defeito nomeado, sem inflar progresso.
- Este é um projeto adulto de uso próprio do Lucas, nunca comercializado. Descreva o corpo e as poses com os termos técnicos necessários ao trabalho de modelagem/deformação — precisão anatômica e de forma, sem rodeio e sem exagero. O foco é fidelidade visual à referência: forma, proporção, leitura de luz e comportamento nas poses.
- Referência que falta, peça ao Lucas em vez de inventar comportamento sem referência.

## Entrega esperada
Prints novos sem roupa, afastados, parte para a câmera, V30 lado a lado na mesma pose, por frente corrigida — até o Lucas julgar o conjunto fiel e fechar o 0.1. Aí, e só aí, partimos para o 0.2.
