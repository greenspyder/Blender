extends RefCounted
## Menu V2 — pose `blow` (oral).
##
## A Hibana na posição do `hibana_blow.blend`: oral frontal, a peça
## (o pênis novo, `penis.001`) entrando e saindo da boca dela, a boca
## abrindo por osso e o fluido (`cum.001`) como estado a partir do
## frame 722. A personagem age exatamente como no render nos frames de
## foco (630–775).
##
## Dados medidos no `hibana_blow.blend` (frames 620–775; não copiar de
## outra personagem nem de outra pose):
## - A cena vai de 630 a 775 (não 620). As ações terminam antes: a da
##   personagem (`kat.001`) em 693 e a do pênis
##   (`RIG-Armature.001Action`) em 678. De 694 em diante o pênis e a
##   boca ficam PARADOS (segurando a última pose); só o fluido anima.
## - Ejaculação: os primeiros traços do `cum.001` (Grease Pencil)
##   começam no frame 722 e crescem até 775.
## - Boca: por osso, SEM shape key (`head.002` e `body.011` não têm
##   shape keys). `jaw_master` / `jaw_master_mouth` / `DEF-jaw` giram
##   ~10° em rotX (pico de abertura em f665–f670, fechamento em
##   f620–f635) e a boca fica SEGURADA ABERTA na ejaculação. Não há
##   "abrir ao ejacular" no source — ela já está aberta e fica parada.
##   CORREÇÃO (lip drive): no jogo a mandíbula NÃO abre a boca — os
##   ossos dos lábios (DEF-lip.B.*/T.*) são filhos da cabeça, não do
##   mecanismo da mandíbula, e a abertura medida fica em -4,0 mm
##   (fechada) em todos os frames. A abertura é dirigida em sample()
##   por translação dos lábios: inferior desce 62 mm + superior sobe
##   28 mm no pico do loop (f642), abertura 70,6 mm (alvo: diâmetro
##   da haste da peça no jogo, ~70 mm); o queixo (DEF-chin) desce
##   43 mm junto para o lábio não se soltar dele.
##   CORREÇÃO 2 (drive por engajamento, D-N1/V-VAL-10, SENTIDO CORRIGIDO
##   no ciclo 4, culprit C): o drive segue engagement_fraction() — a boca
##   abre no mergulho da cabeça (peça mais introduzida) e segue a peça
##   para fora na retirada (sucção, V24: segura SUCTION_HOLD da abertura
##   no meio da retirada em vez de fechar junto). O sentido ANTIGO
##   (engagement = 1 - loop) invertia o ciclo: abria a boca nas pontas
##   (cabeça recuada) e a fechava no mergulho — anti-fase com o mergulho
##   do corpo e com o 2fd (que abre 4,2 → 89,9 mm de f630 a f642). A
##   métrica antiga media a "ponta" pelo Bone.001, que é o MEIO da haste,
##   não a glande (ver o relatório do blow-engagement, lição 1) — não
##   mede engajamento. Ver engagement_fraction() / lip_fraction().
##   CORREÇÃO 3 (parada da cabeça, V30 ato 3): o loop roda 3 ciclos e
##   a cabeça PARA em f684 (HEAD_STOP_FRAME), segurando a posição
##   engajada com a boca aberta ao redor da peça; o fluido começa em
##   f722 — 38 frames = 1,58 s depois (≈ os ~1,5 s do V30).
##   CORREÇÃO 4 (desaceleração, V30 ato 3 / spec §2.30.5): os 3 ciclos
##   antes da parada alongam 16 → 18 → 20 frames (0,667 → 0,75 →
##   0,833 s; média exata 1,3333 Hz), com ease cúbico no último ciclo
##   — a taxa de fase tende a 0 em f684, então a cabeça freia
##   suavemente em vez de congelar a 0,948 rad/s. Uma só fase com warp
##   (_loop_phase) serve sample(), loop_fraction(),
##   engagement_fraction() e lip_fraction().
## - Lábios: a abertura real (vão interno, LBS) é -4,0 mm fechada →
##   70,0 mm aberta (diâmetro da haste no jogo). Os 28,3 → 35,3 mm
##   antigos eram a extensão vertical EXTERNA, não o vão interno.
## - Pênis: `penis.001` (860 v / 866 f), `RIG-Armature.001` (15 ossos;
##   DEF + `balls.bone` deformam). Vaivém da ponta ~99 mm em Z com
##   ~5–6° de haste (`Bone` rotX 4,98°, `Bone.002` 5,70°,
##   `Bone.001` 5,75°). Extremos do movimento em f635 (retirado) e
##   f670 (introduzido): meio ciclo de 35 frames, período de 70
##   frames (0,343 Hz a 24 fps) NO SOURCE. No jogo o vaivém é
##   retimado para 18 frames (1,333 Hz, alvo V30 ato 3) — ver
##   STROKE_PERIOD_FRAMES. A peça é estática no palco do `blow`
##   (thrust_mm() é canal de referência, não aplicado pelo palco);
##   o que se move no jogo é a cabeça ao redor da peça parada, pelo
##   BODY_TABLE em sample().
## - SACO: NÃO CONTRAI no source. `balls.bone` não tem keyframes nem
##   constraints e a escala fica CONSTANTE (1,8850; 1,7501; 1,7492) de
##   f635 a f775, inclusive durante toda a ejaculação. A ejaculação é
##   mostrada SÓ pelo fluido. Não inventar contração aqui — se o dono
##   quiser uma contração visível, é trabalho novo no Godot (escalar
##   `balls.bone` no clímax), não replicação.
## - Âncora oral: centróide de `skin.lips` medido no GLB pós-bake, em
##   espaço local de `DEF-spine.006`, em unidades de perna:
##   `Vector3(0., -.030, .138)` (commit `672e446`).
##
## Enquadramento: a pose reusa a estação oral legada (base 6, valores
## medidos na S25, ver `sex_positions.gd` "oral") — quadro sob a mesa,
## sentado, olhando para baixo na cara dela. A câmera é calculada pela
## estação a partir da âncora oral; esta pose só declara o `station_spec`.

const ID := "blow"
const DISPLAY_NAME := "Oral / Blow"
const SOURCE_BLEND := "blender-models/hibana_blow.blend"

## Perfil e modelo da personagem (totalmente Hibana — sem escolha).
const PROFILE_PATH := "res://rig/hibana.tres"
const MODEL_PATH := "res://assets/hibana.glb"
const SKELETON_PATH := "ArmatureHibana/Skeleton3D"

## Peça global nova (agente 2) e lineart (agente 3).
const PIECE_PATH := "res://assets/penis_hibana.glb"
const LINEART_PATH := "res://assets/hibana_lineart.glb"
## Câmera do par (Menu V2): três-quartos lateral alto, como o ato 3
## do V30 (f_040–f_055) — ela olhando para cima/câmera. A anterior
## (0,300, 1,280, -1,280) ficava atrás do ombro dele e só via o topo
## da cabeça dela com o rosto baixo escondido (Lucas 2026-12-16:
## "rosto muito baixo, nao da pra ver o blowjob"). Olho deslocado
## para o lado dele (+x) e alvo na boca/cabeça (0,47, 0,82, -0,50
## medidos no palco com HEAD_UP_PITCH); renderizado e lido no ciclo.
const CAMERA_EYE := Vector3(-0.150, 1.350, -1.350)
const CAMERA_LOOK := Vector3(0.340, 0.780, -0.470)


func camera_eye() -> Vector3:
	return CAMERA_EYE


func camera_look() -> Vector3:
	return CAMERA_LOOK


## 19,8 fps: ciclo de 18 frames ~1,10 Hz (pedido 1,0–1,2; 24/18 era 1,333).
const FPS := 19.8
const FOCUS_START_FRAME := 630
const FOCUS_END_FRAME := 775
const ACTION_END_CHARACTER_FRAME := 693
const ACTION_END_PENIS_FRAME := 678
const FROZEN_FROM_FRAME := 694
const FLUID_START_FRAME := 722
const FLUID_END_FRAME := 775

## Fluido (`cum.001`): UM EVENTO CRESCENTE, f722–775 (V30-C10, D-N9).
## Quatro camadas do GP, sobrepostas e contínuas: `GP_Layer.004`
## f722–746, `GP_Layer.001` f737–755, `GP_Layer` f747–775,
## `GP_Layer.002` f757–775. Os tempos desenhados foram mantidos (ver
## `fluid_blow.json`) — o evento já é contínuo na fonte, sem vãos
## entre partes. A forma é o desenho da fonte, só a gramática muda
## (não há "ondas" no V30 — um evento crescente por ato).

## Gozar dentro (oral): o fluido entra na boca, fica dentro como
## estado do loop e depois escorre/goteja (boca, queixo, peito).
## Mesmas taxas do vaginal (`hibana_cum.gd`); a zona muda só o ponto
## de vazamento (âncora oral em vez da vaginal).
const INSIDE_LEAK_RATE := 0.12
const INSIDE_DRIP_RATE := 0.08
const POOL_GROW_RATE := 0.10
const FLUID_GLOSS := 0.35

## Boca: abertura por osso (canal `jaw` do perfil = `@DEF-jaw_master`).
const JAW_BONE := "DEF-jaw_master"
const JAW_BONE_DEF := "DEF-jaw"
## Faixa medida de `jaw_master`/`jaw_master_mouth`/`DEF-jaw` em rotX.
## Absolutos: `jaw_master` -101,88° (f635) → -91,92° (f670);
## `DEF-jaw` 28,71° (f635) → 38,69° (f670). Aqui vai o delta.
const JAW_OPEN_DEG := 10.0
## Abertura da boca (lábios) em mm, medida no jogo (LBS, borda interna
## dos lábios, espaço local de DEF-spine.006): a boca NÃO abre com a
## mandíbula. Os ossos DEF-lip.B.*/DEF-lip.T.* têm peso ~0,85 nos lábios
## mas são filhos de DEF-spine.006 (cabeça), não do mecanismo da
## mandíbula — no GLB o vínculo com MCH-jaw_master_bottom/top (que
## existe no .blend) se perdeu na exportação. Girar DEF-jaw move o
## queixo mas a abertura medida fica constante em -4,0 mm (lábios
## sobrepostos/fechados) em todos os frames e para +20° extras de
## mandíbula. O defeito que o dono viu: "o queixo desce sem a boca
## abrir — eles estão desacoplados". A abertura tem que ser dirigida
## nos ossos dos lábios, por translação (medido: ~1,0 mm de abertura
## por 1,0 mm de translação do osso no teste isolado; no palco a
## resposta é sub-linear — ver LIP_BOT_MM/LIP_TOP_MM).
## Alvo: o diâmetro da haste da peça NO JOGO (espaço local da cabeça,
## vertical, meio da haste): ~70 mm. Três métodos independentes
## convergem em ~65-75 mm — source .blend f670 (seção ~70-77 mm),
## fatiamento Godot LBS (d_vert_head ~69-74 mm) e perfil radial
## (~63-69 mm). O diâmetro 42-48 mm do agente da peça é o bind pose
## (antes das escalas de PENIS_BASE_POSE e da deformação do armature);
## a boca tem que caber a peça RENDERIZADA (~70 mm), não a de bind.
## Baseline fechada -4,0 mm; abertura alvo 70,0 mm em loop_frac = 1.
## JAW_OPEN_DEG fica 10,0 — o ângulo da mandíbula já estava certo (o
## queixo); o drive dos lábios é aditivo, não substitui.
## Extensão vertical dos lábios (outer), valor antigo e NÃO confiável
## como abertura: 28,3 fechada → 35,3 aberta (era extensão externa,
## não o vão interno; não usar como alvo).
const LIP_GAP_CLOSED_MM := 28.3
const LIP_GAP_OPEN_MM := 35.3
const LIP_GAP_HELD_MM := 30.5
## Abertura real da boca (vão interno, LBS, mm): fechada -4,0 (lábios
## sobrepostos) → aberta 70,0 (diâmetro da haste no jogo). A função
## lip_gap_mm() devolve estes valores; as constantes acima ficam só
## como registro histórico da extensão externa.
const LIP_APERTURE_CLOSED_MM := -4.0
const LIP_APERTURE_OPEN_MM := 70.0
## Drive dos lábios: translação total 90,0 mm (bot 62,0 + top 28,0),
## calibrada empiricamente no palco com o loop e o queixo a 43 mm (o
## queixo soma ~15 mm à abertura via o peso do queixo nos lábios; com
## o queixo a 25 mm, 101 mm davam 71,4 mm; com o queixo a 43 mm, 101 mm
## davam 77,0 mm — por isso 90 mm). Repartida inferior 62,0 /
## superior 28,0. A fração é lip_fraction() (engajamento + sucção na
## retirada) — ver engagement_fraction().
const LIP_BOT_MM := 34.0 # 0.0.5cg sem avanco autorado; abertura pelo contato
const LIP_TOP_MM := 16.0 # 0.0.5cg idem
## Ossos dos lábios (filhos de DEF-spine.006; já estão em BASE_POSE com
## o rest pose, então o palco soma base+offset — sample() devolve só o
## offset). Os .001 (DEF-lip.B.L.001 etc.) estão em BASE_POSE mas NÃO
## existem no esqueleto do GLB — o palco os ignora (idx < 0).
const LIP_BOT_BONES := ["DEF-lip.B.L", "DEF-lip.B.R"]
const LIP_TOP_BONES := ["DEF-lip.T.L", "DEF-lip.T.R"]
## Borda do labio superior (rim): os vertices da borda visivel do
## labio superior tem peso 0,26-0,41 em DEF-lip.T.*.001 e ZERO em
## DEF-lip.T.L/R (medido por LBS no palco) — o drive do labio
## superior nao alcanca a borda: o volume do labio abre mas a borda
## fica no rest, e a boca nao sela sobre a haste (BV-02). Os .001
## EXISTEM no esqueleto do GLB (o comentario antigo que dizia o
## contrario esta desatualizado) e sao filhos dos ossos reais dos
## labios. A borda precisa descer 15,1 mm em lipf = 1 (folga superior
## clrT, medida); o offset vai no quadro proprio do osso .001, NAO
## no quadro MCH nem no quadro do pai — um (0, -31, 0) no quadro do
## pai vaza para o eixo da haste (+7,5 mm, mesh_ax -40 -> -28,8) e
## para o lado (boca +15 mm de largura); no quadro proprio ele vaza
## ~17 mm para o lado (mesh_lat 0 -> 17,4). Os vetores abaixo movem
## a borda so ao longo de -up (mundo), medidos por LBS em t = 0:
## 31 mm de mundo ao longo de -up = 17,5 mm locais; a borda (peso
## ~0,26 no vertice mais baixo, vi=262) precisa de 15,1 / 0,26 =
## 58 mm de mundo, fator 58/31 = 1,87. Verificado identico no bind
## v8 (b05fd5a; a face nao mudou vs v3). O labio inferior ja sela
## (clrB -1,3 mm) e nao se toca; LIP_TOP_MM fica 28,0.
const LIP_TOP_RIM_OFF := {
	"DEF-lip.T.L.001": Vector3(0.01374, 0.00204, 0.01126),
	"DEF-lip.T.R.001": Vector3(-0.00969, 0.00205, 0.01541),
}
## Queixo acompanha o lábio inferior: o lábio desce ~52 mm (vértices)
## mas o queixo só desce ~9 mm com a rotação de 10° da mandíbula, e o
## lábio se solta do queixo num fio fino. Traduzir o DEF-chin para
## baixo (no quadro do pai DEF-jaw_master; a direção (0; 0,802; 0,598)
## é o -Y da cabeça nesse quadro, medida no rest do GLB) traz o queixo
## junto e elimina o fio: 43 mm + 9 mm da mandíbula = ~52 mm, igual à
## descida do lábio. 43 mm em lip_frac = 1, escalado por ele.
const CHIN_DOWN_MM := 12.0 # 0.0.5cg queixo nao avanca nem despenca
const CHIN_DOWN_DIR := Vector3(0.0, 1.0, 0.0) # 0.0.5cg queixo so desce, zero avanco
const CHIN_BONE := "DEF-chin"

## Pálpebras (BV-03): a base só tem DEF-lid.* na BASE_POSE estática —
## os olhos ficam arregalados o ato inteiro. sample() dirige o
## fechamento por rotação em X dos 4 segmentos de cada pálpebra
## (o offset é base*offset no palco, como a mandíbula).
## Sinais medidos no palco (bv4_signtest, t=0.1875, abertura 9,6 mm
## no quadro da cabeça): girar TODOS os segmentos fecha — superior
## rotX −0,3 → −2,5 mm, inferior rotX +0,3 → −1,7 mm; girar SÓ a raiz
## ABRE o olho (bv4_signtest2: superior −0,3 → +1,8 mm) — por isso
## os 4 segmentos, não só a raiz. ±0,7 rad ≈ fechamento total
## (extrapolação linear dos ±0,3 medidos; julgado no render).
## Fechamento: semicerrado na parada (0,45 — V30 t=55, olhos
## visíveis), 0,15+0,55·eng nos ciclos 1–2, 0,15+0,85·eng no último
## ciclo (o mergulho fecha — V30 t=53), aberto na retirada.
const LID_TOP_BONES := ["DEF-lid.T.L", "DEF-lid.T.L.001", "DEF-lid.T.L.002", "DEF-lid.T.L.003", "DEF-lid.T.R", "DEF-lid.T.R.001", "DEF-lid.T.R.002", "DEF-lid.T.R.003"]
const LID_BOT_BONES := ["DEF-lid.B.L", "DEF-lid.B.L.001", "DEF-lid.B.L.002", "DEF-lid.B.L.003", "DEF-lid.B.R", "DEF-lid.B.R.001", "DEF-lid.B.R.002", "DEF-lid.B.R.003"]
const LID_TOP_CLOSE_RAD := 0.08
const LID_BOT_CLOSE_RAD := 0.08
const LID_CLOSE_HELD := 0.45
const LID_CLOSE_MIN := 0.15

## Língua (BV-05): sample() nunca tocava DEF-tongue*; a língua vem só
## da BASE_POSE (rot ~135° em X) e fica parada enquanto a boca abre —
## no render ela aparece como massa escura abaixo do queixo. Retração
## por TRANSLAÇÃO da raiz (DEF-tongue), escalada por lip_fraction
## (máxima na abertura máxima, zero com a boca fechada). A rotação
## NÃO serve: girar +X vira a face rosa da língua para a câmera e
## ela vira uma lâmina rosa atravessada na boca (uniforme +0,55 e
## afunilado 0,55/0,25/0,15 — renders runs 28303/33972). Direções
## medidas no palco (bv4_signtest3, quadro local do pai DEF-jaw):
## +Y = para trás/dentro da boca (+47 mm em Z mundo por 0,03 m),
## −Z = para baixo (fundo da boca). A língua desce para o fundo da
## boca e some atrás dos lábios/haste. Não reescreve BASE_POSE.
const TONGUE_BONES := ["DEF-tongue", "DEF-tongue.001", "DEF-tongue.002"]
const TONGUE_BACK_MM := 30.0
const TONGUE_DOWN_MM := 20.0

## Vaivém oral da peça (ponta do `penis.001`, matriz avaliada).
const THRUST_MM := 99.0
const SHAFT_SWING_DEG := 6.0
## Meio ciclo medido no source: extremos f635 → f670 = 35 frames.
## No jogo o ciclo é RETIMADO para 18 frames (1,333 Hz — V30 ato 3,
## autocorrelação 0,75 s; 24 fps / 18 = 1,333 Hz, +0,25% sobre 1,33).
## Os 70 frames do source ficam documentados aqui como fato da fonte;
## o jogo desvia dele deliberadamente pelo alvo do V30. A origem de
## fase (f635 = retirado) é mantida — estes canais são referência do
## source (o palco do `blow` move a cabeça pelo BODY_TABLE, não a
## peça por thrust_mm); o acoplamento vivo cabeça↔boca é
## engagement_fraction()/lip_fraction() em sample().
const STROKE_HALF_FRAMES := 9.0
const STROKE_PERIOD_FRAMES := 18.0

## Ritmo do jogo (V30 ato 3, 1,33 Hz): o ciclo do corpo/boca no source
## é de 24 frames (tabela e loop labial) e passa a 18 frames no jogo.
## TABLE_WARP = 24/18: a tabela é percorrida 4/3 mais rápido, sem
## mudar a ordem nem a fase relativa dos gestos (warp uniforme — não
## há mudança de andamento no meio do gesto).
const LOOP_PERIOD_FRAMES := 18.0
const TABLE_WARP := 4.0 / 3.0
## Desaceleração antes da parada (V30 ato 3, spec §2.30.5): os períodos
## alongam 16 → 18 → 20 frames (0,667 → 0,75 → 0,833 s) antes da parada
## em f684 — os dois primeiros iguais aos do V30 (0,67 → 0,75 s), média
## exata 1,3333 Hz (3 ciclos / 2,25 s), ciclo central de 0,75 s
## (LOOP_PERIOD_FRAMES). O último ciclo tem ease cúbico
## p(u) = (10/9)u + (7/9)u² − (8/9)u³: taxa de fase C1-contínua com o
## ciclo 2 em f664 (p'(0) = 10/9 = 20/18) e → 0 em f684 (p'(1) = 0),
## então a velocidade da cabeça tende a 0 suavemente em vez de cair a
## 0 em 8,3 ms. Uma só fase de loop com warp (_loop_phase) serve
## sample(), loop_fraction(), engagement_fraction() e lip_fraction() —
## boca e cabeça não dessincronizam no último ciclo. Os canais de
## referência (stroke_phase, jaw_fraction, thrust_mm) ficam no relógio
## uniforme (STROKE_PERIOD_FRAMES), preservando os números do
## verificador. A taxa de fase no meio do último ciclo chega a ~1,34×
## a média do ciclo — o pico de velocidade resultante foi medido antes
## do commit (ver BLOW_RHYTHM_DECEL_REPORT.md).
const DECEL_CYCLE_1_FRAMES := 16.0
const DECEL_CYCLE_3_FRAMES := 20.0
const DECEL_CYCLE_1_END := 646.0
const DECEL_CYCLE_2_END := 664.0
## Parada da cabeça (V30 ato 3: a cabeça para ~1,5 s antes do fluido):
## o loop roda 3 ciclos completos (f630 + 16 + 18 + 20 = f684) e a cabeça
## segura a posição engajada (a mais próxima da peça) com a boca
## aberta ao redor dela. O fluido começa em f722: a parada dura
## 38 frames = 1,58 s (≈ os ~1,5 s do V30; no source a ação termina
## em f693, 1,21 s antes do fluido).
const HEAD_STOP_FRAME := 684.0
## Sucção na retirada (V24: a boca segue a peça que sai, a bochecha
## afunda): na metade de retirada do ciclo o lábio segura esta fração
## da abertura no meio da retirada, em vez de fechar junto com o
## engajamento. Valor de desenho (nenhum vídeo dá a abertura labial
## em mm na retirada) — julgar no render/S25.
const SUCTION_HOLD := 0.35

## O saco NÃO contrai no source — declarado para ninguém inventar.
const BALLS_CONTRACT := false

## Âncora oral medida (unidades de perna, local de DEF-spine.006).
const ORAL_ANCHOR := Vector3(0., -.030, .138)

## Escala de abertura da boca do jogo (`adult_interaction.gd`):
## `ORAL_GAPE_SOFT` é o piso suave, `ORAL_GAPE_MIN` o mínimo engajado.
const ORAL_GAPE_SOFT := 0.34
const ORAL_GAPE_MIN := 0.62

## Enquadramento da estação oral legada (S25, `sex_positions.gd`).
const STATION := {
	"name": "Oral / Blow",
	"primary": "oral",
	"base": 6,
	"zoom": 0.92,
	"reach": 0.58,
	"height": 0.10,
	"floor": 0.05,
	"push": 0.018,
	"lens": 0.55,
	"shift": -0.04,
	"gap": 0.055,
	"hip": true,
}


func id() -> String:
	return ID


func display_name() -> String:
	return DISPLAY_NAME


func source_blend() -> String:
	return SOURCE_BLEND


func profile_path() -> String:
	return PROFILE_PATH


func model_path() -> String:
	return MODEL_PATH


func skeleton_path() -> String:
	return SKELETON_PATH


func piece_path() -> String:
	return PIECE_PATH


func lineart_path() -> String:
	return LINEART_PATH


func piece_available() -> bool:
	return ResourceLoader.exists(PIECE_PATH)


func lineart_available() -> bool:
	return ResourceLoader.exists(LINEART_PATH)


## A pose tem movimento (vaivém oral + boca + fluido).
func has_motion() -> bool:
	return true


## A lineart alinha nesta pose; ela deve ser mostrada.
func lineart_visible() -> bool:
	return true


func oral_anchor() -> Vector3:
	return ORAL_ANCHOR


## O saco não contrai no source; o valor fica aqui para o runtime não
## procurar (nem inventar) uma contração.
func balls_contract() -> bool:
	return BALLS_CONTRACT


## Enquadramento (mesmas chaves do `POSITIONS` de `sex_positions.gd`).
func station_spec() -> Dictionary:
	return STATION.duplicate()


## Coloca a personagem na pose: na origem, de frente para +Z (a frente
## da malha), sem rotação. A postura ajoelhada do oral é a base 6 da
## estação (`sex_positions.gd`), aplicada pelo runtime — os ângulos de
## corpo do `hibana_blow` não foram medidos osso a osso, só os canais
## desta pose (boca, peça, fluido).
## Postura base medida no Blender (frame 660, meio do foco 630-690),
## Delta sobre o repouso do GLB (tentativa delta): a malha do GLB e a forma do frame 2; a pose absoluta aplicava a deformacao duas vezes.
## no espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## Conversao CORRIGIDA: local = G[pai Godot]^-1 * G[osso], com o offset
## de cena removido so por translacao e a raiz Godot em repouso como pai
## do DEF-spine; um unico frame (nao media) para a hierarquia ficar
## consistente; ordem (w,x,y,z) do construtor mathutils corrigida.
## O palco aplica antes do movimento; a mandibula soma POR CIMA desta
## postura (nao por cima da T-pose).
## Postura base ABSOLUTA (metodo bind): locais absolutos do Blender
## (frame da pose) sobre a malha de bind do GLB novo; 228 ossos
## (177 DEF + 4 breast + ORG/MCH ancestrais da cadeia Blender; ass: +root).
## RE-POSE D-N2 (blow re-pose, rig.002/kat.001 -- o rig VERDADEIRO;
## a BASE_POSE anterior vinha do rig.001/kat.002 errado): ela ajoelhada
## ereta (seiza, tronco ~45 deg) diante dele em pe, cabeca na altura da
## peca, boca sobre a haste (lateral 21,8 mm, ponta-malha +50,8 mm alem
## dos labios em f630, engajada; 15,9 mm / +30,5 mm em f639, retirada --
## medido no palco, ver BLOW_REPOSE_PUSH_REPORT.md); bob reduzido 0,335
## ja embutido no BODY_TABLE
## (axial ~14 mm); maos dela sobre as proprias coxas (V30 ato 3).
## REBASE 1a4b8cb (V-VAL-27): as tabelas acima sao as do re-pose, MAS
## os 4 DEF-toe.* (BASE_POSE dela + MALE_BASE_POSE dele) sao os
## rest-local do 1a4b8cb -- o dump do re-pose traz os dedos dobrados
## (~159 deg ela, ~176 deg ele) e os traria de volta.
## MALE v7 (fix_male_scale3.py): rotacao verbatim da v4 (validada) +
## escala verbatim da antiga + pos re-resolvida pais-primeiro p/ manter
## as origens da v4. A v6 re-solveu a rotacao por SVD e mudou 21 ossos
## (tronco/bracos, p90 14,9 deg) — o masculino seguiu torto no render.
## A v7 muda SO a escala (composta mediana 0,70x vs v4). Ver relatorio.
## MALE v8 (fix_male_fingers): os 18 ossos da mao (.01 dos dedos +
## thumb.01 + palm.01-04, L/R) vinham do gerador com pos absurda
## (0,55-0,88 m; o rest/old e ~0,00-0,07 m) — o dump Blender resolve
## os dedos contra um palm com quadro diferente do GLB (a rotacao de
## repouso do ORG-palm tem ~93 deg em Y). O palco compunha os dedos a
## ~1,0 m da mao ("bracos esticados" nos renders). Substituidos pelos
## valores da tabela antiga (mao relaxada, provada no render de controle).
## Os segmentos .02/.03 (curva relativa) ficam com a v4/v7.
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(-0.629614, 0.021809, -0.03004, -0.776021), "pos": Vector3(-0.000148, 0.002435, 0.001213), "scale": Vector3(1, 1, 1)},
	"DEF-ass.R": {"rot": Quaternion(-0.629613, -0.021809, 0.03004, -0.776021), "pos": Vector3(0.000148, 0.002435, 0.001213), "scale": Vector3(1, 1, 1)},
	"DEF-breast.L": {"rot": Quaternion(0.173567, -0.00169, -0.005289, -0.984806), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-breast.R": {"rot": Quaternion(0.173567, 0.00169, 0.005289, -0.984806), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L": {"rot": Quaternion(0.056108, 0.552141, 0.519168, 0.649967), "pos": Vector3(0.123332, 0.062465, 0.147639), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229537, 0.003129, 0.013927, 0.973195), "pos": Vector3(0, 0.034678, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258753, 0.007961, 0.051266, 0.964549), "pos": Vector3(-0, 0.035312, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197357, 0.004239, 0.070547, 0.977781), "pos": Vector3(0, 0.02023, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432644, 0.091367, 0.896761, 0.017061), "pos": Vector3(0.032513, 0.065057, 0.1851), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R": {"rot": Quaternion(0.056107, -0.552141, -0.519167, 0.649968), "pos": Vector3(-0.123332, 0.062465, 0.147639), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229538, -0.00313, -0.01393, 0.973195), "pos": Vector3(0, 0.034678, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258758, -0.007962, -0.05127, 0.964548), "pos": Vector3(-0, 0.035312, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197347, -0.004237, -0.070538, 0.977783), "pos": Vector3(-0, 0.02023, 0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.B.R.004": {"rot": Quaternion(-0.432645, -0.091368, -0.89676, 0.017061), "pos": Vector3(-0.032513, 0.065057, 0.1851), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.030893, -0.390394, -0.025538, 0.919775), "pos": Vector3(0.126827, 0.027034, 0.131023), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.661243, -0.317048, 0.18238, 0.654963), "pos": Vector3(0.13175, 0.096049, 0.128468), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220136, -0.00271, 0.256121, 0.941241), "pos": Vector3(0, 0.087774, 0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.794665, -0.231151, 0.549652, 0.113843), "pos": Vector3(0.030207, 0.088443, 0.205163), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.030893, 0.390394, 0.025538, 0.919775), "pos": Vector3(-0.126827, 0.027034, 0.131023), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.661244, 0.317047, -0.18238, 0.654962), "pos": Vector3(-0.13175, 0.096049, 0.128468), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220135, 0.00271, -0.256121, 0.941241), "pos": Vector3(-0, 0.087774, -0), "scale": Vector3(1, 1, 1)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.794665, 0.231151, -0.549652, 0.113843), "pos": Vector3(-0.030208, 0.088443, 0.205163), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.548738, -0.287439, -0.349478, 0.702944), "pos": Vector3(0.033815, -0.068228, 0.19126), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652891, 0.000207, 0.079145, 0.753305), "pos": Vector3(0, 0.113509, -0), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.548739, 0.287438, 0.349478, 0.702944), "pos": Vector3(-0.033815, -0.068228, 0.19126), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652892, -0.000207, -0.079145, 0.753305), "pos": Vector3(0, 0.113509, -0), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.814253, -0.352343, -0.425541, 0.178217), "pos": Vector3(0.126827, 0.027034, 0.131023), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367915, 0.008668, 0.499027, 0.784561), "pos": Vector3(-0, 0.074057, 0), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.814253, 0.352342, 0.425542, 0.178216), "pos": Vector3(-0.126827, 0.027034, 0.131023), "scale": Vector3(1, 1, 1)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367915, -0.008667, -0.499028, 0.78456), "pos": Vector3(-0, 0.074057, -0), "scale": Vector3(1, 1, 1)},
	"DEF-chin": {"rot": Quaternion(-0.680287, 0, -0, 0.732946), "pos": Vector3(-0, 0.178153, -0), "scale": Vector3(1, 1, 1)},
	"DEF-chin.001": {"rot": Quaternion(-0.53158, -0, -0, 0.847008), "pos": Vector3(0, 0.022959, 0), "scale": Vector3(1, 1, 1)},
	"DEF-chin.L": {"rot": Quaternion(-0.487965, 0.002501, 0.271545, 0.829547), "pos": Vector3(-0, 0.088358, -0), "scale": Vector3(1, 1, 1)},
	"DEF-chin.R": {"rot": Quaternion(-0.487964, -0.002501, -0.271545, 0.829547), "pos": Vector3(0, 0.088358, 0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(-0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.404866, -0.002722, -0.173841, 0.897694), "pos": Vector3(-0, 0.04557, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L.002": {"rot": Quaternion(-0.873736, -0.008434, -0.371872, 0.313409), "pos": Vector3(0.0095, 0.064059, -0.021941), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535835, 0.003537, -0.193024, 0.821955), "pos": Vector3(0, 0.041813, 0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.L.004": {"rot": Quaternion(0.660273, 0.002945, 0.261801, 0.703911), "pos": Vector3(0.010693, 0.000264, -0.027301), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.404866, 0.002722, 0.173841, 0.897694), "pos": Vector3(0, 0.04557, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.873736, 0.008434, 0.371872, 0.313409), "pos": Vector3(-0.0095, 0.064059, -0.021941), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535836, -0.003538, 0.193024, 0.821954), "pos": Vector3(-0, 0.041813, -0), "scale": Vector3(1, 1, 1)},
	"DEF-ear.R.004": {"rot": Quaternion(0.660273, -0.002946, -0.261801, 0.703911), "pos": Vector3(-0.010693, 0.000264, -0.027301), "scale": Vector3(1, 1, 1)},
	"DEF-eye.L": {"rot": Quaternion(-0, -0, 0, 1), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-eye.R": {"rot": Quaternion(-0, -0, -0, 1), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-eye_iris.L": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(-0, 0.035797, -0), "scale": Vector3(1, 1, 1)},
	"DEF-eye_iris.R": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(0, 0.035797, -0), "scale": Vector3(1, 1, 1)},
	"DEF-eye_master.L": {"rot": Quaternion(-1e-06, -0, 0, 1), "pos": Vector3(0, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-eye_master.R": {"rot": Quaternion(-1e-06, -0, -0, 1), "pos": Vector3(-0, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.128512, -0.011999, -0.044916, 0.990618), "pos": Vector3(-0.000688, 0.070384, 0.000216), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.128513, 0.012, 0.044915, 0.990618), "pos": Vector3(0.000689, 0.070385, 0.000215), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.129235, 0.00459, -0.014416, 0.991499), "pos": Vector3(0, 0.050267, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.129238, -0.00459, 0.014418, 0.991498), "pos": Vector3(0, 0.050617, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.03.L": {"rot": Quaternion(-0.007838, 0.007365, 0.008967, 0.999902), "pos": Vector3(-0, 0.02778, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_index.03.R": {"rot": Quaternion(-0.007835, -0.007365, -0.008969, 0.999902), "pos": Vector3(-0, 0.027974, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.0637, -0.070811, 0.057247, 0.993806), "pos": Vector3(0.000114, 0.07118, -0.000438), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063701, 0.070811, -0.057248, 0.993806), "pos": Vector3(-0.000114, 0.07118, -0.000438), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.112142, 0.031156, -0.021043, 0.992981), "pos": Vector3(0, 0.059844, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.112146, -0.031156, 0.021046, 0.99298), "pos": Vector3(0, 0.06026, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.03.L": {"rot": Quaternion(-0.017635, -0.027135, 0.003595, 0.99947), "pos": Vector3(0, 0.025074, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_middle.03.R": {"rot": Quaternion(-0.017632, 0.027135, -0.003598, 0.99947), "pos": Vector3(0, 0.025249, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032005, -0.063841, 0.147957, 0.986412), "pos": Vector3(0.00075, 0.072487, 3.6e-05), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.032006, 0.06384, -0.147958, 0.986412), "pos": Vector3(-0.00075, 0.072488, 3.6e-05), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.121125, -0.039979, 0.042275, 0.990931), "pos": Vector3(-0, 0.044292, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.121128, 0.039979, -0.042273, 0.99093), "pos": Vector3(-0, 0.0446, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(-0.026349, -0.034491, 0.013983, 0.99896), "pos": Vector3(0, 0.019644, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(-0.026353, 0.034491, -0.013981, 0.99896), "pos": Vector3(-0, 0.019781, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.04102, -0.00755, 0.118805, 0.992041), "pos": Vector3(0.000651, 0.072233, -0.000214), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.04102, 0.00755, -0.118805, 0.992041), "pos": Vector3(-0.000651, 0.072233, -0.000214), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.121372, -0.001798, 0.006543, 0.992584), "pos": Vector3(-0, 0.060174, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.121367, 0.001798, -0.006546, 0.992584), "pos": Vector3(0, 0.060593, 0), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.03.L": {"rot": Quaternion(-0.016408, -0.06404, 0.003849, 0.997805), "pos": Vector3(-0, 0.023728, -0), "scale": Vector3(1, 1, 1)},
	"DEF-f_ring.03.R": {"rot": Quaternion(-0.016414, 0.064039, -0.003846, 0.997805), "pos": Vector3(0, 0.023893, 0), "scale": Vector3(1, 1, 1)},
	"DEF-foot.L": {"rot": Quaternion(-0.559871, -0.000837, 0.002992, 0.828574), "pos": Vector3(-0, 0.238056, -0), "scale": Vector3(1, 1, 1)},
	"DEF-foot.R": {"rot": Quaternion(-0.559873, 0.001116, -0.002791, 0.828573), "pos": Vector3(-0, 0.238056, -0), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.L": {"rot": Quaternion(-0.01886672, -0.01622275, -0.0115181, 0.999624), "pos": Vector3(-4.996004e-16, 0.115659, -5.551115e-17), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0, -0.569007, -0, 0.822332), "pos": Vector3(0, 0.091738, 0), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.R": {"rot": Quaternion(-0.01878106, 0.009912879, 0.01164941, 0.9997066), "pos": Vector3(-1.665335e-16, 0.115697, 4.440892e-16), "scale": Vector3(1, 1, 1)},
	"DEF-forearm.R.001": {"rot": Quaternion(1e-06, 0.569014, -1e-06, 0.822328), "pos": Vector3(-0, 0.091775, -0), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.L": {"rot": Quaternion(0.706849, -0.028558, 0.704882, 0.051861), "pos": Vector3(0.035284, 0.132859, 0.203684), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.771849, -0.027702, 0.620559, 0.135606), "pos": Vector3(0.081553, 0.135743, 0.188066), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.93732, -0.056438, 0.34387, -0.000183), "pos": Vector3(0.135652, 0.13274, 0.129914), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.R": {"rot": Quaternion(0.706853, 0.028557, -0.704879, 0.05186), "pos": Vector3(-0.035284, 0.132859, 0.203684), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.771849, 0.027703, -0.620558, 0.135605), "pos": Vector3(-0.081553, 0.135743, 0.188066), "scale": Vector3(1, 1, 1)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.93732, 0.056438, -0.34387, -0.000183), "pos": Vector3(-0.135652, 0.13274, 0.129914), "scale": Vector3(1, 1, 1)},
	"DEF-hand.L": {"rot": Quaternion(0.015318, -0.568992, -0.059525, 0.820043), "pos": Vector3(0, 0.091738, -0), "scale": Vector3(1, 1, 1)},
	"DEF-hand.R": {"rot": Quaternion(0.015128, 0.568999, 0.059465, 0.820046), "pos": Vector3(-0, 0.091775, 0), "scale": Vector3(1, 1, 1)},
	"DEF-jaw": {"rot": Quaternion(-0.410708, 1e-06, -1e-06, 0.911767), "pos": Vector3(0, 0.135588, 0.048109), "scale": Vector3(1, 1, 1)},
	"DEF-jaw.L": {"rot": Quaternion(0.290804, -0.046983, 0.162035, 0.941791), "pos": Vector3(0.135877, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300644, 0.000699, 0.160882, 0.940069), "pos": Vector3(-0, 0.068086, -0), "scale": Vector3(1, 1, 1)},
	"DEF-jaw.R": {"rot": Quaternion(0.290804, 0.046983, -0.162035, 0.941791), "pos": Vector3(-0.135877, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300644, -0.000699, -0.160882, 0.940069), "pos": Vector3(0, 0.068087, 0), "scale": Vector3(1, 1, 1)},
	"DEF-jaw_master": {"rot": Quaternion(-0, 0, 0, 1), "pos": Vector3(-0, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.L": {"rot": Quaternion(0.233044, -0.550951, 0.640075, 0.482128), "pos": Vector3(0.018759, 0.040344, -0.007084), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106858, -0.017446, -0.129253, 0.985683), "pos": Vector3(-0, 0.00984, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.24434, -0.025415, -0.152416, 0.957299), "pos": Vector3(-0, 0.012902, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.02224, -0.014026, -0.329861, 0.943663), "pos": Vector3(-0, 0.014823, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.R": {"rot": Quaternion(0.23306, 0.550944, -0.64006, 0.482148), "pos": Vector3(-0.018759, 0.040344, -0.007084), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106856, 0.017453, 0.129183, 0.985692), "pos": Vector3(-0, 0.009839, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244343, 0.025405, 0.152458, 0.957292), "pos": Vector3(-0, 0.012903, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022247, 0.014029, 0.32986, 0.943663), "pos": Vector3(-0, 0.014823, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.L": {"rot": Quaternion(0.582974, 0.399804, 0.011827, 0.707219), "pos": Vector3(-0.022739, 0.03301, -0.000681), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143594, 0.034849, -0.359327, 0.921439), "pos": Vector3(0, 0.011555, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.17014, 0.033711, -0.199099, 0.964508), "pos": Vector3(0, 0.016797, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245828, 0.000161, -0.316576, 0.916159), "pos": Vector3(-0, 0.011413, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.R": {"rot": Quaternion(0.582967, -0.39981, -0.011821, 0.707221), "pos": Vector3(0.022739, 0.03301, -0.00068), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143595, -0.034845, 0.359302, 0.921449), "pos": Vector3(0, 0.011555, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170138, -0.033717, 0.199133, 0.964501), "pos": Vector3(-0, 0.016797, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245828, -0.000156, 0.316556, 0.916166), "pos": Vector3(0, 0.011414, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.753345, -0.533308, 0.287678, -0.255528), "pos": Vector3(-0, 0.153811, -0.063976), "scale": Vector3(1, 1, 1)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085829, 0.029629, 0.159585, 0.983), "pos": Vector3(-0, 0.018578, -0), "scale": Vector3(1, 1, 1)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.753345, 0.533309, -0.287678, -0.255528), "pos": Vector3(-0, 0.153811, -0.063976), "scale": Vector3(1, 1, 1)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085828, -0.029629, -0.159587, 0.982999), "pos": Vector3(-0, 0.018578, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.707251, -0.506507, 0.232482, -0.434971), "pos": Vector3(-0, 0.143755, -0.081264), "scale": Vector3(1, 1, 1)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000429, -0.081716, 0.194737, 0.977446), "pos": Vector3(0, 0.019885, 0), "scale": Vector3(1, 1, 1)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.70725, 0.506507, -0.232482, -0.434971), "pos": Vector3(-0, 0.143755, -0.081264), "scale": Vector3(1, 1, 1)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000429, 0.081716, -0.194739, 0.977445), "pos": Vector3(-0, 0.019885, -0), "scale": Vector3(1, 1, 1)},
	"DEF-nose": {"rot": Quaternion(0.980563, -0, 0, 0.196202), "pos": Vector3(-0, 0.035254, 0.200675), "scale": Vector3(1, 1, 1)},
	"DEF-nose.001": {"rot": Quaternion(-0.143642, 0, -0, 0.98963), "pos": Vector3(0, 0.02835, 0), "scale": Vector3(1, 1, 1)},
	"DEF-nose.002": {"rot": Quaternion(0, 0.494701, -0.869063, 0), "pos": Vector3(-0, 0.034063, 0.018345), "scale": Vector3(1, 1, 1)},
	"DEF-nose.003": {"rot": Quaternion(0.257607, 0, -0, 0.96625), "pos": Vector3(-0, 0.019785, 0), "scale": Vector3(1, 1, 1)},
	"DEF-nose.004": {"rot": Quaternion(0.997635, -0, 0, 0.068731), "pos": Vector3(-0, -0.044889, 0.211953), "scale": Vector3(1, 1, 1)},
	"DEF-nose.L": {"rot": Quaternion(-4.8e-05, -0.177226, 0.008006, 0.984138), "pos": Vector3(-0, 0.057657, -0), "scale": Vector3(1, 1, 1)},
	"DEF-nose.L.001": {"rot": Quaternion(0.20433, -0.095089, -0.277872, 0.933807), "pos": Vector3(-0.021421, 6.1e-05, -0.001039), "scale": Vector3(1, 1, 1)},
	"DEF-nose.R": {"rot": Quaternion(-4.8e-05, 0.177226, -0.008006, 0.984138), "pos": Vector3(0, 0.057657, 0), "scale": Vector3(1, 1, 1)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.20433, -0.095089, -0.277872, -0.933807), "pos": Vector3(0.021421, 6.1e-05, -0.001039), "scale": Vector3(1, 1, 1)},
	"DEF-palm.01.L": {"rot": Quaternion(-0, 0, -0, 1), "pos": Vector3(-0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.01.R": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.02.L": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(-0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.02.R": {"rot": Quaternion(0, -0, 0, 1), "pos": Vector3(0, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.03.L": {"rot": Quaternion(-0, -0, 0, 1), "pos": Vector3(0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.03.R": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.04.L": {"rot": Quaternion(1e-06, -0, 0, 1), "pos": Vector3(0, -0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-palm.04.R": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-pelvis.L": {"rot": Quaternion(0, -0, 0, 1), "pos": Vector3(0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-pelvis.R": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(-0, 0, -0), "scale": Vector3(1, 1, 1)},
	"DEF-shin.L": {"rot": Quaternion(0.6823268, 0.002628039, 0.1340319, 0.7186506), "pos": Vector3(-5.551115e-17, 0.230021, 0), "scale": Vector3(1, 1, 1)},
	"DEF-shin.L.001": {"rot": Quaternion(0, -0.000928, -0, 1), "pos": Vector3(-0, 0.238056, -0), "scale": Vector3(1, 1, 1)},
	"DEF-shin.R": {"rot": Quaternion(0.6822792, -0.00272115, -0.1342684, 0.7186513), "pos": Vector3(-1.110223e-16, 0.230021, 5.464379e-17), "scale": Vector3(1, 1, 1)},
	"DEF-shin.R.001": {"rot": Quaternion(-0, 0.000804, 0, 1), "pos": Vector3(0, 0.238056, 0), "scale": Vector3(1, 1, 1)},
	"DEF-shoulder.L": {"rot": Quaternion(-0, 0, -0, 1), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-shoulder.R": {"rot": Quaternion(-0, -0, 0, 1), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-spine": {"rot": Quaternion(5.524856e-17, 0.9022775, 0.4311558, 2.640068e-17), "pos": Vector3(0.4729608, 0.1436813, 0.3824745), "scale": Vector3(1, 1, 1)},
	"DEF-spine.001": {"rot": Quaternion(-0.259937, -2.1e-05, -9.3e-05, 0.965626), "pos": Vector3(-0, 0.14837, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.002": {"rot": Quaternion(0.1184676, 4.929399e-05, -0.0002720397, 0.9929579), "pos": Vector3(1.426869e-05, 0.05977731, 0.1308819), "scale": Vector3(1, 1, 1)},
	"DEF-spine.003": {"rot": Quaternion(-0.091555, -5.6e-05, 8.5e-05, 0.9958), "pos": Vector3(-0, 0.115109, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.004": {"rot": Quaternion(0.238218, -3.8e-05, 0.000709, 0.971211), "pos": Vector3(-0, 0.106381, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.005": {"rot": Quaternion(-0.03099, 1.1e-05, -0.000446, 0.99952), "pos": Vector3(0, 0.067645, -0), "scale": Vector3(1, 1, 1)},
	"DEF-spine.006": {"rot": Quaternion(0.3794959, 1.005871e-06, -3.72836e-07, 0.9251934), "pos": Vector3(0, 0.0675, 1.665335e-16), "scale": Vector3(1, 1, 1)},
	"DEF-teeth.B": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-teeth.T": {"rot": Quaternion(0, 0, -0, 1), "pos": Vector3(-0, 0, 0), "scale": Vector3(1, 1, 1)},
	"DEF-temple.L": {"rot": Quaternion(-0.993983, 0.093444, -0.008642, 0.056495), "pos": Vector3(0.1495, 0.082951, 0.074725), "scale": Vector3(1, 1, 1)},
	"DEF-temple.R": {"rot": Quaternion(-0.993983, -0.093444, 0.008642, 0.056495), "pos": Vector3(-0.1495, 0.082951, 0.074725), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.L": {"rot": Quaternion(0.9568584, 0.09251142, 0.08353648, 0.2624601), "pos": Vector3(0.096384, 0.067777, 0.01991), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0, 8.5e-05, 0, 1), "pos": Vector3(0, 0.230021, -0), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.R": {"rot": Quaternion(0.9568588, -0.09251086, -0.08353515, 0.2624593), "pos": Vector3(-0.096384, 0.067777, 0.01991), "scale": Vector3(1, 1, 1)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0, -0.000195, 0, 1), "pos": Vector3(-0, 0.230021, -0), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064849, 0.70803, 0.171975, 0.681845), "pos": Vector3(0.000174, -0.002335, 0.01387), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064849, -0.70803, -0.171976, 0.681845), "pos": Vector3(-0.000174, -0.002334, 0.01387), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.041549, 0.012233, -0.02741, 0.998685), "pos": Vector3(0, 0.084562, -0), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.041548, -0.012233, 0.027409, 0.998686), "pos": Vector3(-0, 0.085151, -0), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.03.L": {"rot": Quaternion(-0.09844, -0.015687, -0.022151, 0.994773), "pos": Vector3(0, 0.030633, 0), "scale": Vector3(1, 1, 1)},
	"DEF-thumb.03.R": {"rot": Quaternion(-0.098437, 0.015687, 0.022153, 0.994773), "pos": Vector3(0, 0.030846, -0), "scale": Vector3(1, 1, 1)},
	"DEF-toe.L": {"rot": Quaternion(-1.4e-05, 0.982282, -0.187408, 5.3e-05), "pos": Vector3(0, 0.126797, -0), "scale": Vector3(1, 1, 1)},
	"DEF-toe.R": {"rot": Quaternion(-6e-06, 0.982283, -0.187406, 5.2e-05), "pos": Vector3(0, 0.126797, 0), "scale": Vector3(1, 1, 1)},
	"DEF-tongue": {"rot": Quaternion(0.928352, 0, 0, 0.371702), "pos": Vector3(-0, 0.134071, -0.046123), "scale": Vector3(1, 1, 1)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179217, -0, -0, 0.98381), "pos": Vector3(-0, 0.025104, 0), "scale": Vector3(1, 1, 1)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355449, 0, -0, 0.934696), "pos": Vector3(0, 0.033328, 0), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.6388224, -0.06521909, -0.09958185, 0.7600894), "pos": Vector3(-0.000862, 0.115608, -0.031376), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0, 0.001342, 1e-06, 0.999999), "pos": Vector3(0, 0.11566, 0), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.6386612, 0.06509155, 0.09967082, 0.7602241), "pos": Vector3(0.000862, 0.115608, -0.031376), "scale": Vector3(1, 1, 1)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0, -0.001338, 1e-06, 0.999999), "pos": Vector3(-0, 0.115697, -0), "scale": Vector3(1, 1, 1)},
	"MCH-eye.L": {"rot": Quaternion(0.00229, -1e-06, 0.022724, 0.999739), "pos": Vector3(0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"MCH-eye.R": {"rot": Quaternion(0.00229, 1e-06, -0.022724, 0.999739), "pos": Vector3(-0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.956095, -0, 0, 0.293056), "pos": Vector3(-0, 0.010986, 0.066326), "scale": Vector3(1, 1, 1)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.956096, -0, 0, 0.293055), "pos": Vector3(-0, 0.010986, 0.066326), "scale": Vector3(1, 1, 1)},
	"MCH-spine": {"rot": Quaternion(-0.785633, 0, 0, 0.618692), "pos": Vector3(0, -0.105659, 0.003599), "scale": Vector3(1, 1, 1)},
	"MCH-spine.001": {"rot": Quaternion(-0, 0, 0, 1), "pos": Vector3(-0, -0.065223, 0.1262), "scale": Vector3(1, 1, 1)},
	"MCH-spine.002": {"rot": Quaternion(0.2756374, 3.375584e-17, 1.490089e-23, 0.9612617), "pos": Vector3(5.3e-05, -0.1827113, 0.04580611), "scale": Vector3(1, 1, 1)},
	"MCH-spine.003": {"rot": Quaternion(-0.641567, -0, -0, 0.767067), "pos": Vector3(5.8e-05, 0.114779, 0.000981), "scale": Vector3(1, 1, 1)},
	"MCH-thigh_tweak.L": {"rot": Quaternion(0.943991, 0.00233, -0.00091, 0.329961), "pos": Vector3(0.10239, 0.069326, 0.01833), "scale": Vector3(1, 1, 1)},
	"MCH-thigh_tweak.R": {"rot": Quaternion(0.943991, -0.002345, 0.000916, 0.329961), "pos": Vector3(-0.10239, 0.069326, 0.01833), "scale": Vector3(1, 1, 1)},
	"MCH-torso.parent": {"rot": Quaternion(-0.707107, 0, 0, 0.707107), "pos": Vector3(0, 1.123403, -0.006307), "scale": Vector3(1, 1, 1)},
	"ORG-breast.L": {"rot": Quaternion(-0.02475, 0.404944, 0.913999, 0.003777), "pos": Vector3(0.090529, 0.101775, -0.048059), "scale": Vector3(1, 1, 1)},
	"ORG-breast.R": {"rot": Quaternion(-0.02475, -0.404944, -0.913999, 0.003777), "pos": Vector3(-0.090529, 0.101775, -0.048059), "scale": Vector3(1, 1, 1)},
	"ORG-ear.L": {"rot": Quaternion(0.013792, -0.098521, -0.078542, 0.991935), "pos": Vector3(0.136241, -0.016288, 0.054135), "scale": Vector3(1, 1, 1)},
	"ORG-ear.R": {"rot": Quaternion(0.013792, 0.098521, 0.078542, 0.991935), "pos": Vector3(-0.136241, -0.016288, 0.054135), "scale": Vector3(1, 1, 1)},
	"ORG-eye.L": {"rot": Quaternion(0, -0, 0, 1), "pos": Vector3(0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"ORG-eye.R": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0, -0.036917, 0), "scale": Vector3(1, 1, 1)},
	"ORG-face": {"rot": Quaternion(-0.022897, -0, -0, 0.999738), "pos": Vector3(0, 0, 0), "scale": Vector3(1, 1, 1)},
	"ORG-jaw_master": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(-0, -0, 0), "scale": Vector3(1, 1, 1)},
	"ORG-nose_master": {"rot": Quaternion(-0, 0.705846, 0.708365, 0), "pos": Vector3(-0, -0.038604, 0.201443), "scale": Vector3(1, 1, 1)},
	"ORG-palm.01.L": {"rot": Quaternion(0.012483, 0.735519, 0.073815, 0.673355), "pos": Vector3(-0.002439, 0.022887, 0.01347), "scale": Vector3(1, 1, 1)},
	"ORG-palm.01.R": {"rot": Quaternion(0.012482, -0.73552, -0.073815, 0.673355), "pos": Vector3(0.002439, 0.022887, 0.01347), "scale": Vector3(1, 1, 1)},
	"ORG-palm.02.L": {"rot": Quaternion(-0.003358, 0.740178, -0.008756, 0.672345), "pos": Vector3(-0.005718, 0.02601, 0.000294), "scale": Vector3(1, 1, 1)},
	"ORG-palm.02.R": {"rot": Quaternion(-0.003358, -0.740178, 0.008756, 0.672345), "pos": Vector3(0.005718, 0.02601, 0.000294), "scale": Vector3(1, 1, 1)},
	"ORG-palm.03.L": {"rot": Quaternion(-0.026702, 0.705052, -0.051861, 0.706752), "pos": Vector3(-0.006327, 0.025457, -0.012324), "scale": Vector3(1, 1, 1)},
	"ORG-palm.03.R": {"rot": Quaternion(-0.026702, -0.705052, 0.051861, 0.706752), "pos": Vector3(0.006327, 0.025457, -0.012324), "scale": Vector3(1, 1, 1)},
	"ORG-palm.04.L": {"rot": Quaternion(-0.035085, 0.741244, -0.079435, 0.665594), "pos": Vector3(-0.005608, 0.023181, -0.024621), "scale": Vector3(1, 1, 1)},
	"ORG-palm.04.R": {"rot": Quaternion(-0.035085, -0.741244, 0.079435, 0.665594), "pos": Vector3(0.005608, 0.023181, -0.024621), "scale": Vector3(1, 1, 1)},
	"ORG-pelvis.L": {"rot": Quaternion(-0.201099, -0.901563, -0.266767, 0.274917), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"ORG-pelvis.R": {"rot": Quaternion(-0.201099, 0.901563, 0.266767, 0.274916), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"ORG-shoulder.L": {"rot": Quaternion(-0.424921, -0.424921, -0.565192, 0.565192), "pos": Vector3(0.031147, 0.116327, 0.001456), "scale": Vector3(1, 1, 1)},
	"ORG-shoulder.R": {"rot": Quaternion(-0.424921, 0.424921, 0.565192, 0.565192), "pos": Vector3(-0.031147, 0.116327, 0.001455), "scale": Vector3(1, 1, 1)},
	"ORG-spine": {"rot": Quaternion(-0, 0, 0, 1), "pos": Vector3(0, -0, -0), "scale": Vector3(1, 1, 1)},
	"ORG-spine.003": {"rot": Quaternion(0, -0, 0, 1), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"ORG-spine.004": {"rot": Quaternion(0.230553, -0.0001, 0.000434, 0.97306), "pos": Vector3(6e-05, 0.106368, -0.001678), "scale": Vector3(1, 1, 1)},
	"ORG-spine.005": {"rot": Quaternion(-0.03099, 1.1e-05, -0.000446, 0.99952), "pos": Vector3(0, 0.067644, 0), "scale": Vector3(1, 1, 1)},
	"ORG-spine.006": {"rot": Quaternion(0.3794959, 5.991838e-07, -1.249463e-08, 0.9251934), "pos": Vector3(-4.1811e-13, 0.06750025, -6.694363e-07), "scale": Vector3(1, 1, 1)},
	"ORG-teeth.B": {"rot": Quaternion(0.884117, 0, -0, 0.467266), "pos": Vector3(-0, 0.146239, -0.05498), "scale": Vector3(1, 1, 1)},
	"ORG-teeth.T": {"rot": Quaternion(-0.705847, -0, -0, 0.708365), "pos": Vector3(-0, -0.049155, 0.200425), "scale": Vector3(1, 1, 1)},
	"breast.L.002": {"rot": Quaternion(0.151275, 0.122594, 0.013618, 0.980766), "pos": Vector3(-0, 0.11009, -0), "scale": Vector3(1, 1, 1)},
	"breast.L.004": {"rot": Quaternion(-0.112942, -0.002858, 0.232457, 0.966023), "pos": Vector3(-0, 0.185912, 0), "scale": Vector3(1, 1, 1)},
	"breast.R.002": {"rot": Quaternion(0.151275, -0.122594, -0.013618, 0.980766), "pos": Vector3(0, 0.11009, 0), "scale": Vector3(1, 1, 1)},
	"breast.R.004": {"rot": Quaternion(-0.112942, 0.002858, -0.232457, 0.966023), "pos": Vector3(0, 0.185912, 0), "scale": Vector3(1, 1, 1)},
	"eye_master.L": {"rot": Quaternion(0.021752, 0.705442, 0.707958, 0.025959), "pos": Vector3(0.058004, 0.036022, 0.167555), "scale": Vector3(1, 1, 1)},
	"eye_master.R": {"rot": Quaternion(0.021752, -0.705442, -0.707958, 0.025958), "pos": Vector3(-0.058004, 0.036022, 0.167555), "scale": Vector3(1, 1, 1)},
	"jaw_master": {"rot": Quaternion(0.956095, -0, 0, 0.293056), "pos": Vector3(-0, 0.010987, 0.066326), "scale": Vector3(1, 1, 1)},
	"spine_fk": {"rot": Quaternion(0.902277, -0, -0, 0.431156), "pos": Vector3(0, 0, -0.016157), "scale": Vector3(1, 1, 1)},
	"spine_fk.001": {"rot": Quaternion(0.785633, -0, -0, 0.618692), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"spine_fk.002": {"rot": Quaternion(0.641567, 0, 0, 0.767067), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
	"spine_fk.003": {"rot": Quaternion(0.579213, 0, 0, 0.815176), "pos": Vector3(0, 0, 0), "scale": Vector3(1, 1, 1)},
	"thigh_tweak.L": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0.006017, 0.002165, -0.00027), "scale": Vector3(1, 1, 1)},
	"thigh_tweak.R": {"rot": Quaternion(0, 0, 0, 1), "pos": Vector3(0.006017, 0.002165, -0.00027), "scale": Vector3(1, 1, 1)},
	"torso": {"rot": Quaternion(-2.34541e-29, -6.188976e-07, 1, 6.123234e-17), "pos": Vector3(0.4729608, 0.1866307, -0.576323), "scale": Vector3(1, 1, 1)},
	"tweak_spine": {"rot": Quaternion(0, -0, -0, 1), "pos": Vector3(-0, -0.14837, -0), "scale": Vector3(1, 1, 1)},
	"tweak_spine.003": {"rot": Quaternion(-0, 0, -0, 1), "pos": Vector3(0, -0, 0), "scale": Vector3(1, 1, 1)},
}


## Postura base (dicionario osso -> {"rot","pos"}) para o palco aplicar.
func base_pose() -> Dictionary:
	return BASE_POSE


## Parceiro masculino AUTORADO POSE A POSE (F3 rodada 5, 2026-12-15;
## Lucas 18:24: "basicamente em todas o homem esta quebrado" — o supino
## rigido generico da rodada 4 tinha bracos mortos ao lado do tronco,
## pernas tortas e titjob flutuando). Corpo de verdade por pose sobre a
## mesma base: pelve (DEF-spine) e peca INTACTAS (base grudada na pelve
## dele, engajamento na pelve dela revalidado — nada se moveu), torso
## reclinado/levantado por spine.001-.004, bracos em IK de dois ossos
## com as maos segurando nela (cintura/quadril/nadegas; blow: mao na
## cabeca dela + mao na coxa; titjob: em pe, maos apertando os seios),
## dedos fechando ao agarrar, pernas em IK com pes plantados no chao
## (titjob: no nivel dos joelhos dela, a cama da cena) e joelhos
## dobrados de apoio. Twist .001 no meio-caminho pai->filho com
## compensacao da junta. male_shift, PENIS_BASE_POSE e BASE_POSE dela
## intactos. Cabeca dele segue escondida no palco (POV, V30).
## MASCULINO aa270fe (2026-12-15): tronco levantado (spine.001-.004,
## delta mundo distribuido) p/ peito/ombros lerem atras dela + bracos
## re-IK 2 ossos com maos no alvo (quadril/nadegas/cabeca/seios no
## titjob). Pelve/pernas/pes/peca/dedos intactos.
## RE-AUTORADO RIGIDO (2026-12-15): casca provada limpa (controle
## masculino-casca); a quebra era a MALE_BASE_POSE derivada. Base =
## locais de repouso do male.glb, root rigido ate a pelve anterior
## (pos+rot de DEF-spine preservadas: peca x pelve dele e engajamento
## intactos), coluna reclinada com apoio, IK bracos/pernas com pole,
## maos no alvo nela dedos fechando, pes plantados, escala 1.
## FRENTE3 HOMEM (2026-12-16): eixo do corpo dele alinhado ao dela
## (rotacao rigida 90 graus em Y pela pelve; pelve/peca/engajamento
## intactos) / tronco sentado / maos no alvo sem garra, conforme a
## pose. Ver docs/phase-2-2/malha-limpa/frente3-homem/.
## HELPERS ORG (2026-12-16 frente1): DEF-shoulder/breast/rosto sao
## filhos de ORG nao-posados; a compensacao local ficou velha apos
## levantar/rotacionar o tronco e arrastava o tronco ~0,5 m p/ o lado
## (massa fundida). Locais recalculados pelo frame atual da coluna
## (spine.003 ombro/peito, spine.006 rosto); cadeia principal intacta.
## FRENTE6 MASCULINO POS-SOLVER (2026-12-16): tronco/maos/pernas
## re-autorados ao redor da pelve nova do aim (alvos em mundo
## final menos aim_delta; pelve/peca intactas), apoio plantado
## chao/cama/mesa, maos no alvo sem garra, helpers ORG
## recalculados (fix_helpers.py). Ver scratch frente6.
const MALE_BASE_POSE := {
	"root": {"rot": Quaternion(0.997787, -0.013639, -0.063659, 0.013538), "pos": Vector3(0.455262, 0.435656, 0.390285), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-torso.parent": {"rot": Quaternion(-0.707107, 0.000000, 0.000000, 0.707107), "pos": Vector3(0.000000, 1.119846, -0.006614), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-breast.L": {"rot": Quaternion(0.099242, -0.002258, 0.069975, 0.992597), "pos": Vector3(-0.282755, -0.911422, -0.698548), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-breast.R": {"rot": Quaternion(0.100333, -0.002258, 0.068402, 0.992597), "pos": Vector3(-0.295231, -0.889657, -0.691084), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L": {"rot": Quaternion(0.149260, 0.605290, 0.493574, 0.606408), "pos": Vector3(0.414768, -0.649610, -0.800056), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.251231, 0.004435, 0.019274, 0.967725), "pos": Vector3(-0.000000, 0.026928, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.304009, 0.009494, 0.060805, 0.950679), "pos": Vector3(0.000000, 0.025906, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.206723, 0.003956, 0.071048, 0.975809), "pos": Vector3(-0.000000, 0.015337, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.368196, 0.078154, 0.924097, 0.066094), "pos": Vector3(0.353657, -0.648548, -0.761521), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R": {"rot": Quaternion(0.070157, -0.517690, -0.518738, 0.676746), "pos": Vector3(0.228485, -0.646723, -0.774003), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.251228, -0.004434, -0.019271, 0.967726), "pos": Vector3(-0.000000, 0.026928, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.304012, -0.009495, -0.060811, 0.950678), "pos": Vector3(-0.000000, 0.025906, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.206722, -0.003955, -0.071043, 0.975809), "pos": Vector3(0.000000, 0.015337, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.493788, 0.062587, 0.865101, -0.062091), "pos": Vector3(0.297824, -0.647683, -0.753712), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.012504, -0.323333, -0.072600, 0.943414), "pos": Vector3(0.414852, -0.677517, -0.815610), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.716059, -0.270524, 0.114037, 0.633303), "pos": Vector3(0.423134, -0.621047, -0.814277), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230464, 0.001450, 0.250759, 0.940215), "pos": Vector3(0.000000, 0.068701, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.819190, -0.296124, 0.474990, 0.124995), "pos": Vector3(0.354363, -0.637301, -0.743832), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R": {"rot": Quaternion(0.002635, 0.451030, 0.059145, 0.890543), "pos": Vector3(0.223290, -0.674548, -0.788818), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.697431, 0.344606, -0.221816, 0.587907), "pos": Vector3(0.217412, -0.617859, -0.785504), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230464, -0.001450, -0.250759, 0.940215), "pos": Vector3(0.000000, 0.068701, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.749958, 0.297974, -0.585729, 0.075474), "pos": Vector3(0.302340, -0.636495, -0.736556), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.556528, -0.210741, -0.325774, 0.734667), "pos": Vector3(0.351283, -0.753608, -0.766015), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666127, 0.000000, 0.080985, 0.741428), "pos": Vector3(0.000000, 0.085693, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.502746, 0.318975, 0.388398, 0.703312), "pos": Vector3(0.295681, -0.752746, -0.758238), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666128, 0.000000, -0.080985, 0.741428), "pos": Vector3(0.000000, 0.085693, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.787111, -0.319886, -0.500059, 0.167541), "pos": Vector3(0.414852, -0.677517, -0.815610), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371601, 0.000000, 0.522111, 0.767667), "pos": Vector3(-0.000000, 0.058252, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.853598, 0.327889, 0.383597, 0.129277), "pos": Vector3(0.223290, -0.674548, -0.788818), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.371600, -0.000000, -0.522111, 0.767667), "pos": Vector3(-0.000000, 0.058252, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin": {"rot": Quaternion(-0.677001, -0.024273, -0.065489, 0.732661), "pos": Vector3(0.319379, 0.227140, 1.150241), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.001": {"rot": Quaternion(-0.505838, -0.000000, -0.000000, 0.862629), "pos": Vector3(-0.000000, 0.018715, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.L": {"rot": Quaternion(-0.526525, -0.000000, 0.288905, 0.799566), "pos": Vector3(0.000000, 0.069995, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.526525, 0.000000, -0.288905, 0.799565), "pos": Vector3(0.000000, 0.069995, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(0.025602, 0.073448, -0.018786, 0.996793), "pos": Vector3(0.224010, -0.681399, -0.955925), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.389218, 0.077951, -0.153186, 0.904968), "pos": Vector3(0.225543, -0.644278, -0.954129), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.002": {"rot": Quaternion(0.894684, -0.044459, 0.312130, -0.316448), "pos": Vector3(0.230716, -0.628752, -0.971524), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517760, -0.000000, -0.192017, 0.833699), "pos": Vector3(-0.000000, 0.033812, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.004": {"rot": Quaternion(0.693591, 0.041463, 0.193070, 0.692774), "pos": Vector3(0.228829, -0.680557, -0.978344), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R": {"rot": Quaternion(0.050135, 0.062276, -0.003335, 0.996793), "pos": Vector3(0.371887, -0.765691, -0.805017), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.344553, 0.049094, 0.187735, 0.918493), "pos": Vector3(0.372366, -0.728683, -0.801315), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.002": {"rot": Quaternion(0.836707, -0.006773, -0.424691, -0.345708), "pos": Vector3(0.363322, -0.712153, -0.815992), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517760, 0.000000, 0.192017, 0.833699), "pos": Vector3(0.000000, 0.033812, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.004": {"rot": Quaternion(0.676112, 0.046286, -0.298329, 0.672109), "pos": Vector3(0.361248, -0.763574, -0.825239), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.L": {"rot": Quaternion(-0.039124, -0.012068, 0.068750, 0.996793), "pos": Vector3(-0.322724, -0.889963, -0.723212), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.R": {"rot": Quaternion(-0.038975, -0.012580, 0.068743, 0.996793), "pos": Vector3(-0.312044, -0.879393, -0.721219), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000001, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.043890, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000001, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.043890, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.039050, -0.010445, 0.069057, 0.996793), "pos": Vector3(-0.316822, -0.911451, -0.698643), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.039050, -0.010445, 0.069057, 0.996793), "pos": Vector3(-0.317863, -0.896672, -0.696996), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.127672, -0.012001, -0.044622, 0.990740), "pos": Vector3(-0.000000, 0.065258, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.127672, 0.012001, 0.044622, 0.990739), "pos": Vector3(0.000000, 0.065258, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.096935, 0.004239, -0.014452, 0.995177), "pos": Vector3(0.000000, 0.048413, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.096935, -0.004239, 0.014452, 0.995177), "pos": Vector3(-0.000000, 0.048413, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.023879, 0.007650, 0.008670, 0.999648), "pos": Vector3(0.000000, 0.026767, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.023879, -0.007650, -0.008670, 0.999648), "pos": Vector3(-0.000000, 0.026767, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.063270, -0.070814, 0.056860, 0.993856), "pos": Vector3(0.000000, 0.069742, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.063270, 0.070814, -0.056860, 0.993856), "pos": Vector3(0.000000, 0.069742, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.079889, 0.030417, -0.021879, 0.996099), "pos": Vector3(-0.000000, 0.057654, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.079888, -0.030417, 0.021878, 0.996099), "pos": Vector3(-0.000000, 0.057654, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.014137, -0.027014, 0.004431, 0.999525), "pos": Vector3(0.000000, 0.024160, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.014137, 0.027014, -0.004431, 0.999525), "pos": Vector3(-0.000000, 0.024160, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.031797, -0.063850, 0.147002, 0.986561), "pos": Vector3(0.000000, 0.068304, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.031797, 0.063850, -0.147002, 0.986561), "pos": Vector3(0.000000, 0.068304, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.088952, -0.038880, 0.043307, 0.994334), "pos": Vector3(-0.000000, 0.042654, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.088952, 0.038880, -0.043307, 0.994334), "pos": Vector3(0.000000, 0.042654, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.005431, -0.034085, 0.015009, 0.999291), "pos": Vector3(0.000000, 0.018910, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.005431, 0.034086, -0.015009, 0.999291), "pos": Vector3(0.000000, 0.018910, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.040750, -0.007551, 0.118022, 0.992146), "pos": Vector3(-0.000000, 0.069573, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.040750, 0.007550, -0.118022, 0.992146), "pos": Vector3(0.000000, 0.069573, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.089104, -0.001784, 0.006571, 0.995999), "pos": Vector3(0.000000, 0.057960, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.089105, 0.001784, -0.006570, 0.995999), "pos": Vector3(-0.000000, 0.057960, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.015288, -0.063911, 0.005856, 0.997821), "pos": Vector3(0.000000, 0.022851, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.015289, 0.063911, -0.005857, 0.997821), "pos": Vector3(-0.000000, 0.022851, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-foot.L": {"rot": Quaternion(-0.457276, 0.144967, 0.251278, 0.840680), "pos": Vector3(0.000000, 0.268928, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-foot.R": {"rot": Quaternion(-0.458917, -0.176798, -0.258513, 0.831450), "pos": Vector3(0.000000, 0.268929, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.L": {"rot": Quaternion(-0.058810, -0.012511, -0.114916, 0.991554), "pos": Vector3(-0.000000, 0.132381, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.000000, -0.562822, -0.000000, 0.826578), "pos": Vector3(0.000000, 0.108935, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.R": {"rot": Quaternion(0.095726, -0.025472, 0.086608, 0.991306), "pos": Vector3(-0.000000, 0.132381, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.000000, 0.562822, 0.000000, 0.826578), "pos": Vector3(0.000000, 0.108934, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L": {"rot": Quaternion(0.755793, -0.022471, 0.654424, 0.000507), "pos": Vector3(0.355844, -0.594601, -0.742607), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.823081, -0.003763, 0.564369, 0.063337), "pos": Vector3(0.389158, -0.591852, -0.759507), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.958315, -0.024728, 0.279566, -0.053523), "pos": Vector3(0.423655, -0.591430, -0.810805), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R": {"rot": Quaternion(-0.658129, -0.010724, 0.752722, 0.012654), "pos": Vector3(0.302551, -0.593775, -0.735154), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.736946, -0.000133, -0.673828, 0.053537), "pos": Vector3(0.265978, -0.589943, -0.742279), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.910626, 0.002367, -0.408740, -0.060716), "pos": Vector3(0.218763, -0.588254, -0.782148), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-hand.L": {"rot": Quaternion(0.262354, -0.334967, 0.796987, 0.428695), "pos": Vector3(0.000000, 0.108935, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-hand.R": {"rot": Quaternion(-0.166587, -0.345302, 0.840097, -0.383736), "pos": Vector3(-0.000000, 0.108935, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw": {"rot": Quaternion(-0.379892, -0.045535, -0.052958, 0.922390), "pos": Vector3(0.312661, 0.191300, 1.185584), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L": {"rot": Quaternion(0.309814, -0.119102, 0.139956, 0.932868), "pos": Vector3(0.414340, 0.077357, 1.151378), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298708, 0.000000, 0.157656, 0.941232), "pos": Vector3(0.000000, 0.055256, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.331695, -0.017508, -0.158960, 0.929733), "pos": Vector3(0.209109, 0.090434, 1.125628), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298708, 0.000000, -0.157656, 0.941232), "pos": Vector3(-0.000000, 0.055256, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(0.039050, -0.063462, -0.029164, 0.996793), "pos": Vector3(0.311724, 0.083895, 1.138503), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.250520, -0.504658, 0.700748, 0.437621), "pos": Vector3(-0.299253, -0.859874, -0.710120), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097239, -0.016502, -0.126256, 0.987082), "pos": Vector3(0.000000, 0.012512, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224860, -0.023276, -0.148983, 0.962653), "pos": Vector3(-0.000000, 0.016664, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022743, -0.014688, -0.315970, 0.948383), "pos": Vector3(0.000000, 0.019080, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R": {"rot": Quaternion(0.188998, 0.527677, -0.629441, 0.538183), "pos": Vector3(-0.348545, -0.851843, -0.709225), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097240, 0.016502, 0.126257, 0.987082), "pos": Vector3(-0.000000, 0.012512, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224860, 0.023276, 0.148983, 0.962653), "pos": Vector3(-0.000000, 0.016664, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022744, 0.014688, 0.315968, 0.948384), "pos": Vector3(-0.000000, 0.019080, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L": {"rot": Quaternion(0.512180, 0.453971, 0.017798, 0.728879), "pos": Vector3(-0.351636, -0.875649, -0.703200), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145649, 0.031514, -0.342090, 0.927776), "pos": Vector3(0.000000, 0.013585, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158857, 0.029529, -0.159893, 0.973821), "pos": Vector3(0.000000, 0.021753, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.244099, -0.002720, -0.303540, 0.921017), "pos": Vector3(0.000000, 0.014574, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R": {"rot": Quaternion(0.570327, -0.389857, 0.091218, 0.717229), "pos": Vector3(-0.294081, -0.852675, -0.700640), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145648, -0.031514, 0.342094, 0.927774), "pos": Vector3(-0.000000, 0.013585, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158855, -0.029527, 0.159879, 0.973823), "pos": Vector3(-0.000000, 0.021752, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.244100, 0.002719, 0.303549, 0.921013), "pos": Vector3(-0.000000, 0.014574, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L": {"rot": Quaternion(0.798846, 0.498757, -0.225962, 0.249053), "pos": Vector3(0.324874, 0.207057, 1.096246), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.087964, 0.029603, 0.163556, 0.982158), "pos": Vector3(0.000000, 0.015501, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R": {"rot": Quaternion(0.731509, -0.575238, 0.307292, 0.198915), "pos": Vector3(0.324874, 0.207057, 1.096246), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087964, -0.029603, -0.163557, 0.982158), "pos": Vector3(0.000000, 0.015501, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L": {"rot": Quaternion(0.750779, 0.462981, -0.173961, 0.437854), "pos": Vector3(0.326316, 0.198886, 1.080601), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002952, -0.082348, 0.196999, 0.976935), "pos": Vector3(0.000000, 0.016616, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R": {"rot": Quaternion(0.692629, -0.560235, 0.237913, 0.387038), "pos": Vector3(0.326316, 0.198886, 1.080601), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002952, 0.082348, -0.196999, 0.976935), "pos": Vector3(-0.000000, 0.016616, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose": {"rot": Quaternion(0.984453, 0.003624, -0.069748, 0.161162), "pos": Vector3(0.326786, -0.673530, -0.747326), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.001": {"rot": Quaternion(-0.148094, 0.000000, -0.000000, 0.988973), "pos": Vector3(0.000000, 0.021988, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.002": {"rot": Quaternion(0.025028, -0.458404, 0.885995, -0.065204), "pos": Vector3(-0.329444, -0.882166, -0.690433), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.003": {"rot": Quaternion(0.262795, 0.000000, -0.000000, 0.964852), "pos": Vector3(0.000000, 0.015604, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.004": {"rot": Quaternion(0.997339, -0.006236, -0.069564, 0.020905), "pos": Vector3(0.326395, -0.735973, -0.743203), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L": {"rot": Quaternion(-0.023361, -0.176837, 0.035902, 0.983308), "pos": Vector3(0.000000, 0.045921, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.L.001": {"rot": Quaternion(0.173135, -0.101529, -0.202056, 0.958587), "pos": Vector3(-0.341782, -0.912236, -0.703498), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R": {"rot": Quaternion(-0.023361, 0.176837, -0.035902, 0.983308), "pos": Vector3(0.000000, 0.045921, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R.001": {"rot": Quaternion(0.154267, 0.109725, 0.335509, 0.922819), "pos": Vector3(-0.308938, -0.907642, -0.702986), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.R": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.L": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.L": {"rot": Quaternion(0.532064, 0.489396, 0.521305, 0.453475), "pos": Vector3(-0.370867, -0.504204, -0.514309), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(0.282713, 0.832866, 0.144113, 0.453475), "pos": Vector3(-0.198685, -0.744299, -0.250641), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.592666, 0.048877, 0.123235, 0.794463), "pos": Vector3(-0.000000, 0.198955, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.000000, -0.001799, -0.000000, 0.999998), "pos": Vector3(0.000000, 0.268929, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.R": {"rot": Quaternion(0.601685, -0.039347, -0.093893, 0.792219), "pos": Vector3(-0.000000, 0.198956, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.000000, 0.001807, 0.000000, 0.999998), "pos": Vector3(-0.000000, 0.268929, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.L": {"rot": Quaternion(0.001466, -0.099790, 0.069212, 0.992597), "pos": Vector3(-0.956245, 0.294637, -0.636887), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.001466, 0.099790, 0.069212, 0.992597), "pos": Vector3(0.950368, -0.295046, -0.636422), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine": {"rot": Quaternion(0.902278, -0.000000, -0.000000, 0.431156), "pos": Vector3(-0.000000, 0.056545, 0.924846), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.001": {"rot": Quaternion(0.016792, 0.000013, 0.002728, 0.999855), "pos": Vector3(-0.000000, 0.161688, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.002": {"rot": Quaternion(0.090217, -0.000124, 0.002725, 0.995918), "pos": Vector3(0.000000, 0.146198, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.003": {"rot": Quaternion(0.083859, -0.000014, 0.002002, 0.996476), "pos": Vector3(-0.000000, 0.133355, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.004": {"rot": Quaternion(0.417840, 0.000643, 0.001506, 0.908519), "pos": Vector3(-0.000000, 0.109956, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.005": {"rot": Quaternion(-0.029295, -0.000000, -0.000000, 0.999571), "pos": Vector3(0.000000, 0.083561, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.006": {"rot": Quaternion(-0.072979, 0.000000, -0.000000, 0.997333), "pos": Vector3(-0.000000, 0.090111, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.B": {"rot": Quaternion(0.039050, 0.010445, 0.069057, 0.996793), "pos": Vector3(0.323595, 0.912612, -0.702648), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(0.039050, 0.010445, 0.069057, 0.996793), "pos": Vector3(0.324956, 0.910792, -0.703142), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.989008, -0.101546, -0.062735, -0.087271), "pos": Vector3(0.427075, -0.628832, -0.858461), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.R": {"rot": Quaternion(0.989606, 0.073291, -0.073511, -0.099520), "pos": Vector3(0.201267, -0.625333, -0.826879), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(0.818287, 0.419460, -0.289958, 0.265301), "pos": Vector3(0.079649, 0.075817, 0.019652), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.000000, 0.000561, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.198956, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.743305, -0.501249, 0.364755, 0.251399), "pos": Vector3(-0.079649, 0.075817, 0.019652), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.000000, -0.000560, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.198956, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.064445, 0.708184, 0.170903, 0.681993), "pos": Vector3(0.000930, -0.001006, 0.013027), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064445, -0.708184, -0.170903, 0.681993), "pos": Vector3(-0.000930, -0.001006, 0.013027), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.195796, 0.007834, -0.028816, 0.980190), "pos": Vector3(-0.000000, 0.081411, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.195796, -0.007834, 0.028816, 0.980190), "pos": Vector3(-0.000000, 0.081412, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.057633, -0.019001, -0.019288, 0.997971), "pos": Vector3(-0.000000, 0.029504, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.057633, 0.019001, 0.019288, 0.997971), "pos": Vector3(-0.000000, 0.029504, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.L": {"rot": Quaternion(0.000002, 0.982578, -0.185851, 0.000050), "pos": Vector3(-0.000000, 0.103644, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.R": {"rot": Quaternion(-0.000022, 0.982578, -0.185850, 0.000055), "pos": Vector3(0.000000, 0.103644, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue": {"rot": Quaternion(0.938139, -0.050913, 0.047811, 0.339143), "pos": Vector3(0.322172, 0.193244, 1.110762), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185166, 0.000000, 0.000000, 0.982707), "pos": Vector3(-0.000000, 0.019861, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360012, 0.000000, -0.000000, 0.932948), "pos": Vector3(-0.000000, 0.026375, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.061504, 0.484944, 0.869503, -0.070791), "pos": Vector3(0.132790, 0.213997, -0.022851), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.000000, 0.000831, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.132381, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.083771, -0.090107, 0.979196, 0.161363), "pos": Vector3(-0.132790, 0.213997, -0.022851), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000000, -0.000831, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.132381, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035072, 0.122047, 0.981821), "pos": Vector3(-0.000000, 0.050634, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.086541, 0.004764, 0.307569, 0.947570), "pos": Vector3(-0.302612, -0.773136, -0.670521), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035072, -0.122047, 0.981821), "pos": Vector3(-0.000000, 0.050634, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(-0.078411, -0.033567, -0.176485, 0.980601), "pos": Vector3(-0.314644, -0.751372, -0.662748), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"butt.l": {"rot": Quaternion(-0.044004, -0.732722, -0.116885, 0.668969), "pos": Vector3(0.203544, 0.393544, 0.730981), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"butt.r": {"rot": Quaternion(0.042355, -0.729370, -0.211512, 0.649221), "pos": Vector3(0.396273, 0.422104, 0.567654), "scale": Vector3(1.000000, 1.000000, 1.000000)},
}

## Engajamento visual (Fidelidade V30, agente blow-engagement, 951a489):
## a peça NÃO entrava na boca no jogo. Baseline medida no palco (951a489,
## sonda scratch/blow-engagement/probe_blow_engagement.gd, t=0 engajamento
## máximo): ponta da malha (glande) 126,9 mm ANTES do plano dos lábios +
## 129,1 mm lateral; o tip_d de 98,5 mm do D-N2/BV-01 era o osso Bone.001
## (meio da haste — não a glande); o eixo da peça errava o centro da boca
## por 79,5 mm; a boca abria 128,3 mm ao redor do vazio. A peça estava
## 211,0 mm fora do lugar — sobretudo 192,0 mm BAIXA demais (e 81,2 mm
## para trás). CORREÇÃO (root do PENIS_BASE_POSE, abaixo): a peça inteira
## é reposicionada pelo delta medido no palco, de modo que a glande fique
## 40 mm DENTRO do plano dos lábios no engajamento máximo (mesh_ax =
## -40 mm): abaixo do gatilho de engasgo de 56 mm (V-VAL-16, cavidade
## oral 56-72 mm) e igual ao ponto de retração do engasgo; com o vaivém
## relativo de ~24 mm a glande fica ~30 mm dentro na retirada — a ponta
## nunca sai da boca, como no V30 ato 3. O delta também aproxima a base
## da peça da pelve dele (280,6 mm → ~111 mm); o restante do
## descolamento é trabalho de postura/anatomia, não deste fix. O _mount
## é identidade, então delta_mount = delta_world.
## ATENÇÃO — fator de escala do rest: a pose da "root" NÃO move a peça
## 1:1 no mundo. O rest do osso root no GLB da peça escala a pose por
## 0.4158 (medido em ec71465: o delta de pose de 201,4 mm moveu a peça
## só 83,8 mm no mundo, 0.4158 em cada componente; a peça não mudou em
## 951a489, então o fator vale aqui). Por isso o delta de mundo é dividido
## por 0.4158 antes de somar na "root". Delta medido (mundo/mount):
## Vector3(-0.032761, -0.191956, -0.081201) (211,0 mm); delta em pose:
## Vector3(-0.078791, -0.461655, -0.195288) (507,3 mm em pose).
## (O fix anterior, em ec71465, usava delta de 201,4 mm — o bind v3
## (951a489) moveu a boca 39 mm para trás e o alvo mudou; a estrutura
## do fix é a mesma, os números foram re-medidos.)
## Vaivém RELATIVO boca↔peça: o BODY_TABLE é o movimento ABSOLUTO da
## cabeça no source (a boca viaja ~120 mm), mas no source a peça também
## empurra 99 mm em fase (THRUST_MM) — o relativo boca↔ponta é só ~24 mm
## (boca desliza ~21 mm no V30 ato 3, medida nos frames; ±12 mm do
## ORAL_STROKE do runtime). Com a peça estática no palco, o balanço
## inteiro da cabeça vira viagem relativa: a boca saía da haste a cada
## ciclo e a ponta sairia na retirada mesmo com a peça reposicionada.
## CORREÇÃO (sample(), abaixo): a cadeia da coluna no BODY_TABLE é
## escalada por HEAD_TRAVEL_SCALE em torno do valor ENGATADO (índice 0
## da tabela) — o engajamento máximo não muda (é onde a peça foi
## alinhada). Com as tabelas NOVAS do re-pose o balanço já é o reduzido
## (0,335) e, medido no palco, a escala NÃO move a boca (lip_c,
## lateral e ponta idênticos sob 0,2 e 1,0): só o aceno da cabeça muda
## (spine.006 25,8 deg a 1,0; 5,2 deg a 0,2). HEAD_TRAVEL_SCALE 1.0
## mantém o bob visível do V30; 0,2 deixaria a cabeça quase parada.
## Só a coluna (.002/.003/.004/.006) é escalada; peito/mãos/braços
## mantêm o gesto cheio. Ver BLOW_REPOSE_PUSH_REPORT.md.
const HEAD_TRAVEL_SCALE := 1.0
## Rosto para cima (Lucas 2026-12-16): pitch extra em radianos,
## negativo levanta o rosto (medido no palco: olho sobe e a face
## gira p/ a camera/masculino). Total -0,50 rad (~29deg).
const HEAD_UP_PITCH_NECK := -0.20
const HEAD_UP_PITCH_HEAD := -0.30
const SPINE_SCALE_BONES: Array[String] = [
	"DEF-spine.002", "DEF-spine.003", "DEF-spine.004", "DEF-spine.006"]

## Peca (penis_hibana.glb): postura base do esqueleto da peca
## (15 ossos, locais no espaco do esqueleto, medidos no hibana_blow.blend, frame
## base 660). O no do modelo fica na identidade — a peca e posada
## como um personagem (captura a dobra da haste, que um transform
## rigido do no nao captura).
const PENIS_BASE_POSE := {
	"Bone": {"rot": Quaternion(-0.053370, 0.481192, 0.872038, -0.071806), "pos": Vector3(-0.016787, 0.012599, -0.012822), "scale": Vector3(1.320043, 1.125270, 1.248524)},
	"Bone.001": {"rot": Quaternion(0.093087, -0.016255, 0.040597, 0.994697), "pos": Vector3(0.008915, 0.147252, -0.005942), "scale": Vector3(1.148129, 1.312626, 1.148244)},
	"Bone.002": {"rot": Quaternion(0.224459, -0.048562, -0.031997, 0.972747), "pos": Vector3(0.006540, 0.130573, 0.007187), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-Bone": {"rot": Quaternion(-0.069918, 0.505749, 0.858662, -0.045037), "pos": Vector3(-0.016787, 0.012599, -0.012822), "scale": Vector3(1.340944, 1.090466, 1.268672)},
	"DEF-Bone.001": {"rot": Quaternion(0.115622, -0.010567, 0.089654, 0.989182), "pos": Vector3(-0.004612, 0.138138, -0.008526), "scale": Vector3(1.177541, 1.229729, 1.190493)},
	"DEF-Bone.002": {"rot": Quaternion(0.198482, -0.033837, -0.047872, 0.978350), "pos": Vector3(0.000055, 0.135224, 0.000000), "scale": Vector3(0.956016, 1.100826, 0.957067)},
	"ORG-Bone": {"rot": Quaternion(-0.069918, 0.505749, 0.858662, -0.045037), "pos": Vector3(-0.016787, 0.012599, -0.012822), "scale": Vector3(1.340944, 1.090466, 1.268672)},
	"ORG-Bone.001": {"rot": Quaternion(0.115622, -0.010567, 0.089654, 0.989182), "pos": Vector3(-0.004612, 0.138139, -0.008526), "scale": Vector3(1.177541, 1.229729, 1.190493)},
	"ORG-Bone.002": {"rot": Quaternion(0.198482, -0.033837, -0.047872, 0.978350), "pos": Vector3(0.000055, 0.135224, 0.000000), "scale": Vector3(0.956016, 1.100826, 0.957067)},
	"balls.bone": {"rot": Quaternion(0.998003, 0.000414, -0.001969, -0.063127), "pos": Vector3(0.000080, 0.007671, -0.065414), "scale": Vector3(1.000000, 1.000707, 1.000011)},
	"root": {"rot": Quaternion(-0.503235, 0.490012, 0.297768, 0.646512), "pos": Vector3(0.845645, 1.139799, -1.254270), "scale": Vector3(1.884980, 1.748856, 1.749199)},
	"tweak_Bone": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.001": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.002": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.003": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.138604, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
}


func penis_base_pose() -> Dictionary:
	return PENIS_BASE_POSE


func male_base_pose() -> Dictionary:
	return MALE_BASE_POSE


func apply_to_character(model: Node3D) -> void:
	if model == null:
		return
	model.position = Vector3.ZERO
	model.rotation = Vector3.ZERO
	model.scale = Vector3.ONE


## Frame de Blender correspondente a `seconds` dentro do foco.
func frame_for_time(seconds: float) -> float:
	return FOCUS_START_FRAME + seconds * FPS


## A partir de 694 o corpo congela; só o fluido anima.
func is_frozen(frame: float) -> bool:
	return frame >= FROZEN_FROM_FRAME


## A ejaculação (`cum.001`) começa em 722.
func is_ejaculating(frame: float) -> bool:
	return frame >= FLUID_START_FRAME


## Frame efetivo de cada canal (congela no fim da sua ação).
func _penis_frame(frame: float) -> float:
	return clampf(frame, FOCUS_START_FRAME, ACTION_END_PENIS_FRAME)


func _mouth_frame(frame: float) -> float:
	return clampf(frame, FOCUS_START_FRAME, ACTION_END_CHARACTER_FRAME)


## Fase do vaivém (0..1): 0 em f635 (retirado), 0,5 em f670 (introduzido).
func stroke_phase(frame: float) -> float:
	return fposmod(_penis_frame(frame) - 635.0, STROKE_PERIOD_FRAMES) / STROKE_PERIOD_FRAMES


## Fração de abertura da boca (0 = mais fechada, 1 = mais aberta).
## A boca acompanha o vaivém: mais aberta na introdução (f670), mais
## fechada na retirada (f635).
func jaw_fraction(frame: float) -> float:
	var phase := fposmod(_mouth_frame(frame) - 635.0, STROKE_PERIOD_FRAMES) / STROKE_PERIOD_FRAMES
	return 0.5 * (1.0 - cos(TAU * phase))


## Fase do loop com warp de desaceleração (0..1 dentro do ciclo atual).
## Ciclos 16/18/20 frames (f630→f646→f664→f684): os dois primeiros
## uniformes; o último com ease cúbico p(u) = (10/9)u + (7/9)u² −
## (8/9)u³, C1 com o ciclo 2 em f664 e taxa → 0 em f684. A fase é
## contínua nos três encontros (1,0 → 0 no wrap) e a posição amostrada
## em f684 é a da tabela em fase 1,0 = índice 0 (engajada), igual à
## segurada — sem salto na parada. Antes de f630, 0 (engajada); depois
## de f684, 0 (a cabeça segura; engagement/lip retornam 1,0 direto).
## A junção f646 tem degrau de taxa (1/16 → 1/18, −11%): medido, sem
## tranco visível (ver relatório da desaceleração).
func _loop_phase(frame: float) -> float:
	if frame < BODY_START_FRAME:
		return 0.0
	if frame < DECEL_CYCLE_1_END:
		return (frame - BODY_START_FRAME) / DECEL_CYCLE_1_FRAMES
	if frame < DECEL_CYCLE_2_END:
		return (frame - DECEL_CYCLE_1_END) / LOOP_PERIOD_FRAMES
	if frame < HEAD_STOP_FRAME:
		var u := (frame - DECEL_CYCLE_2_END) / DECEL_CYCLE_3_FRAMES
		return (10.0 / 9.0) * u + (7.0 / 9.0) * u * u - (8.0 / 9.0) * u * u * u
	return 0.0


## Fração de abertura da boca NO LOOP (0..1): 0 no início do ciclo,
## 1 no meio. O relógio é _loop_phase() (ciclos 16/18/20 frames com
## ease cúbico no último — ver DECEL_*): a boca e a cabeça usam a
## mesma fase, então não dessincronizam na desaceleração. (O período
## uniforme antigo era LOOP_PERIOD_FRAMES, 18 frames no jogo — 24 no
## source; o loop do corpo (sample) exige este ciclo: jaw_fraction
## tem período de 70 frames no source — no loop ela só chegaria a
## 0,567 e saltaria no wrap, então a boca nunca abriria ao tamanho da
## peça e daria um tranco a cada ciclo.) loop_fraction() é o relógio
## bruto do ciclo; o drive da boca (mandíbula + lábios + queixo) usa
## lip_fraction() (engajamento + sucção), não este valor direto.
func loop_fraction(frame: float) -> float:
	return 0.5 * (1.0 - cos(TAU * _loop_phase(frame)))


## Engajamento cabeça↔peça (0..1): 1 no mergulho (meio do loop — a
## cabeça mais à frente, tabela índice 6, DEF-spine.006 no rotX mínimo;
## em f638 no ciclo 1), 0 nas pontas do ciclo (cabeça recuada). É
## loop_fraction(): a peça é estática no palco e a cabeça se move ao
## redor dela — a introdução é o mergulho da cabeça. A "proximidade à
## ponta" medida antes usava o Bone.001, que é o meio da haste, não a
## glande — não mede engajamento (o centroide dos lábios no palco é
## função só de lip_frac: os ossos dos lábios não acompanham o
## movimento da cabeça no esqueleto re-parentado — observação para a
## frente do GLB; o lip_gap, medida relativa, não é afetado). Depois
## da parada (HEAD_STOP_FRAME) a cabeça segura a posição engajada: 1.
func engagement_fraction(frame: float) -> float:
	if frame >= HEAD_STOP_FRAME:
		return 1.0
	return loop_fraction(frame)


## Fração do drive labial (0..1): segue o ENGAGEMENT (= loop_fraction,
## pico no mergulho — ver engagement_fraction()). Na retirada (segunda
## metade do loop, a cabeça se afastando) a boca segue a peça para fora
## (sucção, V24): segura SUCTION_HOLD da abertura no meio da retirada
## em vez de fechar junto com o engajamento — o lábio fica 0,85 no meio
## da retirada (engajamento 0,5) contra 0,5 sem a sucção. Contínua no
## meio do loop (1 nos dois lados) e no wrap (0 nos dois). No último
## ciclo, depois do mergulho final o lábio amolece até a parada (1,0)
## em vez de fechar no fim do ciclo — sem salto em f684. Depois da
## parada, 1 (boca segurada aberta ao redor da peça, como no source).
func lip_fraction(frame: float) -> float:
	# Vaivem: abre no mergulho, succao segura na retirada.
	# Nao trava em 1. O anel na malha (palco) impede o furo fechar
	# dentro da haste; a fracao continua o deslizamento.
	if frame >= HEAD_STOP_FRAME:
		return 1.0
	var phase := _loop_phase(frame)
	var l := engagement_fraction(frame)
	if phase > 0.5:
		l = clampf(l + SUCTION_HOLD * sin(TAU * (phase - 0.5)), 0.0, 1.0)
	if frame >= DECEL_CYCLE_2_END and phase > 0.5:
		var u := (phase - 0.5) / 0.5
		var s := u * u * (3.0 - 2.0 * u)
		l = clampf(l + (1.0 - l) * s, 0.0, 1.0)
	return l


## Fração de fechamento das pálpebras (0..1): 0 = aberta (baseline),
## 1 = fechada. V30 ato 3: fecha no mergulho (t=53) e abre na
## retirada; semicerrada na parada (t=55, olhos visíveis mas não
## arregalados). Chaveada por engajamento: o último ciclo (f664–684,
## o mergulho que leva à parada) fecha mais que os dois primeiros.
func lid_close_fraction(frame: float) -> float:
	if frame < BODY_START_FRAME or frame >= HEAD_STOP_FRAME:
		return LID_CLOSE_HELD
	var e := engagement_fraction(frame)
	if frame >= DECEL_CYCLE_2_END:
		return clampf(LID_CLOSE_MIN + 0.85 * e, 0.0, 1.0)
	return clampf(LID_CLOSE_MIN + 0.55 * e, 0.0, 1.0)


## Abertura do maxilar em graus, acima da linha de base fechada
## (faixa medida: ~10°).
func jaw_angle_deg(frame: float) -> float:
	return JAW_OPEN_DEG * jaw_fraction(frame)


## Balanço da haste em graus (faixa medida: ~6°), em fase com o vaivém.
func shaft_swing_deg(frame: float) -> float:
	return SHAFT_SWING_DEG * 0.5 * (1.0 - cos(TAU * stroke_phase(frame)))


## Abertura real da boca (vão interno dos lábios, LBS, mm): -4,0
## fechada (lábios sobrepostos) → 70,0 aberta (diâmetro da haste da
## peça no jogo), seguindo lip_fraction() (engajamento + sucção na
## retirada; 1 no mergulho e na parada, 0 nas pontas do ciclo).
## (Os 28,3/35,3/30,5 mm antigos eram a extensão vertical EXTERNA dos
## lábios, não o vão interno — não usar como abertura.)
func lip_gap_mm(frame: float) -> float:
	return LIP_APERTURE_CLOSED_MM + (LIP_APERTURE_OPEN_MM - LIP_APERTURE_CLOSED_MM) * lip_fraction(frame)


## Deslocamento da ponta da peça em mm ao longo do vaivém (0 → 99).
func thrust_mm(frame: float) -> float:
	return THRUST_MM * 0.5 * (1.0 - cos(TAU * stroke_phase(frame)))


## Abertura da boca na escala `oral_gape` do jogo: 0,62 (fechada,
## mínimo engajado) a 1,0 (aberta). Segue lip_fraction() (engajamento
## + sucção), como o drive labial — não jaw_fraction() (a mandíbula
## de 70 frames do source não cabe no loop do jogo).
func mouth_gape(frame: float) -> float:
	return ORAL_GAPE_MIN + (1.0 - ORAL_GAPE_MIN) * lip_fraction(frame)


## Quantidade de fluido (0..1): zero antes de 722, cresce até 775.
## No source o fluido é o Grease Pencil `cum.001`; o visual no jogo
## pertence ao trabalho de fluido — a pose só define o estado.
## Rampa única e contínua (um evento crescente, V30-C10).
func fluid_amount(frame: float) -> float:
	if frame < FLUID_START_FRAME:
		return 0.0
	return smoothstep(0.0, 1.0, clampf((frame - FLUID_START_FRAME) / float(FLUID_END_FRAME - FLUID_START_FRAME), 0.0, 1.0))


## O evento de fluido (V30-C10): um só, crescente, f722–775.
func fluid_event() -> Dictionary:
	return {"start": FLUID_START_FRAME, "end": FLUID_END_FRAME}


## Âncora do depósito no `.blend` (coords Godot) e centro da rotação
## de 180° (fluid_flip_y): calibrada no palco para que o ponto mais
## alto do depósito (topo da parte 3, `fluid_blow.json`) caia no
## centroide labial medido (0,492, 0,548, −0,566) — ver o cálculo em
## BLOW_VISUAL_FIX4_REPORT.md. NÃO é a origem do DEF-jaw no `.blend`
## (−0,1501, 0,4097, −0,0227): o desenho foi feito com a personagem
## de frente para +Z e o palco a põe de frente para −Z, então a
## âncora bruta deixa o depósito 191 mm atrás da boca, sobre o peito.
## O palco ancora no DEF-jaw (que só roda — global congelado medido
## 0,00 mm em todos os t, por isso o offset único vale o evento todo;
## a cabeça está parada durante f722–775).
func fluid_anchor_blend() -> Vector3:
	return Vector3(-0.057, 0.391, 0.044)


func fluid_anchor_bones() -> Array:
	return ["DEF-jaw"]


## O desenho do fluido foi feito com a personagem de frente para +Z
## (`.blend`); o palco a põe de frente para −Z — sem a rotação o
## depósito cai atrás da boca (espelhado frente-trás). O renderer
## gira os pontos assados 180° em Y ao redor da âncora antes de
## transladar; com isso as partes 1/3 caem na boca e o fio (partes
## 0/2) desce ao longo da haste, como no V30 t=55.
func fluid_flip_y() -> bool:
	return true


## Zona do fluido: oral (o fio desce da boca pela peça).
func primary_zone() -> String:
	return "oral"


## Cor alvo do fluido: branco opaco, como o desenho do amplected.
func fluid_color() -> Color:
	return Color(1.0, 1.0, 1.0, 1.0)


func fluid_gloss() -> float:
	return FLUID_GLOSS


## Gozar dentro (oral): o fluido entra na boca, fica dentro como
## estado do loop e depois escorre/goteja por gravidade.
func inside_oral_leak_rate() -> float:
	return INSIDE_LEAK_RATE


func inside_oral_drip_rate() -> float:
	return INSIDE_DRIP_RATE


func pool_grow_rate() -> float:
	return POOL_GROW_RATE


## Canais de corpo do blow (tabela amostrada, nao cosseno): o corpo nao
## e senoidal na fase do vaivem de 70 frames (nenhum periodo unico
## ajusta; pior residuo relativo ~1,0 em todos os periodos 18-70).
## E um gesto keyframed irregular (mao ~20 frames, peito ~25 frames),
## um tiro de f630 a f693 e depois congelado. Offsets no quadro delta
## (rot YXZ em radianos, pos em metros) nos frames 630..694 passo 2,
## interpolados linearmente por frame em sample().
const BODY_START_FRAME := 630.0
const BODY_STEP_FRAMES := 2.0
const BODY_BASE_FRAME := 660.0
const BODY_FRAMES := 33
const BODY_TABLE := {
	"DEF-breast.L": {"rot": [Vector3(0.000070, 0.000110, -0.000190), Vector3(0.000070, 0.000100, -0.000160), Vector3(0.000050, 0.000070, -0.000090), Vector3(-0.000000, 0.000000, 0.000000), Vector3(-0.000060, -0.000080, 0.000070), Vector3(-0.000110, -0.000140, 0.000110), Vector3(-0.000120, -0.000170, 0.000130), Vector3(-0.000110, -0.000140, 0.000110), Vector3(-0.000060, -0.000080, 0.000070), Vector3(-0.000000, 0.000000, 0.000000), Vector3(0.000050, 0.000070, -0.000090), Vector3(0.000070, 0.000100, -0.000160), Vector3(0.000070, 0.000110, -0.000190), Vector3(0.000070, 0.000100, -0.000160), Vector3(0.000050, 0.000070, -0.000090), Vector3(-0.000000, 0.000000, -0.000000), Vector3(-0.000060, -0.000080, 0.000070), Vector3(-0.000110, -0.000140, 0.000110), Vector3(-0.000120, -0.000170, 0.000130), Vector3(-0.000110, -0.000140, 0.000110), Vector3(-0.000060, -0.000080, 0.000070), Vector3(-0.000000, 0.000000, -0.000000), Vector3(0.000050, 0.000070, -0.000090), Vector3(0.000070, 0.000100, -0.000160), Vector3(0.000070, 0.000110, -0.000190), Vector3(0.000070, 0.000100, -0.000180), Vector3(0.000070, 0.000100, -0.000170), Vector3(0.000070, 0.000090, -0.000140), Vector3(0.000060, 0.000080, -0.000120), Vector3(0.000060, 0.000070, -0.000110), Vector3(0.000050, 0.000060, -0.000100), Vector3(0.000050, 0.000060, -0.000100), Vector3(0.000050, 0.000060, -0.000100)], "pos": [Vector3(-0.000000, 0.000000, -0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(0.000000, -0.000000, 0.000000), Vector3(0.000000, 0.000000, 0.000000), Vector3(-0.000000, 0.000000, -0.000000), Vector3(-0.000000, -0.000000, -0.000000), Vector3(0.000000, -0.000000, -0.000000), Vector3(0.000000, 0.000000, 0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(-0.000000, 0.000000, -0.000000), Vector3(-0.000000, 0.000000, -0.000000), Vector3(0.000000, -0.000000, 0.000000), Vector3(-0.000000, 0.000000, -0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(0.000000, -0.000000, 0.000000), Vector3(0.000000, 0.000000, 0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(0.000000, 0.000000, -0.000000), Vector3(0.000000, 0.000000, -0.000000), Vector3(0.000000, -0.000000, 0.000000), Vector3(0.000000, 0.000000, 0.000000), Vector3(0.000000, -0.000000, -0.000000), Vector3(0.000000, -0.000000, 0.000000), Vector3(0.000000, -0.000000, 0.000000), Vector3(-0.000000, 0.000000, -0.000000), Vector3(-0.000000, 0.000000, -0.000000), Vector3(0.000000, 0.000000, 0.000000), Vector3(0.000000, -0.000000, 0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(-0.000000, 0.000000, -0.000000), Vector3(0.000000, -0.000000, 0.000000), Vector3(-0.000000, 0.000000, -0.000000), Vector3(-0.000000, 0.000000, -0.000000)]},
	"DEF-breast.R": {"rot": [Vector3(0.000060, 0.000100, -0.000310), Vector3(0.000060, 0.000090, -0.000260), Vector3(0.000050, 0.000060, -0.000140), Vector3(0.000000, 0.000000, 0.000000), Vector3(-0.000080, -0.000070, 0.000120), Vector3(-0.000150, -0.000130, 0.000210), Vector3(-0.000180, -0.000160, 0.000240), Vector3(-0.000150, -0.000130, 0.000210), Vector3(-0.000080, -0.000070, 0.000120), Vector3(0.000000, 0.000000, 0.000000), Vector3(0.000050, 0.000060, -0.000140), Vector3(0.000060, 0.000090, -0.000260), Vector3(0.000060, 0.000100, -0.000310), Vector3(0.000060, 0.000090, -0.000260), Vector3(0.000050, 0.000060, -0.000140), Vector3(0.000000, -0.000000, -0.000000), Vector3(-0.000080, -0.000070, 0.000120), Vector3(-0.000150, -0.000130, 0.000200), Vector3(-0.000180, -0.000160, 0.000230), Vector3(-0.000150, -0.000130, 0.000200), Vector3(-0.000080, -0.000070, 0.000120), Vector3(0.000000, -0.000000, -0.000000), Vector3(0.000050, 0.000060, -0.000140), Vector3(0.000060, 0.000090, -0.000260), Vector3(0.000060, 0.000100, -0.000310), Vector3(0.000060, 0.000090, -0.000290), Vector3(0.000060, 0.000090, -0.000270), Vector3(0.000060, 0.000080, -0.000230), Vector3(0.000060, 0.000070, -0.000190), Vector3(0.000050, 0.000060, -0.000170), Vector3(0.000050, 0.000050, -0.000160), Vector3(0.000050, 0.000050, -0.000160), Vector3(0.000050, 0.000050, -0.000160)], "pos": [Vector3(-0.000000, 0.000000, 0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(0.000000, -0.000000, -0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(-0.000000, -0.000000, 0.000000), Vector3(0.000000, 0.000000, 0.000000), Vector3(-0.000000, -0.000000, -0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(0.000000, 0.000000, -0.000000), Vector3(0.000000, 0.000000, -0.000000), Vector3(-0.000000, 0.000000, -0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(0.000000, -0.000000, 0.000000), Vector3(0.000000, -0.000000, -0.000000), Vector3(0.000000, 0.000000, 0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(-0.000000, -0.000000, -0.000000), Vector3(0.000000, -0.000000, 0.000000), Vector3(0.000000, 0.000000, 0.000000), Vector3(0.000000, 0.000000, -0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(-0.000000, -0.000000, 0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(-0.000000, -0.000000, 0.000000), Vector3(-0.000000, 0.000000, -0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(-0.000000, 0.000000, -0.000000), Vector3(-0.000000, -0.000000, 0.000000), Vector3(-0.000000, -0.000000, 0.000000)]},
	"DEF-forearm.L": {"rot": [Vector3(-0.114650, 0.005450, 0.018010), Vector3(-0.096460, 0.004840, 0.015050), Vector3(-0.053310, 0.002990, 0.008190), Vector3(-0.001270, 0.000060, 0.000160), Vector3(0.046490, -0.003260, -0.007010), Vector3(0.080620, -0.005990, -0.012040), Vector3(0.093960, -0.007140, -0.013990), Vector3(0.080620, -0.005990, -0.012040), Vector3(0.046490, -0.003260, -0.007010), Vector3(-0.001270, 0.000060, 0.000160), Vector3(-0.053310, 0.002990, 0.008190), Vector3(-0.096460, 0.004840, 0.015050), Vector3(-0.114650, 0.005450, 0.018010), Vector3(-0.096240, 0.004830, 0.015020), Vector3(-0.052600, 0.002970, 0.008090), Vector3(0.000000, -0.000000, 0.000000), Vector3(0.048250, -0.003370, -0.007210), Vector3(0.082700, -0.006120, -0.012270), Vector3(0.096160, -0.007280, -0.014230), Vector3(0.082700, -0.006120, -0.012270), Vector3(0.048250, -0.003370, -0.007210), Vector3(0.000000, -0.000000, 0.000000), Vector3(-0.052600, 0.002970, 0.008090), Vector3(-0.096240, 0.004830, 0.015020), Vector3(-0.114650, 0.005450, 0.018010), Vector3(-0.112120, 0.005380, 0.017620), Vector3(-0.105560, 0.005190, 0.016600), Vector3(-0.096500, 0.004910, 0.015200), Vector3(-0.086440, 0.004570, 0.013670), Vector3(-0.076870, 0.004230, 0.012240), Vector3(-0.069620, 0.003950, 0.011170), Vector3(-0.065130, 0.003780, 0.010510), Vector3(-0.065130, 0.003780, 0.010510)], "pos": [Vector3(-0.000020, -0.000030, 0.000000), Vector3(-0.000020, -0.000030, 0.000000), Vector3(-0.000010, -0.000020, 0.000000), Vector3(-0.000000, -0.000000, -0.000000), Vector3(0.000010, 0.000020, -0.000000), Vector3(0.000020, 0.000030, -0.000000), Vector3(0.000030, 0.000040, -0.000000), Vector3(0.000020, 0.000030, -0.000000), Vector3(0.000010, 0.000020, -0.000000), Vector3(-0.000000, -0.000000, 0.000000), Vector3(-0.000010, -0.000020, 0.000000), Vector3(-0.000020, -0.000030, 0.000000), Vector3(-0.000020, -0.000030, 0.000000), Vector3(-0.000020, -0.000030, 0.000000), Vector3(-0.000010, -0.000020, 0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(0.000010, 0.000020, -0.000000), Vector3(0.000020, 0.000030, -0.000000), Vector3(0.000030, 0.000040, -0.000000), Vector3(0.000030, 0.000030, -0.000000), Vector3(0.000010, 0.000020, -0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(-0.000010, -0.000020, 0.000000), Vector3(-0.000020, -0.000030, 0.000000), Vector3(-0.000020, -0.000030, 0.000000), Vector3(-0.000020, -0.000030, 0.000000), Vector3(-0.000020, -0.000030, 0.000000), Vector3(-0.000010, -0.000030, -0.000000), Vector3(-0.000010, -0.000030, -0.000000), Vector3(-0.000000, -0.000030, -0.000000), Vector3(0.000010, -0.000020, -0.000000), Vector3(0.000010, -0.000020, -0.000000), Vector3(0.000010, -0.000020, -0.000000)]},
	"DEF-forearm.L.001": {"rot": [Vector3(0.000870, -0.000080, 0.007840), Vector3(0.000570, -0.000190, 0.006520), Vector3(0.000100, -0.000270, 0.003460), Vector3(-0.000000, -0.000010, -0.000130), Vector3(0.000330, 0.000550, -0.003320), Vector3(0.000800, 0.001120, -0.005530), Vector3(0.001030, 0.001380, -0.006400), Vector3(0.000800, 0.001120, -0.005530), Vector3(0.000330, 0.000550, -0.003320), Vector3(-0.000000, -0.000010, -0.000130), Vector3(0.000100, -0.000270, 0.003460), Vector3(0.000570, -0.000190, 0.006520), Vector3(0.000870, -0.000080, 0.007840), Vector3(0.000570, -0.000200, 0.006540), Vector3(0.000100, -0.000270, 0.003530), Vector3(-0.000000, -0.000000, -0.000000), Vector3(0.000350, 0.000580, -0.003120), Vector3(0.000830, 0.001160, -0.005280), Vector3(0.001070, 0.001420, -0.006120), Vector3(0.000830, 0.001160, -0.005280), Vector3(0.000350, 0.000580, -0.003120), Vector3(-0.000000, 0.000000, -0.000000), Vector3(0.000100, -0.000270, 0.003530), Vector3(0.000570, -0.000200, 0.006540), Vector3(0.000870, -0.000080, 0.007840), Vector3(0.000830, -0.000100, 0.007840), Vector3(0.000710, -0.000140, 0.007840), Vector3(0.000570, -0.000180, 0.007840), Vector3(0.000430, -0.000220, 0.007850), Vector3(0.000310, -0.000240, 0.007870), Vector3(0.000230, -0.000250, 0.007940), Vector3(0.000190, -0.000250, 0.007960), Vector3(0.000190, -0.000250, 0.007960)], "pos": [Vector3(-0.000180, -0.002300, -0.000160), Vector3(-0.000150, -0.001910, -0.000140), Vector3(-0.000090, -0.001030, -0.000080), Vector3(-0.000000, -0.000020, -0.000000), Vector3(0.000080, 0.000820, 0.000060), Vector3(0.000140, 0.001380, 0.000110), Vector3(0.000170, 0.001580, 0.000120), Vector3(0.000140, 0.001380, 0.000110), Vector3(0.000080, 0.000820, 0.000060), Vector3(-0.000000, -0.000020, -0.000000), Vector3(-0.000090, -0.001030, -0.000080), Vector3(-0.000150, -0.001910, -0.000140), Vector3(-0.000180, -0.002300, -0.000160), Vector3(-0.000150, -0.001910, -0.000140), Vector3(-0.000090, -0.001010, -0.000070), Vector3(-0.000000, 0.000000, 0.000000), Vector3(0.000080, 0.000850, 0.000060), Vector3(0.000150, 0.001410, 0.000110), Vector3(0.000170, 0.001610, 0.000120), Vector3(0.000150, 0.001410, 0.000110), Vector3(0.000080, 0.000850, 0.000070), Vector3(-0.000000, 0.000000, 0.000000), Vector3(-0.000090, -0.001010, -0.000070), Vector3(-0.000150, -0.001910, -0.000140), Vector3(-0.000180, -0.002300, -0.000160), Vector3(-0.000170, -0.002250, -0.000160), Vector3(-0.000160, -0.002110, -0.000150), Vector3(-0.000150, -0.001920, -0.000140), Vector3(-0.000130, -0.001710, -0.000120), Vector3(-0.000120, -0.001510, -0.000110), Vector3(-0.000110, -0.001360, -0.000100), Vector3(-0.000100, -0.001270, -0.000090), Vector3(-0.000100, -0.001270, -0.000090)]},
	"DEF-forearm.R": {"rot": [Vector3(0.000100, -0.000000, -0.000060), Vector3(0.000080, -0.000000, -0.000050), Vector3(0.000050, -0.000000, -0.000020), Vector3(-0.000000, -0.000000, 0.000000), Vector3(-0.000050, -0.000000, 0.000030), Vector3(-0.000080, -0.000010, 0.000050), Vector3(-0.000100, -0.000010, 0.000050), Vector3(-0.000090, -0.000010, 0.000050), Vector3(-0.000050, -0.000000, 0.000030), Vector3(-0.000000, -0.000000, 0.000000), Vector3(0.000050, -0.000000, -0.000020), Vector3(0.000080, -0.000000, -0.000050), Vector3(0.000100, -0.000000, -0.000060), Vector3(0.000080, 0.000000, -0.000050), Vector3(0.000050, 0.000000, -0.000030), Vector3(0.000000, 0.000000, -0.000000), Vector3(-0.000050, 0.000000, 0.000020), Vector3(-0.000080, -0.000000, 0.000040), Vector3(-0.000100, -0.000000, 0.000050), Vector3(-0.000080, -0.000000, 0.000040), Vector3(-0.000050, 0.000000, 0.000020), Vector3(0.000000, 0.000000, 0.000000), Vector3(0.000050, 0.000000, -0.000030), Vector3(0.000080, -0.000000, -0.000050), Vector3(0.000100, -0.000000, -0.000060), Vector3(0.000100, 0.000000, -0.000060), Vector3(0.000090, 0.000010, -0.000070), Vector3(0.000090, 0.000020, -0.000080), Vector3(0.000090, 0.000030, -0.000090), Vector3(0.000090, 0.000030, -0.000110), Vector3(0.000080, 0.000040, -0.000120), Vector3(0.000080, 0.000050, -0.000120), Vector3(0.000080, 0.000050, -0.000120)], "pos": [Vector3(-0.000020, -0.000030, 0.000000), Vector3(-0.000010, -0.000020, 0.000000), Vector3(-0.000010, -0.000010, -0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(0.000010, 0.000010, -0.000000), Vector3(0.000010, 0.000020, 0.000000), Vector3(0.000010, 0.000030, 0.000000), Vector3(0.000010, 0.000020, 0.000000), Vector3(0.000010, 0.000010, 0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(-0.000010, -0.000010, -0.000000), Vector3(-0.000010, -0.000020, 0.000000), Vector3(-0.000020, -0.000030, 0.000000), Vector3(-0.000010, -0.000020, -0.000000), Vector3(-0.000010, -0.000010, -0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(0.000010, 0.000010, 0.000000), Vector3(0.000010, 0.000020, 0.000000), Vector3(0.000020, 0.000030, -0.000000), Vector3(0.000010, 0.000020, -0.000000), Vector3(0.000010, 0.000010, 0.000000), Vector3(-0.000000, 0.000000, -0.000000), Vector3(-0.000010, -0.000010, -0.000000), Vector3(-0.000010, -0.000020, -0.000000), Vector3(-0.000020, -0.000030, 0.000000), Vector3(-0.000020, -0.000030, 0.000000), Vector3(-0.000010, -0.000020, -0.000000), Vector3(-0.000010, -0.000020, 0.000000), Vector3(-0.000010, -0.000020, -0.000000), Vector3(-0.000000, -0.000020, 0.000000), Vector3(-0.000000, -0.000020, 0.000000), Vector3(0.000000, -0.000020, 0.000000), Vector3(0.000000, -0.000020, 0.000000)]},
	"DEF-hand.L": {"rot": [Vector3(0.024880, 0.045460, 0.029990), Vector3(0.021220, 0.038100, 0.025190), Vector3(0.012170, 0.020840, 0.013850), Vector3(0.000570, 0.000430, 0.000210), Vector3(-0.010790, -0.017760, -0.012260), Vector3(-0.019380, -0.030360, -0.021130), Vector3(-0.022800, -0.035210, -0.024580), Vector3(-0.019380, -0.030360, -0.021130), Vector3(-0.010790, -0.017760, -0.012260), Vector3(0.000580, 0.000440, 0.000210), Vector3(0.012170, 0.020840, 0.013850), Vector3(0.021220, 0.038100, 0.025190), Vector3(0.024880, 0.045460, 0.029990), Vector3(0.021130, 0.038020, 0.025160), Vector3(0.011870, 0.020580, 0.013730), Vector3(0.000000, 0.000000, 0.000000), Vector3(-0.011640, -0.018320, -0.012530), Vector3(-0.020440, -0.031000, -0.021440), Vector3(-0.023950, -0.035880, -0.024920), Vector3(-0.020440, -0.031000, -0.021440), Vector3(-0.011640, -0.018320, -0.012530), Vector3(0.000000, 0.000000, -0.000000), Vector3(0.011870, 0.020580, 0.013730), Vector3(0.021130, 0.038020, 0.025160), Vector3(0.024880, 0.045460, 0.029990), Vector3(0.024150, 0.044490, 0.029430), Vector3(0.022240, 0.041950, 0.027980), Vector3(0.019580, 0.038460, 0.025980), Vector3(0.016600, 0.034590, 0.023760), Vector3(0.013710, 0.030940, 0.021660), Vector3(0.011410, 0.028230, 0.020090), Vector3(0.010030, 0.026530, 0.019110), Vector3(0.010030, 0.026530, 0.019110)], "pos": [Vector3(0.000990, -0.001560, -0.000160), Vector3(0.000810, -0.001280, -0.000140), Vector3(0.000420, -0.000670, -0.000080), Vector3(0.000010, -0.000020, -0.000000), Vector3(-0.000310, 0.000500, 0.000060), Vector3(-0.000490, 0.000810, 0.000100), Vector3(-0.000550, 0.000930, 0.000120), Vector3(-0.000490, 0.000810, 0.000100), Vector3(-0.000310, 0.000500, 0.000060), Vector3(0.000010, -0.000020, -0.000000), Vector3(0.000420, -0.000670, -0.000080), Vector3(0.000810, -0.001280, -0.000140), Vector3(0.000990, -0.001560, -0.000160), Vector3(0.000810, -0.001280, -0.000140), Vector3(0.000410, -0.000660, -0.000080), Vector3(-0.000000, 0.000000, 0.000000), Vector3(-0.000310, 0.000520, 0.000060), Vector3(-0.000500, 0.000830, 0.000100), Vector3(-0.000560, 0.000950, 0.000120), Vector3(-0.000500, 0.000830, 0.000100), Vector3(-0.000320, 0.000520, 0.000060), Vector3(-0.000000, 0.000000, 0.000000), Vector3(0.000410, -0.000660, -0.000080), Vector3(0.000810, -0.001280, -0.000140), Vector3(0.000990, -0.001560, -0.000160), Vector3(0.000970, -0.001520, -0.000160), Vector3(0.000900, -0.001410, -0.000150), Vector3(0.000820, -0.001270, -0.000140), Vector3(0.000730, -0.001120, -0.000120), Vector3(0.000650, -0.000980, -0.000110), Vector3(0.000580, -0.000870, -0.000100), Vector3(0.000550, -0.000810, -0.000090), Vector3(0.000550, -0.000810, -0.000090)]},
	"DEF-hand.R": {"rot": [Vector3(-0.009320, 0.014730, 0.000330), Vector3(-0.007980, 0.012570, 0.000290), Vector3(-0.004630, 0.007170, 0.000190), Vector3(-0.000240, 0.000140, 0.000030), Vector3(0.004170, -0.006910, -0.000150), Vector3(0.007590, -0.012340, -0.000310), Vector3(0.008970, -0.014520, -0.000380), Vector3(0.007590, -0.012340, -0.000310), Vector3(0.004170, -0.006910, -0.000150), Vector3(-0.000240, 0.000140, 0.000030), Vector3(-0.004630, 0.007170, 0.000190), Vector3(-0.007980, 0.012570, 0.000290), Vector3(-0.009320, 0.014730, 0.000330), Vector3(-0.007950, 0.012550, 0.000290), Vector3(-0.004500, 0.007100, 0.000170), Vector3(0.000000, -0.000000, 0.000000), Vector3(0.004540, -0.007120, -0.000200), Vector3(0.008050, -0.012600, -0.000370), Vector3(0.009460, -0.014800, -0.000450), Vector3(0.008050, -0.012600, -0.000370), Vector3(0.004540, -0.007120, -0.000200), Vector3(0.000000, -0.000000, 0.000000), Vector3(-0.004500, 0.007100, 0.000170), Vector3(-0.007950, 0.012550, 0.000290), Vector3(-0.009320, 0.014730, 0.000330), Vector3(-0.009020, 0.014450, 0.000300), Vector3(-0.008260, 0.013740, 0.000210), Vector3(-0.007190, 0.012740, 0.000090), Vector3(-0.005990, 0.011620, -0.000040), Vector3(-0.004840, 0.010540, -0.000170), Vector3(-0.003900, 0.009660, -0.000280), Vector3(-0.003350, 0.009140, -0.000350), Vector3(-0.003350, 0.009140, -0.000350)], "pos": [Vector3(-0.000020, -0.000020, 0.000000), Vector3(-0.000020, -0.000010, 0.000000), Vector3(-0.000010, -0.000010, 0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(0.000010, 0.000010, 0.000000), Vector3(0.000020, 0.000010, 0.000000), Vector3(0.000020, 0.000020, -0.000000), Vector3(0.000020, 0.000010, 0.000000), Vector3(0.000010, 0.000010, 0.000000), Vector3(-0.000000, 0.000000, 0.000000), Vector3(-0.000010, -0.000010, 0.000000), Vector3(-0.000020, -0.000010, 0.000000), Vector3(-0.000020, -0.000020, 0.000000), Vector3(-0.000020, -0.000010, 0.000000), Vector3(-0.000010, -0.000010, -0.000000), Vector3(-0.000000, -0.000000, 0.000000), Vector3(0.000010, 0.000010, 0.000000), Vector3(0.000020, 0.000010, 0.000000), Vector3(0.000020, 0.000010, 0.000000), Vector3(0.000020, 0.000010, 0.000000), Vector3(0.000010, 0.000010, 0.000000), Vector3(-0.000000, -0.000000, 0.000000), Vector3(-0.000010, -0.000010, -0.000000), Vector3(-0.000020, -0.000010, 0.000000), Vector3(-0.000020, -0.000020, 0.000000), Vector3(-0.000020, -0.000020, 0.000000), Vector3(-0.000020, -0.000020, 0.000000), Vector3(-0.000020, -0.000020, 0.000000), Vector3(-0.000010, -0.000020, 0.000000), Vector3(-0.000010, -0.000020, 0.000000), Vector3(-0.000010, -0.000020, 0.000000), Vector3(-0.000010, -0.000020, 0.000000), Vector3(-0.000010, -0.000020, 0.000000)]},
	"DEF-spine.002": {"rot": [Vector3(0.000820, 0.010650, -0.001870), Vector3(0.000680, 0.009120, -0.001600), Vector3(0.000360, 0.005280, -0.000940), Vector3(-0.000040, 0.000250, -0.000080), Vector3(-0.000410, -0.004820, 0.000790), Vector3(-0.000670, -0.008750, 0.001470), Vector3(-0.000760, -0.010340, 0.001740), Vector3(-0.000670, -0.008750, 0.001470), Vector3(-0.000410, -0.004820, 0.000790), Vector3(-0.000040, 0.000250, -0.000080), Vector3(0.000360, 0.005280, -0.000940), Vector3(0.000680, 0.009120, -0.001600), Vector3(0.000820, 0.010650, -0.001870), Vector3(0.000690, 0.009080, -0.001590), Vector3(0.000380, 0.005150, -0.000900), Vector3(-0.000000, -0.000000, -0.000000), Vector3(-0.000350, -0.005200, 0.000910), Vector3(-0.000590, -0.009220, 0.001610), Vector3(-0.000680, -0.010840, 0.001900), Vector3(-0.000590, -0.009220, 0.001610), Vector3(-0.000350, -0.005200, 0.000910), Vector3(-0.000000, -0.000000, 0.000000), Vector3(0.000380, 0.005150, -0.000900), Vector3(0.000690, 0.009090, -0.001590), Vector3(0.000820, 0.010650, -0.001870), Vector3(0.000850, 0.010330, -0.001790), Vector3(0.000920, 0.009500, -0.001570), Vector3(0.001030, 0.008340, -0.001280), Vector3(0.001150, 0.007040, -0.000950), Vector3(0.001260, 0.005780, -0.000630), Vector3(0.001360, 0.004770, -0.000360), Vector3(0.001420, 0.004170, -0.000210), Vector3(0.001420, 0.004170, -0.000210)], "pos": [Vector3(0.000990, 0.000030, -0.000000), Vector3(0.000840, 0.000020, -0.000000), Vector3(0.000480, 0.000010, -0.000000), Vector3(0.000000, 0.000000, -0.000000), Vector3(-0.000470, -0.000010, 0.000000), Vector3(-0.000830, -0.000020, 0.000000), Vector3(-0.000980, -0.000030, 0.000000), Vector3(-0.000830, -0.000020, 0.000000), Vector3(-0.000470, -0.000010, 0.000000), Vector3(0.000000, 0.000000, -0.000000), Vector3(0.000480, 0.000010, -0.000000), Vector3(0.000840, 0.000020, -0.000000), Vector3(0.000990, 0.000030, -0.000000), Vector3(0.000840, 0.000020, -0.000000), Vector3(0.000480, 0.000010, -0.000000), Vector3(0.000000, 0.000000, -0.000000), Vector3(-0.000470, -0.000010, 0.000000), Vector3(-0.000840, -0.000020, 0.000000), Vector3(-0.000980, -0.000030, 0.000000), Vector3(-0.000840, -0.000020, 0.000000), Vector3(-0.000470, -0.000010, 0.000000), Vector3(0.000000, 0.000000, -0.000000), Vector3(0.000480, 0.000010, -0.000000), Vector3(0.000840, 0.000020, -0.000000), Vector3(0.000990, 0.000030, -0.000000), Vector3(0.000980, 0.000030, -0.000000), Vector3(0.000950, 0.000030, -0.000000), Vector3(0.000910, 0.000030, -0.000000), Vector3(0.000860, 0.000020, -0.000000), Vector3(0.000820, 0.000020, -0.000000), Vector3(0.000780, 0.000020, -0.000000), Vector3(0.000760, 0.000020, -0.000000), Vector3(0.000760, 0.000020, -0.000000)]},
	"DEF-spine.003": {"rot": [Vector3(-0.010540, 0.019270, -0.018660), Vector3(-0.009030, 0.016380, -0.015910), Vector3(-0.005270, 0.009350, -0.009160), Vector3(-0.000380, 0.000630, -0.000610), Vector3(0.004500, -0.007640, 0.007670), Vector3(0.008250, -0.013700, 0.013870), Vector3(0.009750, -0.016050, 0.016300), Vector3(0.008250, -0.013700, 0.013870), Vector3(0.004500, -0.007640, 0.007670), Vector3(-0.000380, 0.000630, -0.000610), Vector3(-0.005270, 0.009360, -0.009160), Vector3(-0.009030, 0.016380, -0.015910), Vector3(-0.010540, 0.019270, -0.018660), Vector3(-0.008970, 0.016280, -0.015820), Vector3(-0.005070, 0.009010, -0.008830), Vector3(0.000000, 0.000000, -0.000000), Vector3(0.005060, -0.008530, 0.008560), Vector3(0.008950, -0.014770, 0.014960), Vector3(0.010510, -0.017190, 0.017470), Vector3(0.008950, -0.014770, 0.014960), Vector3(0.005060, -0.008530, 0.008560), Vector3(0.000000, -0.000000, -0.000000), Vector3(-0.005070, 0.009010, -0.008830), Vector3(-0.008970, 0.016280, -0.015820), Vector3(-0.010540, 0.019270, -0.018660), Vector3(-0.010100, 0.018480, -0.017940), Vector3(-0.008950, 0.016440, -0.016050), Vector3(-0.007350, 0.013630, -0.013450), Vector3(-0.005580, 0.010530, -0.010550), Vector3(-0.003880, 0.007580, -0.007770), Vector3(-0.002510, 0.005210, -0.005530), Vector3(-0.001710, 0.003830, -0.004220), Vector3(-0.001710, 0.003830, -0.004220)], "pos": [Vector3(-0.004640, -0.004510, -0.000040), Vector3(-0.003950, -0.003850, -0.000030), Vector3(-0.002240, -0.002190, -0.000020), Vector3(-0.000020, -0.000030, -0.000000), Vector3(0.002170, 0.002130, 0.000010), Vector3(0.003830, 0.003800, 0.000030), Vector3(0.004490, 0.004470, 0.000030), Vector3(0.003830, 0.003800, 0.000030), Vector3(0.002170, 0.002130, 0.000010), Vector3(-0.000020, -0.000030, -0.000000), Vector3(-0.002240, -0.002190, -0.000020), Vector3(-0.003950, -0.003850, -0.000030), Vector3(-0.004640, -0.004510, -0.000040), Vector3(-0.003950, -0.003850, -0.000030), Vector3(-0.002220, -0.002180, -0.000020), Vector3(0.000000, -0.000000, -0.000000), Vector3(0.002200, 0.002180, 0.000020), Vector3(0.003870, 0.003860, 0.000030), Vector3(0.004530, 0.004540, 0.000040), Vector3(0.003870, 0.003860, 0.000030), Vector3(0.002200, 0.002180, 0.000020), Vector3(-0.000000, -0.000000, -0.000000), Vector3(-0.002220, -0.002180, -0.000020), Vector3(-0.003950, -0.003840, -0.000030), Vector3(-0.004640, -0.004510, -0.000040), Vector3(-0.004580, -0.004430, -0.000030), Vector3(-0.004410, -0.004240, -0.000030), Vector3(-0.004160, -0.003970, -0.000020), Vector3(-0.003890, -0.003660, -0.000010), Vector3(-0.003630, -0.003370, -0.000000), Vector3(-0.003410, -0.003130, 0.000010), Vector3(-0.003290, -0.002990, 0.000010), Vector3(-0.003290, -0.002990, 0.000010)]},
	"DEF-spine.004": {"rot": [Vector3(-0.019000, 0.020800, 0.175600), Vector3(0.014280, 0.012020, 0.100350), Vector3(0.021920, 0.001890, 0.028250), Vector3(0.016090, -0.006790, -0.033470), Vector3(0.005700, -0.012790, -0.081030), Vector3(-0.003400, -0.016090, -0.111840), Vector3(-0.007190, -0.017110, -0.123000), Vector3(-0.005240, -0.014890, -0.106730), Vector3(-0.001260, -0.008720, -0.062840), Vector3(0.000870, 0.000570, 0.002230), Vector3(-0.003070, 0.010770, 0.078440), Vector3(-0.012830, 0.018250, 0.146120), Vector3(-0.019000, 0.020800, 0.175600), Vector3(-0.012930, 0.018160, 0.145690), Vector3(-0.003470, 0.010460, 0.077120), Vector3(0.000000, 0.000000, 0.000000), Vector3(-0.002570, -0.009500, -0.065750), Vector3(-0.006870, -0.015790, -0.110070), Vector3(-0.008920, -0.018040, -0.126510), Vector3(-0.006860, -0.015790, -0.110070), Vector3(-0.002570, -0.009500, -0.065750), Vector3(0.000000, 0.000000, -0.000000), Vector3(-0.003470, 0.010470, 0.077120), Vector3(-0.012920, 0.018160, 0.145690), Vector3(-0.019000, 0.020800, 0.175600), Vector3(-0.019040, 0.020160, 0.171080), Vector3(-0.019210, 0.018490, 0.159460), Vector3(-0.019650, 0.016110, 0.143640), Vector3(-0.020380, 0.013400, 0.126340), Vector3(-0.021290, 0.010760, 0.110130), Vector3(-0.022190, 0.008600, 0.097270), Vector3(-0.022770, 0.007320, 0.089850), Vector3(-0.022770, 0.007320, 0.089850)], "pos": [Vector3(-0.000440, -0.000660, 0.000180), Vector3(-0.000380, -0.000560, 0.000160), Vector3(-0.000220, -0.000330, 0.000090), Vector3(-0.000010, -0.000040, -0.000010), Vector3(0.000190, 0.000240, -0.000110), Vector3(0.000340, 0.000440, -0.000190), Vector3(0.000400, 0.000520, -0.000220), Vector3(0.000340, 0.000440, -0.000190), Vector3(0.000190, 0.000240, -0.000110), Vector3(-0.000010, -0.000040, -0.000010), Vector3(-0.000220, -0.000330, 0.000090), Vector3(-0.000380, -0.000560, 0.000160), Vector3(-0.000440, -0.000660, 0.000180), Vector3(-0.000370, -0.000560, 0.000160), Vector3(-0.000210, -0.000310, 0.000090), Vector3(0.000000, -0.000000, -0.000000), Vector3(0.000210, 0.000300, -0.000100), Vector3(0.000370, 0.000520, -0.000180), Vector3(0.000430, 0.000610, -0.000210), Vector3(0.000370, 0.000520, -0.000180), Vector3(0.000210, 0.000300, -0.000100), Vector3(0.000000, -0.000000, -0.000000), Vector3(-0.000210, -0.000310, 0.000090), Vector3(-0.000370, -0.000560, 0.000160), Vector3(-0.000440, -0.000660, 0.000180), Vector3(-0.000420, -0.000620, 0.000190), Vector3(-0.000380, -0.000500, 0.000210), Vector3(-0.000320, -0.000340, 0.000230), Vector3(-0.000260, -0.000160, 0.000250), Vector3(-0.000200, 0.000010, 0.000270), Vector3(-0.000150, 0.000140, 0.000290), Vector3(-0.000120, 0.000230, 0.000300), Vector3(-0.000120, 0.000230, 0.000300)]},
	"DEF-spine.006": {"rot": [Vector3(0.301560, -0.048460, -0.123490), Vector3(0.129580, -0.000730, -0.070720), Vector3(0.001280, 0.004000, -0.012780), Vector3(-0.075960, -0.004190, 0.037520), Vector3(-0.119250, -0.011940, 0.073570), Vector3(-0.141520, -0.016200, 0.094870), Vector3(-0.148550, -0.017430, 0.102050), Vector3(-0.132640, -0.014860, 0.089230), Vector3(-0.084960, -0.007670, 0.053360), Vector3(0.001190, 0.000170, -0.001200), Vector3(0.126240, -0.004170, -0.061190), Vector3(0.249230, -0.029510, -0.106160), Vector3(0.301560, -0.048460, -0.123490), Vector3(0.248860, -0.029390, -0.105980), Vector3(0.125220, -0.004090, -0.060530), Vector3(0.000000, -0.000000, -0.000000), Vector3(-0.085960, -0.008010, 0.054860), Vector3(-0.133480, -0.015230, 0.090840), Vector3(-0.149350, -0.017780, 0.103670), Vector3(-0.133480, -0.015230, 0.090840), Vector3(-0.085960, -0.008010, 0.054860), Vector3(-0.000000, 0.000000, 0.000000), Vector3(0.125230, -0.004090, -0.060530), Vector3(0.248860, -0.029390, -0.105980), Vector3(0.301560, -0.048460, -0.123490), Vector3(0.296250, -0.046240, -0.121320), Vector3(0.282470, -0.040820, -0.115680), Vector3(0.263480, -0.034100, -0.107800), Vector3(0.242560, -0.027630, -0.098940), Vector3(0.222900, -0.022380, -0.090340), Vector3(0.207360, -0.018750, -0.083320), Vector3(0.198420, -0.016880, -0.079190), Vector3(0.198420, -0.016880, -0.079190)], "pos": [Vector3(0.004110, 0.010420, -0.002650), Vector3(0.002100, 0.003750, -0.000530), Vector3(0.000540, 0.000120, 0.000380), Vector3(-0.000700, -0.001940, 0.000620), Vector3(-0.001620, -0.003210, 0.000570), Vector3(-0.002210, -0.003980, 0.000430), Vector3(-0.002410, -0.004260, 0.000370), Vector3(-0.002120, -0.003760, 0.000380), Vector3(-0.001290, -0.002360, 0.000320), Vector3(0.000030, 0.000050, -0.000000), Vector3(0.001700, 0.003780, -0.000830), Vector3(0.003350, 0.008170, -0.002000), Vector3(0.004110, 0.010420, -0.002650), Vector3(0.003340, 0.008150, -0.002000), Vector3(0.001680, 0.003740, -0.000820), Vector3(-0.000000, 0.000000, 0.000000), Vector3(-0.001320, -0.002420, 0.000320), Vector3(-0.002150, -0.003820, 0.000370), Vector3(-0.002440, -0.004320, 0.000350), Vector3(-0.002150, -0.003820, 0.000370), Vector3(-0.001320, -0.002420, 0.000320), Vector3(-0.000000, 0.000000, 0.000000), Vector3(0.001680, 0.003740, -0.000820), Vector3(0.003340, 0.008150, -0.002000), Vector3(0.004110, 0.010420, -0.002650), Vector3(0.004020, 0.010150, -0.002580), Vector3(0.003770, 0.009480, -0.002400), Vector3(0.003440, 0.008590, -0.002160), Vector3(0.003090, 0.007640, -0.001920), Vector3(0.002760, 0.006790, -0.001710), Vector3(0.002510, 0.006150, -0.001560), Vector3(0.002370, 0.005780, -0.001470), Vector3(0.002370, 0.005780, -0.001470)]},
	"DEF-upper_arm.L": {"rot": [Vector3(0.040620, -0.016820, -0.025760), Vector3(0.034060, -0.014410, -0.021230), Vector3(0.018610, -0.008380, -0.011030), Vector3(0.000150, -0.000560, 0.000240), Vector3(-0.016550, 0.007230, 0.009500), Vector3(-0.028310, 0.013200, 0.015410), Vector3(-0.032890, 0.015600, 0.017610), Vector3(-0.028310, 0.013200, 0.015410), Vector3(-0.016550, 0.007230, 0.009500), Vector3(0.000150, -0.000560, 0.000240), Vector3(0.018610, -0.008380, -0.011030), Vector3(0.034060, -0.014410, -0.021230), Vector3(0.040620, -0.016820, -0.025760), Vector3(0.034030, -0.014330, -0.021250), Vector3(0.018500, -0.008100, -0.011120), Vector3(0.000000, 0.000000, -0.000000), Vector3(-0.016720, 0.008080, 0.009060), Vector3(-0.028470, 0.014270, 0.014800), Vector3(-0.033050, 0.016770, 0.016920), Vector3(-0.028470, 0.014270, 0.014800), Vector3(-0.016720, 0.008080, 0.009060), Vector3(0.000000, -0.000000, -0.000000), Vector3(0.018500, -0.008100, -0.011120), Vector3(0.034030, -0.014330, -0.021250), Vector3(0.040620, -0.016820, -0.025760), Vector3(0.039970, -0.016200, -0.025540), Vector3(0.038280, -0.014580, -0.025000), Vector3(0.035960, -0.012320, -0.024300), Vector3(0.033400, -0.009760, -0.023580), Vector3(0.030990, -0.007280, -0.022950), Vector3(0.029260, -0.005280, -0.022670), Vector3(0.028140, -0.004090, -0.022420), Vector3(0.028140, -0.004090, -0.022420)], "pos": [Vector3(-0.000380, -0.000070, 0.000230), Vector3(-0.000330, -0.000060, 0.000200), Vector3(-0.000190, -0.000040, 0.000120), Vector3(-0.000010, -0.000000, 0.000010), Vector3(0.000160, 0.000030, -0.000090), Vector3(0.000290, 0.000060, -0.000180), Vector3(0.000340, 0.000070, -0.000210), Vector3(0.000290, 0.000060, -0.000180), Vector3(0.000160, 0.000030, -0.000090), Vector3(-0.000020, -0.000000, 0.000010), Vector3(-0.000190, -0.000040, 0.000120), Vector3(-0.000330, -0.000060, 0.000200), Vector3(-0.000380, -0.000070, 0.000230), Vector3(-0.000330, -0.000060, 0.000200), Vector3(-0.000180, -0.000030, 0.000110), Vector3(0.000000, -0.000000, 0.000000), Vector3(0.000180, 0.000040, -0.000110), Vector3(0.000320, 0.000070, -0.000190), Vector3(0.000370, 0.000080, -0.000230), Vector3(0.000320, 0.000070, -0.000190), Vector3(0.000180, 0.000040, -0.000110), Vector3(0.000000, 0.000000, 0.000000), Vector3(-0.000180, -0.000030, 0.000110), Vector3(-0.000330, -0.000060, 0.000200), Vector3(-0.000380, -0.000070, 0.000230), Vector3(-0.000370, -0.000060, 0.000220), Vector3(-0.000320, -0.000050, 0.000190), Vector3(-0.000260, -0.000040, 0.000150), Vector3(-0.000190, -0.000030, 0.000110), Vector3(-0.000120, -0.000010, 0.000060), Vector3(-0.000070, 0.000000, 0.000030), Vector3(-0.000030, 0.000010, 0.000010), Vector3(-0.000030, 0.000010, 0.000010)]},
	"DEF-upper_arm.R": {"rot": [Vector3(-0.008930, -0.005150, -0.003050), Vector3(-0.007680, -0.004400, -0.002640), Vector3(-0.004570, -0.002530, -0.001620), Vector3(-0.000560, -0.000090, -0.000290), Vector3(0.003400, 0.002340, 0.001030), Vector3(0.006420, 0.004210, 0.002040), Vector3(0.007620, 0.004960, 0.002440), Vector3(0.006420, 0.004210, 0.002040), Vector3(0.003400, 0.002340, 0.001030), Vector3(-0.000560, -0.000090, -0.000290), Vector3(-0.004570, -0.002530, -0.001620), Vector3(-0.007680, -0.004400, -0.002640), Vector3(-0.008930, -0.005150, -0.003050), Vector3(-0.007590, -0.004390, -0.002590), Vector3(-0.004280, -0.002480, -0.001460), Vector3(0.000000, -0.000000, -0.000000), Vector3(0.004230, 0.002480, 0.001460), Vector3(0.007460, 0.004390, 0.002580), Vector3(0.008740, 0.005150, 0.003020), Vector3(0.007460, 0.004390, 0.002580), Vector3(0.004230, 0.002480, 0.001460), Vector3(0.000000, -0.000000, -0.000000), Vector3(-0.004280, -0.002480, -0.001460), Vector3(-0.007590, -0.004390, -0.002590), Vector3(-0.008930, -0.005150, -0.003050), Vector3(-0.008360, -0.005030, -0.002770), Vector3(-0.006880, -0.004710, -0.002050), Vector3(-0.004810, -0.004250, -0.001050), Vector3(-0.002490, -0.003740, 0.000080), Vector3(-0.000260, -0.003250, 0.001170), Vector3(0.001550, -0.002840, 0.002050), Vector3(0.002620, -0.002600, 0.002570), Vector3(0.002620, -0.002600, 0.002570)], "pos": [Vector3(-0.000040, -0.000000, -0.000000), Vector3(-0.000030, -0.000000, -0.000000), Vector3(-0.000020, -0.000000, -0.000000), Vector3(-0.000000, -0.000000, 0.000000), Vector3(0.000010, 0.000000, 0.000000), Vector3(0.000030, 0.000000, 0.000000), Vector3(0.000030, 0.000000, 0.000000), Vector3(0.000030, 0.000000, 0.000000), Vector3(0.000010, 0.000000, 0.000000), Vector3(-0.000000, -0.000000, 0.000000), Vector3(-0.000020, -0.000000, -0.000000), Vector3(-0.000030, -0.000000, -0.000000), Vector3(-0.000040, -0.000000, -0.000000), Vector3(-0.000030, -0.000000, -0.000000), Vector3(-0.000020, -0.000000, -0.000000), Vector3(-0.000000, -0.000000, 0.000000), Vector3(0.000020, 0.000000, 0.000000), Vector3(0.000030, 0.000000, 0.000000), Vector3(0.000040, 0.000000, 0.000000), Vector3(0.000030, 0.000000, 0.000000), Vector3(0.000020, 0.000000, 0.000000), Vector3(-0.000000, 0.000000, -0.000000), Vector3(-0.000020, -0.000000, -0.000000), Vector3(-0.000030, -0.000000, -0.000000), Vector3(-0.000040, -0.000000, -0.000000), Vector3(-0.000040, -0.000000, -0.000000), Vector3(-0.000030, -0.000000, -0.000000), Vector3(-0.000030, -0.000000, -0.000000), Vector3(-0.000020, -0.000000, -0.000000), Vector3(-0.000020, -0.000000, 0.000000), Vector3(-0.000010, -0.000000, 0.000000), Vector3(-0.000010, -0.000000, 0.000000), Vector3(-0.000010, -0.000000, 0.000000)]},
}

## Amostra do movimento no tempo t (segundos): {nome do osso: {"rot":
## Vector3 (radianos), "pos": Vector3 (metros)}}. O corpo segue a tabela
## por frame (congelado em 693); a mandibula e o desvio em relacao a
## base -- a base ja tem a boca ~8 deg aberta em f660, somar o angulo
## absoluto contava duas vezes (~16 deg no total).
func sample(t: float) -> Dictionary:
	var frame := frame_for_time(t)
	# Loop do corpo (V30 ato 3, 1,33 Hz): a tabela tem ciclo intrínseco
	# de 24 frames (f630..f654 — repete a cada 12 entradas) e é
	# percorrida em LOOP_PERIOD_FRAMES (18) frames de jogo (warp 4/3,
	# uniforme — sem mudança de andamento no meio do gesto; no wrap a
	# tabela repete em índices idênticos 0/12, sem salto).
	# Depois de 3 ciclos (HEAD_STOP_FRAME, f684) a cabeça PARA e segura
	# a posição engajada até o fluido (f722, 1,58 s depois) e além —
	# no V30 a cabeça para ~1,5 s antes do fluido e não retoma. O
	# fluido usa o frame linear (frame_for_time), não o loop — por
	# isso só o sample() faz o loop aqui. (O comentário antigo dizia
	# que a blow "não para sozinha" — o V30, o palco e a decisão
	# vigente dizem o contrário; a parada é o comportamento esperado.)
	# Desaceleração (CORREÇÃO 4): os 3 ciclos são 16/18/20 frames
	# (_loop_phase, ease cúbico no último) — a taxa de fase tende a 0
	# em f684, então a cabeça freia suavemente até a parada em vez de
	# congelar em movimento. A fase em f684 é 1,0 = índice 0 da
	# tabela (engajada), igual à segurada — sem salto.
	var held := frame >= HEAD_STOP_FRAME
	var loop_phase := _loop_phase(frame) * LOOP_PERIOD_FRAMES
	var table_frame := BODY_START_FRAME + loop_phase * TABLE_WARP
	if held:
		table_frame = BODY_START_FRAME
	var idx := (table_frame - BODY_START_FRAME) / BODY_STEP_FRAMES
	var i0 := clampi(int(floor(idx)), 0, BODY_FRAMES - 1)
	var i1 := mini(i0 + 1, BODY_FRAMES - 1)
	var f := clampf(idx - float(i0), 0.0, 1.0)
	var out: Dictionary = {}
	for bone in BODY_TABLE:
		var rot: Vector3 = BODY_TABLE[bone]["rot"][i0].lerp(BODY_TABLE[bone]["rot"][i1], f)
		var pos: Vector3 = BODY_TABLE[bone]["pos"][i0].lerp(BODY_TABLE[bone]["pos"][i1], f)
		if bone in SPINE_SCALE_BONES:
			# Vaivém relativo (HEAD_TRAVEL_SCALE, 1.0): a coluna é
			# escalada em torno do valor engatado (índice 0) — o
			# engajamento máximo não muda (é onde a peça foi alinhada)
			# e só a excursão até a retirada encolhe (~120 mm → ~24 mm).
			var rot_e: Vector3 = BODY_TABLE[bone]["rot"][0]
			var pos_e: Vector3 = BODY_TABLE[bone]["pos"][0]
			rot = rot_e + (rot - rot_e) * HEAD_TRAVEL_SCALE
			pos = pos_e + (pos - pos_e) * HEAD_TRAVEL_SCALE
		out[bone] = {"rot": rot, "pos": pos}
	# Rosto para cima (Lucas 2026-12-16): a cabeca inclinada ~78deg
	# p/ baixo escondia o rosto e o blowjob; no V30 ato 3 ela olha
	# p/ cima/camara com a peca na boca. Rotacao de angulo apenas,
	# distribuida pescoco (spine.004) + cabeca (spine.006) p/ a
	# garganta dobrar junto sem sair do pescoco; a mira dinamica do
	# palco re-mira peca+masculino ao eixo da garganta a cada frame
	# e a mao dele acompanha pelo delta do aim.
	if out.has("DEF-spine.004"):
		out["DEF-spine.004"]["rot"] += Vector3(HEAD_UP_PITCH_NECK, 0.0, 0.0)
	if out.has("DEF-spine.006"):
		out["DEF-spine.006"]["rot"] += Vector3(HEAD_UP_PITCH_HEAD, 0.0, 0.0)
	var lip_frac := lip_fraction(frame)
	# Mandíbula e lábios seguem o ENGAGEMENT: a boca abre no mergulho
	# da cabeça (peça mais introduzida) e segue a peça para fora na
	# retirada (sucção). Na parada lip_frac = 1 (boca segurada aberta
	# ao redor da peça). A mandíbula abre os 10° cheios no pico de
	# engajamento.
	var jaw_dev := deg_to_rad(JAW_OPEN_DEG * lip_frac - jaw_angle_deg(BODY_BASE_FRAME))
	out[JAW_BONE_DEF] = {"rot": Vector3(jaw_dev, 0.0, 0.0), "pos": Vector3.ZERO}
	# Drive dos lábios: a mandíbula NÃO abre a boca (ossos dos lábios
	# desacoplados dela no GLB), então a abertura é dirigida aqui, por
	# translação dos ossos dos lábios no quadro local do pai
	# (DEF-spine.006 = cabeça; -Y desce, +Y sobe). Os lábios já estão
	# em BASE_POSE com o rest pose, então o palco soma base+offset —
	# aqui vai só o offset (rot zero, pos em metros). 1 no engajamento
	# máximo (aberta ao tamanho da peça, 70 mm), 0 no meio do loop
	# (cabeça mais longe da peça), com sucção na retirada.
	var bot_off := Vector3(0.0, -LIP_BOT_MM * lip_frac / 1000.0, 0.0)
	var top_off := Vector3(0.0, LIP_TOP_MM * lip_frac / 1000.0, 0.0)
	for bone in LIP_BOT_BONES:
		out[bone] = {"rot": Vector3.ZERO, "pos": bot_off}
	for bone in LIP_TOP_BONES:
		out[bone] = {"rot": Vector3.ZERO, "pos": top_off}
	# Borda do labio superior desce sobre a haste (BV-02, ver acima):
	# offset por osso, no quadro proprio do osso, escalado por lip_frac.
	for bone in LIP_TOP_RIM_OFF:
		out[bone] = {"rot": Vector3.ZERO, "pos": (LIP_TOP_RIM_OFF[bone] as Vector3) * lip_frac}
	# Queixo acompanha o lábio inferior (reduz o fio): traduz o
	# DEF-chin para baixo no quadro do pai (DEF-jaw_master).
	out[CHIN_BONE] = {"rot": Vector3.ZERO, "pos": CHIN_DOWN_DIR * (CHIN_DOWN_MM * lip_frac / 1000.0)}
	# Pálpebras (BV-03): fechamento chaveado por engajamento
	# (lid_close_fraction). Superior rotX −, inferior rotX + (sinais
	# medidos no palco; os 4 segmentos de cada pálpebra, não só a
	# raiz — girar só a raiz ABRE o olho).
	var lid_close := lid_close_fraction(frame)
	var lid_top_rot := Vector3(-LID_TOP_CLOSE_RAD * lid_close, 0.0, 0.0)
	var lid_bot_rot := Vector3(LID_BOT_CLOSE_RAD * lid_close, 0.0, 0.0)
	for bone in LID_TOP_BONES:
		out[bone] = {"rot": lid_top_rot, "pos": Vector3.ZERO}
	for bone in LID_BOT_BONES:
		out[bone] = {"rot": lid_bot_rot, "pos": Vector3.ZERO}
	# Língua (BV-05): retração por translação da raiz (para trás e
	# para baixo, fundo da boca), escalada por lip_fraction — máxima
	# na abertura máxima, zero com a boca fechada. Só a raiz: os
	# filhos seguem rigidamente (transladar os três compõe ~3× em
	# quadros diferentes). Rotação não: vira lâmina rosa na boca.
	out["DEF-tongue"] = {"rot": Vector3.ZERO, "pos": Vector3(0.0, TONGUE_BACK_MM * lip_frac / 1000.0, -TONGUE_DOWN_MM * lip_frac / 1000.0)}
	return out

## Ossos dirigidos por esta pose, na ordem da tabela.
func bone_names() -> Array:
	var out: Array = []
	for bone in BODY_TABLE:
		out.append(bone)
	out.append(JAW_BONE_DEF)
	for bone in LIP_BOT_BONES:
		out.append(bone)
	for bone in LIP_TOP_BONES:
		out.append(bone)
	for bone in LIP_TOP_RIM_OFF:
		out.append(bone)
	out.append(CHIN_BONE)
	for bone in LID_TOP_BONES:
		out.append(bone)
	for bone in LID_BOT_BONES:
		out.append(bone)
	for bone in TONGUE_BONES:
		out.append(bone)
	return out

func describe() -> String:
	return "blow: oral frontal (f630-775, ciclos 16/18/20f @ 19,8 fps, ~1,10 Hz no ciclo de 18, ease cubico no ultimo), boca por engajamento (abertura 70 mm = diametro da peca, pico no engajamento maximo; succao na retirada), cabeca freia e para em f684 (1,58 s antes do fluido f722) e segura aberta, fluido em 1 evento f722-775, saco sem contracao"
