# AUDIT S25 — ZIP a3c6f69 — Findings B: poses e geometria Blender

**Data:** 2026-12-08 · **Código auditado:** commit `4804c0c` (worktree `proj-audit-a3c6f69/`, detached, somente leitura) · **Referência de comparação:** relatório do refazimento das poses (Grok, medido em `a3c6f69`) e `POSE_AUDIT.md` (audit em `d39d7e2`).

**Método — defeito 3:** sonda SceneTree própria (`/tmp/auditb_probe.gd`, logs `/tmp/auditb_<pose>.log`), um processo Godot limpo por pose, `--headless --fixed-fps 60`, série de amostras a cada 1 s até t+10 s após o assentamento. Os números abaixo são **t+10 s da série** (amostras t+6…t+10 concordantes; estado estável atingido em ~t+4–6 s). Duas baterias produziram números **bit-idênticos** (headless determinístico). **Números headless não são aprovação no S25** — o dono é o juiz; o que aqui diverge, diverge em headless.

**Caveat da sonda:** o snapshot rotulado "settled" dispara durante o fade (mostra a pose pré-transição, `free` — tronco 0,977 em todos os logs); só a série t+1…t+10 é válida. O fix de assentamento (ocupar 300 frames antes da janela de estabilidade) NÃO corrigiu o artefato.

**Método — defeito 4:** leitura por streaming do formato `.blend` (scripts `/tmp/blend_audit.py`, `/tmp/blend_deep.py`, `/tmp/blend_matfaces.py`, `/tmp/blend_place.py`; saídas `/tmp/deep_<arquivo>.txt` e `/tmp/burnice_base_deep.txt`). Não há binário Blender no ambiente e a RAM é curta (~1,4 GB livres para arquivos de 150–572 MB); nenhum arquivo foi carregado inteiro na RAM. Validação do parser: o corpo `body.002` de `yuri_backshots.blend` mede **6.503 vértices** — o mesmo número do `CLIPPING_AUDIT.md` §4.1 — e a varredura de blocos chega ao `ENDB` em todos os arquivos. **Bug conhecido:** `blend_place.py` erra os índices de translação da matriz (usou 3/7/11; o correto é 12/13/14) — as "world bounds" dele não são confiáveis; `loc`/parent/`partype`/`parsubstr` são.

---

## Defeito 3 — Achado central: a mira está invertida em 180°

Em **todas as quatro poses vaginais** (`prone`, `rear`, `chair`, `stand_lean`) a haste aponta para o lado **oposto** ao canal, e o tip fica **fora** da âncora, sem engajar:

| Medida (t+10 s, idêntica nas 4 poses) | Valor |
|---|---|
| Eixo da haste vs `+pelvis.y` | **178,8°** |
| Eixo da haste vs `−pelvis.y` | **1,2°** |
| Eixo da haste vs `_anatomical_inward("vaginal")` | **1,2°** |
| `anchor→pelvis-origin` vs `+pelvis.y` (`dotPlus`) | **0,98** em todas as poses |
| Profundidade `_zone("vaginal")` | **−0,045…−0,066 m** (negativa — tip 45–66 mm FORA da âncora) |
| Lateral `_zone` | 0,001 m (tip sobre o eixo, mas do lado de fora) |

### Por que: duas definições contraditórias do mesmo eixo coexistem no código

- `_zone("vaginal")` (`DynamicInteraction/game/gameplay/adult_interaction.gd:1545+`) define o "para dentro" da Burnice como **`+pelvis.y`** — com o comentário *"o dot é 0,978 com introitus→origem da pelve, medido na malha; a âncora dela fica a −pelvis.y, então o para dentro é o oposto"*. Minha medida confirma: o vetor âncora→origem-da-pelve alinha com `+pelvis.y` a **0,98** em todas as poses — `+y` aponta **para dentro** da pelve.
- `_anatomical_inward("vaginal")` (`adult_interaction.gd:907-912`) retorna **`−pelvis.y`** para a Burnice. Foi introduzida em `461d6c4` ("Open contact along the anatomical channel", 2026-12-08 18:11) retornando `+pelvis.y` (consistente com `_zone`) e **invertida para `−pelvis.y` por `7376bd8`** ("Point the Burnice hip channel into the body", 2026-12-08 18:25). O mesmo flip foi aplicado a `OpeningMorph._inward` (`gameplay/opening_morph.gd:294-302`), que escava o tubo do morph `VaginaOpen` ao longo do eixo invertido. `_zone` nunca foi atualizada.
- `a3c6f69` ("Aim the Burnice shaft on her pelvic axis") então pôs `inward_w=.98` para a Burnice em `prone`/`rear`/`chair`/`stand_lean` (`adult_interaction.gd:1097-1102`) e pulou o nivelamento de `_approach_level` nessas poses — mirando a haste com peso 0,98 ao longo do **eixo invertido**. O "mira 1,2°" do refazimento foi medido contra o eixo invertido.
- **Comparação honesta:** antes do refazimento a mira era 146° contra `+pelvis.y` (o refazimento: "era 146°"); depois é **178,8°** contra `+pelvis.y` — a mira **piorou** (146° → 178,8°), não melhorou. Contra `−pelvis.y` ela melhorou (34° → 1,2°) — mas esse é o eixo errado. A régua mudou entre o antes e o depois.
- Consequência medida: com a haste apontando para fora, o tip oscila 45–66 mm fora da âncora (ciclo de `auto_insert` continua rodando, mas nunca entra) — a peça **não engaja** em nenhuma pose vaginal. É a causa-raiz de "posições bugadas" nas poses vaginais, e é o que o S25 do dono mostra.

---

## Defeito 3 — Tabela pose a pose (esperado do refazimento vs medido, t+10 s)

Legenda: ✓ = confirma o refazimento · ✗ = diverge · ~ = parcialmente.

| Pose | Esperado (refazimento, `a3c6f69`) | Medido (esta sonda, t+10 s) | Veredito |
|---|---|---|---|
| `prone` | tronco −0,508 (banda −0,55..−0,10); cabeça fora do apoio (y 0,223); joelhos 90°/89°; ombros 105°/−105°; mira 1,2° | tronco **−0,511** ✓; pelve_y **0,581** (audit anterior 0,529–0,537); cabeça_y **0,234**, fora do apoio ✓; joelhos **95,4°/96,0°** (~6° do claim, simétricos); ombros **105,4°/−106,4°** ✓; **face_up −0,82** (audit anterior −0,06); mira **178,8°** do canal real; `_zone` −0,065 | Tronco/cabeça-apoio/ombros confirmam; **rosto regrediu** (aponta para o chão); mira invertida |
| `rear` | tronco 46°; mira 1,2° | tronco **47,8°** ✓; pelve_y **0,522** (audit anterior 0,449–0,458, ~70 mm mais alta); joelhos 112,1°/112,1°; cabeça pitch 31,6°, face_up −0,52 (audit anterior 61°/−0,87); mira **178,8°**; `_zone` −0,064; tip–âncora 64 mm | Tronco confirma; mira invertida; pelve mais alta (causa não isolada) |
| `chair` | tronco 20° (sentada ereta); mira 1,2° | tronco **20,1°** ✓; pelve_y 0,616 (audit anterior 0,672); joelhos **107,0°/99,1°** (8° assimétricos); mira **178,8°**; `_zone` −0,065; apoios agora incluem `pelvis` (audit anterior: só palm/thigh/foot) | Tronco confirma; mira invertida; joelhos assimétricos |
| `stand_lean` | tronco 54° (faixa 45–70°); pés no chão; mira 1,2° | tronco **54,0°** ✓; pelve_y 0,928; joelhos **40,2°/40,1°** ✓; cabeça pitch 63°, face_up −0,89 (audit anterior 26°/−0,43 — cabeça bem mais curvada); mira **178,8°**; `_zone` −0,065; ombros 21,7°/−21,6° | Tronco/joelhos confirmam; mira invertida; cabeça mais curvada (sem alvo de vídeo para o pitch da cabeça) |
| `low_front` | mão 34 mm aos 10 s; agachada (base 2); yaw −3° | agachada ✓ (pelve_y 0,586; tronco 0,953; joelhos 108,5°/109,0°); **yaw do peito −27,0°** (não −3°); **mão 164 mm aos 10 s** (não 34 mm); série da mão 288→170→**66 mm @t+3**→111→110→106→140→172→164→164 mm; palma–tip 127 mm; `auto_hold` 1,0 | **Mão e yaw divergem fortemente** |
| `oral` | mão 79/64 mm aos 5 s, deriva a 141 mm num boot aos 10 s; rosto não mais no teto no assentamento | tronco 0,961; pelve_y 0,508 (audit anterior 0,429); joelhos 112,2°/112,1°; **cabeça pitch +28,2° vs pedido −30°** (audit anterior −60°); face_up −0,47 (audit anterior +0,86); **mão 106 mm @10 s** (série 291→161→69 mm @t+3→89→113→99→98→112→120→106 mm); palma–tip 105 mm; `auto_hold` 1,0 @t+9/10; tip bem colocado na boca (oralDep 0,047, lateral 0,0, tip–âncora oral 36–47 mm); apoios só `[foot_l, foot_r]` (sem canelas) | **Cabeça e mão divergem**; deriva de 141 mm **não reproduzida** headless (dois boots bit-idênticos) |
| `chest_close` | mãos 568/425 mm (fora dos seios); um braço ao lado da cabeça; "mira do peito segue 89°" | tronco 29,7° (audit anterior 32°); pelve_y 0,926 (audit anterior 1,019); joelhos 35,4°/35,2°; ombros **93,7°/23,5°** (L erguido ao lado da cabeça ✓, R ao lado ✓); palmas–seios **625/473 mm** (mesma ordem do 568/425); **tip 44 mm ABAIXO do meio dos seios** (audit anterior +86 mm ACIMA — queda de 130 mm); **eixo da haste 35° acima da horizontal** (axisY 0,58; pretendida vertical); aimAnat 88,6° / aimPlus 91,4° | Tip desceu + haste não vertical; o "89°" não mede mira (ver §3.1). Print do dono (tip para BAIXO) vs headless (tip para CIMA, axisY +0,58) — **divergência não resolvida** |
| `free` | yaw do peito 6° (registrado, sem mexer) | tronco 0,965; yaw **deriva +1,4° → −7,4°** até t+10; roll do peito −3,8° → −21,2°; roll da cabeça −14,4° → −37,3°; joelhos 33,2°/35,8° | Yaw ~6° em magnitude, mas **deriva lenta** — a torção (D10) persiste e cresce com o tempo |
| `prone`→`stand_lean` | boot limpo joelhos 40°/40°; após transição 17°/35° (contaminação registrada) | joelhos **40,2°/40,1° @t+10 — idênticos ao boot limpo** (40,2°/40,1°); tronco 0,588, todos os valores idênticos ao `stand_lean` limpo | **Contaminação NÃO reproduzida** nesta corrida |

### 3.1 A mira em `chest_close`: o que 1,2° e 89° medem

- **1,2°** = ângulo entre o eixo da haste e `_anatomical_inward("vaginal")` = `−pelvis.y`, nas quatro poses vaginais, após o peso 0,98 de `a3c6f69`. É a haste vs o **eixo invertido**.
- **89°** = o **mesmo** ângulo (haste vs `_anatomical_inward("vaginal")`) medido em `chest_close` — onde a peça não mira o canal vaginal. ~90° é a consequência geométrica de uma haste (quase) vertical contra um eixo pélvico (quase) horizontal, **não uma medida de mira**. Medido aqui: aimAnat **88,6°**, aimPlus 91,4°.
- Os dois números não são comparáveis: o relatório do refazimento os justapôs como se fossem a mesma métrica. O erro real de mira nas poses vaginais, contra o eixo do canal como `_zone` o define (`+pelvis.y`, confirmado por `dotPlus` = 0,98), é **178,8°**.

### 3.2 `chest_close`: o ramo vertical foi apagado (`ed95646`)

Em `d39d7e2`, `_place_attached` tinha um **ramo dedicado ao peito** (correção do dono, S25 round 4): a haste seguia o "up" do peito (o decote), `tip_at = mid + up*(CHEST_TIP_UP*core.leg − _pose_advance())`, base `looking_at(up, fwd)` — vertical ao longo do peito, tip 86 mm acima do meio dos seios (`adult_interaction.gd` ~887–902 em `d39d7e2`).

O commit **`ed95646`** ("Close the partner grasp and level a downward piece", 2026-12-08 17:23, dentro da história de `4804c0c`) **apagou o ramo inteiro** e o substituiu pelo caminho genérico com `_approach_level`. Agora `chest_close` cai no ramo genérico de estação: `approach = lens→alvo`, nivelado só se apontar para baixo; tip em `alvo − approach*(standoff−advance)`. Medido: tip **44 mm abaixo** do meio dos seios e haste a **35° acima da horizontal** em vez de vertical ao longo do decote.

**Divergência headless vs S25 (não resolvida):** o print do dono mostra a peça **na vertical, ponta para BAIXO**, massa em cima entre os seios, haste descendo até a pelve; headless mostra tip para CIMA (axisY +0,58). A posição do tip concorda qualitativamente (abaixo dos seios, haste descendo em direção à pelve), mas a orientação não. A mira de `chest_close` depende da **lente da estação** (enquadramento/câmera), que difere entre headless e S25 — o print do dono é a autoridade; meu número de orientação headless **não reproduz** a observação dele. Precisa de verificação no S25 após a correção do ramo.

### 3.3 `oral`: cabeça e mão

- **Cabeça:** pedido `head = (−30, 0, 0)` (`gameplay.gd:888-889`); medido pitch mundial **+28,2°** — 58° do pedido, do lado oposto, e exatamente no limite de pitch (28°, `character_profile.gd:73`). `face_up` passou de **+0,86** (audit anterior, rosto ao teto) para **−0,47** (rosto 28° abaixo da horizontal). `a3c6f69` desabilitou `_lean` e `_auto_head` para a oral Burnice (`adult_interaction.gd` ~2024, ~2155): o `_lean` era o que puxava o rosto para cima (demais, até −60°); removido por inteiro em vez de corrigido em magnitude, a cabeça cai para frente até o clamp. O "cabeça da oral no pedido" do refazimento está errado por esta medida.
- **Mão:** a mão converge para ~69 mm aos ~t+3 e depois **deriva para fora** enquanto `auto_hold` sobe (t+6–7) e o alvo do grip desloca 0,13 → 0,088 m à frente do pivot (`_oral_grip_point()`, `adult_interaction.gd:2803`): oral 69 → 106 mm; `low_front` 66 → 164 mm. Em `low_front` a deriva para fora correlaciona com a deriva do yaw do peito para −27°.
- **Deriva de 141 mm não reproduzida:** dois boots headless bit-idênticos dão 106 mm aos 10 s; o boot de 141 mm do refazimento pode ser variabilidade de boot headless (o audit anterior registrou variabilidade de boot em outros pontos) ou algo que só aparece no aparelho. Headless não prova que não existe no S25.
- **Apoios da oral regrediram:** só `[foot_l, foot_r]` em t+10 — as **canelas nunca entram em apoio** (audit anterior: conjunto completo de ajoelhar já em t2). Consistente com a pelve mais alta (0,508 vs 0,429).

### 3.4 `low_front`: yaw e mão

- **Yaw −27,0°** (não −3°): a correção de −24° no yaw do peito (`gameplay.gd`, preview de `low_front`) sobre-corrige em estado estável — a série mostra o yaw derivando até −27° ao longo de ~7 s.
- **Mão 164 mm** (não 34 mm): mesma deriva pós-`auto_hold` da oral, mais forte aqui (66 mm @t+3 → 164 mm @t+10).

### 3.5 `prone`: rosto para o chão (regressão)

- O pedido de cabeça passou de (28°, 40°) para (0, 0, 0) em `5fba763` (`gameplay.gd:735-775`). O yaw de 40° era o que virava o rosto para o lado (`face_up` −0,06 no audit anterior); com (0, 0, 0) o rosto segue o tronco — **face_up −0,82, rosto para o chão**. Tronco, cabeça-fora-do-apoio e ombros confirmam; o rosto piorou.
- Apoios instáveis em t+8…t+10 (`palm_l` e `shin_r` entram e saem) — D11 persiste.

### 3.6 `prone`→`stand_lean`: contaminação não reproduzida

Joelhos 40,2°/40,1° aos 10 s após a transição — **idênticos ao boot limpo**. A contaminação 17°/35° do refazimento pode depender do caminho de transição (menu vs seleção direta) ou do instante da medida; nesta sonda direta, não existe.

### 3.7 Pelve e joelhos: deslocamentos em todas as poses (medido, causa parcial)

| Pose | pelve_y (audit anterior → agora) | joelhos (audit anterior → agora) |
|---|---|---|
| `prone` | 0,529–0,537 → **0,581** (+45 mm) | 88°/106° → **95,4°/96,0°** |
| `rear` | 0,449–0,458 → **0,522** (+70 mm) | 107°/110° → **112,1°/112,1°** |
| `chair` | 0,672 → **0,616** (−56 mm) | 98°/96° → **107,0°/99,1°** |
| `stand_lean` | 1,018 → **0,928** (−90 mm) | 28° → **40,2°/40,1°** |
| `low_front` | 0,646 → **0,586** (−60 mm) | 102°/98° → **108,5°/109,0°** |
| `oral` | 0,429 → **0,508** (+79 mm) | 112° → **112,2°/112,1°** |
| `chest_close` | 1,019 → **0,926** (−93 mm) | 28°/27° → **35,4°/35,2°** |
| `free` | 1,023 → **0,928** (−95 mm) | 25°/27° → **33,2°/35,8°** |

Causas diretas (pedidos alterados em `5fba763`): `prone` (lombar/peito 26°/29° → 14°/14° — corpo menos dobrado → pelve mais alta); `rear` (pedidos ×0,70 — menos flexão → pelve mais alta); `stand_lean` (pelve +12° — joelhos mais dobrados → pelve mais baixa). Nas demais (`chair`, `low_front`, `chest_close`, `oral`, `free`) **nenhuma mudança de pedido explica** o deslocamento — causa não isolada (candidatos: a remoção de `_lean`/`_auto_head` em `a3c6f69` na oral; o trabalho de seguidor/cloth em `2907822`; a deriva lenta do `free` sugere um termo de assentamento ainda ativo). **Nota de escala:** o comentário de `5fba763` cita "(leg 0,972)" ao justificar o fix do `prone`, mas o código afirma perna da Burnice **1,069 m** (`adult_interaction.gd:158`, e `POSE_AUDIT.md`) — discrepância de ~9% entre o comentário do refazimento e o código; `core.leg` não foi re-medida nesta sonda.

### 3.8 Apoios (kneel) regrediram em `rear` e `oral`

- `rear`: só `[foot_l, foot_r]` em t+10 — canelas e coxas **nunca** entram (audit anterior: conjunto completo). Consistente com a pelve +70 mm.
- `oral`: idem (ver §3.3).
- `chair`: apoios agora incluem `pelvis` (audit anterior: só palm/thigh/foot).
- `stand_lean`: mãos entre os joelhos **não verificadas** por esta sonda (não mede palma vs joelho) — o refazimento também não confirmou.

### 3.9 Não medido nesta sonda

- Mira da oral contra o eixo da boca/cabeça (só o posicionamento do tip: bom — oralDep 0,047, lateral 0,0).
- Palmas vs joelhos em `stand_lean`.
- Por que a pelve do `rear` subiu ~70 mm (causa não isolada).
- `core.leg` (discrepância 1,069 m vs 0,972 no comentário do refazimento).
- Série longa (20 s) para confirmar o creep lento do tronco do `rear` (+0,005/s em t+8…t+10).

---

## Defeito 4 — Geometria de ânus/vagina nos `.blend`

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

**`yuri_backshots.blend`** (311 MB): `body.002` = `MEPlane.007` (**6.503 vértices / 6.642 polígonos**, 44 slots; só 5 usados: `skin.003` 4.966, `glare.012` 12, `nipple` 68, `glare.003` 4, `clothes.018` 1.592; `MAvagina.001`/`MAasshole.001` = **0 faces**). Nenhum objeto `pussy`/`anus`. Confirma `CLIPPING_AUDIT.md` §4.1 (sem loop de abertura).

**`yuri_backshots_alt.blend`** (478 MB): mesmo padrão (`MEPlane.007` 6.503 v; `MEPlane.053` 6.503 v; genitais 0 faces). Nenhum objeto `pussy`/`anus`.

**`burnice_blow.blend`** (446 MB): nenhum objeto `pussy`/`anus`; malhas de 42 slots, genitais 0 faces.

**`burnice_ceasar.blend`** (474 MB) — **tem geometria genital:**

| Objeto | Tipo | Malha | Vértices | Polígonos | Parent | Modificadores | Materiais |
|---|---|---|---|---|---|---|---|
| `pussy` | MESH | `MEPlane.032` | 64 | 32 | osso `hips` (`partype=7`) | Subdivision | `MAMaterial.009/.010/.013` + glare (não `vagina.001`) |
| `pussy.001` | MESH | `MEPlane.055` | 44 | 20 | osso `hips` (`partype=7`) | Subdivision | idem |

Localização em espaço do rig: z ≈ 0,76–0,89 m (altura da pelve para uma personagem de 1,57 m).

**`burnice_lucy.blend`** (453 MB) e **`burnice_burnice.blend`** (572 MB) — **têm geometria genital:**

| Objeto | Tipo | Malha | Vértices | Polígonos | Parent | Modificadores |
|---|---|---|---|---|---|---|
| `pussy` | MESH | — | 103 | 60 | osso `hips` (`partype=7`) | Subdivision |
| `pussy.001` | MESH | — | 44 | 20 | osso `hips` (`partype=7`) | Subdivision |
| `pussy.002` | MESH | — | 74 | 50 | osso `hips` (`partype=7`) | Subdivision |

`burnice_burnice.blend` — `loc` relativas ao rig: `pussy` (−0,890, −0,091, 0,763) rel. `rig.001`; `pussy.001` (−1,217, 0,198, 0,825) rel. `rig.002`; `pussy.002` (−0,718, −0,044, 0,885) rel. `rig.003`. Materiais genéricos `MAMaterial.*` + glare (não `vagina.001`).

**Em todos os 8 arquivos:** nenhum objeto/malha chamado `anus`; nenhum objeto `bell` (só a entrada de cryptomatte). Objetos de pênis existem em todos os arquivos (ex.: `penis.001`, `penis.comdom`).

### 4.2 O GLB do jogo não tem a geometria

`DynamicInteraction/game/assets/burnice.glb` (worktree, `4804c0c`, 936 nós): **nenhum nó** `pussy`/`vagina`/`anus`/`asshole`; malhas `Plane.002/.017/.004/.015/.021/.006/.001/.020/.012/.013/.011`; **nenhum material** `vagina`/`asshole`; `Plane.015` exporta só `clothes.061`. A geometria nunca chegou ao jogo.

### 4.3 Conclusão do defeito 4

- **"Pussy" existe** — como malhas pequenas e separadas, parenteadas ao osso `hips`, em **3 arquivos de cena** (`burnice_ceasar`, `burnice_lucy`, `burnice_burnice`). Não foi determinado se modelam uma **abertura/buraco real ou um patch fechado** (exigiria análise de boundary-loop — não feita; não afirmo nem uma coisa nem outra).
- **Não existe em `burnice_base.blend`** — o arquivo-base de onde a Burnice do jogo foi exportada — nem no GLB do jogo. Por isso a personagem do jogo não tem a geometria, embora o dono lembre de tê-la visto no Blender (ele viu nos arquivos de cena, não no base).
- **Ânus não existe em lugar nenhum** — só o nome em metadados (cryptomatte + material de zero faces).
- **Caminho decidido (dono, 2026-12-08 15:11): a abertura é autorada em Godot como morph — não modelar no Blender.** As malhas `pussy` dos arquivos de cena são um asset separado, não exportado; portá-las para o GLB/corpo seria uma decisão de modelagem/exportação (e o morph do canal já está sendo escavado ao longo do eixo invertido — ver §3, `opening_morph.gd:294-302`), não algo que esta auditoria execute.

---

## Resumo executivo

**Defeito 3 — poses que divergem do refazimento (curto):**

1. **Mira invertida em todas as poses vaginais** — haste a **178,8°** do canal real (`+pelvis.y`); tip 45–66 mm fora da âncora, sem engajar, em `prone`/`rear`/`chair`/`stand_lean`. Causa: `7376bd8` inverteu `_anatomical_inward`/`OpeningMorph._inward` para `−pelvis.y` enquanto `_zone` ficou em `+pelvis.y`; `a3c6f69` mirou com peso 0,98 no eixo errado.
2. **`chest_close`** — tip **44 mm abaixo** do meio dos seios (era +86 mm acima) e haste a 35° da horizontal (não vertical). Causa: `ed95646` apagou o ramo vertical do peito. O "89°" do refazimento não mede mira. Print do dono (tip para baixo) vs headless (tip para cima) — divergência aberta.
3. **`oral`** — cabeça pitch **+28,2°** (pedido −30°, no limite, rosto para baixo) e mão **106 mm** aos 10 s (não 79/64 mm aos 5 s). Causa: `a3c6f69` desabilitou `_lean`/`_auto_head` por inteiro.
4. **`low_front`** — mão **164 mm** (não 34 mm) e yaw do peito **−27°** (não −3°). Causa: deriva pós-`auto_hold` + sobre-correção de −24° no yaw.
5. **`prone`** — rosto para o chão (`face_up` −0,82, era −0,06). Causa: pedido de cabeça (0,0,0) em `5fba763` removeu o yaw de 40°.
6. **`free`** — torção persiste e deriva (yaw +1,4° → −7,4°, roll do peito até −21,2°).
7. **`prone`→`stand_lean`** — contaminação **não reproduzida** (joelhos 40,2°/40,1° = boot limpo).
8. Troncos de `prone`/`rear`/`chair`/`stand_lean` **confirmam** o refazimento (47,8°/20,1°/54,0°/−0,511); pelve e joelhos deslocaram em todas as poses (causas parciais em §3.7).

**Defeito 4 — veredito Blender:** geometria de "pussy" **existe em 3 arquivos de cena** (`burnice_ceasar`, `burnice_lucy`, `burnice_burnice`, malhas de 20–60 polígonos parenteadas ao `hips`) e **não existe** em `burnice_base.blend` nem no GLB do jogo; **ânus não existe em nenhum arquivo**. O dono lembra certo dos arquivos de cena, mas o modelo-base exportado não a tem — e a abertura continua sendo autorada em Godot como morph, por decisão dele.

## Apêndice — fontes

- Sonda: `/tmp/auditb_probe.gd`; logs `/tmp/auditb_{free,oral,oral2,rear,chair,low_front,prone,stand_lean,chest_close,trans}.log`.
- Scripts Blender: `/tmp/blend_audit.py`, `/tmp/blend_deep.py`, `/tmp/blend_matfaces.py`, `/tmp/blend_place.py`; saídas `/tmp/burnice_base_deep.txt`, `/tmp/deep_{natsuki_base,yuri_backshots,yuri_backshots_alt,burnice_blow,burnice_ceasar,burnice_lucy,burnice_burnice}.txt`.
- Código: `adult_interaction.gd` (`_anatomical_inward` 907, `_place_attached` 1000–1140, pesos 1097, `_zone` 1545, `_oral_grip_point` 2803, `_lean` ~2024, `_auto_head` ~2155); `opening_morph.gd` (`_inward` 294); `gameplay.gd` (prone 735–775, rear 877+, oral 888+, `adjust_reference` 1036+); `sex_positions.gd`; `character_profile.gd:73` (limite de pitch 28°).
- Commits: `461d6c4` (canal anatômico), `7376bd8` (flip do eixo), `ed95646` (apaga ramo do peito), `5fba763` (pedidos de pose), `a3c6f69` (mira 0,98 + desabilita `_lean`/`_auto_head`).
