# ROSE · checkpoint

Publicado não é aprovado. A 1.4.10 está na release e ainda não foi aceita no Galaxy S25.

Estado aqui. Direção de produto em [GUIDELINE.md](GUIDELINE.md). Sistemas em [ARCHITECTURE.md](ARCHITECTURE.md). Como medir em [VALIDATION.md](VALIDATION.md). O que não repetir em [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md). Entrada do agente em [AGENTS.md](AGENTS.md).

## Publicado agora

| | |
|---|---|
| Versão | 1.4.10 |
| Branch | `rose/final-cloth-contact-integration-1.4.10` |
| Commit | `dc66ecb` |
| Integração do contato | `f9f05b9`, sobre a documentação `fc8f76d` e o jogo da 1.4.9.3 `b0f218c` |
| Pacote | [ROSE_1_4_10_Final_Cloth_Contact.zip](https://github.com/greenspyder/Blender/releases/download/v1.4.10/ROSE_1_4_10_Final_Cloth_Contact.zip) |
| Tamanho | 41.100.221 bytes |
| SHA-256 | `2cfc7e997fb5e2e45126420f090cc6bcf108bdc7d32f996a0ca3163913775212` |
| Capturas e medições | [ROSE_1_4_10_Capturas_e_medicoes.zip](https://github.com/greenspyder/Blender/releases/download/v1.4.10/ROSE_1_4_10_Capturas_e_medicoes.zip), 8.731.865 bytes, SHA-256 `03fbd9b7f267b47218be7b942089dc8a9fdcb8c3191ce41e81635d53794e5c37` |
| Release | [v1.4.10](https://github.com/greenspyder/Blender/releases/tag/v1.4.10) |
| Motor | Godot 4.7.2, `res://gameplay/main.tscn`, BUBUROSTO |

O ZIP tem 265 arquivos e `project.godot` na raiz. Extração, importação e arranque foram conferidos nesta edição, nos dois perfis. Não substitui `v1.4.9`, `v1.4.9.1`, `v1.4.9.2` nem `v1.4.9.3`.

## O que entrou

Contato varrido da blusa e da calça soltas, calibrado por peça, em cima da árvore postural da 1.4.9.3. O Active Body continua o único motor do corpo. Nenhum arquivo do solver têxtil tinha mudado entre `7c42147` e `fc8f76d`. A sonda nova mede a pele desenhada e exige quadro livre na sustentação e na soltura da calça.

Na 1.4.9.3 a sonda observacional fechou sem falha de teste e ainda assim marcou 425/4000 amostras acima de 5 mm e 32/32 quadros no gesto rápido. A sonda detalhada, na mesma cena, falhava sustentação e liberação. Com a integração: 0/7 e 0/11 quadros penetrados nessas duas fases. A blusa ainda corta na queda.

Godot 4.7.2, BUBUROSTO, mesma cena, gesto de tela, relógio de física. Cada par é 1.4.9.3 → 1.4.10. A sonda compara a malha desenhada com triângulos da pele a cada oito ticks.

| Gesto | Amostras >5 mm | Quadros >5 mm /32 | Pico (mm) | Nós >5 mm | Série máxima | Deformação média | Razão P99 | Maior passo (mm) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| lento | 61 → 37 | 23 → 19 | 24,99 → 18,34 | 153 → 155 | 21 → 18 | 2,16% → 2,06% | 1,140 → 1,104 | 40,91 → 40,41 |
| rápido | 425 → 156 | 32 → 10 | 56,34 → 52,62 | 568 → 206 | 32 → 10 | 4,30% → 2,20% | 1,268 → 1,278 | 50,27 → 69,99 |
| queda | 315 → 266 | 32 → 32 | 31,19 → 25,49 | 198 → 238 | 32 → 32 | 2,52% → 2,42% | 1,215 → 1,205 | 48,15 → 51,21 |

Linux, 720 ticks por edição, tempos em ms.

| Métrica | 1.4.9.3 | 1.4.10 |
|---|---:|---:|
| Tick médio | 11,17 | 10,83 |
| Tick P95 | 25,45 | 27,46 |
| Tick P99 | 27,17 | 29,46 |
| Tecido P95 | 23,78 | 25,86 |
| Contato P95 | 17,30 | 19,91 |

Regressões locais registradas no commit de publicação: reprodução da falha antiga passou na candidata, integridade do tecido e contato de corpo inteiro com o piso passaram, catálogo 20/20, remoção nos dois perfis, Cloth Gameplay com zero falhas. O ensaio de catálogo acerta a parte exposta do botão porque outro controle cobre o centro em retrato.

Capturas em GL Compatibility, personagem vestida. No arraste rápido, o quadro 056 da base mostra a coxa através da calça. Na candidata a calça cobre essa região nesse quadro e se separa das pernas no 144. A restauração mostra a peça vestida de novo. Logs: [run 46973649867](https://github.com/greenspyder/Blender/actions/runs/46973649867). Sequências: [run 46974621839](https://github.com/greenspyder/Blender/actions/runs/46974621839).

## O que não foi aprovado

Não há execução no Galaxy S25. O tick e o contato medidos são do runner Linux. A calça ainda atravessa no arraste rápido, pico acima de 50 mm, e o maior passo subiu para 69,99 mm. Na queda da blusa, os 32 quadros amostrados ainda têm alguma penetração.

A postura e a câmera da 1.4.9.3 não foram revalidadas aqui. Continuam abertas: cadeira, superfície e de bruços sem prova de aparelho, de bruços sem quadril no ar, em pé inclinada parecida com a frontal aproximada, falha conhecida de `adult_position_test` na câmera traseira. Números e limites: [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md). O relato da 1.4.9.3 está em `fc8f76d`.

## Pacotes intocáveis

| Release | Arquivo | Bytes | SHA-256 | Commit |
|---|---|---|---|---|
| v1.4.9 | vitalidade, mesmo nome de arquivo da 1.4.9.1 | 41.079.979 | `1c6b39b7fc3a3172285243851f2e0c583f18986fecf2d861b71e68b37053db49` | `7c42147` |
| v1.4.9.1 | `ROSE_1_4_9_Character_Quality.zip` | 41.088.856 | `4ab19d40cd6409732890d72554a67f3a1f707e46743030954c6520cfca715c97` | `c466d39` |
| v1.4.9.2 | `ROSE_1_4_9_2_Stability_Hotfix.zip` | 41.091.880 | `8bad54e4b6405862c7f749caddc68f8f7308719b826dd62b5e538287983cfe2d` | `afb4f41` |
| v1.4.9.3 | `ROSE_1_4_9_3_Postural_Experience.zip` | 41.094.889 | `1674b7aeeee1af2e7dca2d3e603d2c9e7730a7fda0c05ec0541011e64e93f2a9` | `d848ab9` |
| v1.4.10 | `ROSE_1_4_10_Final_Cloth_Contact.zip` | 41.100.221 | `2cfc7e997fb5e2e45126420f090cc6bcf108bdc7d32f996a0ca3163913775212` | `dc66ecb` |

A `v1.4.9.2` chegou a apontar para `361eeab`. Esse ZIP foi trocado pelo de `afb4f41`. Não republicar o antigo.

## Próxima etapa

O usuário no Galaxy S25, com o ZIP da 1.4.10. Sem antecipar o defeito que ele encontrar. O contato residual da calça e da queda da blusa continua medido e não resolvido.

## Branch de trabalho · `rose/piece-initial-entry-1.4.10`

Alteração incremental sobre `rose/final-cloth-contact-integration-1.4.10` (`91d837b`), sem geração de pacote/release e sem execução no Android (Galaxy S25).

- Estado inicial da peça: usa a malha exportada de `Dih.blend11.blend` (`assets/dih.glb`, com textura procedural assada e escala ajustada para caber na cavidade oral da BUBUROSTO: glande ~2,46 cm × 2,26 cm, comprimento 0,255 m); começa fora do volume alvo (`gap` 0,055 m na `oral` e `push` 0,075–0,090 m nas demais posições de estação), alinhada e apontando na direção da cavidade oral ou genital conforme a pose.
- Oral e bloqueio de região ocular/nasal: `_mouth_point` mede o centro real entre lábio superior e inferior (corrigindo o desvio que puxava o alvo para o filtrum/nariz), `_place_attached` alinha o eixo da peça diretamente ao plano labial sem inclinar para os olhos (`rest_basis` de 38,5° removida no encaixe oral), `height`/`shift` das câmeras `oral` e `low_front` ajustados, e `_oral_box_ok` impede contato e ganho de satisfação quando o `tip` sobe para nariz/olhos.
- Inserção dinâmica: arraste manual do jogador ao longo do eixo de profundidade (`ATTACHED`, `DETACHED` e `PRESENTED`, sem salto ao agarrar peça solta) ou inserção automática pela personagem (autonomia após `AUTO_DELAY` de 0,45 s com a pose assentada, ou ação cíclica ativa no compositor como `flex`/`squat`/`sway`).
- Trava de satisfação: `_real_contact` exige entrada efetiva dentro do volume alvo (`zone.depth >= ORAL_ENTRY` na oral e dentro de `_oral_box_ok`, `zone.depth >= VAGINAL_ENTRY` e `< VAGINAL_DEPTH_MAX` na vaginal), bloqueando progresso no ar antes da entrada, na região dos olhos ou durante a transição de pose.
- Medição headless Windows (Godot 4.7.2 estável, BUBUROSTO): `tests/piece_initial_entry_test.gd` (0 falhas, incluindo geometria `dih.glb` e bloqueio ocular), `tests/adult_present_test.gd` (0 falhas), `tests/adult_underdesk_test.gd` (0 falhas), `tests/adult_oral_climax_test.gd` (0 falhas), `tests/presentation_position_test.gd` (0 falhas), `tests/stability_hotfix_test.gd` (0 falhas) e `tests/stability_observation_test.gd` (0 falhas). `tests/adult_position_test.gd` fechou com 1 falha conhecida pré-existente (`a câmera fica atrás das nádegas`, conforme [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md)).
- Não validado no Android (Galaxy S25). Nenhuma alteração no solver `cloth/xpbd.gd`, nos colisores de segmento ou na estrutura do Active Body.
