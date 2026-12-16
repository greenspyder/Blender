# Aprendizado direcional — casca velha não se remenda, reconstrói da fonte

Registrado por decisão de Lucas em 2026-12-15, 21:32–21:33 BRT, após a folha v2 da malha fonte limpa (`malha-limpa-2026-12-15`).

## O que aconteceu

A nádega da Hibana lia como **"saia derretida"** (julgamento de Lucas, 2026-12-15 20:18 BRT, sobre a folha integrada em `ce3b786`): massa escorrendo para a coxa, cunha clara no meio, fundo quadrado, sem contorno redondo.

A hipótese "saia com textura de pele" foi **refutada** em render controlado: só o `body_011` sozinho, sem nenhuma outra malha, reproduz exatamente a silhueta. Não era roupa com material trocado — era a pele do corpo deformada.

## A causa provada

A deformação estava **gravada nos vértices da casca densa** editada por semanas: cada rodada empilhou campo analítico, corretivo pose-space, AO bakado em `COLOR_0` e remapeamento de chaves sobre a mesma malha, que já tinha nascido amassada na exportação original (o mesmo defeito de nascimento dos seios antes do H16).

**Controle:** o GLB atual com todos os corretivos desligados continua saia. Ou seja, não era camada por cima — era a própria casca.

A fonte Blender nunca teve esse defeito. A coluna de prints Blender Eevee sem roupa (commit `d9bda5d`, `docs/phase-2-2/reference_frames/blender_hibana/`) mostra o corpo bonito e redondo que se perdia na tradução Blender→Godot.

## A prova da reconstrução

Reconstruir o corpo da **gaiola limpa da fonte Blender**, com bake certo e bind limpo, sem herdar a casca editada e sem corretivos posados derretendo a nádega, fez a saia sumir na base (folha v2, `malha-limpa-2026-12-15`): duas massas lisas com sulco, sem cunha clara, sem fundo quadrado, sem painel de coxa. H16 (seios julgados perfeitos), rosto e cabelo foram assentados na malha limpa.

Restam defeitos nomeados na folha v2 (nádega ainda menor/mais magra que Blender/V30, faixa de sombreamento na cintura, babado lateral em `ride`/`boner`) — volume é a próxima camada medida, sobre casca limpa. A troca do GLB no jogo aguarda o julgamento de Lucas sobre a folha v2; este documento não toca código nem malha.

## Custo reconhecido

Parte dos tokens do Grok (47% do semanal até 2026-12-15 18:39 BRT) foi gasta corrigindo essa casca irremendável: banda sacral, sulco, campo de repouso saturando eram tentativas de corrigir uma superfície que já nasceu deformada.

O que **não** se perdeu e migra para a arquitetura seguinte:

- o mapa de rotas refutadas (profundidade/lateral/normal/sulco na casca velha, AO sozinho, raspar o vale, domo com círculo, divisão preta, empurrar canto de repouso);
- os diagnósticos medidos (vértices no osso errado, corretivo morto, cadeia ORG parada, escala deformante nas poses derivadas);
- a honestidade de não empurrar tentativa que não fecha — a ponta nunca regrediu por isso.

## A regra daqui para frente

**Casca velha não se remenda, reconstrói da fonte.**

Antes de empilhar corretivo, campo analítico ou AO sobre uma malha já editada, provar primeiro a casca limpa exportada da fonte. Se o defeito some na casca limpa, o trabalho é reconstruir e assentar o que já fechou (H16, rosto, cabelo, pesos medidos) — não continuar remendando a casca deformada.

Vale para qualquer personagem e qualquer região do corpo: diagnóstico de forma começa pela fonte, não pela casca acumulada.
