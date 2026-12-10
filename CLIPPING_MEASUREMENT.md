# Medição de clipping — Menu V2 (Hibana)

**Data:** 2026-12-10 · **Agente:** medição de clipping (subagente) · **Estado medido:** arquivos locais do worktree `~/workspace/rose-1.4.10/phase-2-1-2/proj-hibana/` — **ver §1.3, o worktree local NÃO contém os fixes da noite** (verificar marcadores antes de usar qualquer número).

**Pergunta do dono (Lucas, 2026-12-10 00:21):** a peça deve entrar na abertura deslizando sobre a pele até ela, sem atravessar o corpo; a abertura se adapta ao tamanho da peça; a boca deve reagir ao contato sem clipping. Este relatório é a **medição** (onde, em qual pose, quantos mm). O fix vem depois, por outro agente — e deve **re-medir** contra esta base (§9).

**Referências:** V30 (§2.30, 5 atos), V25 (§2.25 — a abertura segue o diâmetro local da peça), V29 (§2.29 — as bandas se abrem para os lados, nunca cratera), V24 (§2.24 — sucção na retirada), V26/V28 (oral, fluido em ondas, sem pulso).

## 1. Método (validado)

### 1.1 Hipótese B — os valores dos `.gd` são locais totais

Os `rot`/`pos`/`scale` de `BASE_POSE` / `PENIS_BASE_POSE` / `MALE_BASE_POSE` **substituem** o rest do GLB (a pose é a cadeia desses valores, sem multiplicar pelo rest). Provas independentes, exatas a <1 mm:

| Checagem | Calculado aqui | Relatório de origem |
|---|---|---|
| Ponta da peça no `blow` (espaço do esqueleto) | (993,6; 1302,0; −1186,7) mm | (994; 1302; −1187) — affordance |
| `amazon` base → ponta (DEF-Bone → DEF-Bone.002) | base (130,4; 316,4; 39,4), ponta (117,8; 412,7; 63,1), corda 100,0 mm | (130; 316; 39), (118; 413; 63), 100,0 mm — `AMAZON_PIECE_FIX_REPORT.md` |
| `amazon` ponta → pelve dela | 76,7 mm | 76,7 mm — idem |
| **Nova `ass` (arquivo não commitado): base → pelve dele** | **8,6 mm** | **8,6 mm — `NEW_ASS_REPORT.md`** |
| **Nova `ass`: ponta (DEF-Bone.001) → pelve dela** | **52,8 mm** | **52,8 mm — idem** |

A hipótese A (rest × pose) falha por centenas de mm. O método está validado de ponta a ponta, incluindo contra um arquivo escrito por outro agente (nova `ass`).

### 1.2 Geometria

- **Peça, espaço do modelo:** `modelo = 0,415777 × espaço-do-esqueleto + (0,000055; −0,06366; −0,012471)` (nó `RIG-Armature.001`).
- **Skinning (LBS) em Python:** `hibana.glb` + `penis_hibana.glb` posados por pose (matrizes globais Hip B × inverse-bind); KD-tree (`scipy`) da pele dela; **penetração = raio local da peça (p95) − distância ao ponto de pele mais próximo**.
- **Âncoras** (`HIBANA_ANCHORS`, `adult_interaction.gd`, em unidades de perna): oral `(0; −0,030; 0,138)` no `DEF-spine.006`; vaginal `(0; −0,033; 0,054)` no `DEF-spine`; peito `(±0,085; 0,167; 0,102)` no `DEF-spine.003`. **Perna da Hibana medida no rest: coxa 460,0 + canela 476,1 = 936,2 mm.** Validação: a âncora oral é o centróide de `skin.lips` medido na malha — **diferença 0,4 mm**.
- **Peça:** `DEF-Bone` (base) → `DEF-Bone.002` → `DEF-Bone.001` → ponta da malha (glande, prim1). Centro da haste = polilinha base→`.002`→`.001`→ponta da malha; raio por estação a cada 10 mm (só vértices da haste, sem as bolas).
- **Ciclo:** onde a pose tem canal de ciclo, a base é o quadro-base; a amplitude do ciclo é anotada (§3–§8) — o engajamento varia dentro dela.

### 1.3 Estado do worktree medido — LEIA ANTES DE USAR OS NÚMEROS

O worktree local **não contém os fixes da noite** (git bloqueado; verificado por grep dos marcadores nos arquivos):

| Fix (remoto, por `MEMORY.md`) | No arquivo local? | Evidência |
|---|---|---|
| `be832c2` — pelve dele na `amazon` +200 mm | **NÃO** | `MALE_BASE_POSE` `DEF-spine` ainda em `(0,188904; −0,040385; 0,038478)` — valor pré-fix |
| `3931ebf` — drive dos lábios no `blow` (70,6 mm) | **NÃO** | sem `loop_fraction`, sem drive de lábios em `sample()` |
| `16a5f53` — crescimento da peça na `boner` | **NÃO** | sem `PIECE_GROWTH_KEYS` |
| `43ed801` — `ride` re-derivada do rig certo | não verificável (sem marcador) | — |
| `9a1a4a4` — affordance clique real | presente (`affordance_layer.gd`) | — |

**Consequência:** as medições descrevem os arquivos locais como estão. O agente de fix deve sincronizar o worktree com o remoto (`79aa67c` por `MEMORY.md`) e **re-medir** — vários números vão mudar (pelve dele na `amazon`, vão labial no `blow`, crescimento na `boner`). Scripts e dados da re-medição: `/tmp/clip_fix2.py`, `/tmp/clip_newass.py`, `/tmp/clip_fix.json`, `/tmp/clip_newass.json`, `/tmp/clip_skin.json`.

**Divergências de arquivo também registradas:** `penis_hibana.glb` no disco tem **4445 verts** (3455 + 990), não 684 como `MEMORY.md` diz do commit `f0eb57c` (mtime 2026-12-10 01:53 — re-export posterior). `hibana.glb` tem **zero morph targets** em todas as primitivas — não existe `VaginaOpen`/`Mouth_Open`; a boca é só por ossos.

## 2. As duas correções que mudam todos os números

### 2.1 `DEF-Bone.002` NÃO é a ponta — é o meio da haste

A cadeia da peça é `DEF-Bone` (base) → `DEF-Bone.002` → `DEF-Bone.001` (ponta óssea) → glande (prim1, 990 verts, 100% `DEF-Bone.001`). A ponta real da malha está **84–127 mm além do `DEF-Bone.001`**, ou seja, **158–220 mm além do `DEF-Bone.002`**. O `_piece_measure_axis` (`pose_stage.gd`) e os relatórios anteriores chamam o `.002` de "ponta" — é o meio da haste. **Todos os "ponta vs âncora" abaixo usam a ponta da malha (glande); o `.002` é dado como referência.**

Comprimento da haste (base → ponta da malha, ao longo da polilinha) por pose: `ride` 251 mm, `amazon` 332 mm, `ass` (velha e nova) 240–251 mm, `boner` 246 mm, `cum` 314 mm, `blow` 366 mm. (`PIECE_TIP_LENGTH = 0,124 m` é o alcance do slider, não o comprimento da peça.)

### 2.2 O diâmetro da peça varia por pose (escala do `root`)

O `root` da peça tem escala 1,14–1,89 conforme a pose, e ela infla o diâmetro:

| Pose | Escala do `root` | Raio da haste (p95) | Diâmetro efetivo |
|---|---|---|---|
| `ass` | 1,232 / 1,143 | 37–39 mm | **~70–77 mm** |
| `ride` / `amazon` / `boner` | 1,65–1,78 | 50–60 mm | ~100–120 mm |
| `cum` | 1,70 / 1,58 | 52–60 mm | ~105–120 mm |
| `blow` | 1,885 / 1,749 | ~57 mm | **~114 mm** |

O "diâmetro 70 mm" do relatório `3931ebf` é o valor na escala da `ass`, não universal. **Nunca citar um só diâmetro para todas as poses.** A glande (prim1) é um blob de ~70–100 mm de través quando posada — mais larga que a haste.

### 2.3 Como ler "penetração" vs "engajamento"

A pele dela é uma superfície **fechada** (não há buraco na malha; o patch da pelve é um desenho). Qualquer peça engajada vai medir "penetração" contra a pele externa — por isso o número que distingue **"pela abertura"** de **"através da parede"** é o **desvio lateral do eixo da peça em relação à âncora** no ponto em que ele cruza o plano da abertura:

- **desvio lateral ≲ raio da haste** → o eixo passa pela abertura (a abertura fica dentro da seção da haste; visualmente a haste cobre a abertura);
- **desvio lateral ≫ raio** → a peça atravessa a parede ao lado da abertura (clipping), por maior que seja a "penetração" medida;
- **sem contato** (distância à pele > raio em toda a haste) → não engajada, sem clipping — mas também sem contato nenhum.

A "penetração" (raio − distância à pele) é a **magnitude do clipping** onde ele acontece — e é também a entrada do atrito (§7).

## 3. `ride` — vaginal traseira, 0,6 Hz (V30 ato 2)

Base: peça base (−36,1; 285,3; −27,4), `.002` (35,2; 301,0; −11,5), `.001` (111,1; 301,8; 14,0); pelve dela (8,0; 427,7; 11,3); âncora vaginal (46,0; 376,7; 10,6).

| Medida | Valor |
|---|---|
| `.002` vs âncora vaginal | dist 79,6 mm; axial −30,9 mm; **lateral 73,4 mm** |
| Ponta da malha vs âncora vaginal | dist 188,4 mm; axial +146,2 mm; **lateral 118,8 mm** |
| Penetração máx. (estações) | **28,6 mm** na base (along 0 mm; raio 39,5, pele a 11,0 mm); 27,7 / 27,6 mm em along 20 / 30 mm; negativa após ~70 mm |
| Base → pelve dele | **279,6 mm** (flutuando — mesmo defeito da `amazon` pré-fix) |
| Ciclo | pelve ±50,7 mm (CHANNELS `amp_pos` Z local), rotX ±0,12 rad — o engajamento varia ±~51 mm ao longo do ciclo |

**Veredito:** o eixo cruza o plano da abertura **~73 mm ao lado da âncora**, com raio ~50 mm — a abertura fica **~23 mm fora da superfície da haste**; a glande passa 119 mm ao lado. Os primeiros ~60 mm da haste estão enterrados até **29 mm** na pele ao lado da abertura: a peça entra **através da parede (períneo/nádega), não pela abertura**. Referência: V30 ato 2 (vaivém 0,62 Hz, peça engajada o clipe inteiro) e V25 (a abertura segue o diâmetro local — aqui não há abertura que siga, §6).

**Caveat de rig:** o arquivo local é a `ride` rig.001 — medida como **reclinada/deitada** (cabeça em (−451,1; 780,5; 35,6), 451 mm ao lado da pelve; centróide da malha da cabeça (−498,0; 718,7; 43,0) confirma a posição — não é erro de cálculo). O `NEW_ASS_REPORT.md` (2026-12-10 00:36) documenta que a `ride` rig.001 é pose reclinada e a rig.002 é a cavalgada sentada ereta PC-confirmada. **O agente de fix precisa decidir qual `ride` é canônica antes de corrigir o engajamento** — os números acima são do arquivo local (rig.001).

## 4. `amazon` — vaginal, 1,2 Hz (V30 ato 4)

Base: peça base (130,4; 316,4; 39,4), `.002` (117,8; 412,7; 63,1); pelve dela (126,9; 480,5; 28,3).

| Medida | Valor |
|---|---|
| `.002` vs âncora vaginal | dist 56,3 mm; axial +11,4 mm; **lateral 55,1 mm** |
| Ponta da malha vs âncora vaginal | dist 260,1 mm; axial +247,0 mm; **lateral 81,6 mm** |
| Penetração máx. (estações) | **63,0 mm** na glande (along 270 mm; raio 73,4, pele a 10,4 mm); 58–60 mm em along 250–260 mm; pele mais próxima 5,9 mm |
| Base → pelve dele | **284,0 mm — VALOR PRÉ-FIX** (`be832c2` ausente no arquivo local; no remoto o fix levanta a pelve dele para 77,9 mm) |
| Ciclo | quadril locZ 111 mm, rotX 31,3°, rotY 17,1° — o maior ciclo do conjunto; o engajamento varia muito |

**Veredito:** o pior clipping vaginal medido. O eixo cruza ~55 mm ao lado da abertura (raio ~55–60 mm — limítrofe no `.002`), mas a **glande passa 82 mm ao lado e enterrada 63 mm** no corpo. A peça atravessa a parede e a glande fica ~60 mm dentro da pele. Referência: V30 ato 4 (close traseiro 1,20 Hz) e V29 (as bandas se abrem para os lados, nunca cratera — aqui não há abertura de bandas, só penetração da parede). **Re-medir após sincronizar o `be832c2`** — a pelve dele levantada muda a geometria da peça.

## 5. `ass` — traseira (V30 ato 4 / V15)

### 5.1 `ass` velha (arquivo `poses/hibana_ass.gd`) — D-ASS-2 confirmado

| Medida | Valor |
|---|---|
| `.002` vs âncora vaginal | dist 553,2 mm; axial +388,4 mm; lateral 394,0 mm |
| Ponta da malha vs âncora vaginal | dist 640,6 mm; axial +404,8 mm; lateral 496,5 mm |
| Distância mínima haste → pele | 291,3 mm (nenhum contato em nenhuma estação) |
| Base → pelve dele | 278,8 mm |

**Veredito:** sem engajamento e sem clipping — a peça está a ~600 mm dela (a fonte Blender tem o mesmo vão, 0,535 m em f80 — não é erro de colocação no Godot). Pose substituída pela nova `ass` (§5.2).

### 5.2 `ass` nova — reverse cowgirl (arquivo NÃO commitado `phase-2-2/newass/hibana_ass_new.gd`)

Base: peça base (12,4; 221,8; 18,5), `.002` (6,2; 296,1; 12,7), `.001` (12,8; 375,6; 18,9), ponta da malha (59,2; 458,0; 0,4); âncora vaginal (−30,1; 376,7; 12,1). (A peça é a da `ride` — mesmos 251,1 mm de haste.)

| Medida | Valor | Conferência |
|---|---|---|
| Base → pelve dele | **8,6 mm** | exato com `NEW_ASS_REPORT.md` — **conectada a ele ✓** |
| `.001` → pelve dela | **52,8 mm** | exato com o relatório — **dentro dela ✓** |
| `.002` vs âncora vaginal | dist 88,4 mm; axial −83,2 mm; **lateral 30,0 mm** | — |
| Ponta da malha vs âncora vaginal | dist 121,3 mm; axial +87,2 mm; **lateral 84,3 mm** | — |
| Cruzamento do plano da abertura | **~56 mm lateral** (interpolado; raio ~65 mm ali) | a abertura fica dentro da seção da haste, por pouco |
| Penetração máx. (estações) | **58,6 mm** em along 160 mm (raio 72,1, pele a 13,5 mm); 40–59 mm em quase toda a haste engajada (along 40–250 mm) | — |
| Ciclo | 0,6 Hz, só `DEF-spine` + `DEF-spine.002` (canais completos da `ride` contorciam as pernas) | — |

**Veredito:** conectada a ele e dentro dela — mas o eixo erra a abertura por **~56 mm no cruzamento** e a haste (diâmetro ~130 mm na escala do `root` da `ride`, 1,65–1,78) está enterrada **40–59 mm** na pele ao longo de quase todo o comprimento engajado: a peça entra pela parede ao lado da abertura, não por ela. O fix precisa (a) alinhar o eixo à âncora (lateral ≲10 mm) e (b) decidir o diâmetro — na escala da `ass` velha (`root` 1,14–1,23) a haste tem ~70 mm; na escala herdada da `ride` tem ~130 mm. **Não é PASS estrito** (o próprio relatório da pose nova anota masculino emaranhado no render e pernas estranhas no motion — agente de melhoria já lançado). Re-medir após a melhoria e após o commit.

## 6. `boner` — vaginal traseira com thrust, 0,6 Hz (V30 ato 2)

| Medida | Valor |
|---|---|
| `.002` vs âncora vaginal | dist 150,8 mm; axial +31,7 mm; **lateral 147,4 mm** |
| Ponta da malha vs âncora vaginal | dist 281,5 mm; axial +215,6 mm; lateral 181,1 mm |
| Distância mínima haste → pele | 80,8 mm na base (nenhum contato em nenhuma estação) |
| Base → pelve dele | 243,1 mm |
| Ciclo | quadril locZ 61,3 mm, locY 12,6 mm, rotX 13,94° — mesmo no pico do thrust (+61 mm) a ponta fica ~90 mm lateral da âncora |

**Veredito:** **não engajada** — a peça erra a vagina por ~147 mm lateral e nunca toca a pele dela: sem clipping, mas também sem contato (atrito zero, §7). O crescimento da peça (+41%, haste 0,0518 → 0,0733 m) não resolve o alinhamento. **Re-medir após sincronizar o `16a5f53`** (ausente no arquivo local).

## 7. `cum` — declarada reclinada/supina; fluido no peito (V30 ato 5, titjob)

| Medida | Valor |
|---|---|
| `.002` vs âncora vaginal | dist 172,3 mm; axial +52,8 mm; lateral 164,0 mm |
| Ponta da malha vs âncora vaginal | dist 345,3 mm; axial +273,2 mm; lateral 211,2 mm |
| Ponta da malha vs âncora do peito | dist 328,6 mm; axial −292,6 mm; **lateral 149,6 mm** |
| Ponta da malha vs âncora oral | dist 237,9 mm |
| Penetração máx. (estações) | **34,2 mm** em along 100–110 mm (raio ~54–56, pele a 19,5–21,7 mm) — o meio da haste atravessa o corpo (região pélvica/coxa), não uma abertura |
| Base → pelve dele | 239,3 mm |

**Veredito:** a peça não está nem na vagina (164 mm lateral) nem no peito (150 mm lateral, 293 mm atrás do plano do peito) — **não é a pose do titjob como colocada**, nem vaginal engajada. É o único pose com clipping no meio da haste (34 mm) sem estar perto de nenhuma abertura. **Bloqueio de decisão:** o `cum` tem divergência pose/rig conhecida (D-N6 — o render mostra ajoelhada ereta enquanto o `.gd` declara reclinada/supina). O fix não pode mirar o titjob nem o vaginal até essa divergência ser decidida. A pose de titjob (V30 ato 5, duas mãos na peça entre os seios) **não existe no Menu V2** — é trabalho futuro, Blender-first.

## 8. `blow` — oral (V30 ato 3; V24; V26; V28)

### 8.1 A peça não entra na boca — erra por 76–90 mm lateral, em todos os frames

Boca (centróide dos lábios = âncora oral, §1.2): base (477,3; 533,2; −559,9). Peça estática no ciclo (`thrust_mm()` morto — a cabeça se move ao redor da peça parada).

| Frame | `.002` vs boca: axial | `.002` vs boca: lateral | `.001` vs boca: axial | Mandíbula |
|---|---|---|---|---|
| f630 | −54,7 mm | 85,5 mm | +68,8 mm | 0,5° |
| f635 (retirada) | −56,8 mm | 83,1 mm | +66,7 mm | 0,0° |
| f642 | −89,8 mm | 88,6 mm | +33,7 mm | 0,95° |
| f660 (base) | −65,3 mm | 76,5 mm | +58,2 mm | 8,12° |
| f670 (introdução) | −87,5 mm | **90,2 mm** | +36,0 mm | 10,0° |
| f678 | −54,7 mm | 85,5 mm | +68,8 mm | 8,77° |
| f693 / f722 (congelado) | −59,7 mm | 80,1 mm | +63,8 mm | 2,63° |

(Axial: ao longo da direção `.002`→`.001`, positivo = além do plano da boca, para dentro. Lateral: distância do eixo da peça ao ponto da boca.)

- **Aproximação mínima do eixo à boca: 76,5 mm (f660) a 90,2 mm (f670).** Raio da haste no `blow`: ~57 mm. A superfície da peça fica **19–33 mm longe do ponto da boca** — nunca toca os lábios.
- A ponta da malha (glande) vs boca na base: dist 201,2 mm; axial +185,4 mm; lateral 78,1 mm — a glande passa 185 mm além do plano da boca, 78 mm ao lado.
- **Inversão de fase medida:** em f635 (retirada) a `.001` está +66,7 mm além do plano da boca (mais funda); em f670 (introdução) está +36,0 mm (mais rasa). O balanço axial da cabeça é **31 mm e invertido** em relação à fase do vaivém — a cabeça está mais funda quando a mandíbula diz "retirada" e mais rasa quando diz "introdução". Causa estrutural: a tabela do corpo tem ciclo de 24 frames e a mandíbula período de 70 frames — dessincronizadas por construção (lição já registrada em `LESSONS_LEARNED.md`, agora medida em mm).
- **Conflito com a verificação visual anterior:** a geometria (aqui e no relatório do `3931ebf`: "ponta ~104 mm à frente da boca em f670") diz que a peça não entra na boca; um agente anterior afirmou visualmente "peça na boca". **A confirmar no render** (close-up em f670): a geometria diz que é ilusão de enquadramento — a peça passa ~90 mm ao lado da boca.

### 8.2 Onde a peça de fato toca o rosto — clipping de até 66 mm

Estações ao longo da haste (base pose):

| Along | Raio (p95) | Pele mais próxima | Penetração |
|---|---|---|---|
| 0 mm (base) | 45,3 mm | 14,8 mm | **30,5 mm** |
| 10–60 mm | 54–60 mm | 19,9–37,8 mm | 20–40 mm |
| 100 mm | 56,2 mm | 59,9 mm | −3,7 mm (fora) |
| 140–150 mm | 64–66 mm | 24,0 / 14,2 mm | 40,3 / **51,5 mm** |
| **160–170 mm (glande)** | 68–70 mm | **5,4 / 4,1 mm** | **62,8 / 66,2 mm** |
| 180–230 mm (glande) | 70–74 mm | 12,6–27,6 mm | 43–59 mm |
| 340–360 mm | 44–62 mm | 69,7–82,0 mm | negativo (fora) |

A glande (blob de ~70–100 mm) está a **4 mm da pele do rosto** (bochecha/queixo) com até **66 mm de sobreposição radial** — a peça encosta no rosto **ao lado da boca** (78 mm lateral) e atravessa a pele ali. O meio da haste também atravessa 20–40 mm na região do queixo/bochecha na aproximação. Referência: V30 ato 3 (oral em close, peça na boca, cabeça para ~1,5 s antes do fluido) — no jogo a peça não está na boca e sim atravessando a bochecha/queixo ao lado dela.

### 8.3 A boca não cabe a peça (mesmo com o fix `3931ebf`)

- Vão labial no estado local: **28,3 mm fechada → 35,3 mm aberta** (mandíbula 10°); vão entre os ossos dos lábios medido na base: 19,3 mm. O fix `3931ebf` (ausente no arquivo local) levaria o pico a **70,6 mm**.
- Diâmetro da haste no `blow`: **~114 mm**. Mesmo com o fix, faltam **43 mm** de abertura (114 − 70,6). Com o vão local (35,3 mm), faltam **79 mm**.
- Conclusão: alinhar o eixo não basta — ou a boca precisa abrir ~114 mm (o que o `3931ebf` não entrega), ou a peça precisa da escala da `ass` (~70 mm de diâmetro). É uma decisão de fix (Blender-first para a deformação da boca; ver §10).

### 8.4 Reação da boca ao contato — o que foi medido (Lucas, 2026-12-10 00:24)

| Comportamento exigido | Estado medido |
|---|---|
| **(1a) Sucção na retirada (V24): bochecha afunda** | **AUSENTE.** O `BODY_TABLE` do `blow` não tem nenhum osso de bochecha (`DEF-cheek.*`) nem de lábio. Os `DEF-cheek.*` existem na `BASE_POSE` com valores idênticos entre poses (estáticos). Não existe canal de sucção. |
| **(1b) A boca segue a peça para fora na retirada** | **INVERTIDO.** `jaw_fraction` = 0 em f635 (retirada) → 1 em f670 (introdução): a boca está **mais fechada na retirada e mais aberta na introdução** — o oposto da regra. E o balanço axial da cabeça também está invertido (§8.1, 31 mm). |
| **(2) Bloqueio da entrada desalinhada** | **AUSENTE.** Não há teste de alinhamento em `pose_stage.gd` — só o clamp de profundidade [−124; +68] mm. Se a peça for desalinhada, nada a bloqueia: ela atravessaria o rosto (o que de fato acontece, §8.2, porque o desalinhamento atual é de 76–90 mm). Alinhamento atual peça vs boca: **76,5–90,2 mm lateral** (o eixo erra o centro da boca por essa distância, em todos os frames). |

### 8.5 Limite de introdução + engasgo (Lucas, 2026-12-10 00:28)

**Anatomia medida no modelo (eixo da peça, a partir dos lábios):**

| Limite | Valor | Origem |
|---|---|---|
| Profundidade atual da `.002` na boca | **−55 a −88 mm (nunca entra)** — a `.002` fica 55–88 mm antes do plano dos lábios em todos os frames | medido (§8.1) |
| Profundidade atual da ponta da malha | +185 mm além do plano, mas 78 mm ao lado (não conta como introdução — está fora da boca) | medido |
| Profundidade máx. com o slider (+68 mm `INSERT_PAST`) | `.002` chegaria a **−5,7 mm** (base pose) — ainda antes dos lábios | calculado |
| **Limite de engasgo (proposto)** | **~56 mm além dos lábios** | profundidade da cavidade oral medida: lábios → parede posterior (prims `mouth`/`tongue`) = **56,0 mm** ao longo do eixo |
| **Limite rígido (nunca sair pela nuca)** | **146,3 mm além dos lábios** | lábios → nuca ao longo do eixo (pele da cabeça a ≤30 mm do eixo); 183,6–198,6 mm até o ponto mais distante da cabeça |

**Referências:** nenhum vídeo dá a profundidade oral em mm (V30 ato 3, V24, V26, V28 são 2D) — o limite vem da anatomia do modelo. O que os vídeos dão: V30 ato 3 — a cabeça para ~1,5 s antes do fluido, fluido em fio por gravidade, sem pulso; V26 — cabeça para ~4,0 s antes do fluido; V28 — fluido em três ondas. Nenhum mostra a peça saindo pela nuca (óbvio) nem engasgo visível — **o engasgo é decisão do dono (00:28), não replicação de vídeo**.

**Requisito para o agente de fix (Blender-first, autorizado 00:24):** limite de introdução + engasgo + retração — quando a ponta da malha passar de **56 mm além dos lábios**, a personagem engasga (keyframes no Blender — a definir a partir das referências) e a peça **retrai**; **nunca** passar de **146 mm** (nuca). **O limite deve ser definido sobre a ponta da malha (glande), não sobre o `DEF-Bone.002`** — hoje o slider move o `.002`, mas a glande está 158–220 mm além dele: com o slider no máximo, a glande já estaria ~253 mm além dos lábios (além da nuca) mesmo com a `.002` ainda fora da boca. Sem alinhar o eixo antes (§8.1), o limite não é sequer alcançável — a peça nunca entra na boca.

**Nota de processo:** a peça não entrar na boca hoje significa que o `blow` não tem o problema "peça fundo demais" — tem o problema oposto (peça fora da boca, atravessando a bochecha). O limite de introdução só passa a ser testável depois do alinhamento.

## 9. Abertura: o patch da pelve, a adaptação e o que não existe

- **`hibana.glb` `Plane.001` NÃO é o patch da pelve** (material `clothes.007`, 250 verts, na altura do pescoço, y ~1,49 m — identidade não resolvida, provavelmente acabamento do colo/vestido). O patch real vive em GLBs separados, preso rigidamente ao `DEF-spine` (`pelvis_plane_loader.gd`): `ride` → `hibana_pelvis_plane.glb` (`Plane.008`, 2844 verts; prim de brilho/abertura 192 verts, ~55×58×77 mm no espaço do arquivo); `amazon` → `hibana_pelvis_amazon.glb` (`Plane.003`, 1888 verts); `cum` → `hibana_pelvis_cum.glb` (`Plane.003`, 1568 verts). `base`/`ass`/`blow`/`boner` **não têm patch** (oculto — o patch da `ride` nessas poses caía ~10 cm fora da fenda, na lombar).
- O patch é um **desenho plano** (não uma abertura): não deforma. Constante a ~4 mm (`ride`) / ~12 mm (`amazon`) ao longo do ciclo. O caminho skinned está **bloqueado** (`PELVIS_SKINNED_PATCH_REPORT.md`: renderiza fragmentado — o rest do GLB difere 4,8 cm do rest do Blender).
- **Adaptação exigida (V25):** a abertura deve seguir o diâmetro local da peça (haste ~70–114 mm conforme a pose, glande maior). **Não existe mecanismo de adaptação:** zero morphs na Hibana; o patch é rígido; a boca é só por ossos. É trabalho Blender-first (deformação da abertura / bandas se abrindo para os lados, V29 — nunca cratera nem afundamento localizado).
- **Vagina e ânus no lugar certo (Lucas, 2026-12-10 00:33):** a âncora vaginal existe e foi medida (§1.2). **Não existe âncora anal no código** (`HIBANA_ANCHORS` não tem entrada anal; `affordance_layer.gd` não tem kind anal). A posição do ânus não foi medida (não há ponto de referência no código; o desenho do patch inclui o ânus por descrição do loader, mas sua posição posada vs a peça não foi medida — **a medir pelo agente de fix**, com o patch posado via transform do loader).
- **Canais interiores (Lucas, 2026-12-10 00:33):** **não existem como geometria** — nem o canal vaginal nem o canal da garganta (os prims `mouth`/`tongue` são só superfície). Sem eles, o "atrito" só é computável contra a pele externa (o que este relatório mede). A criação dos canais é Blender-first e é pré-requisito para medir atrito de verdade.

## 10. Satisfação = atrito (Lucas, 2026-12-10 00:33) — o que a medição dá ao fix

A satisfação é o atrito em toda a peça. As tabelas de estações (§3–§8) **são** a entrada do atrito: o comprimento de contato é o intervalo de `along` em que `distância à pele < raio` (a haste em contato com a pele).

| Pose | Comprimento de contato (haste) | Atrito hoje |
|---|---|---|
| `ride` | along 0–~65 mm | só a base; o resto fora do corpo |
| `amazon` | along 0–~330 mm (quase toda a haste, enterrada) | contato longo, mas pela parede (clipping 63 mm) |
| `ass` nova | along ~40–250 mm | contato longo, pela parede (clipping 59 mm) |
| `boner` | **zero** (nunca toca) | **zero** |
| `cum` | along ~90–130 mm | contato curto, no meio da haste, fora de qualquer abertura |
| `blow` | along 0–~100 mm + 110–330 mm (glande no rosto) | contato com bochecha/queixo, não com a boca |
| `ass` velha | **zero** | **zero** |

- **Lubrificação:** não existe parâmetro no código medido (nenhum coeficiente de atrito por local/estado em `pose_stage.gd`). É valor em tempo real no Godot (§11) que modula o atrito vindo do contato acima — não é medível na geometria.
- **Pré-requisito:** sem os canais (vaginal e garganta, §9), o atrito só é computável contra a pele externa. O canal é o que transforma "penetração na parede" em "deslize no canal" — a medição de atrito de verdade só existe depois da criação dos canais (Blender-first).

## 11. O que é Blender, o que é Godot (Lucas, 2026-12-10 00:24)

Regra: gesto/deformação que se vê → keyframe no Blender; decisão/valor que muda em tempo real → Godot.

| Blender (keyframed, a partir de V24/V30) | Godot (tempo real) |
|---|---|
| Bochecha afundando na sucção (retirada, V24) | Coeficiente de atrito por local/estado |
| Boca seguindo a peça para fora na retirada | Lubrificação (valor que modula o atrito) |
| Bloqueio da entrada no canto (peça não entra desalinhada) | **Teste de alinhamento da entrada** (hoje ausente — só o clamp) |
| Engasgo + retração ao passar do limite (56 mm) | Clamp de profundidade: engasgo 56 mm, parada rígida 146 mm (nuca), definidos sobre a **ponta da malha** |
| Bombeio do titjob (V30 ato 5 — pose não existe ainda) | Quando tocar qual animação (fase do ciclo, regime) |
| Canais vaginal e da garganta (geometria interior) | Profundidade do slider (hoje [−124; +68] mm, sobre o `.002` — rever a referência para a ponta da malha) |
| Abertura seguindo o diâmetro local (V25); bandas se abrindo para os lados (V29) | — |

## 12. Resumo — clipping por pose

| Pose | Zona | Desvio lateral do eixo à abertura | Penetração máx. | Estado |
|---|---|---|---|---|
| `ride` | vaginal | 73 mm (`.002`) / 119 mm (glande) | **29 mm** (base) | Atravessa a parede ao lado da abertura |
| `amazon` | vaginal | 55 mm / 82 mm | **63 mm** (glande) | Pior clipping vaginal; re-medir pós-`be832c2` |
| `ass` velha | vaginal | 394 mm / 497 mm | — (sem contato) | Não engaja (D-ASS-2) — substituída |
| `ass` nova | vaginal | 30 mm / 84 mm (cruzamento ~56 mm) | **59 mm** | Conectada a ele ✓, dentro dela ✓, mas erra a abertura e enterra a haste |
| `boner` | vaginal | 147 mm / 181 mm | — (sem contato) | Não engaja; atrito zero |
| `cum` | vaginal / peito | 164 mm / 150 mm (peito) | **34 mm** (meio da haste) | Nem vaginal nem titjob como colocada |
| `blow` | oral | **76–90 mm** (todos os frames) | **66 mm** (glande no rosto) | Peça fora da boca, atravessando bochecha/queixo |

**Estrutural (todas as poses):** a base da peça flutua **239–284 mm** da pelve dele (o masculino está no chão e a peça na altura dela) — exceto a `ass` nova (8,6 mm, após levantar a pelve dele +0,200 m, padrão `amazon`). A peça não tem âncora anatômica nele em nenhuma pose do worktree local.

## 13. O que falta — entrada do loop de fix (não "só falta validar")

O processo (Lucas, 2026-12-10 00:26) é renderizar e olhar → comparar com as referências → documentar as discrepâncias → otimizar, sem parar. Esta medição é a entrada do loop. Discrepâncias restantes e o que o fix precisa corrigir e re-medir:

1. **Sincronizar o worktree com o remoto e re-medir tudo** (§1.3) — os números da `amazon`, do `blow` e da `boner` vão mudar. Scripts: `/tmp/clip_fix2.py`, `/tmp/clip_newass.py`.
2. **Render close-up `blow` f670** — a geometria diz que a peça erra a boca por 90 mm; confirmar visualmente (com a câmera nova do commit `a455221`, que mudou o enquadramento do `blow`: altura do quadro 0,45→0,62). Se o render mostrar "peça na boca", a divergência é entre `.gd` e render e precisa ser resolvida antes de qualquer fix de boca.
3. **Decidir a `ride` canônica** — rig.001 (reclinada, arquivo local) vs rig.002 (cavalgada sentada, PC-confirmada). Sem isso, o fix do engajamento da `ride` mira o alvo errado.
4. **Decidir o `cum`** — vaginal? titjob? Nem um nem outro como colocado (D-N6). A pose de titjob não existe — é Blender-first.
5. **Alinhar os eixos às aberturas** — `ride` 73 mm, `amazon` 55 mm, `ass` nova 56 mm no cruzamento, `boner` 147 mm, `blow` 76–90 mm. Alvo: lateral ≲10 mm no cruzamento do plano da abertura.
6. **Criar os canais (Blender-first)** — vaginal e garganta — e a deformação da abertura (V25/V29); só então o atrito (§10) é mensurável de verdade.
7. **Reação da boca (Blender-first)** — sucção da bochecha na retirada, boca seguindo a peça, bloqueio da entrada no canto, engasgo + retração (56 mm / 146 mm, sobre a ponta da malha).
8. **Medir o ânus** — não há âncora anal nem medição da posição do ânus vs a peça (§9).
9. **Re-medir após cada fix** contra as tabelas deste relatório — o loop só fecha quando o desvio lateral ≲10 mm, a penetração fora da abertura = 0 e a peça desliza pela abertura em todas as poses.

**A confirmar no render (não medível analiticamente aqui):** o visual do engajamento em cada pose (a geometria diz "parede", o render pode mostrar "abertura" se o patch cobrir a interseção); a glande no rosto no `blow` (close-up f670); a `ass` nova após a melhoria (masculino emaranhado, pernas no motion); o `cum` (qual pose o render mostra). Portão final: Galaxy S25 — mas o trabalho não para nele (§13, itens 1–9).

## 14. Lições aprendidas — registro para o próximo agente (Lucas, 2026-12-10 00:35)

**Contexto:** medição analítica de clipping no Menu V2, só por leitura + Python (git/Blender/Godot bloqueados). Método validado de ponta a ponta (Hip B + LBS + KD-tree), inclusive contra um arquivo de outro agente (nova `ass`: 8,6 mm e 52,8 mm exatos).

**O que funcionou:**
- A hipótese B (valores dos `.gd` são locais totais) — provada por 5 números independentes exatos a <1 mm.
- A âncora oral = centróide dos lábios medido na malha (0,4 mm) — ponto de boca sólido, independente da unidade de perna.
- A tabela do `blow` é linear (33 entradas, sem módulo) — aplicar `(frame−630)/2` com clamp; a mandíbula usa período de 70 frames e a tabela 24 — a dessincronia é estrutural.
- O centróide da malha da cabeça valida os ossos da cabeça — a cabeça "errada" da `ride` (x=−451 mm) é real (rig.001 reclinada), não erro de cálculo.

**O que não funcionou / armadilhas:**
- **`DEF-Bone.002` não é a ponta** — é o meio da haste; a ponta real (glande, prim1) está 84–127 mm além do `.001`. Relatórios anteriores que chamam o `.002` de "ponta" subestimam o comprimento em ~160–220 mm. **Sempre medir a ponta da malha.**
- **O diâmetro da peça varia por pose** (escala do `root` 1,14–1,89): 70 mm na `ass`, ~114 mm no `blow`. Nunca citar um só diâmetro.
- **O worktree local está uma noite atrás do remoto** — os fixes (`be832c2`, `3931ebf`, `16a5f53`) não estão nos arquivos locais. Verificar os marcadores nos arquivos antes de confiar num número; git estava bloqueado.
- **`hibana.glb` `Plane.001` não é o patch da pelve** (é roupa, na altura do pescoço). O patch está em GLBs separados com loader rígido — não skinnear o `Plane.001` como abertura.
- **A primeira tentativa de raio mediu a prim errada / o eixo errado** (base→`.002` não é a linha central da haste curvada; as bolas inflam o raio). O certo: polilinha base→`.002`→`.001`→ponta da malha, só vértices da haste.
- **A "peça na boca" visual contradiz a geometria (90 mm lateral)** — não resolver a divergência por intuição; registrar "a confirmar no render" com o frame exato (f670).

**Decisões tomadas nesta medição:**
- Âncoras como referência de abertura (vaginal/oral/peito), com a perna da Hibana medida no rest (936,2 mm) — não a da BUBUROSTO (0,846).
- Desvio lateral do eixo como critério "pela abertura vs pela parede"; penetração como magnitude do clipping.
- Limite de engasgo (56 mm) = profundidade da cavidade oral medida; limite rígido (146 mm) = lábios→nuca — ambos sobre a ponta da malha, não sobre o `.002`.
- Nada corrigido, nada commitado, nada empurrado — só medição e este relatório.
