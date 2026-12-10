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
## descida do lábio. 43 mm em loop_frac = 1, escalado por ele.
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
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.620484, 0.023542, 0.026692, 0.783411), "pos": Vector3(-0.000450, 0.001086, -0.002568), "scale": Vector3(0.999848, 1.010707, 0.989754)},
	"DEF-ass.R": {"rot": Quaternion(0.619550, -0.019308, -0.030317, 0.784134), "pos": Vector3(0.000664, 0.001139, -0.002574), "scale": Vector3(0.993951, 0.997413, 1.009827)},
	"DEF-breast.L": {"rot": Quaternion(-0.131788, 0.003830, -0.002025, 0.991268), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000028, 1.000701, 0.999270)},
	"DEF-breast.R": {"rot": Quaternion(-0.131731, -0.003628, 0.002161, 0.991276), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(0.999968, 1.000505, 0.999526)},
	"DEF-brow.B.L": {"rot": Quaternion(0.056854, 0.524646, -0.551101, 0.646376), "pos": Vector3(0.065354, 0.088625, -0.051127), "scale": Vector3(0.752503, 0.975838, 1.283725)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.220229, -0.005173, -0.003820, 0.975427), "pos": Vector3(0.001937, 0.002447, -0.017205), "scale": Vector3(1.015323, 1.055265, 0.912938)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.259476, 0.056064, -0.006879, 0.964096), "pos": Vector3(0.001110, -0.000075, -0.018097), "scale": Vector3(1.031142, 0.985544, 0.990262)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.195380, 0.071561, -0.003637, 0.978107), "pos": Vector3(0.000367, -0.000771, -0.010822), "scale": Vector3(0.995743, 0.930925, 1.080404)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.433266, 0.896811, -0.088048, 0.016068), "pos": Vector3(0.015656, 0.110029, -0.058719), "scale": Vector3(0.930108, 0.980758, 1.096461)},
	"DEF-brow.B.R": {"rot": Quaternion(0.058717, -0.520341, 0.551342, 0.649476), "pos": Vector3(-0.069046, 0.089633, -0.055560), "scale": Vector3(0.740141, 1.032644, 1.228947)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.225245, -0.006271, 0.006748, 0.974259), "pos": Vector3(-0.001011, 0.002325, -0.017221), "scale": Vector3(1.014138, 1.057983, 0.908196)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.259277, -0.053391, 0.008349, 0.964290), "pos": Vector3(-0.000332, -0.000062, -0.018136), "scale": Vector3(1.021737, 0.986233, 1.000528)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.195710, -0.070168, 0.003948, 0.978140), "pos": Vector3(0.000107, -0.000736, -0.010831), "scale": Vector3(0.985355, 0.934126, 1.088668)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.432648, 0.896840, -0.090232, -0.018751), "pos": Vector3(-0.019776, 0.110295, -0.059888), "scale": Vector3(0.953254, 0.945664, 1.112446)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.031117, -0.023483, 0.390468, 0.919791), "pos": Vector3(0.068012, 0.075190, -0.028832), "scale": Vector3(0.935556, 0.986324, 1.085846)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.660040, 0.184085, 0.314374, 0.656985), "pos": Vector3(0.069379, 0.081993, -0.067875), "scale": Vector3(0.923647, 1.043639, 1.032988)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.216460, 0.260593, 0.004697, 0.940858), "pos": Vector3(-0.001075, -0.008455, -0.048099), "scale": Vector3(0.937067, 1.092002, 0.960339)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.794645, 0.551546, 0.225816, 0.115514), "pos": Vector3(0.013862, 0.123928, -0.074522), "scale": Vector3(0.878869, 1.052895, 1.066803)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.032704, 0.024949, -0.390247, 0.919791), "pos": Vector3(-0.070197, 0.076227, -0.033390), "scale": Vector3(0.954505, 0.958957, 1.095643)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.658362, -0.184486, -0.314152, 0.658660), "pos": Vector3(-0.074194, 0.083070, -0.072611), "scale": Vector3(0.926733, 1.065448, 1.006535)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.220037, -0.259820, -0.009180, 0.940209), "pos": Vector3(0.000349, -0.006273, -0.048407), "scale": Vector3(0.941416, 1.059675, 0.995223)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.794937, -0.550239, -0.225995, 0.119325), "pos": Vector3(-0.019056, 0.124175, -0.075608), "scale": Vector3(0.881121, 0.996694, 1.125603)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.554913, -0.347185, 0.290057, 0.698141), "pos": Vector3(0.018899, 0.097526, 0.016732), "scale": Vector3(0.905999, 1.097431, 0.986156)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.661664, 0.068058, -0.009764, 0.746641), "pos": Vector3(0.002629, -0.007101, -0.060698), "scale": Vector3(1.055682, 0.996372, 0.951651)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.554154, 0.346522, -0.291250, 0.698577), "pos": Vector3(-0.017951, 0.097802, 0.015516), "scale": Vector3(0.912295, 1.094931, 0.982685)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.658471, -0.065503, 0.013047, 0.749636), "pos": Vector3(-0.002695, -0.004191, -0.061028), "scale": Vector3(1.063890, 0.982588, 0.956934)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.816618, -0.421471, 0.352393, 0.176965), "pos": Vector3(0.068012, 0.075190, -0.028832), "scale": Vector3(1.190149, 0.963714, 0.811022)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.358578, 0.501839, -0.008032, 0.787092), "pos": Vector3(0.000171, 0.002506, -0.041534), "scale": Vector3(1.063031, 0.969765, 0.963952)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.816802, 0.420912, -0.353210, 0.175815), "pos": Vector3(-0.070197, 0.076227, -0.033390), "scale": Vector3(1.150105, 0.983132, 0.845202)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.355036, -0.502637, 0.009986, 0.788166), "pos": Vector3(-0.000480, 0.003794, -0.041401), "scale": Vector3(1.103192, 0.957912, 0.929744)},
	"DEF-chin": {"rot": Quaternion(-0.686903, 0.000168, -0.000104, 0.726749), "pos": Vector3(0.002764, 0.009484, -0.102406), "scale": Vector3(0.980917, 1.055515, 0.971498)},
	"DEF-chin.001": {"rot": Quaternion(-0.531415, 0.000063, -0.000294, 0.847112), "pos": Vector3(-0.000293, -0.001319, -0.013298), "scale": Vector3(1.023939, 0.973264, 0.994832)},
	"DEF-chin.L": {"rot": Quaternion(-0.488049, 0.272387, -0.001980, 0.829222), "pos": Vector3(0.001771, 0.000318, -0.049998), "scale": Vector3(1.001380, 0.977381, 1.020330)},
	"DEF-chin.R": {"rot": Quaternion(-0.488402, -0.271850, 0.002892, 0.829188), "pos": Vector3(-0.000397, 0.001086, -0.050021), "scale": Vector3(0.989037, 1.012414, 0.998396)},
	"DEF-ear.L": {"rot": Quaternion(0.000701, -0.000092, 0.000131, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.999989, 0.999721, 1.000295)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.403934, -0.182187, -0.001159, 0.896462), "pos": Vector3(0.000268, 0.005469, -0.026028), "scale": Vector3(0.947192, 1.195427, 0.824536)},
	"DEF-ear.L.002": {"rot": Quaternion(0.874036, 0.374860, -0.007666, -0.309003), "pos": Vector3(0.006007, -0.004632, -0.033979), "scale": Vector3(0.895563, 0.903183, 1.166156)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.533496, -0.180911, -0.001061, 0.826228), "pos": Vector3(-0.002265, 0.000831, -0.024099), "scale": Vector3(1.073215, 1.031761, 0.891862)},
	"DEF-ear.L.004": {"rot": Quaternion(0.662996, 0.257947, 0.000589, 0.702780), "pos": Vector3(0.006392, -0.015273, 0.003090), "scale": Vector3(1.005635, 0.970181, 1.026757)},
	"DEF-ear.R": {"rot": Quaternion(0.003192, 0.001586, -0.000163, 0.999994), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(0.999780, 0.998799, 1.001522)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.400674, 0.182157, 0.000539, 0.897930), "pos": Vector3(-0.002011, 0.005290, -0.026023), "scale": Vector3(0.912435, 1.199391, 0.855156)},
	"DEF-ear.R.002": {"rot": Quaternion(0.873088, -0.375236, 0.007498, -0.311222), "pos": Vector3(-0.008250, -0.004841, -0.034484), "scale": Vector3(0.896740, 0.945080, 1.132401)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.537091, 0.174617, 0.000013, 0.825252), "pos": Vector3(0.003414, -0.000149, -0.024019), "scale": Vector3(1.102468, 0.991512, 0.902163)},
	"DEF-ear.R.004": {"rot": Quaternion(0.665831, -0.253862, -0.004321, 0.701573), "pos": Vector3(-0.006146, -0.015231, 0.002488), "scale": Vector3(1.051777, 0.933037, 1.012723)},
	"DEF-eye.L": {"rot": Quaternion(0.000189, 0.000014, 0.000072, 1.000000), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(1.000006, 0.999915, 1.000079)},
	"DEF-eye.R": {"rot": Quaternion(0.000313, 0.000004, 0.000020, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000001, 0.999867, 1.000133)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.000016, -0.000000, 0.000002, 1.000000), "pos": Vector3(0.000631, 0.007219, -0.034521), "scale": Vector3(1.000000, 0.999993, 1.000007)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.000027, 0.000000, 0.000002, 1.000000), "pos": Vector3(-0.000109, 0.007308, -0.034507), "scale": Vector3(1.000000, 0.999988, 1.000011)},
	"DEF-eye_master.L": {"rot": Quaternion(0.000039, -0.000003, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000000, 0.999983, 1.000017)},
	"DEF-eye_master.R": {"rot": Quaternion(-0.000049, -0.000000, -0.000008, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.999999, 1.000021, 0.999979)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.083401, -0.043262, 0.011157, 0.995514), "pos": Vector3(-0.007330, 0.005852, -0.053553), "scale": Vector3(1.019997, 0.967095, 1.011987)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.048405, -0.015174, -0.011546, 0.998646), "pos": Vector3(0.026251, -0.000571, -0.050511), "scale": Vector3(1.040529, 1.008903, 0.994000)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.044204, -0.015575, -0.003310, 0.998896), "pos": Vector3(-0.004924, 0.003957, -0.038165), "scale": Vector3(1.008802, 0.981526, 1.009381)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.145860, 0.019083, -0.000076, 0.989121), "pos": Vector3(0.013835, -0.000137, -0.035857), "scale": Vector3(1.027568, 0.996439, 0.976121)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.162509, 0.005443, -0.009947, 0.986642), "pos": Vector3(-0.002836, 0.002084, -0.021095), "scale": Vector3(0.996942, 0.936827, 1.061986)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.263228, 0.003792, 0.005749, 0.964709), "pos": Vector3(0.007520, 0.000402, -0.019856), "scale": Vector3(0.993267, 0.999725, 1.007587)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.019323, 0.050515, 0.071544, 0.995970), "pos": Vector3(-0.006857, 0.004859, -0.054035), "scale": Vector3(0.952901, 1.010718, 1.034184)},
	"DEF-f_middle.01.R": {"rot": Quaternion(-0.013455, -0.053069, -0.075164, 0.995667), "pos": Vector3(0.022642, -0.002518, -0.050175), "scale": Vector3(0.906205, 1.016936, 1.090973)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.059792, -0.021364, -0.025679, 0.997652), "pos": Vector3(-0.005629, 0.005405, -0.045454), "scale": Vector3(1.017193, 0.966791, 1.015226)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.189240, -0.009308, 0.030128, 0.981424), "pos": Vector3(0.020831, 0.001327, -0.042662), "scale": Vector3(1.016839, 0.988354, 1.004854)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.153550, 0.005697, 0.024921, 0.987810), "pos": Vector3(-0.002358, 0.002111, -0.019047), "scale": Vector3(0.993068, 0.936066, 1.066119)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.280074, -0.009873, -0.023996, 0.959628), "pos": Vector3(0.006952, 0.000531, -0.017963), "scale": Vector3(1.007580, 0.968853, 1.022996)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(-0.012922, 0.136486, 0.066654, 0.988313), "pos": Vector3(-0.006001, 0.004604, -0.055058), "scale": Vector3(0.912950, 1.022342, 1.058574)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(-0.044588, -0.085715, -0.074417, 0.992536), "pos": Vector3(0.019191, -0.001698, -0.052111), "scale": Vector3(0.801829, 1.010264, 1.175030)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.050844, 0.053852, 0.034216, 0.996666), "pos": Vector3(-0.003625, 0.003922, -0.033715), "scale": Vector3(0.975761, 0.980418, 1.042444)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.182316, -0.102050, -0.013849, 0.977832), "pos": Vector3(0.017421, 0.000854, -0.031921), "scale": Vector3(0.894372, 0.983764, 1.142776)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.145331, 0.020698, 0.031368, 0.988669), "pos": Vector3(-0.001358, 0.001859, -0.014949), "scale": Vector3(0.991427, 0.932465, 1.070916)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.276175, -0.059685, -0.012339, 0.959173), "pos": Vector3(0.006361, 0.000286, -0.014259), "scale": Vector3(0.975733, 0.997445, 1.039586)},
	"DEF-f_ring.01.L": {"rot": Quaternion(-0.005170, 0.112974, 0.010974, 0.993524), "pos": Vector3(-0.005932, 0.005257, -0.054827), "scale": Vector3(0.939305, 1.005122, 1.051784)},
	"DEF-f_ring.01.R": {"rot": Quaternion(-0.036907, -0.080696, -0.015846, 0.995929), "pos": Vector3(0.020385, 0.000038, -0.051053), "scale": Vector3(0.829676, 1.011424, 1.152018)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.051732, 0.011794, 0.002295, 0.998589), "pos": Vector3(-0.005411, 0.005545, -0.045738), "scale": Vector3(0.995497, 0.975808, 1.028025)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.180271, -0.058819, 0.009645, 0.981809), "pos": Vector3(0.023050, 0.001111, -0.043208), "scale": Vector3(0.958260, 0.986917, 1.079384)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.154305, 0.013844, 0.061848, 0.985988), "pos": Vector3(-0.002036, 0.002168, -0.018029), "scale": Vector3(0.985808, 0.932825, 1.075596)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.283044, -0.042880, -0.047766, 0.956956), "pos": Vector3(0.007338, 0.000375, -0.017047), "scale": Vector3(1.004375, 0.951232, 1.046124)},
	"DEF-foot.L": {"rot": Quaternion(0.819548, -0.421367, -0.113614, -0.371326), "pos": Vector3(-0.031550, 0.038351, -0.301568), "scale": Vector3(0.698276, 0.997930, 1.384688)},
	"DEF-foot.R": {"rot": Quaternion(0.783801, -0.185419, -0.542358, -0.239006), "pos": Vector3(-0.072644, 0.008762, -0.295460), "scale": Vector3(1.372785, 0.835376, 0.937624)},
	"DEF-forearm.L": {"rot": Quaternion(0.957603, -0.192410, -0.043472, 0.209965), "pos": Vector3(0.000656, -0.000269, -0.111984), "scale": Vector3(0.875824, 0.937179, 0.981139)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.000579, 0.000230, -0.406048, 0.913851), "pos": Vector3(0.000446, 0.003346, -0.115764), "scale": Vector3(1.402244, 1.327601, 1.000037)},
	"DEF-forearm.R": {"rot": Quaternion(0.913856, -0.031393, -0.010799, 0.404678), "pos": Vector3(-0.003246, -0.001360, -0.111906), "scale": Vector3(0.919404, 1.309267, 0.772339)},
	"DEF-forearm.R.001": {"rot": Quaternion(-0.067807, 0.006272, 0.061730, 0.995767), "pos": Vector3(0.002150, 0.017668, -0.111839), "scale": Vector3(1.258860, 1.306400, 0.977874)},
	"DEF-forehead.L": {"rot": Quaternion(0.707009, 0.704742, 0.028473, 0.051642), "pos": Vector3(0.015781, 0.128390, -0.099635), "scale": Vector3(1.110234, 1.064642, 0.848185)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.772115, 0.620970, 0.030251, 0.131604), "pos": Vector3(0.041005, 0.119905, -0.098585), "scale": Vector3(1.152377, 1.115037, 0.777132)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937578, 0.343569, 0.053900, 0.001869), "pos": Vector3(0.070793, 0.087156, -0.088944), "scale": Vector3(1.050078, 1.122303, 0.847527)},
	"DEF-forehead.R": {"rot": Quaternion(0.707120, -0.704592, -0.028125, 0.052353), "pos": Vector3(-0.022669, 0.128679, -0.100904), "scale": Vector3(1.110469, 1.047608, 0.860375)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.772374, -0.620215, -0.031517, 0.133334), "pos": Vector3(-0.047867, 0.120572, -0.101516), "scale": Vector3(1.166240, 1.071999, 0.798945)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937550, -0.343595, -0.054120, 0.003644), "pos": Vector3(-0.077032, 0.088264, -0.093819), "scale": Vector3(1.061864, 1.095369, 0.858495)},
	"DEF-hand.L": {"rot": Quaternion(-0.124355, 0.364040, -0.406386, 0.828771), "pos": Vector3(-0.001483, 0.001863, -0.115763), "scale": Vector3(1.148148, 1.188377, 1.301189)},
	"DEF-hand.R": {"rot": Quaternion(-0.108748, -0.086665, 0.060135, 0.988457), "pos": Vector3(0.005262, 0.024588, -0.110845), "scale": Vector3(0.882084, 1.085163, 1.713704)},
	"DEF-jaw": {"rot": Quaternion(-0.418655, 0.000325, 0.000630, 0.908145), "pos": Vector3(0.002773, 0.034678, -0.081393), "scale": Vector3(0.966001, 1.125948, 0.903713)},
	"DEF-jaw.L": {"rot": Quaternion(0.281668, 0.163173, 0.045611, 0.944435), "pos": Vector3(0.074031, 0.001725, -0.001999), "scale": Vector3(1.020538, 0.924230, 1.053682)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298190, 0.158140, 0.000127, 0.941315), "pos": Vector3(0.002947, 0.001602, -0.039371), "scale": Vector3(1.027807, 1.024352, 0.947425)},
	"DEF-jaw.R": {"rot": Quaternion(0.281207, -0.163610, -0.046367, 0.944460), "pos": Vector3(-0.074030, -0.001724, 0.001999), "scale": Vector3(0.973040, 0.924100, 1.094423)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.296938, -0.159566, 0.000107, 0.941470), "pos": Vector3(-0.000877, 0.001762, -0.039464), "scale": Vector3(0.999471, 1.033083, 0.967886)},
	"DEF-jaw_master": {"rot": Quaternion(-0.000305, 0.000029, -0.000048, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.999999, 1.000060, 0.999942)},
	"DEF-lid.B.L": {"rot": Quaternion(0.233820, 0.637019, 0.556368, 0.479572), "pos": Vector3(0.020204, 0.001805, -0.037817), "scale": Vector3(1.090996, 0.873851, 1.025226)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.113682, -0.131925, 0.004139, 0.984711), "pos": Vector3(-0.000279, 0.001506, -0.010032), "scale": Vector3(1.028322, 0.961264, 1.010808)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.245399, -0.153301, 0.023051, 0.956947), "pos": Vector3(-0.000841, 0.001120, -0.013302), "scale": Vector3(1.055671, 0.961537, 0.981674)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.017371, -0.329898, 0.010925, 0.943793), "pos": Vector3(-0.001905, 0.000198, -0.015281), "scale": Vector3(1.133955, 1.004055, 0.850062)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.235368, 0.637407, 0.555028, -0.479852), "pos": Vector3(-0.020093, 0.000501, -0.037545), "scale": Vector3(1.139850, 0.874154, 0.971038)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.110049, 0.130213, -0.002913, 0.985355), "pos": Vector3(-0.000069, 0.001427, -0.010035), "scale": Vector3(1.008441, 0.961919, 1.028532)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.246591, 0.153533, -0.023607, 0.956589), "pos": Vector3(0.000383, 0.001138, -0.013326), "scale": Vector3(1.033882, 0.966093, 0.998895)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.018122, 0.328257, -0.011638, 0.944343), "pos": Vector3(0.001549, 0.000087, -0.015335), "scale": Vector3(1.107586, 1.005395, 0.880743)},
	"DEF-lid.T.L": {"rot": Quaternion(0.586219, 0.011612, -0.395146, 0.707157), "pos": Vector3(-0.023089, 0.005212, -0.031151), "scale": Vector3(0.889778, 0.972021, 1.122418)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.132343, -0.369109, -0.029629, 0.919438), "pos": Vector3(0.001146, -0.001391, -0.011802), "scale": Vector3(0.891466, 1.058159, 1.038147)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.167074, -0.202960, -0.042679, 0.963884), "pos": Vector3(0.000614, -0.000170, -0.017624), "scale": Vector3(0.940926, 1.006017, 1.049560)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.243618, -0.318957, -0.003814, 0.915916), "pos": Vector3(0.000453, 0.000287, -0.011798), "scale": Vector3(0.935611, 0.944268, 1.113139)},
	"DEF-lid.T.R": {"rot": Quaternion(0.584287, -0.009892, 0.397343, 0.707552), "pos": Vector3(0.023512, 0.006752, -0.031506), "scale": Vector3(0.931477, 0.992267, 1.070555)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.134122, 0.363840, 0.029597, 0.921279), "pos": Vector3(-0.000663, -0.001676, -0.011782), "scale": Vector3(0.913338, 1.071948, 1.006786)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.166353, 0.202543, 0.043762, 0.964048), "pos": Vector3(-0.000759, -0.000140, -0.017619), "scale": Vector3(0.924131, 1.005522, 1.064439)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.242309, 0.320506, 0.006048, 0.915710), "pos": Vector3(-0.000628, 0.000435, -0.011788), "scale": Vector3(0.916410, 0.926978, 1.144102)},
	"DEF-lip.B.L": {"rot": Quaternion(0.744832, -0.301458, -0.528376, 0.274167), "pos": Vector3(0.000900, -0.031301, -0.082626), "scale": Vector3(0.935369, 1.165264, 0.902288)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.086793, 0.159965, -0.029155, 0.982867), "pos": Vector3(0.000179, -0.000062, -0.011080), "scale": Vector3(1.027848, 1.011353, 0.964712)},
	"DEF-lip.B.R": {"rot": Quaternion(0.749077, 0.301481, 0.522514, 0.273810), "pos": Vector3(0.000900, -0.031301, -0.082626), "scale": Vector3(0.934858, 1.143674, 0.925862)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.080656, -0.159687, 0.031917, 0.983349), "pos": Vector3(-0.000206, 0.000492, -0.011062), "scale": Vector3(1.026757, 0.993541, 0.980698)},
	"DEF-lip.T.L": {"rot": Quaternion(0.693253, -0.245240, -0.502953, 0.454198), "pos": Vector3(0.000512, -0.041504, -0.075264), "scale": Vector3(0.944559, 1.137499, 0.924078)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.007479, 0.194588, 0.079846, 0.977601), "pos": Vector3(0.000132, -0.000619, -0.011853), "scale": Vector3(1.027487, 1.003540, 0.972118)},
	"DEF-lip.T.R": {"rot": Quaternion(0.697236, 0.246463, 0.496628, 0.454399), "pos": Vector3(0.000512, -0.041504, -0.075264), "scale": Vector3(0.953146, 1.152480, 0.900659)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.002350, -0.195083, -0.075896, 0.977843), "pos": Vector3(-0.000176, -0.000037, -0.011877), "scale": Vector3(1.046747, 0.989867, 0.966747)},
	"DEF-nose": {"rot": Quaternion(0.982665, -0.000647, -0.001101, 0.185384), "pos": Vector3(-0.001555, 0.115222, -0.044135), "scale": Vector3(0.956809, 1.135897, 0.888371)},
	"DEF-nose.001": {"rot": Quaternion(-0.157874, 0.000778, -0.000540, 0.987459), "pos": Vector3(0.000443, 0.001990, -0.015503), "scale": Vector3(0.999222, 1.087798, 0.902446)},
	"DEF-nose.002": {"rot": Quaternion(0.000191, 0.865972, 0.500091, -0.001373), "pos": Vector3(0.000499, 0.014463, -0.021073), "scale": Vector3(0.964864, 0.805812, 1.195343)},
	"DEF-nose.003": {"rot": Quaternion(0.273101, -0.003284, 0.000419, 0.961980), "pos": Vector3(0.000416, 0.001471, -0.011106), "scale": Vector3(0.997130, 0.910631, 1.088792)},
	"DEF-nose.004": {"rot": Quaternion(0.997909, -0.000081, -0.000432, 0.064639), "pos": Vector3(-0.000065, 0.111897, 0.000313), "scale": Vector3(1.101839, 1.208008, 0.750200)},
	"DEF-nose.L": {"rot": Quaternion(-0.011785, -0.001543, 0.177678, 0.984017), "pos": Vector3(0.004861, -0.004813, -0.028001), "scale": Vector3(1.025248, 1.092291, 0.891412)},
	"DEF-nose.L.001": {"rot": Quaternion(0.192862, -0.279992, 0.094159, 0.935704), "pos": Vector3(-0.011691, -0.000972, 0.000182), "scale": Vector3(0.952083, 0.877114, 1.156449)},
	"DEF-nose.R": {"rot": Quaternion(-0.012196, 0.003336, -0.176781, 0.984169), "pos": Vector3(-0.006076, -0.003560, -0.027988), "scale": Vector3(1.024824, 1.093059, 0.891041)},
	"DEF-nose.R.001": {"rot": Quaternion(0.196354, 0.280062, -0.096085, 0.934761), "pos": Vector3(0.011652, -0.000202, 0.000004), "scale": Vector3(0.964925, 0.911400, 1.117975)},
	"DEF-palm.01.L": {"rot": Quaternion(0.000469, 0.001893, 0.000728, 0.999998), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(0.999427, 1.000013, 1.000597)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.002401, -0.048449, -0.004688, 0.998812), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(0.970843, 1.000939, 1.048769)},
	"DEF-palm.02.L": {"rot": Quaternion(0.000822, -0.001116, -0.001164, 0.999998), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(1.000490, 0.999669, 0.999871)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.001539, -0.017191, -0.000132, 0.999851), "pos": Vector3(0.000000, -0.000000, 0.000000), "scale": Vector3(0.987043, 0.999944, 1.015586)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.000400, -0.002511, -0.001228, 0.999996), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000873, 0.999886, 0.999310)},
	"DEF-palm.03.R": {"rot": Quaternion(0.000022, 0.005361, 0.000321, 0.999986), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.004635, 0.999989, 0.995627)},
	"DEF-palm.04.L": {"rot": Quaternion(0.000184, -0.005149, -0.002941, 0.999982), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.001984, 0.999544, 0.998775)},
	"DEF-palm.04.R": {"rot": Quaternion(0.000303, 0.019141, 0.000624, 0.999817), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.017544, 1.000032, 0.985610)},
	"DEF-pelvis.L": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-pelvis.R": {"rot": Quaternion(0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shin.L": {"rot": Quaternion(0.377516, -0.037969, 0.222000, 0.898196), "pos": Vector3(-0.040563, 0.008829, -0.223611), "scale": Vector3(1.295451, 1.068686, 0.698836)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.026474, -0.037342, 0.112129, 0.992639), "pos": Vector3(-0.020118, 0.019466, -0.302906), "scale": Vector3(1.136051, 1.091087, 0.992029)},
	"DEF-shin.R": {"rot": Quaternion(0.822964, -0.150592, -0.117748, 0.534965), "pos": Vector3(0.041023, 0.018028, -0.222059), "scale": Vector3(1.347697, 1.322187, 0.555569)},
	"DEF-shin.R.001": {"rot": Quaternion(0.042297, -0.085962, 0.561312, 0.822040), "pos": Vector3(-0.010791, -0.021280, -0.301295), "scale": Vector3(1.104077, 1.183158, 0.985641)},
	"DEF-shoulder.L": {"rot": Quaternion(-0.000000, 0.000001, -0.000001, 1.000000), "pos": Vector3(-0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-shoulder.R": {"rot": Quaternion(0.000000, 0.000001, 0.000001, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-spine": {"rot": Quaternion(-0.404602, -0.472562, 0.734779, 0.270338), "pos": Vector3(0.027759, -0.010258, 0.314660), "scale": Vector3(1.794523, 1.146102, 1.146103)},
	"DEF-spine.001": {"rot": Quaternion(-0.405991, -0.095039, 0.021347, 0.908671), "pos": Vector3(-0.000000, -0.000000, -0.151456), "scale": Vector3(0.341582, 0.346652, 1.692371)},
	"DEF-spine.002": {"rot": Quaternion(0.050883, 0.161869, -0.051541, 0.984151), "pos": Vector3(-0.036953, -0.001134, -0.094546), "scale": Vector3(0.722315, 0.897156, 0.719540)},
	"DEF-spine.003": {"rot": Quaternion(-0.051511, -0.130416, -0.195211, 0.970686), "pos": Vector3(-0.034982, 0.008103, -0.107062), "scale": Vector3(3.145169, 3.021116, 0.769738)},
	"DEF-spine.004": {"rot": Quaternion(-0.045467, -0.054453, 0.132529, 0.988637), "pos": Vector3(-0.002361, -0.002161, -0.107764), "scale": Vector3(1.065730, 1.212134, 0.815697)},
	"DEF-spine.005": {"rot": Quaternion(-0.043574, -0.029198, -0.131921, 0.989871), "pos": Vector3(-0.012033, -0.004691, -0.078233), "scale": Vector3(0.987382, 0.842876, 0.919551)},
	"DEF-spine.006": {"rot": Quaternion(-0.179591, -0.013129, -0.004100, 0.983645), "pos": Vector3(-0.013753, -0.008161, -0.084778), "scale": Vector3(1.479966, 1.406060, 2.254317)},
	"DEF-teeth.B": {"rot": Quaternion(0.003218, 0.000208, 0.001328, 0.999994), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(0.999919, 1.000385, 0.999794)},
	"DEF-teeth.T": {"rot": Quaternion(-0.000041, -0.000000, -0.000003, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 0.999982, 1.000017)},
	"DEF-temple.L": {"rot": Quaternion(0.994255, 0.008377, 0.093731, -0.051013), "pos": Vector3(0.079537, 0.050626, -0.053648), "scale": Vector3(0.995726, 0.971261, 1.031072)},
	"DEF-temple.R": {"rot": Quaternion(0.994352, -0.008034, -0.093304, -0.049931), "pos": Vector3(-0.083379, 0.051849, -0.059020), "scale": Vector3(0.970357, 0.970447, 1.053496)},
	"DEF-thigh.L": {"rot": Quaternion(0.909066, 0.052942, -0.272840, 0.310410), "pos": Vector3(0.114108, 0.038181, -0.032642), "scale": Vector3(0.618377, 0.807069, 0.960885)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.006552, 0.033922, 0.249105, 0.967860), "pos": Vector3(-0.058685, -0.012112, -0.224447), "scale": Vector3(1.062708, 1.248613, 1.019658)},
	"DEF-thigh.R": {"rot": Quaternion(0.779533, 0.225732, 0.292902, 0.505552), "pos": Vector3(-0.061230, 0.039458, -0.051461), "scale": Vector3(0.662470, 0.799364, 0.921370)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.006960, -0.034786, -0.171101, 0.984615), "pos": Vector3(0.067862, 0.003840, -0.222518), "scale": Vector3(1.163152, 1.150947, 1.021238)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.096437, 0.134218, -0.704473, 0.690220), "pos": Vector3(0.003082, 0.016476, -0.004261), "scale": Vector3(0.983944, 0.920521, 1.087454)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.080540, -0.180135, 0.710958, 0.674983), "pos": Vector3(0.000010, 0.010589, 0.001857), "scale": Vector3(1.003563, 0.731545, 1.241105)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.246526, -0.027051, -0.022518, 0.968497), "pos": Vector3(-0.007960, -0.007500, -0.064317), "scale": Vector3(1.006043, 1.089322, 0.897450)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.071767, 0.033289, -0.005352, 0.996851), "pos": Vector3(-0.001496, -0.032514, -0.062130), "scale": Vector3(0.997707, 1.184978, 0.844925)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.123337, -0.022398, 0.017709, 0.991954), "pos": Vector3(-0.001650, -0.000948, -0.023466), "scale": Vector3(1.012712, 1.015872, 0.971513)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.081971, 0.017715, -0.012675, 0.996397), "pos": Vector3(-0.000882, -0.004852, -0.022539), "scale": Vector3(1.001226, 1.081388, 0.932554)},
	"DEF-toe.L": {"rot": Quaternion(0.063308, 0.472608, 0.878047, -0.040822), "pos": Vector3(-0.039718, -0.046028, -0.108402), "scale": Vector3(0.998760, 0.670993, 1.285994)},
	"DEF-toe.R": {"rot": Quaternion(-0.081778, 0.187318, 0.978448, -0.029393), "pos": Vector3(-0.030238, -0.018130, -0.105033), "scale": Vector3(1.114059, 0.871912, 1.065193)},
	"DEF-tongue": {"rot": Quaternion(0.925457, 0.000680, -0.000206, 0.378852), "pos": Vector3(0.001438, -0.019188, -0.073756), "scale": Vector3(0.999999, 1.088812, 0.902606)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179965, -0.000508, 0.001404, 0.983672), "pos": Vector3(-0.000039, 0.000083, -0.014197), "scale": Vector3(0.999910, 1.001166, 0.998897)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355386, 0.000014, 0.000158, 0.934719), "pos": Vector3(0.000177, -0.000094, -0.018853), "scale": Vector3(0.999997, 1.001679, 0.998791)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.608208, -0.103188, -0.603271, 0.505469), "pos": Vector3(-0.044499, -0.016742, -0.118470), "scale": Vector3(0.763923, 0.791654, 0.887193)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.000193, -0.000503, -0.044803, 0.998996), "pos": Vector3(0.000868, -0.000446, -0.111984), "scale": Vector3(1.204447, 1.221042, 1.000010)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.307704, 0.075280, 0.693703, 0.646860), "pos": Vector3(0.000705, -0.030631, -0.102893), "scale": Vector3(0.925362, 0.937455, 0.618208)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.002851, -0.006765, -0.009346, 0.999929), "pos": Vector3(-0.002451, -0.000950, -0.111918), "scale": Vector3(1.213925, 1.212561, 0.999657)},
	"MCH-eye.L": {"rot": Quaternion(0.002730, 0.021931, -0.001417, 0.999755), "pos": Vector3(-0.000859, -0.007533, 0.035587), "scale": Vector3(1.001847, 0.998000, 0.999888)},
	"MCH-eye.R": {"rot": Quaternion(0.001671, -0.022288, -0.001734, 0.999749), "pos": Vector3(0.000257, -0.007454, 0.035597), "scale": Vector3(1.000016, 0.998425, 1.001512)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.960239, -0.001218, -0.001143, 0.279176), "pos": Vector3(-0.000502, 0.038003, -0.014207), "scale": Vector3(1.000001, 1.170838, 0.793192)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.960238, -0.001218, -0.001143, 0.279176), "pos": Vector3(-0.000502, 0.038003, -0.014207), "scale": Vector3(1.000001, 1.170839, 0.793192)},
	"MCH-spine": {"rot": Quaternion(-0.765369, 0.000000, -0.000000, 0.643592), "pos": Vector3(-0.020547, 0.038373, 0.120698), "scale": Vector3(1.304289, 1.061077, 1.061077)},
	"MCH-spine.001": {"rot": Quaternion(0.032100, -0.000000, 0.000000, 0.999485), "pos": Vector3(-0.020546, 0.116984, 0.101048), "scale": Vector3(1.304289, 1.061076, 1.061078)},
	"MCH-spine.002": {"rot": Quaternion(0.082884, 0.119932, -0.077586, 0.986269), "pos": Vector3(-0.012324, 0.150532, 0.083104), "scale": Vector3(1.096603, 1.047113, 1.047114)},
	"MCH-spine.003": {"rot": Quaternion(-0.569187, 0.042191, -0.136357, 0.809724), "pos": Vector3(-0.012323, 0.012983, -0.110199), "scale": Vector3(1.092697, 1.049106, 1.048731)},
	"MCH-thigh_tweak.L": {"rot": Quaternion(0.964642, -0.064219, -0.163869, 0.196186), "pos": Vector3(0.094757, 0.032812, -0.032784), "scale": Vector3(0.558896, 0.814464, 0.790233)},
	"MCH-thigh_tweak.R": {"rot": Quaternion(0.754327, 0.155659, 0.407530, 0.490592), "pos": Vector3(-0.081902, 0.019783, -0.061092), "scale": Vector3(0.719078, 0.809083, 0.654595)},
	"MCH-torso.parent": {"rot": Quaternion(-0.001378, 0.936362, -0.031266, 0.349637), "pos": Vector3(0.016460, 1.066000, -0.058794), "scale": Vector3(0.934308, 0.934307, 0.934308)},
	"ORG-breast.L": {"rot": Quaternion(-0.060245, -0.628984, 0.774306, 0.034636), "pos": Vector3(0.082630, -0.123666, -0.061438), "scale": Vector3(1.743347, 2.059282, 1.531297)},
	"ORG-breast.R": {"rot": Quaternion(-0.118210, -0.651769, 0.746130, -0.067185), "pos": Vector3(-0.090273, -0.085350, -0.053066), "scale": Vector3(1.701669, 2.011914, 1.495205)},
	"ORG-ear.L": {"rot": Quaternion(0.012140, -0.073327, 0.098686, 0.992339), "pos": Vector3(0.074310, 0.027447, 0.005284), "scale": Vector3(0.993850, 0.999555, 1.006564)},
	"ORG-ear.R": {"rot": Quaternion(0.010779, 0.072666, -0.098548, 0.992417), "pos": Vector3(-0.074158, 0.028561, 0.000388), "scale": Vector3(0.982752, 0.991376, 1.025374)},
	"ORG-eye.L": {"rot": Quaternion(0.000511, -0.000855, -0.001221, 0.999999), "pos": Vector3(-0.000859, -0.007533, 0.035587), "scale": Vector3(0.999890, 0.999871, 1.000261)},
	"ORG-eye.R": {"rot": Quaternion(-0.000409, 0.000513, -0.001902, 0.999998), "pos": Vector3(0.000257, -0.007454, 0.035597), "scale": Vector3(0.999880, 1.000320, 0.999829)},
	"ORG-face": {"rot": Quaternion(0.009058, 0.006037, 0.000370, 0.999941), "pos": Vector3(-0.000000, -0.000000, 0.000000), "scale": Vector3(0.999741, 1.009143, 0.998618)},
	"ORG-jaw_master": {"rot": Quaternion(-0.017095, 0.002992, -0.001649, 0.999848), "pos": Vector3(-0.000000, -0.000000, -0.000000), "scale": Vector3(1.000142, 1.004479, 0.997848)},
	"ORG-nose_master": {"rot": Quaternion(0.000003, -0.706552, 0.707661, -0.000024), "pos": Vector3(-0.000140, 0.106832, -0.002022), "scale": Vector3(1.000001, 0.999799, 1.000209)},
	"ORG-palm.01.L": {"rot": Quaternion(0.019954, 0.072964, -0.736024, 0.672716), "pos": Vector3(0.001024, 0.012371, -0.018344), "scale": Vector3(0.981838, 1.004281, 1.014049)},
	"ORG-palm.01.R": {"rot": Quaternion(0.053150, -0.120798, 0.731883, 0.668529), "pos": Vector3(0.001354, 0.019539, -0.018778), "scale": Vector3(0.874334, 0.992241, 1.167840)},
	"ORG-palm.02.L": {"rot": Quaternion(0.005081, -0.008429, -0.740609, 0.671864), "pos": Vector3(-0.001934, 0.002538, -0.019384), "scale": Vector3(1.018056, 0.982087, 1.000169)},
	"ORG-palm.02.R": {"rot": Quaternion(0.049708, -0.050767, 0.740948, 0.667793), "pos": Vector3(0.004196, 0.011444, -0.018730), "scale": Vector3(0.979880, 0.994382, 1.080112)},
	"ORG-palm.03.L": {"rot": Quaternion(-0.017469, -0.051836, -0.705884, 0.706212), "pos": Vector3(-0.003173, -0.007101, -0.017867), "scale": Vector3(1.026098, 0.991426, 0.982827)},
	"ORG-palm.03.R": {"rot": Quaternion(0.038535, -0.014319, 0.709045, 0.703964), "pos": Vector3(0.005008, 0.002193, -0.016142), "scale": Vector3(1.044675, 0.999283, 1.013723)},
	"ORG-palm.04.L": {"rot": Quaternion(-0.025106, -0.077868, -0.741745, 0.665673), "pos": Vector3(-0.003544, -0.016599, -0.015161), "scale": Vector3(1.056844, 0.968913, 0.972788)},
	"ORG-palm.04.R": {"rot": Quaternion(0.032368, 0.004504, 0.747129, 0.663875), "pos": Vector3(0.004807, -0.007557, -0.012373), "scale": Vector3(1.084352, 0.997868, 0.973196)},
	"ORG-pelvis.L": {"rot": Quaternion(-0.126373, -0.250025, 0.928049, 0.245444), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-pelvis.R": {"rot": Quaternion(0.126373, -0.250025, 0.928049, -0.245444), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-shoulder.L": {"rot": Quaternion(-0.424921, -0.565192, 0.424922, 0.565192), "pos": Vector3(0.027186, 0.016752, -0.086863), "scale": Vector3(0.999261, 1.000739, 1.000000)},
	"ORG-shoulder.R": {"rot": Quaternion(-0.424922, 0.565192, -0.424921, 0.565192), "pos": Vector3(-0.038679, -0.013257, -0.132000), "scale": Vector3(0.999260, 1.000739, 1.000000)},
	"ORG-spine": {"rot": Quaternion(0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.003": {"rot": Quaternion(-0.000000, 0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"ORG-spine.004": {"rot": Quaternion(-0.113358, 0.043043, 0.141113, 0.982540), "pos": Vector3(0.000724, -0.000585, -0.103662), "scale": Vector3(1.121271, 1.213452, 0.725021)},
	"ORG-spine.005": {"rot": Quaternion(-0.069503, -0.008664, -0.145344, 0.986899), "pos": Vector3(0.000176, -0.000014, -0.080100), "scale": Vector3(0.914559, 0.937397, 0.917022)},
	"ORG-spine.006": {"rot": Quaternion(-0.163735, -0.015036, -0.000996, 0.986389), "pos": Vector3(-0.001369, 0.005412, -0.086192), "scale": Vector3(1.454854, 1.594238, 2.149975)},
	"ORG-teeth.B": {"rot": Quaternion(0.879079, 0.000509, -0.000455, 0.476675), "pos": Vector3(0.001504, -0.023596, -0.080113), "scale": Vector3(0.999999, 1.081678, 0.911030)},
	"ORG-teeth.T": {"rot": Quaternion(-0.707661, -0.000024, 0.000003, 0.706552), "pos": Vector3(0.000067, 0.105010, 0.004129), "scale": Vector3(1.000001, 0.999799, 1.000209)},
	"breast.L.002": {"rot": Quaternion(0.118773, 0.003574, -0.132830, 0.983990), "pos": Vector3(0.000082, 0.000063, -0.059653), "scale": Vector3(1.000059, 0.999356, 1.000586)},
	"breast.L.004": {"rot": Quaternion(0.029210, 0.172835, 0.041059, 0.983661), "pos": Vector3(0.000215, 0.000159, -0.131119), "scale": Vector3(1.389190, 1.507685, 1.397248)},
	"breast.R.002": {"rot": Quaternion(0.118784, -0.003584, 0.132855, 0.983985), "pos": Vector3(0.000086, 0.000046, -0.059653), "scale": Vector3(0.999576, 1.000105, 1.000318)},
	"breast.R.004": {"rot": Quaternion(0.029210, -0.172833, -0.041059, 0.983661), "pos": Vector3(0.000259, 0.000112, -0.131120), "scale": Vector3(1.195327, 1.300157, 1.207724)},
	"eye_master.L": {"rot": Quaternion(-0.021642, -0.706316, 0.707092, -0.025887), "pos": Vector3(0.030179, 0.096754, -0.039572), "scale": Vector3(0.523776, 0.570780, 0.573667)},
	"eye_master.R": {"rot": Quaternion(0.021667, -0.705975, 0.707435, 0.025791), "pos": Vector3(-0.033030, 0.097228, -0.041656), "scale": Vector3(0.519242, 0.575912, 0.573520)},
	"jaw_master": {"rot": Quaternion(0.960239, -0.001218, -0.001143, 0.279176), "pos": Vector3(-0.000502, 0.038003, -0.014207), "scale": Vector3(1.000001, 1.170839, 0.793192)},
	"spine_fk": {"rot": Quaternion(0.902278, -0.000000, 0.000000, 0.431156), "pos": Vector3(0.000000, -0.016493, -0.000000), "scale": Vector3(1.036265, 0.999999, 1.000000)},
	"spine_fk.001": {"rot": Quaternion(0.785633, -0.000000, 0.000000, 0.618692), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 0.999999, 1.000000)},
	"spine_fk.002": {"rot": Quaternion(0.641567, 0.000000, -0.000000, 0.767067), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000001)},
	"spine_fk.003": {"rot": Quaternion(0.579214, 0.000028, -0.000022, 0.815176), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.001097, 0.998902)},
	"thigh_tweak.L": {"rot": Quaternion(-0.002858, 0.023210, -0.112622, 0.993363), "pos": Vector3(0.030597, -0.007377, -0.010944), "scale": Vector3(1.114280, 1.142723, 1.009180)},
	"thigh_tweak.R": {"rot": Quaternion(0.004782, 0.010720, -0.111693, 0.993673), "pos": Vector3(0.041361, -0.005330, 0.003063), "scale": Vector3(1.120553, 1.147158, 0.996004)},
	"torso": {"rot": Quaternion(0.468174, -0.191486, -0.071463, 0.859674), "pos": Vector3(-0.011694, -0.690588, 0.160569), "scale": Vector3(1.089533, 1.089534, 1.089533)},
	"tweak_spine": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.151456), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_spine.003": {"rot": Quaternion(-0.000002, 0.000000, 0.000001, 1.000000), "pos": Vector3(0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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
	"DEF-pelvis.L": {"rot": Quaternion(0.388484, 0.454847, 0.545886, 0.586688), "pos": Vector3(-0.217444, -0.613584, -0.656125), "scale": Vector3(1.034000, 1.034000, 1.034000)},
	"DEF-pelvis.R": {"rot": Quaternion(0.257277, 0.727068, 0.246939, 0.586688), "pos": Vector3(-0.159754, -0.772592, -0.481505), "scale": Vector3(1.034000, 1.034000, 1.034000)},
	"DEF-shin.L": {"rot": Quaternion(0.757038, -0.174882, 0.196505, 0.598076), "pos": Vector3(0.000000, 0.198956, 0.000000), "scale": Vector3(1.116382, 0.763717, 1.270778)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.008812, 0.275138, -0.002329, 0.961362), "pos": Vector3(0.000162, 0.268812, 0.004389), "scale": Vector3(0.996681, 0.999702, 1.004271)},
	"DEF-shin.R": {"rot": Quaternion(0.571626, 0.205832, -0.123647, 0.784594), "pos": Vector3(0.000000, 0.198955, -0.000001), "scale": Vector3(1.218456, 0.827864, 1.076053)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.007217, -0.215847, 0.001112, 0.976400), "pos": Vector3(-0.000289, 0.268693, 0.008000), "scale": Vector3(1.004262, 0.999567, 0.996580)},
	"DEF-shoulder.L": {"rot": Quaternion(0.109126, -0.094506, 0.639082, 0.755469), "pos": Vector3(-0.635539, -0.281842, -0.720043), "scale": Vector3(1.149139, 1.154132, 1.149141)},
	"DEF-shoulder.R": {"rot": Quaternion(-0.109126, 0.094506, 0.639082, 0.755469), "pos": Vector3(0.582990, 0.247634, -0.722402), "scale": Vector3(1.149139, 1.154132, 1.149141)},
	"DEF-spine": {"rot": Quaternion(0.365108, 0.332669, 0.632462, 0.596673), "pos": Vector3(0.222516, 0.508161, 0.149735), "scale": Vector3(1.034000, 1.034000, 1.034000)},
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
	"DEF-thigh.L": {"rot": Quaternion(0.648113, 0.525113, -0.218679, 0.506344), "pos": Vector3(0.079649, 0.075817, 0.019652), "scale": Vector3(1.046255, 0.988046, 1.046255)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.000000, -0.195895, 0.000000, 0.980625), "pos": Vector3(0.000000, 0.198956, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-thigh.R": {"rot": Quaternion(0.767879, -0.299110, 0.108681, 0.555952), "pos": Vector3(-0.079649, 0.075816, 0.019653), "scale": Vector3(0.954258, 1.187737, 0.954259)},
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
## alinhada) e a excursão até a retirada encolhe para ~24 mm: a boca
## desliza sobre a haste sem sair dela, como no V30. Só a coluna
## (.002/.003/.004/.006, o caminho da boca) é escalada; peito/mãos/braços
## mantêm o gesto cheio. O aceno da cabeça cai de ~28° para ~6°.
const HEAD_TRAVEL_SCALE := 0.2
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
	"root": {"rot": Quaternion(-0.503235, 0.490012, 0.297768, 0.646512), "pos": Vector3(0.766854, 0.678144, -1.449558), "scale": Vector3(1.884980, 1.748856, 1.749199)}, # reposicionada: (0.845645, 1.139799, -1.254270) + delta em pose (-0.078791, -0.461655, -0.195288) = 211,0 mm no mundo (ver bloco acima) — glande 40 mm dentro dos lábios no engajamento máximo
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
		if bone in SPINE_SCALE_BONES:
			# Vaivém relativo (HEAD_TRAVEL_SCALE, 0.2): a coluna é
			# escalada em torno do valor engatado (índice 0) — o
			# engajamento máximo não muda (é onde a peça foi alinhada)
			# e só a excursão até a retirada encolhe (~120 mm → ~24 mm).
			var rot_e: Vector3 = BODY_TABLE[bone]["rot"][0]
			var pos_e: Vector3 = BODY_TABLE[bone]["pos"][0]
			rot = rot_e + (rot - rot_e) * HEAD_TRAVEL_SCALE
			pos = pos_e + (pos - pos_e) * HEAD_TRAVEL_SCALE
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
