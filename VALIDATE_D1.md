# Validação dos achados do D1 (ride com assento/apoio) — 2026-12-09 23:00

Agente de validação (não confia no relatório do D1 — mediu de novo).
Referência: `hibana_ride.blend` frame 231, renders Blender.
Sondas: `delta-tools/validate_ride_twist.py` (Blender),
`validate_tres_hip.gd`, `probe_ride_geo.gd`, `probe_ride_d1.gd`,
`probe_ride_seat2.gd` (Godot 4.7.2, Xvfb, árvore atual).

## Veredito geral

**O veredito do D1 está certo na substância (D1 sozinho NÃO basta), mas
3 afirmações específicas NÃO se reproduzem como escritas.** As
discrepâncias estão marcadas abaixo com os números medidos.

| Check | Veredito |
|---|---|
| 1. Torção da canela (bloqueador dominante) | **PASS** (números reproduzem a ~3°; método difere) + **DISCREPÂNCIA** no erro R |
| 2. D1 não engaja | **PASS** (geometria exata; sem apoio) + **DISCREPÂNCIA** no `floor_load_ramp` |
| 3. Bug do `hip_limit` no `hibana.tres` | **PASS** (a correção está na árvore) + **DISCREPÂNCIA** no mecanismo |
| 4. Assento v2 | **PASS** (números reproduzem a 0,1° / 0,5 mm) |

## Check 1 — Torção da canela (Blender frame 231, `rig.001`)

### Medido por mim (Blender, `validate_ride_twist.py`)

Rotação relativa `DEF-thigh → DEF-shin`, com o offset de repouso
removido (rotação da junta). Entre parênteses, a rotação bruta
(sem remover o repouso) — é a que o D1 usou.

| | L | R |
|---|---|---|
| Ângulo total bruto (sem remover repouso) | **86,4°** | **84,9°** |
| Ângulo da junta (repouso removido) | 80,8° | 78,8° |
| Eixo da junta (quadro local da coxa) | [0,721; −0,559; 0,409] | [0,796; 0,479; −0,370] |
| Eixo fora de X (flexão) | **43,8°** | **37,2°** |
| Eixo fora de Y (eixo longo) | 56,0° | 61,4° |
| Eixo fora de Z | 65,9° | 68,3° |
| Twist em torno de X (flexão) | 63,1° | 66,4° |
| **Swing em torno de X = resíduo que o hinge NÃO reproduz** | **53,3°** | **45,2°** |
| Twist em torno de Y (eixo longo) | 50,9° | 43,0° |
| Ângulo do offset de repouso (o rig em si) | 7,6° | 7,6° |

### Comparação com o D1

| Afirmação do D1 | Medido por mim | Status |
|---|---|---|
| Total L = 86,4° | 86,4° (bruto) | **EXATO** |
| Total R = 84,9° | 84,9° (bruto) | **EXATO** |
| Eixo L 41,0° fora da flexão | 43,8° (junta) | ~3° (método: D1 usou a rotação bruta; eu removi o repouso de 7,6°) |
| Eixo R 34,6° fora da flexão | 37,2° (junta) | ~3° (mesmo motivo) |
| Torção L ~56,6° | swing-X 53,3° | ~3° (mesmo motivo) |
| Torção R ~48,3° | swing-X 45,2° | ~3° (mesmo motivo) |
| A torção é real na pose do Blender, não artefato do delta | Confirmado: medida direto nos `pose_bone.matrix` do frame 231; o offset de repouso é só 7,6° | **PASS** |

**Conclusão Check 1 (Blender): PASS.** A torção é real e grande.
O eixo da rotação está 37–44° fora do eixo de flexão; o resíduo
que um joelho de 1 DOF não pode reproduzir é ~53° (L) e ~45° (R).

### DISCREPÂNCIA — o erro do `shin_r` no Godot NÃO é só a torção

Per-role medido por mim (`probe_ride_seat2.gd`, com assento):

| | `shin_l` | `shin_r` |
|---|---|---|
| Erro medido no Godot (per-role) | **54,32°** | **88,13°** |
| D1 afirmou (erro) | 55,3° | 87,5° |
| Resíduo Blender (swing-X, medido por mim) | 53,3° | **45,2°** |
| Componente Y de Euler do alvo (Godot, `probe_ride_d1.gd`) | 54,2° | −87,5° |

- **L: PASS.** Erro 54,32° ≈ resíduo Blender 53,3° ≈ Euler-Y 54,2°.
  O erro é a torção.
- **R: DISCREPÂNCIA.** Erro 88,13° ≈ Euler-Y 87,5°, mas o resíduo
  Blender é só 45,2°. **O erro do `shin_r` é ~43° maior que o
  resíduo teórico.** O D1 afirmou que "os erros são exatamente a
  torção" — para o R, o erro é o dobro do resíduo. Há outra fonte
  de erro no R além da torção pura (o hinge do R está no limite:
  `phys total 161,4°` vs limite X 160°; o `thigh_r` também erra
  24,10°). O "87,5°" do D1 é a componente Y de Euler do alvo,
  não o resíduo swing-twist em torno do eixo de flexão.

## Check 2 — D1 não engaja

### Medido por mim (`probe_ride_geo.gd`, referência congelada)

| | Alvo (referência) | D1 afirmou | Status |
|---|---|---|---|
| Pelve y | **0,4277 m** | 0,428 m | **EXATO** |
| Joelho L y (`DEF-shin.L` origem) | **0,2545 m** | 0,254 m | **EXATO** |
| Joelho R y (`DEF-shin.R` origem) | **0,2801 m** | 0,280 m | **EXATO** |
| Sola L y | 0,1494 m | — | no ar |
| Sola R y | 0,1380 m | — | no ar |
| Física: pelve y (caiu) | 0,2557 m | — | caiu 0,17 m |
| Física: `grounded` / contatos | todos `false`, 0–1 contato | — | **nenhum apoio** |

Pelve a 0,43 m no ar, joelhos a 0,25–0,28 m no ar, solas a
~0,14 m no ar: **nada toca o chão**. O D1 (apoio no chão) não
pode engajar no chão. **PASS.**

### DISCREPÂNCIA — `floor_load_ramp`

| | D1 afirmou | Medido por mim (`probe_ride_d1.gd`, settle 2 s) |
|---|---|---|
| `floor_load_ramp` | **0,000** (nunca abre) | **1,000** (totalmente aberta) |
| `support_scale` | — | 0,820 |
| `trunk_up` alvo / físico | — | 0,488 / −0,115 (a rampa exige < 0,5) |
| `support` / papéis `grounded` | 0 | **0,000 / [] (nenhum)** |

**A rampa ABRE (1,000), não 0,000.** O alvo `trunk_up` 0,488 já
é < 0,5 e o físico −0,115 também é — a condição da rampa é
satisfeita. O D1 pode ter medido a rampa antes do settle ou com
outro estado do tronco (a árvore mudou depois: o fix do empurrão
amoleceu a mola linear do tronco). **A conclusão (nenhum apoio
engaja) continua valendo** — `support=0,000`, nenhum papel
`grounded` — porque não há contato com o chão, não porque a
rampa esteja fechada. A evidência específica (`rampa = 0,000`)
**não se reproduz**.

### `max_deg` sem apoio

| | D1 afirmou | Medido por mim |
|---|---|---|
| `max_deg` sem apoio (settle) | 87,515° | **93,578°** |
| `pelvis_dy` sem apoio | −0,043 m | **−0,1810 m** |

Diferença ~6° / 0,14 m — provavelmente carga da máquina
(o settle de 2 s por relógio de parede cobre menos passos de
física com a máquina carregada) e/ou a árvore mudou (fator
linear do empurrão). Não muda o veredito (falha por larga
margem nos dois casos).

## Check 3 — Bug do `hip_limit` no `hibana.tres`

### Medido por mim (`validate_tres_hip.gd`, Godot 4.7.2)

O que o Godot realmente carrega:

| Fonte | `hip_limit` | `knee_limit` | `ankle_limit` | `foot_box` | `grav_comp` | `linear` |
|---|---|---|---|---|---|---|
| Árvore (`res://rig/hibana.tres`) | **(45, 90, 145)** | (4, 160) | (55, 65, 50) | true | true | 0,1 |
| Cópia + bloco de comentário de 5 linhas antes do `hip_limit` | **(45, 90, 145)** | (4, 160) | (55, 65, 50) | true | true | 0,1 |
| Cópia limpa (controle) | **(45, 90, 145)** | (4, 160) | (55, 65, 50) | true | true | 0,1 |
| Padrão do script (`character_profile.gd`) | (86, 32, 42) | (4, 116) | (35, 20, 18) | false | false | 1,0 |

**A correção está na árvore: o Godot lê `hip_limit = (45, 90, 145)`
corretamente. PASS.**

### DISCREPÂNCIA — o mecanismo do bloco de comentário

**Um bloco genérico de 5 linhas de comentário `;` imediatamente
antes do `hip_limit` NÃO faz o Godot pular a propriedade** — a
cópia com o bloco lê (45, 90, 145) igual à limpa. O mecanismo
alegado pelo D1 ("o bloco faz o parser pular a propriedade
seguinte") **não se reproduz** com um bloco de comentário
genérico. Possibilidades: o bloco original tinha outro conteúdo/
formato, ou a causa real era outra (cache de importação, arquivo
carregado antes da edição). O arquivo atual da árvore **não tem**
bloco de comentário antes do `hip_limit` (linhas 29–33:
`arm_rest_angles`, `pelvis_limit`, `hip_limit`, `knee_limit`,
`ankle_limit` — direto), e o HEAD nem tinha a linha `hip_limit`.

### Efeito alegado (`thigh_r`, `chest`) — NÃO CONFIRMADO no contexto da `ride`

O D1 afirmou: `thigh_r` 47,645° → 4,325°; `chest` 8,604° →
1,982° após o fix. Medido por mim na `ride` com assento
(`probe_ride_seat2.gd`, `hip_limit` correto na árvore):
`thigh_r` = **24,10°**, `chest` = **12,63°** — não 4,325° /
1,982°. O contexto da medição do D1 (pose? settle? sonda?)
não está no relatório dele, então **não posso confirmar nem
refutar esses dois números** — só registrar que não se
reproduzem na `ride` com assento. (O aviso do D1 continua
válido: a `base` do tronco a 3,06° foi medida com o `hip_limit`
errado e precisa ser re-verificada com o limite correto.)

## Check 4 — Assento v2 (`probe_ride_seat2.gd`)

| | D1 afirmou | Medido por mim | Status |
|---|---|---|---|
| `max_deg` com assento + apoios | 88,190° | **88,134°** | **PASS** (0,06°) |
| `support` | 3,000 | **3,000** | **EXATO** |
| `pelvis_dy` | +0,0505 m | **+0,0500 m** | **PASS** (0,5 mm) |
| Pelve `grounded` | sim | **sim** (3 contatos) | **PASS** |
| Pelve desliza para trás | 17 cm | **18,4 cm** (x 0,008 → −0,176) | **PASS** (~1 cm) |
| Pelve sobe | 5 cm | **5,0 cm** (y 0,428 → 0,478) | **EXATO** |
| Pés pendurados | sim | **sim** (pé L y 0,379 vs alvo 0,050; pé R y 0,439 vs alvo 0,054) | **PASS** |
| `thigh_l/r` `grounded` | — | sim (nos apoios de joelho) | — |
| `shin_l/r` `grounded` | — | não (0 contatos) | — |
| Tracking ≤ 4° / ≤ 8° | falha | **falha** (`false` / `false`) | **PASS** |

**O apoio funciona (pelve sustentada, `support` 3,000) mas o
tracking NÃO melhora: 88,134° com assento vs 87,515°–93,578°
sem apoio — essencialmente o mesmo, dominado pelo `shin`
(54,32° / 88,13°). PASS.**

## Resumo das discrepâncias (para o pai decidir)

1. **`shin_r`: o erro (88,13°) é ~2× o resíduo da torção (45,2°).**
   O D1 disse que os erros "são exatamente a torção". Para o L
   é verdade (54° ≈ 53°); para o R, não — há ~43° a mais de erro
   no R que a torção pura não explica (hinge no limite 161,4° >
   160°; `thigh_r` erra 24,10°). O "87,5°" do D1 é a componente Y
   de Euler do alvo, não o resíduo swing-twist.
2. **`floor_load_ramp` é 1,000, não 0,000.** A rampa abre; o que
   falta é contato com o chão (nada toca o chão). A conclusão
   (D1 não engaja) vale, a evidência (rampa fechada) não.
3. **O bloco de comentário de 5 linhas NÃO faz o parser pular
   o `hip_limit`** (testado com bloco genérico). A correção está
   na árvore e o Godot lê (45, 90, 145) — mas o mecanismo alegado
   não se reproduz; a causa original pode ter sido outra.
4. **`thigh_r` 4,325° / `chest` 1,982° não se reproduzem na
   `ride` com assento** (medido 24,10° / 12,63°). Contexto da
   medição do D1 não especificado — sem confirmação.
5. **`max_deg` sem apoio: 93,578° (eu) vs 87,515° (D1).**
   Provável carga da máquina / árvore mudada. Não muda o
   veredito (falha por larga margem).

## O que continua valendo do D1 (confirmado)

- A torção da canela é real no Blender (frame 231) e é o
  bloqueador dominante: mesmo com apoio perfeito, o `max_deg`
  fica ~88° (muito acima de ≤4°/≤8°).
- O D1 não engaja no chão: pelve a 0,43 m e joelhos a 0,25–0,28 m
  no ar; nada toca o chão; `support` 0 sem assento.
- O assento sustenta a pelve (`support` 3,000, `pelvis_dy`
  +0,05 m) mas não melhora o tracking; a pelve desliza ~18 cm
  para trás e sobe 5 cm; os pés ficam pendurados.
- O `hip_limit` correto (45, 90, 145) está na árvore e o Godot
  o lê; a `base` do tronco (3,06°) precisa ser re-verificada com
  ele (foi medida com o errado).
- A `ride` precisa: (1) o masculino como corpo físico no palco
  (rampa do tronco reclinado); (2) contato dos joelhos;
  (3) a torção da canela é trabalho separado (limite cinemático
  conhecido / joelho com torção / re-derivar o alvo).
