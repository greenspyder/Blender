# Resultados · ROSE 1.3.5.1

**Base comparada** `cee9b5214c9d557b0d18926fe98149b174e5744e`, distribuição 1.3.5. Executado no Godot 4.7.2 oficial, Linux com física a 120 Hz. A captura gráfica usou OpenGL Compatibility em X11 com Mesa llvmpipe. Os arquivos na pasta são saídas de execução.

## Recuperação e autoridade

Nas duas personagens da 1.3.5, a primeira queda inclinada deixou a pelve no chão, a autoridade da cabeça em 1,0 e a interface em “Em pé”. O motor seguia ativo. A cena só acionava a recuperação pela escolha manual da postura e o HUD exibia a intenção do compositor.

Na primeira correção, outra trajetória da Rosé expôs uma causa independente. A referência vertical continuava integrando gravidade quando a IK perdia suas sondas. No ciclo 12, a referência passou a −27,95 m com o corpo ainda apoiado. Os motores exerciam força para baixo. A edição final usa o apoio medido no corpo para recuperar essa referência. O teste de regressão também induz a perda da sonda sem deslocar os corpos físicos.

| Ensaio final | Rosé | BUBUROSTO |
|---|---:|---:|
| Ciclos consecutivos com soltura e estabilização | 20/20 | 20/20 |
| Ciclos que exigiram reorganização explícita dos apoios | 15 | 15 |
| Menor ganho cervical durante suspensão | 0,68 | 0,68 |
| Nova pega durante recuperação, seguida de soltura | Passou | Passou |
| Reaquisição da referência de piso no ensaio isolado | Passou | Passou |

Cada perfil passou por três alturas de elevação e quatro perturbações na soltura, com rotação para frente, para trás, lateral e soltura vertical. A validação exige ao menos 60 ticks consecutivos com apoio de pé, pelve acima de 0,84 comprimento de perna e eixo pelve–tórax com componente vertical acima de 0,82. O log por transição traz altura, eixo, contatos, estado do motor e ganho. Nas gravações foram revisados a suspensão, o impacto, o retorno aos pés e o resultado do arraste de uma peça. [Traços por ciclo](quedas-e-autoridade.txt)

## Integridade e reversibilidade das peças

O modelo anterior descartava faces degeneradas do proxy por agrupamento espacial e aplicava detalhes em eixos de mundo. O erro de extensão se tornava visível em bordas, costuras e seções rotacionadas. A nova vinculação é contínua em cada tetraedro e mantém os detalhes no referencial deformado. Selecionar o conjunto ativo na base também não trazia de volta uma peça já removida. O catálogo agora descarta a instância solta e restaura a seleção.

| Ensaio de 260 ticks com pega, soltura e contato | Short Rosé 1.3.5 | Short 1.3.5.1 | Calça BUBUROSTO 1.3.5 | Calça 1.3.5.1 |
|---|---:|---:|---:|---:|
| Partículas | 427 | 109 | 910 | 83 |
| Restrições de distância | 2.405 | 470 | 5.391 | 360 |
| Células com conservação limitada de volume | 0 | 186 | 0 | 191 |
| Extensão das arestas visíveis, P99 | +109,0% | +8,7% | +289,6% | +8,1% |
| Maior razão entre comprimento final e inicial | 10,12× | 1,125× | 15,43× | 1,167× |
| Custo médio do controlador de tecido por tick, ms | 6,31 | 1,98 | 14,98 | 1,51 |

Na última amostra, o vértice mais baixo de cada peça estava 4 mm acima do piso, a espessura do material. Os índices e canais UV coincidiram com a superfície vestida. Arrastar, cancelar, largar, reativar a peça, selecionar o mesmo conjunto e alternar camadas voltaram a funcionar após a injeção de uma coordenada inválida. A malha é aproximada por células de volume. Peças compridas ainda podem manter volume ou ficar enganchadas nos pés. [Medições e diagnóstico de falha localizada](tecido-e-catalogo.txt)

## Desempenho comparativo

Três janelas de pelo menos seis segundos por versão e personagem. Mesma ação de arrastar e soltar, dados de usuário novos, preset econômico e janela vertical de 448 × 576. A ordem das versões foi alternada. A tabela usa a mediana das três janelas. FPS e intervalos de quadro vêm do relógio monotônico; as colunas de física e processo vêm dos monitores do Godot, amostrados durante o ensaio.

| Métrica | Rosé 1.3.5 | Rosé 1.3.5.1 | BUBUROSTO 1.3.5 | BUBUROSTO 1.3.5.1 |
|---|---:|---:|---:|---:|
| FPS | 6,65 | 8,37 | 4,44 | 14,85 |
| Quadro P50, ms | 149,7 | 118,0 | 226,5 | 66,8 |
| Quadro P95, ms | 184,3 | 136,1 | 266,6 | 76,5 |
| Física, ms | 44,96 | 35,23 | 49,77 | 28,22 |
| Processo, ms | 104,34 | 104,31 | 60,40 | 59,00 |
| Último passo de tecido, ms | 5,79 | 0,97 | 21,65 | 0,71 |
| Última atualização de malha, ms | 1,97 | 1,49 | 4,69 | 2,38 |
| Gesto de desprendimento, ms | 86,0 | 54,3 | 103,3 | 74,3 |
| Chamadas de alocação por quadro em janela instrumentada | 8360 | 7960 | 25546 | 6347 |
| Chamadas de alocação na janela instrumentada | 326024 | 382065 | 638640 | 564900 |

A contagem de alocações usa uma quarta janela com uma sonda de `malloc`, `calloc` e `realloc` do processo em Linux/glibc. Inclui chamadas do motor e do driver. O total na janela varia com o número de quadros efetivamente entregues. Memória estática do motor, recursos vivos e nós órfãos são registrados separadamente. A sonda não cobre alocações internas de GPU. O custo inicial de desprendimento ainda pode produzir uma pausa visível. Os FPS de llvmpipe medem este ambiente de renderização por software. A causa de um travamento específico no telefone exigirá reprodução ou telemetria do aparelho. [Medições por janela](quadros-e-alocacoes.txt)

## Sessões prolongadas

A base completou 900 segundos físicos acelerados por personagem. Na candidata, cada personagem completou 900 segundos físicos em tempo real, com ação procedural, ajuste de figurino e manipulação do antebraço a cada minuto. A tabela compara o minuto 1 ao 15, com o mesmo figurino.

| Perfil | Versão | Minutos de relógio | Memória estática inicial → final, MiB | Objetos iniciais → finais | Nós órfãos no último minuto |
|---|---|---:|---:|---:|---:|
| rose | 1.3.5 | 3,73 | 65,39 → 65,39 | 2582 → 2582 | 0 |
| buburosto | 1.3.5 | 2,06 | 78,32 → 78,32 | 2502 → 2502 | 0 |
| rose | 1.3.5.1 | 15,01 | 65,61 → 65,62 | 2582 → 2582 | 0 |
| buburosto | 1.3.5.1 | 15,00 | 79,30 → 79,29 | 2505 → 2505 | 0 |

[Memória, instâncias e custo por minuto](sessoes-prolongadas.txt)

## Personagens e revisão visual

O arquivo de estúdio contém 6.995 vértices de autoria em `hair11.002`, um mapa UV e o modificador Armature. O objeto está deslocado na cena original. O módulo triangulado de jogo preserva 9.845 triângulos e sua textura de 256 px. O encaixe foi corrigido no espaço de bind com escala e translação locais. Sob rotação conjunta do pescoço e da cabeça, o erro medido foi inferior a 0,001 mm. Na revisão frontal e de perfil, a franja assenta mais perto do crânio e as sobrancelhas ficam legíveis. Na vista traseira, a passagem entre pescoço e corpo está mais uniforme.

O difuso facial de Furina e a imagem externa de íris referenciados no estúdio estão ausentes. O rosto usa o difuso compatível incorporado ao Blender, ajustado para este atlas, e os olhos usam uma íris autorada. O GLB autônomo tem nove imagens incorporadas, uma skin e o módulo original de cabelo. [Original e exportação](blender-e-godot.txt) · [Quatro ângulos da BUBUROSTO](buburosto-quatro-angulos.jpg)

| Evidência real do Godot | Rosé | BUBUROSTO |
|---|---|---|
| 1.3.5 antes da correção | [Vídeo](rose-antes.mp4) | [Vídeo](buburosto-antes.mp4) |
| 1.3.5.1 após a correção | [Vídeo](rose-depois.mp4) | [Vídeo](buburosto-depois.mp4) |
| Capturas nas mesmas fases | [Comparação](rose-queda-e-tecido.jpg) | [Comparação](buburosto-queda-e-tecido.jpg) |

## Cobertura e limites

- **Desktop Linux**. 50 scripts de regressão passaram em modo headless, além dos ensaios de queda, integridade têxtil e isolamento de segmento nos dois perfis. Os 19 ensaios que exercitam o corpo e a cena principal passaram novamente após a reconciliação do piso. A suíte cobre marcha, apoio unilateral, combinação de ações, posturas personalizadas, repouso, colisões, ciclo de vida e dez trocas de personagem. A bancada herdada mediu pico de penetração da caixa do pé de 20,9 mm, também presente na base. Nos ensaios de queda, o limitador local registrou ocorrências de velocidade excepcional. A injeção controlada de 150 rad/s em um antebraço também acionou o diagnóstico local nas duas personagens. A pega seguinte, a soltura e o catálogo continuaram funcionais. Os registros foram preservados para comparação.
- **Desktop gráfico e touchscreen emulado**. Cinco scripts passaram em X11. Entrada, câmera, interface, encaixe do figurino e renderização de tecido foram exercitados. Os testes de dois contatos injetam eventos `InputEventScreenTouch` e `InputEventScreenDrag` com índices distintos na cena principal. Os vídeos são capturas do renderizador desktop a 15 quadros por segundo de tempo do jogo.
- **Android físico**. Nesta edição não houve aparelho conectado. FPS, temperatura, comportamento do driver, precisão do toque capacitivo e resistência a travamentos no telefone continuam sem medição. O teste em aparelho está pendente para homologação móvel. O tutorial explica como produzir o CSV da própria sessão.

[Verificação do pacote e do GLB autônomo](pacote-extraido.txt) · [CSV do medidor no Linux](medidor-desktop.csv) · [Resultados individuais da suíte](regressao.txt) · [Tutorial e medição em aparelho](../REFINAMENTO_1_3_5_1.md)

## Reproduzir

1. Importe com `godot --headless --path . --import`. Use diretórios separados de dados de usuário para cada versão, perfil e repetição.
2. Rode `godot --headless --fixed-fps 120 -s res://tests/fall_cycle_test.gd -- rose 20` e `godot --headless --fixed-fps 120 -s res://tests/loose_integrity_test.gd -- rose`. Repita com `buburosto`. O aviso de partícula inválida e o aviso de referência deslocada fazem parte das injeções de falha identificadas nesses ensaios.
3. Para 15 minutos em tempo real, use `godot --headless --max-fps 60 -s res://tools/stability_session.gd -- rose`. Para a gravação, crie uma pasta vazia e execute com janela gráfica `godot --fixed-fps 15 -s res://tools/fall_recording.gd -- rose /caminho/quadros 1.3.5.1`. Repita com a segunda personagem. Codifique a sequência JPG em H.264 a 15 fps. O segundo segmento do vídeo abre uma nova cena para o ensaio de tecido.
4. Para medir o custo com janela gráfica, execute `godot --disable-vsync -s res://tools/frame_cost.gd -- rose`, sem FPS fixo. Para a contagem opcional de alocações em glibc, compile `contar_alocacoes_linux.c` com `cc -std=c11 -O2 -shared -fPIC -o /tmp/rose-alocacoes.so contar_alocacoes_linux.c`. Aponte `LD_PRELOAD` para essa biblioteca e `ROSE_ALLOC_FILE` para um novo arquivo em uma pasta privada gravável. Use a mesma instrumentação nas duas versões.
