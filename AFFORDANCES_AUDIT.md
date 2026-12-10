# Auditoria das affordances — ROSE 1.4.10

**Data:** 2026-12-08 · **Autor:** auditoria (Muse, subagente)
**Checkout:** `~/workspace/rose-1.4.10/phase-2-1-2/proj-5802/`
**Branch:** `rose/buburosto-phase-2-2-refinement` · **HEAD local:** `d39d7e2`
**Personagem:** Burnice (padrão de inicialização). BUBUROSTO intacta, não editada.
**Especificação:** `docs/AFFORDANCES.md` (1115 linhas, HEAD de referência `2402738`)
**Desenho original:** `~/workspace/rose-1.4.10/phase-2-2/CONTROL_INTERFACE_DESIGN.md` §8.1
**Método:** leitura do código + sondas `SceneTree` headless (Godot 4.7.2,
`~/workspace/rose-1.4.10/phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`),
um processo por vez, sem `--quit-after`. Sondas temporárias em `/tmp`
(`probe_affordances_audit*.gd`), não versionadas. Viewport da sonda:
1080×2340 físico → **400×867 lógico** (o `resize_game()` usa escala de
conteúdo; é a mesma escala lógica do S25 em retrato). Todas as medidas em
px abaixo são **px lógicos** — a mesma escala que o dono vê no aparelho.
**S25 é o juiz:** nada aqui é aprovação no aparelho; headless só prova lógica.

## 0. Aviso de baseline — leia isto primeiro

**Os commits da "melhoria interativa" NÃO estão neste checkout.**
A descrição da tarefa citava `4d00601` / `fbccc9c` / `c046831` / `2884ccd` /
`5359d2e` (opacidade 0,60; glifo 28 px; F2 com ícone movido 64 px; F5 com
arraste que fica na forma; pegada MCP 70°/PIP 85°/DIP 55°, polegar +50°,
palma de 28 mm para 4 mm; fecho em ~0,3 s). Verificado:

- `git log --all` não contém nenhum desses hashes; `git cat-file -t 2884ccd`
  (e os demais) retorna `fatal: Not a valid object name`.
- O código presente é o da implementação original (`79bc0f2` /
  `86fa2bd` / `cf68c9b`): **opacidade ainda 0,42**
  (`gameplay_ui_controller.gd:368`), **sem deslocamento de 64 px da F2**
  (`place_affordances` só desloca F1 −28 e F5 +28), **sem pegada
  MCP/PIP/DIP** (o `curl` das mãos da forma é fixo em 0,62), **sem
  roteamento de "ficar na forma" para a F5**.

Consequência: esta auditoria audita o código **pré-melhoria**. Se o dono
testou no S25 o ZIP `2884ccd`, o que ele viu **não** é o que está auditado
aqui — e o próximo prompt precisa pedir a re-aplicação desses itens (eles
estão na lista de defeitos abaixo como P1-6/P1-8, com os valores-alvo).
Os commits de contato/abertura do Grok (`461d6c4`/`7376bd8`/`66dd2e6`/
`4194793`) também não estão aqui (push com `401 Bad credentials`) — fora
do escopo desta auditoria.

**Veredito S25 já registrado como fato (ZIP `86fa2bd`, 2026-12-08 14:06):**
a peça ainda mirava para baixo na vertical; opacidade 0,42 baixa demais;
F2 (peito) não foi encontrada; F5 (abrir os lados) não funcionava; as mãos
devem agarrar de forma que faça mais sentido e, ao agarrar, devem
realmente agarrar. O dono agora diz que a affordance "não ficou muito
boa" — sem detalhar o que viu de novo. Nada do novo veredito foi
inventado aqui: os defeitos abaixo são os que o código e as medidas
mostram, e os itens do veredito antigo estão marcados como tal.

---

## 1. Tabela spec × implementação

Legenda: **=** implementado como especificado · **≠** implementado diferente
(como e porquê) · **✗** ausente · **~** parcialmente / com defeito medido.

| Item da spec | Estado | Onde / evidência |
|---|---|---|
| §2.1 Ícone em quadrado sobre a parte do corpo, posição por `unproject_position` a cada quadro | **=** | `gameplay_ui_controller.gd:412-427` (`place_affordances`); âncora em `affordances.gd:105-116` (`anchor_of`) |
| §2.1 Opacidade baixa em repouso (recomendado 0,35–0,50) | **=** (mas rejeitado no S25) | `gameplay_ui_controller.gd:368` — `modulate` 0,42. Dentro da faixa da spec; o dono disse "0,42 baixa demais" (veredito `86fa2bd`). Ver P1-6 |
| §2.1 Área de toque 44×44 | **=** | Botões 44×44 (`gameplay_ui_controller.gd:364-367`, `:418-427`) |
| §2.1 Glifo dentro do quadrado (pode ser menor) | **=** (mas pequeno demais na prática) | `button()` fixa `icon_max_width` 19 (`gameplay_ui_controller.gd:44`); glifo renderizado ~19 px num quadrado de 44 px. Ver P1-6 |
| §2.1 Visibilidade: âncora na tela e à frente da câmera | **=** | `affordances.gd:88-97` (`_on_screen`: `is_position_behind` + rect da viewport) |
| §2.1 Bloqueio de entrada (ícone seleciona, não arrasta) | **=** | `gameplay_ui_controller.gd:161-168` (`blocks_input`: painel, rail, `center`, `eye`, `restore`, `affordance_release`, botões de forma, altura) |
| §2.1 Glifos em `icons.gd` (7 novos) | **=** | `gameplay/ui/icons.gd:24-30` — `eye_open`, `eye_closed`, `hands_hip`, `hands_chest`, `hand_head`, `piece_advance`, `hands_open_hip` |
| §2.2 Olho no canto superior direito, 44×44, à direita do `center`, vão 8 px | **=** | `gameplay_ui_controller.gd:112` (criação), `:233/:237` (`center` em `right-96`, olho em `right-44`); T1 passa |
| §2.2 Padrão: visualização ligada; persiste entre sessões | **=** | `gameplay.gd:179-181` (lê `ui/affordances_visible`, omissão = ligado; `sync_eye()`), `:1278` (grava em `save_preferences()`); `set_minimal` mantém o olho visível (`gameplay_ui_controller.gd:193-194`) |
| §2.3 Olho fechado esconde ícones + linha + instrução; forma continua ativa; arraste direto igual | **=** | `gameplay_ui_controller.gd:412-439` (linha/instrução só com `layer.visible`); `affordances.gd:212-221` (`hands()` não lê `visible`); sonda: olho fechado com F1 ativa → forma e mãos mantidas, ícones e linha escondidos; T3 passa |
| §2.4 Arraste direto não lê o olho | **=** | `direct_touch_test.gd`: 0 falhas; T3 passa (`begin_penis_touch` e `begin_touch` com o olho fechado) |
| §3.1 Escolher esconde as outras; linha + instrução aparecem | **=** | `affordances.gd:118-126` (`icons()` vazio com forma ativa); `gameplay_ui_controller.gd:412-439` |
| §3.2 A forma trava as mãos; o gesto move a forma | **~** | Mãos travadas: sim (`gameplay.gd:1716-1717` injeta `affordances.hands()` em `hand_contacts()`). Gesto move a forma: sim no código (`affordances.gd:223-250`, `gameplay.gd:1621-1623`), **mas só arranca se o toque começar em fundo vazio** — ver P0-1 |
| §3.3 Cada forma define mãos / onde / juntas / limite | **=** | `affordances.gd:18-27` (`POSE_FORMS`), `:197-221` (`hands()`), `:162-194` (`line_world()`) |
| §3.4 Soltar pelo controle × da linha | **=** | `gameplay_ui_controller.gd:389-394` (`affordance_release` → `affordances.release()`); T6 passa |
| §3.4 Tocar noutra opção troca direto, sem passar por "nenhuma forma" | **≠** | No estado, `select()` aceita trocar (T6 passa). **Na UI é impossível:** com uma forma ativa os ícones somem (§3.1), então não há outra opção tocável — trocar exige soltar primeiro (×, arraste direto ou troca de pose). Tensão interna da spec (§3.1 × §3.4). Ver P2-10 |
| §3.4 Arraste direto noutro ponto solta a forma | **=** | `gameplay.gd:1487-1500` (`start_gesture`: `direct` → `affordances.release()`); T6 passa |
| §3.4 Troca de pose solta a forma | **=** | `cancel_gestures()` → `affordances.release()` (`gameplay.gd:1393-1394`); T8 passa |
| §3.4 Soltar o olhar NÃO solta a forma | **=** | `toggle_observation()` (`gameplay.gd:1303-1307`) não toca em `affordances` |
| §3.4 `recenter()` solta a forma (via `select_position("free")`) | **=** | `recenter()` → `select_position("free")` → `cancel_gestures()` (`gameplay.gd:1393-1394`) |
| §4.1 Linha mostra o limite real do código, em espaço de tela (HUD) | **=** | `affordance_line.gd` (Control full-rect, `draw_line`); extremos de `line_world()` a partir de `_max_insert()` / fórmulas de `_drag_part`; T7 passa para F2/F4/F5 |
| §4.1 Instrução pt-BR junto à linha | **~** | Texto existe (`affordances.gd:37-43`, `gameplay_ui_controller.gd:434`), **mas corta na borda direita em retrato** — ver P0-4 |
| §4.2 F2: ícone entre os seios; linha vertical no centro; arrastar para cima junta | **=** | Ícone no ponto médio do peito (`affordances.gd:113-115`, `:119-121`); linha vertical (`:179-186`); gesto para cima aumenta `pull` (`:229-231`); T7 F2 passa (dx 1,3 / dy 37,8 no teste) |
| §4.3 F1: ícone acima do quadril; linha horizontal; um gesto move as duas; abre e fecha | **~** | Ícone/ linha: sim. **Abrir e fechar: não** — `pull` segue `|Δx|` a partir da origem do toque (`affordances.gd:228`): arrastar para a esquerda abre tanto quanto para a direita; fechar só retraçando até à origem. Ver P1-7 |
| §4.4 F3: mão na cabeça; gesto move a cabeça para a frente/trás; linha mostra o alcance | **~** | Mão na cabeça: sim (T5 passa). **O gesto não move a cabeça como comandado** (ver P0-3). A fórmula do alcance era [A VERIFICAR] na spec; o código inventou `HEAD_RANGE` 0,045 m para a linha e 0,04 m para o drive — valores diferentes entre si |
| §4.5 F4: ícone sobre o objeto; linha ao longo do eixo, recuo total → avanço máximo; gesto só ao longo da linha | **~** | Linha: sim (T7 passa, extremos batem com o tip em 0 e no máximo). Gesto ao longo do eixo: sim (`affordances.gd:237-250`). **Mas morto em `low_front`** (eixo projetado 1,7 px < limiar de 4 px) — ver P1-5 |
| §4.6 F5: ícone no quadril; linha horizontal; gesto só abre | **~** | Ícone/linha: sim (T7 F5 passa). **O gesto não arranca na prática** — tocar no quadril, na linha ou no objeto solta a forma (ver P0-1) |
| §4.7 Linha só com forma ativa; some com o olho; controle × 44×44; nunca atravessa botão/painel; abrir o painel solta a forma | **=** (exceto o "nunca atravessa") | Linha × e painel: sim (`gameplay_ui_controller.gd:186-187`, `open_tab` solta a forma — regra [NOVO] implementada). "Nunca atravessa botão/painel": **não há verificação** — a linha é desenhada atrás dos controles (`move_child(affordance_line,0)`, `:375`) e passa por baixo deles se cruzar; não medido como defeito visível, mas não garantido |
| §5.1 Tabela de formas por pose | **=** | `affordances.gd:18-27` — `rear` F1/F4/F5, `chair` F1/F4, `prone` F1/F4/F5, `stand_lean` F1/F4, `chest_close` F2/F4, `oral` F3/F4, `low_front` F3/F4, `free` F3/F5; depreciadas sem formas (`_offered_ids`, `:86-90`) |
| §5.1 Nenhuma forma prende um lado só; as mãos dela não são forma | **=** | Não há forma de um lado só; `hands()` só injeta mãos do parceiro; a mão dela continua por autonomia |
| §6 Remoção dos botões E/D (código + chamadas `refresh_lock`) | **=** | T2 passa (`side_buttons` vazio; métodos removidos; nenhum botão "E"/"D"); mecanismo mantido (`contacts`, `toggle_contact_lock`, `release_side`, `side_busy`) |
| §7.1 Módulo `affordances.gd` (`RefCounted`), possuído por `gameplay.gd`, render no controlador | **=** | `gameplay/affordances.gd` (262 linhas); `gameplay.gd:18,34,109`; render em `gameplay_ui_controller.gd` |
| §7.2.1 Ramo novo em `hand_contacts()`, depois do ciclo de `hip_contact.held`, antes do bloco de abertura | **=** | `gameplay.gd:1716-1717` (depois do ciclo `:1712-1714`, antes da normalização de `aperture` `:1718-1721`) |
| §7.2.1 Dicionários via `_hand()`, ids −60/−61 estáveis, `mesh="sketchfab"`, `curl` 0,62, `normal = point − câmera`, `side` pelo sufixo | **=** | `affordances.gd:184-207` (`_hand` com `normal` ponto−câmera, `curl` 0,62, ids −60/−61, `mesh` forçado em `:209-210`); T5 passa |
| §7.2.1 Alvo = objetivo de `_drag_part()` no `opens` corrente (peito/quadril); F3 na boca | **=** | `hip_goal` (`affordances.gd:135-141`) e `chest_goal` (`:143-149`) reproduzem os termos de `_drag_part` (`adult_interaction.gd:1913+`: 0,105/0,030 quadril; 0,060/0,020 peito); F3 usa `anchor("oral")` + `head_goal()` |
| §7.2.1 F3 `side` | **✗** (ainda [A VERIFICAR]) | O código escolheu `"r"` (`affordances.gd:206`) com comentário "a confirmar — Apêndice A não cobre F3". Sem medição que o confirme |
| §7.3 Não escreve no esqueleto/Active Body; não muda `drag_penis`/`begin_touch`/`begin_grab`/`_drag_part`/`_max_insert` | **=** | Checagem estática T9 passa (zero ocorrências de `Skeleton3D`/`set_bone_`/`set_blend_shape_` em `affordances.gd`); o diff de `79bc0f2` em `adult_interaction.gd` só **acrescenta** `entry_retreat`/`entry_limit` e o lag visual de morphs — não altera os caminhos de arraste |
| §8.1 Testes T1–T9 em `tests/s25_affordances_test.gd` | **=** (teste existe; T9 instável — ver §5) | 247 linhas; T1–T8 passam; T9 falha de forma não determinística em 2 corridas |

**Divergência desenho → spec (resolvida a favor da spec):** o desenho §8.1
dizia que "o travamento por lado passa a ser uma das formas oferecidas";
a spec §6 decidiu o contrário (nenhuma forma de um lado só) e a
implementação segue a spec. Nada a fazer — só registro.

---

## 2. Medidas por forma e por pose

Viewport lógico 400×867 (retrato, compacto), Burnice, após assentamento
da pose. "Centro" = centro do botão 44×44 do ícone.

### 2.1 Ícones: posição e sobreposição

| Pose | Ícones oferecidos | Centros (px) | Distância entre centros |
|---|---|---|---|
| `rear` | F1, F4, F5 | F1 (196, 411); F4 (197, 442); F5 (196, 467) | F1–F4 **31,2**; F4–F5 **24,8**; F1–F5 56,0 |
| `chest_close` | F2, F4 | F2 (200, 453); F4 (200, 372) | F2–F4 80,8 |
| `oral` | F3, F4 | F3 (111, 141); F4 (198, 405) | 277,8 |
| `prone` | F1, F4, F5 | F1 (199, 408); F4 (199, 457); F5 (199, 464) | F1–F4 49,2; F1–F5 56,0; F4–F5 **6,8** |
| `chair` | F1, F4 | F1 (201, 394); F4 (201, 423) | F1–F4 **28,9** |
| `stand_lean` | F1, F4 | F1 (200, 398); F4 (200, 425) | F1–F4 **26,5** |
| `low_front` | F3, F4 | F3 (79, 372); F4 (204, 436) | 140,1 |
| `free` | **nenhum visível** | — | Âncoras da cabeça e do quadril fora do quadro no enquadramento padrão; `icons()` = `[]` |

**Leitura:** botões têm 44 px; centros a menos de 44 px sobrepõem-se.
Em `prone`, F4 e F5 estão a **6,8 px** (o verificador mediu 2,5 px noutra corrida — pior) — o centro de F4 cai **dentro** do
botão de F5, e F5 é desenhado por cima (criado depois), logo **F4 não é
tocável em `prone`**: tocar no sítio de F4 seleciona F5. Em `rear`,
`chair` e `stand_lean`, F1–F4 e F4–F5 sobrepõem-se parcialmente
(24,8–31,2 px; o verificador mediu em `rear` F1–F4 15,8 px e F4–F5
41,8 px — as distâncias exatas variam entre corridas, posição do
tip/estado de assentamento; a sobreposição confirma-se): os centros ainda são tocáveis, mas as bordas confundem-se
e o toque perto da borda erra a forma. Causa: F1/F5 partilham a âncora do
ponto médio do quadril (só ±28 px em Y) e F4 ancora no tip, que em
`rear`/`prone` projeta-se no mesmo sítio. Em `chest_close`, F2 está a
82,2 px do tip — sem sobreposição nesta build (ver P1-9 sobre o veredito
"F2 não encontrada").

### 2.2 Linha e instrução (forma ativa)

| Forma / pose | Linha (px) | Instrução (13 px) | Borda direita do texto |
|---|---|---|---|
| F1 / `rear` | ~227 px, horizontal | "Arraste para os lados para abrir e fechar os dois lados juntos." (374 px) | **578,5 — corta 178,5 px** |
| F5 / `rear` | ~227 px, horizontal | "Arraste para os lados para abrir." (195 px) | ≈400 — marginal: cabe por ~0 px numa corrida, corta 3–4 px nas restantes (verificador) |
| F4 / `rear` | 37,4 px | "Arraste ao longo da linha para avançar e recuar." (291 px) | **500,7 — corta 100,7 px** |
| F2 / `chest_close` | 83,5 px, vertical | "Arraste para cima para juntar ao centro." (244 px) | **451,7 — corta 51,7 px** |
| F4 / `chest_close` | 139,7 px | mesma de F4 (291 px) | **498,9 — corta 98,9 px** |
| F3 / `oral` | **6,5 px** | "Arraste para mover a cabeça para frente ou para trás." (327 px) | **536,8 — corta 136,8 px** |
| F4 / `oral` | 84,0 px | mesma de F4 (291 px) | **497,2 — corta 97,2 px** |

A linha de F3 tem 6,5 px — o alcance ±4,5 cm projeta-se quase sobre si
próprio porque a direção é praticamente o eixo da câmera. A linha de
F1/F5 tem ~227 px (a abertura máxima projetada — o verificador mediu 225–229 px, estável; os 26,1 px do auditor estavam errados). O texto começa sempre no
ponto médio da linha + (8, −22) (`gameplay_ui_controller.gd:434`), sem
`autowrap` e sem recorte — em retrato (400 px de largura lógica) todas as
instruções passam da borda direita e são cortadas pela
tela, exceto a de F5, que fica no limite (cabe por ~0 px numa corrida, corta 3–4 px nas restantes — verificador). O ponto médio da linha não muda com a correção do comprimento, por isso os cortes da tabela mantêm-se — mas a linha ocupa quase toda a largura do ecrã, o que agrava a preocupação do §4.7. O botão de soltar (×, 44×44) fica na ponta `b` da linha
(`gameplay_ui_controller.gd:436`) e é visível com a forma ativa.

### 2.3 F4: eixo projetado e `_max_insert()` por pose

| Pose | Eixo projetado (px) | `_max_insert()` (m) | Estado do gesto |
|---|---|---|---|
| `rear` | 86,1 | 0,158 | funciona |
| `chair` | 70,9 | 0,153 | funciona |
| `prone` | 64,8 | 0,153 | funciona |
| `stand_lean` | 28,0 | 0,153 | funciona, ganho grosso (`span/40`) |
| `low_front` | **1,7** | 0,153 | **morto** — abaixo do limiar de 4 px |
| `oral` | 61,9 | 0,123 | funciona |
| `chest_close` | 141,5 | 0,143 | funciona |

O gesto F4 projeta `entry_retreat`/`entry_limit` e desiste se o eixo
tiver menos de 4 px (`affordances.gd:246`). Em `low_front` o objeto
aponta para a câmera e os dois extremos projetam-se no mesmo pixel.
Condição de medição: inserção zerada, como o T7 — os valores do eixo
variam com a fase do vaivém automático (o verificador mediu `chair`
25–71 px, `rear` 41–84 px e `oral` 62–71 px entre corridas). As
conclusões qualitativas mantêm-se: só `low_front` fica morto e
`stand_lean` com ganho mínimo.

### 2.4 Gesto da forma: onde o toque arranca

Com F5 ativa em `rear` (medição direta de `start_gesture`):

| Toque em | `part_at` / `_penis_hit` | Resultado |
|---|---|---|
| Ponto médio do quadril (197, 443) | `penis_hit=true` | **Forma solta** (`active=''`) |
| Ponto médio da linha F5 | `penis_hit=true` | **Forma solta** |
| Fundo vazio, ex. (20, 100), (380, 830), (20, 830), (380, 100) | vazio | Gesto da forma arranca (`has_gesture=true`) |

Ou seja: o único sítio onde o gesto da forma arranca é o fundo vazio — e
a instrução nunca diz isso. Tocar no corpo, na linha ou no objeto solta
a forma em vez de a conduzir (regra §3.4 aplicada ao contrário do que o
usuário espera quando está a olhar para a linha).

### 2.5 F1: abrir e fechar

`drag_gesture` (`affordances.gd:228`): `pull = gesture_pull + |Δx| / 85`.
Medido: após +85 px → `pull` 1,0; de volta à origem → 0,0; após −85 px →
1,0 outra vez. Não há direção: arrastar para a esquerda abre tanto como
para a direita; fechar só retraçando exatamente até ao ponto de origem.

### 2.6 F3: a cabeça não se move como comandado

`head_shift` = 1,0 (arraste vertical completo de 85 px). Coroa medida por
`_bone_point("head", ...)` em `oral`:

| Tempo | Deslocamento da coroa ao longo de `facing` | Deslocamento total |
|---|---|---|
| +30 quadros | ~0 | ~4 mm |
| +60 / +90 quadros | ~0 | ~5–7 mm |
| +120 quadros (2 s) | **−7,9 mm** | ~33 mm |
| +180 quadros (3 s) | — | ~52 mm, em direção não comandada (−x, −z) |

A linha de +120 quadros usa os números do verificador (medição independente: −7,9 mm ao longo de `facing`, ~33 mm totais; o auditor tinha medido 0,0 m / ~5 mm — variação entre corridas; a conclusão mantém-se: nenhum movimento ao longo da direção comandada).

Em `free` assentado (5 s após a transição), a mesma ordem move a coroa ~14 mm ao longo da direção em 2 s — o drive é lento por si só (o verificador mediu 18,9 mm totais, 13,7 mm ao longo de `facing`, aos +120 quadros; os ~82 mm do auditor foram quase certamente medidos durante a transição oral→free). Em
`oral`, o drive (`_drive_form_head`, `gameplay.gd:1365-1370`, mola com
`dt*0.35`, alvo coroa + `facing`×0,04 m) perde para os grips da zona
(`_auto_head` / seguimento do objeto) que seguram a boca no sítio. A
linha promete ±4,5 cm (`HEAD_RANGE`, `affordances.gd:7`) e o drive mira
4,0 cm — nem os dois valores batem entre si, nem o drive os entrega de
forma controlada na estação.

### 2.7 Pegada (mãos da forma)

Com F1 ativa em `rear`, `hand_contacts()` devolve os dois contatos da
forma (ids −60/−61, lados `l`/`r`, pontos a < 0,02 m das âncoras —
T5 passa) e os slots visuais são criados (`hands.slots` = [−60, −61],
fade ~0,58 após 10 quadros). Mas:

- `curl` é **fixo em 0,62** (`affordances.gd:188` → `_hand(..., .62, ...)`),
  não muda ao selecionar a forma nem ao arrastar.
- O polegar **nunca é articulado**: `pose()` só percorre
  Index/Middle/Ring/Pinky (`procedural_hands.gd:133-141`); o polegar fica no
  repouso (o próprio ficheiro o diz no comentário do topo).
- A palma fica a **26,8 mm** do ponto de contacto
  (`sync`: `point − normal·(0,02 + 0,018·(1−curl))`,
  `procedural_hands.gd:51`, com `curl` 0,62) — distância fixa, sem
  aproximação ao agarrar.
- `aperture` é normalizada para 1,0 com duas mãos da forma e `pose()`
  nem a usa — não há variação visível de abertura.

Isto é o "não agarra de verdade" do veredito S25, no código: a mão
aparece no sítio certo, com os dedos sempre na mesma curvatura, sem
fechar ao agarrar nem aproximar a palma.

### 2.8 Olho (verificado por sonda)

Com F1 ativa e o olho fechado: `active` continua `F1`, os contatos
−60/−61 continuam em `hand_contacts()`, nenhum ícone visível, linha
escondida, glifo do olho muda para fechado. Ao reabrir, tudo volta.
Persistência confirmada no código (`gameplay.gd:179-181`, `:1278`).

---

## 3. O que funciona (não mexer)

- Olho: posição, tamanho, persistência, esconde só a visualização,
  mantém a forma ativa (T1, T3 passam; sonda §2.8).
- Remoção dos botões E/D (T2 passa); o mecanismo por baixo continua para
  o arraste direto por lado.
- Escolher esconde as outras; soltar devolve os ícones (T4, T6 passam).
- Mãos da forma nos alvos certos, lados certos, ids estáveis (T5 passa).
- Linha F4 = limite real: extremos batem com o tip em avanço 0 e no
  máximo (T7, desvio 0,0); linha F2 vertical pelo meio do peito (T7);
  linha F5 = abertura máxima (T7).
- Troca de pose limpa a forma e recalcula as opções (T8 passa).
- Abrir o painel solta a forma (`gameplay_ui_controller.gd:186-187`).
- `toggle_observation` não solta a forma; `recenter()` solta (via pose).
- Arraste direto ignora o olho e continua igual
  (`direct_touch_test.gd`: 0 falhas).
- A forma não escreve no esqueleto nem no Active Body (checagem estática
  T9 passa; `affordances.gd` não referencia escrita em ossos).

---

## 4. Defeitos priorizados, com causa e sugestão

### P0-1 — O gesto da forma não arranca onde o usuário toca (F5 "não funciona")

- **O que está errado:** com uma forma ativa, tocar no quadril, na linha
  ou no objeto **solta a forma** em vez de iniciar o gesto (§2.4). O
  gesto só arranca em fundo vazio, que a instrução nunca menciona. É o
  defeito que melhor explica o veredito S25 "F5 não funcionava" — e afeta
  F1, F2 e F3 da mesma forma (qualquer toque sobre o corpo é "direto").
- **Causa provável:** `start_gesture()` (`gameplay.gd:1483-1500`):
  com forma ativa, `adult._penis_hit(pixel)` (34 px do segmento,
  `adult_interaction.gd:1186-1200`) ou `part_at(pixel) != ""` (raio 26 px,
  `adult_interaction.gd:1162-1184`) ou qualquer ponto do corpo via
  `picker.cast` + `body_point_visible` classifica o toque como direto e
  chama `affordances.release()` (`:1493`). A linha e a instrução não
  bloqueiam entrada (`affordance_line` é `MOUSE_FILTER_IGNORE`,
  `affordance_line.gd:8`) e não há zona de arraste própria da forma.
- **Sugestão:** dar à forma ativa uma **zona de arraste própria**: o
  toque sobre a linha (ou a até ~22 px dela) ou sobre a instrução inicia
  o gesto da forma em vez de soltar; só o toque no objeto/corpo **fora**
  da linha continua a soltar para o arraste direto. E dizer na instrução
  onde arrastar (ex.: "Arraste a linha para os lados para abrir."). Não
  mudar `part_at`, `_penis_hit` nem o arraste direto — só a precedência
  quando há forma ativa. Teste: com F5 ativa, tocar no ponto médio da
  linha arranca o gesto (`has_gesture` verdadeiro) e `pull` cresce; tocar
  no objeto continua a soltar a forma.

### P0-2 — Ícones sobrepostos: F4 não é tocável em `prone`; F1/F4/F5 colidem em `rear`/`chair`/`stand_lean`

- **O que está errado:** centros a 2,5–6,8 px (F4–F5 em `prone` — verificador: 2,5 px), ~16–42 px
  (F1–F4, F4–F5 em `rear`/`chair`/`stand_lean` — as distâncias exatas variam entre corridas; verificador em `rear`: 15,8/41,8 px) com botões de 44 px
  (§2.1). Em `prone` o centro de F4 está dentro do botão de F5 (desenhado
  por cima) — tocar em F4 seleciona F5.
- **Causa provável:** todos os ícones ancoram no mesmo ponto projetado
  (ponto médio do quadril vs. tip) e só F1/F5 têm deslocamento (±28 px em
  Y, `gameplay_ui_controller.gd:418-419`); F4 não tem nenhum.
- **Sugestão:** separar as âncoras no ecrã — ex.: F4 deslocado ao longo
  do eixo projetado do objeto, F1/F5 espalhados na horizontal em vez de
  na vertical, ou um pequeno leque radial quando duas âncoras projetam a
  menos de 44 px. Acrescentar ao teste de affordances uma asserção de
  geometria: em cada pose jogável, a distância mínima entre centros de
  ícones visíveis é ≥ 44 px. Não mudar as âncoras 3D nem as formas — só o
  deslocamento em ecrã dos botões.

### P0-3 — F3: o gesto não move a cabeça na estação

- **O que está errado:** com `head_shift` = 1,0, a coroa move-se 0,0 m ao
  longo da direção comandada em 2 s em `oral`, e ~5 cm numa direção não
  comandada ao fim de 3 s (§2.6). A linha mostra ±4,5 cm que o gesto não
  entrega.
- **Causa provável:** `_drive_form_head()` (`gameplay.gd:1365-1370`)
  aplica `apply_grip("head", ..., dt*0.35)` — uma mola fraca — que perde
  para os grips da zona oral (`_auto_head`, `adult_interaction.gd:1913+`)
  que seguram a boca no sítio durante a estação. O alvo é a coroa +
  `facing`×0,04 m, mas não há servo de posição nem autoridade para vencer
  o grip da zona.
- **Sugestão:** definir **um** alcance para a cabeça (linha e drive com o
  mesmo valor, medido) e dar ao drive autoridade suficiente para mover a
  cabeça na estação sem soltar o engajamento — ou, se a cabeça não puder
  mover-se com o objeto engajado, encurtar a linha para o que o drive
  entrega e dizê-lo na instrução. Medir no teste: com F3 ativa e arraste
  completo, a coroa desloca-se ≥ 80% do alcance da linha ao longo de
  `facing` em ≤ 1 s, sem a pelve se mover além da tolerância de repouso.
  Não tocar em `_auto_head` nem no Active Body sem medir o defeito.

### P0-4 — As instruções são cortadas na borda direita em retrato

- **O que está errado:** F1 corta 178,5 px; F3 136,8 px; F4 ~100 px; F2
  51,7 px; F5 fica no limite (§2.2 — cabe por ~0 px numa corrida, corta 3–4 px nas restantes). O usuário não lê a instrução inteira.
- **Causa provável:** `affordance_text.position = (pa+pb)*.5 + (8, −22)`
  (`gameplay_ui_controller.gd:434`), `autowrap` desligado e `clip_text`
  falso — o texto começa perto do centro do ecrã (400 px de largura
  lógica) e estende-se para a direita, para fora da tela.
- **Sugestão:** ancorar a instrução à esquerda (ex.: começar em x = 10
  px, ou centrada no ecrã) com `autowrap` e largura máxima de 380 px, ou
  encurtar os textos; manter o tamanho 13 px. Acrescentar ao teste: com
  cada forma ativa, a borda direita do texto ≤ largura lógica do HUD.

### P1-5 — F4 morto em `low_front` (e ganho grosso em `stand_lean`)

- **O que está errado:** eixo projetado de 1,7 px em `low_front` — abaixo
  do limiar de 4 px — o gesto não faz nada; em `stand_lean` são 28 px e o
  ganho vira `span/40` (o mínimo), ou seja, controlo grosso (§2.3).
- **Causa provável:** `_drag_piece()` (`affordances.gd:237-250`): quando
  o objeto aponta para a câmera, `entry_retreat` e `entry_limit`
  projetam-se no mesmo pixel e `axis.length_squared() < 16` retorna sem
  agir (`:246`).
- **Sugestão:** quando o eixo projetado for menor que o limiar, usar um
  eixo de ecrã fixo (ex.: vertical) com o mesmo mapeamento de ganho, ou
  esconder o gesto de F4 nessa pose e dizê-lo (a linha continua a mostrar
  o limite). Medir por pose no teste: eixo projetado e ganho efetivo.

### P1-6 — Opacidade 0,42 e glifo 19 px: os ícones não se descobrem

- **O que está errado:** é o item "opacidade 0,42 baixa demais" do
  veredito S25 (`86fa2bd`). O glifo renderiza a ~19 px
  (`icon_max_width` 19, `gameplay_ui_controller.gd:44`) dentro de um
  quadrado de 44 px, com traço `#f5d6e7` a 0,42 de opacidade sobre o
  corpo — pictograma pequeno e de baixo contraste.
- **Causa provável:** valores escolhidos na implementação original
  (`gameplay_ui_controller.gd:368` e `:44`); a spec recomendava 0,35–0,50,
  por isso 0,42 está "conforme a spec" e ao mesmo tempo rejeitado no
  aparelho.
- **Sugestão:** subir a opacidade de repouso para **0,60** e o glifo para
  **~28 px** (valores da melhoria que não está neste checkout — ver §0),
  mantendo a área de toque 44×44. Atualizar a faixa da spec (§2.1,
  0,35–0,50) para o valor que o dono aprovar no S25, em vez de manter uma
  faixa que o aparelho já rejeitou. Verificar o contraste sobre a pele em
  cada pose.

### P1-7 — F1: o gesto não tem direção (não fecha)

- **O que está errado:** `pull` segue `|Δx|` (§2.5) — arrastar para a
  esquerda abre tanto como para a direita; a instrução promete "abrir e
  fechar".
- **Causa provável:** `drag_gesture()` (`affordances.gd:228`) usa
  `absf(delta.x)`.
- **Sugestão:** usar o Δx com sinal ao longo do eixo da linha (ex.:
  para a direita abre, para a esquerda fecha, ou seguir a direção da
  linha projetada), com `pull` preso a [0, 1]. Para F5 o "só abre" é da
  spec (§4.6) e pode ficar — mas a F1 tem de fechar.

### P1-8 — A pegada não fecha ao agarrar (mão sempre igual)

- **O que está errado:** `curl` fixo 0,62, polegar parado, palma a 26,8 mm
  fixos (§2.7). É o "ao agarrar, devem realmente agarrar" do veredito S25.
- **Causa provável:** os dicionários da forma passam `curl` constante a
  `_hand()` (`affordances.gd:184-207`) e `pose()` só articula quatro
  dedos (`procedural_hands.gd:133-141`).
- **Sugestão:** variar o `curl` com o estado da forma (ex.: rampa de
  0,3 em repouso para ~0,85 com a forma ativa / com o `pull`), articular
  o polegar junto, e aproximar a palma do ponto de contacto à medida que
  o `curl` sobe. Medir por sonda: `curl`, ângulo do polegar e distância
  palma–superfície com a forma ativa vs. inativa. Não tocar na BUBUROSTO
  nem remodelar proporções; só o comportamento das mãos do parceiro.
- **Decisão do dono (Lucas, 2026-12-10 16:49):** a referência do fechamento é a **mão do Menu V1** — a mão fecha ao redor do que agarra. Vale para o aperto do titjob (as mãos dele fechando ao redor dos seios/peça — spec `phase-2-2/scratch/titjob-squeeze/TITJOB_SQUEEZE_SPEC.md` §3.4) e para qualquer agarrar/apertar futuro. Fallback autorizado: mãos do V1 no lugar das dele, integradas ao braço dele de maneira convincente (nada flutuante/descolado). **Pendência:** localizar a implementação exata da mão do V1 no histórico do repo (nenhuma branch `hand-grip` nos refs desta worktree; o local exato ainda precisa ser cravado no remoto/histórico completo).

### P1-9 — F2 "não foi encontrada" no S25 (ZIP `86fa2bd`)

- **O que está errado (fato do dono):** em `chest_close`, a F2 não foi
  encontrada no aparelho.
- **O que a auditoria mede nesta build:** o ícone de F2 está a 82,2 px do
  tip (sem sobreposição com F4), no ponto médio do peito, com opacidade
  0,42 e glifo 19 px, sobre o corpo. Não há sobreposição que explique o
  sucedido **nesta build** — a causa mais provável é a combinação
  P1-6 (opacidade + glifo pequeno + pouco contraste sobre o corpo) com o
  ícone assente exatamente sobre o peito, onde o objeto vertical passa
  por perto. Não inventar outra causa.
- **Sugestão:** aplicar P1-6 e dar à F2 um deslocamento em ecrã próprio
  (a melhoria ausente movia o ícone 64 px) para o separar visualmente do
  objeto; confirmar no S25 se passa a ser encontrável. Se o ZIP testado
  pelo dono já tinha esse deslocamento, a causa pode ser outra — pedir ao
  dono o que exatamente viu.

### P2-10 — Trocar de forma exige soltar primeiro (tensão §3.1 × §3.4)

- **O que está errado:** a spec promete troca direta ao tocar noutra
  opção (§3.4), mas as outras opções somem ao escolher uma (§3.1) — na
  UI não há outra opção tocável. O teste T6 só prova a troca ao nível do
  estado (`select()` direto).
- **Causa provável:** `icons()` retorna `[]` com forma ativa
  (`affordances.gd:118-126`).
- **Sugestão:** decisão do dono: **(a)** manter os outros ícones visíveis
  (esbatidos) com uma forma ativa, para a troca ser um toque; ou
  **(b)** manter como está e corrigir a spec §3.4 (troca = soltar e
  escolher). Enquanto não houver decisão, o × da linha é o único caminho
  de troca — e deve ser óbvio (ver P0-4: a instrução cortada não o
  explica).

### P2-11 — Em `free` não aparece nenhuma opção

- **O que está errado:** no enquadramento padrão de `free`, as âncoras da
  cabeça e do quadril estão fora do quadro → `icons()` = `[]`. A regra de
  visibilidade (§2.1) está a ser aplicada, mas o resultado é uma pose sem
  nenhuma affordance visível.
- **Causa provável:** enquadramento padrão de `free` + regra de
  visibilidade; não é um bug.
- **Sugestão:** nenhuma mudança de código pedida — registar como limite
  conhecido. Se o dono quiser opções em `free`, a decisão é de
  enquadramento, não de affordances.

### P2-12 — T9 é instável (não é defeito do produto)

- **O que está errado:** duas corridas idênticas de
  `s25_affordances_test.gd`: corrida 1 — 1 falha (delta de ossos 0,0148 >
  0,010); corrida 2 — 2 falhas ("pelve quieta" + delta 0,1203). A forma
  não escreve em ossos (checagem estática passa) e o próprio portão de
  "pelve quieta" falhou na corrida 2 — ou seja, a janela de assentamento
  não é determinística.
- **Causa provável:** assentamento físico / não-determinismo entre
  corridas, não a forma.
- **Sugestão:** **não afrouxar a asserção.** Investigar o assentamento
  (exigir janela quieta antes de capturar o `before`, ou separar o portão
  de quietude do diferencial) num trabalho de teste próprio. Registar o
  baseline instável aqui; o teste não prova nem desprova movimento do
  corpo pela forma até estabilizar.

### P2-13 — Detalhes menores

- `place_affordances()` chama `layer.icons()` uma vez por botão (5× por
  quadro), cada uma com projeções 3D — desperdício pequeno; calcular uma
  vez por quadro.
- A linha é desenhada atrás dos controles do HUD (`move_child(..., 0)`,
  `gameplay_ui_controller.gd:375`): a spec §4.7 diz que a linha nunca
  atravessa um botão ou o painel, mas nada o garante — se a linha cruzar
  o rail/painel, passa por baixo dele.
- F3 `side="r"` continua [A VERIFICAR] (spec §7.2.1); o código escolheu
  `"r"` sem medição que o confirme.

---

## 5. Resultados das suítes (sem afrouxar asserção)

| Suíte | Corrida 1 | Corrida 2 |
|---|---|---|
| `tests/s25_affordances_test.gd` (T1–T9) | **1 falha** — T9 delta de ossos 0,0148 (portão 0,010) | **2 falhas** — T9 "pelve quieta" + delta 0,1203 |
| `tests/direct_touch_test.gd` | **0 falhas** | — (não repetido) |

T1–T8 passam nas duas corridas. O T9 é instável (ver P2-12); nenhuma
asserção foi afrouxada.

## 6. Para o próximo prompt (resumo)

1. A base é o HEAD `d39d7e2` **sem** a melhoria interativa — o próximo
   trabalho re-aplica opacidade 0,60, glifo ~28 px e pegada que fecha
   (P1-6, P1-8), além dos P0.
2. Ordem sugerida: P0-1 (zona de arraste da forma) → P0-2 (separar
   ícones) → P0-4 (instrução legível) → P0-3 (F3 mover a cabeça) →
   P1-5 (F4 em `low_front`) → P1-7 (direção da F1) → P1-6/P1-8/P1-9.
3. Decisões do dono em aberto: P2-10 (troca direta vs. soltar primeiro);
   confirmar a faixa de opacidade da spec (§2.1) depois do S25.
4. O Grok **não** roda as suítes (a verificação é feita aqui); faz só a
   checagem básica de que o modelo importa e a cena abre. Sem push sem
   decisão do dono. "Foque só na Burnice."

## Apêndice — método e ficheiros

- Sondas: `/tmp/probe_affordances_audit.gd` (ícones, linha, instrução,
  roteamento, F1, F3, pegada, olho), `/tmp/probe_affordances_audit2.gd`
  (F3 ao longo do tempo, `_max_insert`, fundo vazio),
  `/tmp/probe_affordances_audit3.gd` (largura do texto a 13 px, F2 vs.
  tip). Apagáveis; não estão no repo (`git status` limpo de sondas).
- Logs: `/tmp/aff_test.log`, `/tmp/aff_test2.log`,
  `/tmp/direct_touch.log`, `/tmp/probe_aff.log`, `/tmp/probe_aff2.log`,
  `/tmp/probe_aff3.log`.
- Código auditado: `DynamicInteraction/game/gameplay/affordances.gd`
  (262 linhas), `gameplay_ui_controller.gd` (446), `gameplay.gd`
  (roteamento e `hand_contacts()`), `adult_interaction.gd`
  (`part_at`, `_penis_hit`, `_drag_part`, `_hand`, `hand_points`,
  `entry_retreat`/`entry_limit`), `procedural_hands.gd` (`sync`, `pose`),
  `gameplay/ui/icons.gd`, `gameplay/ui/affordance_line.gd`.
