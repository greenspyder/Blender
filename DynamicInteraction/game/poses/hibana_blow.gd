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
##   CORREÇÃO 2 (drive por engajamento, D-N1/V-VAL-10): o drive NÃO
##   segue mais o ciclo (loop_fraction) — a boca abria quando a cabeça
##   se AFASTAVA da peça (ponta→lábios 62,3 mm no loop fechado →
##   190,2 mm no pico aberto, medido no palco). O drive segue agora
##   engagement_fraction() = 1 - loop_fraction(): a boca abre quando a
##   cabeça está mais próxima da peça (peça mais introduzida) e segue
##   a peça para fora na retirada (sucção, V24: segura SUCTION_HOLD
##   da abertura no meio da retirada em vez de fechar junto). Ver
##   engagement_fraction() / lip_fraction().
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
## retirada), não loop_fraction() — ver engagement_fraction().
const LIP_BOT_MM := 62.0
const LIP_TOP_MM := 28.0
## Ossos dos lábios (filhos de DEF-spine.006; já estão em BASE_POSE com
## o rest pose, então o palco soma base+offset — sample() devolve só o
## offset). Os .001 (DEF-lip.B.L.001 etc.) estão em BASE_POSE mas NÃO
## existem no esqueleto do GLB — o palco os ignora (idx < 0).
const LIP_BOT_BONES := ["DEF-lip.B.L", "DEF-lip.B.R"]
const LIP_TOP_BONES := ["DEF-lip.T.L", "DEF-lip.T.R"]
## Queixo acompanha o lábio inferior: o lábio desce ~52 mm (vértices)
## mas o queixo só desce ~9 mm com a rotação de 10° da mandíbula, e o
## lábio se solta do queixo num fio fino. Traduzir o DEF-chin para
## baixo (no quadro do pai DEF-jaw_master; a direção (0; 0,802; 0,598)
## é o -Y da cabeça nesse quadro, medida no rest do GLB) traz o queixo
## junto e elimina o fio: 43 mm + 9 mm da mandíbula = ~52 mm, igual à
## descida do lábio. 43 mm em loop_frac = 1, escalado por ele.
const CHIN_DOWN_MM := 43.0
const CHIN_DOWN_DIR := Vector3(0.0, 0.802, 0.598)
const CHIN_BONE := "DEF-chin"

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
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.869581, 0.130001, -0.089785, -0.467832), "pos": Vector3(0.173607, 0.029768, 0.037194), "scale": Vector3(0.845459, 0.854517, 0.853935)},
	"DEF-ass.R": {"rot": Quaternion(0.906772, -0.089350, 0.410617, -0.034269), "pos": Vector3(-0.094310, 0.048996, 0.039672), "scale": Vector3(0.850441, 0.854539, 0.848950)},
	"DEF-breast.L": {"rot": Quaternion(0.063822, 0.651809, 0.755001, -0.032325), "pos": Vector3(0.090745, 0.064842, -0.125193), "scale": Vector3(1.130660, 1.139736, 1.140299)},
	"DEF-breast.R": {"rot": Quaternion(0.099846, 0.620929, 0.772665, 0.086409), "pos": Vector3(-0.102811, 0.053157, -0.088279), "scale": Vector3(1.098913, 1.107542, 1.124121)},
	"DEF-brow.B.L": {"rot": Quaternion(0.041210, 0.563886, 0.506382, 0.651085), "pos": Vector3(0.123331, 0.069158, 0.144625), "scale": Vector3(0.999993, 1.000014, 0.999993)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.229546, 0.003132, 0.013940, 0.973193), "pos": Vector3(0.000001, 0.034678, -0.000000), "scale": Vector3(1.000009, 0.999986, 1.000005)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.258750, 0.007959, 0.051258, 0.964550), "pos": Vector3(-0.000001, 0.035310, -0.000000), "scale": Vector3(0.999997, 1.000004, 0.999999)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197361, 0.004239, 0.070549, 0.977780), "pos": Vector3(0.000000, 0.020230, 0.000002), "scale": Vector3(0.999999, 1.000003, 0.999998)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.432921, 0.111877, 0.894434, 0.007150), "pos": Vector3(0.032512, 0.073462, 0.181928), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.B.R": {"rot": Quaternion(0.041211, -0.563887, -0.506382, 0.651084), "pos": Vector3(-0.123333, 0.069158, 0.144624), "scale": Vector3(0.999995, 1.000010, 0.999994)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.229546, -0.003131, -0.013935, 0.973193), "pos": Vector3(0.000001, 0.034678, -0.000001), "scale": Vector3(1.000006, 0.999991, 1.000003)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.258752, -0.007960, -0.051264, 0.964550), "pos": Vector3(-0.000000, 0.035311, -0.000000), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.197359, -0.004238, -0.070547, 0.977780), "pos": Vector3(-0.000000, 0.020229, 0.000001), "scale": Vector3(0.999991, 1.000016, 0.999992)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.432921, 0.111878, 0.894433, -0.007149), "pos": Vector3(-0.032514, 0.073462, 0.181928), "scale": Vector3(0.999999, 1.000000, 0.999999)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.051945, -0.390876, -0.016592, 0.918826), "pos": Vector3(0.126826, 0.033004, 0.129647), "scale": Vector3(1.000000, 0.999998, 1.000001)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.646071, -0.312789, 0.189591, 0.669933), "pos": Vector3(0.131749, 0.101829, 0.123936), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.220143, -0.002707, 0.256120, 0.941240), "pos": Vector3(0.000000, 0.087774, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.791850, -0.218505, 0.554801, 0.132009), "pos": Vector3(0.030207, 0.097742, 0.200899), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.051945, 0.390876, 0.016592, 0.918827), "pos": Vector3(-0.126828, 0.033004, 0.129647), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.646071, 0.312788, -0.189591, 0.669933), "pos": Vector3(-0.131750, 0.101829, 0.123936), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220143, 0.002708, -0.256121, 0.941239), "pos": Vector3(-0.000001, 0.087774, -0.000000), "scale": Vector3(0.999998, 1.000004, 0.999998)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.791850, 0.218505, -0.554800, 0.132009), "pos": Vector3(-0.030208, 0.097743, 0.200899), "scale": Vector3(1.000000, 0.999998, 1.000001)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.564690, -0.295365, -0.342805, 0.690195), "pos": Vector3(0.033814, -0.059401, 0.194184), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.652891, 0.000207, 0.079146, 0.753306), "pos": Vector3(-0.000000, 0.113510, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.564690, 0.295365, 0.342805, 0.690195), "pos": Vector3(-0.033817, -0.059401, 0.194184), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.652891, -0.000206, -0.079146, 0.753306), "pos": Vector3(0.000000, 0.113509, 0.000000), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.809958, -0.361995, -0.417362, 0.196815), "pos": Vector3(0.126826, 0.033004, 0.129647), "scale": Vector3(1.000000, 0.999998, 1.000001)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.367914, 0.008668, 0.499024, 0.784563), "pos": Vector3(0.000001, 0.074058, 0.000000), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.809958, 0.361994, 0.417362, 0.196815), "pos": Vector3(-0.126828, 0.033004, 0.129647), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.367914, -0.008668, -0.499025, 0.784562), "pos": Vector3(0.000001, 0.074057, -0.000001), "scale": Vector3(1.000002, 0.999996, 1.000001)},
	"DEF-chin": {"rot": Quaternion(-0.680291, 0.000000, 0.000000, 0.732942), "pos": Vector3(0.000000, 0.178152, -0.000000), "scale": Vector3(0.999992, 1.000016, 0.999992)},
	"DEF-chin.001": {"rot": Quaternion(-0.531577, -0.000000, -0.000000, 0.847010), "pos": Vector3(0.000000, 0.022958, 0.000000), "scale": Vector3(1.000009, 1.000002, 0.999989)},
	"DEF-chin.L": {"rot": Quaternion(-0.487965, 0.002501, 0.271545, 0.829547), "pos": Vector3(-0.000000, 0.088359, -0.000001), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-chin.R": {"rot": Quaternion(-0.487965, -0.002500, -0.271545, 0.829547), "pos": Vector3(-0.000000, 0.088359, -0.000001), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-ear.L": {"rot": Quaternion(-0.008924, -0.100294, -0.076266, 0.991990), "pos": Vector3(0.136241, -0.013793, 0.054824), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.404866, -0.002722, -0.173841, 0.897695), "pos": Vector3(0.000000, 0.045571, -0.000001), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-ear.L.002": {"rot": Quaternion(0.873736, 0.008433, 0.371872, -0.313410), "pos": Vector3(0.009499, 0.064059, -0.021941), "scale": Vector3(1.000004, 0.999993, 1.000004)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.535832, 0.003536, -0.193025, 0.821957), "pos": Vector3(-0.000000, 0.041812, 0.000000), "scale": Vector3(0.999993, 1.000006, 1.000001)},
	"DEF-ear.L.004": {"rot": Quaternion(0.660273, 0.002945, 0.261801, 0.703911), "pos": Vector3(0.010692, 0.000264, -0.027301), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-ear.R": {"rot": Quaternion(-0.008924, 0.100293, 0.076266, 0.991991), "pos": Vector3(-0.136242, -0.013793, 0.054823), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.404867, 0.002722, 0.173842, 0.897694), "pos": Vector3(0.000000, 0.045571, -0.000000), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-ear.R.002": {"rot": Quaternion(0.873736, -0.008434, -0.371872, -0.313409), "pos": Vector3(-0.009500, 0.064059, -0.021941), "scale": Vector3(1.000002, 0.999995, 1.000002)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.535835, -0.003538, 0.193023, 0.821956), "pos": Vector3(0.000001, 0.041813, -0.000000), "scale": Vector3(0.999997, 1.000003, 1.000001)},
	"DEF-ear.R.004": {"rot": Quaternion(0.660273, -0.002945, -0.261801, 0.703911), "pos": Vector3(-0.010693, 0.000265, -0.027301), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-eye.L": {"rot": Quaternion(0.037602, 0.722383, 0.690388, 0.010679), "pos": Vector3(0.058227, 0.042088, 0.128847), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye.R": {"rot": Quaternion(-0.037602, 0.722383, 0.690388, -0.010679), "pos": Vector3(-0.058229, 0.042088, 0.128847), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.035797, 0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000001, 0.035797, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(-0.002291, 0.000002, -0.022724, 0.999739), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.002291, -0.000001, 0.022724, 0.999739), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.083950, -0.009972, -0.045412, 0.995385), "pos": Vector3(-0.000689, 0.070383, 0.000182), "scale": Vector3(1.000000, 0.999746, 1.000249)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.050600, 0.008447, 0.045725, 0.997636), "pos": Vector3(0.000721, 0.070064, 0.000530), "scale": Vector3(1.000000, 0.999628, 1.000369)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.042701, 0.002142, -0.014987, 0.998973), "pos": Vector3(0.000000, 0.050260, -0.000002), "scale": Vector3(0.999999, 1.000682, 0.999324)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.145648, -0.000628, 0.015100, 0.989221), "pos": Vector3(-0.000000, 0.050606, -0.000005), "scale": Vector3(0.999998, 1.001316, 0.998691)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.163428, 0.008911, 0.007613, 0.986486), "pos": Vector3(0.000000, 0.027773, -0.000003), "scale": Vector3(1.000005, 1.001729, 0.998267)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.263565, -0.009681, -0.006726, 0.964569), "pos": Vector3(-0.000001, 0.027964, -0.000008), "scale": Vector3(1.000006, 1.003909, 0.996100)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.019040, -0.073308, 0.054015, 0.995663), "pos": Vector3(0.000120, 0.071178, -0.000474), "scale": Vector3(1.000000, 0.999889, 1.000109)},
	"DEF-f_middle.01.R": {"rot": Quaternion(-0.014291, 0.075076, -0.051538, 0.995743), "pos": Vector3(-0.000234, 0.070614, -0.000842), "scale": Vector3(0.999999, 0.999879, 1.000121)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.059845, 0.027090, -0.026080, 0.997499), "pos": Vector3(-0.000001, 0.059836, -0.000003), "scale": Vector3(1.000005, 1.000221, 0.999779)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.189821, -0.023459, 0.029426, 0.981097), "pos": Vector3(0.000001, 0.060248, -0.000005), "scale": Vector3(1.000008, 1.000857, 0.999135)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.153866, -0.026177, 0.008175, 0.987711), "pos": Vector3(0.000000, 0.025068, -0.000004), "scale": Vector3(1.000010, 1.001213, 0.998777)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.280676, 0.024897, -0.011461, 0.959411), "pos": Vector3(-0.000000, 0.025239, -0.000008), "scale": Vector3(1.000019, 1.003986, 0.996016)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(-0.012275, -0.070413, 0.144952, 0.986854), "pos": Vector3(0.000755, 0.072485, 0.000003), "scale": Vector3(1.000001, 0.999953, 1.000046)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(-0.045277, 0.075222, -0.142532, 0.985889), "pos": Vector3(-0.000364, 0.073538, 0.000521), "scale": Vector3(1.000000, 0.999987, 1.000015)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.050532, -0.032400, 0.048536, 0.997016), "pos": Vector3(0.000001, 0.044285, -0.000003), "scale": Vector3(0.999968, 1.000067, 0.999968)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.180466, 0.025976, -0.052267, 0.981848), "pos": Vector3(-0.000001, 0.044588, -0.000006), "scale": Vector3(0.999946, 1.000527, 0.999521)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.145072, -0.031973, 0.019588, 0.988710), "pos": Vector3(0.000000, 0.019636, -0.000004), "scale": Vector3(1.000086, 1.000866, 0.999051)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.272206, 0.029315, -0.023245, 0.961511), "pos": Vector3(-0.000001, 0.019769, -0.000008), "scale": Vector3(1.000161, 1.003125, 0.996730)},
	"DEF-f_ring.01.L": {"rot": Quaternion(-0.003529, -0.012873, 0.118353, 0.992882), "pos": Vector3(0.000652, 0.072231, -0.000250), "scale": Vector3(1.000000, 0.999952, 1.000047)},
	"DEF-f_ring.01.R": {"rot": Quaternion(-0.036744, 0.016825, -0.117869, 0.992206), "pos": Vector3(-0.000658, 0.072210, -0.000307), "scale": Vector3(1.000000, 0.999985, 1.000014)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.050632, -0.000791, 0.006785, 0.998694), "pos": Vector3(-0.000000, 0.060166, -0.000003), "scale": Vector3(0.999999, 0.999952, 1.000050)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.180841, 0.000006, -0.006774, 0.983489), "pos": Vector3(0.000000, 0.060582, -0.000006), "scale": Vector3(0.999998, 1.000396, 0.999608)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.154769, -0.062693, 0.014703, 0.985850), "pos": Vector3(0.000001, 0.023721, -0.000004), "scale": Vector3(1.000110, 1.001000, 0.998890)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.281431, 0.060332, -0.022522, 0.957418), "pos": Vector3(-0.000002, 0.023882, -0.000008), "scale": Vector3(1.000197, 1.003513, 0.996302)},
	"DEF-foot.L": {"rot": Quaternion(0.839746, 0.079203, -0.418685, -0.336536), "pos": Vector3(0.000000, 0.238057, 0.000000), "scale": Vector3(0.965890, 1.069196, 0.973179)},
	"DEF-foot.R": {"rot": Quaternion(0.781754, 0.548333, -0.183931, -0.233154), "pos": Vector3(0.000002, 0.238055, 0.000003), "scale": Vector3(1.096559, 0.962350, 0.952534)},
	"DEF-forearm.L": {"rot": Quaternion(0.957671, 0.043741, -0.192870, 0.209173), "pos": Vector3(-0.001952, 0.111587, 0.001318), "scale": Vector3(0.899498, 1.243704, 0.895526)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.000469, 0.406831, -0.000362, 0.913503), "pos": Vector3(0.000979, 0.091735, 0.000504), "scale": Vector3(1.060939, 1.000034, 1.122997)},
	"DEF-forearm.R": {"rot": Quaternion(0.908912, 0.010198, -0.031219, 0.415693), "pos": Vector3(0.002641, 0.115703, -0.000723), "scale": Vector3(0.895659, 1.009336, 1.250656)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.011252, -0.068757, 0.001125, 0.997569), "pos": Vector3(-0.001244, 0.088494, 0.019615), "scale": Vector3(0.989220, 0.959168, 0.983838)},
	"DEF-forehead.L": {"rot": Quaternion(0.705476, -0.012410, 0.705352, 0.068032), "pos": Vector3(0.035283, 0.142044, 0.197388), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.768541, -0.013486, 0.621030, 0.153246), "pos": Vector3(0.081553, 0.144210, 0.181655), "scale": Vector3(1.000005, 0.999990, 1.000004)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937078, -0.048550, 0.345072, 0.021279), "pos": Vector3(0.135651, 0.138548, 0.123702), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-forehead.R": {"rot": Quaternion(0.705480, 0.012409, -0.705348, 0.068031), "pos": Vector3(-0.035284, 0.142045, 0.197388), "scale": Vector3(1.000000, 1.000001, 0.999999)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.768542, 0.013485, -0.621030, 0.153245), "pos": Vector3(-0.081553, 0.144211, 0.181655), "scale": Vector3(1.000006, 0.999987, 1.000006)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937078, 0.048550, -0.345072, 0.021279), "pos": Vector3(-0.135653, 0.138548, 0.123701), "scale": Vector3(1.000001, 0.999999, 1.000000)},
	"DEF-hand.L": {"rot": Quaternion(-0.123890, 0.407131, 0.361709, 0.829495), "pos": Vector3(0.000240, 0.091755, 0.000854), "scale": Vector3(1.043273, 1.043273, 1.043273)},
	"DEF-hand.R": {"rot": Quaternion(-0.068234, -0.066438, -0.081472, 0.992115), "pos": Vector3(0.001813, 0.091782, 0.021924), "scale": Vector3(0.976919, 0.976919, 0.976919)},
	"DEF-jaw": {"rot": Quaternion(-0.410706, 0.000001, -0.000001, 0.911768), "pos": Vector3(0.000000, 0.135587, 0.048109), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw.L": {"rot": Quaternion(0.290804, -0.046983, 0.162035, 0.941791), "pos": Vector3(0.135877, -0.000000, 0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300643, 0.000699, 0.160882, 0.940069), "pos": Vector3(-0.000000, 0.068086, 0.000001), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.290804, 0.046983, -0.162035, 0.941791), "pos": Vector3(-0.135877, -0.000001, 0.000001), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300644, -0.000699, -0.160882, 0.940069), "pos": Vector3(-0.000000, 0.068087, 0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(0.949135, -0.000000, 0.000000, 0.314871), "pos": Vector3(-0.000001, 0.014012, 0.065754), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-lid.B.L": {"rot": Quaternion(0.219389, -0.554623, 0.630193, 0.497110), "pos": Vector3(0.020572, 0.039417, -0.007266), "scale": Vector3(1.000039, 0.999924, 1.000039)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.106849, -0.017453, -0.129176, 0.985694), "pos": Vector3(0.000000, 0.009840, 0.000000), "scale": Vector3(0.999955, 1.000089, 0.999952)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244342, -0.025405, -0.152459, 0.957292), "pos": Vector3(-0.000001, 0.012901, -0.000000), "scale": Vector3(1.000009, 0.999987, 1.000004)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022245, -0.014028, -0.329829, 0.943674), "pos": Vector3(0.000000, 0.014825, -0.000000), "scale": Vector3(1.000015, 0.999969, 1.000016)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.219391, -0.554624, 0.630186, -0.497117), "pos": Vector3(-0.020573, 0.039417, -0.007267), "scale": Vector3(1.000009, 0.999982, 1.000008)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106856, 0.017455, 0.129168, 0.985694), "pos": Vector3(-0.000001, 0.009838, 0.000000), "scale": Vector3(0.999996, 1.000010, 0.999995)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244340, 0.025405, 0.152456, 0.957293), "pos": Vector3(0.000000, 0.012903, 0.000001), "scale": Vector3(0.999996, 1.000005, 0.999998)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022245, 0.014029, 0.329836, 0.943672), "pos": Vector3(0.000001, 0.014823, -0.000000), "scale": Vector3(1.000027, 0.999944, 1.000028)},
	"DEF-lid.T.L": {"rot": Quaternion(0.590296, 0.386475, -0.005161, 0.708633), "pos": Vector3(-0.021215, 0.034006, -0.000833), "scale": Vector3(0.999973, 1.000057, 0.999971)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.143591, 0.034854, -0.359352, 0.921430), "pos": Vector3(0.000000, 0.011555, -0.000000), "scale": Vector3(1.000000, 0.999972, 1.000029)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170142, 0.033704, -0.199057, 0.964517), "pos": Vector3(-0.000001, 0.016797, 0.000000), "scale": Vector3(1.000003, 0.999994, 1.000004)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245827, 0.000170, -0.316608, 0.916149), "pos": Vector3(-0.000000, 0.011414, -0.000000), "scale": Vector3(0.999987, 1.000028, 0.999984)},
	"DEF-lid.T.R": {"rot": Quaternion(0.590299, -0.386471, 0.005156, 0.708633), "pos": Vector3(0.021216, 0.034006, -0.000834), "scale": Vector3(0.999958, 1.000084, 0.999958)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.143589, -0.034857, 0.359365, 0.921425), "pos": Vector3(0.000000, 0.011554, 0.000000), "scale": Vector3(1.000002, 0.999950, 1.000047)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.170140, -0.033702, 0.199043, 0.964520), "pos": Vector3(-0.000000, 0.016798, 0.000001), "scale": Vector3(1.000003, 0.999996, 1.000000)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245831, -0.000169, 0.316607, 0.916148), "pos": Vector3(0.000000, 0.011412, -0.000001), "scale": Vector3(0.999982, 1.000040, 0.999977)},
	"DEF-lip.B.L": {"rot": Quaternion(-0.479736, -0.440970, -0.415604, 0.634564), "pos": Vector3(-0.000001, -0.071062, 0.208979), "scale": Vector3(1.000004, 0.999991, 1.000004)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.085829, 0.029628, 0.159594, 0.982998), "pos": Vector3(-0.000000, 0.018578, -0.000001), "scale": Vector3(0.999992, 1.000018, 0.999990)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.479733, 0.440972, 0.415599, 0.634569), "pos": Vector3(-0.000001, -0.071062, 0.208979), "scale": Vector3(0.999999, 1.000002, 0.999999)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.085817, -0.029626, -0.159592, 0.983000), "pos": Vector3(0.000000, 0.018578, -0.000001), "scale": Vector3(1.000002, 0.999996, 1.000002)},
	"DEF-lip.T.L": {"rot": Quaternion(-0.635537, -0.380143, -0.407543, 0.534315), "pos": Vector3(-0.000001, -0.052667, 0.216828), "scale": Vector3(1.000003, 0.999994, 1.000003)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.000428, -0.081716, 0.194742, 0.977445), "pos": Vector3(0.000001, 0.019884, 0.000000), "scale": Vector3(0.999994, 1.000013, 0.999992)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.635534, 0.380145, 0.407542, 0.534318), "pos": Vector3(-0.000001, -0.052667, 0.216828), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.000418, 0.081718, -0.194745, 0.977444), "pos": Vector3(-0.000000, 0.019885, -0.000000), "scale": Vector3(0.999998, 1.000005, 0.999997)},
	"DEF-nose": {"rot": Quaternion(0.975813, -0.000000, 0.000001, 0.218607), "pos": Vector3(-0.000000, 0.044404, 0.198851), "scale": Vector3(1.000004, 0.999991, 1.000004)},
	"DEF-nose.001": {"rot": Quaternion(-0.143633, 0.000000, -0.000000, 0.989631), "pos": Vector3(-0.000001, 0.028350, 0.000000), "scale": Vector3(0.999993, 1.000012, 0.999995)},
	"DEF-nose.002": {"rot": Quaternion(0.969702, -0.000001, -0.000000, -0.244289), "pos": Vector3(-0.000001, -0.009574, 0.236257), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-nose.003": {"rot": Quaternion(0.257614, 0.000001, -0.000003, 0.966248), "pos": Vector3(0.000000, 0.019785, -0.000000), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-nose.004": {"rot": Quaternion(0.995800, -0.000001, 0.000000, 0.091557), "pos": Vector3(-0.000000, -0.035138, 0.213786), "scale": Vector3(0.999992, 1.000015, 0.999992)},
	"DEF-nose.L": {"rot": Quaternion(-0.000049, -0.177226, 0.008005, 0.984138), "pos": Vector3(-0.000000, 0.057657, -0.000000), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-nose.L.001": {"rot": Quaternion(-0.134788, 0.815497, 0.498708, 0.260936), "pos": Vector3(0.021420, -0.030377, 0.203103), "scale": Vector3(1.000001, 0.999997, 1.000001)},
	"DEF-nose.R": {"rot": Quaternion(-0.000049, 0.177226, -0.008005, 0.984138), "pos": Vector3(-0.000001, 0.057656, 0.000001), "scale": Vector3(1.000002, 0.999998, 1.000002)},
	"DEF-nose.R.001": {"rot": Quaternion(0.134788, 0.815497, 0.498709, -0.260935), "pos": Vector3(-0.021421, -0.030377, 0.203104), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-palm.01.L": {"rot": Quaternion(0.012483, 0.735520, 0.073815, 0.673355), "pos": Vector3(-0.002439, 0.022887, 0.013470), "scale": Vector3(1.000000, 1.000000, 1.000002)},
	"DEF-palm.01.R": {"rot": Quaternion(0.012482, -0.735519, -0.073815, 0.673355), "pos": Vector3(0.002439, 0.022886, 0.013471), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.003358, 0.740178, -0.008756, 0.672345), "pos": Vector3(-0.005718, 0.026010, 0.000294), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.003358, -0.740178, 0.008756, 0.672345), "pos": Vector3(0.005718, 0.026010, 0.000294), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.026702, 0.705052, -0.051861, 0.706752), "pos": Vector3(-0.006327, 0.025456, -0.012325), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.026702, -0.705052, 0.051861, 0.706752), "pos": Vector3(0.006327, 0.025457, -0.012325), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.035085, 0.741244, -0.079435, 0.665595), "pos": Vector3(-0.005608, 0.023180, -0.024622), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.035085, -0.741244, 0.079435, 0.665595), "pos": Vector3(0.005608, 0.023180, -0.024621), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-pelvis.L": {"rot": Quaternion(0.201100, 0.901563, 0.266767, -0.274916), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.201100, 0.901563, 0.266767, 0.274916), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000001, 1.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.388534, -0.219492, -0.034303, 0.894253), "pos": Vector3(0.000002, 0.230025, -0.000008), "scale": Vector3(1.101074, 0.919873, 1.014373)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.000000, -0.107156, -0.000000, 0.994242), "pos": Vector3(0.000000, 0.238056, -0.000001), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-shin.R": {"rot": Quaternion(0.836402, 0.103007, -0.163975, 0.512770), "pos": Vector3(-0.000004, 0.230039, -0.000009), "scale": Vector3(1.169800, 0.949833, 0.927658)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.000000, -0.564047, 0.000001, 0.825743), "pos": Vector3(0.000002, 0.238056, -0.000002), "scale": Vector3(0.999999, 1.000001, 0.999999)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.421289, -0.426088, -0.562845, 0.569360), "pos": Vector3(0.030052, 0.089548, 0.017998), "scale": Vector3(0.998072, 0.999312, 1.002878)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.426088, 0.421289, 0.569360, 0.562845), "pos": Vector3(-0.044613, 0.134818, -0.013326), "scale": Vector3(0.998071, 0.999312, 1.002878)},
	"DEF-spine": {"rot": Quaternion(0.477254, 0.853719, -0.185416, 0.094939), "pos": Vector3(0.027775, -0.010242, 0.314672), "scale": Vector3(1.184198, 1.169970, 1.169970)},
	"DEF-spine.001": {"rot": Quaternion(-0.406302, -0.019573, -0.086996, 0.909377), "pos": Vector3(0.000005, 0.148366, -0.000008), "scale": Vector3(0.939780, 1.132730, 0.939403)},
	"DEF-spine.002": {"rot": Quaternion(0.027686, 0.047335, 0.054905, 0.996985), "pos": Vector3(-0.000001, 0.140017, 0.000012), "scale": Vector3(1.008322, 0.825201, 1.017086)},
	"DEF-spine.003": {"rot": Quaternion(-0.017186, 0.197280, -0.086908, 0.976336), "pos": Vector3(0.000009, 0.115107, 0.000002), "scale": Vector3(0.964999, 0.997648, 0.980154)},
	"DEF-spine.004": {"rot": Quaternion(-0.110409, -0.141844, 0.048357, 0.982523), "pos": Vector3(-0.000000, 0.106378, -0.000022), "scale": Vector3(1.071754, 0.880471, 1.059820)},
	"DEF-spine.005": {"rot": Quaternion(-0.062576, 0.145027, -0.008259, 0.987412), "pos": Vector3(-0.000002, 0.067644, -0.000002), "scale": Vector3(1.002331, 0.993519, 1.005371)},
	"DEF-spine.006": {"rot": Quaternion(-0.156871, 0.001307, -0.013922, 0.987520), "pos": Vector3(0.000001, 0.067499, -0.000008), "scale": Vector3(0.852531, 1.022373, 0.871656)},
	"DEF-teeth.B": {"rot": Quaternion(0.884117, 0.000000, -0.000000, 0.467265), "pos": Vector3(0.000000, 0.146238, -0.054980), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-teeth.T": {"rot": Quaternion(-0.721881, -0.000000, -0.000000, 0.692017), "pos": Vector3(-0.000001, -0.039928, 0.202464), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-temple.L": {"rot": Quaternion(0.995016, -0.093222, 0.010779, -0.033721), "pos": Vector3(0.149499, 0.086286, 0.070849), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-temple.R": {"rot": Quaternion(0.995016, 0.093222, -0.010779, -0.033721), "pos": Vector3(-0.149500, 0.086285, 0.070849), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.L": {"rot": Quaternion(0.912109, 0.262234, 0.049857, 0.311133), "pos": Vector3(0.172909, 0.031976, 0.037403), "scale": Vector3(0.785981, 0.990640, 0.792364)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.238291, -0.000000, 0.971194), "pos": Vector3(-0.000000, 0.230023, 0.000001), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-thigh.R": {"rot": Quaternion(0.779819, -0.292304, 0.224144, 0.506162), "pos": Vector3(-0.092772, 0.050403, 0.038651), "scale": Vector3(0.765999, 1.044830, 0.770876)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000001, 0.172911, -0.000000, 0.984937), "pos": Vector3(0.000001, 0.230021, 0.000001), "scale": Vector3(0.999999, 1.000001, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.096042, 0.704721, 0.137340, 0.689407), "pos": Vector3(0.006185, 0.004095, 0.021724), "scale": Vector3(1.000127, 0.999852, 1.000019)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.064849, -0.708030, -0.171975, 0.681845), "pos": Vector3(-0.000174, -0.002334, 0.013870), "scale": Vector3(1.000001, 0.999999, 0.999999)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.256679, 0.024066, -0.034227, 0.965591), "pos": Vector3(0.000001, 0.084570, 0.000002), "scale": Vector3(0.999920, 0.999845, 1.000238)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.180729, -0.008202, 0.028844, 0.983076), "pos": Vector3(-0.000000, 0.085156, 0.000000), "scale": Vector3(0.999999, 0.999553, 1.000449)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.119487, -0.020153, -0.018186, 0.992465), "pos": Vector3(-0.000000, 0.030641, 0.000000), "scale": Vector3(0.999946, 1.000088, 0.999966)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.041446, 0.018707, 0.019735, 0.998771), "pos": Vector3(0.000000, 0.030851, 0.000000), "scale": Vector3(1.000007, 0.999187, 1.000805)},
	"DEF-toe.L": {"rot": Quaternion(-0.008648, 0.904134, -0.426762, 0.018494), "pos": Vector3(0.000000, 0.126794, -0.000000), "scale": Vector3(1.021129, 0.996518, 0.984609)},
	"DEF-toe.R": {"rot": Quaternion(0.000170, 0.982482, -0.186360, 0.000076), "pos": Vector3(0.000000, 0.126797, 0.000001), "scale": Vector3(0.999913, 1.000139, 0.999949)},
	"DEF-tongue": {"rot": Quaternion(0.928354, 0.000000, 0.000000, 0.371698), "pos": Vector3(-0.000000, 0.134071, -0.046122), "scale": Vector3(0.999999, 1.000000, 1.000000)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179220, -0.000000, -0.000000, 0.983809), "pos": Vector3(0.000001, 0.025104, 0.000001), "scale": Vector3(1.000001, 1.000000, 1.000002)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355450, 0.000000, 0.000000, 0.934695), "pos": Vector3(-0.000000, 0.033329, -0.000000), "scale": Vector3(0.999997, 1.000005, 0.999998)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.608296, 0.603407, -0.103350, 0.505169), "pos": Vector3(-0.043483, 0.133699, -0.019744), "scale": Vector3(0.917484, 0.917484, 0.917484)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.000000, 0.044246, -0.000000, 0.999021), "pos": Vector3(-0.001827, 0.111553, 0.001485), "scale": Vector3(1.000003, 1.000003, 1.000003)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.308930, -0.692889, 0.077579, 0.646876), "pos": Vector3(0.002599, 0.115844, -0.028877), "scale": Vector3(1.109951, 0.647033, 1.076648)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000801, 0.009363, 0.003003, 0.999951), "pos": Vector3(0.001933, 0.115645, -0.000580), "scale": Vector3(0.999612, 0.999612, 0.999612)},
	"breast.L.002": {"rot": Quaternion(0.151275, 0.122594, 0.013618, 0.980766), "pos": Vector3(-0.000001, 0.110090, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.L.004": {"rot": Quaternion(0.018503, -0.057375, 0.197519, 0.978444), "pos": Vector3(-0.000003, 0.185905, -0.000003), "scale": Vector3(1.160272, 1.096748, 1.232896)},
	"breast.R.002": {"rot": Quaternion(0.151275, -0.122594, -0.013618, 0.980766), "pos": Vector3(0.000001, 0.110089, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"breast.R.004": {"rot": Quaternion(0.018503, 0.057375, -0.197519, 0.978444), "pos": Vector3(0.000002, 0.185909, -0.000006), "scale": Vector3(1.000602, 0.945820, 1.063233)},
}


## Postura base (dicionario osso -> {"rot","pos"}) para o palco aplicar.
func base_pose() -> Dictionary:
	return BASE_POSE


## Parceiro masculino na pose (delta sobre o repouso do male.glb,
## medido no hibana_blow.blend, frame base 660): 177 ossos (171 DEF + 6 nao-DEF
## com peso de pele). O no do modelo fica na identidade — o
## deslocamento relativo a Hibana esta nos locais dos ossos.
const MALE_BASE_POSE := {
	"DEF-breast.L": {"rot": Quaternion(0.089428, 0.074602, 0.644751, 0.755469), "pos": Vector3(0.368302, -0.624308, -0.781503), "scale": Vector3(1.248271, 1.242866, 1.242863)},
	"DEF-breast.R": {"rot": Quaternion(0.099579, 0.074602, 0.643261, 0.755469), "pos": Vector3(0.228547, -0.428400, -0.784459), "scale": Vector3(1.248261, 1.242867, 1.242874)},
	"DEF-brow.B.L": {"rot": Quaternion(0.384604, 0.912274, 0.130245, 0.053598), "pos": Vector3(-0.180948, -0.694354, -0.744450), "scale": Vector3(1.118344, 1.118317, 1.118343)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.251224, 0.004433, 0.019266, 0.967727), "pos": Vector3(-0.000001, 0.026927, 0.000000), "scale": Vector3(0.999988, 1.000017, 0.999994)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.304004, 0.009493, 0.060800, 0.950681), "pos": Vector3(0.000000, 0.025907, 0.000000), "scale": Vector3(1.000009, 0.999977, 1.000015)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.206731, 0.003957, 0.071060, 0.975806), "pos": Vector3(0.000000, 0.015337, 0.000000), "scale": Vector3(0.999990, 1.000018, 0.999991)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.372391, 0.252246, 0.892905, -0.020412), "pos": Vector3(-0.141261, -0.668877, -0.678837), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-brow.B.R": {"rot": Quaternion(-0.430761, 0.023108, -0.369070, 0.823225), "pos": Vector3(-0.161055, -0.631947, -0.544527), "scale": Vector3(1.118338, 1.118329, 1.118338)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.251223, -0.004433, -0.019268, 0.967727), "pos": Vector3(0.000001, 0.026926, 0.000000), "scale": Vector3(1.000000, 0.999999, 1.000001)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.304007, -0.009493, -0.060799, 0.950680), "pos": Vector3(-0.000001, 0.025907, 0.000000), "scale": Vector3(0.999999, 0.999995, 1.000005)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.206723, -0.003957, -0.071059, 0.975808), "pos": Vector3(0.000001, 0.015337, -0.000001), "scale": Vector3(1.000002, 0.999991, 1.000007)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.958564, 0.106014, 0.263395, 0.023235), "pos": Vector3(-0.135298, -0.650172, -0.618915), "scale": Vector3(1.118334, 1.118336, 1.118334)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.211215, 0.413586, -0.036969, 0.884855), "pos": Vector3(-0.193788, -0.726665, -0.736222), "scale": Vector3(1.118335, 1.118333, 1.118336)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.480100, 0.231712, -0.402729, 0.744058), "pos": Vector3(-0.200766, -0.668693, -0.762040), "scale": Vector3(1.118335, 1.118334, 1.118335)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230457, 0.001449, 0.250759, 0.940217), "pos": Vector3(0.000000, 0.068701, -0.000001), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.875618, -0.089461, -0.192877, 0.433691), "pos": Vector3(-0.123415, -0.654214, -0.682927), "scale": Vector3(1.118335, 1.118336, 1.118335)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.067584, 0.942637, -0.065265, 0.320326), "pos": Vector3(-0.173332, -0.662490, -0.530635), "scale": Vector3(1.118335, 1.118333, 1.118336)},
	"DEF-brow.T.R.001": {"rot": Quaternion(-0.268579, -0.586568, 0.715037, -0.269306), "pos": Vector3(-0.178797, -0.599772, -0.541254), "scale": Vector3(1.118334, 1.118335, 1.118334)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230460, -0.001449, -0.250760, 0.940216), "pos": Vector3(0.000000, 0.068701, 0.000001), "scale": Vector3(1.000001, 0.999997, 1.000002)},
	"DEF-brow.T.R.003": {"rot": Quaternion(-0.127032, -0.143929, 0.978986, 0.068807), "pos": Vector3(-0.117860, -0.636785, -0.627093), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.734999, 0.335816, 0.152942, 0.568870), "pos": Vector3(-0.129912, -0.780917, -0.644855), "scale": Vector3(1.118334, 1.118336, 1.118334)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666128, 0.000000, 0.080985, 0.741428), "pos": Vector3(-0.000001, 0.085694, 0.000000), "scale": Vector3(1.000001, 1.000001, 0.999998)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.175458, 0.790380, 0.544177, 0.219965), "pos": Vector3(-0.123975, -0.762289, -0.585181), "scale": Vector3(1.118335, 1.118335, 1.118334)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666127, 0.000000, -0.080985, 0.741428), "pos": Vector3(0.000000, 0.085694, -0.000001), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-cheek.T.L": {"rot": Quaternion(-0.171778, 0.217995, 0.857867, -0.432476), "pos": Vector3(-0.193788, -0.726665, -0.736222), "scale": Vector3(1.118334, 1.118336, 1.118335)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371601, 0.000001, 0.522111, 0.767667), "pos": Vector3(0.000002, 0.058251, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.863651, 0.339409, -0.372648, 0.006426), "pos": Vector3(-0.173332, -0.662490, -0.530635), "scale": Vector3(1.118333, 1.118337, 1.118334)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.371600, 0.000000, -0.522112, 0.767667), "pos": Vector3(-0.000001, 0.058251, 0.000000), "scale": Vector3(0.999998, 1.000002, 0.999999)},
	"DEF-chin": {"rot": Quaternion(0.554217, 0.236362, 0.701008, -0.381529), "pos": Vector3(-0.143332, 0.353026, 1.003436), "scale": Vector3(1.118327, 1.118350, 1.118327)},
	"DEF-chin.001": {"rot": Quaternion(-0.505837, 0.000000, 0.000000, 0.862629), "pos": Vector3(0.000000, 0.018714, 0.000001), "scale": Vector3(1.000012, 0.999992, 0.999996)},
	"DEF-chin.L": {"rot": Quaternion(-0.526525, 0.000000, 0.288905, 0.799566), "pos": Vector3(-0.000001, 0.069996, -0.000001), "scale": Vector3(0.999998, 1.000002, 0.999999)},
	"DEF-chin.R": {"rot": Quaternion(-0.526525, 0.000001, -0.288905, 0.799566), "pos": Vector3(0.000001, 0.069995, 0.000000), "scale": Vector3(1.000000, 1.000000, 0.999999)},
	"DEF-ear.L": {"rot": Quaternion(-0.244754, 0.705127, -0.071627, 0.661635), "pos": Vector3(-0.390732, -0.831545, -0.672338), "scale": Vector3(1.118334, 1.118335, 1.118335)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.603247, 0.623161, 0.108475, 0.485795), "pos": Vector3(-0.401147, -0.795358, -0.690012), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-ear.L.002": {"rot": Quaternion(0.917232, -0.182059, -0.352132, 0.039287), "pos": Vector3(-0.424043, -0.788717, -0.702056), "scale": Vector3(1.118336, 1.118332, 1.118336)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517756, 0.000000, -0.192014, 0.833702), "pos": Vector3(-0.000001, 0.033812, 0.000000), "scale": Vector3(1.000000, 0.999997, 1.000003)},
	"DEF-ear.L.004": {"rot": Quaternion(0.443235, 0.519928, -0.348253, 0.641823), "pos": Vector3(-0.414032, -0.840900, -0.677646), "scale": Vector3(1.118333, 1.118337, 1.118333)},
	"DEF-ear.R": {"rot": Quaternion(0.007534, 0.740119, -0.120021, 0.661636), "pos": Vector3(-0.125790, -0.682503, -0.554472), "scale": Vector3(1.118334, 1.118335, 1.118335)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.135696, 0.713547, 0.298960, 0.618919), "pos": Vector3(-0.118719, -0.642107, -0.561447), "scale": Vector3(1.118336, 1.118333, 1.118336)},
	"DEF-ear.R.002": {"rot": Quaternion(-0.302730, 0.328280, 0.859671, 0.248097), "pos": Vector3(-0.133776, -0.621156, -0.554538), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.517760, 0.000001, 0.192018, 0.833699), "pos": Vector3(0.000000, 0.033812, 0.000000), "scale": Vector3(0.999999, 1.000003, 0.999999)},
	"DEF-ear.R.004": {"rot": Quaternion(-0.251135, -0.441104, 0.741446, -0.438881), "pos": Vector3(-0.148178, -0.676712, -0.543341), "scale": Vector3(1.118335, 1.118334, 1.118335)},
	"DEF-eye.L": {"rot": Quaternion(0.121660, -0.109632, 0.731723, 0.661635), "pos": Vector3(0.255612, -0.762074, -0.755784), "scale": Vector3(1.118335, 1.118335, 1.118334)},
	"DEF-eye.R": {"rot": Quaternion(0.122956, -0.108029, 0.731744, 0.661635), "pos": Vector3(0.146970, -0.647051, -0.717198), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000001, 0.043890, -0.000001), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.000001, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000001, 0.043890, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-eye_master.L": {"rot": Quaternion(0.122310, -0.088837, 0.734430, 0.661635), "pos": Vector3(0.260666, -0.780711, -0.734742), "scale": Vector3(1.118334, 1.118335, 1.118335)},
	"DEF-eye_master.R": {"rot": Quaternion(0.122311, -0.088837, 0.734429, 0.661635), "pos": Vector3(0.142663, -0.667319, -0.699271), "scale": Vector3(1.118335, 1.118335, 1.118334)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.125337, -0.026811, -0.042045, 0.990860), "pos": Vector3(-0.009310, 0.068554, -0.005065), "scale": Vector3(0.980570, 0.997311, 1.023226)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.115751, 0.022798, 0.043964, 0.992043), "pos": Vector3(0.002404, 0.067423, -0.012433), "scale": Vector3(0.979231, 0.974635, 1.046012)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.096761, 0.007189, -0.013533, 0.995190), "pos": Vector3(-0.004183, 0.048228, -0.000950), "scale": Vector3(1.002788, 1.003839, 0.993407)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.093134, -0.010052, 0.014227, 0.995501), "pos": Vector3(0.000063, 0.048250, -0.003710), "scale": Vector3(0.997367, 1.028305, 0.973840)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.023807, 0.006762, 0.008518, 0.999657), "pos": Vector3(-0.002895, 0.026607, -0.000441), "scale": Vector3(0.992957, 1.001372, 1.005631)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.021672, -0.005284, -0.009053, 0.999710), "pos": Vector3(0.000792, 0.026688, -0.002005), "scale": Vector3(0.994910, 0.994273, 1.010785)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.062554, -0.083293, 0.060901, 0.992694), "pos": Vector3(-0.010782, 0.067797, -0.001601), "scale": Vector3(1.015487, 1.001339, 0.984502)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.053378, 0.079232, -0.059136, 0.993668), "pos": Vector3(0.003183, 0.069165, -0.008930), "scale": Vector3(1.022658, 0.980525, 0.997843)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.079888, 0.028071, -0.022674, 0.996150), "pos": Vector3(-0.005080, 0.057421, -0.000589), "scale": Vector3(0.994668, 0.996365, 1.008942)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.078501, -0.028372, 0.022553, 0.996255), "pos": Vector3(0.000997, 0.057432, -0.004873), "scale": Vector3(0.985518, 1.023263, 0.990836)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.014167, -0.025601, 0.004752, 0.999561), "pos": Vector3(-0.002635, 0.024015, -0.000265), "scale": Vector3(1.010025, 1.001080, 0.988786)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.013104, 0.025588, -0.005233, 0.999573), "pos": Vector3(0.000951, 0.024072, -0.001899), "scale": Vector3(1.015072, 0.996604, 0.988151)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.033380, -0.074615, 0.152929, 0.984851), "pos": Vector3(-0.007710, 0.060541, 0.005824), "scale": Vector3(1.043687, 0.983119, 0.973311)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.023706, 0.072647, -0.150338, 0.985677), "pos": Vector3(0.002185, 0.065510, -0.000535), "scale": Vector3(1.040098, 0.970492, 0.989592)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.089315, -0.042519, 0.040111, 0.994287), "pos": Vector3(-0.003272, 0.042511, 0.000266), "scale": Vector3(1.004329, 1.015098, 0.980467)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.087090, 0.040193, -0.042465, 0.994483), "pos": Vector3(0.000435, 0.042547, -0.002931), "scale": Vector3(1.018290, 1.031147, 0.948717)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.005550, -0.034733, 0.015639, 0.999259), "pos": Vector3(-0.001924, 0.018813, 0.000141), "scale": Vector3(1.009490, 1.006090, 0.984248)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.002800, 0.037797, -0.015542, 0.999161), "pos": Vector3(0.000780, 0.018844, -0.001490), "scale": Vector3(1.017820, 1.001762, 0.980346)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041449, -0.019698, 0.122721, 0.991380), "pos": Vector3(-0.009434, 0.063992, 0.003225), "scale": Vector3(1.021934, 0.995905, 0.983343)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.031843, 0.016592, -0.121183, 0.991981), "pos": Vector3(0.003354, 0.067412, -0.004346), "scale": Vector3(1.025474, 0.978378, 0.997059)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.089125, -0.004049, 0.004996, 0.996000), "pos": Vector3(-0.004997, 0.057732, -0.000350), "scale": Vector3(0.999105, 1.006488, 0.994429)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.087244, 0.002742, -0.005767, 0.996167), "pos": Vector3(0.000923, 0.057759, -0.004636), "scale": Vector3(1.000769, 1.029309, 0.969056)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.015170, -0.062654, 0.006884, 0.997896), "pos": Vector3(-0.002518, 0.022713, -0.000122), "scale": Vector3(1.025420, 1.002286, 0.971563)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.013604, 0.063763, -0.007035, 0.997848), "pos": Vector3(0.000995, 0.022765, -0.001846), "scale": Vector3(1.035998, 0.996933, 0.965925)},
	"DEF-foot.L": {"rot": Quaternion(-0.288022, 0.274124, 0.028141, 0.917119), "pos": Vector3(-0.004707, 0.268766, 0.007984), "scale": Vector3(0.870559, 1.217940, 1.041672)},
	"DEF-foot.R": {"rot": Quaternion(-0.301525, -0.215143, -0.038567, 0.928067), "pos": Vector3(0.004512, 0.268663, 0.011071), "scale": Vector3(0.869380, 1.181219, 1.075693)},
	"DEF-forearm.L": {"rot": Quaternion(0.435901, 0.042608, -0.008010, 0.898950), "pos": Vector3(-0.003789, 0.168925, -0.007360), "scale": Vector3(1.006958, 1.053263, 0.985805)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.000765, 0.098118, -0.000744, 0.995174), "pos": Vector3(-0.014029, 0.108935, -0.017341), "scale": Vector3(1.060683, 1.060683, 1.060683)},
	"DEF-forearm.R": {"rot": Quaternion(0.270323, -0.020255, -0.002168, 0.962554), "pos": Vector3(0.011862, 0.164538, -0.017419), "scale": Vector3(0.965499, 1.108636, 0.982843)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.005326, -0.128395, -0.005769, 0.991692), "pos": Vector3(0.018602, 0.108934, -0.016331), "scale": Vector3(1.168911, 1.025491, 1.087854)},
	"DEF-forehead.L": {"rot": Quaternion(0.985124, 0.046835, -0.056834, 0.155262), "pos": Vector3(-0.128669, -0.608927, -0.697294), "scale": Vector3(1.118334, 1.118335, 1.118335)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.962051, 0.087338, -0.172460, 0.192580), "pos": Vector3(-0.146279, -0.618599, -0.734051), "scale": Vector3(1.118329, 1.118345, 1.118330)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.876897, -0.055845, -0.458889, 0.131735), "pos": Vector3(-0.201533, -0.636704, -0.771455), "scale": Vector3(1.118336, 1.118333, 1.118335)},
	"DEF-forehead.R": {"rot": Quaternion(0.053034, 0.140257, 0.987591, -0.046685), "pos": Vector3(-0.122978, -0.591073, -0.640099), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-forehead.R.001": {"rot": Quaternion(-0.047012, 0.094119, 0.987668, -0.115947), "pos": Vector3(-0.133125, -0.577332, -0.601851), "scale": Vector3(1.118332, 1.118341, 1.118331)},
	"DEF-forehead.R.002": {"rot": Quaternion(-0.369730, 0.140218, 0.915781, -0.070600), "pos": Vector3(-0.179652, -0.568062, -0.551562), "scale": Vector3(1.118335, 1.118333, 1.118336)},
	"DEF-hand.L": {"rot": Quaternion(-0.161468, 0.094938, 0.479464, 0.857338), "pos": Vector3(-0.009948, 0.102711, -0.018475), "scale": Vector3(1.057203, 1.057203, 1.057203)},
	"DEF-hand.R": {"rot": Quaternion(-0.067326, -0.127352, -0.388969, 0.909918), "pos": Vector3(0.010891, 0.106591, -0.017663), "scale": Vector3(1.024285, 1.024285, 1.024285)},
	"DEF-jaw": {"rot": Quaternion(-0.386904, -0.465432, -0.575023, 0.550479), "pos": Vector3(-0.199739, 0.350794, 0.997228), "scale": Vector3(1.118334, 1.118336, 1.118334)},
	"DEF-jaw.L": {"rot": Quaternion(-0.042576, -0.731413, -0.016237, 0.680411), "pos": Vector3(-0.250408, 0.200046, 1.070299), "scale": Vector3(1.118334, 1.118335, 1.118334)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298708, 0.000000, 0.157656, 0.941232), "pos": Vector3(0.000001, 0.055257, 0.000001), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-jaw.R": {"rot": Quaternion(0.188097, -0.708952, -0.227993, 0.640333), "pos": Vector3(-0.228491, 0.263303, 0.848400), "scale": Vector3(1.118334, 1.118335, 1.118335)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298708, 0.000000, -0.157656, 0.941232), "pos": Vector3(-0.000001, 0.055256, 0.000001), "scale": Vector3(1.000001, 1.000000, 1.000000)},
	"DEF-jaw_master": {"rot": Quaternion(-0.122311, -0.662720, -0.328756, 0.661635), "pos": Vector3(-0.239449, 0.231675, 0.959349), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-lid.B.L": {"rot": Quaternion(0.558540, -0.305285, 0.734810, -0.234281), "pos": Vector3(0.202610, -0.758231, -0.733406), "scale": Vector3(1.118329, 1.118346, 1.118329)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097237, -0.016501, -0.126261, 0.987082), "pos": Vector3(0.000000, 0.012512, 0.000000), "scale": Vector3(1.000010, 0.999981, 1.000010)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224859, -0.023278, -0.148976, 0.962654), "pos": Vector3(0.000000, 0.016664, 0.000001), "scale": Vector3(0.999993, 1.000012, 0.999995)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022738, -0.014685, -0.315984, 0.948378), "pos": Vector3(-0.000001, 0.019080, -0.000001), "scale": Vector3(0.999998, 1.000004, 0.999998)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.124484, 0.571442, 0.012891, 0.811043), "pos": Vector3(0.089759, -0.696611, -0.714131), "scale": Vector3(1.118321, 1.118362, 1.118322)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097244, 0.016501, 0.126272, 0.987080), "pos": Vector3(-0.000001, 0.012511, 0.000001), "scale": Vector3(1.000012, 0.999978, 1.000011)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224860, 0.023279, 0.148970, 0.962655), "pos": Vector3(0.000000, 0.016663, 0.000000), "scale": Vector3(0.999995, 1.000008, 0.999997)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022742, 0.014686, 0.315989, 0.948377), "pos": Vector3(0.000000, 0.019080, 0.000000), "scale": Vector3(0.999991, 1.000015, 0.999995)},
	"DEF-lid.T.L": {"rot": Quaternion(0.153832, 0.639614, 0.605501, 0.447881), "pos": Vector3(0.218757, -0.816777, -0.744112), "scale": Vector3(1.118335, 1.118334, 1.118335)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145646, 0.031517, -0.342100, 0.927772), "pos": Vector3(0.000000, 0.013585, 0.000000), "scale": Vector3(1.000002, 0.999998, 1.000001)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158858, 0.029528, -0.159887, 0.973822), "pos": Vector3(-0.000001, 0.021753, -0.000001), "scale": Vector3(0.999994, 1.000009, 0.999995)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.244101, -0.002721, -0.303537, 0.921017), "pos": Vector3(0.000000, 0.014575, 0.000001), "scale": Vector3(1.000005, 0.999992, 1.000005)},
	"DEF-lid.T.R": {"rot": Quaternion(0.773123, 0.073524, 0.528514, 0.342854), "pos": Vector3(0.094497, -0.640508, -0.688972), "scale": Vector3(1.118329, 1.118346, 1.118329)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145649, -0.031516, 0.342103, 0.927771), "pos": Vector3(-0.000001, 0.013584, -0.000001), "scale": Vector3(0.999999, 0.999996, 1.000005)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158856, -0.029526, 0.159876, 0.973824), "pos": Vector3(0.000001, 0.021754, 0.000000), "scale": Vector3(0.999997, 1.000004, 0.999998)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.244102, 0.002719, 0.303552, 0.921012), "pos": Vector3(0.000000, 0.014573, 0.000001), "scale": Vector3(0.999991, 1.000015, 0.999995)},
	"DEF-lip.B.L": {"rot": Quaternion(0.834544, -0.103952, 0.163334, 0.515802), "pos": Vector3(-0.112558, 0.297546, 0.990659), "scale": Vector3(1.118337, 1.118329, 1.118338)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.087979, 0.029606, 0.163551, 0.982158), "pos": Vector3(0.000000, 0.015501, 0.000000), "scale": Vector3(0.999998, 1.000005, 0.999997)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.105830, 0.731414, -0.673643, -0.006171), "pos": Vector3(-0.112558, 0.297546, 0.990659), "scale": Vector3(1.118337, 1.118331, 1.118337)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087988, -0.029607, -0.163557, 0.982156), "pos": Vector3(0.000000, 0.015501, 0.000000), "scale": Vector3(0.999997, 1.000006, 0.999997)},
	"DEF-lip.T.L": {"rot": Quaternion(0.729434, -0.218874, 0.111773, 0.638378), "pos": Vector3(-0.105380, 0.279619, 0.986259), "scale": Vector3(1.118334, 1.118336, 1.118334)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002950, -0.082348, 0.196997, 0.976935), "pos": Vector3(-0.000001, 0.016616, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"DEF-lip.T.R": {"rot": Quaternion(-0.097770, 0.830943, -0.534687, -0.118677), "pos": Vector3(-0.105380, 0.279619, 0.986259), "scale": Vector3(1.118336, 1.118333, 1.118336)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002948, 0.082348, -0.196998, 0.976935), "pos": Vector3(0.000001, 0.016617, 0.000001), "scale": Vector3(0.999999, 1.000003, 0.999998)},
	"DEF-nose": {"rot": Quaternion(-0.623789, -0.060334, 0.737319, -0.252206), "pos": Vector3(-0.122872, -0.685254, -0.642377), "scale": Vector3(1.118329, 1.118347, 1.118329)},
	"DEF-nose.001": {"rot": Quaternion(-0.148098, 0.000000, 0.000001, 0.988973), "pos": Vector3(0.000000, 0.021988, 0.000000), "scale": Vector3(1.000008, 0.999985, 1.000007)},
	"DEF-nose.002": {"rot": Quaternion(-0.285514, 0.433152, -0.514878, 0.682467), "pos": Vector3(0.089236, -0.790593, -0.701949), "scale": Vector3(1.118345, 1.118316, 1.118344)},
	"DEF-nose.003": {"rot": Quaternion(0.262769, 0.000001, -0.000002, 0.964859), "pos": Vector3(0.000000, 0.015603, 0.000000), "scale": Vector3(0.999991, 1.000009, 0.999999)},
	"DEF-nose.004": {"rot": Quaternion(-0.653093, 0.044112, 0.738467, -0.161835), "pos": Vector3(-0.108565, -0.751041, -0.623266), "scale": Vector3(1.118340, 1.118323, 1.118340)},
	"DEF-nose.L": {"rot": Quaternion(-0.023360, -0.176837, 0.035903, 0.983308), "pos": Vector3(0.000000, 0.045920, 0.000001), "scale": Vector3(1.000000, 0.999999, 0.999999)},
	"DEF-nose.L.001": {"rot": Quaternion(0.341627, 0.034813, 0.512641, 0.786943), "pos": Vector3(0.119911, -0.800033, -0.724411), "scale": Vector3(1.118336, 1.118332, 1.118336)},
	"DEF-nose.R": {"rot": Quaternion(-0.023362, 0.176837, -0.035903, 0.983308), "pos": Vector3(0.000000, 0.045920, 0.000001), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"DEF-nose.R.001": {"rot": Quaternion(0.153136, 0.093989, 0.897698, 0.402311), "pos": Vector3(0.116404, -0.764792, -0.713386), "scale": Vector3(1.118336, 1.118331, 1.118337)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.002666, -0.015073, -0.000701, 0.999883), "pos": Vector3(-0.002127, 0.001671, -0.002282), "scale": Vector3(0.956869, 1.031684, 1.011518)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.010250, 0.009293, 0.000542, 0.999904), "pos": Vector3(0.000432, 0.000869, -0.004401), "scale": Vector3(0.967826, 1.027690, 1.005045)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.000100, -0.014102, 0.003338, 0.999895), "pos": Vector3(-0.003207, -0.000331, -0.000679), "scale": Vector3(1.002703, 0.982975, 1.015620)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.009456, 0.011352, -0.000840, 0.999890), "pos": Vector3(0.001381, 0.000108, -0.002650), "scale": Vector3(0.985244, 0.994604, 1.021276)},
	"DEF-palm.03.L": {"rot": Quaternion(0.002647, -0.011259, 0.005913, 0.999916), "pos": Vector3(-0.002959, -0.001932, 0.001547), "scale": Vector3(1.058587, 0.952424, 0.987635)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.007315, 0.009459, -0.002735, 0.999925), "pos": Vector3(0.001724, -0.000469, -0.000349), "scale": Vector3(1.031317, 0.977650, 0.991734)},
	"DEF-palm.04.L": {"rot": Quaternion(0.004378, -0.011355, 0.006717, 0.999903), "pos": Vector3(-0.002397, -0.003043, 0.003246), "scale": Vector3(1.054476, 0.934895, 1.008558)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.006256, 0.012732, -0.002533, 0.999896), "pos": Vector3(0.001620, -0.000741, 0.001750), "scale": Vector3(1.003845, 0.970557, 1.026287)},
	"DEF-pelvis.L": {"rot": Quaternion(0.388484, 0.454847, 0.545886, 0.586688), "pos": Vector3(-0.217444, -0.613584, -0.656125), "scale": Vector3(1.118334, 1.118335, 1.118335)},
	"DEF-pelvis.R": {"rot": Quaternion(0.257277, 0.727068, 0.246939, 0.586688), "pos": Vector3(-0.159754, -0.772592, -0.481505), "scale": Vector3(1.118334, 1.118335, 1.118335)},
	"DEF-shin.L": {"rot": Quaternion(0.757038, -0.174882, 0.196505, 0.598076), "pos": Vector3(0.000000, 0.198956, 0.000000), "scale": Vector3(1.116382, 0.706124, 1.270778)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.008812, 0.275138, -0.002329, 0.961362), "pos": Vector3(0.000162, 0.268812, 0.004389), "scale": Vector3(0.996681, 0.999702, 1.004271)},
	"DEF-shin.R": {"rot": Quaternion(0.571626, 0.205832, -0.123647, 0.784594), "pos": Vector3(0.000000, 0.198955, -0.000001), "scale": Vector3(1.218456, 0.765433, 1.076053)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.007217, -0.215847, 0.001112, 0.976400), "pos": Vector3(-0.000289, 0.268693, 0.008000), "scale": Vector3(1.004262, 0.999567, 0.996580)},
	"DEF-shoulder.L": {"rot": Quaternion(0.109126, -0.094506, 0.639082, 0.755469), "pos": Vector3(-0.635539, -0.281842, -0.720043), "scale": Vector3(1.242866, 1.248266, 1.242868)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.109126, 0.094506, 0.639082, 0.755469), "pos": Vector3(0.582990, 0.247634, -0.722402), "scale": Vector3(1.242866, 1.248266, 1.242868)},
	"DEF-spine": {"rot": Quaternion(0.365108, 0.332669, 0.632462, 0.596673), "pos": Vector3(0.222516, 0.508161, 0.149735), "scale": Vector3(1.118335, 1.118335, 1.118334)},
	"DEF-spine.001": {"rot": Quaternion(-0.192380, -0.015388, -0.068396, 0.978813), "pos": Vector3(0.000000, 0.161688, 0.000000), "scale": Vector3(0.874188, 1.308548, 0.874189)},
	"DEF-spine.002": {"rot": Quaternion(0.026550, -0.022231, -0.037765, 0.998686), "pos": Vector3(0.000000, 0.146198, 0.000000), "scale": Vector3(1.020265, 1.045077, 1.019361)},
	"DEF-spine.003": {"rot": Quaternion(0.158441, 0.001188, 0.012008, 0.987295), "pos": Vector3(0.003990, 0.133272, 0.002676), "scale": Vector3(1.250563, 0.874267, 1.205554)},
	"DEF-spine.004": {"rot": Quaternion(0.195763, 0.002454, 0.005298, 0.980634), "pos": Vector3(0.001370, 0.108917, 0.010841), "scale": Vector3(0.878883, 1.032376, 0.784266)},
	"DEF-spine.005": {"rot": Quaternion(-0.013840, 0.086404, -0.002438, 0.996161), "pos": Vector3(0.001401, 0.083169, 0.010525), "scale": Vector3(1.004020, 0.991991, 1.004114)},
	"DEF-spine.006": {"rot": Quaternion(0.084129, 0.052428, -0.127462, 0.986877), "pos": Vector3(-0.000147, 0.089685, 0.008644), "scale": Vector3(1.026063, 0.993887, 0.981805)},
	"DEF-teeth.B": {"rot": Quaternion(-0.122310, 0.088837, 0.734430, 0.661635), "pos": Vector3(-0.122332, 0.763918, -0.721527), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-teeth.T": {"rot": Quaternion(-0.122310, 0.088837, 0.734430, 0.661635), "pos": Vector3(-0.118254, 0.777832, -0.719685), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-temple.L": {"rot": Quaternion(-0.663541, 0.184838, 0.709178, -0.150383), "pos": Vector3(-0.248256, -0.685353, -0.764048), "scale": Vector3(1.118335, 1.118333, 1.118335)},
	"DEF-temple.R": {"rot": Quaternion(-0.666017, 0.071404, 0.742228, -0.020502), "pos": Vector3(-0.224142, -0.609704, -0.521707), "scale": Vector3(1.118336, 1.118332, 1.118335)},
	"DEF-thigh.L": {"rot": Quaternion(0.648113, 0.525113, -0.218679, 0.506344), "pos": Vector3(0.079649, 0.075817, 0.019652), "scale": Vector3(1.046255, 0.913535, 1.046255)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.195895, 0.000000, 0.980625), "pos": Vector3(0.000000, 0.198956, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.767879, -0.299110, 0.108681, 0.555952), "pos": Vector3(-0.079649, 0.075816, 0.019653), "scale": Vector3(0.954258, 1.098167, 0.954259)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.000000, 0.220790, 0.000000, 0.975321), "pos": Vector3(0.000000, 0.198956, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.067345, 0.697102, 0.168118, 0.693722), "pos": Vector3(-0.000184, 0.000178, 0.011016), "scale": Vector3(1.036372, 1.065895, 0.890471)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.073964, -0.702676, -0.161844, 0.688900), "pos": Vector3(-0.002040, -0.001215, 0.008822), "scale": Vector3(1.049983, 1.001656, 0.947190)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.191060, 0.015548, -0.031240, 0.980958), "pos": Vector3(0.005902, 0.081118, -0.004602), "scale": Vector3(0.998650, 0.967565, 1.033277)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.196071, -0.013294, 0.026132, 0.980151), "pos": Vector3(-0.010564, 0.080651, 0.000921), "scale": Vector3(0.992536, 1.013220, 0.994383)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.058699, -0.019998, -0.018686, 0.997900), "pos": Vector3(0.000901, 0.029464, -0.001153), "scale": Vector3(0.988984, 0.991331, 1.019444)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.057708, 0.018067, 0.019752, 0.997975), "pos": Vector3(-0.002647, 0.029390, 0.000062), "scale": Vector3(0.982700, 1.004271, 1.012798)},
	"DEF-toe.L": {"rot": Quaternion(-0.011771, 0.987142, -0.159372, 0.003710), "pos": Vector3(-0.009929, 0.101187, 0.024887), "scale": Vector3(0.998322, 0.857659, 1.128919)},
	"DEF-toe.R": {"rot": Quaternion(0.007201, 0.986287, -0.164851, -0.003301), "pos": Vector3(0.006919, 0.101123, 0.024315), "scale": Vector3(0.999326, 0.848808, 1.133012)},
	"DEF-tongue": {"rot": Quaternion(0.566890, -0.554093, 0.490163, 0.362432), "pos": Vector3(-0.135053, 0.297343, 0.988380), "scale": Vector3(1.118334, 1.118336, 1.118335)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185163, 0.000000, 0.000000, 0.982708), "pos": Vector3(0.000000, 0.019861, 0.000000), "scale": Vector3(1.000001, 0.999998, 1.000000)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360017, 0.000000, 0.000000, 0.932946), "pos": Vector3(0.000000, 0.026374, 0.000001), "scale": Vector3(0.999996, 1.000008, 0.999996)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.179237, -0.584620, 0.748950, -0.255280), "pos": Vector3(0.167109, 0.208348, 0.019228), "scale": Vector3(0.972607, 0.972607, 0.972607)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000000, 0.044662, 0.000000, 0.999002), "pos": Vector3(-0.004430, 0.168927, -0.006991), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.050580, -0.434967, 0.860527, 0.260266), "pos": Vector3(-0.161104, 0.192831, 0.020676), "scale": Vector3(0.972607, 0.972607, 0.972607)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.000000, -0.021489, 0.000000, 0.999769), "pos": Vector3(0.012597, 0.164539, -0.016893), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"breast.L.002": {"rot": Quaternion(0.141074, 0.035072, 0.122044, 0.981821), "pos": Vector3(-0.000083, 0.050634, 0.000003), "scale": Vector3(0.999213, 1.000757, 1.000030)},
	"breast.L.004": {"rot": Quaternion(-0.060100, -0.032746, 0.812326, 0.579173), "pos": Vector3(0.198152, -0.597248, -0.740538), "scale": Vector3(1.247363, 1.243776, 1.242864)},
	"breast.R.002": {"rot": Quaternion(0.141074, -0.035071, -0.122044, 0.981821), "pos": Vector3(0.000099, 0.050634, -0.000006), "scale": Vector3(0.999040, 1.000770, 1.000189)},
	"breast.R.004": {"rot": Quaternion(-0.030075, -0.053009, 0.442019, 0.894933), "pos": Vector3(0.059063, -0.401339, -0.740818), "scale": Vector3(1.246754, 1.244384, 1.242868)},
	"butt.l": {"rot": Quaternion(0.117371, 0.935166, 0.329649, -0.054962), "pos": Vector3(0.104472, 0.560575, 0.773218), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"butt.r": {"rot": Quaternion(0.024214, -0.325472, -0.191936, 0.925550), "pos": Vector3(0.293599, 0.619165, 0.577440), "scale": Vector3(1.118335, 1.118335, 1.118334)},
}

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


## Engajamento cabeça↔peça (0..1): 1 quando a cabeça está mais
## próxima da peça (início do loop — ponta→lábios mínimo medido no
## palco, 62,3 mm em f630), 0 quando está mais longe (meio do loop —
## 190,2 mm em f642). É o inverso de loop_fraction(): a peça é
## estática no palco e a cabeça se move ao redor dela, então a
## introdução é a proximidade da cabeça. Depois da parada
## (HEAD_STOP_FRAME) a cabeça segura a posição engajada: 1.
func engagement_fraction(frame: float) -> float:
	if frame >= HEAD_STOP_FRAME:
		return 1.0
	return 1.0 - loop_fraction(frame)


## Fração do drive labial (0..1): segue o ENGAGEMENT, não o ciclo
## (V-VAL-10: a boca abria quando a cabeça se afastava da peça).
## Na retirada (primeira metade do loop, a cabeça se afastando) a
## boca segue a peça para fora (sucção, V24): segura SUCTION_HOLD
## da abertura no meio da retirada em vez de fechar junto com o
## engajamento — o lábio fica 0,85 no meio da retirada (engajamento
## 0,5) contra 0,5 sem a sucção. Contínua nos dois lados do meio do
## loop (0 nos dois) e no wrap (1 nos dois). Depois da parada, 1
## (boca segurada aberta ao redor da peça, como no source).
func lip_fraction(frame: float) -> float:
	if frame >= HEAD_STOP_FRAME:
		return 1.0
	var phase := _loop_phase(frame)
	var e := engagement_fraction(frame)
	if phase < 0.5:
		return clampf(e + SUCTION_HOLD * sin(TAU * phase), 0.0, 1.0)
	return e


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
## retirada; 1 no engajamento máximo e na parada, 0 no meio do loop).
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


## Âncora do depósito no `.blend` (coords Godot): a boca (DEF-jaw do
## `rig.002` em f750, corpo congelado desde f694) — o fio desce da
## boca por gravidade. O palco ancora no DEF-jaw (que só roda).
func fluid_anchor_blend() -> Vector3:
	return Vector3(-0.1501, 0.4097, -0.0227)


func fluid_anchor_bones() -> Array:
	return ["DEF-jaw"]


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
	"DEF-breast.L": {"rot": [Vector3(-0.19487, 0.04481, -0.13739), Vector3(-0.16941, 0.03267, -0.11381), Vector3(-0.09874, 0.01158, -0.05994), Vector3(-0.00128, -0.00095, -0.00007), Vector3(0.09899, 0.00197, 0.05039), Vector3(0.17640, 0.01425, 0.08427), Vector3(0.20762, 0.02219, 0.09697), Vector3(0.17827, 0.01666, 0.08461), Vector3(0.10281, 0.00610, 0.05087), Vector3(0.00419, 0.00387, 0.00037), Vector3(-0.09295, 0.01579, -0.05958), Vector3(-0.16550, 0.03513, -0.11354), Vector3(-0.19487, 0.04481, -0.13739), Vector3(-0.16941, 0.03268, -0.11380), Vector3(-0.09827, 0.01187, -0.05992), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.10058, 0.00348, 0.05055), Vector3(0.17762, 0.01574, 0.08447), Vector3(0.20809, 0.02285, 0.09707), Vector3(0.17827, 0.01666, 0.08461), Vector3(0.10281, 0.00610, 0.05087), Vector3(0.00419, 0.00387, 0.00037), Vector3(-0.09295, 0.01579, -0.05958), Vector3(-0.16550, 0.03513, -0.11354), Vector3(-0.19487, 0.04481, -0.13739), Vector3(-0.18987, 0.04130, -0.13180), Vector3(-0.17398, 0.03475, -0.11793), Vector3(-0.15265, 0.02722, -0.10052), Vector3(-0.13077, 0.02073, -0.08382), Vector3(-0.11354, 0.01648, -0.07143), Vector3(-0.10633, 0.01511, -0.06658), Vector3(-0.10610, 0.01526, -0.06656), Vector3(-0.10610, 0.01526, -0.06656)], "pos": [Vector3(0.00777, 0.02048, 0.03523), Vector3(0.00661, 0.01744, 0.03013), Vector3(0.00369, 0.00989, 0.01710), Vector3(-0.00004, 0.00000, 0.00010), Vector3(-0.00363, -0.00993, -0.01696), Vector3(-0.00622, -0.01753, -0.03014), Vector3(-0.00709, -0.02048, -0.03553), Vector3(-0.00587, -0.01732, -0.03048), Vector3(-0.00317, -0.00966, -0.01751), Vector3(0.00029, 0.00020, -0.00050), Vector3(0.00382, 0.01002, 0.01661), Vector3(0.00662, 0.01752, 0.02985), Vector3(0.00777, 0.02048, 0.03523), Vector3(0.00661, 0.01744, 0.03012), Vector3(0.00369, 0.00988, 0.01708), Vector3(0.00000, 0.00000, 0.00000), Vector3(-0.00349, -0.00988, -0.01714), Vector3(-0.00602, -0.01742, -0.03034), Vector3(-0.00698, -0.02041, -0.03562), Vector3(-0.00587, -0.01732, -0.03048), Vector3(-0.00317, -0.00966, -0.01751), Vector3(0.00029, 0.00020, -0.00050), Vector3(0.00382, 0.01002, 0.01661), Vector3(0.00662, 0.01752, 0.02985), Vector3(0.00777, 0.02048, 0.03523), Vector3(0.00750, 0.01975, 0.03409), Vector3(0.00681, 0.01798, 0.03104), Vector3(0.00592, 0.01568, 0.02705), Vector3(0.00504, 0.01338, 0.02304), Vector3(0.00436, 0.01161, 0.01995), Vector3(0.00409, 0.01090, 0.01870), Vector3(0.00410, 0.01090, 0.01868), Vector3(0.00410, 0.01090, 0.01868)]},
	"DEF-breast.R": {"rot": [Vector3(-0.21941, 0.02330, -0.08767), Vector3(-0.18902, 0.01473, -0.07186), Vector3(-0.10828, 0.00230, -0.03712), Vector3(-0.00114, -0.00112, 0.00010), Vector3(0.10599, 0.00816, 0.03054), Vector3(0.18737, 0.02350, 0.05067), Vector3(0.21988, 0.03229, 0.05821), Vector3(0.18895, 0.02612, 0.05085), Vector3(0.10929, 0.01275, 0.03064), Vector3(0.00367, 0.00442, -0.00010), Vector3(-0.10309, 0.00738, -0.03755), Vector3(-0.18549, 0.01784, -0.07222), Vector3(-0.21941, 0.02330, -0.08767), Vector3(-0.18902, 0.01473, -0.07186), Vector3(-0.10785, 0.00266, -0.03717), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.10738, 0.00986, 0.03052), Vector3(0.18841, 0.02513, 0.05076), Vector3(0.22026, 0.03301, 0.05828), Vector3(0.18895, 0.02612, 0.05085), Vector3(0.10929, 0.01275, 0.03064), Vector3(0.00367, 0.00442, -0.00010), Vector3(-0.10309, 0.00738, -0.03755), Vector3(-0.18549, 0.01784, -0.07222), Vector3(-0.21941, 0.02330, -0.08767), Vector3(-0.21313, 0.02049, -0.08377), Vector3(-0.19444, 0.01619, -0.07462), Vector3(-0.16973, 0.01153, -0.06328), Vector3(-0.14474, 0.00780, -0.05253), Vector3(-0.12529, 0.00560, -0.04465), Vector3(-0.11725, 0.00507, -0.04160), Vector3(-0.11705, 0.00526, -0.04162), Vector3(-0.11705, 0.00526, -0.04162)], "pos": [Vector3(0.00466, 0.02726, 0.00892), Vector3(0.00395, 0.02361, 0.00763), Vector3(0.00220, 0.01362, 0.00430), Vector3(-0.00004, 0.00031, -0.00001), Vector3(-0.00219, -0.01317, -0.00421), Vector3(-0.00375, -0.02360, -0.00732), Vector3(-0.00428, -0.02790, -0.00847), Vector3(-0.00354, -0.02410, -0.00712), Vector3(-0.00190, -0.01417, -0.00397), Vector3(0.00020, -0.00105, 0.00012), Vector3(0.00233, 0.01228, 0.00428), Vector3(0.00399, 0.02277, 0.00755), Vector3(0.00466, 0.02726, 0.00892), Vector3(0.00395, 0.02361, 0.00763), Vector3(0.00220, 0.01351, 0.00429), Vector3(0.00000, 0.00000, 0.00000), Vector3(-0.00209, -0.01358, -0.00414), Vector3(-0.00362, -0.02393, -0.00721), Vector3(-0.00422, -0.02803, -0.00841), Vector3(-0.00354, -0.02410, -0.00712), Vector3(-0.00190, -0.01417, -0.00397), Vector3(0.00020, -0.00105, 0.00012), Vector3(0.00233, 0.01228, 0.00428), Vector3(0.00399, 0.02277, 0.00755), Vector3(0.00466, 0.02726, 0.00892), Vector3(0.00449, 0.02659, 0.00864), Vector3(0.00407, 0.02425, 0.00786), Vector3(0.00354, 0.02115, 0.00684), Vector3(0.00301, 0.01801, 0.00581), Vector3(0.00261, 0.01555, 0.00503), Vector3(0.00246, 0.01450, 0.00471), Vector3(0.00246, 0.01445, 0.00471), Vector3(0.00246, 0.01445, 0.00471)]},
	"DEF-forearm.L": {"rot": [Vector3(-0.12011, 0.07473, 0.03628), Vector3(-0.12979, 0.07302, 0.03565), Vector3(-0.08541, 0.05713, 0.02719), Vector3(-0.02208, 0.02235, 0.01030), Vector3(0.00861, -0.02258, -0.01028), Vector3(-0.01472, -0.05800, -0.02680), Vector3(-0.05343, -0.07988, -0.03774), Vector3(-0.06210, -0.08196, -0.03893), Vector3(-0.03191, -0.06105, -0.02852), Vector3(-0.00065, -0.02342, -0.01074), Vector3(-0.01330, 0.02278, 0.01048), Vector3(-0.06904, 0.06025, 0.02844), Vector3(-0.12195, 0.07538, 0.03663), Vector3(-0.12671, 0.07124, 0.03472), Vector3(-0.06752, 0.04795, 0.02260), Vector3(0.00000, 0.00000, 0.00000), Vector3(-0.00305, -0.04592, -0.02107), Vector3(-0.05224, -0.07443, -0.03515), Vector3(-0.07277, -0.08565, -0.04094), Vector3(-0.06210, -0.08196, -0.03893), Vector3(-0.03191, -0.06105, -0.02852), Vector3(-0.00065, -0.02342, -0.01074), Vector3(-0.01330, 0.02278, 0.01048), Vector3(-0.06904, 0.06025, 0.02844), Vector3(-0.12195, 0.07538, 0.03663), Vector3(-0.13875, 0.07762, 0.03811), Vector3(-0.13009, 0.07645, 0.03734), Vector3(-0.11616, 0.07379, 0.03575), Vector3(-0.09971, 0.07004, 0.03362), Vector3(-0.08450, 0.06587, 0.03136), Vector3(-0.07365, 0.06235, 0.02951), Vector3(-0.06968, 0.06086, 0.02875), Vector3(-0.06975, 0.06086, 0.02875)], "pos": [Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000)]},
	"DEF-forearm.L.001": {"rot": [Vector3(0.00000, -0.00366, 0.00000), Vector3(0.00000, -0.01231, 0.00000), Vector3(0.00000, -0.00049, 0.00000), Vector3(0.00000, 0.01283, 0.00000), Vector3(0.00000, -0.03677, 0.00000), Vector3(0.00000, -0.16522, 0.00000), Vector3(0.00000, -0.26746, 0.00000), Vector3(0.00000, -0.28322, 0.00000), Vector3(0.00000, -0.20144, 0.00000), Vector3(0.00000, -0.06739, 0.00000), Vector3(0.00000, 0.01725, 0.00000), Vector3(0.00000, 0.01741, 0.00000), Vector3(0.00000, -0.00438, 0.00000), Vector3(0.00000, -0.01096, 0.00000), Vector3(0.00000, 0.00539, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, -0.12867, 0.00000), Vector3(0.00000, -0.27070, 0.00000), Vector3(0.00000, -0.31094, 0.00000), Vector3(0.00000, -0.28322, 0.00000), Vector3(0.00000, -0.20144, 0.00000), Vector3(0.00000, -0.06739, 0.00000), Vector3(0.00000, 0.01725, 0.00000), Vector3(0.00000, 0.01741, 0.00000), Vector3(0.00000, -0.00438, 0.00000), Vector3(0.00000, -0.01596, 0.00000), Vector3(0.00000, -0.01650, 0.00000), Vector3(0.00000, -0.01200, 0.00000), Vector3(0.00000, -0.00636, 0.00000), Vector3(0.00000, -0.00115, 0.00000), Vector3(0.00000, 0.00249, 0.00000), Vector3(0.00000, 0.00414, 0.00000), Vector3(0.00000, 0.00429, 0.00000)], "pos": [Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(-0.00001, 0.00000, 0.00000), Vector3(-0.00001, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(-0.00001, 0.00000, 0.00000), Vector3(-0.00001, 0.00000, 0.00000), Vector3(-0.00001, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000)]},
	"DEF-forearm.R": {"rot": [Vector3(-0.05117, 0.01762, 0.02068), Vector3(-0.03320, 0.01348, 0.01539), Vector3(-0.01657, 0.00783, 0.00872), Vector3(-0.00677, 0.00338, 0.00373), Vector3(-0.00480, 0.00143, 0.00167), Vector3(-0.00934, 0.00188, 0.00229), Vector3(-0.01815, 0.00413, 0.00495), Vector3(-0.02947, 0.00763, 0.00906), Vector3(-0.04039, 0.01161, 0.01376), Vector3(-0.05109, 0.01530, 0.01823), Vector3(-0.05925, 0.01816, 0.02173), Vector3(-0.06066, 0.01941, 0.02316), Vector3(-0.05171, 0.01811, 0.02128), Vector3(-0.02950, 0.01285, 0.01459), Vector3(-0.00841, 0.00532, 0.00583), Vector3(0.00000, 0.00000, 0.00000), Vector3(-0.00432, -0.00120, -0.00117), Vector3(-0.01693, 0.00119, 0.00165), Vector3(-0.02431, 0.00430, 0.00524), Vector3(-0.02947, 0.00763, 0.00906), Vector3(-0.04039, 0.01161, 0.01376), Vector3(-0.05109, 0.01530, 0.01823), Vector3(-0.05925, 0.01816, 0.02173), Vector3(-0.06066, 0.01941, 0.02316), Vector3(-0.05171, 0.01811, 0.02128), Vector3(-0.04228, 0.01539, 0.01782), Vector3(-0.04106, 0.01403, 0.01623), Vector3(-0.04220, 0.01381, 0.01602), Vector3(-0.04436, 0.01384, 0.01612), Vector3(-0.04680, 0.01400, 0.01639), Vector3(-0.04880, 0.01421, 0.01670), Vector3(-0.04969, 0.01441, 0.01697), Vector3(-0.04972, 0.01446, 0.01702)], "pos": [Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000)]},
	"DEF-hand.L": {"rot": [Vector3(-0.04545, 0.13373, -0.44773), Vector3(-0.02615, 0.11833, -0.47626), Vector3(-0.02393, 0.10641, -0.40380), Vector3(-0.02151, 0.05790, -0.17764), Vector3(0.02664, -0.07229, 0.25686), Vector3(0.14119, -0.20265, 0.72603), Vector3(0.22597, -0.26093, 1.00691), Vector3(0.21099, -0.26934, 1.05889), Vector3(0.09700, -0.22417, 0.87173), Vector3(-0.04375, -0.09525, 0.46233), Vector3(-0.09877, 0.06566, -0.01140), Vector3(-0.07764, 0.13604, -0.31490), Vector3(-0.04642, 0.13325, -0.44696), Vector3(-0.02366, 0.11741, -0.47420), Vector3(-0.01900, 0.09835, -0.36670), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.11807, -0.17686, 0.58913), Vector3(0.24280, -0.26505, 0.99200), Vector3(0.26234, -0.28040, 1.10428), Vector3(0.21099, -0.26934, 1.05889), Vector3(0.09700, -0.22417, 0.87173), Vector3(-0.04375, -0.09525, 0.46233), Vector3(-0.09877, 0.06566, -0.01140), Vector3(-0.07764, 0.13604, -0.31490), Vector3(-0.04642, 0.13325, -0.44696), Vector3(-0.03248, 0.11987, -0.48003), Vector3(-0.03577, 0.11611, -0.46501), Vector3(-0.04194, 0.11725, -0.43939), Vector3(-0.05010, 0.11766, -0.40346), Vector3(-0.05814, 0.11636, -0.36409), Vector3(-0.06421, 0.11417, -0.33141), Vector3(-0.06657, 0.11358, -0.31848), Vector3(-0.06655, 0.11385, -0.31882)], "pos": [Vector3(0.00000, -0.00001, 0.00000), Vector3(0.00000, -0.00001, 0.00000), Vector3(0.00000, -0.00001, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(-0.00001, 0.00001, 0.00001), Vector3(-0.00001, 0.00001, 0.00001), Vector3(-0.00002, 0.00001, 0.00001), Vector3(-0.00001, 0.00001, 0.00001), Vector3(-0.00001, 0.00001, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, -0.00001, 0.00000), Vector3(0.00000, -0.00001, 0.00000), Vector3(0.00000, -0.00001, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(-0.00001, 0.00001, 0.00000), Vector3(-0.00001, 0.00001, 0.00001), Vector3(-0.00002, 0.00001, 0.00001), Vector3(-0.00002, 0.00001, 0.00001), Vector3(-0.00001, 0.00001, 0.00001), Vector3(-0.00001, 0.00001, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, -0.00001, 0.00000), Vector3(0.00000, -0.00001, 0.00000), Vector3(0.00000, -0.00001, 0.00000), Vector3(0.00000, -0.00001, 0.00000), Vector3(0.00000, -0.00001, 0.00000), Vector3(0.00000, -0.00001, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000)]},
	"DEF-hand.R": {"rot": [Vector3(-0.15374, -0.07084, 0.11969), Vector3(-0.15525, -0.06530, 0.13756), Vector3(-0.11545, -0.04249, 0.10554), Vector3(-0.04471, -0.01513, 0.03668), Vector3(0.04086, 0.00482, -0.04914), Vector3(0.11898, 0.01199, -0.13119), Vector3(0.16427, 0.00827, -0.18875), Vector3(0.15787, -0.00059, -0.20320), Vector3(0.10360, -0.01086, -0.16821), Vector3(0.02618, -0.02431, -0.09978), Vector3(-0.05284, -0.04238, -0.01693), Vector3(-0.11722, -0.06124, 0.06223), Vector3(-0.15480, -0.07214, 0.11966), Vector3(-0.15266, -0.06342, 0.13615), Vector3(-0.09743, -0.03307, 0.09162), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.10553, 0.01712, -0.10331), Vector3(0.17303, 0.01512, -0.18201), Vector3(0.18356, 0.00734, -0.21028), Vector3(0.15787, -0.00059, -0.20320), Vector3(0.10360, -0.01086, -0.16821), Vector3(0.02618, -0.02431, -0.09978), Vector3(-0.05284, -0.04238, -0.01693), Vector3(-0.11722, -0.06124, 0.06223), Vector3(-0.15480, -0.07214, 0.11966), Vector3(-0.16203, -0.07090, 0.14066), Vector3(-0.15362, -0.06548, 0.13475), Vector3(-0.14344, -0.06115, 0.12189), Vector3(-0.13117, -0.05664, 0.10548), Vector3(-0.11931, -0.05278, 0.08923), Vector3(-0.11050, -0.05025, 0.07683), Vector3(-0.10745, -0.04963, 0.07194), Vector3(-0.10763, -0.04977, 0.07197)], "pos": [Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000)]},
	"DEF-spine.002": {"rot": [Vector3(-0.11011, 0.02967, 0.08314), Vector3(-0.11532, 0.03660, 0.08216), Vector3(-0.08606, 0.02963, 0.05918), Vector3(-0.03132, 0.01059, 0.02179), Vector3(0.03527, -0.01662, -0.02025), Vector3(0.09726, -0.04574, -0.05662), Vector3(0.13697, -0.06817, -0.07701), Vector3(0.14010, -0.07528, -0.07392), Vector3(0.10606, -0.06371, -0.04973), Vector3(0.04861, -0.04016, -0.01303), Vector3(-0.01620, -0.01278, 0.02722), Vector3(-0.07348, 0.01201, 0.06224), Vector3(-0.11011, 0.02967, 0.08314), Vector3(-0.11261, 0.03663, 0.07941), Vector3(-0.07213, 0.02658, 0.04799), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.07810, -0.03487, -0.04703), Vector3(0.13203, -0.06473, -0.07503), Vector3(0.14911, -0.07672, -0.08184), Vector3(0.14010, -0.07528, -0.07392), Vector3(0.10606, -0.06371, -0.04973), Vector3(0.04861, -0.04016, -0.01303), Vector3(-0.01620, -0.01278, 0.02722), Vector3(-0.07348, 0.01201, 0.06224), Vector3(-0.11011, 0.02967, 0.08314), Vector3(-0.12144, 0.03651, 0.08836), Vector3(-0.11758, 0.03509, 0.08578), Vector3(-0.10940, 0.03145, 0.08087), Vector3(-0.09909, 0.02664, 0.07488), Vector3(-0.08891, 0.02176, 0.06907), Vector3(-0.08110, 0.01795, 0.06468), Vector3(-0.07799, 0.01641, 0.06294), Vector3(-0.07799, 0.01641, 0.06294)], "pos": [Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000)]},
	"DEF-spine.003": {"rot": [Vector3(0.02784, 0.08643, 0.00691), Vector3(-0.00593, 0.10408, 0.01986), Vector3(-0.01444, 0.08155, 0.01758), Vector3(-0.00104, 0.02807, 0.00438), Vector3(0.02595, -0.04245, -0.01459), Vector3(0.05984, -0.11379, -0.03571), Vector3(0.09601, -0.16830, -0.05700), Vector3(0.12798, -0.18888, -0.07497), Vector3(0.14092, -0.16472, -0.07911), Vector3(0.13339, -0.10705, -0.06751), Vector3(0.10799, -0.03397, -0.04422), Vector3(0.06994, 0.03598, -0.01670), Vector3(0.02784, 0.08643, 0.00691), Vector3(-0.01078, 0.10351, 0.02100), Vector3(-0.02121, 0.07193, 0.01771), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.03972, -0.08697, -0.02470), Vector3(0.08818, -0.15964, -0.05251), Vector3(0.11510, -0.18987, -0.06830), Vector3(0.12798, -0.18888, -0.07497), Vector3(0.14092, -0.16472, -0.07911), Vector3(0.13339, -0.10705, -0.06751), Vector3(0.10799, -0.03397, -0.04422), Vector3(0.06994, 0.03598, -0.01670), Vector3(0.02784, 0.08643, 0.00691), Vector3(0.00504, 0.10534, 0.01727), Vector3(0.00734, 0.10104, 0.01571), Vector3(0.01574, 0.09053, 0.01114), Vector3(0.02730, 0.07679, 0.00494), Vector3(0.03906, 0.06291, -0.00145), Vector3(0.04817, 0.05213, -0.00647), Vector3(0.05183, 0.04779, -0.00851), Vector3(0.05183, 0.04779, -0.00851)], "pos": [Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000)]},
	"DEF-spine.004": {"rot": [Vector3(-0.00964, -0.04583, -0.03390), Vector3(-0.01647, -0.05895, -0.03924), Vector3(-0.00999, -0.04641, -0.03441), Vector3(0.01165, -0.01180, -0.02838), Vector3(0.05053, 0.03886, -0.03569), Vector3(0.09911, 0.09407, -0.06044), Vector3(0.13970, 0.13767, -0.08983), Vector3(0.15593, 0.15507, -0.10360), Vector3(0.13993, 0.13802, -0.08983), Vector3(0.09952, 0.09476, -0.06028), Vector3(0.05109, 0.03979, -0.03527), Vector3(0.01221, -0.01088, -0.02776), Vector3(-0.00964, -0.04583, -0.03390), Vector3(-0.01651, -0.05901, -0.03931), Vector3(-0.01419, -0.04314, -0.02481), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.03402, 0.06090, 0.00490), Vector3(0.08271, 0.12012, -0.02351), Vector3(0.13163, 0.15090, -0.07408), Vector3(0.15593, 0.15507, -0.10360), Vector3(0.13993, 0.13802, -0.08983), Vector3(0.09952, 0.09476, -0.06028), Vector3(0.05109, 0.03979, -0.03527), Vector3(0.01221, -0.01088, -0.02776), Vector3(-0.00964, -0.04583, -0.03390), Vector3(-0.01637, -0.05879, -0.03909), Vector3(-0.01638, -0.05646, -0.03640), Vector3(-0.01614, -0.05050, -0.02990), Vector3(-0.01533, -0.04249, -0.02202), Vector3(-0.01377, -0.03415, -0.01502), Vector3(-0.01157, -0.02735, -0.01082), Vector3(-0.00906, -0.02414, -0.01105), Vector3(-0.00840, -0.02395, -0.01180)], "pos": [Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000)]},
	"DEF-spine.006": {"rot": [Vector3(0.16029, -0.02073, -0.05764), Vector3(0.16427, -0.02449, -0.05886), Vector3(0.11461, -0.02059, -0.03795), Vector3(0.02477, -0.01637, -0.00302), Vector3(-0.09928, -0.02353, 0.04417), Vector3(-0.22961, -0.04814, 0.09977), Vector3(-0.32138, -0.07881, 0.14700), Vector3(-0.34220, -0.09097, 0.16108), Vector3(-0.27751, -0.07135, 0.12813), Vector3(-0.15476, -0.03929, 0.06875), Vector3(-0.01224, -0.01795, 0.00889), Vector3(0.10105, -0.01461, -0.03466), Vector3(0.16029, -0.02073, -0.05764), Vector3(0.16423, -0.02461, -0.05885), Vector3(0.10766, -0.01529, -0.03679), Vector3(0.00000, 0.00000, 0.00000), Vector3(-0.14423, 0.00053, 0.04832), Vector3(-0.27797, -0.02632, 0.10404), Vector3(-0.34398, -0.06994, 0.14931), Vector3(-0.34220, -0.09097, 0.16108), Vector3(-0.27751, -0.07135, 0.12813), Vector3(-0.15476, -0.03929, 0.06875), Vector3(-0.01224, -0.01795, 0.00889), Vector3(0.10105, -0.01461, -0.03466), Vector3(0.16029, -0.02073, -0.05764), Vector3(0.16434, -0.02423, -0.05886), Vector3(0.14538, -0.02211, -0.05092), Vector3(0.13560, -0.01812, -0.04766), Vector3(0.12861, -0.01334, -0.04605), Vector3(0.12400, -0.00904, -0.04557), Vector3(0.12191, -0.00637, -0.04581), Vector3(0.12292, -0.00638, -0.04642), Vector3(0.12365, -0.00681, -0.04660)], "pos": [Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, -0.00001), Vector3(0.00000, 0.00000, -0.00001), Vector3(0.00000, 0.00000, -0.00001), Vector3(0.00000, 0.00000, -0.00001), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, -0.00001), Vector3(0.00000, 0.00000, -0.00001), Vector3(0.00000, 0.00000, -0.00001), Vector3(0.00000, 0.00000, -0.00001), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000)]},
	"DEF-upper_arm.L": {"rot": [Vector3(0.48496, 0.13802, 0.06328), Vector3(0.50288, 0.14504, 0.05488), Vector3(0.41415, 0.11535, 0.04066), Vector3(0.17985, 0.04677, 0.01271), Vector3(-0.23946, -0.06582, 0.00658), Vector3(-0.64544, -0.22747, 0.09945), Vector3(-0.83568, -0.37458, 0.22491), Vector3(-0.85098, -0.39447, 0.24403), Vector3(-0.70769, -0.27348, 0.14027), Vector3(-0.36580, -0.11496, 0.03860), Vector3(0.06655, 0.00893, 0.02907), Vector3(0.35696, 0.09370, 0.05677), Vector3(0.48588, 0.13826, 0.06400), Vector3(0.49780, 0.14337, 0.05216), Vector3(0.36884, 0.10155, 0.03110), Vector3(0.00000, 0.00000, 0.00000), Vector3(-0.54158, -0.17547, 0.06296), Vector3(-0.83097, -0.37270, 0.22493), Vector3(-0.88771, -0.43875, 0.28514), Vector3(-0.85098, -0.39447, 0.24403), Vector3(-0.70769, -0.27348, 0.14027), Vector3(-0.36580, -0.11496, 0.03860), Vector3(0.06655, 0.00893, 0.02907), Vector3(0.35696, 0.09370, 0.05677), Vector3(0.48588, 0.13826, 0.06400), Vector3(0.51527, 0.14916, 0.06155), Vector3(0.49947, 0.14334, 0.06247), Vector3(0.47352, 0.13395, 0.06238), Vector3(0.43806, 0.12134, 0.06158), Vector3(0.39986, 0.10812, 0.05987), Vector3(0.36855, 0.09756, 0.05799), Vector3(0.35621, 0.09349, 0.05703), Vector3(0.35653, 0.09361, 0.05698)], "pos": [Vector3(0.00494, 0.01342, -0.01582), Vector3(0.00552, 0.01413, -0.01673), Vector3(0.00368, 0.01170, -0.01394), Vector3(0.00058, 0.00496, -0.00609), Vector3(0.00143, -0.00612, 0.00798), Vector3(0.00878, -0.01425, 0.02012), Vector3(0.01415, -0.01668, 0.02498), Vector3(0.01465, -0.01680, 0.02534), Vector3(0.01048, -0.01531, 0.02181), Vector3(0.00321, -0.00957, 0.01229), Vector3(-0.00008, 0.00101, -0.00157), Vector3(0.00238, 0.00949, -0.01134), Vector3(0.00496, 0.01345, -0.01585), Vector3(0.00543, 0.01403, -0.01663), Vector3(0.00291, 0.01048, -0.01256), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00643, -0.01266, 0.01733), Vector3(0.01415, -0.01694, 0.02500), Vector3(0.01595, -0.01724, 0.02629), Vector3(0.01465, -0.01680, 0.02534), Vector3(0.01048, -0.01531, 0.02181), Vector3(0.00321, -0.00957, 0.01229), Vector3(-0.00008, 0.00101, -0.00157), Vector3(0.00238, 0.00949, -0.01134), Vector3(0.00496, 0.01345, -0.01585), Vector3(0.00572, 0.01438, -0.01696), Vector3(0.00532, 0.01390, -0.01637), Vector3(0.00469, 0.01310, -0.01544), Vector3(0.00390, 0.01202, -0.01418), Vector3(0.00313, 0.01083, -0.01283), Vector3(0.00257, 0.00986, -0.01173), Vector3(0.00237, 0.00948, -0.01130), Vector3(0.00237, 0.00949, -0.01132)]},
	"DEF-upper_arm.R": {"rot": [Vector3(0.09575, 0.00314, 0.04320), Vector3(0.04199, 0.00061, 0.03106), Vector3(0.01295, -0.00023, 0.01723), Vector3(0.01168, 0.00009, 0.00735), Vector3(0.03299, 0.00098, 0.00304), Vector3(0.07140, 0.00228, 0.00378), Vector3(0.12227, 0.00411, 0.00881), Vector3(0.17681, 0.00645, 0.01778), Vector3(0.21109, 0.00845, 0.02906), Vector3(0.21713, 0.00933, 0.03993), Vector3(0.19597, 0.00862, 0.04794), Vector3(0.15305, 0.00633, 0.05026), Vector3(0.09731, 0.00322, 0.04466), Vector3(0.03441, 0.00031, 0.02944), Vector3(-0.00290, -0.00061, 0.01164), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.03632, 0.00127, -0.00332), Vector3(0.09953, 0.00325, 0.00112), Vector3(0.14530, 0.00496, 0.00874), Vector3(0.17681, 0.00645, 0.01778), Vector3(0.21109, 0.00845, 0.02906), Vector3(0.21713, 0.00933, 0.03993), Vector3(0.19597, 0.00862, 0.04794), Vector3(0.15305, 0.00633, 0.05026), Vector3(0.09731, 0.00322, 0.04466), Vector3(0.06073, 0.00141, 0.03626), Vector3(0.05820, 0.00133, 0.03257), Vector3(0.06691, 0.00174, 0.03216), Vector3(0.08017, 0.00236, 0.03248), Vector3(0.09432, 0.00302, 0.03319), Vector3(0.10573, 0.00357, 0.03401), Vector3(0.11084, 0.00382, 0.03469), Vector3(0.11103, 0.00383, 0.03482)], "pos": [Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000), Vector3(0.00000, 0.00000, 0.00000)]},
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
		out[bone] = {"rot": rot, "pos": pos}
	var lip_frac := lip_fraction(frame)
	# Mandíbula e lábios seguem o ENGAGEMENT (não loop_fraction): a
	# boca abre quando a cabeça está mais próxima da peça (peça mais
	# introduzida) e segue a peça para fora na retirada (sucção).
	# Na parada lip_frac = 1 (boca segurada aberta ao redor da peça).
	# A mandíbula abre os 10° cheios no pico de engajamento.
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
	# Queixo acompanha o lábio inferior (reduz o fio): traduz o
	# DEF-chin para baixo no quadro do pai (DEF-jaw_master).
	out[CHIN_BONE] = {"rot": Vector3.ZERO, "pos": CHIN_DOWN_DIR * (CHIN_DOWN_MM * lip_frac / 1000.0)}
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
	out.append(CHIN_BONE)
	return out

func describe() -> String:
	return "blow: oral frontal (f630-775, ciclos 16/18/20f @ 1,33 Hz media, ease cubico no ultimo), boca por engajamento (abertura 70 mm = diametro da peca, pico no engajamento maximo; succao na retirada), cabeca freia e para em f684 (1,58 s antes do fluido f722) e segura aberta, fluido em 1 evento f722-775, saco sem contracao"
