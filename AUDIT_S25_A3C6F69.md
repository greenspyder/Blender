# Auditoria S25 — ZIP `a3c6f69` (commit `4804c0c`)

**Data:** 2026-12-08 · **Checkout auditado:** `~/workspace/rose-1.4.10/phase-2-1-2/proj-audit-a3c6f69/`, detached HEAD **`4804c0c`** (fetch confirmado: `4804c0c`, `a3c6f69`, `5fba763`, `5ce98b7`, `2907822`, `4194793`, `66dd2e6`, `7376bd8`)
**Personagem:** Burnice (confirmado no boot: `character=burnice`). BUBUROSTO intacta, nada dela foi alterado.
**Método:** dois auditores independentes (interação/contato; poses + geometria Blender) + um verificador independente, cada um com as suas próprias sondas SceneTree (Godot 4.7.2, `--headless --fixed-fps 60`, um processo por vez, janela ≥ 10 s após o assentamento) e parser `.blend` próprio por streaming (sem Blender). **Nenhum código do jogo foi modificado, nenhum commit, nenhum ZIP, nenhuma suíte rodada.** Sondas em `/tmp`, fora do repo.
**Relatórios de trabalho:** `AUDIT_S25_A3C6F69_findings_A_interaction.md` (defeitos 1, 2, 5, 6), `AUDIT_S25_A3C6F69_findings_B_poses_blender.md` (defeitos 3, 4), `AUDIT_S25_A3C6F69_verification.md` (verificação independente).
**Headless mede; o Galaxy S25 é o juiz — nenhum número aqui é aprovação no aparelho.**
**Print do dono:** `~/workspace/user/files/1796763361545_29_f8o0.jpeg` (lido): Burnice de frente em `chest_close`, peça na vertical entre os seios com a massa maior em cima e a haste descendo até à pelve; seios separados, sem se fecharem ao redor da peça; pele pálida; seios separados; barriga inchada; pescoço longo.

## Veredito geral

**Os 6 defeitos têm causa encontrada no código e confirmada por medição independente: 7 afirmações CONFIRMADAS, 3 PARCIAIS, 0 NÃO CONFIRMADAS.** O defeito mais grave é o da mira (defeito 3): a haste está invertida 180° em todas as poses vaginais — a peça **não engaja** em nenhuma delas, e o "mira 1,2°" do refazimento foi medido contra o eixo invertido. Os defeitos 1, 5 e 6 têm a mesma raiz: o gesto chega ao driver, mas os morphs que o driver deveria mover **não existem** (só 5 morphs no `morph_cache` da Burnice: `VaginaOpen`, `breast_press_l`, `breast_press_r`, `hip_press`, `mouth_open`) ou são pequenos demais e empurram na direção errada. O defeito 4 tem veredito dividido: o dono está meio certo — a geometria existe em 3 arquivos de cena, mas não no modelo-base nem no jogo; ânus não existe em nenhum arquivo.

| # | Defeito | Veredito |
|---|---|---|
| 1 | F2 (juntar os seios) não funciona | **Causa encontrada** (cadeia funciona; morph de 6,1 mm para fora; sem canal de junção; mãos afastam-se) |
| 2 | Peça ainda aponta para baixo (`chest_close`) | **Causa encontrada (parcial)** (haste 73,5° fora do eixo do tórax; ramo vertical apagado; print não reproduzido pelo assentamento headless) |
| 3 | Posições bugadas | **Causa encontrada** (mira invertida 180° nas vaginais; cabeça/mão/yaw/rosto divergem do refazimento) |
| 4 | Sem ânus e vagina; dono quase certo que tinha no Blender | **Dono meio certo** (geometria existe em 3 arquivos de cena, não no base nem no GLB; ânus em nenhum) |
| 5 | Clipping: mãos nos seios não mexem nada | **Causa encontrada** (contato chega ao driver; sem morph de afundamento; palma 106–110 mm atrás da pele) |
| 6 | F5 não abre nem fecha as nádegas | **Causa encontrada (dupla)** (sem canal visual; metas das mãos invertidas) |

---

## 1. Defeito 1 — F2 (juntar os seios) não funciona

**O que o dono viu:** em `chest_close`, juntar os seios não faz nada.

**Veredito: causa encontrada — não é o roteamento; são três falhas a jusante do `pull`, todas medidas e confirmadas pelo verificador.**

### 1.1 O caminho da forma funciona (medido, confirmado)

Em `chest_close` assentada + 10 s: ícones oferecidos `["F2", "F4"]`; linha F2 vertical, 74 mm ao longo do `up` do tórax; `claims_gesture(mid)=true`; `has_gesture=true`; arraste de 85 px → `pull=1,0`; `hand_press_targets` peito E/D `0,015` (= `HAND_DENT_BREAST_CAP`); `hand_shear_targets` `1,0`; `ease_morphs["breast_press_l/r"]=1,0`; peso do morph no nó `1,0` nos dois lados. A cadeia `affordances.gd:216` (`claims_gesture`) → `gameplay.gd:1540` (`start_gesture`) → `affordances.gd:268-276` (`drag_gesture`, F2) → `adult_interaction.gd:2444-2454` (ramo da forma em `_hand_dent`) → `adult_interaction.gd:2476` (`ease_morphs`) → `adult_interaction.gd:2360-2366` (aplicação via `morph_cache`) está **intacta**. (Isto também resolve o P0-1 da `AFFORDANCES_AUDIT.md`: o gesto arranca onde o usuário toca em `4804c0c` — o defeito não se reproduz.)

### 1.2 Por que nada se vê — três causas (confirmadas)

**(a) O morph é minúsculo e empurra para o lado errado.** `breast_press_l/r` tem pico de **6,1 mm a peso 1,0** (medido no boot e confirmado por leitura das `blend_shape_arrays`; verificador: 134 vértices movidos em todas as superfícies, 88 só na superfície 0 — diferença de metodologia, pico e direção idênticos). A separação entre as âncoras dos seios é **155,5 mm** — o deslocamento máximo é ~4% dela, invisível à escala do S25. E a direção é a oposta de "juntar": `_soft_deltas` (`gameplay/opening_morph.gd:195-196, 238-244`) desloca ao longo de `out_l = unit(breast_l − chest_origin)` — **para fora e para a frente** do tórax, afastando cada seio da linha média. "Juntar" exige deslocamento **medial** (para a linha média), de centímetros. O morph, a peso máximo, **infla os seios para fora** em vez de os juntar. (Verificador: direção média dos deltas vs `out`: dot = 1,00.)

**(b) O canal de movimento lateral (shear) não existe.** `hand_shear_values` chega a 1,0 nos dois lados, mas `breast_shear_l/r` **não existem** na malha — a escrita é descartada pelo guarda `if morph_cache.has(smorph)` (`gameplay/adult_interaction.gd:2477-2480`). O único canal lateral que o driver conhece não tem morph para escrever.

**(c) As mãos movem-se para o lado errado.** `chest_goal` (`gameplay/affordances.gd:143-149`): a `pull=1` as mãos ficam a **195,5 mm** (âncoras 155,5 mm) e 56 mm atrás do mamilo. O termo `CHEST_SIDE` empurra cada mão para fora em vez de a puxar para a linha média.

### 1.3 Conserto recomendado

1. Autorar um morph de **junção** por seio (deslocamento medial, para a linha média, com alcance de centímetros medido na malha da Burnice) — o `breast_press_*` atual (6,1 mm para fora) não serve; não reutilizar o sentido dele.
2. Autorar `breast_shear_l/r` (ou ligar o `hand_shear` existente ao morph de junção), para o canal lateral do driver ter onde escrever.
3. Corrigir `chest_goal` (`affordances.gd:148`): o termo lateral deve puxar cada mão **para a linha média** à medida que o `pull` cresce, e o termo `CHEST_IN` deve seguir a **superfície do seio** (parar na pele), não o eixo da câmera.
4. Portão: a `pull=1`, cada seio desloca-se ≥ ~20 mm para a linha média (vértices, não âncoras de osso — as âncoras não se movem com morphs: 155,5 mm antes e depois).

---

## 2. Defeito 2 — Peça ainda aponta para baixo (`chest_close`)

**O que o dono viu (print):** peça na vertical entre os seios, massa maior em cima, haste descendo até à pelve — lida como "ponta para baixo".

**Veredito: causa encontrada (parcialmente) — a peça NÃO segue o eixo do tórax em `chest_close`; e o "1,2° vs 89°" não é uma discrepância, é uma má atribuição.**

### 2.1 Medidas do eixo da haste (assentada + 10 s; `shaft = tip − pivot`)

| Pose | haste vs `inward` pélvico | haste vs vertical | tip − base (Y) |
|---|---|---|---|
| `rear` | **1,2°** | 124,7° | −72,2 mm |
| `chair` | **1,2°** | 146,3° | −105,6 mm |
| `prone` | **1,2°** | 45,0° | +89,7 mm |
| `stand_lean` | **1,2°** | 128,7° | −79,3 mm |
| `oral` | 0,0° vs `inward` oral | 116,2° | −73,5 mm |
| `low_front` | 0,0° vs `inward` oral | 34,9° | +125,4 mm |
| **`chest_close`** | **88,6°** vs `inward` pélvico | **54,5°** | **+73,6 mm** |

Os 1,2° confirmam o re-aim do `a3c6f69` nas quatro poses vaginais. Em `chest_close` a haste mede `(0,000, 0,580, −0,815)`: 54,5° da vertical, **73,5° do `up` do tórax**, **163,5° do `forward` do tórax** (aponta 16,5° para dentro do tórax, quase perpendicular à superfície), tip **21,3 mm ABAIXO** do ponto médio dos seios ao longo do `up` do tórax e **71,9 mm À FRENTE** dele ao longo do `forward` do tórax. (Verificador: números idênticos.)

### 2.2 O 1,2° vs 89°, resolvido

Os dois números medem coisas diferentes e os dois estão certos:

- **1,2°** = haste vs `inward` pélvico (`_anatomical_inward("vaginal")`) nas **poses vaginais**. É o peso 0,98 do `a3c6f69` (`gameplay/adult_interaction.gd:1104-1106`), que só se aplica a `prone`/`rear`/`chair`/`stand_lean`.
- **88,6° (≈89°)** = haste vs `inward` pélvico em **`chest_close`**. A zona de `chest_close` é `"chest"` — nunca entra no ramo vaginal de `_place_attached` (`gameplay/adult_interaction.gd:1049`); o peso 0,98 e o `keep_pitch` (`:1127-1130`) não se aplicam, e o eixo pélvico não significa nada para uma estação de tórax.

O relatório do refazimento ("mira 1,2° em `chest_close`") é uma **má atribuição**: o 1,2° nunca foi medido em `chest_close`. Não há discrepância a reconciliar — há um número medido no sítio errado.

### 2.3 O defeito real e persistente em `chest_close`

O esperado (V11 titjob; comentário de `CHEST_TIP_UP`, `gameplay/adult_interaction.gd:44-49`): haste **paralela ao `up` do tórax**, tip ~78 mm (`0,08 × leg`) **acima** do ponto médio dos seios, em direção ao queixo. Medido: haste a **73,5° do `up` do tórax** e tip **21,3 mm abaixo** do ponto médio. A peça **não jaz entre os seios** — espetam-se para fora do tórax, em direção à câmera.

Causa (`gameplay/adult_interaction.gd:1020-1145`, ramo da estação): o `approach` do tórax é a linha **lente → alvo** (`toward = target − base_rest`, `approach = toward.normalizado()`), nivelado por `_approach_level` (`:1128-1130`). **Não há nenhum termo de eixo do tórax**: o `CHEST_TIP_UP` nunca é usado na colocação (só na linha da F2, `gameplay/affordances.gd:179-186`), e o `standoff` (`push` 0,075, `gameplay/sex_positions.gd:57`) põe o tip **75 mm à frente** do ponto médio dos seios, em vez de acima dele. A estação do tórax mira a câmera, não o tórax. E o ramo vertical dedicado que existia em `d39d7e2` (haste seguia o `up` do tórax, tip 86 mm acima do ponto médio) foi **apagado pelo commit `ed95646`** ("Close the partner grasp and level a downward piece", 2026-12-08 17:23) e substituído pelo caminho genérico com `_approach_level` (ver §3.2).

### 2.4 O print — o que o headless reproduz e o que não reproduz

Perfil de raio da malha da peça (espaço do pivot, medido): ponta (z=−130 mm) **r≈16–17 mm**; haste **r≈25 mm**; base/escroto (z=+10…+50 mm) **r≈45–58 mm**. A ponta é estreita; **a massa gorda é a base**.

No estado assentado headless, a peça projeta-se na câmera da estação como um **tracinho de 23,3 px, tip 23,3 px ACIMA da base** (viewport 400×400) — curta e escorçada, tip para cima. **Isto não reproduz o print** (barra vertical longa, massa gorda em cima). Verificou-se analiticamente que, com a câmera sem rolamento, nenhuma câmera frontal/lateral/de cima/de baixo projeta a haste assentada `(0, 0,580, −0,815)` como uma barra longa com o tip em baixo — a projeção longa com o tip em baixo exigiria o eixo invertido no mundo ou a câmera rodada ~180°. A única janela de tip-para-baixo medida é o **fade de transição**: de `rear` para `chest_close`, aos +30 quadros o tip está **74,3 mm ABAIXO** da base (haste 125,8° da vertical, zona ainda `vaginal`); aos +60 quadros já virou para tip-para-cima (53,4°). Ou seja: o print pode ser um quadro da transição (o dono gravou vídeo), ou um estado que o assentamento headless não reproduz — **não se inventa outra causa**. O que é certo e corrigível independentemente do print é o §2.3: a haste está 73,5° fora do eixo do tórax no estado assentado.

**Achado novo do verificador:** o estado de `chest_close` **depende do caminho de transição** — vindo direto do boot: 73,5° do `up` do tórax e tip −21,3 mm; vindo de `stand_lean`: 87,0° e tip −3,9 mm (a haste em si é idêntica nos dois casos: `(0,000, 0,580, −0,815)`; o que muda é a orientação do tórax/pelve). Medidas de `chest_close` precisam declarar o caminho de chegada. O tip −44 mm do auditor B não se reproduz em nenhuma das duas chegadas do verificador.

### 2.5 Conserto recomendado

Dar à zona `"chest"` um eixo próprio em `_place_attached`: `approach = up` do tórax (tip para o queixo), tip a `CHEST_TIP_UP × leg` acima do ponto médio dos seios ao longo desse `up`, com o `standoff` só como recuo frontal. Restaurar o ramo vertical que o `ed95646` apagou (ou equivalente). Portão: haste vs `up` do tórax ≤ ~10°, tip +78 mm acima do ponto médio ao longo do `up`, em `chest_close` assentada ≥ 10 s (declarar o caminho de chegada). Re-medir também a projeção na tela (a peça tem de se ler como barra vertical com o tip em cima, não como tracinho escorçado).

---

## 3. Defeito 3 — Posições bugadas

**O que o dono viu:** "ainda existem posições bugadas" (sem listar quais).

**Veredito: causa encontrada — a mira está invertida 180° em todas as poses vaginais, e cabeça/mão/yaw/rosto divergem do relatório do refazimento. Verificador: 1 afirmação CONFIRMADA (mira invertida), 3 PARCIAIS (oral, `low_front`, `chest_close`), 1 CONFIRMADA (`prone` rosto).**

### 3.1 Achado central: a mira está invertida em 180°

Em **todas as quatro poses vaginais** (`prone`, `rear`, `chair`, `stand_lean`) a haste aponta para o lado **oposto** ao canal, e o tip fica **fora** da âncora, sem engajar:

| Medida (t+10 s) | Valor |
|---|---|
| Eixo da haste vs `+pelvis.y` (canal real) | **178,8°** |
| Eixo da haste vs `−pelvis.y` | **1,2°** |
| Eixo da haste vs `_anatomical_inward("vaginal")` | **1,2°** |
| `anchor→pelvis-origin` vs `+pelvis.y` (`dotPlus`) | **0,98** em todas as poses |
| Profundidade `_zone("vaginal")` | **−0,045…−0,066 m** (negativa — tip 45–66 mm FORA da âncora; verificador: 40,4–69,5 mm em 10 s) |
| Lateral `_zone` | 0,001 m (tip sobre o eixo, mas do lado de fora) |

**Por que: duas definições contraditórias do mesmo eixo coexistem no código.**

- `_zone("vaginal")` (`DynamicInteraction/game/gameplay/adult_interaction.gd:1545+`) define o "para dentro" da Burnice como **`+pelvis.y`** — com o comentário *"o dot é 0,978 com introitus→origem da pelve, medido na malha; a âncora dela fica a −pelvis.y, então o para dentro é o oposto"*. A medida confirma: o vetor âncora→origem-da-pelve alinha com `+pelvis.y` a **0,98** em todas as poses — `+y` aponta **para dentro** da pelve. (Verificador: `dotPlus` 0,98 nas 4 poses.)
- `_anatomical_inward("vaginal")` (`adult_interaction.gd:907-912`) retorna **`−pelvis.y`** para a Burnice. Foi introduzida em `461d6c4` ("Open contact along the anatomical channel", 2026-12-08 18:11) retornando `+pelvis.y` (consistente com `_zone`) e **invertida para `−pelvis.y` por `7376bd8`** ("Point the Burnice hip channel into the body", 2026-12-08 18:25). O mesmo flip foi aplicado a `OpeningMorph._inward` (`gameplay/opening_morph.gd:294-302`), que escava o tubo do morph `VaginaOpen` ao longo do eixo invertido. `_zone` nunca foi atualizada.
- `a3c6f69` ("Aim the Burnice shaft on her pelvic axis") então pôs `inward_w=.98` para a Burnice em `prone`/`rear`/`chair`/`stand_lean` (`adult_interaction.gd:1097-1102`) e pulou o nivelamento de `_approach_level` nessas poses — mirando a haste com peso 0,98 ao longo do **eixo invertido**. O "mira 1,2°" do refazimento foi medido contra o eixo invertido.
- **Comparação honesta:** antes do refazimento a mira era 146° contra `+pelvis.y` (o refazimento: "era 146°"); depois é **178,8°** contra `+pelvis.y` — a mira **piorou** (146° → 178,8°), não melhorou. Contra `−pelvis.y` ela melhorou (34° → 1,2°) — mas esse é o eixo errado. A régua mudou entre o antes e o depois.
- **Consequência medida:** com a haste apontando para fora, o tip oscila 45–69 mm fora da âncora (o ciclo de `auto_insert` continua rodando, mas nunca entra) — a peça **não engaja** em nenhuma pose vaginal. É a causa-raiz de "posições bugadas" nas poses vaginais, e é o que o S25 do dono mostra.

**Conserto:** unificar as duas definições no eixo correto (`+pelvis.y`, o que `_zone` usa e a geometria confirma): reverter o flip do `7376bd8` em `_anatomical_inward` e em `OpeningMorph._inward` (o tubo do morph passa a ser escavado ao longo do eixo correto), e re-medir a mira contra `+pelvis.y`. Portão: haste vs `+pelvis.y` ≤ ~5° e profundidade `_zone` ≥ 0 (tip dentro da âncora) nas quatro poses vaginais, assentadas ≥ 10 s.

### 3.2 `chest_close`: o ramo vertical foi apagado (`ed95646`)

Em `d39d7e2`, `_place_attached` tinha um **ramo dedicado ao tórax** (correção do dono, S25 round 4): a haste seguia o `up` do tórax (o decote), `tip_at = mid + up*(CHEST_TIP_UP*core.leg − _pose_advance())`, base `looking_at(up, fwd)` — vertical ao longo do tórax, tip 86 mm acima do meio dos seios (`adult_interaction.gd` ~887–902 em `d39d7e2`).

O commit **`ed95646`** ("Close the partner grasp and level a downward piece", 2026-12-08 17:23, dentro da história de `4804c0c`) **apagou o ramo inteiro** e o substituiu pelo caminho genérico com `_approach_level`. Agora `chest_close` cai no ramo genérico de estação: `approach = lens→alvo`, nivelado só se apontar para baixo; tip em `alvo − approach*(standoff−advance)`. Medido: tip **44 mm abaixo** do meio dos seios (auditor B; verificador: −21,3 mm direto do boot, −3,9 mm após `stand_lean` — o −44 mm não se reproduz) e haste a **35–35,5° acima da horizontal** em vez de vertical ao longo do decote. Ver §2.5 para o conserto e o portão.

**Divergência headless vs S25 (não resolvida):** o print do dono mostra a peça **na vertical, ponta para BAIXO**, massa em cima entre os seios, haste descendo até a pelve; headless mostra tip para CIMA (axisY +0,58). A posição do tip concorda qualitativamente (abaixo dos seios, haste descendo em direção à pelve), mas a orientação não. A mira de `chest_close` depende da **lente da estação** (enquadramento/câmera), que difere entre headless e S25 — o print do dono é a autoridade; o número de orientação headless **não reproduz** a observação dele. Precisa de verificação no S25 após a correção do ramo.

### 3.3 `oral`: cabeça e mão (PARCIAL — a oral não tem estacionário)

- **Cabeça:** pedido `head = (−30, 0, 0)` (`gameplay.gd:888-889`); medido pitch mundial **+28,2°** (auditor B) / **+25,8° máx.** na fase de cabeça baixa (verificador) — ~58° do pedido, do lado oposto, e exatamente no limite de pitch (28°, `character_profile.gd:73`). `face_up` passou de **+0,86** (audit anterior, rosto ao teto) para **−0,47** (rosto 28° abaixo da horizontal). `a3c6f69` desabilitou `_lean` e `_auto_head` para a oral Burnice (`adult_interaction.gd` ~2024, ~2155): o `_lean` era o que puxava o rosto para cima (demais, até −60°); removido por inteiro em vez de corrigido em magnitude, a cabeça cai para frente até o clamp. O "cabeça da oral no pedido" do refazimento está errado por esta medida.
- **Mão:** a mão converge para ~69 mm aos ~t+3 e depois **deriva para fora** enquanto `auto_hold` sobe (t+6–7) e o alvo do grip desloca 0,13 → 0,088 m à frente do pivot (`_oral_grip_point()`, `adult_interaction.gd:2803`): oral 69 → 106 mm; `low_front` 66 → 164 mm.
- **Achado novo do verificador — a oral não tem estado estacionário:** a série após assentamento mostra o pitch +25,8° → +20,2° (t+1…t+6) e depois −20,9° → −36,8° → −24,0° (t+7…t+10), com a palma→tip a cair de 115 mm para 39 mm — uma virada discreta a meio da série. Na série longa a cabeça fica levantada (pitch ≈ −24°, `face_up` +0,4) enquanto a satisfação sobe 8,8 → 97, há clímax aos ~55 s (`satisfaction=100`, `_zone` oral −55 mm), reset, e a cabeça volta a descer. O estado oral é um **ciclo satisfação→clímax→reset (~25 s)**, não um estacionário. **Agravante de método:** a pelve nunca cumpre a janela de estabilidade em `oral` — a sonda do verificador correu 2.400 quadros (40 s) sem estabilizar — por isso "aos 10 s após o assentamento" não é uma medida bem definida para a oral: o t+10 do auditor B e o do verificador caem em fases diferentes do ciclo. A mão de 106 mm não aparece em nenhuma amostra do verificador (115–152 mm na fase baixa; 39–68 mm na levantada).
- **Deriva de 141 mm não reproduzida:** dois boots headless bit-idênticos dão 106 mm aos 10 s; o boot de 141 mm do refazimento pode ser variabilidade de boot headless ou algo que só aparece no aparelho. Headless não prova que não existe no S25.
- **Apoios da oral regrediram:** só `[foot_l, foot_r]` em t+10 — as **canelas nunca entram em apoio** (audit anterior: conjunto completo de ajoelhar já em t2). Consistente com a pelve mais alta (0,508 vs 0,429).
- **Conserto:** restaurar `_lean`/`_auto_head` na oral com magnitude corrigida (não desabilitar por inteiro) — o pedido é −30° e o limite é 28°; a cabeça tem de ficar no pedido sem cravar no clamp nem cair para frente. Investigar a deriva da mão pós-`auto_hold` (o alvo do grip desloca-se à medida que `auto_hold` sobe). Portão: pitch da cabeça dentro de ±10° do pedido em regime, e palma→alvo ≤ ~80 mm sem deriva para fora após o `auto_hold` (medir numa janela definida do ciclo, não num "t+10" arbitrário — a oral é cíclica).

### 3.4 `low_front`: yaw e mão (PARCIAL — valores derivam)

- **Yaw −27,0°** (auditor B) / **−26,6° (t+1) → −31,3° (t+10)** (verificador, deriva ≈ −0,5°/s sem parar) — não −3°. A correção de −24° no yaw do tórax (`gameplay.gd`, preview de `low_front`) sobre-corrige em estado estável.
- **Mão 164 mm** (auditor B, aos 10 s) / **164,2 mm aos t+1; 148,9 mm aos t+10** (verificador; palma→tip 126,5 mm aos t+10 — o "palma–tip 127 mm" do auditor B, exato). A substância confirma-se (mão ~150–167 mm, nunca 34 mm; yaw ≈ −27°…−31°, nunca −3°), mas os valores exatos "aos 10 s" derivam lentamente e dependem do instante/boot.
- **Conserto:** corrigir a sobre-correção de yaw (a correção de −24° não pode ser aplicada em estado estável) e a deriva da mão pós-`auto_hold` (mesma causa da oral, §3.3). Portão: yaw do tórax dentro de ±5° do pedido e palma→alvo ≤ ~80 mm em regime.

### 3.5 `prone`: rosto para o chão (regressão, CONFIRMADO)

- O pedido de cabeça passou de (28°, 40°) para (0, 0, 0) em `5fba763` (`gameplay.gd:735-775`). O yaw de 40° era o que virava o rosto para o lado (`face_up` −0,06 no audit anterior); com (0, 0, 0) o rosto segue o tronco — **face_up −0,82, rosto para o chão** (verificador: −0,82 exato; elevação do rosto −54,9°). Tronco, cabeça-fora-do-apoio e ombros confirmam; o rosto piorou.
- Apoios instáveis em t+8…t+10 (`palm_l` e `shin_r` entram e saem) — D11 persiste.
- **Conserto:** restaurar um yaw de cabeça que vire o rosto para o lado em `prone` (o 40° anterior, ou equivalente medido), sem reintroduzir o apoio da cabeça no chão. Portão: `face_up` ≥ ~0 (rosto não apontado para o chão) com a cabeça fora do apoio.

### 3.6 `free`: torção persiste e deriva

- Yaw **deriva +1,4° → −7,4°** até t+10; roll do tórax −3,8° → −21,2°; roll da cabeça −14,4° → −37,3°; joelhos 33,2°/35,8°. Yaw ~6° em magnitude, mas **deriva lenta** — a torção (D10) persiste e cresce com o tempo.
- **Conserto:** isolar a causa da deriva lenta antes de mexer (o `free` não tem alvo de vídeo para o yaw; registar a deriva como defeito a investigar, não ajustar o número para bater).

### 3.7 `prone`→`stand_lean`: contaminação não reproduzida

Joelhos **40,2°/40,1°** aos 10 s após a transição — **idênticos ao boot limpo**. A contaminação 17°/35° do refazimento pode depender do caminho de transição (menu vs seleção direta) ou do instante da medida; nesta sonda direta, não existe. Não é um defeito a corrigir nesta rodada — registar como não reproduzido.

### 3.8 Tabela pose a pose (esperado do refazimento vs medido, t+10 s)

| Pose | Esperado (refazimento) | Medido (auditoria) | Veredito |
|---|---|---|---|
| `prone` | tronco −0,508; cabeça y 0,223 fora do apoio; joelhos 90°/89°; mira 1,2° | tronco **−0,511** ✓; cabeça_y **0,234** ✓; joelhos **95,4°/96,0°** (~6° do claim, simétricos); ombros **105,4°/−106,4°** ✓; **face_up −0,82** (rosto para o chão); mira **178,8°** do canal real | Tronco/cabeça/ombros confirmam; **rosto regrediu**; mira invertida |
| `rear` | tronco 46°; mira 1,2° | tronco **47,8°** ✓; pelve_y **0,522** (audit anterior 0,449–0,458, ~70 mm mais alta); mira **178,8°**; `_zone` −0,064; tip–âncora 64–69 mm | Tronco confirma; mira invertida; pelve mais alta (causa não isolada) |
| `chair` | tronco 20°; mira 1,2° | tronco **20,1°** ✓; pelve_y 0,616; joelhos **107,0°/99,1°** (8° assimétricos); mira **178,8°** | Tronco confirma; mira invertida; joelhos assimétricos |
| `stand_lean` | tronco 54°; pés no chão; mira 1,2° | tronco **54,0°** ✓; pelve_y 0,928; joelhos **40,2°/40,1°** ✓; cabeça pitch 63°, face_up −0,89; mira **178,8°**; ombros 21,7°/−21,6° | Tronco/joelhos confirmam; mira invertida; cabeça mais curvada |
| `low_front` | mão 34 mm aos 10 s; yaw −3° | **mão 164 mm** (148,9–164,2 mm conforme o instante); **yaw −27° → −31,3°** (deriva) | **Mão e yaw divergem fortemente** |
| `oral` | mão 79/64 mm aos 5 s; rosto não mais no teto | **cabeça pitch +25,8°…+28,2°** (fase baixa) / −24,0° (fase levantada); **mão 106 mm** (B) / 115–152 mm (fase baixa) / 39–68 mm (fase levantada) | **Cabeça e mão divergem**; estado cíclico, sem estacionário |
| `chest_close` | mãos 568/425 mm; "mira 89°" | palmas–seios **625/473 mm** ✓ (mesma ordem); **tip −21,3 mm** (direto) / −3,9 mm (após `stand_lean`); haste **35,5°** acima da horizontal | Tip desceu; haste não vertical; "89°" não mede mira |
| `free` | yaw 6° (registrado) | yaw **+1,4° → −7,4°** (deriva); roll do tórax até −21,2° | Torção persiste e deriva |
| `prone`→`stand` | 17°/35° após transição | **40,2°/40,1°** = boot limpo | Contaminação **não reproduzida** |

Troncos de `prone`/`rear`/`chair`/`stand_lean` **confirmam** o refazimento. Pelve e joelhos deslocaram em todas as poses (parcialmente explicado pelos pedidos alterados em `5fba763`; nas demais, causa não isolada). Apoios de ajoelhar regrediram em `rear` e `oral` (só pés; canelas nunca entram). **Nota de escala:** o comentário de `5fba763` cita "(leg 0,972)" ao justificar o fix do `prone`, mas o código afirma perna da Burnice **1,069 m** (`adult_interaction.gd:158`, e `POSE_AUDIT.md`) — discrepância de ~9% entre o comentário do refazimento e o código; o boot imprime `leg=0,972 m` em todas as corridas (verificador). `core.leg` precisa de re-medição.

---

## 4. Defeito 4 — Sem ânus e vagina; dono quase certo que tinha no Blender

**Veredito: o dono está meio certo.** Geometria de "pussy" **existe em 3 dos 8 arquivos**, como malhas pequenas separadas, parenteadas ao osso `hips` — mas **não existe em `burnice_base.blend`** (o modelo-base de onde saiu a Burnice do jogo) e **não existe no GLB do jogo**. **Geometria de ânus não existe em nenhum arquivo** (só o nome numa entrada de cryptomatte e num material com zero faces). O achado anterior ("`vagina.001` tem zero faces") está **confirmado** — é um material com zero faces em todas as malhas.

### 4.1 Objetos da região inferior por arquivo

**`burnice_base.blend`** (153 MB; 841 OB, 494 ME, 122 MA) — o modelo-base:

| Objeto | Tipo | Malha | Vértices | Faces | Observação |
|---|---|---|---|---|---|
| `body.002` | MESH | `MEPlane.015` | 163 | 154 | 42 slots; **todas as 154 faces usam o slot 41 (`MAclothes.061`)**; `MAvagina.001`/`MAasshole.001` = **0 faces** |
| `body.005` | MESH | `MEPlane.018` | 0 | 0 | malha vazia |
| `body.011` | MESH | `MEPlane.017` | 3.430 | 3.438 | 11 slots, nenhum genital |
| `body.001` | MESH | `MEPlane.009` | 3.462 | — | nenhum slot genital |
| — | — | — | — | — | **nenhum objeto/malha chamado vagina/anus/pussy** |

Todos os `body.*` carregam modificador Mask (tipo 27, `vgroup='mask'`, `mode=0`, `flag=1`). Traços dos nomes: materiais `MAvagina.001` e `MAasshole.001` (0 faces em todas as malhas), uma `LibraryWeakReference` para `"MAvagina"`, e entradas de cryptomatte (`'pussy'`, `'pussy.001'`, `'pussy.002'`, `'pussy.004'`, `'anus'`, `'bell'`, `'bell.001'`) — metadados de manifesto de render, **não geometria**.

**`natsuki_base.blend`** (150 MB): mesmo padrão — `body.002` = `MEPlane.007` (3.299 vértices, 44 slots, só 5 usados; `MAvagina.001`/`MAasshole.001` = 0 faces). Nenhum objeto `pussy`/`anus`.

**`yuri_backshots.blend`** (311 MB): `body.002` = `MEPlane.007` (**6.503 vértices / 6.642 polígonos**, 44 slots; só 5 usados; `MAvagina.001`/`MAasshole.001` = **0 faces**). Nenhum objeto `pussy`/`anus`. Confirma `CLIPPING_AUDIT.md` §4.1 (sem loop de abertura).

**`yuri_backshots_alt.blend`** (478 MB): mesmo padrão (`MEPlane.007` 6.503 v; `MEPlane.053` 6.503 v; genitais 0 faces). Nenhum objeto `pussy`/`anus`.

**`burnice_blow.blend`** (446 MB): nenhum objeto `pussy`/`anus`; malhas de 42 slots, genitais 0 faces.

**`burnice_ceasar.blend`** (474 MB) — **tem geometria genital:**

| Objeto | Tipo | Malha | Vértices | Polígonos | Parent | Materiais |
|---|---|---|---|---|---|---|
| `pussy` | MESH | `MEPlane.032` | 64 | 32 | osso `hips` (`partype=7`) | `MAMaterial.009/.010/.013` + glare (não `vagina.001`) |
| `pussy.001` | MESH | `MEPlane.055` | 44 | 20 | osso `hips` (`partype=7`) | idem |

Localização em espaço do rig: z ≈ 0,76–0,89 m (altura da pelve para uma personagem de 1,57 m).

**`burnice_lucy.blend`** (453 MB) e **`burnice_burnice.blend`** (572 MB) — **têm geometria genital:**

| Objeto | Tipo | Malha | Vértices | Polígonos | Parent | Modificadores |
|---|---|---|---|---|---|---|
| `pussy` | MESH | — | 103 | 60 | osso `hips` (`partype=7`) | Subdivision |
| `pussy.001` | MESH | — | 44 | 20 | osso `hips` (`partype=7`) | Subdivision |
| `pussy.002` | MESH | — | 74 | 50 | osso `hips` (`partype=7`) | Subdivision |

`burnice_burnice.blend` — `loc` relativas ao rig: `pussy` (−0,890, −0,091, 0,763) rel. `rig.001`; `pussy.001` (−1,217, 0,198, 0,825) rel. `rig.002`; `pussy.002` (−0,718, −0,044, 0,885) rel. `rig.003`. Materiais genéricos `MAMaterial.*` + glare (não `vagina.001`).

**Em todos os 8 arquivos:** nenhum objeto/malha chamado `anus`; nenhum objeto `bell` (só a entrada de cryptomatte). (Verificador, lateral: nenhum objeto/malha `penis*` em `burnice_base.blend` — só uma entrada `CryptomatteEntry`; nos outros 7 arquivos os objetos de pênis existem. É uma sobregeneralização lateral do relatório B; não afeta este veredito.)

### 4.2 O GLB do jogo não tem a geometria

`DynamicInteraction/game/assets/burnice.glb` (worktree, `4804c0c`, 936 nós): **nenhum nó** `pussy`/`vagina`/`anus`/`asshole`; malhas `Plane.002/.017/.004/.015/.021/.006/.001/.020/.012/.013/.011`; **nenhum material** `vagina`/`asshole`; `Plane.015` exporta só `clothes.061`. A geometria nunca chegou ao jogo.

### 4.3 Conclusão do defeito 4

- **"Pussy" existe** — como malhas pequenas e separadas, parenteadas ao osso `hips`, em **3 arquivos de cena** (`burnice_ceasar`, `burnice_lucy`, `burnice_burnice`). Não foi determinado se modelam uma **abertura/buraco real ou um patch fechado** (exigiria análise de boundary-loop — não feita; não se afirma nem uma coisa nem outra).
- **Não existe em `burnice_base.blend`** — o arquivo-base de onde a Burnice do jogo foi exportada — nem no GLB do jogo. Por isso a personagem do jogo não tem a geometria, embora o dono lembre de tê-la visto no Blender (ele viu nos arquivos de cena, não no base).
- **Ânus não existe em lugar nenhum** — só o nome em metadados (cryptomatte + material de zero faces).
- **Caminho decidido (dono, 2026-12-08 15:11): a abertura é autorada em Godot como morph — não modelar no Blender.** As malhas dos arquivos de cena são um asset separado, não exportado; portá-las para o GLB/corpo seria uma decisão de modelagem/exportação (e o morph do canal já está sendo escavado ao longo do eixo invertido — ver §3.1, `opening_morph.gd:294-302`), não algo que esta auditoria execute. **Não importar as malhas dos arquivos de cena sem decisão explícita do dono.**

---

## 5. Defeito 5 — Clipping: as mãos nos seios só fazem clipping, sem mexer nada

**O que o dono viu:** as mãos que interagem com os seios nem sequer os mexem do lugar, só fazem clipping; o toque precisa de ser físico e visível.

**Veredito: causa encontrada (confirmada).**

### 5.1 O contato da mão CHEGA ao driver (medido, confirmado)

Com F2 ativa e `pull=1,0` em `chest_close`:

- `ContactQuery.build` devolve **4 elipsoides** para a Burnice (regiões autoradas em `authored_contact`: `breast_l/r`, `glute_l/r` — `gameplay/contact_query.gd:118-124`, `gameplay/opening_morph.gd:364-389`).
- Palmas das mãos F2: `best_u = 1,00` vs os elipsoides dos seios, dentro da banda de pressão 0,90–1,40 (`gameplay/adult_interaction.gd:194-195`). A proximidade alimenta `_hand_dent` (`:2392-2430`). (Verificador: `best_u` = 1,00 confirmado.)
- Arraste direto também funciona: `begin_touch` no pixel do seio → `touch_part="breast_l"` → arraste → `touch_pull=1,0` → `hand_press_targets["breast_l"]=0,015` → morph a 1,0.
- A mão DELA não alimenta o driver: `hand_contacts()` em `chest_close` devolve só as mãos da forma (ids −60/−61); as mãos de apresentação devolvem `[]` e a mão dela não é um contacto. (Em `chest_close` as mãos dela estão a ~23 cm dos seios, pose C3 — nem tocam.)

### 5.2 Por que o tecido não responde — o dent da mão não tem onde morder

1. **Não existe morph de afundamento para dentro.** O dent da peça (`_dent`) só responde à peça. O dent da mão (`_hand_dent`) só escreve os 8 morphs de `HAND_DENT_ALL_MORPHS`, dos quais a Burnice só tem 3 (`breast_press_l/r`, `hip_press`). O único efeito possível de uma mão num seio é o `breast_press` a peso 1,0 = **6,1 mm para FORA** (`opening_morph.gd:195-196, 238-244` — ver §1.2a). O tecido não afunda sob a mão, não se move com ela, não há `breast_shear_*`.
2. **A meta da mão fica DENTRO do seio.** A mão F2 a `pull=1` fica a (−0,099, 1,255, 0,164); a âncora do mamilo está a (−0,079, 1,233, 0,220). A palma fica a **z=0,169**, ou seja, na **parede de trás do elipsoide do seio** (centro z=0,219, raio z=0,056 → parede traseira z=0,163), **106–110 mm atrás da superfície frontal** (z≈0,272–0,275; verificador: 110,1 mm ao longo do `forward` do tórax, 103,2 mm em z). Causa: `chest_goal` (`gameplay/affordances.gd:148`) empurra a mão `CHEST_IN=0,060` ao longo do **eixo da câmera**, sem seguir a pele. A mão é comandada **através** do seio até à parede traseira — e como o seio não deforma para a receber, o resultado é clipping puro.
3. A mão tem colisor? Não é essa a questão: as mãos visuais não têm física (`hand_points()` = 0; são pontos calculados). A resposta do tecido teria de vir do dent — que não tem canal para dentro.

### 5.3 Conserto recomendado

1. Autorar um morph de **afundamento para dentro** por seio (deslocamento para a parede do tórax sob a palma, com alcance de centímetros no ponto de contacto e recuperação lenta — o idioma do dent, não um colisor).
2. Fazer `chest_goal` seguir a **superfície**: a palma para **na pele** (ponto de contacto + normal × espessura da palma), nunca 56 mm atrás do mamilo; a pressão (`prox` do `_hand_dent`, que já existe) passa a alimentar o morph de afundamento em vez do `breast_press` para fora.
3. Portão: com a mão F2 a `pull=1`, a superfície do seio afunda ≥ ~10 mm sob a palma (vértices medidos, não peso do morph) e a palma não cruza a pele (distância palma–superfície ≥ 0).

---

## 6. Defeito 6 — F5 (abrir os lados do quadril) não abre nem fecha as nádegas

**O que o dono viu (adendo 2026-12-08 18:00):** as nádegas também não abrem nem fecham.

**Veredito: causa encontrada — dupla quebra: não existe canal visual nenhum para os glúteos na Burnice, e as metas das mãos estão invertidas. (Confirmado; o verificador acrescenta que o `driver_press` máximo só chega com ~10 s e que as metas derivam com o yaw do corpo.)**

### 6.1 O caminho da forma funciona; o driver chega ao máximo (medido, confirmado)

Em `rear`, F5, após arraste de 85 px: `claims_gesture(mid)=true`, `has_gesture=true`, **`pull=1,0`**. Em `_hand_dent`:

| Sinal | Valor a `pull=1` |
|---|---|
| `hand_press_targets` glúteo E/D | **0,030** (= `HAND_DENT_GLUTE_CAP`) |
| `hand_shear_targets` glúteo E/D | **1,0** |
| `hand_press_values` / `hand_shear_values` | 0,030 / 1,0 |
| `hip_contact.driver_press` | **[1,0, 1,0]** (após ~10 s; 0,854 aos 2 s — a rampa `DENT_IN_RATE=0,025/s` demora mais do que o cálculo simples sugere) |

### 6.2 Nada acontece — os três sumidouros estão vazios

1. **`contact_left`/`contact_right` não existem** na Burnice (não estão no `morph_cache`). `hip_contact.configure` (`gameplay/hip_contact.gd:13-15`) só recolhe malhas com o blend shape `contact_left` → **`meshes = 0`**. `hip_contact.step` (`:44`) retorna logo no início — o `driver_press` `[1,0, 1,0]` é **descartado**, nunca escrito em malha nenhuma. (`_hand_dent` desvia a pressão dos glúteos para o `driver_press` em vez de `ease_morphs`: `gameplay/adult_interaction.gd:2472-2476, 2481`.)
2. **`glute_shear_l/r` não existem** — a escrita do shear é descartada pelo guarda `morph_cache.has(smorph)` (`:2477-2480`), apesar de `hand_shear_values=1,0`.
3. O único morph que mexe é o `hip_press`: peso 0,117, pico 6,3 mm **para fora** → **~0,7 mm** de protuberância. Separação entre as âncoras dos glúteos: **154,0 mm antes → 153,9 mm depois** (as âncoras são de osso e não se movem com morphs de qualquer forma).

### 6.3 As metas das mãos estão invertidas nas poses em que a F5 existe

`hip_goal` (`gameplay/affordances.gd:136-141`): `point + câmera.x·side·HIP_OPEN·opens − câmera.z·HIP_IN·opens`. `side` é anatómico (−1 para `_l`); `câmera.x` é da câmera. Em `rear`, `chair`, `prone` e `stand_lean` a câmera está **atrás** da personagem (`câmera.x = (−1, 0, 0)`), por isso o termo lateral troca de sinal e "abrir" vira "fechar". Medido (metas a `pull=1`, 109,2 mm das âncoras):

| Pose | separação das âncoras | separação das metas a `pull=1` |
|---|---|---|
| `rear` | 154,0 mm | **95,1 mm** (verificador: 95,1 mm logo após o gesto → **56,7 mm** 10 s depois — o corpo guina lentamente; câmera fixa) |
| `prone` | 153,9 mm | **56,2 mm** (verificador: 60,5 mm; âncoras 149,7 mm — variação de assentamento) |

As mãos **convergem para a linha média** (em `prone` ficam a 56 mm uma da outra, quase a tocar-se sobre a fenda) em vez de se afastarem para abrir os lados. A mesma inversão afeta a F1 (usa o mesmo `hip_goal`).

### 6.4 Conserto recomendado

1. Autorar os morphs dos glúteos na malha da Burnice (`contact_left/right` e/ou `glute_shear_l/r`, medidos na malha dela — nunca copiar os da BUBUROSTO), com direção **lateral** (afastar cada nádega da linha média).
2. Corrigir `hip_goal` (`affordances.gd:141`): usar o **eixo lateral do corpo** (ex.: `x` do referencial da pelve) em vez do `x` da câmera, para "abrir" ser para fora seja qual for o lado da câmera.
3. Portão: a `pull=1` em `rear`, as metas das mãos ficam **mais afastadas** que as âncoras (separação > 154 mm) e os vértices dos glúteos afastam-se visivelmente da linha média (medir vértices, não âncoras).

---

## 7. O que NÃO foi medido

- Visual no S25 (nenhum número aqui é aprovação no aparelho).
- O print não foi reproduzido pelo estado assentado headless (§2.4) — a janela de tip-para-baixo medida dura ~0,5 s na transição vinda de `rear`; um quadro do vídeo do dono pode ser dessa janela, ou de um estado que o assentamento headless não reproduz. Não se afirma outra causa.
- Se as malhas `pussy` dos arquivos de cena são abertura real ou patch fechado (exigiria análise de boundary-loop — não feita).
- Mira da oral contra o eixo da boca/cabeça (só o posicionamento do tip: bom — oralDep 0,047, lateral 0,0).
- Palmas vs joelhos em `stand_lean` (o refazimento também não confirmou).
- Por que a pelve do `rear` subiu ~70 mm (causa não isolada).
- `core.leg` (discrepância 1,069 m no código vs 0,972 m no comentário do refazimento e no boot).
- Série longa (20 s) para confirmar o creep lento do tronco do `rear` (+0,005/s em t+8…t+10).
- Atrito por local (μ) — não é preciso para estes seis defeitos.
- Custo de runtime de qualquer conserto (o portão G6 continua a valer).

## 8. Sondas e reprodutibilidade

- Auditor A: `/tmp/audit_a_shaft.gd`, `/tmp/audit_a_f2f5.gd`, `/tmp/audit_a_series.gd`, `/tmp/audit_a_hipgoal.gd` (logs `/tmp/audit_a_*.log`).
- Auditor B: `/tmp/auditb_probe.gd` (logs `/tmp/auditb_<pose>.log`); scripts Blender `/tmp/blend_audit.py`, `/tmp/blend_deep.py`, `/tmp/blend_matfaces.py`, `/tmp/blend_place.py` (saídas `/tmp/deep_<arquivo>.txt`, `/tmp/burnice_base_deep.txt`). **Bug conhecido:** `blend_place.py` erra os índices de translação da matriz (usou 3/7/11; o correto é 12/13/14) — as "world bounds" dele não são confiáveis; `loc`/parent/`partype`/`parsubstr` são.
- Verificador: `/tmp/verify_probe.gd` (modos `morph|f2|f5rear|f5prone|shaft|oral|oral_long|lowfront|lowfront2|chest|rear_range`); parser `.blend` próprio `/tmp/verify_blend.py` (validado: `yuri_backshots` body.002 = 6.503 vértices e repartição por material idêntica à do auditor B).
- Comandos: `godot --headless --fixed-fps 60 --path DynamicInteraction/game -s /tmp/<sonda>.gd -- <modo>` a partir do worktree de auditoria.
- Código: `adult_interaction.gd` (`_anatomical_inward` 907, `_place_attached` 1000–1145, pesos 1097, `_zone` 1545, `_oral_grip_point` 2803, `_lean` ~2024, `_auto_head` ~2155); `opening_morph.gd` (`_inward` 294, `_soft_deltas` 195, `hip_press` 89); `gameplay.gd` (prone 735–775, oral 888–889, `start_gesture` 1540); `affordances.gd` (`hip_goal` 136–141, `chest_goal` 143–149, `claims_gesture` 216–226, `drag_gesture` 268–276); `hip_contact.gd` (configure 13–15, step 44); `sex_positions.gd:57` (standoff); `character_profile.gd:73` (limite de pitch 28°).
- Commits: `461d6c4` (canal anatômico), `7376bd8` (flip do eixo), `ed95646` (apaga ramo do tórax), `5fba763` (pedidos de pose), `a3c6f69` (mira 0,98 + desabilita `_lean`/`_auto_head`).

## 9. Veredito do verificador (resumo)

**7 CONFIRMADO, 3 PARCIAL, 0 NÃO CONFIRMADO.** Confirmados: #1 F2; #2 peça em `chest_close`; #3 toque no seio; #4 F5; #5 mira invertida; #9 `prone` rosto para o chão; #10 Blender. Parciais: #6 `chest_close` (ângulo confirma, tip −21,3/−3,9 mm vs −44 mm do auditor B); #7 `oral` (pitch +25,8° máx. na fase baixa vs +28,2°; t+10 é −24,0°; mão 106 mm não aparece em nenhuma amostra — a oral é cíclica, sem estacionário); #8 `low_front` (mão 164,2 mm no t+1 vs 164 no t+10 dele; yaw −26,6° → −31,3° derivando vs −27° dele). Divergências de metodologia (não contradições): contagem de vértices do `breast_press` (134 em todas as superfícies vs 88 só na superfície 0); palma atrás da pele (110,1 mm ao longo do `forward` vs ~106 mm em z); `driver_press` máximo só com ~10 s (0,854 aos 2 s); tip fora da âncora 40,4–69,5 mm vs 45–66 mm (fase do ciclo do `auto_insert`).
