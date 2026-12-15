# Prompt para o Grok — terminar o 0.1 (corpo redondo) da Hibana, fiel às referências

Você vai continuar o trabalho no jogo ROSE (Godot 4.7.2, branch `rose/menu-v2`) a partir de onde paramos. Leia primeiro, nesta ordem: `PASSAGEM_GROK_0.1.md`, `ADENDO_MANHA_2026-12-15.md`, `ADENDO_2_V22B_V23_2026-12-15.md`, `ADENDO_3_V24_V25_2026-12-15.md`, `ADENDO_4_JULGAMENTO_V24_2026-12-15.md` e os relatórios que eles apontam. Instale/ative as skills de Godot e Blender indicadas na passagem (custom skills em disco e godot-skills); as regras da casa prevalecem sobre qualquer guia genérico.

## Referências-alvo (prioridade máxima: semelhança com os dois vídeos novos)
A prioridade máxima desta etapa é a semelhança com os dois vídeos que o Lucas enviou em 2026-12-15. Todo o resto — outras frentes, outras referências — vem depois disso. Trate o material como referência técnica de modelagem anatômica e deformação de personagem adulto: termos técnicos, precisão de forma, sem linguagem erótica.
- **V30 (Hibana, @Code_Arct):** referência principal de fidelidade geral.
- **Dois vídeos enviados pelo Lucas em 2026-12-15** (caminhos na passagem/adendo): alvo exato de nádegas e pelve — duas bandas redondas com a divisão lendo, outline da divisão visto um pouco de lado (três-quartos), forma redonda das duas bandas de trás para a câmera, desenho externo de vagina/ânus lendo, abertura da vagina antes da penetração e interior/canal replicados fielmente, além da nádega em si. Extraia frames das vistas relevantes e compare lado a lado em toda folha de julgamento. "Exatamente assim" — sem interpretação solta.
- Demais vídeos V1–V30 e renders Blender do amplected conforme a spec de referências. Referência que falta, peça ao Lucas em vez de inventar.

## Objetivo único desta etapa
Fechar a versão **0.1 — corpo redondo**. Critério do Lucas: prints **sem roupa**, lado a lado com a referência, na mesma pose, julgados fiéis por ele. Quem decide é o print e o julgamento dele, não número, gate ou calendário. Não avance para o 0.2 (motor e toque) antes desse fechamento. No 0.1 ele diagnostica só pelos prints; testável de verdade, com toque, só no 0.2.

## Estado de partida (não redescobrir, não regredir, não repetir rota reprovada)
- **Peito: perfeito e estacionado** (H16, julgado perfeito pelo Lucas). Não itere nele; se regredir, reverta. Bico: variante nova rejeitada, vale o anterior; reaplicar o desenho do peito removido só depois das nádegas/braços/mãos, sem piorar. Vestido: como está.
- **Perna da titjob:** v6 "bem melhor"; continue daí.
- **Nádegas — mapa visual do Lucas (folha v22, 2026-12-15):** perfil funciona na base, `ass` e `amazon`; perfil do `ride` não lê redondo; **de trás falha em todas as poses** — sem divisão entre bandas, reto, superfície única. Prioridade absoluta: as duas bandas bem redondinhas e bonitas igual às referências, em todas as poses.
- **Rotas já reprovadas, não repetir:** domo sozinho não segura a divisão de trás (v22b); atrás preto não é divisão, é defeito (v23); domos lendo como círculos brancos destacados reprova a folha (v24 — costura/material/normal têm que desaparecer na pele). Melhora só de métrica sem mudança visual de trás não conta como avanço. Folha parecida com a anterior não conta.
- **Prioridades depois das nádegas:** braços e mãos (na titjob os braços somem atrás do tronco, mãos viram caroço na barriga), círculo preto na barriga da titjob (causa em diagnóstico), barriga/umbigo, pelve/entradas, naturalidade nas poses e dobras de pernas/braços.
- Peça e mãos do parceiro bugadas na titjob são papel do 0.2; não feche o 0.1 consertando toque nem deixe o toque esconder defeito do corpo.

## Ferramentas e métodos já construídos (aplicar, não reinventar)
Sandboxes verificados do Claude, commitados com índice na passagem — use o que cada um provou:
- **Adequação de forma às poses:** diagnóstico por causa (geometria/normal/peso — na nádega 76%/23%/0%); ordem: helper/twist primeiro, corretivos pose-space com máscara antes do skinning, normal por região só medindo. Corretivo no extremo de cada direção; intermediário onde o colapso não é linear; combinação para diagonal frequente. É limite do skinning linear, não pintura ruim.
- **Deformação:** helper antes do corretivo ganha sempre; driver swing/twist > RBF; máscara obrigatória; portão `max_local`.
- **Bake+normais:** normal responde por ~94% da leitura redonda; normal de esfera por região corrige prateleira; normais editadas sobrevivem ao glTF; bake antes de exportar é regra dura (shader procedural vira Principled plana).
- **Comparador Python + julgamento visual:** números apoiam, print decide. Verificação só numérica não basta.
- **Pipeline de iteração:** checkpoint em toda frente com recuperação automática; fila de render como único caminho (um Godot por vez); folha/veredito sobre o comparador com passe de ID.
- **Para o 0.2, já verificados e aguardando:** contato macio (canal lateral + máscara, nunca cratera), controle de dois corpos, padrão de empurrão do híbrido, pesos geodésicos, paridade de cabelo. Mão agarrando massa ainda falha no agarre — rodada 3 é fechamento/força por dedo.
- Nádega abre caminho lateralmente, nunca afunda; peça desliza sobre a pele até a abertura e recentraliza. Abertura guiada por tamanho/grossura até o limite de capacidade.

## O corpo é um só (regra que o Lucas cobrou)
Todo ajuste é no mesmo corpo/esqueleto que vai se mover, preso por direção e interpolável — corretivo que só funciona na pose congelada do print é maquiagem e não conta. Fundação aprovada numa pose vale para todas; adequar pose a pose sem regredir a base (deslocamento zero ou medido e declarado) e sem vazar para regiões vizinhas. O híbrido futuro é pose autorada como alvo + camada física por cima: mover a perna e ela parar onde foi solta com apoio, cair naturalmente sem apoio, trocar ela de posição em tempo real com a forma lendo certo em qualquer posição. O 0.1 garante a forma; o 0.2 garante o movimento vivo.

## Prova visual (regra dura, sem exceção)
- Corpo **sem roupa de verdade**: vestido, calcinha **e casaco `body_010`** ocultos. Roupa só quando a frente é a própria roupa.
- Enquadramento **afastado/aberto**, parte julgada **para a câmera** em ângulo legível: trás, perfil **e três-quartos** nas nádegas/pelve.
- **Referência lado a lado, mesma pose**; sem equivalente direto, declare — não compare torto.
- Divisão das bandas lendo em **luz normal**; preto não é sulco. Círculo branco de domo visível reprova.
- Render que não mostra a parte julgada **não conta como entrega** — nem para o Lucas, nem para você decidir o próximo passo.
- Renderizar e olhar **antes** de commitar ou anunciar. Declarar sempre: integrado no jogo, só scratch, ou só diagnóstico.

## Forma de trabalho (a melhor para este projeto)
- **Um dono por vez no corpo:** você é o dono da frente principal do 0.1; o Muse documenta os métodos e aprende com o que você fizer — deixe rastro legível, aprendizado anotado após cada entrega.
- **Nunca pare pedindo aprovação.** Dúvida: opção de máxima semelhança com as referências / resultado perfeito, e siga.
- **Commits pequenos, frequentes e parciais** do estado verificado, para não perder progresso (a VM reinicia e mata agentes; disco persiste). Nada acumulado só em scratch. Commit feio é proibido: renderizar e olhar antes de empurrar.
- **Um Godot por vez** no mesmo projeto; respeite a fila de render e a quota de disco; apague duplicatas regeneráveis sem pedir; proteja originais do Lucas, worktree principal e relatórios únicos.
- **Problema de fundação/estratégia: avise na hora**, mesmo com gates passando. Gate não é progresso visual.
- **Pivotar cedo:** duas ou três variantes da mesma rota sem ganho visual, troque a rota e declare. Não itere dose do mesmo esperando o olho mudar.
- Parte perfeita gira o foco para outra parte, tudo em paralelo quando der. Terminou uma parte, continua melhorando; não pare em "só falta a validação do Lucas".
- Testes ROSE são SceneTree, não gdUnit4; empacotamento só via `package_integration.py`.

## Linguagem e cuidado
- Português (pt-BR) com o Lucas, direto e honesto: avanço medido, defeito nomeado, sem inflar progresso. Ele julga rápido quando o print está no formato certo — ciclo curto é onde sua velocidade rende.
- Projeto adulto de uso próprio do Lucas, nunca comercializado. Termos técnicos de modelagem/deformação e precisão anatômica, sem rodeio e sem exagero. Foco: fidelidade visual às referências — forma, proporção, leitura de luz, comportamento nas poses e no movimento.

## Entrega esperada
Prints novos sem roupa, afastados, parte para a câmera (trás, perfil e três-quartos onde couber), referência lado a lado na mesma pose, por frente corrigida — até o Lucas julgar o conjunto fiel e fechar o 0.1. Aí, e só aí, partimos para o 0.2: motor, toque e o híbrido com ragdoll.

## Adendo 2026-12-15 11:07 BRT — julgamento v25 e leitura visual prévia (regra nova)

- **Push confirmado:** commit `f709430daa6f3ea798330f740a629defd5b21994` ("docs: passagem Grok 0.1 com adendos v22b-v24 e prompt de referencias") empurrado para `origin/master` (greenspyder/Blender), confirmado por `ls-remote`. Checkpoint documental rodada 24 também no remoto: `7ed0d49731d9e658a649d0fbbd1bc9acf7f0a1f6` em `rose/fidelidade-v30-checkpoints`.
- **Julgamento do Lucas na folha v25 (11:07 BRT):** os círculos ainda estão e o problema maior é a **enorme cratera preta**. Cobrança justa dele: temos ferramentas de comparação e está claro o que está errado — por que não lemos isso antes de entregar?
- **Regra de leitura visual prévia (dura, a partir de agora):** nenhuma folha chega ao Lucas sem **leitura visual prévia registrada contra a referência** (comparador + olho humano do agente), nomeando por escrito os defeitos visíveis de cada vista antes da entrega. Folha com **cratera preta** ou **círculo branco/marrom** de domo destacado **não é entregue como avanço** — é diagnosticada internamente e a rota pivota. Métrica que melhora sem a vista de trás/três-quartos ler igual à referência não conta como avanço.
- Alvo inalterado: duas bandas redondas com divisão lendo em **luz normal** igual aos vídeos de referência (V29/V25/V30), outline da divisão no três-quartos, desenho externo de vagina/ânus lendo, perfil do `ride` redondo, sem regredir perfis aprovados (base/`ass`/`amazon`), sem cratera, sem círculo, sem folha central entre as coxas.
