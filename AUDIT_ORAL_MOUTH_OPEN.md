# Auditoria — onde está a boca aberta em `burnice_blow.blend`

**Date:** 2026-12-08. **Branch:** `rose/buburosto-phase-2-2-refinement`. **Personagem:** Burnice (`rig.002`). A BUBUROSTO não foi editada. Nada foi implementado no jogo. O `.blend` não foi gravado.

Este arquivo corrige a leitura de que a auditoria anterior teria deixado de fora uma ação com a boca aberta. Não corrige a medida de `kat.001`: essa medida se confirma. `AUDIT_HYBRID_ORAL.md` continua valendo para o corpo da ação. O ponto que este arquivo substitui é só a dúvida "a boca abre nalguma ação que o export não levou".

Fonte: a mesma cópia de `blender-models/burnice_blow.blend` (445 595 791 bytes, SHA-256 `93d9d890fe2102f59e021f251a66d8c504a835faa61e9def9213a084f125443e`). Blender 4.5.3 LTS. As 129 ações foram lidas pelas fcurves do slot (o channelbag tem o mesmo número de curvas que `action.fcurves`: em `kat.001`, 3978 e 3978).

## Resultado

Nenhuma ação abre a boca. Não houve bake de teste de uma ação "com a boca aberta" porque essa ação não está no arquivo.

O que o arquivo mostra ao abrir é a cena `chars`, quadro **772**, faixa **540–845**, câmera `Dolly_Camera`. `rig.002` está com a ação ativa `kat.001` (quadros 0–594), já depois do fim, então o quadro 772 segura a pose final. Os dois strips NLA são stashes mudos (`juri.005`, `juri.008`).

## As 129 ações

Só 12 ações têm curvas em ossos de cara (`jaw`, `jaw_master`, `lip`, `tongue`, `chin`, `teeth`, `mouth`). São as cópias do corpo:

| Ações | Curvas de cara | Movimento |
|---|---|---|
| `kat`, `kat.001`, `kat.002`, `kat.003`, `sam` | presentes | delta < 1e-4 em todas. `DEF-jaw` e `jaw_master` ficam no quaternion identidade |
| `juri`, `juri.002`, `juri.005`, `juri.006`, `juri.007`, `juri.008`, `juri.physics` | 267 curvas, 27 ossos | o maior delta é `jaw_master_mouth` location, 0 a 0,00546 m. O resto da cara é identidade |
| `juri.003` | 0 curvas | vazia |
| as outras 116 | nenhuma curva de cara | objetos de cenário, câmera, cabelo, `coc` |

Nenhuma ação tem curva `DEF-` de `jaw` / `lip` / `tongue` / `chin` / `teeth` com delta acima de 1e-4. Nenhum mesh do arquivo tem shape key (0 de 660). Não há curva fora de `pose.bones` com `jaw`, `lip`, `mouth` ou `key_block`.

Pose avaliada em `rig.002` (constraints ligados), distância entre `DEF-lip.T.L` e `DEF-lip.B.L`:

| Pose | Distância dos lábios | `DEF-jaw` contra `DEF-spine.006` |
|---|---|---|
| quadro 772, como o arquivo abre (`kat.001` segurada) | 20,6 mm | 94,80° |
| sem ação (repouso) | 20,6 mm | 94,80° |
| `kat.001` quadros 0 / 360 / 543 / 594 | 19,4 / 20,7 / 20,6 / 20,6 mm | 94,80° nos quatro |
| `juri` quadros 1 / 40 / 120 / 200 / 242 | 12,8 mm nos cinco | 95,27° nos cinco |

Os 94,80° não são a boca a abrir. São o ângulo de repouso entre os eixos dos dois ossos, e não muda de quadro para quadro. `jaw_master` no quadro 772 está em quaternion `(1, 0, 0, 0)` e euler zero. O 1 mm de variação em `kat.001` acompanha o corpo; a rotação do queixo não entra. Em `juri` a distância é menor e também fica parada — a ação não abre nem fecha ao longo do tempo.

Os controles `lip.T` / `lip.B` medem a mesma distância que os `DEF-lip` correspondentes. A cara chaveada está no repouso.

## O que pode ter sido visto no arquivo

Não é uma ação da Burnice.

Há um mesh chamado `mouth` (33 verts, 24 faces, sem shape key, sem ação). Extensão local 20,2 × 107,6 × 33,9 mm. Está visível, na coleção `ceasar`, filho de `rig.001` no osso `head`. `rig.001` usa `kat.002`, não é o `rig.002` da Burnice. `rig.002` não tem esse filho. Os filhos de mesh do `rig.002` são `head.002` e `decal.001`.

O export da auditoria anterior ficou só com `rig.002`, `body.011` e `head.002`. O mesh `mouth` não entrou porque não pertence a esse rig, e mesmo que entrasse não teria animação.

## Por que o export anterior não tem a boca aberta

O export usou a ação ativa, `kat.001`. Ela não foi cortada pelo NLA: os strips estão mudos. A faixa 540–845 da cena também não esconde uma abertura — a ação inteira, 0–594, foi a que se mediu, e a cara não se mexe.

Não houve ação com a boca aberta para ativar, nem stash mudo que a contivesse. `juri.005` e `juri.008`, os stashes, são as cópias de `juri` medidas acima.

## Como a boca funciona neste rig, e como bake/export a levariam

Mecanismo, medido no arquivo: a boca é osso, não morph. `DEF-jaw` é filho de `ORG-jaw_master`. Os `DEF-` de deformação são puxados por constraints (`COPY_TRANSFORMS` 146, `STRETCH_TO` 22, `COPY_SCALE` 2 no conjunto dos `DEF-`). Há 144 drivers, quase todos em `MCH-`. Sem uma chave em `jaw_master` ou `jaw`, o bake visual grava o repouso.

Quando existir uma chave de boca, a configuração no Blender é esta. Nada disto foi executado agora, porque não há chave para assar.

1. Na pose, quem abre é o controle Rigify `jaw_master` (rotação). `jaw`, `lip.T`, `lip.B` e `jaw_master_mouth` são os outros controles da mesma região. Chavear o `DEF-jaw` à mão não chega ao Godot como movimento se a curva continuar identidade e o constraint for o que manda — o que vale é a pose visual depois do constraint.
2. Em `rig.002`, Action ativa = a ação que tem essa chave. Os strips NLA `[Action Stash]` ficam mudos, para não substituírem a ação.
3. Bake da ação com visual keying, só ossos deform, constraints limpos depois do bake, sobre uma ação nova. Ossos de boca a incluir: `DEF-jaw`, `DEF-jaw_master`, `DEF-jaw.L`, `DEF-jaw.R`, `DEF-chin`, `DEF-chin.001`, `DEF-lip.T.L`, `DEF-lip.T.R`, `DEF-lip.B.L`, `DEF-lip.B.R` e os `.001` de cada um, `DEF-tongue`, `DEF-tongue.001`, `DEF-tongue.002`, `DEF-teeth.T`, `DEF-teeth.B`. Sem esses nomes no bake, a cara volta ao repouso.
4. Antes do glTF, reparar os pais `DEF-` como `tools/export_burnice.py` (`reparent_like_shipped_model`, `burnice_bone_parents.json`). No Rigify, `DEF-jaw` e os lábios descem de um `ORG-` / `MCH-`. O exportador de deform bones não leva esses pais, e o queixo cai na raiz da armature com uma translação grande. O mapa do jogo prende o braço ao peito e a coxa à pelve; a boca tem de ir no mesmo passe.
5. Export glTF 2.0 (o teste anterior usou Blender I/O 4.5): deform bones only, sampling forçado, passo 1, ação ativa, eixo Y para cima, sem limitar à faixa 540–845 da cena. Sem shape key — não existe nenhuma para exportar. No Godot o `AnimationPlayer` lê os canais `DEF-jaw` e `DEF-lip.*`. Um clipe sem esses canais a variar não abre a boca.

O Active Body continua a ser a única autoridade do corpo no código atual. Um clipe assado, se um dia a chave existir, entra como intenção no `request`, não como um segundo motor. Isso já está proposto em `AUDIT_HYBRID_ORAL.md` e não muda com este achado: a cara dessa proposta continua de fora, porque as chaves de cara que existem valem zero.
