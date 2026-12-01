# ROSE 1.3.5.1.4 · Mobile Physics Stabilization

Base `1ab4ec7bdd707abdcce3f68da570a73e640d3625`. Branch `rose/mobile-physics-stabilization-1.3.5.1.4`. Esta edição trata o relato de abertura da perna em postura horizontal e os picos de processamento durante o arraste do vestuário.

## Posturas horizontais

O teste da 1.3.5.1.3 exercitava a pega no tórax após sentar. O teste desta edição arrasta a perna na cena principal e mede o afastamento real dos pés. Na base, o Floor Pose voltava a escrever a referência a cada tick, enquanto a memória global aguardava RMS baixo e esforço abaixo do limite. A perna retornava para perto da abertura original antes de estabilizar a memória.

Ao soltar no chão, a referência postural guarda os ângulos locais da perna manipulada e os devolve continuamente ao Active Ragdoll, com transição gradual e condicionada aos contatos físicos. A autoridade muscular, os limites articulares e o Floor Pose do tronco continuam no mesmo controlador. A captura global durante espera ociosa foi removida.

| Personagem | Postura | Abertura sob arraste, mm | Abertura 2 s após soltar, mm | Maior passo do pé após soltar, mm |
|---|---|---:|---:|---:|
| rose | De costas | 316,8 | -2,9 → 382,4 | 9,3 → 5,4 |
| rose | De bruços | 277,8 | 29,0 → 314,5 | 4,8 → 3,6 |
| buburosto | De costas | 371,8 | 17,1 → 404,5 | 10,4 → 7,6 |
| buburosto | De bruços | 243,9 | 31,6 → 241,8 | 5,9 → 4,6 |

[Reprodução da base no Godot](https://github.com/greenspyder/Blender/actions/runs/46642612617) · [Correção postural e ensaio](https://github.com/greenspyder/Blender/actions/runs/46642892054)

## Vestuário e desempenho

O desprendimento executava a construção da malha solta e reconstruía o vestuário vestido no mesmo evento de toque. A preparação do vestuário recalculava vértices deformados por face, refazia as superfícies registradas e procurava vizinhos na grade inteira. A fase estreita chamava o teste volumétrico em muitas combinações que já podiam ser descartadas geometricamente.

O controlador reutiliza as malhas de autoria e as superfícies registradas por conjunto. O cálculo das áreas avalia cada vértice deformado uma vez por montagem. As cápsulas conservam os transforms dos dois ticks anteriores. Caixas mundiais descartam contatos discretos impossíveis antes da fase estreita, preservando a varredura contínua. A separação por células usa um buffer de encadeamento reutilizável. A última passagem do solver redistribui as correções de contato antes de resolver novamente o chão. A configuração conserva as quantidades de partículas, volumes, iterações e substeps do ensaio.

Seis gestos e restaurações por personagem, 720 ticks amostrados por edição e personagem, no mesmo executor Linux, com rastreamento de entrada headless.

| Personagem | Desprendimento máximo, ms | P95 do tick, ms | P95 do tecido, ms/tick | P95 da colisão, ms | P95 do ragdoll, ms | Maior passo de partícula, mm |
|---|---:|---:|---:|---:|---:|---:|
| rose | 243,49 → 101,00 | 26,25 → 23,43 | 25,06 → 22,23 | 15,99 → 13,61 | 0,70 → 0,77 | 59,19 → 59,71 |
| buburosto | 254,56 → 99,51 | 44,77 → 36,16 | 43,63 → 35,07 | 31,82 → 24,95 | 0,87 → 0,80 | 98,59 → 96,40 |

A candidata registrou P95 de 1,57 ms para atualizar volumes na Rosé e 2,48 ms na BUBUROSTO. O tecido vestido registrou 3,30 e 2,17 ms, respectivamente. Neste ensaio, as maiores peças soltas usaram 114 e 196 partículas, 504 e 804 restrições de distância e 238 e 379 tetraedros, os mesmos máximos da base. As leituras de memória estática antes e após seis gestos subiram aproximadamente 1,32 MB na Rosé e 1,42 MB na BUBUROSTO na candidata. As leituras representam a memória alocada nesses instantes.

| Personagem | Cenário | Amostras com penetração >5 mm | Profundidade máxima, mm | Tempo médio da física de tecido, ms/tick | Pior P99 de alongamento |
|---|---|---:|---:|---:|---:|
| rose | lento | 394 → 385 | 92,3 → 91,3 | 12,69 → 9,72 | 1,10 → 1,16 |
| rose | rápido | 270 → 172 | 35,0 → 35,6 | 13,91 → 10,56 | 1,11 → 1,15 |
| rose | queda | 378 → 392 | 77,3 → 87,9 | 12,38 → 9,76 | 1,54 → 1,64 |
| buburosto | lento | 97 → 119 | 24,3 → 27,6 | 13,15 → 9,52 | 1,14 → 1,21 |
| buburosto | rápido | 145 → 128 | 62,1 → 63,9 | 17,28 → 11,90 | 1,23 → 1,25 |
| buburosto | queda | 93 → 77 | 45,2 → 45,4 | 10,43 → 7,68 | 1,26 → 1,29 |

O P99 de alongamento é a razão do comprimento da aresta pelo comprimento inicial. O tempo médio da física na sonda de colisão tem medições por executor Linux. A tabela de P95 do tick usa o ensaio pareado separado. A comparação histórica de 8,96 ms por tick da 1.3.5.1.3 foi obtida em outro host.

[Ensaios de colisão e geometria](https://github.com/greenspyder/Blender/actions/runs/46643792018) · [Perfil pareado, distribuição e regressão](https://github.com/greenspyder/Blender/actions/runs/46644279345)

No ensaio gráfico separado, durante seis segundos de arraste e soltura com Mesa llvmpipe, o contador de `malloc`, `calloc` e `realloc` do processo mediu **14.648 → 9.739 chamadas por quadro** na Rosé e **10.731 → 8.327** na BUBUROSTO. O contador inclui o renderizador e a física e cobre as chamadas interceptadas na libc do Linux. [Contagem de alocações no mesmo executor](https://github.com/greenspyder/Blender/actions/runs/46645105125)

## Validação final

O Godot 4.7.2 aprovou **63/63 execuções da regressão completa** e **160/160 verificações de scripts** no Linux. A suíte preservou os testes existentes e incluiu a prova horizontal. Passaram os testes de integridade do tecido, colisão, toque emulado, vinte remoções e restaurações por personagem, dez trocas de personagem, reinicialização e a sessão prolongada de 90 s físicos por personagem. A suíte completa foi executada uma vez nesta revisão. O limite de execução do processo no runner foi ajustado para 240 s por teste, com os critérios físicos dos testes preservados.

Os vídeos foram capturados no viewport do Godot em Linux. Cada gravação contém 232 quadros com toque emulado, arraste, soltura, restauração pelo catálogo e transições na cena principal.

## Distribuição

[Baixar ROSE_1_3_5_1_4_Mobile_Physics_Stabilization.zip](https://github.com/greenspyder/Blender/actions/runs/46644279345/artifacts/15486143959)

O pacote foi gerado do commit `7aafc41d8e8489e6e3302921b28be464da490201`. O Godot 4.7.2 importou o projeto extraído do zero e iniciou Rosé e BUBUROSTO com o catálogo e a memória postural ativos. CRC, nomes únicos e bytes extraídos foram conferidos em 223 entradas. O tamanho é **40.444.241 bytes**. SHA-256 conferido no arquivo e no artefato publicado:

`55984bd70b50d897400f5a84421797a9b773dcf0680513c106f67125cf52d45a`

Abra o `project.godot` na raiz. O ZIP contém os modelos, recursos e scripts de jogo. As evidências e ferramentas ficam no repositório e nos artefatos dos ensaios.

[Vídeo da Rosé](https://github.com/greenspyder/Blender/actions/runs/46644379461/artifacts/15486149094) · [Vídeo da BUBUROSTO](https://github.com/greenspyder/Blender/actions/runs/46644379461/artifacts/15486312978)

## Limitações de aprovação

- A penetração residual continua. O máximo no arraste rápido da calça da BUBUROSTO foi **63,9 mm**. A contagem de entradas caiu de 24 para 22 nesse cenário, e a profundidade máxima passou de 62,1 para 63,9 mm. Em alguns cenários o pior alongamento P99 subiu ligeiramente.
- A latência de desprendimento e o P95 do tick caíram. O P95 ainda excedeu 16,67 ms no ensaio Linux. FPS e a percepção de travamento em Android dependem de teste em aparelho.
- A validação em dispositivo Android físico permanece pendente.

## Commits da edição

- `2192331` e `37a83c5` registram as reproduções da base no Godot.
- `349b5d9` corrige a referência postural regional.
- `6b28de3` reutiliza os dados têxteis e revê a ordem de resolução.
- `8c537ab` limita a fase estreita e ajusta a redistribuição das correções.
- `7aafc41` gera a distribuição e executa os ensaios.
- `3717bca` e `abbf603` registram os ensaios gráficos e o perfil de alocação.
