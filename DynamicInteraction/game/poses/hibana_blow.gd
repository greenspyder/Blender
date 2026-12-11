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
	"DEF-ass.L": {"rot": Quaternion(0.631704, 0.021302, 0.027838, 0.774417), "pos": Vector3(-0.00043, 0.000689, -0.002325), "scale": Vector3(0.98905, 1.075674, 0.931177)},
	"DEF-ass.R": {"rot": Quaternion(0.619662, -0.033148, -0.029978, 0.783595), "pos": Vector3(0.000472, 0.001146, -0.002606), "scale": Vector3(0.975561, 0.999547, 1.025108)},
	"DEF-breast.L": {"rot": Quaternion(-0.13195, 0.004302, -0.001943, 0.991245), "pos": Vector3(0.0, 0.0, -0.0), "scale": Vector3(1.00014, 1.001278, 0.998583)},
	"DEF-breast.R": {"rot": Quaternion(-0.131633, -0.003145, 0.002229, 0.991291), "pos": Vector3(0.0, 0.0, 0.0), "scale": Vector3(0.999878, 1.000144, 0.999979)},
	"DEF-brow.B.L": {"rot": Quaternion(0.055199, 0.520585, -0.551234, 0.649681), "pos": Vector3(0.062865, 0.083857, -0.032099), "scale": Vector3(0.951347, 0.862547, 1.207202)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.227489, 0.007519, -0.004924, 0.973739), "pos": Vector3(0.001253, 0.000809, -0.017305), "scale": Vector3(1.016149, 1.005608, 0.980984)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.256246, 0.053494, -0.007125, 0.965104), "pos": Vector3(0.001092, -0.000914, -0.01808), "scale": Vector3(1.032424, 0.947576, 1.030851)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.197881, 0.071072, -0.003984, 0.977638), "pos": Vector3(0.000503, -0.001076, -0.010799), "scale": Vector3(1.000808, 0.916839, 1.089426)},
	"DEF-brow.B.L.004": {"rot": Quaternion(-0.433028, 0.896622, -0.091081, 0.016121), "pos": Vector3(0.013291, 0.105398, -0.039082), "scale": Vector3(0.914872, 0.957874, 1.142795)},
	"DEF-brow.B.R": {"rot": Quaternion(0.058029, -0.517521, 0.552221, 0.651043), "pos": Vector3(-0.070979, 0.084786, -0.045322), "scale": Vector3(0.914295, 1.012842, 1.072933)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.232162, -0.01877, 0.006336, 0.972475), "pos": Vector3(0.000779, 0.000829, -0.017312), "scale": Vector3(1.009811, 1.01238, 0.980209)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.255857, -0.04862, 0.008734, 0.965452), "pos": Vector3(0.001199, -0.000822, -0.018078), "scale": Vector3(1.006752, 0.951309, 1.056117)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.198421, -0.070569, 0.004077, 0.977565), "pos": Vector3(0.000912, -0.001, -0.010783), "scale": Vector3(0.9709, 0.925223, 1.113738)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.432092, 0.897011, -0.091644, -0.0164), "pos": Vector3(-0.021993, 0.105643, -0.042568), "scale": Vector3(0.940866, 0.892893, 1.188228)},
	"DEF-brow.T.L": {"rot": Quaternion(-0.031221, -0.025109, 0.3906, 0.919688), "pos": Vector3(0.066795, 0.073934, -0.011042), "scale": Vector3(0.945327, 0.971328, 1.090892)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.661119, 0.183079, 0.316506, 0.655154), "pos": Vector3(0.065644, 0.073493, -0.050863), "scale": Vector3(0.987379, 0.997026, 1.018333)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.217375, 0.256298, 0.003382, 0.941832), "pos": Vector3(-1.7e-05, -0.004348, -0.048675), "scale": Vector3(0.988709, 1.062413, 0.939521)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.795188, 0.550396, 0.228603, 0.11172), "pos": Vector3(0.010662, 0.117085, -0.053127), "scale": Vector3(0.972277, 1.038874, 0.984507)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.031435, 0.024657, -0.390168, 0.919876), "pos": Vector3(-0.070842, 0.074889, -0.024641), "scale": Vector3(0.95522, 0.934807, 1.119092)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.660698, -0.183661, -0.316072, 0.655626), "pos": Vector3(-0.077335, 0.074485, -0.064989), "scale": Vector3(0.95149, 1.060498, 0.986581)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.217035, -0.256425, -0.007207, 0.941855), "pos": Vector3(-0.001704, 0.001533, -0.048806), "scale": Vector3(1.002991, 0.948616, 1.049209)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.795053, -0.549108, -0.230705, 0.114659), "pos": Vector3(-0.02212, 0.117313, -0.056367), "scale": Vector3(0.954216, 0.893753, 1.155272)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.55015, -0.349513, 0.287021, 0.701993), "pos": Vector3(0.021375, 0.106902, 0.038381), "scale": Vector3(0.9723, 1.025508, 1.001185)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.65425, 0.079922, 0.000768, 0.752043), "pos": Vector3(-0.000684, -0.005142, -0.061027), "scale": Vector3(1.015351, 0.989289, 0.998133)},
	"DEF-cheek.B.R": {"rot": Quaternion(-0.549274, 0.348984, -0.288416, 0.702371), "pos": Vector3(-0.015323, 0.107157, 0.034756), "scale": Vector3(0.947489, 1.018165, 1.036391)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.653407, -0.078146, 0.003353, 0.752955), "pos": Vector3(0.001118, 0.004154, -0.061113), "scale": Vector3(1.04075, 0.949603, 1.010024)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.814106, -0.42622, 0.351478, 0.178971), "pos": Vector3(0.066795, 0.073934, -0.011042), "scale": Vector3(1.088594, 0.968884, 0.93796)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.369496, 0.498815, -0.010697, 0.783927), "pos": Vector3(0.00047, -0.00234, -0.041567), "scale": Vector3(0.960171, 1.018093, 1.021031)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.813524, 0.425768, -0.353332, 0.179043), "pos": Vector3(-0.070842, 0.074889, -0.024641), "scale": Vector3(0.976794, 0.981324, 1.043556)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.368162, -0.498358, 0.008784, 0.784869), "pos": Vector3(-0.001192, 0.002167, -0.041576), "scale": Vector3(1.072323, 0.989622, 0.931483)},
	"DEF-chin": {"rot": Quaternion(-0.686211, 0.000123, -0.000336, 0.727402), "pos": Vector3(0.008029, 0.000818, -0.102571), "scale": Vector3(0.980922, 1.043077, 0.978405)},
	"DEF-chin.001": {"rot": Quaternion(-0.531288, 0.001154, -0.001484, 0.847189), "pos": Vector3(-0.000722, -0.000292, -0.013355), "scale": Vector3(1.023603, 1.043579, 0.937165)},
	"DEF-chin.L": {"rot": Quaternion(-0.488215, 0.272499, -0.000926, 0.82909), "pos": Vector3(0.003161, -0.000478, -0.049914), "scale": Vector3(1.029006, 0.949972, 1.018836)},
	"DEF-chin.R": {"rot": Quaternion(-0.488061, -0.271747, 0.001874, 0.829425), "pos": Vector3(0.001224, 0.001624, -0.049997), "scale": Vector3(0.986935, 1.047354, 0.964527)},
	"DEF-ear.L": {"rot": Quaternion(-0.000601, -0.0021, -9.1e-05, 0.999998), "pos": Vector3(0.0, 0.0, 0.0), "scale": Vector3(1.000386, 1.000052, 0.9996)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.406517, -0.177948, -0.000176, 0.896147), "pos": Vector3(-0.002189, 0.001126, -0.026465), "scale": Vector3(1.028869, 1.041996, 0.931329)},
	"DEF-ear.L.002": {"rot": Quaternion(0.874764, 0.372787, -0.002775, -0.309532), "pos": Vector3(0.00216, -0.010811, -0.036026), "scale": Vector3(1.009242, 0.913296, 1.070818)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.533985, -0.19328, -0.005752, 0.823086), "pos": Vector3(0.001061, 0.000772, -0.024141), "scale": Vector3(0.961453, 1.05451, 0.983013)},
	"DEF-ear.L.004": {"rot": Quaternion(0.658945, 0.257549, 0.002089, 0.706722), "pos": Vector3(0.005889, -0.015412, 0.001241), "scale": Vector3(0.923081, 1.06871, 1.008662)},
	"DEF-ear.R": {"rot": Quaternion(0.0001, 0.002635, 5.5e-05, 0.999997), "pos": Vector3(-0.0, -0.0, 0.0), "scale": Vector3(0.999519, 0.999999, 1.000538)},
	"DEF-ear.R.001": {"rot": Quaternion(-0.405999, 0.180956, -0.00034, 0.895779), "pos": Vector3(-0.002695, 0.00018, -0.026466), "scale": Vector3(0.922189, 1.045365, 1.027032)},
	"DEF-ear.R.002": {"rot": Quaternion(0.874389, -0.374727, 0.000915, -0.308256), "pos": Vector3(-0.008799, -0.012066, -0.037432), "scale": Vector3(0.975272, 1.054618, 0.968261)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.53483, 0.191725, 0.002981, 0.822915), "pos": Vector3(0.001534, -0.001247, -0.024083), "scale": Vector3(1.046926, 0.955472, 0.996244)},
	"DEF-ear.R.004": {"rot": Quaternion(0.659814, -0.254164, -0.003754, 0.707129), "pos": Vector3(-0.005637, -0.015335, -0.000393), "scale": Vector3(1.037425, 0.963708, 0.996332)},
	"DEF-eye.L": {"rot": Quaternion(-1.1e-05, 2e-06, -1.6e-05, 1.0), "pos": Vector3(0.0, 0.0, -0.0), "scale": Vector3(0.999997, 1.000004, 1.0)},
	"DEF-eye.R": {"rot": Quaternion(1e-06, -9e-06, -0.000125, 1.0), "pos": Vector3(0.0, 0.0, -0.0), "scale": Vector3(0.999976, 1.000024, 1.0)},
	"DEF-eye_iris.L": {"rot": Quaternion(-0.0, -0.0, -0.0, 1.0), "pos": Vector3(0.000225, 0.000745, -0.035265), "scale": Vector3(1.0, 1.0, 1.0)},
	"DEF-eye_iris.R": {"rot": Quaternion(-0.0, -0.0, -2e-06, 1.0), "pos": Vector3(0.00028, 0.001043, -0.035256), "scale": Vector3(1.0, 1.0, 1.0)},
	"DEF-eye_master.L": {"rot": Quaternion(-8e-06, -2e-06, -6e-05, 1.0), "pos": Vector3(0.0, 0.0, -0.0), "scale": Vector3(0.999988, 1.000012, 1.0)},
	"DEF-eye_master.R": {"rot": Quaternion(-1.6e-05, -2e-06, -0.000108, 1.0), "pos": Vector3(0.0, -0.0, 0.0), "scale": Vector3(0.999979, 1.000022, 0.999999)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.084078, -0.043587, 0.010265, 0.995453), "pos": Vector3(-0.005593, 0.002726, -0.053943), "scale": Vector3(1.01547, 0.984935, 0.999397)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.045267, 0.04558, -0.010178, 0.997883), "pos": Vector3(0.005852, 0.010453, -0.052799), "scale": Vector3(1.023364, 0.971789, 1.024645)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.042915, -0.015649, -0.002362, 0.998953), "pos": Vector3(-0.003544, 0.001773, -0.038464), "scale": Vector3(1.005937, 0.991794, 1.0022)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.142767, 0.017656, 0.001636, 0.989597), "pos": Vector3(0.003802, 0.007579, -0.037807), "scale": Vector3(1.007439, 0.88917, 1.092301)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.163216, 0.006748, -0.009239, 0.986524), "pos": Vector3(-0.002013, 0.000945, -0.021265), "scale": Vector3(0.997099, 0.972154, 1.029752)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.274018, -0.007141, 0.015342, 0.961576), "pos": Vector3(0.002597, 0.004067, -0.020987), "scale": Vector3(0.996863, 0.846925, 1.137889)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.018926, 0.052435, 0.07302, 0.995771), "pos": Vector3(-0.005093, 0.00193, -0.054463), "scale": Vector3(0.972631, 1.003153, 1.023248)},
	"DEF-f_middle.01.R": {"rot": Quaternion(-0.011312, -0.049823, -0.072842, 0.996034), "pos": Vector3(0.005225, 0.009543, -0.052998), "scale": Vector3(0.963648, 1.040497, 1.015162)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.060117, -0.023724, -0.027011, 0.997544), "pos": Vector3(-0.004172, 0.002639, -0.045808), "scale": Vector3(1.010507, 0.985325, 1.003994)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.17797, 0.029534, 0.021204, 0.983364), "pos": Vector3(0.003439, 0.008973, -0.045007), "scale": Vector3(1.015458, 0.849918, 1.115434)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.153667, 0.007173, 0.025853, 0.987758), "pos": Vector3(-0.001726, 0.000975, -0.019196), "scale": Vector3(0.997585, 0.96809, 1.033003)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.295654, -0.01174, -0.019671, 0.95502), "pos": Vector3(0.001982, 0.003613, -0.019015), "scale": Vector3(0.993616, 0.850881, 1.138666)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(-0.012967, 0.140445, 0.069744, 0.987544), "pos": Vector3(-0.004346, 0.002042, -0.05545), "scale": Vector3(0.943128, 1.008318, 1.045406)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(-0.040231, -0.138555, -0.069972, 0.98706), "pos": Vector3(0.005199, 0.010389, -0.055499), "scale": Vector3(0.931128, 1.063184, 1.022236)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.051127, 0.051477, 0.032535, 0.996834), "pos": Vector3(-0.002649, 0.001902, -0.033938), "scale": Vector3(0.984991, 0.989117, 1.025256)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.166555, -0.05343, -0.028265, 0.984178), "pos": Vector3(0.002165, 0.006418, -0.033352), "scale": Vector3(0.98337, 0.864309, 1.133012)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.145311, 0.020309, 0.031536, 0.988675), "pos": Vector3(-0.001014, 0.000878, -0.015049), "scale": Vector3(0.99628, 0.96569, 1.036523)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.288005, -0.024739, -0.027635, 0.95691), "pos": Vector3(0.00082, 0.003017, -0.014911), "scale": Vector3(0.995876, 0.844478, 1.141554)},
	"DEF-f_ring.01.L": {"rot": Quaternion(-0.004292, 0.115173, 0.012418, 0.993259), "pos": Vector3(-0.004376, 0.002463, -0.055242), "scale": Vector3(0.956433, 1.002112, 1.039259)},
	"DEF-f_ring.01.R": {"rot": Quaternion(-0.035116, -0.116063, -0.014505, 0.992515), "pos": Vector3(0.004094, 0.01002, -0.054334), "scale": Vector3(0.960315, 1.041024, 1.017753)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.05129, 0.009723, 0.000987, 0.998636), "pos": Vector3(-0.003945, 0.002659, -0.046083), "scale": Vector3(0.997245, 0.988525, 1.013988)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.168513, -0.00656, -0.002151, 0.985675), "pos": Vector3(0.003415, 0.009073, -0.045243), "scale": Vector3(0.997161, 0.858568, 1.1251)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.154621, 0.014562, 0.062309, 0.985899), "pos": Vector3(-0.001472, 0.001013, -0.018169), "scale": Vector3(0.995746, 0.963806, 1.038719)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.297201, -0.022889, -0.056705, 0.952855), "pos": Vector3(0.001623, 0.003655, -0.017981), "scale": Vector3(0.989674, 0.838955, 1.151122)},
	"DEF-foot.L": {"rot": Quaternion(-0.442764, -0.518951, 0.716456, -0.146081), "pos": Vector3(0.032542, -0.009180, -0.305020), "scale": Vector3(0.654153, 0.790536, 0.658218)},
	"DEF-foot.R": {"rot": Quaternion(0.480386, 0.586907, 0.346424, 0.552051), "pos": Vector3(-0.000490, 0.007978, -0.306515), "scale": Vector3(0.651451, 0.622427, 1.147368)},
	"DEF-forearm.L": {"rot": Quaternion(0.187944, -0.005686, -0.03642, 0.981488), "pos": Vector3(-0.00175, -0.000386, -0.111966), "scale": Vector3(0.990985, 0.970122, 0.84851)},
	"DEF-forearm.L.001": {"rot": Quaternion(-0.004602, -0.003129, -0.31018, 0.950661), "pos": Vector3(-0.001646, 0.008093, -0.115423), "scale": Vector3(1.261789, 1.288714, 0.999212)},
	"DEF-forearm.R": {"rot": Quaternion(-0.002967, -0.003287, 0.01065, 0.999933), "pos": Vector3(0.000852, -0.000515, -0.111981), "scale": Vector3(1.017117, 1.014823, 0.780185)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.001248, 0.000983, 0.299379, 0.954133), "pos": Vector3(0.000849, -0.000538, -0.115801), "scale": Vector3(1.275604, 1.212075, 0.999973)},
	"DEF-forehead.L": {"rot": Quaternion(0.706804, 0.704935, 0.027877, 0.052127), "pos": Vector3(0.010956, 0.116888, -0.078656), "scale": Vector3(1.095639, 1.080577, 0.846597)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.771778, 0.620893, 0.026038, 0.134808), "pos": Vector3(0.035964, 0.107934, -0.077599), "scale": Vector3(1.100334, 1.127126, 0.807752)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.937305, 0.343984, 0.055984, 0.000244), "pos": Vector3(0.065718, 0.074837, -0.072009), "scale": Vector3(1.092542, 1.110228, 0.826124)},
	"DEF-forehead.R": {"rot": Quaternion(0.706908, -0.704921, -0.026803, 0.051479), "pos": Vector3(-0.027335, 0.117154, -0.082439), "scale": Vector3(1.095867, 1.031431, 0.881704)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.772177, -0.620292, -0.026237, 0.13525), "pos": Vector3(-0.05254, 0.108548, -0.086343), "scale": Vector3(1.120244, 1.019268, 0.869685)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.937373, -0.34394, -0.055114, 0.000619), "pos": Vector3(-0.081496, 0.075859, -0.086554), "scale": Vector3(1.075439, 1.081623, 0.857945)},
	"DEF-hand.L": {"rot": Quaternion(-0.158286, 0.378681, -0.311943, 0.856877), "pos": Vector3(-0.005641, 0.004928, -0.115414), "scale": Vector3(1.05618, 1.164607, 1.245094)},
	"DEF-hand.R": {"rot": Quaternion(-0.026673, -0.400402, 0.301487, 0.864912), "pos": Vector3(0.000408, -0.001048, -0.115801), "scale": Vector3(1.267329, 1.019828, 1.252821)},
	"DEF-jaw": {"rot": Quaternion(-0.417994, 2.9e-05, 0.000254, 0.90845), "pos": Vector3(0.007778, 0.028085, -0.079169), "scale": Vector3(0.966003, 1.04558, 0.989863)},
	"DEF-jaw.L": {"rot": Quaternion(0.283412, 0.159463, 0.044632, 0.944594), "pos": Vector3(0.073726, 0.004304, -0.005784), "scale": Vector3(1.04927, 1.004912, 0.949514)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.300956, 0.162949, 0.000285, 0.939613), "pos": Vector3(0.003575, 0.000142, -0.039302), "scale": Vector3(1.048256, 0.992771, 0.958507)},
	"DEF-jaw.R": {"rot": Quaternion(0.283098, -0.161774, -0.045524, 0.944252), "pos": Vector3(-0.073726, -0.004304, 0.005783), "scale": Vector3(0.922468, 1.004777, 1.064103)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.300614, -0.164318, -0.000628, 0.939484), "pos": Vector3(0.002327, 0.000257, -0.039448), "scale": Vector3(0.961221, 1.013559, 1.025081)},
	"DEF-jaw_master": {"rot": Quaternion(-1e-06, 9e-06, -0.0, 1.0), "pos": Vector3(-0.0, 0.0, 0.0), "scale": Vector3(1.000001, 1.0, 0.999999)},
	"DEF-lid.B.L": {"rot": Quaternion(0.233095, 0.639591, 0.550342, 0.483441), "pos": Vector3(0.019139, -0.004197, -0.039695), "scale": Vector3(0.947904, 0.956802, 1.089278)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.107682, -0.125174, 0.017361, 0.986121), "pos": Vector3(-0.00057, 0.000141, -0.010105), "scale": Vector3(1.029376, 1.002489, 0.968814)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.244202, -0.153117, 0.025513, 0.95722), "pos": Vector3(-0.000691, 5.9e-05, -0.013352), "scale": Vector3(1.038425, 1.003424, 0.959238)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022277, -0.330807, 0.01408, 0.94333), "pos": Vector3(-0.000847, -1.4e-05, -0.015391), "scale": Vector3(1.068785, 0.99704, 0.933492)},
	"DEF-lid.B.R": {"rot": Quaternion(-0.233794, 0.639725, 0.549175, -0.484251), "pos": Vector3(-0.019975, -0.007982, -0.039436), "scale": Vector3(1.089748, 0.977186, 0.928616)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.106091, 0.123864, -0.018272, 0.986442), "pos": Vector3(-0.000485, 0.000286, -0.010097), "scale": Vector3(0.97636, 0.990939, 1.029868)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.244996, 0.153536, -0.02575, 0.956943), "pos": Vector3(-0.000666, 0.000296, -0.013355), "scale": Vector3(0.976086, 0.994973, 1.026167)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022278, 0.330723, -0.014334, 0.943356), "pos": Vector3(-0.000389, -0.000161, -0.015414), "scale": Vector3(0.98681, 0.999553, 1.013096)},
	"DEF-lid.T.L": {"rot": Quaternion(0.582249, 0.013701, -0.398292, 0.708634), "pos": Vector3(-0.02347, -0.002237, -0.032298), "scale": Vector3(0.925336, 0.987441, 1.081257)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145524, -0.363153, -0.035206, 0.919621), "pos": Vector3(0.000639, 0.000554, -0.011874), "scale": Vector3(0.981534, 0.987849, 1.026103)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.170525, -0.198462, -0.033611, 0.964575), "pos": Vector3(-0.000311, 0.000194, -0.017629), "scale": Vector3(1.020371, 0.991519, 0.989523)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.245557, -0.316618, -0.000323, 0.916218), "pos": Vector3(-0.000418, -0.000192, -0.011798), "scale": Vector3(1.031558, 1.005618, 0.961182)},
	"DEF-lid.T.R": {"rot": Quaternion(0.5821, -0.012338, 0.40049, 0.707542), "pos": Vector3(0.023755, 0.002315, -0.03262), "scale": Vector3(1.064862, 1.001965, 0.93121)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.145694, 0.360309, 0.033097, 0.92079), "pos": Vector3(0.000232, -0.000548, -0.011881), "scale": Vector3(1.015095, 1.034344, 0.952169)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.169317, 0.199051, 0.03419, 0.964646), "pos": Vector3(-0.000115, 0.000171, -0.017631), "scale": Vector3(0.975956, 0.991187, 1.031413)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.245618, 0.316756, 0.001278, 0.916153), "pos": Vector3(-5e-05, 0.00025, -0.011806), "scale": Vector3(0.978443, 0.957702, 1.06251)},
	"DEF-lip.B.L": {"rot": Quaternion(0.750486, -0.291594, -0.531894, 0.262357), "pos": Vector3(0.004502, -0.035848, -0.087073), "scale": Vector3(1.021322, 1.10141, 0.883152)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.09276, 0.159709, -0.027804, 0.982403), "pos": Vector3(-4.4e-05, -0.000659, -0.011051), "scale": Vector3(1.017041, 1.032601, 0.956021)},
	"DEF-lip.B.R": {"rot": Quaternion(0.751459, 0.290918, 0.530768, 0.262607), "pos": Vector3(0.004502, -0.035848, -0.087073), "scale": Vector3(1.011792, 1.041066, 0.951874)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.081265, -0.159961, 0.030322, 0.983305), "pos": Vector3(0.000118, 0.00101, -0.011025), "scale": Vector3(1.006186, 0.980882, 1.0078)},
	"DEF-lip.T.L": {"rot": Quaternion(0.703286, -0.237443, -0.505359, 0.440026), "pos": Vector3(0.003448, -0.045761, -0.080882), "scale": Vector3(1.011172, 1.0512, 0.94296)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.004568, 0.194578, 0.082168, 0.977429), "pos": Vector3(-0.000128, -0.001031, -0.011822), "scale": Vector3(0.989715, 1.024595, 0.985806)},
	"DEF-lip.T.R": {"rot": Quaternion(0.70478, 0.236807, 0.503194, 0.440458), "pos": Vector3(0.003448, -0.045761, -0.080882), "scale": Vector3(1.020807, 1.093569, 0.892137)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.006751, -0.194856, -0.07873, 0.977644), "pos": Vector3(0.000119, 0.000731, -0.011843), "scale": Vector3(1.033396, 0.990023, 0.978292)},
	"DEF-nose": {"rot": Quaternion(0.980461, -0.000213, 0.000261, 0.196712), "pos": Vector3(-0.002758, 0.113878, -0.02375), "scale": Vector3(0.956967, 1.016406, 1.028723)},
	"DEF-nose.001": {"rot": Quaternion(-0.143461, -0.003057, -0.001288, 0.98965), "pos": Vector3(0.00148, 0.000463, -0.015651), "scale": Vector3(0.998567, 1.013657, 0.98681)},
	"DEF-nose.002": {"rot": Quaternion(0.000324, 0.869509, 0.493917, -0.000563), "pos": Vector3(0.001167, 0.011157, -0.019543), "scale": Vector3(0.964866, 0.984322, 1.051536)},
	"DEF-nose.003": {"rot": Quaternion(0.25768, -0.003448, 0.001327, 0.966223), "pos": Vector3(0.001045, 1e-06, -0.011114), "scale": Vector3(0.996638, 0.998679, 1.004804)},
	"DEF-nose.004": {"rot": Quaternion(0.997584, 8e-06, 0.000619, 0.069474), "pos": Vector3(0.001648, 0.119064, 0.022663), "scale": Vector3(1.102017, 1.151595, 0.788434)},
	"DEF-nose.L": {"rot": Quaternion(-0.007462, 0.013866, 0.177567, 0.983983), "pos": Vector3(-0.001454, -0.003184, -0.028481), "scale": Vector3(1.046013, 1.071356, 0.893345)},
	"DEF-nose.L.001": {"rot": Quaternion(0.201669, -0.277937, 0.093173, 0.934559), "pos": Vector3(-0.011682, -0.001733, 6.2e-05), "scale": Vector3(0.975057, 0.956843, 1.068287)},
	"DEF-nose.R": {"rot": Quaternion(0.005127, 0.00177, -0.176204, 0.984339), "pos": Vector3(-0.002803, 0.001758, -0.028512), "scale": Vector3(1.041418, 1.079763, 0.888701)},
	"DEF-nose.R.001": {"rot": Quaternion(0.2044, 0.27705, -0.095509, 0.933993), "pos": Vector3(0.011564, 0.000526, -9.7e-05), "scale": Vector3(0.968827, 1.0535, 0.977606)},
	"DEF-palm.01.L": {"rot": Quaternion(0.000258, 0.001438, 0.000299, 0.999999), "pos": Vector3(-0.0, -0.0, -0.0), "scale": Vector3(0.999725, 0.999996, 1.000297)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.002793, -0.000178, -0.000907, 0.999996), "pos": Vector3(-0.0, -0.0, 0.0), "scale": Vector3(0.999837, 1.00128, 0.998958)},
	"DEF-palm.02.L": {"rot": Quaternion(0.000113, -0.000469, -0.000196, 1.0), "pos": Vector3(0.0, -0.0, -0.0), "scale": Vector3(1.000103, 0.999979, 0.99992)},
	"DEF-palm.02.R": {"rot": Quaternion(0.001672, 0.000831, 0.001266, 0.999997), "pos": Vector3(0.0, 0.0, 0.0), "scale": Vector3(1.000418, 0.999154, 1.000474)},
	"DEF-palm.03.L": {"rot": Quaternion(-0.000279, -0.001596, -0.000323, 0.999999), "pos": Vector3(0.0, -0.0, 0.0), "scale": Vector3(1.000326, 1.000008, 0.999689)},
	"DEF-palm.03.R": {"rot": Quaternion(0.00044, 0.000907, 0.001297, 0.999999), "pos": Vector3(-0.0, 0.0, 0.0), "scale": Vector3(1.000457, 0.999563, 1.000005)},
	"DEF-palm.04.L": {"rot": Quaternion(-0.000204, -0.002774, -0.000591, 0.999996), "pos": Vector3(0.0, -0.0, -0.0), "scale": Vector3(1.000592, 0.999984, 0.99949)},
	"DEF-palm.04.R": {"rot": Quaternion(0.002764, 0.002829, 0.004138, 0.999984), "pos": Vector3(0.0, -0.0, 0.0), "scale": Vector3(1.001629, 0.998238, 1.000436)},
	"DEF-pelvis.L": {"rot": Quaternion(0.0, 0.0, 0.0, 1.0), "pos": Vector3(0.0, -0.0, -0.0), "scale": Vector3(1.0, 1.000001, 1.0)},
	"DEF-pelvis.R": {"rot": Quaternion(-0.0, 0.0, -0.0, 1.0), "pos": Vector3(-0.0, 0.0, -0.0), "scale": Vector3(1.0, 1.0, 1.0)},
	"DEF-shin.L": {"rot": Quaternion(0.856324, 0.086862, 0.116940, 0.495470), "pos": Vector3(-0.041641, -0.012737, -0.222728), "scale": Vector3(1.364906, 1.236918, 0.584762)},
	"DEF-shin.L.001": {"rot": Quaternion(0.018965, 0.031172, -0.237059, 0.97081), "pos": Vector3(0.004697, -0.0081, -0.305966), "scale": Vector3(0.895686, 1.281231, 0.998265)},
	"DEF-shin.R": {"rot": Quaternion(0.820121, 0.457820, 0.199512, 0.279279), "pos": Vector3(0.034658, -0.023174, -0.222602), "scale": Vector3(1.285645, 1.006284, 0.695588)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.005062, -0.000335, -0.014404, 0.999883), "pos": Vector3(-0.000124, 0.005691, -0.30653), "scale": Vector3(1.100168, 1.101034, 0.99981)},
	"DEF-shoulder.L": {"rot": Quaternion(2e-06, 6e-06, -3e-06, 1.0), "pos": Vector3(0.0, 0.0, -0.0), "scale": Vector3(1.0, 1.0, 1.0)},
	"DEF-shoulder.R": {"rot": Quaternion(-2e-06, 6e-06, 3e-06, 1.0), "pos": Vector3(0.0, 0.0, 0.0), "scale": Vector3(1.0, 1.0, 1.0)},
	"DEF-spine": {"rot": Quaternion(-0.471028, -0.539309, 0.478726, 0.508036), "pos": Vector3(-0.3831, -1e-06, 0.02124), "scale": Vector3(1.794523, 1.146102, 1.146103)},
	"DEF-spine.001": {"rot": Quaternion(-0.519065, -0.027892, 0.006274, 0.854257), "pos": Vector3(0.0, -0.0, -0.151457), "scale": Vector3(0.341582, 0.346652, 1.692371)},
	"DEF-spine.002": {"rot": Quaternion(-0.266162, 0.270165, -0.099952, 0.919879), "pos": Vector3(-0.011037, -0.000159, -0.0979), "scale": Vector3(0.722315, 0.897156, 0.71954)},
	"DEF-spine.003": {"rot": Quaternion(0.405214, -0.144321, -0.318852, 0.844575), "pos": Vector3(-0.071834, -0.111327, -0.322626), "scale": Vector3(3.145169, 3.021116, 0.769738)},
	"DEF-spine.004": {"rot": Quaternion(0.455199, -0.340658, 0.162039, 0.806529), "pos": Vector3(-0.000421, 0.009468, -0.100203), "scale": Vector3(1.06573, 1.212134, 0.815697)},
	"DEF-spine.005": {"rot": Quaternion(-0.067525, -0.245722, -0.019478, 0.966789), "pos": Vector3(0.00717, -7.1e-05, -0.040262), "scale": Vector3(0.987382, 0.842876, 0.919551)},
	"DEF-spine.006": {"rot": Quaternion(0.593756, -0.450914, -0.449985, -0.491574), "pos": Vector3(-0.012107, 0.002081, -0.046038), "scale": Vector3(1.479966, 1.40606, 2.254317)},
	"DEF-teeth.B": {"rot": Quaternion(3.3e-05, 2.7e-05, 0.000446, 1.0), "pos": Vector3(0.0, 0.0, 0.0), "scale": Vector3(0.999914, 1.000088, 0.999999)},
	"DEF-teeth.T": {"rot": Quaternion(-1e-06, 1e-06, -1.4e-05, 1.0), "pos": Vector3(-0.0, 0.0, 0.0), "scale": Vector3(1.000003, 0.999997, 1.0)},
	"DEF-temple.L": {"rot": Quaternion(0.9941, 0.0087, 0.092583, -0.055831), "pos": Vector3(0.076217, 0.042873, -0.041425), "scale": Vector3(1.02004, 1.01097, 0.972134)},
	"DEF-temple.R": {"rot": Quaternion(0.994212, -0.008683, -0.091583, -0.055493), "pos": Vector3(-0.086025, 0.044, -0.057455), "scale": Vector3(0.946094, 1.011267, 1.037581)},
	"DEF-thigh.L": {"rot": Quaternion(0.632949, -0.092833, -0.473721, 0.605265), "pos": Vector3(-0.080724, -0.227289, -0.288375), "scale": Vector3(0.748922, 0.773667, 0.854278)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.005289, 0.00868, 0.166286, 0.986025), "pos": Vector3(-0.041424, -0.032651, -0.222964), "scale": Vector3(1.095619, 1.222797, 1.005656)},
	"DEF-thigh.R": {"rot": Quaternion(0.026377, 0.357383, 0.072329, 0.930779), "pos": Vector3(0.102562, 0.037505, -0.095502), "scale": Vector3(0.713947, 0.871106, 0.784133)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.000224, -0.010551, 0.228294, 0.973535), "pos": Vector3(0.053039, -0.004503, -0.222597), "scale": Vector3(1.181449, 1.140918, 1.004578)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.0961, 0.136508, -0.704609, 0.689678), "pos": Vector3(0.003883, 0.016584, -0.00349), "scale": Vector3(0.992997, 0.942167, 1.060637)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.070234, -0.162102, 0.707854, 0.68391), "pos": Vector3(0.0004, 0.010041, -0.000325), "scale": Vector3(0.944592, 0.940015, 1.124002)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.251362, -0.032232, -0.023546, 0.96707), "pos": Vector3(-0.003365, -0.005179, -0.06479), "scale": Vector3(1.003088, 1.063566, 0.929908)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.17182, 0.009597, 0.009961, 0.985031), "pos": Vector3(0.013822, -0.006122, -0.063779), "scale": Vector3(1.01479, 1.052867, 0.931861)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.121616, -0.019392, 0.019391, 0.992198), "pos": Vector3(-0.000701, -0.000766, -0.023538), "scale": Vector3(1.005235, 1.013482, 0.981265)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.04421, 0.025339, -0.017919, 0.99854), "pos": Vector3(0.003821, -0.001203, -0.023157), "scale": Vector3(1.021224, 1.005193, 0.973885)},
	"DEF-toe.L": {"rot": Quaternion(0.020124, -0.666639, 0.744891, -0.018011), "pos": Vector3(-0.000000, 0.126797, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-toe.R": {"rot": Quaternion(-0.004284, -0.666928, 0.745100, 0.003835), "pos": Vector3(0.000000, 0.126797, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-tongue": {"rot": Quaternion(0.925367, 0.000275, 6.8e-05, 0.379073), "pos": Vector3(0.004444, -0.025714, -0.076131), "scale": Vector3(1.000001, 1.010207, 0.989754)},
	"DEF-tongue.001": {"rot": Quaternion(-0.179334, -0.000436, 0.000473, 0.983788), "pos": Vector3(-0.000214, 7e-05, -0.014196), "scale": Vector3(0.999911, 1.00021, 0.999893)},
	"DEF-tongue.002": {"rot": Quaternion(-0.355395, 4e-05, 0.000412, 0.934716), "pos": Vector3(0.000379, -9.9e-05, -0.01885), "scale": Vector3(0.999995, 1.000589, 0.999864)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.187978, -0.804586, -0.236193, 0.511389), "pos": Vector3(-0.022952, -0.056523, -0.136608), "scale": Vector3(0.669745, 0.716654, 1.115172)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(-0.000724, 0.004476, -0.037587, 0.999283), "pos": Vector3(-0.003158, -0.000432, -0.111971), "scale": Vector3(1.211644, 1.213791, 1.000259)},
	"DEF-upper_arm.R": {"rot": Quaternion(-0.307856, 0.676441, 0.369028, 0.558096), "pos": Vector3(-0.000177, -0.030448, -0.102767), "scale": Vector3(0.722357, 0.75365, 0.984221)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0.000736, -0.001412, 0.010043, 0.999948), "pos": Vector3(0.001364, -0.000764, -0.111981), "scale": Vector3(1.214117, 1.211405, 1.000044)},
	"MCH-eye.L": {"rot": Quaternion(0.002476, 0.022454, -0.003337, 0.999739), "pos": Vector3(-0.000334, -0.000946, 0.036363), "scale": Vector3(1.000126, 1.000459, 0.999432)},
	"MCH-eye.R": {"rot": Quaternion(0.002064, -0.022981, -0.005689, 0.999718), "pos": Vector3(-0.000212, -0.000903, 0.036364), "scale": Vector3(0.998331, 1.000965, 1.001022)},
	"MCH-jaw_master_bottom": {"rot": Quaternion(0.958201, -0.000721, 0.000423, 0.286094), "pos": Vector3(-0.000874, 0.037628, -0.007463), "scale": Vector3(1.000163, 1.023261, 0.976024)},
	"MCH-jaw_master_top": {"rot": Quaternion(0.958201, -0.000721, 0.000423, 0.286094), "pos": Vector3(-0.000874, 0.037628, -0.007463), "scale": Vector3(1.000163, 1.023261, 0.976024)},
	"MCH-spine": {"rot": Quaternion(-0.765369, 0.0, -0.0, 0.643592), "pos": Vector3(-0.020546, 0.038373, 0.120697), "scale": Vector3(1.304289, 1.061076, 1.061076)},
	"MCH-spine.001": {"rot": Quaternion(0.0321, -0.0, -0.0, 0.999485), "pos": Vector3(-0.020547, 0.116984, 0.101049), "scale": Vector3(1.304288, 1.061076, 1.061077)},
	"MCH-spine.002": {"rot": Quaternion(0.059171, 0.230302, -0.107209, 0.965384), "pos": Vector3(-0.058125, 0.149609, -0.008183), "scale": Vector3(1.096603, 1.047112, 1.047113)},
	"MCH-spine.003": {"rot": Quaternion(-0.573979, 0.107848, -0.229912, 0.778497), "pos": Vector3(-0.058124, -0.07703, -0.125429), "scale": Vector3(1.089024, 1.049875, 1.05146)},
	"MCH-thigh_tweak.L": {"rot": Quaternion(0.464773, -0.188526, -0.494085, 0.710158), "pos": Vector3(-0.091722, -0.207872, -0.271844), "scale": Vector3(0.768624, 0.746931, 0.671934)},
	"MCH-thigh_tweak.R": {"rot": Quaternion(-0.027483, 0.076544, 0.194581, 0.977509), "pos": Vector3(0.078468, 0.029141, -0.101365), "scale": Vector3(0.574186, 0.782697, 0.811099)},
	"MCH-torso.parent": {"rot": Quaternion(0.038849, 0.795944, 0.223224, 0.561369), "pos": Vector3(-0.524217, 0.716323, 0.245136), "scale": Vector3(0.934307, 0.934307, 0.934308)},
	"ORG-breast.L": {"rot": Quaternion(-0.060239, -0.628984, 0.774307, 0.034631), "pos": Vector3(0.083455, -0.12418, -0.06118), "scale": Vector3(1.746822, 2.058226, 1.529021)},
	"ORG-breast.R": {"rot": Quaternion(-0.118206, -0.651769, 0.74613, -0.067189), "pos": Vector3(-0.08971, -0.084619, -0.053061), "scale": Vector3(1.704038, 2.011096, 1.49373)},
	"ORG-ear.L": {"rot": Quaternion(0.013632, -0.073167, 0.098745, 0.992326), "pos": Vector3(0.074615, 0.029825, 0.015896), "scale": Vector3(1.023087, 1.002035, 0.974284)},
	"ORG-ear.R": {"rot": Quaternion(0.013424, 0.071287, -0.098742, 0.992466), "pos": Vector3(-0.073238, 0.030852, 0.001288), "scale": Vector3(0.973639, 0.996718, 1.028878)},
	"ORG-eye.L": {"rot": Quaternion(0.000175, -0.000296, -0.003271, 0.999995), "pos": Vector3(-0.000334, -0.000946, 0.036363), "scale": Vector3(0.999407, 1.000665, 1.000015)},
	"ORG-eye.R": {"rot": Quaternion(-0.000148, -0.000215, -0.005756, 0.999983), "pos": Vector3(-0.000212, -0.000903, 0.036364), "scale": Vector3(0.999012, 1.001261, 0.999995)},
	"ORG-face": {"rot": Quaternion(-0.022185, -0.037832, -0.000969, 0.999037), "pos": Vector3(0.0, 0.0, -0.0), "scale": Vector3(1.013245, 1.002287, 0.996089)},
	"ORG-jaw_master": {"rot": Quaternion(-0.000134, 0.000951, -0.000664, 0.999999), "pos": Vector3(0.0, -0.0, 0.0), "scale": Vector3(1.000077, 1.000082, 0.999852)},
	"ORG-nose_master": {"rot": Quaternion(0.000602, 0.707264, -0.706949, 0.00056), "pos": Vector3(0.00134, 0.11322, 0.019179), "scale": Vector3(1.000163, 0.99987, 0.999973)},
	"ORG-palm.01.L": {"rot": Quaternion(0.016983, 0.072908, -0.73618, 0.672633), "pos": Vector3(-0.000496, 0.011916, -0.018318), "scale": Vector3(0.982404, 1.002895, 1.014475)},
	"ORG-palm.01.R": {"rot": Quaternion(0.017444, -0.079559, 0.729863, 0.678724), "pos": Vector3(-0.00217, 0.011869, -0.017574), "scale": Vector3(0.988212, 1.021549, 0.991276)},
	"ORG-palm.02.L": {"rot": Quaternion(0.001822, -0.009046, -0.741001, 0.671441), "pos": Vector3(-0.003168, 0.00206, -0.019744), "scale": Vector3(1.008514, 0.993091, 0.998596)},
	"ORG-palm.02.R": {"rot": Quaternion(0.001086, 0.001088, 0.734358, 0.678761), "pos": Vector3(0.000475, 0.001867, -0.018747), "scale": Vector3(1.017935, 0.982183, 1.000807)},
	"ORG-palm.03.L": {"rot": Quaternion(-0.021089, -0.052098, -0.706115, 0.705863), "pos": Vector3(-0.003958, -0.007595, -0.01848), "scale": Vector3(1.019805, 0.996102, 0.984226)},
	"ORG-palm.03.R": {"rot": Quaternion(-0.021169, 0.04505, 0.699294, 0.713099), "pos": Vector3(0.001632, -0.007803, -0.017577), "scale": Vector3(1.017821, 0.989159, 0.994123)},
	"ORG-palm.04.L": {"rot": Quaternion(-0.029056, -0.078993, -0.742316, 0.664742), "pos": Vector3(-0.003805, -0.017109, -0.015961), "scale": Vector3(1.036125, 0.987426, 0.976004)},
	"ORG-palm.04.R": {"rot": Quaternion(-0.029878, 0.07087, 0.735221, 0.67345), "pos": Vector3(0.00203, -0.017266, -0.015324), "scale": Vector3(1.051097, 0.957677, 0.990368)},
	"ORG-pelvis.L": {"rot": Quaternion(-0.126373, -0.250025, 0.928049, 0.245444), "pos": Vector3(-0.0, 0.0, 0.0), "scale": Vector3(1.0, 1.0, 1.0)},
	"ORG-pelvis.R": {"rot": Quaternion(0.126373, -0.250025, 0.928049, -0.245444), "pos": Vector3(-0.0, 0.0, 0.0), "scale": Vector3(1.0, 1.0, 1.0)},
	"ORG-shoulder.L": {"rot": Quaternion(-0.424925, -0.565196, 0.42492, 0.565186), "pos": Vector3(0.026963, 0.016668, -0.086853), "scale": Vector3(0.998563, 1.001435, 1.0)},
	"ORG-shoulder.R": {"rot": Quaternion(-0.424902, 0.565162, -0.424941, 0.565221), "pos": Vector3(-0.038734, -0.012802, -0.132027), "scale": Vector3(0.998564, 1.001433, 1.0)},
	"ORG-spine": {"rot": Quaternion(0.0, -0.0, 0.0, 1.0), "pos": Vector3(0.0, 0.0, 0.0), "scale": Vector3(1.0, 1.0, 1.0)},
	"ORG-spine.003": {"rot": Quaternion(-0.0, 0.0, 0.0, 1.0), "pos": Vector3(0.0, -0.0, 0.0), "scale": Vector3(1.0, 1.0, 1.0)},
	"ORG-spine.004": {"rot": Quaternion(0.613495, -0.333174, -0.027584, 0.715443), "pos": Vector3(0.001207, -0.000688, -0.103838), "scale": Vector3(1.419892, 1.454328, 0.478994)},
	"ORG-spine.005": {"rot": Quaternion(-0.053633, -0.093445, 0.029951, 0.993728), "pos": Vector3(-0.000814, 0.000432, -0.080054), "scale": Vector3(0.937667, 0.900728, 0.990599)},
	"ORG-spine.006": {"rot": Quaternion(-0.481509, 0.462186, 0.622761, 0.408292), "pos": Vector3(-0.014651, 0.009502, -0.08482), "scale": Vector3(3.285398, 1.154262, 1.14314)},
	"ORG-teeth.B": {"rot": Quaternion(0.879979, 0.000196, -0.000126, 0.475012), "pos": Vector3(0.004686, -0.030715, -0.082934), "scale": Vector3(1.000001, 1.009311, 0.9906)},
	"ORG-teeth.T": {"rot": Quaternion(-0.706949, -0.00056, -0.000602, 0.707264), "pos": Vector3(0.001931, 0.112489, 0.02533), "scale": Vector3(1.000163, 0.99987, 0.999973)},
	"breast.L.002": {"rot": Quaternion(0.118767, 0.003586, -0.132879, 0.983984), "pos": Vector3(0.000408, 6.4e-05, -0.059652), "scale": Vector3(0.99984, 0.99928, 1.000879)},
	"breast.L.004": {"rot": Quaternion(0.02921, 0.172822, 0.041055, 0.983663), "pos": Vector3(0.001137, 0.000285, -0.131115), "scale": Vector3(1.395832, 1.507224, 1.390938)},
	"breast.R.002": {"rot": Quaternion(0.118765, -0.003649, 0.132807, 0.983994), "pos": Vector3(0.000424, 6.7e-05, -0.059652), "scale": Vector3(0.999807, 0.999982, 1.000211)},
	"breast.R.004": {"rot": Quaternion(0.029209, -0.172815, -0.041058, 0.983665), "pos": Vector3(0.001198, 3.2e-05, -0.131115), "scale": Vector3(1.189456, 1.300519, 1.213264)},
	"eye_master.L": {"rot": Quaternion(0.021881, 0.706904, -0.706492, 0.026006), "pos": Vector3(0.028805, 0.094962, -0.02055), "scale": Vector3(0.528322, 0.565893, 0.573469)},
	"eye_master.R": {"rot": Quaternion(-0.020686, 0.706833, -0.706641, -0.024873), "pos": Vector3(-0.034142, 0.095399, -0.026769), "scale": Vector3(0.514933, 0.580724, 0.573361)},
	"jaw_master": {"rot": Quaternion(0.958201, -0.000721, 0.000423, 0.286094), "pos": Vector3(-0.000875, 0.037628, -0.007463), "scale": Vector3(1.000163, 1.023261, 0.976024)},
	"spine_fk": {"rot": Quaternion(0.902278, -0.0, 0.0, 0.431156), "pos": Vector3(0.0, -0.016493, 0.0), "scale": Vector3(1.036265, 0.999999, 1.0)},
	"spine_fk.001": {"rot": Quaternion(0.785634, 0.0, 0.0, 0.618692), "pos": Vector3(0.0, -0.0, 0.0), "scale": Vector3(1.0, 1.0, 1.0)},
	"spine_fk.002": {"rot": Quaternion(0.641567, -0.0, -0.0, 0.767067), "pos": Vector3(0.0, 0.0, 0.0), "scale": Vector3(1.0, 1.0, 1.000001)},
	"spine_fk.003": {"rot": Quaternion(0.579213, 8.2e-05, -0.00014, 0.815176), "pos": Vector3(0.0, 0.0, -0.0), "scale": Vector3(1.000003, 1.002129, 0.997864)},
	"thigh_tweak.L": {"rot": Quaternion(0.011213, -0.007646, -0.108267, 0.994029), "pos": Vector3(0.03258, -0.013052, -0.010432), "scale": Vector3(1.169102, 1.098374, 0.995566)},
	"thigh_tweak.R": {"rot": Quaternion(0.000615, -0.008385, -0.127824, 0.991761), "pos": Vector3(0.042135, -0.002157, 0.012122), "scale": Vector3(1.048489, 1.212009, 1.001385)},
	"torso": {"rot": Quaternion(0.468174, -0.191486, -0.071463, 0.859674), "pos": Vector3(-0.011694, -0.690587, 0.160569), "scale": Vector3(1.089534, 1.089534, 1.089534)},
	"tweak_spine": {"rot": Quaternion(0.0, -0.0, 0.0, 1.0), "pos": Vector3(-0.0, 0.0, 0.151457), "scale": Vector3(1.0, 1.0, 1.0)},
	"tweak_spine.003": {"rot": Quaternion(-6e-06, -1e-06, 9e-06, 1.0), "pos": Vector3(-0.0, 0.0, 0.0), "scale": Vector3(1.0, 1.0, 1.0)},
}


## Postura base (dicionario osso -> {"rot","pos"}) para o palco aplicar.
func base_pose() -> Dictionary:
	return BASE_POSE


## Parceiro masculino na pose (delta sobre o repouso do male.glb,
## medido no hibana_blow.blend, frame base 660): 177 ossos (171 DEF + 6 nao-DEF
## com peso de pele). O no do modelo fica na identidade — o
## deslocamento relativo a Hibana esta nos locais dos ossos.
const MALE_BASE_POSE := {
	"DEF-breast.L": {"rot": Quaternion(0.44171, 0.189875, 0.660195, 0.577046), "pos": Vector3(0.234309, -0.050567, 0.027831), "scale": Vector3(1.248271, 1.242866, 1.242863)},
	"DEF-breast.R": {"rot": Quaternion(0.448417, 0.19089, 0.661209, 0.570338), "pos": Vector3(0.087597, 0.137326, 0.098743), "scale": Vector3(1.248261, 1.242867, 1.242874)},
	"DEF-brow.B.L": {"rot": Quaternion(0.425116, 0.668813, -0.512796, -0.33016), "pos": Vector3(0.231801, -0.013655, -0.226424), "scale": Vector3(1.118344, 1.118317, 1.118343)},
	"DEF-brow.B.L.001": {"rot": Quaternion(-0.252535, 0.019404, -0.004419, 0.967383), "pos": Vector3(0.0, 0.0, -0.02748), "scale": Vector3(0.999988, 1.000017, 0.999994)},
	"DEF-brow.B.L.002": {"rot": Quaternion(-0.300923, 0.060687, -0.009348, 0.95167), "pos": Vector3(6e-06, 7.2e-05, -0.026436), "scale": Vector3(1.000009, 0.999977, 1.000015)},
	"DEF-brow.B.L.003": {"rot": Quaternion(-0.208543, 0.071127, -0.004439, 0.975413), "pos": Vector3(-1e-06, -5.8e-05, -0.015652), "scale": Vector3(0.99999, 1.000018, 0.999991)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.388223, 0.755573, 0.486335, -0.204623), "pos": Vector3(0.280158, -0.002138, -0.160632), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-brow.B.R": {"rot": Quaternion(0.224527, -0.279966, -0.424538, 0.831249), "pos": Vector3(0.276768, 0.041082, -0.023755), "scale": Vector3(1.118338, 1.118329, 1.118338)},
	"DEF-brow.B.R.001": {"rot": Quaternion(-0.252542, -0.019418, 0.004422, 0.967381), "pos": Vector3(1e-06, 0.0, -0.027479), "scale": Vector3(1.0, 0.999999, 1.000001)},
	"DEF-brow.B.R.002": {"rot": Quaternion(-0.300909, -0.060665, 0.009343, 0.951675), "pos": Vector3(-7e-06, 7.2e-05, -0.026437), "scale": Vector3(0.999999, 0.999995, 1.000005)},
	"DEF-brow.B.R.003": {"rot": Quaternion(-0.208554, -0.071141, 0.004441, 0.97541), "pos": Vector3(1e-06, -5.9e-05, -0.015652), "scale": Vector3(1.000002, 0.999991, 1.000007)},
	"DEF-brow.B.R.004": {"rot": Quaternion(-0.733046, -0.133886, -0.212449, 0.632127), "pos": Vector3(0.293636, 0.014268, -0.099887), "scale": Vector3(1.118334, 1.118336, 1.118334)},
	"DEF-brow.T.L": {"rot": Quaternion(0.506834, 0.188664, -0.451255, 0.709855), "pos": Vector3(0.208675, -0.040331, -0.217311), "scale": Vector3(1.118335, 1.118333, 1.118336)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.826957, -0.265632, -0.482217, 0.114225), "pos": Vector3(0.221027, 0.017644, -0.244352), "scale": Vector3(1.118335, 1.118334, 1.118335)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.230462, 0.250762, -0.001449, 0.940215), "pos": Vector3(0.0, 0.0, -0.070109), "scale": Vector3(1.000001, 0.999998, 1.000001)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.87971, -0.356671, -0.028151, -0.313215), "pos": Vector3(0.302208, 0.005886, -0.165366), "scale": Vector3(1.118335, 1.118336, 1.118335)},
	"DEF-brow.T.R": {"rot": Quaternion(-0.271727, -0.5804, 0.753943, -0.144466), "pos": Vector3(0.254917, 0.015955, -0.008899), "scale": Vector3(1.118335, 1.118333, 1.118336)},
	"DEF-brow.T.R.001": {"rot": Quaternion(-0.349728, 0.158641, 0.910768, 0.151739), "pos": Vector3(0.270687, 0.078092, -0.020535), "scale": Vector3(1.118334, 1.118335, 1.118334)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.230462, -0.250761, 0.001449, 0.940215), "pos": Vector3(0.0, 0.0, -0.070109), "scale": Vector3(1.000001, 0.999997, 1.000002)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.066748, 0.594662, 0.756485, 0.263916), "pos": Vector3(0.314766, 0.021172, -0.108767), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-cheek.B.L": {"rot": Quaternion(-0.063817, 0.369573, -0.283587, 0.882565), "pos": Vector3(0.253861, -0.11357, -0.124562), "scale": Vector3(1.118334, 1.118336, 1.118334)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.666128, 0.080984, -1e-06, 0.741428), "pos": Vector3(0.0, 0.0, -0.087449), "scale": Vector3(1.000001, 1.000001, 0.999998)},
	"DEF-cheek.B.R": {"rot": Quaternion(0.186849, 0.926817, -0.224164, 0.236322), "pos": Vector3(0.267282, -0.097232, -0.064068), "scale": Vector3(1.118335, 1.118335, 1.118334)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.666128, -0.080984, 1e-06, 0.741428), "pos": Vector3(0.0, 0.0, -0.08745), "scale": Vector3(1.000001, 0.999999, 1.000001)},
	"DEF-cheek.T.L": {"rot": Quaternion(-0.286971, 0.822339, 0.477498, -0.115766), "pos": Vector3(0.208675, -0.040331, -0.217311), "scale": Vector3(1.118334, 1.118336, 1.118335)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.371601, 0.522112, 0.0, 0.767667), "pos": Vector3(0.0, 0.0, -0.059447), "scale": Vector3(1.0, 1.0, 1.0)},
	"DEF-cheek.T.R": {"rot": Quaternion(-0.600305, 0.136119, 0.400427, 0.678796), "pos": Vector3(0.254917, 0.015955, -0.008899), "scale": Vector3(1.118333, 1.118337, 1.118334)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.3716, -0.522109, 0.0, 0.767669), "pos": Vector3(-0.0, 0.0, -0.059446), "scale": Vector3(0.999998, 1.000002, 0.999999)},
	"DEF-chin": {"rot": Quaternion(-0.000956, -0.738649, -0.243154, 0.628707), "pos": Vector3(0.223386, 0.075465, 0.196829), "scale": Vector3(1.118327, 1.11835, 1.118327)},
	"DEF-chin.001": {"rot": Quaternion(-0.505838, 2e-06, -1e-06, 0.862629), "pos": Vector3(0.0, -0.0, -0.019098), "scale": Vector3(1.000012, 0.999992, 0.999996)},
	"DEF-chin.L": {"rot": Quaternion(-0.526526, 0.288906, -0.0, 0.799565), "pos": Vector3(-0.0, -0.0, -0.07143), "scale": Vector3(0.999998, 1.000002, 0.999999)},
	"DEF-chin.R": {"rot": Quaternion(-0.526525, -0.288907, 0.0, 0.799565), "pos": Vector3(-0.0, 0.0, -0.07143), "scale": Vector3(1.0, 1.0, 0.999999)},
	"DEF-ear.L": {"rot": Quaternion(0.337347, 0.373116, -0.665222, 0.55178), "pos": Vector3(-0.014563, -0.051261, -0.248258), "scale": Vector3(1.118334, 1.118335, 1.118335)},
	"DEF-ear.L.001": {"rot": Quaternion(-0.028221, 0.511306, -0.505511, 0.694427), "pos": Vector3(-0.01299, -0.014384, -0.269227), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-ear.L.002": {"rot": Quaternion(-0.6287, 0.489965, 0.00341, 0.60387), "pos": Vector3(-0.033123, -0.001362, -0.282189), "scale": Vector3(1.118336, 1.118332, 1.118336)},
	"DEF-ear.L.003": {"rot": Quaternion(-0.517759, -0.192018, 1e-06, 0.833699), "pos": Vector3(0.0, -0.0, -0.034504), "scale": Vector3(1.0, 0.999997, 1.000003)},
	"DEF-ear.L.004": {"rot": Quaternion(0.768912, -0.030361, -0.635063, 0.067437), "pos": Vector3(-0.040246, -0.052966, -0.253084), "scale": Vector3(1.118333, 1.118337, 1.118333)},
	"DEF-ear.R": {"rot": Quaternion(-0.550205, -0.373027, 0.665776, -0.338921), "pos": Vector3(0.284433, -0.026785, 0.033507), "scale": Vector3(1.118334, 1.118335, 1.118335)},
	"DEF-ear.R.001": {"rot": Quaternion(0.470249, 0.659552, -0.358466, 0.464068), "pos": Vector3(0.3048, 0.010133, 0.028572), "scale": Vector3(1.118336, 1.118333, 1.118336)},
	"DEF-ear.R.002": {"rot": Quaternion(0.11476, 0.825101, 0.330053, 0.443963), "pos": Vector3(0.297304, 0.034918, 0.037084), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-ear.R.003": {"rot": Quaternion(-0.51776, 0.192015, 1e-06, 0.833699), "pos": Vector3(-0.0, 0.0, -0.034506), "scale": Vector3(0.999999, 1.000003, 0.999999)},
	"DEF-ear.R.004": {"rot": Quaternion(-0.445771, 0.2657, 0.85453, 0.021683), "pos": Vector3(0.264783, -0.014387, 0.04559), "scale": Vector3(1.118335, 1.118334, 1.118335)},
	"DEF-eye.L": {"rot": Quaternion(0.444393, 0.369791, 0.684092, 0.444734), "pos": Vector3(-0.154943, -0.259183, -0.0514), "scale": Vector3(1.118335, 1.118335, 1.118334)},
	"DEF-eye.R": {"rot": Quaternion(0.446358, 0.369801, 0.684081, 0.442769), "pos": Vector3(-0.284499, -0.147998, -0.017196), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.0, -0.0, -0.0, 1.0), "pos": Vector3(-0.0, -0.0, -0.04479), "scale": Vector3(1.0, 1.0, 1.0)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.0, -0.0, 0.0, 1.0), "pos": Vector3(-0.0, -0.0, -0.04479), "scale": Vector3(1.0, 1.0, 1.0)},
	"DEF-eye_master.L": {"rot": Quaternion(0.445375, 0.388312, 0.67375, 0.443751), "pos": Vector3(-0.153237, -0.261498, -0.044299), "scale": Vector3(1.118334, 1.118335, 1.118335)},
	"DEF-eye_master.R": {"rot": Quaternion(0.445375, 0.388312, 0.67375, 0.443751), "pos": Vector3(-0.285464, -0.146545, -0.013179), "scale": Vector3(1.118335, 1.118335, 1.118334)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.125337, -0.026811, -0.042045, 0.99086), "pos": Vector3(-0.00931, 0.068554, -0.005065), "scale": Vector3(0.98057, 0.997311, 1.023226)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.115751, 0.022798, 0.043964, 0.992043), "pos": Vector3(0.002404, 0.067423, -0.012433), "scale": Vector3(0.979231, 0.974635, 1.046012)},
	"DEF-f_index.02.L": {"rot": Quaternion(-0.096935, -0.014452, -0.004239, 0.995177), "pos": Vector3(0.0, 0.0, -0.061457), "scale": Vector3(1.002788, 1.003839, 0.993407)},
	"DEF-f_index.02.R": {"rot": Quaternion(-0.096935, 0.014452, 0.004239, 0.995177), "pos": Vector3(-0.0, -0.0, -0.060119), "scale": Vector3(0.997367, 1.028305, 0.97384)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.023879, 0.00867, -0.00765, 0.999648), "pos": Vector3(4.2e-05, -0.000166, -0.034238), "scale": Vector3(0.992957, 1.001372, 1.005631)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.023879, -0.00867, 0.00765, 0.999648), "pos": Vector3(-6.6e-05, -0.000448, -0.034226), "scale": Vector3(0.99491, 0.994273, 1.010785)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.062554, -0.083293, 0.060901, 0.992694), "pos": Vector3(-0.010782, 0.067797, -0.001601), "scale": Vector3(1.015487, 1.001339, 0.984502)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.053378, 0.079232, -0.059136, 0.993668), "pos": Vector3(0.003183, 0.069165, -0.00893), "scale": Vector3(1.022658, 0.980525, 0.997843)},
	"DEF-f_middle.02.L": {"rot": Quaternion(-0.079889, -0.021879, -0.030417, 0.996099), "pos": Vector3(0.0, -2e-06, -0.076066), "scale": Vector3(0.994668, 0.996365, 1.008942)},
	"DEF-f_middle.02.R": {"rot": Quaternion(-0.079889, 0.021879, 0.030417, 0.996099), "pos": Vector3(0.0, 0.0, -0.075049), "scale": Vector3(0.985518, 1.023263, 0.990836)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.014138, 0.004431, 0.027014, 0.999525), "pos": Vector3(-4.3e-05, 8.3e-05, -0.031577), "scale": Vector3(1.010025, 1.00108, 0.988786)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.014138, -0.004431, -0.027014, 0.999525), "pos": Vector3(2.5e-05, -8.8e-05, -0.031753), "scale": Vector3(1.015072, 0.996604, 0.988151)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.03338, -0.074615, 0.152929, 0.984851), "pos": Vector3(-0.00771, 0.060541, 0.005824), "scale": Vector3(1.043687, 0.983119, 0.973311)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.023706, 0.072647, -0.150338, 0.985677), "pos": Vector3(0.002185, 0.06551, -0.000535), "scale": Vector3(1.040098, 0.970492, 0.989592)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(-0.088952, 0.043307, 0.03888, 0.994334), "pos": Vector3(-0.0, 0.0, -0.056922), "scale": Vector3(1.004329, 1.015098, 0.980467)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(-0.088953, -0.043307, -0.03888, 0.994334), "pos": Vector3(-0.0, -0.0, -0.055986), "scale": Vector3(1.01829, 1.031147, 0.948717)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.00543, 0.015008, 0.034085, 0.999291), "pos": Vector3(0.000136, 3.3e-05, -0.025719), "scale": Vector3(1.00949, 1.00609, 0.984248)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.005431, -0.015009, -0.034085, 0.999291), "pos": Vector3(-8.7e-05, -9.2e-05, -0.026171), "scale": Vector3(1.01782, 1.001762, 0.980346)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.041449, -0.019698, 0.122721, 0.99138), "pos": Vector3(-0.009434, 0.063992, 0.003225), "scale": Vector3(1.021934, 0.995905, 0.983343)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.031843, 0.016592, -0.121183, 0.991981), "pos": Vector3(0.003354, 0.067412, -0.004346), "scale": Vector3(1.025474, 0.978378, 0.997059)},
	"DEF-f_ring.02.L": {"rot": Quaternion(-0.089104, 0.006571, 0.001784, 0.995999), "pos": Vector3(-0.0, -0.0, -0.076559), "scale": Vector3(0.999105, 1.006488, 0.994429)},
	"DEF-f_ring.02.R": {"rot": Quaternion(-0.089104, -0.006571, -0.001784, 0.995999), "pos": Vector3(2e-06, 0.0, -0.075506), "scale": Vector3(1.000769, 1.029309, 0.969056)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.015288, 0.005857, 0.063911, 0.997821), "pos": Vector3(1.5e-05, 6.6e-05, -0.030341), "scale": Vector3(1.02542, 1.002286, 0.971563)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.015289, -0.005857, -0.06391, 0.997821), "pos": Vector3(-1.2e-05, -9.7e-05, -0.030738), "scale": Vector3(1.035998, 0.996933, 0.965925)},
	"DEF-foot.L": {"rot": Quaternion(-0.148073, -0.020211, -0.272420, 0.950502), "pos": Vector3(-0.002985, 0.014671, -0.168918), "scale": Vector3(0.870559, 1.217940, 1.041672)},
	"DEF-foot.R": {"rot": Quaternion(-0.219901, -0.018813, 0.303323, 0.926976), "pos": Vector3(0.000923, -0.017469, -0.186594), "scale": Vector3(0.869380, 1.181219, 1.075693)},
	"DEF-forearm.L": {"rot": Quaternion(0.011423, 0.000948, 0.003087, 0.99993), "pos": Vector3(-0.005865, 0.028944, -0.200705), "scale": Vector3(1.006958, 1.053263, 0.985805)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.032274, 0.029604, -0.104806, 0.993528), "pos": Vector3(-0.005839, 0.024327, -0.176839), "scale": Vector3(1.060683, 1.060683, 1.060683)},
	"DEF-forearm.R": {"rot": Quaternion(-0.014038, -0.019354, 0.002739, 0.99971), "pos": Vector3(-0.000441, 0.049291, -0.228963), "scale": Vector3(0.965499, 1.108636, 0.982843)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.046042, 0.013234, 0.148755, 0.987713), "pos": Vector3(-0.007079, 0.048542, -0.203475), "scale": Vector3(1.168911, 1.025491, 1.087854)},
	"DEF-forehead.L": {"rot": Quaternion(-0.795943, 0.149648, -0.018185, 0.586302), "pos": Vector3(0.312179, 0.051149, -0.180578), "scale": Vector3(1.118334, 1.118335, 1.118335)},
	"DEF-forehead.L.001": {"rot": Quaternion(-0.795503, 0.20384, 0.097653, 0.562217), "pos": Vector3(0.291098, 0.047556, -0.217591), "scale": Vector3(1.118329, 1.118345, 1.11833)},
	"DEF-forehead.L.002": {"rot": Quaternion(-0.641335, 0.486192, 0.197648, 0.55968), "pos": Vector3(0.230922, 0.048622, -0.254407), "scale": Vector3(1.118336, 1.118333, 1.118335)},
	"DEF-forehead.R": {"rot": Quaternion(0.145724, 0.787737, 0.598081, 0.023102), "pos": Vector3(0.325045, 0.066809, -0.122597), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.022466, 0.776239, 0.62807, 0.049771), "pos": Vector3(0.320832, 0.08375, -0.083577), "scale": Vector3(1.118332, 1.118341, 1.118331)},
	"DEF-forehead.R.002": {"rot": Quaternion(-0.176205, 0.793678, 0.504126, 0.291349), "pos": Vector3(0.280381, 0.108824, -0.031494), "scale": Vector3(1.118335, 1.118333, 1.118336)},
	"DEF-hand.L": {"rot": Quaternion(-0.483929, 0.318425, -0.094952, 0.809569), "pos": Vector3(0.000828, 0.011569, -0.167984), "scale": Vector3(1.057203, 1.057203, 1.057203)},
	"DEF-hand.R": {"rot": Quaternion(-0.391118, -0.357462, 0.097475, 0.842465), "pos": Vector3(0.008635, 0.028233, -0.190325), "scale": Vector3(1.024285, 1.024285, 1.024285)},
	"DEF-jaw": {"rot": Quaternion(0.217786, -0.777102, 0.02895, 0.589783), "pos": Vector3(0.170993, 0.057969, 0.179289), "scale": Vector3(1.118334, 1.118336, 1.118334)},
	"DEF-jaw.L": {"rot": Quaternion(0.461987, -0.509177, 0.616136, 0.384295), "pos": Vector3(0.148068, -0.105327, 0.24791), "scale": Vector3(1.118334, 1.118335, 1.118334)},
	"DEF-jaw.L.001": {"rot": Quaternion(-0.298708, 0.157656, 0.0, 0.941232), "pos": Vector3(1e-06, -0.0, -0.056389), "scale": Vector3(1.000001, 1.0, 1.0)},
	"DEF-jaw.R": {"rot": Quaternion(0.630742, -0.604353, 0.4414, 0.205153), "pos": Vector3(0.19761, -0.033343, 0.028114), "scale": Vector3(1.118334, 1.118335, 1.118335)},
	"DEF-jaw.R.001": {"rot": Quaternion(-0.298707, -0.157656, 0.0, 0.941232), "pos": Vector3(0.0, -0.0, -0.056389), "scale": Vector3(1.000001, 1.0, 1.0)},
	"DEF-jaw_master": {"rot": Quaternion(-0.443752, 0.694346, -0.350155, -0.445375), "pos": Vector3(0.172839, -0.069335, 0.138012), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-lid.B.L": {"rot": Quaternion(-0.095692, -0.392386, -0.759261, 0.510292), "pos": Vector3(-0.210072, -0.239709, -0.06256), "scale": Vector3(1.118329, 1.118346, 1.118329)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.097315, -0.126347, 0.016502, 0.987063), "pos": Vector3(0.0, 0.0, -0.012769), "scale": Vector3(1.00001, 0.999981, 1.00001)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.224906, -0.149032, 0.023276, 0.962634), "pos": Vector3(-4e-06, -3e-06, -0.017006), "scale": Vector3(0.999993, 1.000012, 0.999995)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.022901, -0.315846, 0.014421, 0.948424), "pos": Vector3(-6e-06, -5e-06, -0.019472), "scale": Vector3(0.999998, 1.000004, 0.999998)},
	"DEF-lid.B.R": {"rot": Quaternion(0.544309, 0.30289, -0.298159, 0.723247), "pos": Vector3(-0.330652, -0.177242, -0.045649), "scale": Vector3(1.118321, 1.118362, 1.118322)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.097317, 0.126356, -0.016501, 0.987062), "pos": Vector3(0.0, 0.0, -0.012769), "scale": Vector3(1.000012, 0.999978, 1.000011)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.224904, 0.149022, -0.023278, 0.962636), "pos": Vector3(4e-06, -3e-06, -0.017006), "scale": Vector3(0.999995, 1.000008, 0.999997)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.022904, 0.315849, -0.014423, 0.948423), "pos": Vector3(6e-06, -5e-06, -0.019471), "scale": Vector3(0.999991, 1.000015, 0.999995)},
	"DEF-lid.T.L": {"rot": Quaternion(0.415239, 0.837293, 0.054939, 0.351425), "pos": Vector3(-0.189551, -0.29897, -0.067802), "scale": Vector3(1.118335, 1.118334, 1.118335)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.145796, -0.342171, -0.031558, 0.927721), "pos": Vector3(0.0, -0.0, -0.013863), "scale": Vector3(1.000002, 0.999998, 1.000001)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.158581, -0.15923, -0.029369, 0.973979), "pos": Vector3(-3e-06, -6e-06, -0.022199), "scale": Vector3(0.999994, 1.000009, 0.999995)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.243892, -0.303707, 0.002837, 0.921016), "pos": Vector3(1.7e-05, 6e-06, -0.014873), "scale": Vector3(1.000005, 0.999992, 1.000005)},
	"DEF-lid.T.R": {"rot": Quaternion(0.717335, 0.477493, 0.449309, -0.235694), "pos": Vector3(-0.335923, -0.120275, -0.019426), "scale": Vector3(1.118329, 1.118346, 1.118329)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.1458, 0.342144, 0.031552, 0.927731), "pos": Vector3(-0.0, 0.0, -0.013863), "scale": Vector3(0.999999, 0.999996, 1.000005)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.158576, 0.15925, 0.029373, 0.973977), "pos": Vector3(4e-06, -6e-06, -0.022198), "scale": Vector3(0.999997, 1.000004, 0.999998)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.243892, 0.303699, -0.00284, 0.921019), "pos": Vector3(-1.8e-05, 6e-06, -0.014873), "scale": Vector3(0.999991, 1.000015, 0.999995)},
	"DEF-lip.B.L": {"rot": Quaternion(0.917452, 0.194388, 0.252392, -0.238315), "pos": Vector3(0.270653, 0.029547, 0.192444), "scale": Vector3(1.118337, 1.118329, 1.118338)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.087955, 0.163549, -0.029602, 0.982161), "pos": Vector3(0.0, 0.0, -0.015819), "scale": Vector3(0.999998, 1.000005, 0.999997)},
	"DEF-lip.B.R": {"rot": Quaternion(-0.016789, -0.017059, 0.977935, -0.207532), "pos": Vector3(0.270653, 0.029547, 0.192444), "scale": Vector3(1.118337, 1.118331, 1.118337)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.087984, -0.163567, 0.029605, 0.982155), "pos": Vector3(0.0, 0.0, -0.01582), "scale": Vector3(0.999997, 1.000006, 0.999997)},
	"DEF-lip.T.L": {"rot": Quaternion(0.940139, 0.063944, 0.32021, -0.097548), "pos": Vector3(0.283319, 0.013959, 0.190193), "scale": Vector3(1.118334, 1.118336, 1.118334)},
	"DEF-lip.T.L.001": {"rot": Quaternion(-0.002938, 0.196995, 0.082346, 0.976936), "pos": Vector3(0.0, 0.0, -0.016958), "scale": Vector3(1.0, 1.0, 1.000001)},
	"DEF-lip.T.R": {"rot": Quaternion(0.081182, -0.18208, 0.970382, -0.136438), "pos": Vector3(0.283319, 0.013959, 0.190193), "scale": Vector3(1.118336, 1.118333, 1.118336)},
	"DEF-lip.T.R.001": {"rot": Quaternion(-0.002932, -0.196999, -0.082344, 0.976935), "pos": Vector3(-0.0, -0.0, -0.016957), "scale": Vector3(0.999999, 1.000003, 0.999998)},
	"DEF-nose": {"rot": Quaternion(-0.525149, 0.582135, 0.5156, 0.345678), "pos": Vector3(0.293145, -0.02388, -0.123558), "scale": Vector3(1.118329, 1.118347, 1.118329)},
	"DEF-nose.001": {"rot": Quaternion(-0.148102, -2e-06, -0.0, 0.988972), "pos": Vector3(0.0, 0.0, -0.022439), "scale": Vector3(1.000008, 0.999985, 1.000007)},
	"DEF-nose.002": {"rot": Quaternion(0.394024, -0.165852, -0.606437, 0.670427), "pos": Vector3(-0.310619, -0.271964, -0.049927), "scale": Vector3(1.118345, 1.118316, 1.118344)},
	"DEF-nose.003": {"rot": Quaternion(0.262783, -4e-06, -1e-06, 0.964855), "pos": Vector3(0.0, 0.0, -0.015924), "scale": Vector3(0.999991, 1.000009, 0.999999)},
	"DEF-nose.004": {"rot": Quaternion(-0.471231, 0.648947, 0.428477, 0.416192), "pos": Vector3(0.285039, -0.091911, -0.103387), "scale": Vector3(1.11834, 1.118323, 1.11834)},
	"DEF-nose.L": {"rot": Quaternion(-0.023847, 0.036645, 0.17683, 0.98327), "pos": Vector3(-0.0, 0.0, -0.046862), "scale": Vector3(1.0, 0.999999, 0.999999)},
	"DEF-nose.L.001": {"rot": Quaternion(0.727132, 0.335017, 0.473043, 0.367796), "pos": Vector3(-0.273265, -0.280676, -0.061197), "scale": Vector3(1.118336, 1.118332, 1.118336)},
	"DEF-nose.R": {"rot": Quaternion(-0.023849, -0.036646, -0.176831, 0.98327), "pos": Vector3(-0.0, 0.0, -0.046863), "scale": Vector3(1.0, 0.999999, 1.0)},
	"DEF-nose.R.001": {"rot": Quaternion(0.284774, 0.662491, 0.632015, 0.283841), "pos": Vector3(-0.281194, -0.244949, -0.051525), "scale": Vector3(1.118336, 1.118331, 1.118337)},
	"DEF-palm.01.L": {"rot": Quaternion(-0.002666, -0.015073, -0.000701, 0.999883), "pos": Vector3(-0.002127, 0.001671, -0.002282), "scale": Vector3(0.956869, 1.031684, 1.011518)},
	"DEF-palm.01.R": {"rot": Quaternion(-0.01025, 0.009293, 0.000542, 0.999904), "pos": Vector3(0.000432, 0.000869, -0.004401), "scale": Vector3(0.967826, 1.02769, 1.005045)},
	"DEF-palm.02.L": {"rot": Quaternion(-0.0001, -0.014102, 0.003338, 0.999895), "pos": Vector3(-0.003207, -0.000331, -0.000679), "scale": Vector3(1.002703, 0.982975, 1.01562)},
	"DEF-palm.02.R": {"rot": Quaternion(-0.009456, 0.011352, -0.00084, 0.99989), "pos": Vector3(0.001381, 0.000108, -0.00265), "scale": Vector3(0.985244, 0.994604, 1.021276)},
	"DEF-palm.03.L": {"rot": Quaternion(0.002647, -0.011259, 0.005913, 0.999916), "pos": Vector3(-0.002959, -0.001932, 0.001547), "scale": Vector3(1.058587, 0.952424, 0.987635)},
	"DEF-palm.03.R": {"rot": Quaternion(-0.007315, 0.009459, -0.002735, 0.999925), "pos": Vector3(0.001724, -0.000469, -0.000349), "scale": Vector3(1.031317, 0.97765, 0.991734)},
	"DEF-palm.04.L": {"rot": Quaternion(0.004378, -0.011355, 0.006717, 0.999903), "pos": Vector3(-0.002397, -0.003043, 0.003246), "scale": Vector3(1.054476, 0.934895, 1.008558)},
	"DEF-palm.04.R": {"rot": Quaternion(-0.006256, 0.012732, -0.002533, 0.999896), "pos": Vector3(0.00162, -0.000741, 0.00175), "scale": Vector3(1.003845, 0.970557, 1.026287)},
	"DEF-pelvis.L": {"rot": Quaternion(0.590879, 0.740644, -0.173647, 0.268618), "pos": Vector3(-0.101465, 0.032599, -0.141754), "scale": Vector3(1.034, 1.034, 1.034)},
	"DEF-pelvis.R": {"rot": Quaternion(0.411811, 0.734717, -0.300299, 0.447686), "pos": Vector3(-0.158345, -0.076924, -0.021478), "scale": Vector3(1.034, 1.034, 1.034)},
	"DEF-shin.L": {"rot": Quaternion(0.463031, 0.081210, 0.220823, 0.854544), "pos": Vector3(-0.000000, 0.000000, -0.260160), "scale": Vector3(1.116382, 0.763717, 1.270778)},
	"DEF-shin.L.001": {"rot": Quaternion(-0.033128, -0.006153, -0.265113, 0.963628), "pos": Vector3(0.003975, 0.002705, -0.170231), "scale": Vector3(0.996681, 0.999702, 1.004271)},
	"DEF-shin.R": {"rot": Quaternion(0.592508, -0.049611, -0.082324, 0.799810), "pos": Vector3(-0.000000, -0.000000, -0.266305), "scale": Vector3(1.218456, 0.827864, 1.076053)},
	"DEF-shin.R.001": {"rot": Quaternion(-0.014086, 0.003119, 0.277758, 0.960543), "pos": Vector3(0.010443, -0.019623, -0.185448), "scale": Vector3(1.004262, 0.999567, 0.99658)},
	"DEF-shoulder.L": {"rot": Quaternion(0.297442, 0.501902, 0.373269, 0.721313), "pos": Vector3(-0.04039, -0.072431, 0.020264), "scale": Vector3(1.149139, 1.154132, 1.149141)},
	"DEF-shoulder.R": {"rot": Quaternion(0.721313, 0.373269, 0.501902, 0.297442), "pos": Vector3(-0.011046, 0.032773, 0.037242), "scale": Vector3(1.149139, 1.154132, 1.149141)},
	"DEF-spine": {"rot": Quaternion(0.612838, 0.711604, 0.331634, -0.089826), "pos": Vector3(0.153267, 0.040802, 0.83702), "scale": Vector3(1.034, 1.034, 1.034)},
	"DEF-spine.001": {"rot": Quaternion(-0.160496, -0.227006, 0.051074, 0.959219), "pos": Vector3(0.0, 0.0, -0.17846), "scale": Vector3(0.874188, 1.308548, 0.874189)},
	"DEF-spine.002": {"rot": Quaternion(0.156442, -0.25166, -0.034026, 0.954482), "pos": Vector3(0.0, 1e-06, -0.239421), "scale": Vector3(1.020265, 1.045077, 1.019361)},
	"DEF-spine.003": {"rot": Quaternion(0.226669, -0.040226, -0.073728, 0.970344), "pos": Vector3(-0.01301, -0.027499, -0.214707), "scale": Vector3(1.250563, 0.874267, 1.205554)},
	"DEF-spine.004": {"rot": Quaternion(0.320478, 0.008969, -0.037423, 0.946474), "pos": Vector3(0.013153, -0.01593, -0.10654), "scale": Vector3(0.878883, 1.032376, 0.784266)},
	"DEF-spine.005": {"rot": Quaternion(-0.006919, 0.001831, -0.106849, 0.99425), "pos": Vector3(0.008568, 0.006441, -0.095057), "scale": Vector3(1.00402, 0.991991, 1.004114)},
	"DEF-spine.006": {"rot": Quaternion(-0.251464, -0.07146, -0.072368, 0.962508), "pos": Vector3(0.009169, 0.004329, -0.101133), "scale": Vector3(1.026063, 0.993887, 0.981805)},
	"DEF-teeth.B": {"rot": Quaternion(0.443752, 0.67375, 0.388312, 0.445375), "pos": Vector3(0.260407, 0.243426, -0.05603), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-teeth.T": {"rot": Quaternion(0.443751, 0.67375, 0.388312, 0.445375), "pos": Vector3(0.273127, 0.257978, -0.056633), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"DEF-temple.L": {"rot": Quaternion(-0.4586, 0.726009, 0.306945, 0.410343), "pos": Vector3(0.169635, 0.017718, -0.245231), "scale": Vector3(1.118335, 1.118333, 1.118335)},
	"DEF-temple.R": {"rot": Quaternion(-0.378796, 0.656346, 0.39259, 0.521148), "pos": Vector3(0.224143, 0.084066, 0.000439), "scale": Vector3(1.118336, 1.118332, 1.118335)},
	"DEF-thigh.L": {"rot": Quaternion(0.996247, 0.010366, 0.083514, -0.020229), "pos": Vector3(0.087911, 0.021691, -0.083681), "scale": Vector3(1.046255, 0.988046, 1.046255)},
	"DEF-thigh.L.001": {"rot": Quaternion(-0.0, -0.0, 0.24084, 0.970565), "pos": Vector3(-0.0, 1e-06, -0.26016), "scale": Vector3(1.0, 1.0, 1.0)},
	"DEF-thigh.R": {"rot": Quaternion(0.785732, 0.258037, 0.541336, 0.151647), "pos": Vector3(-0.087911, 0.021691, -0.083681), "scale": Vector3(0.954258, 1.187737, 0.954259)},
	"DEF-thigh.R.001": {"rot": Quaternion(-0.0, 0.0, -0.090302, 0.995914), "pos": Vector3(-0.0, -0.0, -0.266306), "scale": Vector3(1.0, 1.0, 1.0)},
	"DEF-thumb.01.L": {"rot": Quaternion(-0.067345, 0.697102, 0.168118, 0.693722), "pos": Vector3(-0.000184, 0.000178, 0.011016), "scale": Vector3(1.036372, 1.065895, 0.890471)},
	"DEF-thumb.01.R": {"rot": Quaternion(-0.073964, -0.702676, -0.161844, 0.6889), "pos": Vector3(-0.00204, -0.001215, 0.008822), "scale": Vector3(1.049983, 1.001656, 0.94719)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.195795, -0.028816, -0.007834, 0.98019), "pos": Vector3(0.0, 0.0, -0.118753), "scale": Vector3(0.99865, 0.967565, 1.033277)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.195795, 0.028816, 0.007834, 0.98019), "pos": Vector3(-0.0, 0.0, -0.111642), "scale": Vector3(0.992536, 1.01322, 0.994383)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.057633, -0.019288, 0.019001, 0.997971), "pos": Vector3(-0.000288, -0.002592, -0.040622), "scale": Vector3(0.988984, 0.991331, 1.019444)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.057634, 0.019288, -0.019001, 0.997971), "pos": Vector3(0.000215, -0.000769, -0.040348), "scale": Vector3(0.9827, 1.004271, 1.012798)},
	"DEF-toe.L": {"rot": Quaternion(-0.012330, 0.994754, 0.101550, 0.000537), "pos": Vector3(-0.009929, 0.101187, 0.024887), "scale": Vector3(0.998322, 0.857659, 1.128919)},
	"DEF-toe.R": {"rot": Quaternion(0.007810, 0.995346, 0.096036, -0.001325), "pos": Vector3(0.006919, 0.101123, 0.024315), "scale": Vector3(0.999326, 0.848808, 1.133012)},
	"DEF-tongue": {"rot": Quaternion(0.579683, 0.062946, 0.775089, -0.243398), "pos": Vector3(0.249532, 0.023241, 0.185617), "scale": Vector3(1.118334, 1.118336, 1.118335)},
	"DEF-tongue.001": {"rot": Quaternion(-0.185163, 0.0, 0.0, 0.982708), "pos": Vector3(-0.0, -0.0, -0.020267), "scale": Vector3(1.000001, 0.999998, 1.0)},
	"DEF-tongue.002": {"rot": Quaternion(-0.360016, 0.0, -0.0, 0.932946), "pos": Vector3(-0.0, -0.0, -0.026915), "scale": Vector3(0.999996, 1.000008, 0.999996)},
	"DEF-upper_arm.L": {"rot": Quaternion(-0.189426, 0.940223, 0.082316, -0.27078), "pos": Vector3(0.181147, -0.016192, -0.306458), "scale": Vector3(0.972607, 0.972607, 0.972607)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.000773, 0.010625, 0.007464, 0.999915), "pos": Vector3(-0.010562, 0.029133, -0.200486), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.26377, 0.962163, -0.032, -0.060372), "pos": Vector3(-0.166254, 0.01337, -0.306516), "scale": Vector3(0.972607, 0.972607, 0.972607)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(-0.065984, -0.022561, 0.004377, 0.997556), "pos": Vector3(0.009715, 0.018759, -0.233257), "scale": Vector3(1.000001, 1.000001, 1.000001)},
	"breast.L.002": {"rot": Quaternion(0.145278, 0.118489, -0.040451, 0.981437), "pos": Vector3(-0.001517, 5e-05, -0.051513), "scale": Vector3(0.999213, 1.000757, 1.00003)},
	"breast.L.004": {"rot": Quaternion(0.163892, 0.210246, 0.741041, 0.616274), "pos": Vector3(0.089367, -0.003221, -0.069309), "scale": Vector3(1.247363, 1.243776, 1.242864)},
	"breast.R.002": {"rot": Quaternion(0.14521, -0.118593, 0.040151, 0.981447), "pos": Vector3(0.001828, -0.000177, -0.051917), "scale": Vector3(0.99904, 1.00077, 1.000189)},
	"breast.R.004": {"rot": Quaternion(0.482183, -0.081679, 0.590445, 0.64203), "pos": Vector3(-0.05886, 0.184674, 0.003899), "scale": Vector3(1.246754, 1.244384, 1.242868)},
	"butt.l": {"rot": Quaternion(0.571233, -0.375073, 0.714971, -0.14775), "pos": Vector3(0.045675, 0.001249, 0.084678), "scale": Vector3(1.118335, 1.118335, 1.118335)},
	"butt.r": {"rot": Quaternion(0.908118, -0.077166, 0.319281, 0.259668), "pos": Vector3(0.249203, 0.134383, -0.053078), "scale": Vector3(1.118335, 1.118335, 1.118334)},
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
	"Bone": {"rot": Quaternion(-0.560119, 0.622640, -0.244407, 0.488724), "pos": Vector3(-0.016787, -0.012821, -0.012599), "scale": Vector3(1.320043, 1.248524, 1.125271)},
	"Bone.001": {"rot": Quaternion(0.088306, 0.000026, 0.000036, 0.996093), "pos": Vector3(0.008915, -0.005942, -0.147252), "scale": Vector3(1.148129, 1.148244, 1.312626)},
	"Bone.002": {"rot": Quaternion(0.117372, 0.000030, -0.000079, 0.993088), "pos": Vector3(0.006540, 0.007186, -0.130573), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"DEF-Bone": {"rot": Quaternion(-0.544452, 0.599100, -0.257845, 0.527415), "pos": Vector3(-0.016787, -0.012821, -0.012599), "scale": Vector3(1.338333, 1.272787, 1.090466)},
	"DEF-Bone.001": {"rot": Quaternion(0.106872, 0.032234, -0.002266, 0.993748), "pos": Vector3(0.001549, -0.006401, -0.138279), "scale": Vector3(1.184937, 1.180617, 1.234216)},
	"DEF-Bone.002": {"rot": Quaternion(0.074968, -0.004180, -0.004999, 0.997165), "pos": Vector3(0.001111, -0.003006, -0.135171), "scale": Vector3(0.955864, 0.949447, 1.103845)},
	"ORG-Bone": {"rot": Quaternion(-0.544452, 0.599100, -0.257845, 0.527415), "pos": Vector3(-0.016787, -0.012821, -0.012599), "scale": Vector3(1.338333, 1.272787, 1.090466)},
	"ORG-Bone.001": {"rot": Quaternion(0.106872, 0.032234, -0.002266, 0.993748), "pos": Vector3(0.001549, -0.006401, -0.138279), "scale": Vector3(1.184937, 1.180617, 1.234215)},
	"ORG-Bone.002": {"rot": Quaternion(0.074968, -0.004180, -0.004999, 0.997165), "pos": Vector3(0.001111, -0.003006, -0.135171), "scale": Vector3(0.955864, 0.949447, 1.103845)},
	"balls.bone": {"rot": Quaternion(0.998003, -0.001969, -0.000414, -0.063127), "pos": Vector3(0.000080, -0.065413, -0.007671), "scale": Vector3(1.000000, 1.000010, 1.000707)},
	"root": {"rot": Quaternion(0.244881, 0.230562, 0.535544, 0.774640), "pos": Vector3(0.381014, 2.130576, -0.034360), "scale": Vector3(1.616018, 1.499611, 1.499318)},
	"tweak_Bone": {"rot": Quaternion(-0.000000, 0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.001": {"rot": Quaternion(-0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(-0.000000, 0.000000, 0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.002": {"rot": Quaternion(-0.000000, -0.000000, 0.000000, 1.000000), "pos": Vector3(0.000000, 0.000000, -0.000000), "scale": Vector3(1.000000, 1.000000, 1.000000)},
	"tweak_Bone.003": {"rot": Quaternion(-0.000000, -0.000000, -0.000000, 1.000000), "pos": Vector3(0.000000, -0.000000, -0.138604), "scale": Vector3(1.000000, 1.000000, 1.000000)},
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
