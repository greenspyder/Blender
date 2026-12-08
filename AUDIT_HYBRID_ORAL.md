# Auditoria — animação `oral` (`kat.001`) e proposta híbrida

**Date:** 2026-12-08. **Branch:** `rose/buburosto-phase-2-2-refinement`. **Personagem:** Burnice only. A BUBUROSTO não foi editada. O híbrido não foi implementado. O Active Body continua a ser a única autoridade motora do corpo.

Fonte: `blender-models/burnice_blow.blend` (Git LFS, 445 595 791 bytes, SHA-256 `93d9d890fe2102f59e021f251a66d8c504a835faa61e9def9213a084f125443e`), lido a partir de uma cópia. O `.blend` original não foi gravado. Blender 4.5.3 LTS. Godot 4.7.2. O GLB de teste ficou fora do repositório (`kat001_def.glb`, 5 163 768 bytes).

A auditoria parcial interrompida está confirmada onde se sobrepõe, e corrigida num ponto: `kat.001` tem fcurves em ossos `DEF-`, mas nenhuma delas se move.

## O que a ação contém

Cena `chars`, 24 fps, faixa de reprodução **540–845**. `rig.002` (escala 1,0205, 924 ossos, 177 deform) tem a ação ativa `kat.001`. O NLA está ligado, mas as duas faixas são stashes mudos (`juri.005`, `juri.008`, quadros 1–242). Não há NLA a tocar a performance.

`kat.001`: quadros **0–594** (24,75 s), 3978 fcurves.

| Grupo | Fcurves de transformação | Keypoints | Movimento |
|---|---|---|---|
| Ossos `DEF-` | 1730 (location 519, quaternion 692, scale 519) em 173 ossos | 2930 | Nenhum. As 1730 curvas variam menos de 1e-4 |
| Controlos Rigify | 2248 | 69745 | Todo o movimento |

Os ossos `DEF-` são puxados por constraints: `COPY_TRANSFORMS` 146, `STRETCH_TO` 22, `COPY_SCALE` 2. A armature tem 144 drivers (126 `MCH-`, 14 `ORG-`, 4 `DEF-`). Sem bake, o Godot receberia as curvas `DEF-` paradas e o corpo não se mexia.

Não há shape keys em `body.011` (6792 verts), `head.002` (1542) nem nas outras malhas presas a `rig.002`. A boca não é um morph.

Controlos com mais amplitude (soma das variações das curvas): `hand_ik.L` 7,34, `hand_ik.R` 6,46, `upper_arm_ik.L` 5,35, `root` 3,57, `torso` 2,56, `foot_ik.R` / `foot_ik.L` ~2,1, `head` 1,78, `chest` 0,88, `hips` 0,77. Os controlos de cara (`jaw`, `jaw_master`, `lip.*`, `tongue`, `chin`, `tweak_tongue`) têm 279–310 chaves cada e variação **0**. Estão chaveados e parados.

Pose avaliada (constraints ligados), ossos `DEF-`:

| Fase | Quadros | O que acontece |
|---|---|---|
| Aproximação | 0–48 | A pelve sai de `(0, 0,05, 1,015)` e anda ~1,6 m em X. A cabeça continua alta (z ≈ 1,55) |
| Pausa | 48–216 | Pose congelada. Quase não há chaves de controlo entre 60 e 210 |
| Descida | 210–360 | A pelve desce de z 0,96 para 0,13. Aos 360 o eixo da cabeça já não é vertical: `(-0,402, -0,833, 0,380)` |
| Pose baixa | 363–594 | Pelve em z ≈ 0,065. A cabeça, no referencial da pelve, mexe 6,7 / 50,9 / 58,4 mm e até 26,4° em relação ao primeiro quadro desta fase |

A boca não abre. `DEF-jaw` no referencial de `DEF-spine.006` fica a 0,16° e no mesmo offset local `(-0,0, -7,07, 5,99)` cm nos quadros 0, 48, 240, 360, 384, 420, 480, 543, 570 e 594. A língua não sai do sítio. A distância `DEF-lip.T.L`–`DEF-lip.B.L` passa de 19,0 mm no quadro 0 para 20,2 mm e aí fica. O movimento da “boca” visto no mundo é a cabeça a ir com o corpo, não um queixo a abrir.

A faixa 540–845 da cena só apanha os últimos 54 quadros da ação e depois segura a pose final até 845. Dar play na cena gravada não mostra a aproximação nem a descida.

## Bake e exportação para o Godot

O teste, só em memória, ficou com `rig.002`, `body.011` e `head.002`, ação ativa `kat.001`, NLA removido. Export glTF 2.0 (Blender I/O v4.5.48): deform bones only, sampling forçado, passo 1, ação ativa, sem cortar pela faixa 540–845, eixo Y para cima.

O GLB tem 180 nós, 2 malhas com pele (`JOINTS_0` / `WEIGHTS_0`), 1 skin de 177 juntas, 0 morphs, 1 animação `Animation`. 531 canais (177 ossos × translação, rotação e escala), tempo 0–24,75 s, 595 amostras. A translação de `DEF-spine` no GLB varre `(1,5769, 0,9986, 0,5966)` m, o mesmo deslocamento medido no Blender (eixos trocados pelo Y-up). A rotação de `DEF-spine.006` chega a 34,2° contra o quadro 0. As translações locais de `DEF-spine.002` e `DEF-spine.006` são 0: o tronco mexe pelas rotações da cadeia.

Godot 4.7.2, projeto à parte, importou o GLB. O `AnimationPlayer` tem uma animação `Animation` de **24,75 s** e **428 tracks**, incluindo `DEF-spine` … `DEF-spine.006`, `DEF-jaw`, `DEF-jaw_master` e `DEF-hand.L`. Abriu com 0 `SCRIPT ERROR`. Os avisos de RID do renderer dummy na saída não são falha de importação.

A hierarquia exportada não é a do jogo. A coluna fica certa: `DEF-spine` → `.001` → `.002` → `.003` → `.004` → `.005` → `.006`. `DEF-upper_arm.L`, `DEF-thigh.L`, `DEF-shoulder.L`, `DEF-jaw`, `DEF-jaw_master`, `DEF-tongue` e `DEF-breast.L` ficam filhos de `rig.002`, porque no Rigify o pai deles é um osso `ORG-` que o exportador de deform bones não leva. O movimento desses ossos vai numa translação de cerca de 1,3–1,5 m. O mapa em `rig/burnice.tres` prende o braço ao peito (`DEF-spine.002`) e a coxa à pelve (`DEF-spine`). Este GLB não pode substituir `assets/burnice.glb`. Um bake de produção tem de reparar os pais `DEF-` como `tools/export_burnice.py` já faz, e só depois amostrar a pose visual nessa hierarquia.

Conclusão: a animação **pode ir para o Godot**, desde que seja amostrada nos ossos `DEF-`. As fcurves `DEF-` cruas não chegam. O ficheiro de teste prova a amostragem e a leitura no `AnimationPlayer`. Falta o reparo de pais para coincidir com o esqueleto que o jogo já usa.

## Loop

`kat.001` não fecha. Quadro 0 contra 594, na pose avaliada: `DEF-hand.L` a 1,933 m e 261,9°, `DEF-spine.006` a 1,520 m e 173,6°. A auditoria parcial (2,07 m / 179,85°) é a mesma conclusão noutro conjunto de ossos. Não há quadro de retorno.

Uma busca no mundo só encontra erro zero na pausa (quadros 186–222, 1,5 s). Isso é um congelamento, não um ciclo.

Na fase baixa, no referencial da pelve, a janela que melhor fecha é **543–588** (1,875 s): 1,02° e 4,7 mm no máximo entre cabeça, queixo, mão e `DEF-spine.003`, diferença de lábios 0. A cabeça oscila cerca de 4 cm em Z local dentro dessa janela. Serve como um bob curto. Não abre a boca. Não inclui a descida.

Uso proposto, sem implementar:

- **One-shot** para a entrada: quadros 0–360 (aproximação, pausa, descida). A pausa 60–210 pode ser cortada; não tem chaves.
- **Ciclo** só depois de ela estar baixa: 543–588, no referencial da pelve, como o bob da estação. 363–594 pode ser a performance inteira, mas essa faixa não fecha (a cabeça no fim não repete o quadro 363).
- Não fazer loop de 0–594.

A entrada está em espaço de cena (a pelve anda ~1,6 m). No jogo a estação é local. O clipe tem de ser lido em ângulos relativos à pelve, não como translação de mundo, senão ela sai do sítio.

## Proposta de integração híbrida

Não está no código. O Active Body mantém-se o único motor. O clipe só fornece a intenção que o solver já consome.

**O clipe dá o estilo.** Entrada (0–360, one-shot) e bob (543–588) nos ossos que realmente se mexem: raiz, coluna, membros. A cara não entra — as chaves existem e valem zero, e `DEF-jaw` não se separa da cabeça. `rig/burnice.tres` já nomeia `facial_channels` `jaw` → `DEF-jaw_master` e `gaze` → os olhos; hoje ninguém os conduz, e esta ação também não.

**A simulação fica com a interação.** A peça, o contacto e o morph de abertura (`opening_morph.gd`) continuam a abrir a boca, porque o clipe não o faz. A mão agarrada continua em `apply_grip` (`adult_interaction.gd`); a mão do clipe é só o repouso da performance. O apoio e o equilíbrio continuam a segurar a descida no chão.

**Quem escreve o osso.** Dois sítios apagam ou cobrem um clipe tocado cedo:

- `full_body_pose.gd` `apply` chama `reset_bone_poses()` em cada quadro e depois escreve a referência.
- `active_body.gd` `present` reescreve só os `MASS_SEGMENTS` a partir da física, e reparte o pescoço. Os ossos de cara não estão nessa lista, por isso um `reset_bone_poses()` deixa-os no repouso.

O caminho que não cria um segundo motor: amostrar o clipe para o `request` que `gameplay.gd` já manda na `oral` (ângulos da pelve, da coluna, da cabeça e dos braços). A física integra, e `present` continua a ganhar. Um `AnimationPlayer` directo nos `MASS_SEGMENTS` seria apagado no quadro seguinte. Ossos fora dessa lista (queixo, lábios, língua, olhos) só valem a pena escrever depois do `present` se um clipe futuro os mover. Neste, escrever isso não muda a cara.

**Peso.** `clip_weight` a 0 em `free`. Ao escolher `oral`, a entrada corre uma vez com peso 1 no `request`, durante o fade que já existe. No fim, 0,3 s de mistura para o bob, com peso menor na cabeça, para o pedido de pitch e o puxão da coroa ainda poderem desviar. Se `auto_hold` ou um form (`F3` na cabeça, grip na mão) tomar essa região, o peso do clipe aí vai a 0. A peça e o morph de abertura não leem o clipe.

**Ficheiros, quando o dono mandar implementar.** Nenhum foi alterado nesta auditoria.

- Um clipe novo, à parte de `assets/burnice.glb`, com os pais `DEF-` já reparados.
- Leitura do clipe no sítio que monta o `request` da `oral` em `gameplay.gd` (`tick` para a base de chão). `low_front` é outra base (squat, `adjust_reference`); não reutilizar o mesmo world-space da descida.
- `sex_positions.gd` só como o gatilho da estação (`oral`, base 6). Não precisa de uma ação nova para a peça.
- `opening_morph.gd`, `adult_interaction.gd` e `active_body.gd` ficam donos do contacto, da boca e do corpo. Não se acrescenta solver.

**Transição.** Seleccionar `oral` dispara o one-shot. O fade cobre o primeiro segundo. No fim da entrada, mistura para o bob. Sair da `oral` leva `clip_weight` a 0 na recuperação que já existe, e o `request` volta ao de `free`.
