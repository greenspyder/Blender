# ROSE 1.4.9.3 · postura

Branch `rose/postural-experience-refinement-1.4.9.3`, a partir de `afb4f41` (a 1.4.9.2 publicada). O commit citado no pedido, `361eeab`, não tem a volta imediata da câmera; esta edição não volta para ele. Sem posição nova. BUBUROSTO apenas. Rosé, hair11, a fundação facial e a Vitality não foram reabertos. XPBD, os colisores do corpo, a colisão do vestuário e a estrutura do Active Body não mudaram.

O que quebrava: cadeira, frontal aproximada e superfície pediam a mesma base, a inclinação. O grip que levantava a pelve e puxava o tronco deixava o corpo no ar e o alvo travado no meio do caminho entrava na pose seguinte. O banco existia, mas ficava atrás das coxas ou enterrado quando ela vinha do chão.

O que fica:

| Posição | Base | Apoio medido |
|---|---|---|
| Cadeira inclinada | Sentada | coxas no banco, pés no chão, pelve cerca de 0,69 m |
| Sobre superfície | Deitada | pelve no chão, cerca de 0,15 m, tronco para cima |
| De bruços | De bruços | antebraços, mãos e pés no chão, pelve cerca de 0,11 m |
| Frontal baixa | Agachada | os dois pés, pelve cerca de 0,68 m |
| Em pé inclinada | Em pé | os dois pés, pelve cerca de 0,92 m |
| Frontal aproximada | Inclinação | pés no chão, pelve cerca de 0,91 m |

A cadeira vinda do chão volta a ficar em pé até a pelve passar de 0,75 m e só então senta. A altura final coincide com a sentada direta. Trocar de pose zera o afastamento, a inclinação, o alvo do grip e os morphs de peito da pose anterior. A boca das seis apresentações continua em 0. A câmera livre não escreve o corpo: a volta do olhar é imediata, a estação fica presa e a altura em pé não sobe com a lente.

O botão Adulto permanece. É o único interruptor em execução: esconde a peça e limpa o estado sexual. Não há outra trava de idade por baixo dele. Tirá-lo da tela removeria a proteção, não um controle repetido.

Verificação no Godot 4.7.2, cena principal, sem dispositivo. `postural_fidelity_test` 0: as seis poses e as trinta trocas, na mesma cena, sem reiniciar. A cadeira volta ao banco. Superfície e de bruços voltam ao chão, com diferença de altura abaixo de 12 cm. `presentation_position_test` 0, vãos de 0,032 a 0,076. `stability_hotfix_test` 0: pelve livre 8 mm, altura 1,776, boca 0 nas seis; depois de assentar, vinte ciclos na frontal aproximada movem a pelve 45 mm e a cabeça 48 mm. `observation_test` 0. `adult_position_test` não foi reaberto; a falha antiga da câmera atrás das nádegas continua (olho em z cerca de −0,65). Capturas em `captures/1.4.9.3`, vestuário neutro, depois de assentar. Sem prova no Android.

## Limites

De bruços não fica com o quadril suspenso. Subir a pelve tira o apoio. A pose estável é de barriga no chão, com pés e antebraços apoiados; o quadril fica pouco acima do peito. Sobre superfície é o próprio chão. Não foi adicionada uma mesa. Em pé inclinada e frontal aproximada continuam parecidas: a referência pede mais flexão na inclinada, e o motor do Active Body não chega nesse ângulo. Não foi mascarado com a câmera. A deitada e o de bruços sobem um pouco só durante a transição, para soltar os pés, e terminam no chão.

## Pacote

`ROSE_1_4_9_3_Postural_Experience.zip`, pelo `package_integration.py --positions`, árvore de jogo de `b0f218c`. 41.094.889 bytes, SHA-256 `1674b7aeeee1af2e7dca2d3e603d2c9e7730a7fda0c05ec0541011e64e93f2a9`. Não substitui `v1.4.9`, `v1.4.9.1` nem `v1.4.9.2`.

---

# ROSE 1.4.9.2 · estabilidade

Branch `rose/stability-hotfix-1.4.9.2`. A 1.4.9.1 (`c466d39`) foi reprovada no uso real. Sem funcionalidade nova. Referência estável `7c42147`. Sem merge da investigação de colisão do vestuário. XPBD, colisores e a estrutura do Active Body não mudaram.

O que quebrava: Soltar olhar, repetido, gravava o passeio por cima do quadro. A volta de 0,45 s deixava `detached` preso, então o comando seguinte não restaurava e a estação ia atrás do jogador. A altura em pé subia com a lente. Nas apresentações o `apply_grip` somava o mesmo deslocamento a cada quadro e o corpo caminhava. A boca abria porque a pose herdava a oral.

O que fica: voltar ao quadro é imediato. A câmera livre não escreve o corpo. A peça fica na lente da estação enquanto o olhar está solto. A altura em pé só muda no `adopt`. O viés da apresentação espera 0,45 s e trava o alvo no mundo, ainda só por `apply_grip`. A respiração e a vitalidade pausam com o olhar solto; o olho volta ao repouso. `Mouth_Open01` fica em 0 nas seis apresentações. A fórmula da barra não mudou e ela só corre quando a peça se move. Oral e traseira continuam. A fundação facial não foi reaberta. O olhar do olho continua compondo o osso importado, que não é segmento do Active Body.

Verificação no Godot 4.7.2, cena principal, sem dispositivo. `observation_test` 0. `stability_observation_test` 0. `stability_hotfix_test` 0: pelve livre 8 mm, altura 1,776, boca 0 nas seis bases; depois da pose assentar, vinte ciclos na frontal aproximada movem a pelve 12 mm e a cabeça 35 mm. `presentation_position_test` 0 (vãos de 0,033 a 0,113). `vitality_test` 0, com o aviso antigo do stub fora da árvore. `adult_position_test` manteve a única falha conhecida, a câmera atrás das nádegas (olho em z −0,65); a oral abre a boca a 0,76 com a ponta nos lábios. Capturas em `captures/1.4.9.2/antes` (`7c42147`) e `captures/1.4.9.2/corrigido`. No corrigido a boca neutra fica em 0,031, as apresentações em 0, o olhar solto deriva 5 mm e oito ciclos fecham em 8 mm. Sem prova no Android.

Pacote `ROSE_1_4_9_2_Stability_Hotfix.zip`, pelo `package_integration.py --positions`, árvore de jogo de `0c284f3`. 41.091.880 bytes, SHA-256 `8bad54e4b6405862c7f749caddc68f8f7308719b826dd62b5e538287983cfe2d`. Não substitui `v1.4.9` nem `v1.4.9.1`. A release `v1.4.9.2` publicada em `361eeab` era o pacote anterior, sem a volta imediata e sem o alvo travado; não usar aquele arquivo.

---

# ROSE 1.4.9 · posições de apresentação corporal

Branch `rose/buburosto-character-quality-1.4.9`. As seis posições entram no seletor que já existia, em [sex_positions.gd](DynamicInteraction/game/gameplay/sex_positions.gd). A oral e a traseira continuam como estavam. A barra de satisfação e as partículas não mudaram de fórmula.

Cada uma escolhe uma base do compositor, uma estação de câmera e a zona onde a peça nasce. O ajuste fino é `apply_grip` e morph. Nenhum osso é escrito por essa camada.

| Posição | Base | Zona | Câmera |
|---|---|---|---|
| Cadeira inclinada | Inclinação | pelve posterior | atrás e acima; quadril sobe, pernas abrem, cabeça olha para trás |
| De bruços elevada | De bruços | pelve | atrás e baixa; quadril sobe, mãos nas nádegas |
| Frontal aproximada | Inclinação | centro do tórax | frontal baixa, olhando para cima; olhar na lente |
| Frontal baixa | Agachada | boca | frontal, um pouco acima; mãos junto da peça |
| Em pé inclinada | Em pé | pelve posterior | atrás, altura média; tronco puxado para a frente |
| Sobre superfície | Inclinação | centro do tórax | frontal, média-baixa; cabeça baixa, mãos à frente |

A zona principal fica mais larga (peito 1,6×, como a boca e a vagina já eram). Soltar e reatar a peça vale em qualquer uma delas. `presentation_position_test` e `adult_position_test`: 0 falhas. Sem prova no Android.

Pacote `ROSE_1_4_9_Character_Quality.zip`, pelo `package_integration.py --positions`, árvore de jogo de `297e321`. 41.088.856 bytes, SHA-256 `4ab19d40cd6409732890d72554a67f3a1f707e46743030954c6520cfca715c97`. A release `v1.4.9` (41.079.979 bytes, `1c6b39b7fc3a3172285243851f2e0c583f18986fecf2d861b71e68b37053db49`) continua a da vitalidade. Esta edição é `v1.4.9.1`.

---

# ROSE 1.4.9 · BUBUROSTO — qualidade do personagem

Branch `rose/buburosto-character-quality-1.4.9`. A fundação facial aprovada em `d8c1236` permanece: morphs esparsos, `Mouth_Open01` com mandíbula, dentes, língua e cavidade. Esta etapa não reabriu essa auditoria. Rosé, hair11, XPBD e a mecânica sexual não foram alterados.

## Expressão e Vitality

[buburosto_vitality.gd](DynamicInteraction/game/gameplay/buburosto_vitality.gd) só corre com a BUBUROSTO fora de posição, contato, agarre, clímax e peça apresentada. Entra depois do humor adulto.

- `Mouth_Smile01` oscila entre cerca de 0,06 e 0,38. É o canal que o adulto já zera no repouso, então a posição recupera a boca sem herdar o sorriso.
- `Brow_Up_L/R` sobem pouco e assimétricas. `Eye_Tired` fica abaixo de 0,06 para a pálpebra não parecer sono.
- A piscada continua no relógio que já existia. Não houve segundo escritor.
- O olhar compõe `EyeBone_L_A01` e `EyeBone_R_A01` sobre a rotação importada. O pose desses ossos não é identidade: substituí-lo jogava o olho para fora da órbita. O desvio máximo é 0,13 rad na horizontal e 0,08 na vertical. Numa posição o osso volta ao repouso. Não é segmento do Active Body.
- A pelve pede um balanço de cerca de 7 mm por `apply_grip`. Some se a ação de olhar da cabeça estiver acima de 0,2, para não brigar com o jogador.

## Materiais

No import da BUBUROSTO, em [refine_buburosto.gd](DynamicInteraction/game/assets/refine_buburosto.gd):

- O rosto saiu de roughness 0,91 para 0,52, com specular 0,42 e um rim curto. O pescoço acompanha essa resposta e a cor `#dcb39e`, mais perto do atlas do queixo. O corpo, que já tinha textura, foi a 0,55 / 0,36.
- A íris provisória foi recentrada: pupila pequena, anel castanho e um ponto de luz. O material do olho ficou mais especular e com emissão baixa (0,08), senão o buraco continuava preto. O vão da pálpebra ainda é estreito; o castanho aparece na borda da pupila, não como um olho grande.

hair11 não foi substituído.

## Capturas

Godot 4.7.2, X11 + llvmpipe, 640×760. Não é o Galaxy S25.

`captures/1.4.9/presence/`: repouso em frente, lado e três quartos; piscada; olhar no fim do curso; corpo em três quartos com o cabelo e a roupa. Folha `sheet_presence.jpg`. A série da boca em `captures/1.4.9/face/` continua a da fundação, não foi refeita.

## Verificação

`vitality_test`: 0 falhas. Repouso aplica sorriso, desvia o olho e pede grip na pelve. Oral, contato e Rosé não recebem isso; o sorriso adulto não é apagado. O import repetiu `queda_labio_mm -15.8` e `verts_boca 435`.

## Limites

O dente segue bloco chanfrado. A língua não sai nos canais de lambida. O olhar é só o osso do olho, poucos graus, para a pupila não sair do vão. O balanço da pelve é curto de propósito. Sem prova no Android. A câmera atrás das nádegas não entrou nesta edição.

## Pacote

Um ZIP, `ROSE_1_4_9_Character_Quality.zip`, pelo `package_integration.py --positions`. 41.079.979 bytes, SHA-256 `1c6b39b7fc3a3172285243851f2e0c583f18986fecf2d861b71e68b37053db49`. O workflow desta branch aponta esse nome e continua disparando só em `rose/adult-gameplay`; a publicação desta edição é a release do commit.

---

# ROSE 1.4.9 · fundação facial aprovada

O texto abaixo é o hotfix de `d8c1236`, preservado. A etapa seguinte não o refez.



O importador dos morphs esparsos continua o mesmo: `restore_morphs` reescreve o `ArrayMesh` a partir do ROMF v2 antes de qualquer correção. A fundação entra depois, em [buburosto_oral.gd](DynamicInteraction/game/assets/buburosto_oral.gd), chamada por [refine_buburosto.gd](DynamicInteraction/game/assets/refine_buburosto.gd).

## Mandíbula

`Mouth_Open01` deixou de ser o delta autoral de 3,8 mm. A 100% o lábio inferior desce 16,4 mm e o superior sobe 4,6 mm: separação de 20,9 mm. O queixo da frente acompanha (cerca de 11 mm), com queda extra só no lábio, para a abertura não ser uma membrana esticada. A costura com o pescoço fica no lugar. `Mouth_A01` conserva o lábio superior autoral e passa a usar a mesma mandíbula embaixo; a separação medida foi 22,2 mm (5,8 / −16,4). Olho, testa e o resto dos canais não foram reescritos.

Não é um osso de maxilar. É um peso contínuo em cima dos vértices que o `Mouth_A01` já marcava como lábio inferior, mais o volume do queixo. Godot 4.7.2, `BLEND_SHAPE_MODE_NORMALIZED`, normais da base preservadas.

## Boca por dentro

A mesma malha do rosto ganhou uma segunda superfície, 435 vértices, peso total em `Bip001_Head`, material opaco com cor de vértice. Não há shader novo.

- Seis dentes superiores presos ao crânio, logo atrás do lábio fechado.
- Seis dentes inferiores com o mesmo deslocamento da mandíbula. Acompanham `Mouth_Open01`, `Mouth_A01` e qualquer outro canal que mova o lábio de referência, na proporção dessa queda.
- Língua no assoalho, com uma fração do movimento da mandíbula, para não furar o lábio nem tapar a fileira de baixo.
- Cavidade: palato, assoalho, paredes e fundo da garganta. No quadro a 100% o interior é esse fundo escuro, não o cinza da cena. Não houve pixel de fundo vazando na janela da boca.

A 0% a boca fechada não mostra a fileira de dentes. A 25% o vão já é escuro. A 100% a ordem na frente é dente superior, garganta, língua e dente inferior.

## Capturas

Mesma cena de antes: sem ragdoll, cabelo e roupa escondidos, 640×760, Godot 4.7.2, X11 + llvmpipe. Não é validação no Galaxy S25.

Trinta quadros refeitos em `captures/1.4.9/face/`: 0, 25, 50, 75 e 100% de `Mouth_Open01` e de `Mouth_A01`, em frente, lado e três quartos. Folhas `sheet_open.jpg` e `sheet_a01.jpg`.

## Limites

Dente é bloco chanfrado, não um arco dental. A língua não sai no `Mouth_Pero01` nem no `Mouth_BigTongue01` — esses canais continuam como estavam. A mandíbula não avança o queixo para a câmera; ela desce e recua pouco, para não abrir fresta no pescoço. Sem prova no Android.

## Fora deste hotfix

Rosé intocada. Mecânica sexual, contato, câmera e tecido intocados neste hotfix. A etapa seguinte está no topo deste arquivo.

---

# ROSE 1.4.9 · diagnóstico anterior

Branch `rose/buburosto-character-quality-1.4.9`. Base `81dcd2a` (`rose/experience-refinement-1.4.8`). O texto abaixo é o diagnóstico que este hotfix fechou. A 1.4.8 permanece estável.

## O que o importador perdia

O GLB guarda os morphs do rosto em accessors esparsos. O Godot 4.7.2 conserva o nome e devolve a malha base no lugar do delta. `restore_morphs` em [refine_buburosto.gd](DynamicInteraction/game/assets/refine_buburosto.gd) reescreve o `ArrayMesh` a partir de `buburosto_face_morphs.bin` e `buburosto_brow_morphs.bin` (formato ROMF v2, ordem do glTF). O vértice do Godot não segue o índice do glTF; o encaixe é pela posição a 0,1 mm. 1078 vértices do rosto e os da sobrancelha casaram, sem sobra. Os pares coincidentes têm o mesmo delta, então o último vértice do par não troca a deformação.

O shape entra em `BLEND_SHAPE_MODE_NORMALIZED`: posição absoluta (base + delta autoral) e normal/tangente copiadas da base. Delta relativo com normal zerada rasgava a testa e as bochechas mesmo com 2 mm de movimento. Não houve escala artificial de vértice.

## O que o modelo realmente abre

| Shape | Vértices não nulos | Pico | Lábios (z>0,05, \|x\|<0,03, y 1,36–1,44) |
|---|---:|---:|---|
| `Mouth_Open01` | 75 | 1,9 mm | +1,9 / −1,9 mm, separação 3,8 mm |
| `Mouth_A01` | 256 | 13,7 mm | +6,0 / −13,1 mm, separação 19,0 mm |
| `Mouth_Smile01` | 163 | 4,8 mm | separação 3,5 mm |
| `Mouth_Smile02` | 270 | 17,8 mm | separação 23,2 mm |
| `Mouth_Fury01` | 258 | 20,6 mm | separação 25,4 mm |
| `Mouth_BigTongue01` | 0 | 0 | alvo vazio no GLB |

`Mouth_Open01` é o canal de maxilar em `rig/buburosto.tres`. A 100% a boca continua fechada: o arquivo original não abre mais que isso. `Mouth_A01` é o “ah” autoral. O jogo ainda não foi religado; mexer no canal alteraria a oral, e isso fica para depois da aprovação.

Não há malha de dentes nem de língua. `ToothBone_D_A01` e `ToothBone_U_A01` existem, filhos da cabeça, com peso zero. A boca aberta é um furo na malha do rosto: o fundo cinza da cena aparece dentro. O perfil quase não muda a silhueta porque o vão é frontal (13 mm para baixo, 4 mm para trás no lábio inferior), não uma dobradiça que avance o queixo.

## Capturas

Cena neutra, sem ragdoll, cabelo e roupa escondidos, 640×760, Godot 4.7.2, X11 + llvmpipe. Não é validação no Galaxy S25.

`diagnostics/buburosto_face.tscn` tem dois sliders: `Mouth_A01` e `Mouth_Open01`.

Trinta quadros em `captures/1.4.9/face/`: 0, 25, 50, 75 e 100% de cada shape, em frente, lado e três quartos. Folhas `sheet_open.jpg` e `sheet_a01.jpg`. A série `Mouth_Open01` é visualmente a cara neutra. A série `Mouth_A01` abre um oval contínuo, sem costura na testa e sem buraco na bochecha.

## Fora deste checkpoint

Rosé intocada. hair11 intocado. Mecânica sexual, XPBD, contato, agachar e soltar olhar intocados. Sem ZIP.

---

# ROSE 1.4.8 · Experience & Camera Independence

Branch `rose/experience-refinement-1.4.8`. Base `949cab4`. A 1.4.7 permanece na branch `rose/adult-gameplay`.

Soltar olhar guarda o quadro e deixa a câmera andar, agachar e girar. A ação autônoma segue com a mesma fase. Voltar ao quadro devolve o enquadramento. A posição Livre continua sendo o que interrompe. Numa estação, a câmera solta não apaga o vão nem o identificador da posição; a peça segue a lente da estação, não o passeio.

Fora de uma posição, o peito respira e a cabeça desvia devagar. Os dois passam por `apply_grip`. Nenhum osso é escrito.

`observation_test` passou. A falha conhecida da câmera atrás das nádegas não foi alterada: o teste mede o eixo Z do esqueleto e a estação traseira ainda usa o eixo da pelve, que muda na inclinação. Sem validação no Android.

---

# ROSE 1.4.7 · Under-Desk Oral

Branch `rose/adult-gameplay`. Base `c9a081c`. A 1.4.6 permanece intacta como histórico, e os dois pacotes dela viram um só a partir daqui.

## Introdução e boca

A 1.4.6 deixava o tip parado cinco centímetros à frente dos lábios: a boca abria sozinha, mas nada entrava e a barra subia com a peça no ar. Agora o tip chega à entrada (`gap` de 22 mm) e é levado para dentro pela própria posição, com avanço de até 50 mm e vaivém de 12 mm a 0,33 Hz. A lente não se mexe: `station_gap` anda no lugar do `station_push` e o `gap` só marca a chegada.

A peça é presa à boca, não à lente: `_place_attached` calcula o tip em `anchor("oral")` ao longo de uma direção que mistura a normal do rosto (55%) com a direção da lente (45%) e desce 11° para entrar por baixo. Assim o tip acompanha a cabeça no vaivém e a haste cobre menos os lábios.

A boca abre na chegada (`ORAL_GAPE_SOFT` 0,34 mais a proximidade) e escancara com a peça dentro: piso de 0,62 subindo até 0,88 em 5,5 cm de profundidade, mais a sucção. O maxilar desce até 15 mm pelo grip no queixo, então a abertura é de mandíbula e não só de lábios. A referência oral foi de −24° para −30° de cabeça e de −2° para −3° de tórax.

O vão dos lábios passou a ser o portão da barra: `_real_contact` exige `zone.depth > 0,010` no oral. Com o tip fora a barra segura e recua; dentro, ela rende. O resto da mecânica segue igual.

A haste em ereção ficou mais fina (0,84/0,86 + 0,02/0,04) para não engolir o quadro, e a lente foi a 0,235 de afastamento com o `shift` em 0,09.

## Um pacote só

Os workflows `rose-adult-positions.yml` e `rose-adult-underdesk.yml` foram fundidos no primeiro, agora `ROSE 1.4.7 under-desk oral package`, com uma sonda que cobre introdução, boca, portão da barra, autonomia, saliva, olho no fundo, traseira e detach. `package_integration.py` tem um nome só, `ROSE_1_4_7_Under_Desk_Oral.zip`, e `--underdesk` virou apelido de `--positions`.

## Verificação

Godot 4.7.2 headless em Windows. `adult_position_test` 0 falhas, exceto a `a câmera fica atrás das nádegas` (anterior a esta edição e flaky): dentro 38 mm, lateral 0,005, boca 0,72–0,81, rosto 13,6° para cima. Com o avanço forçado a zero o tip recua para fora, `_real_contact` nega e a barra fica abaixo de 0,5; devolvido o avanço, ela volta a subir. `adult_underdesk_test`, `adult_oral_climax_test` e `adult_present_test` 0. A sonda do pacote roda verde local. `adult_gameplay_test` mantém a falha conhecida em 400×400.

O quadro foi conferido no `tests/oral_frame_diag.gd` a 960×720: glans na boca, lábios abertos em volta, olhos no jogador, haste saindo pelo rodapé. Não é validação no aparelho.

## Limitações

A peça é larga para a boca do modelo; o glans cobre o lábio superior. A profundidade e o ganho de abertura são constantes em metros e precisam de revisão em modelo de escala muito diferente. Sem validação no Galaxy S25. A falha de câmera da traseira continua. `adult_present_test` e `player_interface_test` falharam uma vez e passaram na repetição, sem relação com a oral.

## Pacote

Um pacote só, `ROSE_1_4_7_Under_Desk_Oral.zip`, gerado por `.github/workflows/rose-adult-positions.yml` (`ROSE 1.4.7 under-desk oral package`). O workflow antigo da autonomia foi apagado; o mesmo `--positions` cobre tudo e `--underdesk` continua aceito como apelido. A publicação recusa o ZIP se a importação limpa ou a sonda falharem, e o arquivo vai sem pasta de embrulho no artefato. O SHA-256 está no log do passo de geração.

Commit `4e3c917`, Godot 4.7.2 headless em Linux, execução verde em todos os passos (checkout, Godot, geração com CRC e bytes extraídos conferidos nas 251 entradas, importação limpa, sonda e publicação): [execução](https://github.com/greenspyder/Blender/actions/runs/46901250875) · pacote 40.593.696 bytes, artefato `15615443426`, SHA-256 `a389ff03ce54bc71b830b1f23d316b27750130ba6367c31730ee45470d0140b9`. A sonda cobra introdução, boca aberta, barra só com o tip dentro, autonomia, saliva, olho no fundo, traseira e detach.

O artefato expira em 02/03/2027. O ensaio é headless; continua sem validação no aparelho.

Reexecução a pedido em `d1990e1` (mesmo código de `4e3c917`, sem mudança de byte): [execução](https://github.com/greenspyder/Blender/actions/runs/46902398325) · pacote 40.593.696 bytes, artefato `15615694076`, SHA-256 `a389ff03ce54bc71b830b1f23d316b27750130ba6367c31730ee45470d0140b9`, idêntico ao primeiro.

---

# ROSE 1.4.6 · Under-Desk Eye Line

Branch `rose/adult-gameplay`. Base `af893cf`. A 1.4.5 permanece intacta.

## Enquadramento da oral

O quadro da oral estava quase nivelado (6,8°) e o tip era cravado na boca: a peça nascia a 6 mm dos lábios e cobria o nariz, a personagem parecia de pé de frente e o rosto saía escondido atrás da haste. A estação foi refeita como visão sentada sob a mesa:

| Valor | 1.4.5 | 1.4.6 |
|---|---:|---:|
| `reach` (horizontal do gancho) | 0,580 | 0,580 |
| `height` (elevação da lente) | 0,000 | 0,125 |
| `shift` (desvio vertical do quadro) | 0,050 | 0,100 |
| `zoom` | 0,850 | 0,620 |
| `lens` (afastamento extra da lente) | 0,130 | 0,190 |
| `push` | 0,018 | 0,018 |
| `gap` (tip à frente dos lábios) | — | 0,050 |
| Pitch resultante | 6,8° | 18,6° |

`want()` agora separa a lente do ponto de encaixe: a câmera fica a 0,466 m da boca e `station_push` nasce `distance - gap`, então o tip aparece a 52,9 mm dos lábios sem que a lente se aproxime. O tip cai em 0,675 da altura do quadro, no terço inferior, com 0,503 de crânio, 0,642 de boca e base em 1,35. O peito e os ombros entram no rodapé. A lente mais larga (71,4° na estação) reduziu a espessura aparente da haste sem colar a câmera nela.

A âncora continua a mesma de 1.4.5: `_bind_mouth` mede a boca na malha pelos vértices que o morph de abertura desloca, com `MOUTH_DROP` de 9 mm até a abertura dos lábios. Nada no endpoint mudou; só o ponto onde o tip é cravado, que agora fica 5 cm à frente dele.

## Cabeça e expressão

O `head` destes rigs é conduzido pela referência de pose, não pelo grip: na base de piso 6 o `tick` usa um ramo próprio e nem passa por `adjust_reference`, então empurrar a coroa só rendia 0,5°. A oral ganhou a referência dela nesse ramo: tórax em −2° e cabeça em −24° (limite do pescoço), o que ergueu o rosto em 25,9° medidos. O mesmo par foi repetido em `adjust_reference` para quando a base não for de piso. `_position_look` ganhou o ramo oral, com o puxão da coroa no sentido contrário ao `_lean`, e a boca abre por proximidade de forma fixa o bastante para ficar entre 0,51 e 0,60 parada. Língua, olhar, sobrancelha e rubor continuam por `_mood`.

## Detach, contato e autonomia

Soltar mantém a peça onde está e a estação na mesma distância: o deslocamento medido da câmera no detach foi 0,51 mm e o reatar devolve o contato oral. A zona continua aceitando a profundidade de −0,05, dentro de `_real_contact` (−0,09), então a barra só sobe com o tip à frente dos lábios. Autonomia, lambida, mãos, saliva, balanço dos seios e reação por profundidade não foram tocados.

## Verificação

Godot 4.7.2 headless em Windows. `adult_position_test` 0 falhas na última execução: câmera a 0,466 m da boca, tip a 0,053 m dos lábios, lateral 0,012, boca 0,45+, rosto para cima, base fora do quadro parada e visível no olhar baixo, detach sem queda e reatar. `adult_oral_climax_test` 0, `adult_underdesk_test` 0, `adult_present_test` 0 na repetição, `contact_persist_test`, `direct_touch_test`, `full_body_contact_test`, `immersive_contracts_test`, `player_height_test`, `player_move_test` e `player_interface_test` 0. `adult_gameplay_test` mantém a falha conhecida de enquadramento em 400×400. A falha `a câmera fica atrás das nádegas` do `adult_position_test` é anterior a esta edição e alternou nas execuções. Nenhum dos 66 ensaios da bateria completa foi rodado de uma vez. Sintaxe conferida nos sete scripts tocados, todos com código 0.

O quadro de referência foi salvo pelo `tests/oral_frame_diag.gd` em `user://oral_frame.png`, com GL Compatibility, a 960×720. Não é validação no aparelho. A BUBUROSTO foi medida no mesmo quadro: tip a 52,2 mm dos lábios, lateral 2,0 mm, boca 0,51–0,54, rosto 8,7° para cima, detach a 0,51 mm, com as mesmas frações de crânio (0,37), boca (0,64) e tip (0,67).

## Limitações

A cabeça física sai da referência por alguns graus conforme a corrida; a âncora e a câmera leem a referência (`sk`), então a boca pode desviar da âncora nesse intervalo. O ganho do grip é pequeno de propósito para não brigar com o pescoço. A abertura parada depende do morph `mouth_open` / `Mouth_Open01` existir na malha — Rose e BUBUROSTO têm. A estação traseira continua como estava, inclusive a falha de câmera acima. Sem validação no Galaxy S25. O pacote tira `tests/` e `.godot`; o `oral_frame_diag.gd` só roda a partir do repositório. O ganho máximo de abertura e a folga de 5 cm são constantes em metros e precisam de revisão em modelo de escala muito diferente.

## Pacote

Dois pacotes saem dos workflows desta branch, com a mesma revisão `c9a081c`: `.github/workflows/rose-adult-positions.yml` gera `ROSE_1_4_6_Eye_Line_Framing.zip` e `.github/workflows/rose-adult-underdesk.yml` gera `ROSE_1_4_6_Under_Desk_Eye_Line.zip`. Ambos rejeitam o ZIP se a importação limpa ou a sonda de fumaça falharem, e publicam o arquivo sem pasta de embrulho no artefato da execução. A sonda de posições também mede o tip a 2–7 cm da boca dentro do pacote, além do enquadramento e do contato. O SHA-256 de cada arquivo está no log do passo de geração.

Commit `c9a081c`, Godot 4.7.2 headless em Linux, as duas execuções verdes em todos os passos (checkout, Godot, geração do ZIP com CRC e bytes extraídos conferidos nas 251 entradas, importação limpa, sonda de fumaça e publicação):

- [Enquadramento e posições](https://github.com/greenspyder/Blender/actions/runs/46892747303) · pacote `ROSE_1_4_6_Eye_Line_Framing.zip`, 40.589.310 bytes, artefato `15610941096`, SHA-256 `8f985518a09bc649ec17448f3d6fa91869003e5c2af0b087fdabf6fcb52bad95`. A sonda percorre oral e traseira, cobra enquadramento, contato firme e o tip a 2–7 cm da boca no oral.
- [Autonomia sob a mesa](https://github.com/greenspyder/Blender/actions/runs/46892747469) · pacote `ROSE_1_4_6_Under_Desk_Eye_Line.zip`, 40.589.211 bytes, artefato `15609313774`, SHA-256 `62a3ee24d2a52515a74d4103c8640a4e970527176a81df43f087d0f7c2870e2d`. A sonda cobra contato oral, proximidade, avanço, saliva e olho no fundo, e a traseira sem saliva.

Os artefatos expiram em 02/03/2027. O ensaio é headless; continua sem validação no aparelho.

---

# ROSE 1.4.5 · Under-Desk Autonomy

Branch `rose/adult-gameplay`. Base `1.4.4`. A 1.4.4 permanece intacta.

## Enquadramento, boca e detach

A âncora da boca estava no pescoço. `ANCHORS.oral` ficava 4,5 cm abaixo e 8,5 cm atrás da origem do osso `head`; nestes rigs o `head` fica no queixo e a frente do modelo é +Z, então o tip era cravado na garganta, a estação era calculada em cima dele e o rosto saía inteiro acima do quadro. Agora a boca é medida na própria malha em `_bind_mouth`: a média dos vértices que o morph de abertura (`mouth_open` / `Mouth_Open01`) desloca, levada para o espaço do osso. Sem morph utilizável o valor fixo antigo continua valendo, então malha nova degrada e não quebra. O queixo do rastreio e as manchas de climax usam a mesma medição e a frente +Z.

Depois da primeira tentativa o tip ainda caía no filtrum e a peça ficava parada no meio do quadro, colada na tela: a âncora média do morph fica na metade de cima dos lábios (`MOUTH_DROP` desce 9 mm até a abertura) e a peça era filha da câmera, então inclinar a lente a arrastava junto. Agora, na posição oral, a peça sai do quadril: o tip é cravado na boca e a base fica abaixo da lente, no mundo. A câmera gira no próprio eixo (`apply` da estação) e o quadro revela o conjunto só quando o jogador olha para baixo (até 58°, contra 12° para cima). O olho é posicionado por distância fixa (`cam_reach` + `push` + `lens`) em vez de partir da peça, o que tirou os 6 cm de erro entre o eixo da dica e o eixo real da lente. O marcador do tip acompanha a ereção (`_erect`), senão a malha cresce sob ele e o glans passeia pelo rosto. O rosto inteiro entra na altura da boca; o glans fica abaixo dela, fora do lábio, e a ereção não mexe mais no quadro porque `_tip_basis` resolve o ângulo pela altura fixa do tip (`TIP_RISE`).

A boca abre pela chegada do tip, não só pela profundidade: `_oral_near` soma até 0,26 à abertura e a base subiu de 0,16 para 0,26. Parada na posição a abertura fica perto de 0,45; autonomia, língua, aperto de olho, saliva e balanço seguem iguais.

O detach deixou de cair para o chão com posição ativa: a peça fica onde está, à frente da boca, dentro do quadro, e `P` / Soltar alterna soltar e reatar. A estação fica na mesma distância (`cam_reach`) nos dois estados, então o quadro não pula ao soltar.

O rosto tremia porque a peça, presa à câmera, contava o movimento da lente como vaivém: `speed` e `tip_velocity` medidos no mundo alimentavam o puxão da cabeça, que movia a boca, que movia o quadro. Agora o deslocamento é medido no espaço da peça (`tip.position`), o puxão por velocidade sai na estação, o ganho da inclinação cai 40% e o rastreio do queixo (`_oral_track`) desliga na posição, porque o quadro já centra a boca. Medição parada por 90 quadros: a boca oscila 2,4 mm no mundo, a cabeça 0,17° no máximo e a coroa 0,06 px na tela.

A ejaculação só rende com contato real: `_real_contact` exige o tip no miolo da zona (80% do raio e até 9 cm à frente da âncora) para a barra subir. Na borda larga a boca ainda reage, mas a barra decai e não dispara no ar. O contato com a peça solta também fechou de 1,6 para 1,25 raio.

Testes atualizados: `adult_position_test` cobra a câmera afastada, a boca abrindo de forma visível, a ereção abaixo de 1,20, o tip abaixo dos olhos e acima do queixo, a base fora do quadro parada e visível no limite do olhar baixo, o arrasto vertical limitado nos dois sentidos, o detach sem queda e o reatar dentro da posição. `adult_oral_climax_test` aceita a boca relaxada abaixo de 0,62, porque o contato da posição mantém a boca aberta. Verificação desta sessão, Godot 4.7.2 headless: `adult_position_test` com 0 falhas (câmera a 0,40 m da boca, tip a 0,008 m dela, lateral 0,02, base projetada fora do quadro em repouso e dentro no limite do olhar baixo), `adult_oral_climax_test`, `adult_present_test`, `adult_underdesk_test`, `adult_gameplay_test`, `contact_persist_test`, `direct_touch_test`, `full_body_contact_test`, `immersive_contracts_test`, `player_height_test`, `player_move_test` e `player_interface_test` com 0 falhas. A BUBUROSTO foi medida à parte: boca em (0; 0,050; 0,111) na cabeça, contato oral, boca em 0,43.

Limitações novas: a âncora medida depende do morph de abertura existir na malha; só a boca foi convertida para medição (vagina, seios e nádegas seguem nos valores fixos) e a estação traseira continua com a peça presa à lente e a orientação anterior. O desvio de lente, o `lens`, o `TIP_RISE` e o `push` são valores fixos em metros; modelo com outro comprimento de haste precisa de retoque. O alvo do quadril é a própria lente, não um osso do jogador: o corpo do jogador ainda não tem pelve simulada.

## Entrega

Dois pacotes saem dos workflows desta branch, com a mesma revisão: `.github/workflows/rose-adult-positions.yml` gera `ROSE_1_4_5_Sexual_Positions.zip` e `.github/workflows/rose-adult-underdesk.yml` gera `ROSE_1_4_5_Under_Desk_Autonomy.zip`. Ambos rejeitam o ZIP se a importação limpa ou a sonda de fumaça falharem, e publicam o arquivo sem pasta de embrulho no artefato da execução. O SHA-256 de cada arquivo está no log do passo de geração.

Commit `9e6e522`, Godot 4.7.2 headless em Linux, as duas execuções verdes em todos os passos (checkout, Godot, geração do ZIP com CRC e bytes extraídos conferidos, importação limpa, sonda de fumaça e publicação):

- [Enquadramento e posições](https://github.com/greenspyder/Blender/actions/runs/46884349854) · pacote `ROSE_1_4_5_Sexual_Positions.zip`, 40.587.434 bytes, artefato `15604831076`. A sonda percorre oral e traseira, cobra enquadramento e contato firme nas duas.
- [Autonomia sob a mesa](https://github.com/greenspyder/Blender/actions/runs/46884350223) · pacote `ROSE_1_4_5_Under_Desk_Autonomy.zip`, 40.587.258 bytes, artefato `15605555394`. A sonda cobra contato oral, proximidade, avanço, saliva e olho no fundo, e a traseira sem saliva.

Os artefatos expiram em 02/03/2027. O ensaio é headless; continua sem validação no aparelho. O `project.godot` foi reescrito pelo editor 4.7.2 nesta sessão (marcador de versão e configuração de esqueleto); a importação limpa do pacote passou com ele.

## Autonomia

Na posição Oral / Frontal, com o tip dentro do alcance da boca e o jogador sem estocar, a personagem toma iniciativa. A proximidade é medida pela zona oral (raio favorecido × 2,2, com queda fora da faixa de profundidade). Ela acumula até 2,1 s de vontade, avança a cabeça em ondas curtas em direção ao tip e, depois de 0,85 s, lambe de vez em quando: a cada 2,7 s a língua sobe por 0,55 s junto de um avanço de 12 mm. Passados 2,1 s de proximidade, as duas mãos procuram a haste e sobem pelo eixo, com os dedos fechando. São só `apply_grip` e pontos das mãos visuais; nenhum osso é escrito.

O gesto forte corta a iniciativa: acima de 0,18 m/s de velocidade do tip, ou com a peça agarrada ou em toque, a vontade cai a zero em poucos décimos e o tempo de iniciativa é esquecido. O limiar fica abaixo do vaivém normal para o jogador não precisar parar por completo.

## Rosto

A profundidade acima de 55% da zona intensifica boca e língua. Acima de 60% o olho esquerdo fecha progressivamente até 95% e a piscada periódica continua no direito. O canal `brow_tension` tenta `Brow_Squeeze_L/R`, `Brow_Down_L/R` e `brow_down`; onde não existe, a sobrancelha existente (`brow_up`) sobe mais forte no fundo, o que dá a leitura de aperto na Rose. O olhar para cima ganhou peso quadrático na profundidade, de 0,40 a 0,98.

## Seios e saliva

Os seios ganharam balanço: escala visual em X/Z com achatamento inverso em Y, oscilando pelo vaivém e pela lambida e pesada pela satisfação. A escala é composta com o repouso, o volume do toque e a respiração, então nada se atropela. Só o `chest` muda de escala.

Saliva: 22 partículas em cápsulas curtas, sem colisão, emitidas entre a boca e o tip enquanto houver contato oral e velocidade. O emissor fica no meio do contato e se alinha ao eixo da haste; a intensidade sobe com a profundidade. Parada, a emissão cessa.

## Integração

Tudo depende de `zone_mode=="oral"` e contato oral. Sair da posição zera autonomia, saliva, aperto de olho e balanço. Câmera por posição, detach, satisfação, ejaculação, manchas e traseira continuam iguais. O pacote ganhou a edição `--underdesk` (`ROSE_1_4_5_Under_Desk_Autonomy.zip`) e a edição `--positions` passou a 1.4.5 (`ROSE_1_4_5_Sexual_Positions.zip`), porque o enquadramento oral mudou nesta edição.

Verificação nesta sessão, Godot 4.7.2 headless em Windows. `adult_underdesk_test` (novo) 0 falhas: proximidade, tempo de iniciativa, avanço espontâneo, encaixe oral mantido, satisfação passiva, lambida com língua e cabeça, duas mãos na haste, corte pelo gesto, olho esquerdo e sobrancelha por profundidade, balanço dos seios nos dois sentidos, saliva no caminho da boca e cessada parada, corpo íntegro, traseira sem saliva nem autonomia, detach e retorno à livre. `adult_oral_climax_test` 0 falhas após reequilibrar a abertura da boca para não saturar a onda de sucção. `adult_present_test`, `adult_position_test`, `contact_persist_test`, `direct_touch_test`, `full_body_contact_test` e `immersive_contracts_test` 0 falhas. `adult_gameplay_test` mantém a falha conhecida de enquadramento na janela headless de 400×400 e `player_interface_test` a falha conhecida do toque de navegação em 64×64.

Limitações: sem validação no Android nem captura renderizada. A Rose não tem língua, olhar, rubor nem sobrancelha de aperto, então nela a lambida aparece só pela abertura e pelo avanço, e o aperto só pelo `brow_up`. A saliva são cápsulas sem textura e sem colisão. O balanço é escala do osso `chest`, não deformação de tecido.

---

# ROSE 1.4.4 · Sexual Positions & Per-Position Camera

Branch `rose/adult-gameplay`. Base `1.4.3`. A 1.4.3 permanece intacta.

## Seletor

A aba Ações deixou de listar posturas de teste. O botão agora é **Posição** e abre três posições sexuais: Livre, Oral / Frontal e Traseira / Nádegas. A postura base e o editor de juntas continuam ali, em **Base do corpo**, para ajuste fino. A posição escolhida fica no status e é lembrada entre sessões (`camera/position`). Recentralizar volta para Livre.

## Câmera

Cada posição tem uma estação própria. A câmera não é fixa: o quadro é calculado a partir do próprio tip a cada tique, então o pênis sai enquadrado e o tip cai na âncora da posição, mesmo com a personagem se mexendo. Oral fica em frente ao rosto, com a horizontal do modelo e 12% de elevação; traseira fica atrás e acima, no eixo da pelve. A estação tem piso próprio para não afundar no chão. O jogador ainda inclina ±14° na horizontal e ±10° na vertical; a roda continua aproximando. Entrar numa posição reata a peça se ela estiver solta.

## Zona principal

`adult_interaction.set_zone` marca a zona da posição. Ela ganha raio 1,8 (oral) e 1,45 (vaginal) contra 0,92 das outras, rende 25% mais satisfação e vai primeiro na escolha do contato. A profundidade aceita do encaixe preso foi a -0,045 para -0,12, porque a posição já entrega o tip dentro da âncora. Quando o sensor da haste não toca nada — ou pega um órgão vizinho — a própria zona medida decide; ele cobre só o terço de trás da haste e sozinho nunca alcançava o encaixe das posições. Fora de uma posição os números continuam os de 1.4.3.

## Reação

Na posição traseira a personagem abre as nádegas por `hip_press`/`Butt fix`/`GlutesSize`, afasta as coxas por `apply_grip`, rebola o quadril e olha por cima do ombro para a câmera; o volume do pelvis sobe com leve escala visual. Na oral o peito respira e a boca, a língua e o olhar seguem o contato como em 1.4.3, mas o puxão da cabeça cai à metade para não disputar o enquadramento. O tronco da traseira desce 15° na lombar e 24° no tórax pela referência.

## Integração

A posição não muda o detach: `P` solta a peça e Voltar reata. Satisfação, barra de profundidade, ejaculação, manchas e tremor continuam iguais. As âncoras fora da zona principal continuam aceitando o gesto do jogador.

Verificação nesta sessão, Godot 4.7.2 headless. `adult_position_test` (novo) 0 falhas: entrada nas duas posições, base correta, estação, tip na âncora, contato estável por 60 quadros, satisfação subindo, boca abrindo, peito respirando, limites de mira, raio favorecido maior, nádegas abrindo com a câmera atrás, quadril reagindo, corpo íntegro, detach preservado e câmera parando ao voltar para Livre. `adult_present_test` e `adult_oral_climax_test` 0 falhas. `contact_persist_test`, `direct_touch_test`, `full_body_contact_test` e `player_interface_test` passaram. `adult_gameplay_test` falhou uma vez só no enquadramento da janela headless de 400×400 e `player_interface_test` falhou uma vez no toque da navegação em janela de 64×64; as duas passam em repetição e são conhecidas.

Limitações: sem validação no Android nem captura renderizada. A traseira usa a base inclinada em pé, não quatro apoios; a boca do oral chega ao tip pelo grip da cabeça, com oscilação residual de alguns centímetros. O enquadramento depende de `core.ids` ter `head` e `pelvis`. Só a zona oral/traseira tem reação própria; sentada/titjob continua fora.

---

# ROSE 1.4.3 · Oral Response & Climax

Branch `rose/adult-gameplay`. Base `c47b387` (1.4.2). A 1.4.2 permanece intacta.

## Oral

A cabeça só inclinava por um alvo fixo. Agora o contato oral mede a velocidade do tip e a profundidade, e o ganho do puxão da coroa cresce com os dois. A coroa persegue o tip com uma antecipação limitada a 3,5 cm, e o queixo (ponto local do osso `head`) procura o ponto mais próximo do eixo da haste, o que dá torção lateral e vertical à boca. Tudo continua por `apply_grip`, com o `dt` pesado pelo acompanhamento; nenhum osso é escrito. A antecipação e o rastreio cessam durante o gesto na peça, para o dedo não brigar com a cabeça.

A boca abre de 0,18 a 0,92 com a profundidade real do contato e é multiplicada por uma onda de sucção (2,2 rad/s parado, mais até 8,5 rad/s por unidade de velocidade), limitada a 1. Língua e olhar sobem com a velocidade e com a barra; o rubor acompanha. Com a barra acima de 70% a respiração também entreabre a boca.

## Respiração

O peito incha em escala visual (até 5,2% em X/Z e 1,8% em Y sobre a escala de repouso) e um `apply_grip` leve levanta 8 mm o ponto do tórax. A frequência base é de 1,3 rad/s e sobe com a satisfação, com a boca ocupada e no climax, com modulação irregular por seno. A escala do peito passou a ser composta: repouso × volume do toque × respiração, então segurar o seio e respirar não se atropelam. Desligar o modo restaura a escala de repouso. O `chest` continua sob o Active Body.

## Ejaculação

O jato foi de 18 para 46 partículas, com gravidade global (coordenadas locais desligadas), amortecimento, dispersão menor, velocidade maior e rotação. São cinco pulsos de 0,26 s durante 1,3 s.

Manchas de climax: 22 gotas achatadas presas ao quadro do osso. Treze no rosto, quando o contato não é de seios; nove no peito, no contato de seios ou sem contato. Cada gota sai do `head`/`chest` a cada tick, então acompanha a cabeça e o tórax, cresce em 0,14 s e some em 4,4 s.

Durante 2,4 s a expressão é forçada acima do contato: boca perto de 1, língua fora, olhar no teto, rubor no máximo e testa erguida; os olhos fecham no último terço. O tremor dura cerca de 0,6 s com força central e torque pequenos em pelve e tórax, proporcionais à massa e à gravidade.

Ajustes de teste: o limite de entrega entre os seios subiu de 1,4 para 1,5 raio de zona porque a respiração separa os seios e a peça continua no miolo. Uma linha de depuração dos seios foi mantida.

Verificação nesta sessão, Godot 4.7.2 headless em Windows. `adult_oral_climax_test` (novo) 0 falhas: contato oral, acompanhamento da cabeça, boca por profundidade, variação de sucção sem estouro, respiração com expansão e oscilação do peito, corpo íntegro, climax com expressão, jato e manchas, tremor sem arremesso, fim do climax, manchas removidas, boca relaxada e escala do peito restaurada ao desligar. `adult_present_test` 0 falhas. `adult_gameplay_test` alternou no enquadramento da janela headless de 400×400: uma execução passou inteira e outra falhou só em "objeto inteiro entra na visão normal", como na base. `contact_persist_test`, `immersive_contracts_test`, `player_height_test`, `player_move_test` e `player_interface_test` passaram.

O pacote ganhou a edição `--oral` (`ROSE_1_4_3_Oral_Climax.zip`). Não houve geração de pacote nem commit nesta sessão.

Limitações: sem validação no Android nem captura renderizada. A Rose não tem canais de rubor nem de olhar para cima, então nela a expressão do climax aparece só na boca, no sorriso e na sobrancelha, e o fechar de olhos depende dos `Wink`. As manchas são esferas achatadas sem colisão e sem textura. A respiração é escala visual mais grip, não movimento de costelas. O rastreio da cabeça depende de `core.ids` ter `head` e pode precisar de ajuste em modelo novo.

---

# ROSE 1.4.2 · Presented Prop & Facial Response

Branch `rose/adult-gameplay`. Base `bc709fd` (HEAD remoto conferido antes da alteração; o clone local estava um commit atrás e foi avançado sem force push). A 1.4.1 permanece intacta.

Causa do controle ruim: a peça só aceitava toque presa à câmera e a mira era escrita direto no transform, sem amortecimento. Solta, ela não aceitava toque nenhum, então não havia como levá-la.

Agora a peça é o primeiro alvo do gesto. Presa, arrastar a haste move a mira até um alvo limitado e o transform segue o alvo com suavização; a mira continua restrita a 30° nos dois eixos. Solta ou apresentada, o gesto começa na haste, o dedo preso empurra o conjunto e a distância do dedo ao corpo define a profundidade. O gesto preso, no sentido do corpo, aprofunda; no sentido oposto, afasta. O tip é o ponto medido contra a âncora, não a base: a profundidade é a do glans. A distância da base fica presa ao comprimento do eixo, por isso a peça não estica. A amplitude lateral é limitada e a peça gira livre para apontar o tip ao alvo. Soltar o dedo conserva o encaixe; a peça não volta sozinha para a câmera. O botão Voltar, `P` e o fim da ejaculação continuam devolvendo à câmera.

O botão Apresentar leva a peça ao modo entregue. O primeiro toque põe a peça à frente da boca; Trocar passa para entre os seios. A posição sai de uma âncora amortecida, não do vivo da cabeça: a cabeça é puxada pelo `apply_grip` só depois que o tip sai da boca, o que evita o vaivém entre os dois. Sair do modo devolve a peça solta no mesmo ponto. O corpo continua sob o Active Body e recebe só `apply_grip`, incluindo o puxão da coroa que inclina a cabeça para o eixo. Nenhum osso é escrito.

A ereção é escala visual do conjunto: `1,00 → 1,34` no comprimento e até 6% na grossura, com o tip acompanhando o comprimento. Sobe com a barra e fica no máximo durante a ejaculação. No repouso o comprimento fica em 90% para o modelo caber no quadro da 1.4.1.

As reações lêem canais por apelido. A Rose só tem boca, sorriso, sobrancelha e piscada, então o rubor fica sem efeito nela. A BUBUROSTO tem `Eye_WUp`, `Mouth_Pero01` e `Mouth_BigTongue01`; nela o olhar sobe e a língua sai. Nas malhas MMD a boca e o olho base são reduzidos proporcionalmente. Boca, língua, olhar e rubor crescem com a profundidade, e o rubor também com a barra alta. Na apresentação para os seios o tip fica entre eles e as mãos visuais apertam as laterais; fora da apresentação, as mãos seguram a haste solta. A separação de nádega subiu de 55 para 105 mm e a compressão do seio de 45 para 60 mm, com volume visual maior.

Barra de profundidade abaixo da barra de satisfação, visível só no modo apresentado e durante o gesto na peça.

Verificação nesta sessão, Godot 4.7.2 headless em Windows. `adult_present_test` (novo) 0 falhas: apresentação oral centrada e à frente, gesto na haste, profundidade crescente, contato oral, inclinação da cabeça, boca aberta, ereção crescente e limitada, apresentação para os seios, saída sem reposicionar, retorno à câmera e mira limitada. `player_height_test`, `player_move_test`, `contact_persist_test`, `immersive_contracts_test` e `player_interface_test` passaram. `adult_gameplay_test` passa em tudo menos "objeto inteiro entra na visão normal"; a mesma cena no `bc709fd` falha igual neste host porque a janela headless tem 400×400 e a base fica abaixo do quadro com a inclinação de 10°. `hip_contact_gameplay_test` mantém as três falhas da base neste host (multitoque, soltura independente, impacto 0,00 mm).

Pacote gerado com `tar.exe`, 244 entradas e 19.022.006 bytes. Sem `.godot`, sem `tests`, `tools` ou `validation*`; `project.godot` na raiz; nenhuma barra invertida nos caminhos internos. Extraído em pasta temporária limpa, importado no Godot 4.7.2 sem erro, cena principal aberta por `run/main_scene` e sonda no pacote extraído repetiu apresentação, gesto, profundidade, ereção e retorno. O teste de pacote não é ensaio no aparelho.

SHA-256

`9a3a980bd8a8ad1189b97129ebc27e6262a848c18c4a708cd4eaaa186c166458`

Arquivo: `C:\Users\Lucas Conti\Downloads\ROSE_1_4_2_Presented_Prop.zip`. Commit do código `c47b387`.

Limitações: `adult_gameplay_test` falha no enquadramento quadrado deste host, como na base. Sem validação no Android nem captura renderizada. O rubor não existe na malha da Rose. A ereção é escala, não blendshape. O raio de apresentação é fixo em metros por osso e precisa de ajuste em modelo novo. A sinergia com o vestuário no aparelho continua sem ensaio.

---



Branch `rose/adult-gameplay`. Base `f236a98`.

Dois botões ao lado do joystick, ↑ e ↓, sobem e descem a câmera enquanto estão pressionados. Soltar guarda a altura. Há posições intermediárias. No topo o ↑ fica apagado; embaixo o ↓ fica apagado. Andar, a guinada e a inclinação não mudam. A câmera não atravessa o chão.

O objeto preso à câmera ficava abaixo do quadro, então a visão normal só mostrava um pedaço. O descanso agora entra no quadro. Ao soltar, a altura desce para perto do chão em vez de continuar na altura dos olhos.

`player_height_test`, `player_move_test`, `adult_gameplay_test` e a interface passaram. Sem validação no Android.

Limitações: o agachar é da câmera livre, não da postura do corpo. O chão é o primeiro raio para baixo; um piso irregular pode cortar o limite.

---

# ROSE 1.4.0 · Adult Gameplay

Branch `rose/adult-gameplay`. Base `f071743` (tag `v1.3.7`). A 1.3.7 permanece intacta.

Visão em primeira pessoa com pênis preso à câmera no rodapé da tela. `P` (PC) ou o botão “Soltar” desprendem o mesh para a raiz mantendo a transformação global; “Voltar” leva a câmera ao ponto deixado e reanexa. O pênis some só quando o olhar sobe.

O tip tem Area/ray contra os segmentos. Boca (`head`) e vagina (`pelvis`) puxam a personagem pelo `apply_grip` do Active Body com profundidade limitada; olhos piscam, a boca abre e as mãos procedurais seguram o eixo. Aproximar do seio também puxa o tórax. Toques no centro de um seio ou de uma nádega seguram aquela parte, separam coxa ou comprimem o volume e o formato (`chest_press`/`Breast fix`, `hip_press`/`Butt fix`). O toque de quadril da 1.3.5 continua ganhando fora do centro da nádega.

Barra de satisfação sobe com contato, profundidade e velocidade; no máximo há partículas no tip e a barra reinicia. Tudo em GDScript; nenhum osso é escrito, só forças e formas visuais.

`adult_gameplay_test` passou, `contact_persist_test` e `immersive_contracts_test` passaram. `hip_contact_gameplay_test` continua falhando só no “impacto” (0,00 mm) mesmo com o sistema adulto desligado; o teste também precisou recalcular `framing.eye` ao virar a câmera. Sem validação no Android e sem captura renderizada.

Limitações: malha procedural sem textura; âncoras fixas em metros por osso (ajustar em modelo novo); sem colisão sólida do pênis, só Area/grip; sinergia com vestuário não testada no aparelho.

O ZIP é gerado com separadores `/` (não `\`) para o leitor do Godot manter as pastas. Importação limpa e boot da cena principal sem erros a partir do pacote extraído.

---


# ROSE 1.3.7 · Adaptive Physical Response

Branch `rose/adaptive-physical-response-1.3.7`. Base `45163ee`.

O pescoço caía porque, sem apoio, a correção da cabeça ficava presa em 24% e o tom muscular não subia com o erro. Agora cabeça, tórax e lombar recebem um torque proporcional ao desvio, com limite e amortecimento. O tom sobe devagar e solta depois que a força some. Sem chão, a parcela do pescoço fica entre 46% e 74%, então a inteligência postural não desliga. Quem aplica o torque continua sendo o Active Body.

As mãos visuais ganharam palma, dedos de comprimentos diferentes e polegar oponível. Cada dedo dobra com atraso próprio, a abertura segue o tamanho entre os contatos, o punho continua na normal da superfície e as juntas têm limite. A malha não guarda o identificador E/D.

Teste de tom, dedos e interface passou. As capturas em `game/captures/1.3.7` mostram a mão aberta e fechada e a curva do pescoço. Este ambiente não tem tela, então não há frame do personagem renderizado. Sem validação no Android.

---

# ROSE 1.3.6.7 · Free Look & Contact UI Refinement

Branch `rose/free-look-contact-ui-1.3.6.7`. Base `8777fc8f7ab79a9ead197596f56d63365948fe59`. A 1.3.6.6 publicada permanece na branch anterior.

A câmera gira no próprio lugar. Arrastar uma área livre muda a visão, não uma órbita em volta da personagem. O stick continua andando no chão conforme a guinada, e a aproximação continua aumentando a personagem pela perspectiva. O botão D deixava o E vermelho porque os dois gestos nasciam no mesmo laço. Cada botão agora carrega o próprio índice. O estado visual lê esse índice, não a posição na tela nem a posição do corpo.

Testes de visão livre, identidade e interface passaram. Sem validação no Android.

---

# ROSE 1.3.6.6 · Perspective Navigation Refinement

Branch `rose/perspective-navigation-1.3.6.6`. Base `5d49e3f02c3554c5f80fdb07acbe122c058c3302`. A 1.3.6.5 permanece na branch anterior.

A câmera orbital passou de ortográfica para perspectiva, com cerca de 32° de campo vertical no enquadramento inicial. O stick anda no chão: para cima avança, para baixo recua, o lado escorrega e a diagonal soma os dois. A altura não muda. O raio da órbita não é o limite do passeio. Aproximar aumenta a personagem porque a câmera chega perto, sem alterar o campo de visão. Zoom, órbita e recentralização continuam. E e D seguem com a identidade da 1.3.6.5.

Testes de navegação, raio central, identidade e interface passaram. Sem validação no Android.

Limitações: o campo estreita ou abre só pelo zoom e pelo painel, não pelo stick. Não há primeira pessoa. A colisão do passeio continua sendo só o chão.

---

# ROSE 1.3.6.5 · Movement Correction & Contact Identity

Branch `rose/movement-contact-identity-1.3.6.5`. Base `dfb9fb8aafe498cfd9eedd986c736e8f0f3eb621`.

Causa do movimento: o stick vertical arrastava o pivô orbital. A câmera ia junto, a personagem saía do centro e, com a câmera inclinada, isso aparecia como subir e descer na tela. A distância até o ponto olhado não mudava.

Agora o stick vertical altera essa distância. Para cima aproxima, para baixo afasta, sem zoom e sem girar a câmera. O pivô não escorrega. A lateral continua no chão e a altura do alvo fica. A câmera segue ortográfica: aproximar não aumenta a personagem na imagem.

Causa dos E/D: o lado nascia da posição na pelve e dois contatos podiam cair no mesmo botão. Agora cada contato recebe E ou D na criação e guarda esse índice. Mexer o ponto não troca o índice. Soltar um não solta o outro.

Testes de distância, identidade, movimento e interface passaram. Sem validação no Android.

---

# ROSE 1.3.6.4 · Movement & Independent Contact Refinement

Branch `rose/movement-contact-refinement-1.3.6.4`. Base `d5c50aa84f4e2459daa88a6afe18269c1de94c4b`.

O stick para cima anda no plano, na direção horizontal da câmera. A altura do jogador não muda. O teste mede o deslocamento no mundo, não o desenho do knob. E e D substituem o cadeado: cada um prende e solta o próprio lado. O outro lado continua. Personagem, pausa e rotação ainda soltam os dois. Corpo e vestuário não mudaram.

`contact_persist_test`, `player_move_test` e a interface passaram. Sem validação no Android.

Limitações: o lado segue o eixo lateral da pelve. Dois contatos no mesmo lado compartilham o mesmo botão. Um toque curto ainda não fica preso.

---

# ROSE 1.3.6.3 · Movement & Persistent Contact

Branch `rose/movement-persistent-contact-1.3.6.3`. Base `31c2537ebb613920752301ddaae50c671833a024`.

O joystick para cima avança no mesmo sentido do W. O knob, que descia quando o dedo subia, agora sobe junto. WASD não mudou. O cadeado acima do joystick prende o contato ao soltar o dedo e a câmera pode orbitar com esse contato preso. Outro toque no cadeado, troca de personagem, pausa ou rotação da tela solta na hora. O corpo e o vestuário não foram alterados.

Testes: `contact_persist_test.gd`, `player_move_test.gd`, interface e contratos. Sem validação no Android.

Limitações: um toque curto não fica preso. Com o cadeado fechado, um novo toque no corpo pode abrir uma segunda pegada. Não há validação no aparelho.

---

# ROSE · Player Movement Controller

Branch `rose/player-movement-controller`. Base `353d5f28b158d7a887cf7ee78a5af31f9f26f289`.

O jogador se desloca no plano, relativo à guinada da câmera orbital. O joystick virtual fica no canto inferior esquerdo no layout compacto. WASD cobre o desktop. O arraste livre e o toque no corpo continuam os de antes. A física do corpo e do vestuário não foi alterada.

`tests/player_move_test.gd` passou. Interface e contratos imersivos também. Não houve ensaio no Galaxy S25.

Limitações: a colisão usa o `ground_mask` e uma esfera; cenas só com piso não têm parede. O joystick some com o painel aberto. Não há corrida, pulo nem câmera em primeira pessoa.

---

# ROSE 1.3.6.1 · Interactive Gameplay Refinement

Branch `rose/interactive-gameplay-refinement-1.3.6.1`. Base `287bba097fcd91fd220a806fb3298147f502d114`.

A 1.3.6 foi executada no Galaxy S25 e a experiência ainda parecia a anterior. Esta etapa não adiciona sistemas. Tira a primeira pessoa do jogador e melhora o contato que já existia.

## O que mudou

- A perspectiva do jogador voltou a ser só a orbital. Zoom, órbita e recentralização continuam. O botão de alternar câmera e os controles de altura e distância da primeira pessoa saíram.
- O contrato de afastamento da câmera permanece. `apply` não entra mais em projeção perspectiva.
- As mãos deixaram de ser caixas. Palma, polegar e três segmentos por dedo usam cápsulas, com fechamento progressivo, palma alinhada à normal da superfície e sumiço gradual.
- Um toque muito curto, abaixo de 0,16 s e 14 px, não captura uma pose nova. O arraste continua entregando o objetivo ao Active Body, que segue como única autoridade motora.
- No telefone a marca some. O estado só aparece com o painel aberto ou durante um contato.

## Verificação

Godot 4.7.2 headless, Linux. Sintaxe 169/169. Gameplay 65/66. A única falha continua `adaptive_pose_control_test`, Rosé de bruços, folga/perna 0,185 contra 0,18. O limite não foi alterado. Não houve execução desta edição no Galaxy S25.

Tempos do host, 720 amostras, não FPS do aparelho. O passo máximo da partícula ficou igual ao da 1.3.6.

| Personagem | Revisão | Tick médio, ms | Tick P95 | Tick P99 | Desprendimento máximo | Passo máximo, mm |
|---|---|---:|---:|---:|---:|---:|
| Rosé | 1.3.6 | 10,798 | 20,381 | 21,201 | 43,466 | 92,604 |
| Rosé | 1.3.6.1 | 10,871 | 20,206 | 21,754 | 42,983 | 92,604 |
| BUBUROSTO | 1.3.6 | 13,363 | 34,639 | 37,009 | 42,572 | 70,817 |
| BUBUROSTO | 1.3.6.1 | 13,351 | 34,732 | 38,396 | 42,254 | 70,817 |

Quatro capturas reais, com a mão sobre o corpo durante o arraste, nas duas personagens e nas duas orientações. A primeira pessoa não aparece.

## Limitações

- A mão ainda é procedural, não um modelo esculpido. De longe os dedos se aproximam.
- O toque continua movendo o segmento pelo grip existente. A diferença do toque curto é não gravar pose.
- A dívida de tecido da 1.3.5.2.1 não foi reaberta.

---

# ROSE 1.3.6 · Immersive Interaction & Gameplay

Branch `rose/immersive-interaction-gameplay-1.3.6`. Base `e0337c03c783002110df7ce85184e20788b4e48e`.

Esta etapa adiciona a fundação de interação imersiva sem alterar a autoridade motora do Active Body e sem retomar o solver de vestuário.

## O que entrou

| Módulo | Responsabilidade |
|---|---|
| `gameplay/input_contract.gd` | Traduz toque e mouse para um contrato comum. Não lê pressão física. |
| `gameplay/camera_rig.gd` | Primeira pessoa em posição fixa (altura, distância, orientação) e preservação da orbital. A câmera é afastada de um volume mínimo ao redor do alvo. |
| `gameplay/procedural_hands.gd` | Mãos só visuais, estilo simplificado, durante o contato. Sem colisor e sem escrita em ossos. |
| `gameplay/behavioral_intent.gd` | Recusa complementar. Interrompe a pega da cabeça sem apoio. Não aplica força. |
| `gameplay/platform_profile.gd` | Recomenda qualidade gráfica e física por sistema, sem bifurcar a simulação. |

A cena principal ganhou alternância de perspectiva, recentralização existente preservada, vibração opcional e cancelamento de contatos ao perder foco, pausar, voltar, trocar de personagem ou mudar a orientação da tela. No Android, a primeira pessoa é o padrão quando não há preferência salva. No desktop de teste, a orbital continua o padrão para manter os raios dos ensaios já validados. O vestuário continua pelo controlador atual.

## Verificação nesta sessão

Godot 4.7.2 headless, Linux:

- `tests/immersive_contracts_test.gd` — 0 falhas, incluindo classificação de câmera, pinça, toque e arraste. Repetido após a articulação das mãos.
- `tests/player_interface_test.gd` — `Interface do jogador · []`, inclusive em 360×640, 486×864, 900×450 e 1280×800.
- `tests/unsupported_leg_release_test.gd` — `Pernas suspensas · []`.
- `tests/horizontal_leg_release_test.gd` — `Horizontal · []`.

Não executados nesta sessão: qualquer execução no Galaxy S25. Não declarar validação física no Android.

A bateria de gameplay, no Godot 4.7.2 headless em Linux, fechou 65/66. A única falha foi `adaptive_pose_control_test`: Rosé de bruços, folga/perna 0.185, acima do limite 0.18. A mesma cena na baseline `e0337c0`, neste host, produziu o mesmo valor 0.185 e a mesma falha. O limite do teste não foi alterado. Sintaxe: 169/169 scripts.

## Tempo de tick no mesmo host

`mobile_physics_profile.gd`, 720 amostras, argumento `base`, Godot 4.7.2 headless. Os tempos são trabalho do host Linux, não FPS do Galaxy S25. O passo máximo da partícula foi idêntico nas duas revisões.

| Personagem | Revisão | Tick médio, ms | Tick P95 | Tick P99 | Tecido P95 | Desprendimento máximo | Passo máximo, mm |
|---|---|---:|---:|---:|---:|---:|---:|
| Rosé | 1.3.5.2 | 10,771 | 20,402 | 22,807 | 19,234 | 43,865 | 92,604 |
| Rosé | 1.3.6 | 10,754 | 20,139 | 21,214 | 18,903 | 43,672 | 92,604 |
| BUBUROSTO | 1.3.5.2 | 13,270 | 33,612 | 36,701 | 31,895 | 42,004 | 70,817 |
| BUBUROSTO | 1.3.6 | 13,302 | 34,337 | 36,444 | 32,411 | 46,596 | 70,817 |

Na Rosé a 1.3.6 ficou no mesmo patamar ou um pouco abaixo. Na BUBUROSTO a média subiu 0,032 ms e o P95 0,725 ms. O desprendimento máximo da BUBUROSTO subiu de 42,004 para 46,596 ms.

## Capturas

Oito quadros reais do viewport, com GL Compatibility e llvmpipe, em 480×800 e 800×480, orbital e primeira pessoa, Rosé e BUBUROSTO. Os botões de menu, perspectiva e recentralização aparecem. Essas capturas não incluem uma mão em contato. Não são teste físico no S25.

## Publicação

Branch [rose/immersive-interaction-gameplay-1.3.6](https://github.com/greenspyder/Blender/tree/rose/immersive-interaction-gameplay-1.3.6). HEAD remoto `4bad0842a2a2f49f2ea92f3e167677c3d26acd3c`, acima de `faec488`, `b2f5f1b` e `e1ec169`, sem force push.

## Limitações

- A recusa comportamental desta etapa cobre apenas pega de cabeça sem apoio ou em recuperação. Não é personalidade nem planejamento.
- As mãos têm palma, quatro dedos de duas falanges e polegar. O fechamento segue o deslocamento do contato. A palma fica 4,5 cm à frente da superfície e fora do plano próximo da câmera. Não há colisor.
- A escrita no GitHub passou a funcionar depois da instalação do app. A branch foi publicada sem force push. O registro anterior de HTTP 403 refere-se às sessões anteriores.
- A primeira pessoa foi capturada no viewport. Os ensaios de toque emulado continuam na orbital no Linux.
- Dívida de tecido da 1.3.5.2.1 permanece registrada e não foi reaberta.

## Como retomar

```bash
cd DynamicInteraction/game
godot --headless --import
godot --headless -s res://tests/immersive_contracts_test.gd
godot --headless --fixed-fps 60 -s res://tests/player_interface_test.gd
```

---

# ROSE 1.3.5.2 · Adaptive Physical & Cloth Refinement

Branch `rose/adaptive-physical-cloth-refinement-1.3.5.2`. Base `6cad99403ea010c144c78a20a0d3ba2a3907d4b3`. O teste físico da 1.3.5.1.5 no Galaxy S25 reportou roupa atravessando o corpo durante o arraste e pés suspensos após a soltura. [Checkpoint da baseline](https://github.com/greenspyder/Blender/blob/6cad99403ea010c144c78a20a0d3ba2a3907d4b3/CHECKPOINT.md)

## Acomodação da perna após soltar

A memória horizontal da baseline gravava a cadeia inteira quando qualquer parte do corpo estava apoiada. Uma perna sustentada no ar pela pega podia permanecer sustentada pela referência depois de soltar. Agora cada perna tem uma memória provisória própria. A confirmação exige baixa velocidade e apoio distal, ou abertura perto da altura da referência atual com o corpo apoiado. Diante de elevação, a memória verifica apoio distal e o esforço de joelho. Apoio insuficiente persistente reduz gradualmente a influência da captura. O Active Body continua fornecendo forças e torques pelo alvo corrente, com gravidade e limites articulares do rig. As poses personalizadas continuam guiadas pela Dynamic Pose Reference.

Em um segundo ensaio, só voltar à altura de referência deixava a Rosé de costas com o pé no ar, pois essa referência já ficava acima do piso. Na perna deliberadamente elevada pelo jogador, o Active Body reduz temporariamente a autoridade apenas daquela cadeia, com sua rampa normal de ganho. A gravidade acomoda o membro e a memória recaptura a configuração quando o contato distal está estável. Ao fim da janela de acomodação, a cadeia retoma a autoridade prevista pela postura atual.

O teste de toque emulado elevou a perna nas posturas de costas e de bruços. A candidata terminou com folga de até 4,1 mm entre colisor do pé e piso nas quatro combinações. O maior passo do pé foi 12,8 mm por tick. A abertura lateral intencional foi preservada nos quatro cenários do ensaio existente, e passou a sonda de contato da pele e dos volumes.

## Contato e arraste do vestuário

O alvo do dedo já era limitado pelo raio da câmera, mas a passagem para peça solta recolocava um deslocamento calculado em relação à posição do toque inicial. O controlador agora passa o alvo no mundo para a pega baricêntrica do XPBD e respeita a normal do piso e a espessura do material. A transferência continua usando a superfície apresentada e a velocidade da peça vestida.

Cada iteração do XPBD ainda distribui a correção local pelos pesos da superfície. Agora os vetores de contato com a pele também produzem uma pequena translação comum do reticulado. Direções opostas se cancelam. O limite por iteração usa o mesmo comprimento relativo ao reticulado que a correção localizada. A translação conserva a forma já resolvida. A ordem de acabamento de costura e projeção no piso e a quantidade de iterações foram conservadas.

A etapa final limita o avanço conjunto do reticulado solto antes da reconstrução das velocidades. A escala é proporcional à margem de amostragem da peça e ao intervalo de integração. Se o ponto mais rápido excede o limite, todos os pontos avançam pela mesma fração. O desenho usa o próprio estado do solver. Passaram os ensaios de contato com a pele, integridade do tecido e 20 restaurações por perfil.

### Alternativas testadas

- Varredura contínua após a última redistribuição reduziu interseções, mas o alongamento P99 excedeu 2× em vários cenários. Manteve-se a varredura em espaço relativo na primeira iteração.
- Reduzir apenas a velocidade da pega aumentou o pico de penetração em parte dos casos. Aumentar a frequência de reajuste das cápsulas de 18 para 30 ou 60 Hz teve resultados mistos. A etapa mantém o relógio existente, sem aumentar substeps ou a densidade da malha.
- Ajustar apenas o histórico dos volumes, projetar a pega pela malha apresentada e limitar a translação comum tiveram pouco efeito no maior passo. Subtrair toda a translação comum da velocidade aumentou a frequência de interseções. Subpassos sob carga aumentaram o maior passo ou o custo. Aumentar a pressão profunda elevou a penetração em cenários da Rosé.
- A aproximação elíptica por região usa amostras da superfície skinned. Se os picos residuais aparecerem no Android, o ensaio de triângulos permite avaliar mudanças locais na cobertura do contato antes de ampliar a malha de colisão para o corpo inteiro.

## Contratos para continuidade

| Módulo | Responsabilidade |
|---|---|
| `rig/active/active_body.gd` e `segment.gd` | Contatos físicos e limites dos segmentos. O Active Body aplica forças e torques e publica o esqueleto apresentado. |
| `gameplay/gameplay.gd`, Action Composer e Dynamic Pose Reference | Selecionam e compõem a referência postural. A memória regional ajusta apenas a referência automática após o compositor. A pose personalizada segue a intenção selecionada. |
| `rig/active/postural_memory.gd` | Confirma ou reduz o peso de uma referência de perna por lado. Usa altura em relação à intenção atual, contato, velocidade e esforço. Os ângulos passam pelos limites de captura e aplicação. |
| `cloth/body_envelope.gd` | Usa a pele apresentada para atualizar os volumes têxteis. Mantém transform atual e histórico para a varredura relativa. Os volumes rígidos do corpo são ajustados na inicialização. |
| `cloth/controller.gd`, `worn_layer.gd` e `loose_garment.gd` | Mantêm estados vestido, solto e restaurado. A mesma pega do usuário acompanha a transição. Apenas a peça desprendida é retirada da simulação vestida. |
| `cloth/xpbd.gd` | Integra partículas, massa por área, arestas, volumes, costuras e contatos. Resolve tecido vestido e solto sem escrever nos ossos. |

Para estender, mantenha entrada e perfil independentes do personagem. Exercite `unsupported_leg_release_test`, `horizontal_leg_release_test`, `full_body_contact_test`, `cloth_skin_sweep_test`, `loose_integrity_test` e `wardrobe_recovery_touch_test`. O perfil `mobile_physics_profile.gd` usa toque emulado e mede tempo de CPU do host. FPS e coerência percebida no S25 exigem validação física.

## Execução e migração

A entrada da aplicação é `DynamicInteraction/game/gameplay/main.tscn`. O tick da cena passa pela pose de referência e pela memória regional, depois pelo Active Body. O Active Body aplica as forças aos segmentos e apresenta o esqueleto físico. O controlador têxtil consome essa pose e seus volumes de contato, ajustando a malha do tecido depois do corpo. Alterações de gesto devem passar pelo controlador ou pela referência apropriada antes de chegar ao solver.

Na roupa vestida, as partículas são conduzidas pelo ajuste ao esqueleto. No desprendimento, a malha apresentada e as velocidades dos pontos vestíveis alimentam o reticulado tetraédrico. O toque continua pela mesma amostra baricêntrica. O XPBD resolve pega, distâncias, forma, costuras, volume e colisões. O acabamento verifica o piso, limita o avanço conjunto e reconstrói velocidades. A restauração pelo catálogo encerra a peça solta e reativa a peça vestida.

Aplique novas restrições na fase correspondente e compare penetração, frequência, alongamento e deslocamento no ensaio inteiro. Uma redução de penetração acompanhada de deformação maior pode deslocar o problema para a malha visível. Os ensaios de contato sobre triângulos reais são sondas de diagnóstico executadas separadamente do tick de gameplay.

A partir da raiz do repositório, com Godot 4.7.2 disponível em `PATH`:

```bash
cd DynamicInteraction/game
godot --headless --import
godot --headless --fixed-fps 60 -s res://tests/unsupported_leg_release_test.gd
godot --headless --fixed-fps 60 -s res://tests/horizontal_leg_release_test.gd
godot --headless --fixed-fps 60 -s res://tests/full_body_contact_test.gd
for profile in rose buburosto; do
    godot --headless --fixed-fps 60 -s res://tests/cloth_skin_sweep_test.gd -- "$profile"
    godot --headless --fixed-fps 60 -s res://tests/loose_integrity_test.gd -- "$profile"
    godot --headless --fixed-fps 60 -s res://tests/wardrobe_recovery_touch_test.gd -- "$profile" 20
    godot --headless --fixed-fps 60 -s res://tools/mobile_physics_profile.gd -- "$profile"
done
python3 tools/validate_gameplay.py --test-timeout 240 --output /tmp/rose-1352-regression
```

Para a comparação pareada, execute os probes em cópias separadas da baseline e da candidata e use um `XDG_DATA_HOME` novo por execução. Os probes de tecido e desempenho aceitam `base` depois do perfil para registrar a baseline sem os critérios da candidata. O workflow registra as mesmas sequências e os logs brutos. Para capturas do viewport, siga as variáveis de ambiente dos workflows e use o renderizador GL Compatibility.

## Comparação no Godot 4.7.2

Execução pareada da 1.3.5.1.5 e do código validado `01f09b9ca5677fd463e94a5564d156b7ae24b016` no mesmo runner Linux, com os gestos emulados pela entrada de tela da cena principal. [Execução](https://github.com/greenspyder/Blender/actions/runs/46747914538) · [Medições](https://github.com/greenspyder/Blender/actions/runs/46747914538/artifacts/15540917107)

A folga é a distância assinada entre o colisor do pé e o piso 3,5 s após soltar. Valor negativo indica sobreposição. O passo é o maior deslocamento do pé entre ticks durante a acomodação.

| Personagem | Postura | Folga final, mm | Maior passo, mm |
|---|---|---:|---:|
| Rosé | De costas | 480,14 → -1,67 | 6,44 → 11,11 |
| Rosé | De bruços | 422,37 → 0,85 | 6,32 → 12,72 |
| BUBUROSTO | De costas | 364,53 → -1,80 | 7,93 → 12,00 |
| BUBUROSTO | De bruços | 405,88 → 4,04 | 5,75 → 11,91 |

A sonda de vestuário mede as interseções entre a superfície desenhada da peça e os triângulos da pele. A frequência conta amostras com mais de 5 mm de penetração. Entradas contam transições de amostras antes fora da pele. Alongamento é o pior P99 da razão entre a aresta e a sua medida original.

| Personagem | Gesto | Amostras acima de 5 mm | Quadros acima de 5 mm | Entradas | Pico, mm | Alongamento P99 |
|---|---|---:|---:|---:|---:|---:|
| Rosé | lento | 104 → 100 / 11820 | 5 → 4 / 30 | 43 → 41 | 104,35 → 95,69 | 1,12 → 1,12 |
| Rosé | rápido | 175 → 142 / 35296 | 32 → 32 / 32 | 21 → 18 | 36,30 → 33,36 | 1,15 → 1,15 |
| Rosé | queda | 161 → 98 / 12608 | 6 → 4 / 32 | 100 → 42 | 93,62 → 98,69 | 1,19 → 1,13 |
| BUBUROSTO | lento | 186 → 168 / 3751 | 31 → 31 / 31 | 25 → 15 | 22,47 → 22,21 | 1,18 → 1,17 |
| BUBUROSTO | rápido | 116 → 93 / 4000 | 17 → 9 / 32 | 19 → 14 | 46,04 → 49,98 | 1,28 → 1,27 |
| BUBUROSTO | queda | 84 → 53 / 3872 | 16 → 13 / 32 | 29 → 23 | 41,63 → 44,57 | 1,14 → 1,15 |

O perfil executa seis gestos e restaurações com 720 amostras por personagem. Os tempos são em milissegundos de trabalho do host Linux. O passo máximo da partícula é em milímetros.

| Personagem | Tick médio | Tick P95 | Tick P99 | Tecido P95 | Contato P95 | Desprendimento máximo | Passo máximo |
|---|---:|---:|---:|---:|---:|---:|---:|
| Rosé | 11,50 → 11,28 | 21,33 → 21,39 | 22,33 → 21,94 | 20,30 → 20,39 | 11,72 → 11,41 | 43,33 → 43,21 | 95,96 → 92,60 |
| BUBUROSTO | 14,22 → 13,63 | 36,81 → 36,78 | 39,50 → 39,60 | 35,08 → 34,91 | 25,30 → 24,89 | 41,99 → 42,66 | 84,22 → 71,26 |

## Entrega e limitações

- **Automatizada em Linux.** 65/65 execuções de gameplay e 162/162 verificações de scripts. Inclui sessão prolongada, contato com piso e plataforma, toque emulado, retenção de abertura intencional e restauração do catálogo. [Relatório](https://github.com/greenspyder/Blender/actions/runs/46747914538/artifacts/15540688348)
- **Visual em Linux.** Capturas do viewport do Godot na cena principal, durante o arraste e na soltura de perna. [Vestuário na 1.3.5.1.5](https://github.com/greenspyder/Blender/actions/runs/46747914538/artifacts/15542381035) · [Vestuário na 1.3.5.2](https://github.com/greenspyder/Blender/actions/runs/46747914538/artifacts/15541462382) · [Pernas na 1.3.5.1.5](https://github.com/greenspyder/Blender/actions/runs/46722491528/artifacts/15529290306) · [Pernas na 1.3.5.2](https://github.com/greenspyder/Blender/actions/runs/46722491528/artifacts/15528465144)
- **Pacote.** 223 entradas e 40.456.571 bytes. CRC, conteúdo em relação ao commit e extração conferidos. A importação limpa no Godot 4.7.2 abriu a cena principal de Rosé e BUBUROSTO. O `project.godot` fica na raiz. Para reproduzir, execute `python3 DynamicInteraction/package_integration.py --refinement --ref 01f09b9ca5677fd463e94a5564d156b7ae24b016`.
- **Android físico.** A baseline teve teste físico no Galaxy S25. A revisão final ainda depende do teste de Lucas no aparelho.

Todos os seis ensaios tiveram menos amostras de interseção acima de 5 mm. O total foi de 440 para 340 na Rosé e de 386 para 314 na BUBUROSTO. O maior passo das partículas também caiu nos dois perfis. Três cenários tiveram picos isolados maiores, mesmo com menos amostras e quadros penetrados. São a queda da Rosé (93,62 → 98,69 mm), o arraste rápido da BUBUROSTO (46,04 → 49,98 mm) e a queda da BUBUROSTO (41,63 → 44,57 mm). No arraste rápido da Rosé houve interseções em todos os quadros amostrados nas duas edições. O perfil Linux mede custo comparativo e deixa a responsividade e a aceitação visual no S25 para o teste físico.

SHA-256 do ZIP

`b4cdce8e7e70c4149c02066d6683bbf58b32edc1c9fa044d3a308b620b8bf409`
