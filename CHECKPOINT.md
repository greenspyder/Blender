# ROSE 1.4.10 · Final Cloth Contact Integration

A 1.4.9.3 recebeu avaliação insatisfatória no Android. A base desta integração é fc8f76d, que acrescenta somente documentação ao tag v1.4.9.3 (d848ab9). O commit de jogo b0f218c, o tag e essa ponta têm a mesma subárvore DynamicInteraction/game, 97a567a70bd1b0bff4ef6f2d53a3c29bfe809dcd.

Recuperação da investigação. A ponta publicada da 1.4.9.1 experimental é 1695463, sobre 7c42147. Os arquivos locais preservavam a seleção do contato conforme a flexão na retirada, o descarte antecipado de planos e a correção do ponto de toque no ensaio de catálogo. O ensaio local de integridade já passava nessa revisão. A branch 1.3.5.2.1 ficou em e0337c03. A correção concentrada na borda do tecido reduziu os quadros penetrados, mas chegou a 1,85× no P99 da blusa. A difusão pelos vizinhos ainda deixava a calça penetrada durante toda a sustentação. A integração reaproveita o contato convexo calibrado por peça.

As alterações paralelas em pose, Vitality e câmera mudam a geometria apresentada e o enquadramento. Nenhum arquivo do solver têxtil divergiu entre 7c42147 e fc8f76d. Os testes antigos mediam frequência agregada contra versões anteriores ou cobriam apenas a integridade após soltar. A nova sonda mede a pele apresentada e exige pelo menos um quadro livre em cada fase de sustentação e soltura da calça no arraste rápido. Exercita também um segundo toque durante a pega. Na 1.4.9.3 a sonda observacional terminou sem falhas, apesar de 425/4000 amostras acima de 5 mm e 32/32 quadros afetados no gesto rápido.

## Integração seletiva

O XPBD usa os extremos medidos na pele apresentada para ajustar planos convexos no referencial do osso. O segmento varrido entre as poses anterior e atual resolve a componente normal. As restrições existentes distribuem a resposta pelos pesos baricêntricos. A blusa usa treze direções. Na calça, a flexão dos joelhos na retirada seleciona nove direções para a dobra fechada ou treze para a perna estendida. Essa escolha permanece estável durante a manipulação. Os recursos das peças habilitam a calibração. O Active Body continua sendo o único controlador motor.

Na cena da 1.4.9.3 a sonda detalhada falhou nas fases de sustentação e liberação da calça. Com a integração, registrou 0/7 e 0/11 quadros penetrados nessas fases, respectivamente. A blusa ainda apresentou clipping durante a queda. A regressão de integridade passou, inclusive a injeção deliberada de uma partícula inválida. O ensaio de catálogo toca a parte exposta do botão porque outro controle cobre seu centro em retrato.

## Validação comparativa

Godot 4.7.2, BUBUROSTO, mesma cena principal, gesto de tela e relógio de física. Cada par mostra 1.4.9.3 → 1.4.10. A sonda verifica a posição desenhada contra triângulos da pele a cada oito ticks. A coluna de nós conta ocorrências repetidas no reticulado ao longo do tempo.

| Gesto | Amostras visuais >5 mm | Quadros >5 mm /32 | Pico (mm) | Nós >5 mm | Série consecutiva máxima | Deformação absoluta média | Razão P99 | Maior passo (mm) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| lento | 61 → 37 | 23 → 19 | 24,99 → 18,34 | 153 → 155 | 21 → 18 | 2,16% → 2,06% | 1,140 → 1,104 | 40,91 → 40,41 |
| rápido | 425 → 156 | 32 → 10 | 56,34 → 52,62 | 568 → 206 | 32 → 10 | 4,30% → 2,20% | 1,268 → 1,278 | 50,27 → 69,99 |
| queda | 315 → 266 | 32 → 32 | 31,19 → 25,49 | 198 → 238 | 32 → 32 | 2,52% → 2,42% | 1,215 → 1,205 | 48,15 → 51,21 |

Perfil pareado em Linux, 720 ticks por edição. Tempos em ms.

| Métrica | Base | Integração |
|---|---:|---:|
| Tick médio | 11,17 | 10,83 |
| Tick P95 | 25,45 | 27,46 |
| Tick P99 | 27,17 | 29,46 |
| Tecido P95 | 23,78 | 25,86 |
| Contato P95 | 17,30 | 19,91 |

A calça ainda atravessa a pele durante parte do arraste, com pico superior a 50 mm. O maior passo medido da calça subiu de 50,27 para 69,99 mm. Na queda da blusa, todos os quadros amostrados ainda contêm alguma penetração. O tempo do runner e o contato amostrado deixam a resposta no Galaxy S25 pendente. As avaliações postural e de câmera da 1.4.9.3 continuam abertas.

Regressões locais: teste que reproduzia a falha passou na candidata, integridade de tecido e contato de corpo inteiro com o piso passaram, catálogo completou 20/20 restaurações por toque, remoção passou nos dois perfis e Cloth Gameplay terminou com zero falhas. Capturas em GL Compatibility, com a personagem vestida, incluem repouso, sequência do arraste, sustentação, soltura e restauração. [Capturas e logs pareados](https://github.com/greenspyder/Blender/actions/runs/46973649867)

O primeiro enquadramento de gameplay encobriu a roupa. Uma câmera de diagnóstico em viewport separado acompanha pelve e tórax na mesma cena. Na sequência rápida, o quadro 056 da base mostra a coxa exposta através da calça. Na candidata, a calça cobre essa região nesse quadro e se separa das pernas no quadro 144. O quadro de restauração volta a mostrar a peça vestida. [Sequências renderizadas](https://github.com/greenspyder/Blender/actions/runs/46974621839)

ZIP determinístico com 265 arquivos, 41.100.221 bytes e project.godot na raiz. CRC, separadores, extração, importação limpa e inicialização nos dois perfis conferidos. SHA-256 `2cfc7e997fb5e2e45126420f090cc6bcf108bdc7d32f996a0ca3163913775212`.

## Histórico · checkpoint mestre da 1.4.9.3

Estado de publicação em 2026-12-02. Implementação publicada não é experiência aprovada. A 1.4.9.3 ainda aguarda o usuário no Android (Galaxy S25).

Documento de estado. Arquitetura em [ARCHITECTURE.md](ARCHITECTURE.md). Dívida em [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md). Conduta do agente em [AGENTS.md](AGENTS.md). Direção em [ROADMAP.md](ROADMAP.md). Guias `GUIA_*`, `CHECKPOINT_1_3_*` e `TUTORIAL_ANDROID.md` são históricos e podem descrever comportamento substituído.

## Publicado agora

| | |
|---|---|
| Versão | 1.4.9.3 |
| Branch | `rose/postural-experience-refinement-1.4.9.3` |
| Commit da entrega | `d848ab9` |
| Árvore de jogo | `b0f218c` |
| Base | `afb4f41` (1.4.9.2 publicada). Não usar `361eeab`: aquele pacote não tem a volta imediata da câmera. |
| Pacote | [ROSE_1_4_9_3_Postural_Experience.zip](https://github.com/greenspyder/Blender/releases/download/v1.4.9.3/ROSE_1_4_9_3_Postural_Experience.zip) |
| Tamanho | 41.094.889 bytes |
| SHA-256 | `1674b7aeeee1af2e7dca2d3e603d2c9e7730a7fda0c05ec0541011e64e93f2a9` |
| Release | [v1.4.9.3](https://github.com/greenspyder/Blender/releases/tag/v1.4.9.3) |
| Motor | Godot 4.7.2, cena `res://gameplay/main.tscn` |
| Personagem | BUBUROSTO. Rosé permanece no catálogo e está fora do escopo 1.4.9.x. |

`project.godot` ainda declara `config/version` 1.4.0. O número de produto é o da release, não esse campo.

## O que a 1.4.9.3 faz

Seis apresentações já existentes, sem posição nova. Cada uma pede uma base do compositor que o corpo consegue sustentar. A camada adulta não levanta a pelve.

| Posição | Base | Apoio medido no Godot, sem dispositivo |
|---|---|---|
| Cadeira inclinada | Sentada (1) | coxas no banco, pés no chão, pelve cerca de 0,69 m |
| Sobre superfície | Deitada (7) | pelve no chão, cerca de 0,15–0,17 m |
| De bruços | De bruços (8) | antebraços, mãos e pés no chão, pelve cerca de 0,11 m |
| Frontal baixa | Agachada (2) | os dois pés, pelve cerca de 0,68 m |
| Em pé inclinada | Em pé (0) | os dois pés, pelve cerca de 0,92 m |
| Frontal aproximada | Inclinação (3) | pés no chão, pelve cerca de 0,91 m |

A cadeira vinda do chão fica em pé até a pelve passar de 0,75 m e só então senta. A altura final coincide com a sentada direta. Trocar de pose zera afastamento, inclinação, alvo de grip e morphs de peito da pose anterior. A boca das seis apresentações fica em 0. A câmera livre não escreve o corpo: a volta do olhar é imediata, a estação fica presa e a altura em pé não sobe com a lente.

O botão Adulto permanece. É o único interruptor em execução: esconde a peça e limpa o estado sexual. Não há outra trava de idade.

Preservado e não reaberto nesta edição: fundação facial `d8c1236` (`Mouth_Open01` com mandíbula, dentes, língua e cavidade), Vitality só na BUBUROSTO fora de posição, contato, agarre, clímax e peça, olhar do olho composto sobre o osso importado, hair11, oral e traseira.

## Sistemas presentes

Active Body (ragdoll motorizado), compositor postural, referência dinâmica, memória postural, câmera de estação e olhar livre, jogador em primeira pessoa separado do corpo, interação adulta e posições, Vitality, morphs faciais, vestuário XPBD, catálogo BUBUROSTO/Rosé, toque. Mapa de arquivos e ordem de atualização: [ARCHITECTURE.md](ARCHITECTURE.md).

## Validação automatizada e validação real

Godot 4.7.2 headless, Linux, cena principal, sem Galaxy S25:

- `postural_fidelity_test` 0. Seis poses e as trinta trocas na mesma cena. Cadeira volta ao banco. Superfície e de bruços voltam ao chão, diferença de altura abaixo de 12 cm.
- `presentation_position_test` 0. Vãos de 0,032 a 0,076.
- `stability_hotfix_test` 0. Pelve livre 8 mm, altura em pé 1,776, boca 0 nas seis. Depois de assentar, vinte ciclos na frontal aproximada movem a pelve 45 mm e a cabeça 48 mm.
- `observation_test` 0.
- Importação limpa do ZIP: `queda_labio_mm -15.8`, `verts_boca 435`. `Malformed message!` no adaptador de debug é inofensivo.
- Capturas em `captures/1.4.9.3`, llvmpipe, vestuário externo oculto (blusa e calça). Não são o aparelho.

Não aprovado no Android. A 1.4.9.2 foi reprovada no uso real por postura (cadeira, superfície, de bruços). A 1.4.9.3 corrige isso na simulação e nas capturas de editor. Só o usuário no Galaxy S25 pode aprovar a experiência.

`adult_position_test` não foi reaberto. A falha conhecida da câmera atrás das nádegas continua (olho em z cerca de −0,65). A oral, na edição anterior, abria a boca a cerca de 0,76 com a ponta nos lábios. `vitality_test` passou com o aviso antigo de stub fora da árvore.

## Limitações que permanecem

De bruços não suspende o quadril: subir a pelve tira o apoio. Sobre superfície é o chão; não há mesa. Em pé inclinada e frontal aproximada continuam parecidas porque o motor não alcança a flexão pedida. A deitada e o de bruços sobem só durante a transição, para soltar os pés, e terminam no chão. Detalhe e hipóteses: [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md).

## Pacotes que não podem ser substituídos

| Release | Arquivo | Bytes | SHA-256 | Commit |
|---|---|---|---|---|
| v1.4.9 | pacote de vitalidade, mesmo nome de arquivo da 1.4.9.1 | 41.079.979 | `1c6b39b7fc3a3172285243851f2e0c583f18986fecf2d861b71e68b37053db49` | `7c42147` |
| v1.4.9.1 | `ROSE_1_4_9_Character_Quality.zip` | 41.088.856 | `4ab19d40cd6409732890d72554a67f3a1f707e46743030954c6520cfca715c97` | `c466d39`, jogo `297e321` |
| v1.4.9.2 | `ROSE_1_4_9_2_Stability_Hotfix.zip` | 41.091.880 | `8bad54e4b6405862c7f749caddc68f8f7308719b826dd62b5e538287983cfe2d` | `afb4f41`, jogo `0c284f3` |
| v1.4.9.3 | `ROSE_1_4_9_3_Postural_Experience.zip` | 41.094.889 | `1674b7aeeee1af2e7dca2d3e603d2c9e7730a7fda0c05ec0541011e64e93f2a9` | `d848ab9`, jogo `b0f218c` |

A release `v1.4.9.2` chegou a apontar para `361eeab` com outro ZIP. Esse arquivo foi substituído pelo de `afb4f41`. Não republicar o antigo. O relato longo das edições 1.4.9 a 1.4.9.2 está no histórico deste arquivo até `d848ab9`.

## Investigação interrompida

Colisão do vestuário na branch remota `rose/final-cloth-contact-integration-1.4.9.1`, ponta `1695463` (`Fit swept loose-cloth contact to BUBUROSTO skin witnesses`), acima de `7c42147`. Dois commits publicados. Não há merge na 1.4.9.2 nem na 1.4.9.3. Não tratar trabalho local não publicado dessa sessão como disponível. A retomada é na sessão original do Codex.

## Próximo

Validação da 1.4.9.3 no Android pelo usuário. Depois, correções que essa validação pedir, retomada seletiva do vestuário, e o restante de [ROADMAP.md](ROADMAP.md).
