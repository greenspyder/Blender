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
## Camera do par (Menu V2): olho e alvo em coordenadas Godot, medidos a
## partir da Dolly_Camera do .blend (direcao do render) e dos limites do
## par no palco (Hibana + masculino no quadro, com margem).
const CAMERA_EYE := Vector3(1.908, 0.666, -1.582)
const CAMERA_LOOK := Vector3(0.032, 0.444, -0.341)


func camera_eye() -> Vector3:
	return CAMERA_EYE


func camera_look() -> Vector3:
	return CAMERA_LOOK


## Linha do tempo do source (frames do Blender, 24 fps).
const FPS := 24.0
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
const LIP_BOT_MM := 62.0
const LIP_TOP_MM := 28.0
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
	"DEF-lip.T.L.001": Vector3(0.02498, 0.00370, 0.02048),
	"DEF-lip.T.R.001": Vector3(-0.01762, 0.00372, 0.02801),
}
## Queixo acompanha o lábio inferior: o lábio desce ~52 mm (vértices)
## mas o queixo só desce ~9 mm com a rotação de 10° da mandíbula, e o
## lábio se solta do queixo num fio fino. Traduzir o DEF-chin para
## baixo (no quadro do pai DEF-jaw_master; a direção (0; 0,802; 0,598)
## é o -Y da cabeça nesse quadro, medida no rest do GLB) traz o queixo
## junto e elimina o fio: 43 mm + 9 mm da mandíbula = ~52 mm, igual à
## descida do lábio. 43 mm em lip_frac = 1, escalado por ele.
const CHIN_DOWN_MM := 43.0
const CHIN_DOWN_DIR := Vector3(0.0, 0.802, 0.598)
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
const LID_TOP_CLOSE_RAD := 0.7
const LID_BOT_CLOSE_RAD := 0.7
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
	"DEF-ass.L": {"rot": Quaternion(0.551066, -0.064324, 0.784033, 0.278355), "pos": Vector3(-0.151861, 0.801923, 0.146035), "scale": Vector3(0.845459, 0.854517, 0.853935)},
	"DEF-ass.R": {"rot": Quaternion(-0.087296, -0.258379, 0.829269, 0.487783), "pos": Vector3(0.234534, 0.700055, -0.091118), "scale": Vector3(0.850441, 0.854539, 0.848950)},
	"DEF-breast.L": {"rot": Quaternion(-0.135031, -0.709823, 0.676522, 0.142253), "pos": Vector3(-0.120947, 0.036745, -0.892158), "scale": Vector3(1.130660, 1.139736, 1.140299)},
	"DEF-breast.R": {"rot": Quaternion(-0.017985, -0.750607, 0.641956, 0.155426), "pos": Vector3(-0.554234, 0.163812, -0.865185), "scale": Vector3(1.098913, 1.107542, 1.124121)},
	"DEF-brow.B.L": {"rot": Quaternion(0.633830, 0.724111, -0.013757, -0.271540), "pos": Vector3(0.393735, -0.993789, -0.684875), "scale": Vector3(0.999993, 1.000014, 0.999993)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229546, 0.003132, 0.013940, 0.973193), "pos": Vector3(-0.000124, 0.031642, -0.000628), "scale": Vector3(1.000009, 0.999986, 1.000005)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258749, 0.007959, 0.051258, 0.964551), "pos": Vector3(-0.000539, 0.033399, -0.001683), "scale": Vector3(0.999997, 1.000004, 0.999999)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197361, 0.004239, 0.070549, 0.977780), "pos": Vector3(-0.000573, 0.020198, -0.000695), "scale": Vector3(0.999999, 1.000003, 0.999998)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.760323, 0.076755, 0.637906, 0.095357), "pos": Vector3(0.485812, -1.007899, -0.668173), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.548799, 0.491470, -0.323381, 0.593887), "pos": Vector3(0.600359, -0.996264, -0.557583), "scale": Vector3(0.999995, 1.000010, 0.999994)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229546, -0.003131, -0.013935, 0.973193), "pos": Vector3(-0.000297, 0.034178, -0.001211), "scale": Vector3(1.000006, 0.999991, 1.000003)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258752, -0.007960, -0.051264, 0.964550), "pos": Vector3(0.000143, 0.035392, 0.000040), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197359, -0.004238, -0.070547, 0.977780), "pos": Vector3(0.000494, 0.019881, 0.000767), "scale": Vector3(0.999991, 1.000016, 0.999992)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.976660, -0.109094, -0.178423, 0.048971), "pos": Vector3(0.540283, -1.008552, -0.634616), "scale": Vector3(0.999999, 1.000000, 0.999999)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.061091, 0.782480, -0.157202, 0.599400), "pos": Vector3(0.379619, -1.021649, -0.663755), "scale": Vector3(1.000000, 0.999998, 1.000001)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.312191, 0.417463, -0.712517, 0.469661), "pos": Vector3(0.382661, -0.952579, -0.683499), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220143, -0.002707, 0.256120, 0.941240), "pos": Vector3(0.001186, 0.083174, 0.005859), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.686433, -0.114900, -0.647170, 0.311093), "pos": Vector3(0.498938, -0.993333, -0.689262), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-brow.T.R": {"rot": Quaternion(0.125889, 0.976804, -0.110239, -0.133612), "pos": Vector3(0.592099, -1.024194, -0.532856), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.077949, 0.593024, -0.776644, -0.197664), "pos": Vector3(0.603388, -0.955224, -0.547520), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220143, 0.002708, -0.256121, 0.941240), "pos": Vector3(0.000150, 0.088186, 0.003158), "scale": Vector3(0.999998, 1.000004, 0.999998)},
	"DEF-brow.T.R.003": {"rot": Quaternion(-0.276388, 0.049498, -0.903716, -0.323197), "pos": Vector3(0.549546, -0.993939, -0.658085), "scale": Vector3(1.000000, 0.999998, 1.000001)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.490548, 0.708286, 0.296358, 0.412148), "pos": Vector3(0.471396, -1.141697, -0.636585), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652891, 0.000207, 0.079146, 0.753305), "pos": Vector3(-0.001145, 0.111095, 0.008098), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(0.275677, 0.822475, 0.497424, -0.010291), "pos": Vector3(0.528049, -1.142376, -0.601684), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652891, -0.000206, -0.079146, 0.753305), "pos": Vector3(0.002636, 0.115128, 0.001990), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-cheek.T.L": {"rot": Quaternion(-0.254147, -0.045103, -0.927990, 0.268718), "pos": Vector3(0.379619, -1.021649, -0.663755), "scale": Vector3(1.000000, 0.999998, 1.000001)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367914, 0.008668, 0.499024, 0.784563), "pos": Vector3(0.002868, 0.078889, -0.001477), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.679677, 0.095120, -0.682957, -0.250121), "pos": Vector3(0.592099, -1.024194, -0.532856), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367914, -0.008668, -0.499025, 0.784562), "pos": Vector3(-0.000852, 0.078484, -0.002813), "scale": Vector3(1.000002, 0.999996, 1.000001)},
	"DEF-chin": {"rot": Quaternion(-0.139242, -0.387357, -0.885818, 0.214226), "pos": Vector3(0.481053, 0.639556, 1.213545), "scale": Vector3(0.999992, 1.000016, 0.999992)},
	"DEF-chin.001": {"rot": Quaternion(-0.531577, 0.000000, -0.000000, 0.847010), "pos": Vector3(0.000848, 0.021360, 0.000395), "scale": Vector3(1.000009, 1.000002, 0.999989)},
	"DEF-chin.L": {"rot": Quaternion(-0.487965, 0.002501, 0.271545, 0.829546), "pos": Vector3(0.004519, 0.093061, 0.001534), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-chin.R": {"rot": Quaternion(-0.487965, -0.002500, -0.271545, 0.829546), "pos": Vector3(-0.003504, 0.092622, -0.002015), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-ear.L": {"rot": Quaternion(-0.142651, 0.937415, -0.193725, 0.251741), "pos": Vector3(0.227146, -1.000199, -0.664467), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.393467, 0.894461, 0.162247, 0.137106), "pos": Vector3(0.217161, -0.957912, -0.682360), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-ear.L.002": {"rot": Quaternion(0.614896, -0.407889, -0.665926, 0.109877), "pos": Vector3(0.194579, -0.936310, -0.677159), "scale": Vector3(1.000004, 0.999993, 1.000004)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535832, 0.003536, -0.193025, 0.821957), "pos": Vector3(0.001225, 0.039067, -0.002131), "scale": Vector3(0.999993, 1.000006, 1.000001)},
	"DEF-ear.L.004": {"rot": Quaternion(0.311791, 0.570034, -0.689829, 0.319349), "pos": Vector3(0.204940, -0.994008, -0.648563), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R": {"rot": Quaternion(0.227238, 0.924041, -0.176461, 0.251741), "pos": Vector3(0.613728, -1.134200, -0.349344), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(0.263186, 0.862131, 0.260087, 0.346148), "pos": Vector3(0.634280, -1.093638, -0.357733), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.196376, -0.361403, -0.847595, -0.335271), "pos": Vector3(0.642163, -1.069836, -0.338295), "scale": Vector3(1.000002, 0.999995, 1.000002)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535835, -0.003538, 0.193023, 0.821955), "pos": Vector3(-0.002659, 0.040439, 0.000310), "scale": Vector3(0.999997, 1.000003, 1.000001)},
	"DEF-ear.R.004": {"rot": Quaternion(0.083738, 0.592680, -0.800907, -0.016312), "pos": Vector3(0.612459, -1.124417, -0.321602), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-eye.L": {"rot": Quaternion(0.013419, -0.177193, 0.951341, 0.251741), "pos": Vector3(-0.479429, -0.743659, -1.020764), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.R": {"rot": Quaternion(-0.100512, -0.180651, 0.945457, 0.251740), "pos": Vector3(-0.493469, -0.722142, -1.087549), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.001124, 0.035232, -0.002491), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000771, 0.035081, -0.002699), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(0.021552, -0.180755, 0.950521, 0.251741), "pos": Vector3(-0.445249, -0.759993, -1.024209), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.108713, -0.180226, 0.944631, 0.251740), "pos": Vector3(-0.525660, -0.693988, -1.090791), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.083950, -0.009971, -0.045412, 0.995385), "pos": Vector3(0.000879, 0.077502, 0.000737), "scale": Vector3(1.000000, 0.999746, 1.000249)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.050600, 0.008448, 0.045725, 0.997636), "pos": Vector3(0.001169, 0.077037, -0.000072), "scale": Vector3(1.000000, 0.999628, 1.000369)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.042701, 0.002139, -0.014985, 0.998973), "pos": Vector3(0.000901, 0.055617, 0.000048), "scale": Vector3(0.999999, 1.000682, 0.999324)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.145650, -0.000634, 0.015101, 0.989221), "pos": Vector3(0.000185, 0.055520, -0.000335), "scale": Vector3(0.999998, 1.001316, 0.998691)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.163427, 0.008918, 0.007607, 0.986486), "pos": Vector3(0.000420, 0.030758, -0.000059), "scale": Vector3(1.000005, 1.001729, 0.998267)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.263557, -0.009659, -0.006728, 0.964572), "pos": Vector3(-0.000186, 0.030572, -0.000193), "scale": Vector3(1.000006, 1.003909, 0.996100)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.019040, -0.073308, 0.054015, 0.995663), "pos": Vector3(0.001454, 0.078867, -0.000357), "scale": Vector3(1.000000, 0.999889, 1.000109)},
	"DEF-f_middle.01.R": {"rot": Quaternion(-0.014291, 0.075076, -0.051538, 0.995742), "pos": Vector3(0.000070, 0.077451, -0.001262), "scale": Vector3(0.999999, 0.999879, 1.000121)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.059845, 0.027089, -0.026079, 0.997499), "pos": Vector3(0.001218, 0.066054, 0.000056), "scale": Vector3(1.000005, 1.000221, 0.999779)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.189822, -0.023461, 0.029427, 0.981097), "pos": Vector3(0.000315, 0.066157, -0.000466), "scale": Vector3(1.000008, 1.000857, 0.999135)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.153866, -0.026175, 0.008173, 0.987711), "pos": Vector3(0.000406, 0.027719, -0.000048), "scale": Vector3(1.000010, 1.001213, 0.998777)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.280669, 0.024911, -0.011462, 0.959413), "pos": Vector3(-0.000217, 0.027545, -0.000244), "scale": Vector3(1.000019, 1.003986, 0.996016)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(-0.012275, -0.070414, 0.144952, 0.986854), "pos": Vector3(0.001749, 0.080644, -0.000224), "scale": Vector3(1.000001, 0.999953, 1.000046)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(-0.045277, 0.075223, -0.142532, 0.985889), "pos": Vector3(-0.000148, 0.080547, 0.000573), "scale": Vector3(1.000000, 0.999987, 1.000015)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.050532, -0.032400, 0.048536, 0.997016), "pos": Vector3(0.000944, 0.048818, 0.000094), "scale": Vector3(0.999968, 1.000067, 0.999968)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.180466, 0.025976, -0.052267, 0.981848), "pos": Vector3(0.000229, 0.048984, -0.000402), "scale": Vector3(0.999946, 1.000527, 0.999521)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.145072, -0.031973, 0.019587, 0.988710), "pos": Vector3(0.000405, 0.021573, 0.000031), "scale": Vector3(1.000086, 1.000866, 0.999051)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.272198, 0.029321, -0.023245, 0.961513), "pos": Vector3(-0.000129, 0.021524, -0.000340), "scale": Vector3(1.000161, 1.003125, 0.996730)},
	"DEF-f_ring.01.L": {"rot": Quaternion(-0.003529, -0.012873, 0.118353, 0.992882), "pos": Vector3(0.001784, 0.080264, -0.000467), "scale": Vector3(1.000000, 0.999952, 1.000047)},
	"DEF-f_ring.01.R": {"rot": Quaternion(-0.036744, 0.016825, -0.117869, 0.992206), "pos": Vector3(-0.000415, 0.079125, -0.000417), "scale": Vector3(1.000000, 0.999985, 1.000014)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.050632, -0.000791, 0.006785, 0.998694), "pos": Vector3(0.001299, 0.066320, 0.000158), "scale": Vector3(0.999999, 0.999952, 1.000050)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.180841, 0.000006, -0.006774, 0.983489), "pos": Vector3(0.000337, 0.066570, -0.000534), "scale": Vector3(0.999998, 1.000396, 0.999608)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.154769, -0.062694, 0.014704, 0.985850), "pos": Vector3(0.000462, 0.026143, 0.000024), "scale": Vector3(1.000110, 1.001000, 0.998890)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.281426, 0.060338, -0.022523, 0.957419), "pos": Vector3(-0.000173, 0.026045, -0.000319), "scale": Vector3(1.000197, 1.003513, 0.996302)},
	"DEF-foot.L": {"rot": Quaternion(0.884552, 0.213488, -0.405638, -0.086305), "pos": Vector3(0.000165, 0.278536, -0.000297), "scale": Vector3(1.151549, 1.259259, 1.063094)},
	"DEF-foot.R": {"rot": Quaternion(0.806337, 0.568123, -0.072944, -0.147432), "pos": Vector3(0.001454, 0.280637, -0.000912), "scale": Vector3(1.175478, 1.163658, 1.103094)},
	"DEF-forearm.L": {"rot": Quaternion(0.957671, 0.043741, -0.192870, 0.209173), "pos": Vector3(-0.000058, 0.121466, 0.000037), "scale": Vector3(0.899498, 1.243704, 0.895526)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.000862, 0.406889, 0.000667, 0.913477), "pos": Vector3(-0.000184, 0.100259, -0.000126), "scale": Vector3(1.060939, 1.000034, 1.122997)},
	"DEF-forearm.R": {"rot": Quaternion(0.908912, 0.010198, -0.031219, 0.415693), "pos": Vector3(-0.000451, 0.127685, 0.000097), "scale": Vector3(0.895659, 1.009336, 1.250656)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.011459, -0.064478, 0.000486, 0.997853), "pos": Vector3(0.000685, 0.096919, 0.021827), "scale": Vector3(0.989220, 0.959168, 0.983838)},
	"DEF-forehead.L": {"rot": Quaternion(0.845073, -0.114018, -0.504792, 0.134301), "pos": Vector3(0.499367, -0.948932, -0.703083), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.785103, -0.042049, -0.602608, 0.136781), "pos": Vector3(0.454410, -0.939062, -0.715489), "scale": Vector3(1.000005, 0.999990, 1.000004)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.552764, -0.195594, -0.806706, 0.073622), "pos": Vector3(0.384378, -0.917026, -0.696864), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-forehead.R": {"rot": Quaternion(-0.484653, -0.038063, -0.857195, -0.169940), "pos": Vector3(0.558479, -0.949639, -0.666667), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-forehead.R.001": {"rot": Quaternion(-0.384645, 0.026109, -0.912628, -0.135933), "pos": Vector3(0.591040, -0.940698, -0.631318), "scale": Vector3(1.000006, 0.999987, 1.000006)},
	"DEF-forehead.R.002": {"rot": Quaternion(-0.080858, -0.137138, -0.974907, -0.155598), "pos": Vector3(0.611642, -0.919748, -0.556856), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-hand.L": {"rot": Quaternion(-0.123350, 0.406942, 0.361894, 0.829588), "pos": Vector3(0.000021, 0.100279, -0.000009), "scale": Vector3(1.043273, 1.043273, 1.043273)},
	"DEF-hand.R": {"rot": Quaternion(-0.068213, -0.066532, -0.081306, 0.992124), "pos": Vector3(0.003766, 0.100503, 0.024154), "scale": Vector3(0.976919, 0.976919, 0.976919)},
	"DEF-jaw": {"rot": Quaternion(-0.063564, -0.649879, -0.715805, 0.247469), "pos": Vector3(0.455362, 0.637373, 1.154406), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L": {"rot": Quaternion(-0.047426, -0.966000, -0.066741, 0.245236), "pos": Vector3(0.343024, 0.465008, 1.134958), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300643, 0.000699, 0.160882, 0.940069), "pos": Vector3(-0.000525, 0.070741, -0.004079), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.276116, -0.928189, -0.144219, 0.203533), "pos": Vector3(0.570666, 0.545853, 1.020334), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300644, -0.000699, -0.160882, 0.940069), "pos": Vector3(-0.002426, 0.068372, -0.005265), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(0.043680, -0.886524, -0.385738, 0.251740), "pos": Vector3(0.456845, 0.505430, 1.077647), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.477050, -0.018100, 0.649683, -0.591615), "pos": Vector3(-0.479022, -0.780031, -1.044992), "scale": Vector3(1.000039, 0.999924, 1.000039)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106853, -0.017452, -0.129175, 0.985693), "pos": Vector3(0.000114, 0.009645, -0.000609), "scale": Vector3(0.999955, 1.000089, 0.999952)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244340, -0.025406, -0.152461, 0.957292), "pos": Vector3(0.000377, 0.012505, -0.000464), "scale": Vector3(1.000009, 0.999987, 1.000004)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022245, -0.014028, -0.329828, 0.943675), "pos": Vector3(0.000914, 0.014639, 0.000171), "scale": Vector3(1.000015, 0.999969, 1.000016)},
	"DEF-lid.B.R": {"rot": Quaternion(0.398823, -0.202383, -0.276453, -0.850620), "pos": Vector3(-0.524220, -0.733894, -1.113436), "scale": Vector3(1.000009, 0.999982, 1.000008)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106856, 0.017455, 0.129168, 0.985694), "pos": Vector3(0.000289, 0.010068, -0.000258), "scale": Vector3(0.999996, 1.000010, 0.999995)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244340, 0.025405, 0.152456, 0.957293), "pos": Vector3(0.000419, 0.012901, -0.000048), "scale": Vector3(0.999996, 1.000005, 0.999998)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022245, 0.014029, 0.329836, 0.943672), "pos": Vector3(0.000033, 0.014894, 0.000504), "scale": Vector3(1.000027, 0.999944, 1.000028)},
	"DEF-lid.T.L": {"rot": Quaternion(-0.220152, 0.526696, 0.789193, 0.226492), "pos": Vector3(-0.440930, -0.796888, -1.040657), "scale": Vector3(0.999973, 1.000057, 0.999971)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143593, 0.034855, -0.359350, 0.921430), "pos": Vector3(-0.000695, 0.010978, 0.000483), "scale": Vector3(1.000000, 0.999972, 1.000029)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170141, 0.033703, -0.199057, 0.964517), "pos": Vector3(0.000343, 0.015826, 0.000671), "scale": Vector3(1.000003, 0.999994, 1.000004)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245827, 0.000170, -0.316608, 0.916149), "pos": Vector3(0.000446, 0.011327, 0.000269), "scale": Vector3(0.999987, 1.000028, 0.999984)},
	"DEF-lid.T.R": {"rot": Quaternion(0.449669, 0.321318, 0.813608, 0.180538), "pos": Vector3(-0.556959, -0.707556, -1.109436), "scale": Vector3(0.999958, 1.000084, 0.999958)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143593, -0.034859, 0.359364, 0.921425), "pos": Vector3(0.000169, 0.011566, 0.000723), "scale": Vector3(1.000002, 0.999950, 1.000047)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170140, -0.033701, 0.199043, 0.964520), "pos": Vector3(0.000113, 0.016843, 0.000025), "scale": Vector3(1.000003, 0.999996, 1.000000)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245831, -0.000169, 0.316607, 0.916148), "pos": Vector3(-0.000024, 0.011239, -0.000469), "scale": Vector3(0.999982, 1.000040, 0.999977)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.661561, 0.370303, -0.520163, -0.393246), "pos": Vector3(0.504218, 0.581518, 1.230442), "scale": Vector3(1.000004, 0.999991, 1.000004)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085829, 0.029628, 0.159594, 0.982998), "pos": Vector3(0.000045, 0.018407, 0.000978), "scale": Vector3(0.999992, 1.000018, 0.999990)},
	"DEF-lip.B.R": {"rot": Quaternion(0.259946, 0.663944, -0.618419, 0.330401), "pos": Vector3(0.504218, 0.581518, 1.230442), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085817, -0.029626, -0.159592, 0.983000), "pos": Vector3(0.000704, 0.018448, -0.000153), "scale": Vector3(1.000002, 0.999996, 1.000002)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.598525, 0.520761, -0.422807, -0.437962), "pos": Vector3(0.510005, 0.563217, 1.232354), "scale": Vector3(1.000003, 0.999994, 1.000003)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000428, -0.081716, 0.194742, 0.977445), "pos": Vector3(0.000530, 0.018935, 0.000867), "scale": Vector3(0.999994, 1.000013, 0.999992)},
	"DEF-lip.T.R": {"rot": Quaternion(0.204441, 0.796085, -0.495613, 0.280748), "pos": Vector3(0.510005, 0.563217, 1.232354), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000418, 0.081718, -0.194745, 0.977444), "pos": Vector3(0.000178, 0.019917, -0.000024), "scale": Vector3(0.999998, 1.000005, 0.999997)},
	"DEF-nose": {"rot": Quaternion(0.255419, 0.012617, -0.966726, 0.006562), "pos": Vector3(0.516014, -1.044115, -0.655341), "scale": Vector3(1.000004, 0.999991, 1.000004)},
	"DEF-nose.001": {"rot": Quaternion(-0.143633, 0.000000, -0.000000, 0.989631), "pos": Vector3(-0.000432, 0.030391, -0.000993), "scale": Vector3(0.999993, 1.000012, 0.999995)},
	"DEF-nose.002": {"rot": Quaternion(0.312824, -0.086577, 0.240386, -0.914801), "pos": Vector3(-0.523992, -0.864889, -1.078044), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.003": {"rot": Quaternion(0.257614, 0.000001, -0.000003, 0.966248), "pos": Vector3(-0.000740, 0.018819, -0.001074), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-nose.004": {"rot": Quaternion(0.254147, -0.111563, -0.960350, -0.026273), "pos": Vector3(0.511174, -1.127758, -0.641896), "scale": Vector3(0.999992, 1.000015, 0.999992)},
	"DEF-nose.L": {"rot": Quaternion(-0.000049, -0.177226, 0.008005, 0.984138), "pos": Vector3(-0.002072, 0.060652, 0.002840), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-nose.L.001": {"rot": Quaternion(0.151172, -0.010738, 0.858026, 0.490737), "pos": Vector3(-0.489478, -0.843785, -1.082394), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-nose.R": {"rot": Quaternion(-0.000049, 0.177226, -0.008005, 0.984138), "pos": Vector3(0.004019, 0.060065, 0.001046), "scale": Vector3(1.000002, 0.999998, 1.000002)},
	"DEF-nose.R.001": {"rot": Quaternion(-0.129872, 0.061411, 0.989623, -0.002732), "pos": Vector3(-0.525365, -0.821676, -1.082746), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.000000, 0.000001, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000002)},
	"DEF-palm.01.R": {"rot": Quaternion(0.000000, 0.000001, -0.000000, 1.000000), "pos": Vector3(0.000001, -0.000000, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000001, -0.000001, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000001, 0.000000, 0.000000), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-palm.04.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000001, -0.000001, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-palm.04.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000001, 0.000000), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-pelvis.L": {"rot": Quaternion(0.561576, 0.097824, -0.672834, -0.471549), "pos": Vector3(0.154257, -0.174172, -0.604872), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(0.377097, -0.220163, 0.766138, 0.471549), "pos": Vector3(-0.196917, -0.202463, -0.583295), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.426406, -0.210535, -0.039722, 0.878792), "pos": Vector3(0.001323, 0.269779, -0.000268), "scale": Vector3(1.101074, 0.919873, 1.014373)},
	"DEF-shin.L.001": {"rot": Quaternion(0.000052, -0.106915, 0.000066, 0.994268), "pos": Vector3(0.000185, 0.278535, -0.000232), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-shin.R": {"rot": Quaternion(0.810440, 0.151300, -0.178524, 0.537051), "pos": Vector3(-0.001568, 0.270668, -0.000710), "scale": Vector3(1.169800, 0.949833, 0.927658)},
	"DEF-shin.R.001": {"rot": Quaternion(0.000321, -0.564281, 0.000394, 0.825582), "pos": Vector3(0.001099, 0.280639, 0.001042), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-shoulder.L": {"rot": Quaternion(0.593004, -0.169755, -0.763335, -0.191962), "pos": Vector3(-0.455437, 0.319201, -0.966070), "scale": Vector3(0.998072, 0.999312, 1.002878)},
	"DEF-shoulder.R": {"rot": Quaternion(0.593003, -0.169755, 0.763335, 0.191962), "pos": Vector3(0.437065, -0.463183, -0.914356), "scale": Vector3(0.998071, 0.999312, 1.002878)},
	"DEF-spine": {"rot": Quaternion(0.477254, 0.853719, -0.185416, 0.094939), "pos": Vector3(0.027775, -0.010242, 0.314672), "scale": Vector3(1.184198, 1.169970, 1.169970)},
	"DEF-spine.001": {"rot": Quaternion(-0.406302, -0.019573, -0.086996, 0.909377), "pos": Vector3(0.000005, 0.148366, -0.000008), "scale": Vector3(0.939780, 1.132730, 0.939403)},
	"DEF-spine.002": {"rot": Quaternion(0.027686, 0.047335, 0.054905, 0.996985), "pos": Vector3(-0.000001, 0.140017, 0.000012), "scale": Vector3(1.008322, 0.825201, 1.017086)},
	"DEF-spine.003": {"rot": Quaternion(-0.017186, 0.197280, -0.086908, 0.976336), "pos": Vector3(0.000009, 0.115107, 0.000002), "scale": Vector3(0.964999, 0.997648, 0.980154)},
	"DEF-spine.004": {"rot": Quaternion(-0.110409, -0.141844, 0.048357, 0.982523), "pos": Vector3(-0.000000, 0.106378, -0.000022), "scale": Vector3(1.071754, 0.880471, 1.059820)},
	"DEF-spine.005": {"rot": Quaternion(-0.062576, 0.145027, -0.008259, 0.987412), "pos": Vector3(-0.000002, 0.067644, -0.000002), "scale": Vector3(1.002331, 0.993519, 1.005371)},
	"DEF-spine.006": {"rot": Quaternion(-0.156871, 0.001307, -0.013922, 0.987520), "pos": Vector3(0.000001, 0.067499, -0.000008), "scale": Vector3(0.852531, 1.022373, 0.871656)},
	"DEF-teeth.B": {"rot": Quaternion(0.043680, 0.180692, 0.949773, 0.251740), "pos": Vector3(0.499467, 0.808029, -1.077594), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(0.043680, 0.180689, 0.949774, 0.251740), "pos": Vector3(0.505836, 0.828227, -1.080912), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.239403, -0.253834, -0.936582, 0.032703), "pos": Vector3(0.343719, -0.942699, -0.646772), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.R": {"rot": Quaternion(0.256113, -0.206032, -0.932769, -0.147982), "pos": Vector3(0.594183, -0.945700, -0.492473), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(0.692954, -0.618404, -0.370521, 0.010269), "pos": Vector3(-0.048864, -0.651786, 0.405685), "scale": Vector3(0.785981, 0.990640, 0.792364)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000021, -0.238281, -0.000563, 0.971196), "pos": Vector3(0.001583, 0.269774, 0.000466), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-thigh.R": {"rot": Quaternion(0.265118, -0.689592, -0.534757, 0.410134), "pos": Vector3(0.135066, -0.425579, 0.525902), "scale": Vector3(0.765999, 1.044830, 0.770876)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.000230, 0.172912, 0.000922, 0.984937), "pos": Vector3(-0.002220, 0.270643, -0.000161), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.096042, 0.704722, 0.137340, 0.689406), "pos": Vector3(0.006391, 0.004816, 0.023382), "scale": Vector3(1.000127, 0.999852, 1.000019)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064849, -0.708029, -0.171975, 0.681846), "pos": Vector3(-0.000682, -0.002691, 0.015128), "scale": Vector3(1.000001, 0.999999, 0.999999)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.256678, 0.024065, -0.034228, 0.965591), "pos": Vector3(-0.001138, 0.091961, 0.001772), "scale": Vector3(0.999920, 0.999845, 1.000238)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.180729, -0.008202, 0.028844, 0.983076), "pos": Vector3(-0.001769, 0.093240, 0.000473), "scale": Vector3(0.999999, 0.999553, 1.000449)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.119483, -0.020150, -0.018187, 0.992465), "pos": Vector3(-0.000181, 0.033982, 0.000602), "scale": Vector3(0.999946, 1.000088, 0.999966)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.041447, 0.018714, 0.019733, 0.998771), "pos": Vector3(-0.000275, 0.033870, -0.000084), "scale": Vector3(1.000007, 0.999187, 1.000805)},
	"DEF-toe.L": {"rot": Quaternion(-0.000014, 0.982282, -0.187407, 0.000053), "pos": Vector3(0.000769, 0.148668, 0.000083), "scale": Vector3(1.000170, 0.941373, 1.071612)},
	"DEF-toe.R": {"rot": Quaternion(-0.000006, 0.982283, -0.187406, 0.000052), "pos": Vector3(0.000564, 0.148600, 0.000078), "scale": Vector3(1.000479, 1.011264, 0.988714)},
	"DEF-tongue": {"rot": Quaternion(0.249940, -0.687620, 0.679630, 0.053021), "pos": Vector3(0.494148, 0.577739, 1.205486), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179220, 0.000000, 0.000000, 0.983809), "pos": Vector3(-0.000507, 0.025457, 0.001896), "scale": Vector3(1.000001, 1.000000, 1.000002)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355450, 0.000000, -0.000000, 0.934695), "pos": Vector3(-0.001015, 0.032059, 0.002101), "scale": Vector3(0.999997, 1.000005, 0.999998)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.894476, -0.324056, 0.111203, -0.287289), "pos": Vector3(-0.500520, 0.181555, -0.918792), "scale": Vector3(0.917484, 0.917484, 0.917484)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000000, 0.044246, 0.000000, 0.999021), "pos": Vector3(-0.000054, 0.121429, 0.000042), "scale": Vector3(1.000003, 1.000003, 1.000003)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.840046, -0.524620, 0.045351, 0.130535), "pos": Vector3(0.345071, -0.554707, -0.924637), "scale": Vector3(1.109951, 0.647033, 1.076648)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0.000908, 0.009440, -0.003394, 0.999949), "pos": Vector3(0.000415, 0.127605, -0.000135), "scale": Vector3(0.999612, 0.999612, 0.999612)},
	"MCH-eye.L": {"rot": Quaternion(0.002290, -0.000001, 0.022724, 0.999739), "pos": Vector3(0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-eye.R": {"rot": Quaternion(0.002290, 0.000001, -0.022724, 0.999739), "pos": Vector3(-0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.956095, -0.000000, 0.000000, 0.293056), "pos": Vector3(-0.000000, 0.010986, 0.066326), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.956095, -0.000000, 0.000000, 0.293055), "pos": Vector3(-0.000000, 0.010986, 0.066326), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine": {"rot": Quaternion(-0.785633, 0.000000, 0.000000, 0.618692), "pos": Vector3(0.000000, -0.105659, 0.003599), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine.001": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.065223, 0.126200), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine.002": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000053, -0.065453, 0.145214), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-spine.003": {"rot": Quaternion(-0.641567, -0.000000, -0.000000, 0.767067), "pos": Vector3(0.000058, 0.114779, 0.000981), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-thigh_tweak.L": {"rot": Quaternion(0.943991, 0.002330, -0.000910, 0.329961), "pos": Vector3(0.102390, 0.069326, 0.018330), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-thigh_tweak.R": {"rot": Quaternion(0.943991, -0.002345, 0.000916, 0.329961), "pos": Vector3(-0.102390, 0.069326, 0.018330), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"MCH-torso.parent": {"rot": Quaternion(-0.707107, 0.000000, 0.000000, 0.707107), "pos": Vector3(0.000000, 1.123403, -0.006307), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-breast.L": {"rot": Quaternion(-0.024750, 0.404944, 0.913998, 0.003777), "pos": Vector3(0.090529, 0.101775, -0.048059), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-breast.R": {"rot": Quaternion(-0.024750, -0.404944, -0.913999, 0.003777), "pos": Vector3(-0.090529, 0.101775, -0.048059), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-ear.L": {"rot": Quaternion(0.013792, -0.098521, -0.078542, 0.991935), "pos": Vector3(0.136241, -0.016288, 0.054135), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-ear.R": {"rot": Quaternion(0.013792, 0.098521, 0.078542, 0.991935), "pos": Vector3(-0.136241, -0.016288, 0.054135), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-eye.L": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-eye.R": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.036917, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-face": {"rot": Quaternion(-0.022897, -0.000000, -0.000000, 0.999738), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-jaw_master": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-nose_master": {"rot": Quaternion(-0.000000, 0.705846, 0.708365, 0.000000), "pos": Vector3(-0.000000, -0.038604, 0.201443), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.01.L": {"rot": Quaternion(0.012483, 0.735519, 0.073815, 0.673355), "pos": Vector3(-0.002314, 0.025082, 0.014049), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.01.R": {"rot": Quaternion(0.012482, -0.735520, -0.073815, 0.673355), "pos": Vector3(0.003245, 0.025183, 0.014883), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.02.L": {"rot": Quaternion(-0.003358, 0.740178, -0.008756, 0.672345), "pos": Vector3(-0.006164, 0.028790, -0.000313), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.02.R": {"rot": Quaternion(-0.003358, -0.740178, 0.008756, 0.672345), "pos": Vector3(0.006340, 0.028563, 0.000650), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.03.L": {"rot": Quaternion(-0.026702, 0.705052, -0.051861, 0.706752), "pos": Vector3(-0.007112, 0.028420, -0.013941), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.03.R": {"rot": Quaternion(-0.026702, -0.705052, 0.051861, 0.706752), "pos": Vector3(0.006543, 0.027900, -0.013089), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.04.L": {"rot": Quaternion(-0.035085, 0.741244, -0.079435, 0.665594), "pos": Vector3(-0.006615, 0.026137, -0.027159), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-palm.04.R": {"rot": Quaternion(-0.035085, -0.741244, 0.079435, 0.665594), "pos": Vector3(0.005309, 0.025342, -0.026534), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-pelvis.L": {"rot": Quaternion(-0.201099, -0.901563, -0.266767, 0.274917), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-pelvis.R": {"rot": Quaternion(-0.201099, 0.901563, 0.266767, 0.274916), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-shoulder.L": {"rot": Quaternion(-0.424921, -0.424921, -0.565192, 0.565192), "pos": Vector3(0.031147, 0.116327, 0.001456), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-shoulder.R": {"rot": Quaternion(-0.424921, 0.424921, 0.565192, 0.565192), "pos": Vector3(-0.031147, 0.116327, 0.001455), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.003": {"rot": Quaternion(0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.004": {"rot": Quaternion(0.230553, -0.000100, 0.000434, 0.973060), "pos": Vector3(0.000060, 0.106368, -0.001678), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.005": {"rot": Quaternion(-0.030990, 0.000011, -0.000446, 0.999520), "pos": Vector3(0.000000, 0.067644, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.006": {"rot": Quaternion(-0.012174, 0.000000, -0.000000, 0.999926), "pos": Vector3(-0.000000, 0.067500, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-teeth.B": {"rot": Quaternion(0.884117, 0.000000, -0.000000, 0.467266), "pos": Vector3(-0.000000, 0.146239, -0.054980), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-teeth.T": {"rot": Quaternion(-0.705847, -0.000000, -0.000000, 0.708365), "pos": Vector3(-0.000000, -0.049155, 0.200425), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.002": {"rot": Quaternion(0.150532, 0.122078, 0.013973, 0.980939), "pos": Vector3(0.001420, 0.119948, 0.001278), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(0.018479, -0.057482, 0.197502, 0.978441), "pos": Vector3(0.000981, 0.203857, 0.000718), "scale": Vector3(1.160272, 1.096748, 1.232896)},
	"breast.R.002": {"rot": Quaternion(0.151754, -0.123241, -0.013834, 0.980607), "pos": Vector3(-0.001000, 0.120489, -0.000931), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(0.018551, 0.057179, -0.197528, 0.978452), "pos": Vector3(0.000688, 0.204047, -0.000205), "scale": Vector3(1.000602, 0.945820, 1.063233)},
	"eye_master.L": {"rot": Quaternion(0.021752, 0.705442, 0.707958, 0.025959), "pos": Vector3(0.058004, 0.036022, 0.167555), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"eye_master.R": {"rot": Quaternion(0.021752, -0.705442, -0.707958, 0.025958), "pos": Vector3(-0.058004, 0.036022, 0.167555), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"jaw_master": {"rot": Quaternion(0.956095, -0.000000, 0.000000, 0.293056), "pos": Vector3(-0.000000, 0.010987, 0.066326), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk": {"rot": Quaternion(0.902277, -0.000000, -0.000000, 0.431156), "pos": Vector3(0.000000, 0.000000, -0.016157), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk.001": {"rot": Quaternion(0.785633, -0.000000, -0.000000, 0.618692), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk.002": {"rot": Quaternion(0.641567, 0.000000, 0.000000, 0.767067), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"spine_fk.003": {"rot": Quaternion(0.579213, 0.000000, 0.000000, 0.815176), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"thigh_tweak.L": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.006017, 0.002165, -0.000270), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"thigh_tweak.R": {"rot": Quaternion(0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.006017, 0.002165, -0.000270), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"torso": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, -0.148370, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine.003": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
}


## Postura base (dicionario osso -> {"rot","pos"}) para o palco aplicar.
func base_pose() -> Dictionary:
	return BASE_POSE


## Parceiro masculino na pose (delta sobre o repouso do male.glb,
## medido no hibana_blow.blend, frame base 660): 177 ossos (171 DEF + 6 nao-DEF
## com peso de pele). O no do modelo fica na identidade — o
## deslocamento relativo a Hibana esta nos locais dos ossos.
## RE-DERIVADO sem shear (2026-12-12, frente corpo-dele): rotacoes globais ja
## eram as do Blender (polar p50 0,0 deg) e origens = Blender+translacao
## (+levantamentos deliberados); a doenca era so a anisotropia da base global
## (sv p50 1.56, shear p90 0.43). Base global alvo =
## magnitude_geometrica * polar(base antiga): sv -> 1,000, shear -> 0, origens
## e volume preservados, escala local uniforme. Ver
## scratch/corpo-dele-reconstrucao/CORPO_DELE_CLEAN_REPORT.md.
## BLOW peca x pelve: subarvore DEF-spine levantada rigida
## (+0,113/+0,256/-0,017) ate pelve == base da peca (0 mm; padrao das outras
## 5 poses — no source a base flutua 270 mm sobre a pelve dele); pes
## re-plantados por IK de 2 ossos nas posicoes atuais (comprimentos
## preservados); maos sobem com o corpo (precedente ride). Peca/boca intactas.
const MALE_BASE_POSE := {
	"DEF-breast.L": {"rot": Quaternion(0.089428, 0.074602, 0.644751, 0.755469), "pos": Vector3(0.368302, -0.624308, -0.781503), "scale": Vector3(1.244664, 1.244664, 1.244664)},
	"DEF-breast.R": {"rot": Quaternion(0.099579, 0.074602, 0.643261, 0.755469), "pos": Vector3(0.228547, -0.428400, -0.784459), "scale": Vector3(1.244665, 1.244665, 1.244665)},
	"DEF-brow.B.L": {"rot": Quaternion(0.384604, 0.912274, 0.130245, 0.053598), "pos": Vector3(-0.180948, -0.694354, -0.744450), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.251224, 0.004433, 0.019266, 0.967727), "pos": Vector3(-0.000001, 0.026927, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.304004, 0.009493, 0.060800, 0.950681), "pos": Vector3(-0.000000, 0.025907, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.206731, 0.003957, 0.071060, 0.975806), "pos": Vector3(0.000000, 0.015337, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.372391, 0.252246, 0.892905, -0.020412), "pos": Vector3(-0.141261, -0.668877, -0.678837), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.430761, 0.023108, -0.369070, 0.823225), "pos": Vector3(-0.161055, -0.631947, -0.544527), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.251223, -0.004433, -0.019268, 0.967727), "pos": Vector3(0.000001, 0.026926, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.304007, -0.009493, -0.060799, 0.950680), "pos": Vector3(-0.000001, 0.025907, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.206723, -0.003957, -0.071059, 0.975808), "pos": Vector3(0.000001, 0.015337, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.958564, 0.106014, 0.263395, 0.023235), "pos": Vector3(-0.135298, -0.650172, -0.618915), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.211215, 0.413586, -0.036969, 0.884855), "pos": Vector3(-0.193788, -0.726665, -0.736222), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.480100, 0.231712, -0.402729, 0.744058), "pos": Vector3(-0.200766, -0.668693, -0.762040), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230457, 0.001449, 0.250759, 0.940217), "pos": Vector3(0.000000, 0.068701, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.875618, -0.089461, -0.192877, 0.433691), "pos": Vector3(-0.123415, -0.654214, -0.682927), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.067584, 0.942637, -0.065265, 0.320326), "pos": Vector3(-0.173332, -0.662490, -0.530635), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-brow.T.R.001": {"rot": Quaternion(-0.268579, -0.586568, 0.715037, -0.269306), "pos": Vector3(-0.178797, -0.599772, -0.541254), "scale": Vector3(1.118334, 1.118334, 1.118334)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230460, -0.001449, -0.250760, 0.940216), "pos": Vector3(0.000000, 0.068701, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.R.003": {"rot": Quaternion(-0.127032, -0.143929, 0.978986, 0.068807), "pos": Vector3(-0.117860, -0.636785, -0.627093), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.734999, 0.335816, 0.152942, 0.568870), "pos": Vector3(-0.129912, -0.780917, -0.644855), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666128, 0.000000, 0.080985, 0.741428), "pos": Vector3(-0.000001, 0.085694, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.175458, 0.790380, 0.544177, 0.219965), "pos": Vector3(-0.123975, -0.762289, -0.585181), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666127, -0.000000, -0.080985, 0.741428), "pos": Vector3(0.000000, 0.085694, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.L": {"rot": Quaternion(-0.171778, 0.217995, 0.857867, -0.432476), "pos": Vector3(-0.193788, -0.726665, -0.736222), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371601, 0.000001, 0.522111, 0.767667), "pos": Vector3(0.000002, 0.058251, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.863651, 0.339409, -0.372648, 0.006426), "pos": Vector3(-0.173332, -0.662490, -0.530635), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.371600, -0.000000, -0.522112, 0.767667), "pos": Vector3(-0.000001, 0.058251, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin": {"rot": Quaternion(0.554217, 0.236362, 0.701008, -0.381529), "pos": Vector3(-0.143332, 0.353026, 1.003436), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-chin.001": {"rot": Quaternion(-0.505837, 0.000000, -0.000000, 0.862629), "pos": Vector3(-0.000000, 0.018714, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.L": {"rot": Quaternion(-0.526525, 0.000000, 0.288905, 0.799566), "pos": Vector3(-0.000001, 0.069996, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-chin.R": {"rot": Quaternion(-0.526525, 0.000001, -0.288905, 0.799566), "pos": Vector3(0.000001, 0.069995, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L": {"rot": Quaternion(-0.244754, 0.705127, -0.071627, 0.661635), "pos": Vector3(-0.390732, -0.831545, -0.672338), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.603247, 0.623161, 0.108475, 0.485795), "pos": Vector3(-0.401147, -0.795358, -0.690012), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-ear.L.002": {"rot": Quaternion(0.917232, -0.182059, -0.352132, 0.039287), "pos": Vector3(-0.424043, -0.788717, -0.702056), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517756, 0.000000, -0.192014, 0.833702), "pos": Vector3(-0.000001, 0.033812, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.L.004": {"rot": Quaternion(0.443235, 0.519928, -0.348253, 0.641823), "pos": Vector3(-0.414032, -0.840900, -0.677646), "scale": Vector3(1.118334, 1.118334, 1.118334)},
	"DEF-ear.R": {"rot": Quaternion(0.007534, 0.740119, -0.120021, 0.661636), "pos": Vector3(-0.125790, -0.682503, -0.554472), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.135696, 0.713547, 0.298960, 0.618919), "pos": Vector3(-0.118719, -0.642107, -0.561447), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.302730, 0.328280, 0.859671, 0.248097), "pos": Vector3(-0.133776, -0.621156, -0.554538), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517760, 0.000001, 0.192018, 0.833699), "pos": Vector3(0.000000, 0.033812, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R.004": {"rot": Quaternion(-0.251135, -0.441104, 0.741446, -0.438881), "pos": Vector3(-0.148178, -0.676712, -0.543341), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-eye.L": {"rot": Quaternion(0.121660, -0.109632, 0.731723, 0.661635), "pos": Vector3(0.255612, -0.762074, -0.755784), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-eye.R": {"rot": Quaternion(0.122956, -0.108029, 0.731745, 0.661635), "pos": Vector3(0.146970, -0.647051, -0.717198), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000001, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000001, 0.043890, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000001, 0.043890, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(0.122310, -0.088837, 0.734430, 0.661635), "pos": Vector3(0.260666, -0.780711, -0.734742), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-eye_master.R": {"rot": Quaternion(0.122311, -0.088837, 0.734429, 0.661635), "pos": Vector3(0.142663, -0.667319, -0.699271), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.124854, -0.029069, -0.042040, 0.990858), "pos": Vector3(-0.015274, 0.057604, 0.003428), "scale": Vector3(1.000216, 1.000216, 1.000216)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.114332, 0.025821, 0.044495, 0.992110), "pos": Vector3(0.009792, 0.060208, -0.003224), "scale": Vector3(0.999435, 0.999435, 0.999435)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.096698, 0.007707, -0.013578, 0.995191), "pos": Vector3(-0.008291, 0.043153, 0.003192), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.092618, -0.011336, 0.013778, 0.995542), "pos": Vector3(0.005270, 0.043723, 0.000148), "scale": Vector3(0.999589, 0.999589, 0.999589)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.023779, 0.006067, 0.008582, 0.999662), "pos": Vector3(-0.003887, 0.023268, 0.000868), "scale": Vector3(0.999973, 0.999973, 0.999973)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.021497, -0.004479, -0.009021, 0.999718), "pos": Vector3(0.002549, 0.024209, -0.000743), "scale": Vector3(0.999960, 0.999960, 0.999960)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.062752, -0.081576, 0.060826, 0.992828), "pos": Vector3(-0.012300, 0.055706, 0.002554), "scale": Vector3(1.000362, 1.000362, 1.000362)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.053007, 0.077999, -0.058110, 0.993846), "pos": Vector3(0.007768, 0.059161, -0.003917), "scale": Vector3(1.000193, 1.000193, 1.000193)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.079990, 0.027272, -0.022600, 0.996166), "pos": Vector3(-0.009282, 0.051448, 0.004843), "scale": Vector3(0.999971, 0.999971, 0.999971)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.078094, -0.028128, 0.021933, 0.996308), "pos": Vector3(0.006385, 0.052220, 0.000644), "scale": Vector3(0.999734, 0.999734, 0.999734)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.014273, -0.024401, 0.004720, 0.999589), "pos": Vector3(-0.003366, 0.020873, 0.001055), "scale": Vector3(0.999926, 0.999926, 0.999926)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.013230, 0.024173, -0.004936, 0.999608), "pos": Vector3(0.002321, 0.021723, -0.000441), "scale": Vector3(0.999879, 0.999879, 0.999879)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.032975, -0.070749, 0.152364, 0.985237), "pos": Vector3(-0.002905, 0.049634, 0.001328), "scale": Vector3(0.999561, 0.999561, 0.999561)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.023079, 0.070207, -0.148773, 0.986106), "pos": Vector3(0.000896, 0.053246, -0.003369), "scale": Vector3(0.999633, 0.999633, 0.999633)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.089069, -0.041167, 0.040059, 0.994368), "pos": Vector3(-0.006047, 0.037119, 0.003641), "scale": Vector3(0.999860, 0.999860, 0.999860)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.085892, 0.036482, -0.042414, 0.994733), "pos": Vector3(0.004162, 0.037777, 0.000602), "scale": Vector3(0.998718, 0.998718, 0.998718)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.005783, -0.033356, 0.015633, 0.999305), "pos": Vector3(-0.002578, 0.016423, 0.001341), "scale": Vector3(0.999880, 0.999880, 0.999880)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.003202, 0.035903, -0.015296, 0.999233), "pos": Vector3(0.001911, 0.017062, -0.000056), "scale": Vector3(0.999858, 0.999858, 0.999858)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041390, -0.017552, 0.122463, 0.991454), "pos": Vector3(-0.007369, 0.052268, 0.002749), "scale": Vector3(1.000265, 1.000265, 1.000265)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.031302, 0.015220, -0.120072, 0.992155), "pos": Vector3(0.004747, 0.055950, -0.003249), "scale": Vector3(1.000117, 1.000117, 1.000117)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.089038, -0.003781, 0.005002, 0.996009), "pos": Vector3(-0.009029, 0.051263, 0.004768), "scale": Vector3(0.999995, 0.999995, 0.999995)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.086420, 0.000996, -0.006073, 0.996240), "pos": Vector3(0.006199, 0.052129, 0.000607), "scale": Vector3(0.999408, 0.999408, 0.999408)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.015481, -0.059697, 0.006827, 0.998073), "pos": Vector3(-0.003193, 0.019841, 0.001205), "scale": Vector3(0.999512, 0.999512, 0.999512)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.014177, 0.060165, -0.006506, 0.998067), "pos": Vector3(0.002276, 0.020659, -0.000316), "scale": Vector3(0.999208, 0.999208, 0.999208)},
	"DEF-foot.L": {"rot": Quaternion(-0.511873, 0.236825, 0.067618, 0.822999), "pos": Vector3(-0.000798, 0.197012, 0.001318), "scale": Vector3(1.033677, 1.033677, 1.033677)},
	"DEF-foot.R": {"rot": Quaternion(-0.503665, -0.164109, -0.143706, 0.835906), "pos": Vector3(0.000728, 0.198569, 0.001840), "scale": Vector3(1.033736, 1.033736, 1.033736)},
	"DEF-forearm.L": {"rot": Quaternion(0.438121, 0.042875, -0.009592, 0.897842), "pos": Vector3(0.000354, 0.147632, 0.000686), "scale": Vector3(1.014954, 1.014954, 1.014954)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.000765, 0.098118, -0.000744, 0.995174), "pos": Vector3(0.001328, 0.127084, 0.001172), "scale": Vector3(1.060683, 1.060683, 1.060683)},
	"DEF-forearm.R": {"rot": Quaternion(0.274256, -0.022092, 0.002941, 0.961398), "pos": Vector3(-0.001453, 0.152247, 0.002135), "scale": Vector3(1.017048, 1.017048, 1.017048)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.007405, -0.126931, -0.009875, 0.991835), "pos": Vector3(0.000033, 0.128489, 0.000285), "scale": Vector3(1.092516, 1.092516, 1.092516)},
	"DEF-forehead.L": {"rot": Quaternion(0.985124, 0.046835, -0.056834, 0.155262), "pos": Vector3(-0.128669, -0.608927, -0.697294), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.962051, 0.087338, -0.172460, 0.192580), "pos": Vector3(-0.146279, -0.618599, -0.734051), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.876897, -0.055845, -0.458889, 0.131735), "pos": Vector3(-0.201533, -0.636704, -0.771455), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-forehead.R": {"rot": Quaternion(0.053034, 0.140257, 0.987591, -0.046685), "pos": Vector3(-0.122978, -0.591073, -0.640099), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-forehead.R.001": {"rot": Quaternion(-0.047012, 0.094119, 0.987668, -0.115947), "pos": Vector3(-0.133125, -0.577332, -0.601851), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-forehead.R.002": {"rot": Quaternion(-0.369730, 0.140218, 0.915781, -0.070600), "pos": Vector3(-0.179652, -0.568062, -0.551562), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-hand.L": {"rot": Quaternion(-0.161468, 0.094938, 0.479464, 0.857338), "pos": Vector3(0.000816, 0.119812, 0.001493), "scale": Vector3(1.057203, 1.057203, 1.057203)},
	"DEF-hand.R": {"rot": Quaternion(-0.067326, -0.127352, -0.388969, 0.909918), "pos": Vector3(-0.001988, 0.117571, 0.002268), "scale": Vector3(1.024285, 1.024285, 1.024285)},
	"DEF-jaw": {"rot": Quaternion(-0.386904, -0.465432, -0.575023, 0.550479), "pos": Vector3(-0.199739, 0.350794, 0.997228), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-jaw.L": {"rot": Quaternion(-0.042576, -0.731413, -0.016237, 0.680411), "pos": Vector3(-0.250408, 0.200046, 1.070299), "scale": Vector3(1.118334, 1.118334, 1.118334)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298708, -0.000000, 0.157656, 0.941232), "pos": Vector3(0.000001, 0.055257, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.188097, -0.708952, -0.227993, 0.640333), "pos": Vector3(-0.228491, 0.263303, 0.848400), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298708, 0.000000, -0.157656, 0.941232), "pos": Vector3(-0.000001, 0.055256, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(-0.122311, -0.662720, -0.328756, 0.661635), "pos": Vector3(-0.239449, 0.231675, 0.959349), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-lid.B.L": {"rot": Quaternion(0.558540, -0.305285, 0.734810, -0.234281), "pos": Vector3(0.202610, -0.758231, -0.733406), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097237, -0.016501, -0.126261, 0.987082), "pos": Vector3(-0.000000, 0.012512, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224859, -0.023278, -0.148976, 0.962654), "pos": Vector3(-0.000000, 0.016664, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022738, -0.014685, -0.315984, 0.948378), "pos": Vector3(-0.000001, 0.019080, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.124484, 0.571442, 0.012891, 0.811043), "pos": Vector3(0.089759, -0.696611, -0.714131), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097244, 0.016501, 0.126272, 0.987080), "pos": Vector3(-0.000001, 0.012511, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224860, 0.023279, 0.148970, 0.962655), "pos": Vector3(0.000000, 0.016663, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022742, 0.014686, 0.315989, 0.948377), "pos": Vector3(0.000000, 0.019080, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L": {"rot": Quaternion(0.153832, 0.639614, 0.605501, 0.447881), "pos": Vector3(0.218757, -0.816777, -0.744112), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145646, 0.031517, -0.342100, 0.927772), "pos": Vector3(0.000000, 0.013585, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158858, 0.029528, -0.159887, 0.973822), "pos": Vector3(-0.000001, 0.021753, -0.000001), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.244101, -0.002721, -0.303537, 0.921017), "pos": Vector3(0.000000, 0.014575, 0.000001), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-lid.T.R": {"rot": Quaternion(0.773123, 0.073524, 0.528514, 0.342854), "pos": Vector3(0.094497, -0.640508, -0.688972), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145649, -0.031516, 0.342103, 0.927771), "pos": Vector3(-0.000001, 0.013584, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158856, -0.029526, 0.159876, 0.973824), "pos": Vector3(0.000001, 0.021754, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.244102, 0.002719, 0.303552, 0.921012), "pos": Vector3(0.000000, 0.014573, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.L": {"rot": Quaternion(0.834544, -0.103952, 0.163334, 0.515802), "pos": Vector3(-0.112558, 0.297546, 0.990659), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.087979, 0.029606, 0.163551, 0.982158), "pos": Vector3(0.000000, 0.015501, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.105830, 0.731414, -0.673643, -0.006171), "pos": Vector3(-0.112558, 0.297546, 0.990659), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087988, -0.029607, -0.163557, 0.982156), "pos": Vector3(0.000000, 0.015501, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.L": {"rot": Quaternion(0.729434, -0.218874, 0.111773, 0.638378), "pos": Vector3(-0.105380, 0.279619, 0.986259), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002950, -0.082348, 0.196997, 0.976935), "pos": Vector3(-0.000001, 0.016616, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.097770, 0.830943, -0.534687, -0.118677), "pos": Vector3(-0.105380, 0.279619, 0.986259), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002948, 0.082348, -0.196998, 0.976935), "pos": Vector3(0.000001, 0.016617, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose": {"rot": Quaternion(-0.623789, -0.060334, 0.737319, -0.252206), "pos": Vector3(-0.122872, -0.685254, -0.642377), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-nose.001": {"rot": Quaternion(-0.148098, -0.000000, 0.000001, 0.988973), "pos": Vector3(0.000000, 0.021988, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.002": {"rot": Quaternion(-0.285514, 0.433152, -0.514878, 0.682467), "pos": Vector3(0.089236, -0.790593, -0.701949), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-nose.003": {"rot": Quaternion(0.262769, 0.000001, -0.000002, 0.964859), "pos": Vector3(0.000000, 0.015603, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.004": {"rot": Quaternion(-0.653093, 0.044112, 0.738467, -0.161835), "pos": Vector3(-0.108565, -0.751041, -0.623266), "scale": Vector3(1.118334, 1.118334, 1.118334)},
	"DEF-nose.L": {"rot": Quaternion(-0.023360, -0.176837, 0.035903, 0.983308), "pos": Vector3(0.000000, 0.045920, 0.000001), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"DEF-nose.L.001": {"rot": Quaternion(0.341627, 0.034813, 0.512641, 0.786943), "pos": Vector3(0.119911, -0.800033, -0.724411), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-nose.R": {"rot": Quaternion(-0.023362, 0.176837, -0.035903, 0.983308), "pos": Vector3(0.000000, 0.045920, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.R.001": {"rot": Quaternion(0.153136, 0.093989, 0.897698, 0.402311), "pos": Vector3(0.116404, -0.764792, -0.713386), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.002468, -0.018115, 0.000029, 0.999833), "pos": Vector3(-0.004443, -0.001101, 0.001599), "scale": Vector3(0.999519, 0.999519, 0.999519)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.009887, 0.011217, -0.000734, 0.999888), "pos": Vector3(0.002814, -0.000533, -0.000428), "scale": Vector3(0.999881, 0.999881, 0.999881)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.000221, -0.014815, 0.003280, 0.999885), "pos": Vector3(-0.002818, -0.003581, 0.000714), "scale": Vector3(1.000342, 1.000342, 1.000342)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.009706, 0.013227, -0.001007, 0.999865), "pos": Vector3(0.001875, -0.002606, -0.000963), "scale": Vector3(1.000259, 1.000259, 1.000259)},
	"DEF-palm.03.L": {"rot": Quaternion(0.002684, -0.007284, 0.006167, 0.999951), "pos": Vector3(-0.000677, -0.004968, 0.000089), "scale": Vector3(0.998584, 0.998584, 0.998584)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.007385, 0.007344, -0.002136, 0.999943), "pos": Vector3(0.000556, -0.003893, -0.001105), "scale": Vector3(0.999978, 0.999978, 0.999978)},
	"DEF-palm.04.L": {"rot": Quaternion(0.004809, -0.008860, 0.007534, 0.999921), "pos": Vector3(0.001530, -0.005663, -0.000694), "scale": Vector3(0.998083, 0.998083, 0.998083)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.006227, 0.013895, -0.002312, 0.999881), "pos": Vector3(-0.001146, -0.004630, -0.001261), "scale": Vector3(0.999967, 0.999967, 0.999967)},
	"DEF-pelvis.L": {"rot": Quaternion(0.388484, 0.454847, 0.545886, 0.586688), "pos": Vector3(-0.217444, -0.613584, -0.656125), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-pelvis.R": {"rot": Quaternion(0.257277, 0.727068, 0.246939, 0.586688), "pos": Vector3(-0.159754, -0.772592, -0.481505), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-shin.L": {"rot": Quaternion(0.726109, 0.012609, 0.075464, 0.683309), "pos": Vector3(0.000000, 0.181753, 0.000000), "scale": Vector3(1.000586, 1.000586, 1.000586)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.008781, 0.275134, -0.002352, 0.961363), "pos": Vector3(-0.000041, 0.197049, -0.002041), "scale": Vector3(1.000213, 1.000213, 1.000213)},
	"DEF-shin.R": {"rot": Quaternion(0.588238, 0.064862, 0.030576, 0.805502), "pos": Vector3(-0.000000, 0.218486, -0.000000), "scale": Vector3(1.001191, 1.001191, 1.001191)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.007244, -0.215841, 0.001085, 0.976401), "pos": Vector3(0.000084, 0.198603, -0.000927), "scale": Vector3(1.000131, 1.000131, 1.000131)},
	"DEF-shoulder.L": {"rot": Quaternion(0.109126, -0.094506, 0.639082, 0.755469), "pos": Vector3(-0.635539, -0.281842, -0.720043), "scale": Vector3(1.244664, 1.244664, 1.244664)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.109126, 0.094506, 0.639082, 0.755469), "pos": Vector3(0.582990, 0.247634, -0.722402), "scale": Vector3(1.244664, 1.244664, 1.244664)},
	"DEF-spine": {"rot": Quaternion(0.365108, 0.332669, 0.632462, 0.596673), "pos": Vector3(0.335990, 0.525100, 0.405773), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-spine.001": {"rot": Quaternion(-0.192380, -0.015388, -0.068396, 0.978813), "pos": Vector3(-0.000000, 0.161688, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine.002": {"rot": Quaternion(0.026420, -0.022231, -0.037586, 0.998697), "pos": Vector3(0.000000, 0.191307, 0.000000), "scale": Vector3(1.028166, 1.028166, 1.028166)},
	"DEF-spine.003": {"rot": Quaternion(0.169772, 0.001527, 0.010285, 0.985428), "pos": Vector3(-0.000949, 0.176571, -0.000635), "scale": Vector3(1.096425, 1.096425, 1.096425)},
	"DEF-spine.004": {"rot": Quaternion(0.189147, 0.001935, 0.005837, 0.981929), "pos": Vector3(-0.000720, 0.108289, -0.004860), "scale": Vector3(0.892779, 0.892779, 0.892779)},
	"DEF-spine.005": {"rot": Quaternion(-0.013544, 0.086404, -0.002460, 0.996165), "pos": Vector3(0.000171, 0.086311, 0.002058), "scale": Vector3(1.000025, 1.000025, 1.000025)},
	"DEF-spine.006": {"rot": Quaternion(0.083794, 0.052098, -0.127464, 0.986923), "pos": Vector3(0.000004, 0.093100, -0.000376), "scale": Vector3(1.000412, 1.000412, 1.000412)},
	"DEF-teeth.B": {"rot": Quaternion(-0.122310, 0.088837, 0.734430, 0.661635), "pos": Vector3(-0.122332, 0.763918, -0.721527), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-teeth.T": {"rot": Quaternion(-0.122310, 0.088837, 0.734430, 0.661635), "pos": Vector3(-0.118254, 0.777832, -0.719685), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-temple.L": {"rot": Quaternion(-0.663541, 0.184838, 0.709178, -0.150383), "pos": Vector3(-0.248256, -0.685353, -0.764048), "scale": Vector3(1.118334, 1.118334, 1.118334)},
	"DEF-temple.R": {"rot": Quaternion(-0.666017, 0.071404, 0.742228, -0.020502), "pos": Vector3(-0.224142, -0.609704, -0.521707), "scale": Vector3(1.118334, 1.118334, 1.118334)},
	"DEF-thigh.L": {"rot": Quaternion(0.787648, 0.417294, -0.257370, 0.373145), "pos": Vector3(0.079649, 0.075817, 0.019652), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.195895, 0.000000, 0.980625), "pos": Vector3(0.000000, 0.181753, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.848821, -0.245022, 0.108023, 0.455850), "pos": Vector3(-0.079649, 0.075816, 0.019653), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.000000, 0.220790, 0.000000, 0.975321), "pos": Vector3(-0.000000, 0.218486, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.069889, 0.691547, 0.173435, 0.697709), "pos": Vector3(-0.005270, -0.001902, 0.014801), "scale": Vector3(0.994527, 0.994527, 0.994527)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.075785, -0.699536, -0.162497, 0.691738), "pos": Vector3(0.002755, -0.001693, 0.012459), "scale": Vector3(0.998725, 0.998725, 0.998725)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.192863, 0.017326, -0.031226, 0.980576), "pos": Vector3(-0.006202, 0.084453, -0.015539), "scale": Vector3(0.999471, 0.999471, 0.999471)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.195553, -0.013346, 0.025839, 0.980262), "pos": Vector3(0.000723, 0.082283, -0.009974), "scale": Vector3(1.000003, 1.000003, 1.000003)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.059227, -0.018327, -0.018566, 0.997904), "pos": Vector3(-0.000824, 0.026380, -0.004491), "scale": Vector3(0.999825, 0.999825, 0.999825)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.057910, 0.016526, 0.019503, 0.997994), "pos": Vector3(-0.000870, 0.027035, -0.002930), "scale": Vector3(0.999842, 0.999842, 0.999842)},
	"DEF-toe.L": {"rot": Quaternion(-0.013451, 0.988889, -0.148037, 0.001427), "pos": Vector3(-0.002224, 0.100085, 0.003271), "scale": Vector3(0.988741, 0.988741, 0.988741)},
	"DEF-toe.R": {"rot": Quaternion(0.008342, 0.988253, -0.152595, -0.001481), "pos": Vector3(0.001431, 0.100127, 0.002034), "scale": Vector3(0.986848, 0.986848, 0.986848)},
	"DEF-tongue": {"rot": Quaternion(0.566890, -0.554093, 0.490163, 0.362432), "pos": Vector3(-0.135053, 0.297343, 0.988380), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185163, -0.000000, 0.000000, 0.982708), "pos": Vector3(0.000000, 0.019861, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360017, 0.000000, 0.000000, 0.932946), "pos": Vector3(-0.000000, 0.026374, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.179237, -0.584620, 0.748950, -0.255280), "pos": Vector3(0.138499, 0.270364, 0.012335), "scale": Vector3(0.972607, 0.972607, 0.972607)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000000, 0.044662, 0.000000, 0.999002), "pos": Vector3(0.000415, 0.147634, 0.000654), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.050580, -0.434967, 0.860527, 0.260266), "pos": Vector3(-0.146525, 0.260647, 0.013383), "scale": Vector3(0.972607, 0.972607, 0.972607)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0.000000, -0.021489, -0.000000, 0.999769), "pos": Vector3(-0.001546, 0.152248, 0.002072), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035072, 0.122044, 0.981821), "pos": Vector3(-0.000083, 0.050598, 0.000003), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(-0.060100, -0.032746, 0.812326, 0.579173), "pos": Vector3(0.198152, -0.597248, -0.740538), "scale": Vector3(1.244666, 1.244666, 1.244666)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035071, -0.122044, 0.981821), "pos": Vector3(0.000099, 0.050622, -0.000006), "scale": Vector3(0.999999, 0.999999, 0.999999)},
	"breast.R.004": {"rot": Quaternion(-0.030075, -0.053009, 0.442019, 0.894933), "pos": Vector3(0.059063, -0.401339, -0.740818), "scale": Vector3(1.244668, 1.244668, 1.244668)},
	"butt.l": {"rot": Quaternion(0.117371, 0.935166, 0.329649, -0.054962), "pos": Vector3(0.104472, 0.560575, 0.773218), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"butt.r": {"rot": Quaternion(0.024214, -0.325472, -0.191936, 0.925550), "pos": Vector3(0.293599, 0.619165, 0.577440), "scale": Vector3(1.118335, 1.118335, 1.118335)},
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
	if frame >= HEAD_STOP_FRAME:
		return 1.0
	var phase := _loop_phase(frame)
	var l := engagement_fraction(frame)
	if phase > 0.5:
		# Retirada: sucção — a boca segue a peça para fora.
		l = clampf(l + SUCTION_HOLD * sin(TAU * (phase - 0.5)), 0.0, 1.0)
	if frame >= DECEL_CYCLE_2_END and phase > 0.5:
		# Último ciclo: depois do mergulho final o lábio amolece até
		# a parada (1,0) em vez de fechar no fim do ciclo — a cabeça
		# segura a posição engajada com a boca aberta (V30 ato 3);
		# sem salto em f684. Ease suave (smoothstep) de 0,5 a 1,0.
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
	return "blow: oral frontal (f630-775, ciclos 16/18/20f @ 1,33 Hz media, ease cubico no ultimo), boca por engajamento (abertura 70 mm = diametro da peca, pico no engajamento maximo; succao na retirada), cabeca freia e para em f684 (1,58 s antes do fluido f722) e segura aberta, fluido em 1 evento f722-775, saco sem contracao"
