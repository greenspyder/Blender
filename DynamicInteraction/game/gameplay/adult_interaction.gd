extends Node3D
## Visão em primeira pessoa com pênis controlável para cenas adultas.
##
## Como ligar os pontos:
## - Malha: atribua `model_scene` a uma cena cujo nó raiz fique na base e cresça
##   para -Z. Sem cena, a malha procedural abaixo é usada.
## - Bocas/seios/nádegas: as âncoras usam os ossos de `profile.bones`. A boca é
##   relativa a `head`, a vagina/ânus a `pelvis`, os seios a `chest` e as nádegas
##   a `pelvis`. Ajuste `ANCHORS` em metros por osso se o modelo mudar.
## - Reações faciais: canais de boca, sorriso, língua, olhar e rubor com apelidos
##   (Rose usa `mouth_open`/`smile`/`brow_up`; BUBUROSTO usa `Mouth_Open01`,
##   `Mouth_Pero01`, `Eye_WUp` e os `Wink` para piscar).
## - Seios/nádegas: formatos `chest_press` e `hip_press` da personagem.
## - A personagem continua sob o Active Body: só forças via `core.apply_grip`.
## - A barra de satisfação é própria; a mão visual reusa `procedural_hands`.
##
## Controle da peça: arrastar a haste mira; a mira é suavizada e limitada.
## A peça fica sempre engajada na posição escolhida.

signal satisfaction_full
signal ejaculated

const DefaultPieceScene=preload("res://assets/penis_burnice.glb")
## R5 (D3): consulta compartilhada de contato (ponto/segmento vs capsula /
## elipsoide, com dados por personagem). Geometria pura: nao move o corpo.
const ContactQuery=preload("res://gameplay/contact_query.gd")
const OpeningMorph=preload("res://gameplay/opening_morph.gd")
@export var model_scene:PackedScene=DefaultPieceScene

const REST_OFFSET:=Vector3(0.,-.048,-.52)
const REST_TILT:=18.
# Com posição oral ativa a peça sai do quadril: base abaixo da lente e eixo para
# cima, então o quadro mostra a haste entrando por baixo e só ao olhar para
# baixo o conjunto inteiro aparece. Fora dela vale o repouso da visão livre.
const REST_POSED:=Vector3(0.,-.15,-.16)
const TILT_POSED:=47.
# Comprimento do marcador e altura fixa do tip na estação oral. O tip fica
# sempre à mesma altura no quadro, então a ereção não passeia o glans pelo
# rosto; só o ângulo se ajusta ao comprimento.
# Medido na glande do penis_burnice.glb (ponta em -0,1405 m, haste até
# +0,058 m); a gotinha CUM vai 14 mm além da glande e não conta.
const TIP_LENGTH:=.141
const TIP_RISE:=.10
# Altura do tip no decote em chest_close (S25 round 4): fração de `leg`
# acima do ponto médio dos seios, ao longo do "up" do peito. Com 0,08
# (~0,068 m) o tip fica no decote alto (glande junto ao pescoço em fase
# alta, V11) e a lateral ao seio é ~0,085 m — dentro da barra de contato
# (0,108) e da do teste de apresentação (0,1125).
const CHEST_TIP_UP:=.08
const AIM_LIMIT:=Vector2(30.,30.)
const HIDE_UP:=.52
const ZONE_RADIUS:=.075
const ZONE_DEPTH:=.18
const RATE_BASE:=5.
const RATE_DEPTH:=26.
const DECAY:=7.
const AIM_EASE:=9.
const AIM_GAIN:=.30
const GRAB_EASE:=14.
const ERECTION_MIN:=.90
const ERECTION_MAX:=1.18
const ERECTION_RATE:=.55
const LEAN_EASE:=2.2
# Ritmo de sucção, respiração e climax. Tudo visual, sem escrita nos ossos.
const SUCK_BASE:=2.2
const SUCK_SPEED:=8.5
const BREATH_BASE:=1.30
const BREATH_HEAT:=2.10
const BREATH_TENSE:=1.60
const BREATH_EASE:=1.7
const FOLLOW_EASE:=2.8
const TRACK_GAIN:=.18
# Peso do eixo anatomico (`inward`) no approach vaginal da estacao de
# prone (R6): a sonda R6-1 media o eixo da peca a 35,6° do `inward` em
# prone (max 50,7°), tip 31,9 mm lateral a ancora em media — a estacao
# mirava atraves da cavidade, nao ao longo dela. Com 0,45 o angulo
# previsto era 36,2°; com 0,90 e 5,2° (lateral prevista 5,0 mm). A
# horizontal camera→alvo fica com 10% so como amarra visual; quando ela
# se opoe ao canal ja e removida. So prone: o peso global custou +1 no
# entry (ver `_place_attached`).
const APPROACH_INWARD_WEIGHT:=.90
# Peso de `inward` na cadeira (S25 round 4, defeito do dono: a peça
# estava a 76,5° da horizontal, vertical, fazendo clipping com o
# assento). Com 0,15 a haste fica ~10° acima da horizontal — a peça
# entra em reta pelo canal, por cima do assento — e a profundidade ao
# longo do `inward` no avanço máximo (~0,016 m) continua acima do
# VAGINAL_ENTRY (0,005), então o contato real e a satisfação se mantêm.
const CHAIR_INWARD_WEIGHT:=.15
# Introdução oral e inserção dinâmica por pose: a peça começa fora, alinhada
# ao volume alvo, e entra por arraste manual ou pela ação da personagem.
const ORAL_ENTRY:=.010
const VAGINAL_ENTRY:=.005
const VAGINAL_DEPTH_MAX:=.14
const ORAL_FEED_MAX:=.095
const ORAL_FEED_RATE:=.36
const ORAL_FEED_BACK:=.55
const ORAL_STROKE:=.012
const ORAL_STROKE_RATE:=2.1
const AUTO_INSERT_RATE:=.22
const AUTO_STROKE_AMP:=.016
const AUTO_STROKE_RATE:=3.2
const INSERT_PAST:=.068
const ORAL_GAPE_MIN:=.62
const ORAL_GAPE_SOFT:=.34
const CLIMAX_TIME:=2.4
const CUM_LIFE:=4.4
const SPURT_GAP:=.26
# Autonomia under-desk: iniciativa própria da personagem quando a posição
# está ativa e o jogador está parado. O gesto forte do jogador cala tudo.
const AUTO_NEAR:=.30
const AUTO_DELAY:=.45
const AUTO_HOLD_TIME:=2.1
const AUTO_LICK_GAP:=2.7
const AUTO_LICK_TIME:=.55
const AUTO_SPEED_CUT:=.18
const AUTO_EASE:=2.2
const AUTO_CUT_EASE:=4.5
const AUTO_HOLD_EASE:=1.1
const AUTO_HOLD_CUT:=3.2
const SALIVA_AMOUNT:=22
const JIGGLE_MAX:=.050
## Frequência amortecida do tecido mole. SIMILARITY §4.3 / §6.4: o balanço
## é ~1,75 Hz e o tecido segue o corpo com atraso e se acomoda. O zeta
## 0,25 põe o pico livre em 1,75 Hz (natural = 1,75 / sqrt(1-zeta²)).
## 10 mm de atraso enche o morph. Não escreve osso.
const SOFT_HZ:=1.75
const SOFT_ZETA:=0.25
const SOFT_LAG_FULL:=0.010

# Deslocamento local por tipo de âncora, já escalado por `core.leg`.
const ANCHORS:={
	"oral":Vector3(0.,-.045,-.085),
	"vaginal":Vector3(0.,.012,-.075),
	"breast_l":Vector3(-.095,-.005,-.115),
	"breast_r":Vector3(.095,-.005,-.115),
	"glute_l":Vector3(-.092,.020,.090),
	"glute_r":Vector3(.092,.020,.090),
}
const BUBUROSTO_ANCHORS:={
	"oral":Vector3(0.,-.045,-.085),
	# Origem do osso `vag` no repouso de `root_x`, (0, 0.094, 0), dividida por
	# `core.leg` 0.846. O valor anterior 0.315 seguia +Y do osso, que aponta
	# para o chão, e caía fora de Quadril.
	"vaginal":Vector3(0.,.111,0.),
	"breast_l":Vector3(-.060,-.006,.130),
	"breast_r":Vector3(.060,-.006,.130),
	# Ponto médio dos seios (S25 round 4): a zona genérica "breast" (e a
	# "chest" de _nearest_kind) caía no fallback da Rosé — ponto atrás do
	# peito (profundidade −0,21) — e o contato do peito nunca validava.
	"breast":Vector3(0.,-.006,.130),
	"glute_l":Vector3(-.112,.145,.173),
	"glute_r":Vector3(.112,.145,.173),
}
# Âncoras da Burnice medidas na própria malha dela (GLB/rest, R2): o
# introitus é o fundo da fenda em Y 1,03–1,08 (média de 5 verts, X=0) e
# os seios são os centróides dos mamilos; os glúteos são os centróides
# da região das nádegas. O mapeamento R_x(147°) da rodada 1 preservava
# os offsets métricos da BUBUROSTO, mas a perna da Burnice (0,972 m vs
# 0,846 m) e o referencial da pelve dela são outros: a vaginal mapeada
# caía 45–93 mm do introitus e a breast_l do fallback da Rosé ~17 cm
# atrás e ~19 cm abaixo do seio — a peça nunca alcançava a vagina.
const BURNICE_ANCHORS:={
	"vaginal":Vector3(0.,-.044,-.009),
	"breast_l":Vector3(-.080,.101,.105),
	"breast_r":Vector3(.080,.101,.105),
	"breast":Vector3(0.,.101,.105),
	"glute_l":Vector3(-.077,-.028,-.021),
	"glute_r":Vector3(.077,-.028,-.021),
}
const CHEST_MORPHS:=["chest_press","Breast fix","BreastsSize"]
const HIP_MORPHS:=["hip_press","Butt fix","GlutesSize"]
## R5 dent (P1 da S4/S5, tecnica): a profundidade da consulta alimenta os
## morphs de pressao da regiao. Cap re-medido na BUBUROSTO: o maior
## estiramento do portal e o do tip vaginal (37-16=21 mm); a haste estira
## 15 mm, o tip oral 19 mm. Dinamica estilo S4/S5: entrada rapida (25 mm/s),
## saida lenta (7 mm/s). So escreve morphs — a fisica e identica com o dent
## ligado ou desligado (G7). Nao ha morph localizado de dent na malha: os
## canais sao os de pressao existentes (VaginaOpen, boca, Breast/Butt fix).
const DENT_CAP:=0.021
const DENT_IN_RATE:=0.025
const DENT_OUT_RATE:=0.007
## Dent por lado dirigido pelas maos visuais (N5, PSD1).
## Entradas: game.hand_contacts() (arraste + second_grip + hip_contact +
## hand_points) e o arraste do jogador (touch_part/touch_pull).
## Ponto de consulta: o centro da palma renderizada (point + normal *
## (.02 + .018 * (1 - curl)), a mesma formula de procedural_hands.sync).
## Pressao: banda em |u| da palma ao elipsoide da regiao mais proxima
## (PSD1-P1.4b: prone |u| 0.50-0.97, chest re-mirado ~1.0, rear/oral >4).
## Shear (abrir): deslocamento lateral da palma em relacao ao centro da
## regiao, para fora da linha media; o arraste contribui com `opens`
## (touch_pull), que e o comando dinamico de abrir/fechar — a mao do
## arraste move-se com o osso, por isso a proximidade sozinha nao ve o
## arraste crescer.
const HAND_DENT_PRESS_LO:=0.90
const HAND_DENT_PRESS_HI:=1.40
const HAND_DENT_SHEAR_REF:=0.050
const HAND_DENT_BREAST_CAP:=0.015
const HAND_DENT_GLUTE_CAP:=0.030
const HAND_DENT_SHEAR_IN:=1.7
const HAND_DENT_SHEAR_OUT:=0.5
const HAND_DENT_REGIONS:=["breast_l","breast_r","glute_l","glute_r"]
const HAND_DENT_PRESS_MORPH:={"breast_l":"breast_press_l","breast_r":"breast_press_r","glute_l":"contact_left","glute_r":"contact_right"}
const HAND_DENT_SHEAR_MORPH:={"breast_l":"breast_shear_l","breast_r":"breast_shear_r","glute_l":"glute_shear_l","glute_r":"glute_shear_r"}
const HAND_DENT_ALL_MORPHS:=["contact_left","contact_right","breast_press_l","breast_press_r","breast_shear_l","breast_shear_r","breast_dent_l","breast_dent_r","glute_shear_l","glute_shear_r"]
# Primeiro apelido existente na malha vence. Cada personagem tem seu conjunto.
const FACE_GROUPS:={
	"mouth":["mouth_open","Mouth_Open01"],
	"smile":["smile","Mouth_Smile01"],
	"tongue":["Mouth_Pero01","Mouth_BigTongue01","Mouth_Pero02"],
	"eye_up":["Eye_WUp","eyes_up"],
	"brow":["brow_up","Brow_Up_L","Brow_Up_R"],
	"brow_tension":["Brow_Squeeze_L","Brow_Squeeze_R","Brow_Down_L","Brow_Down_R","brow_down","brow_frown"],
	"blush":["blush","Blush"],
}
const BLINK_GROUPS:={
	"blink_l":["blink_l","Eye_WinkA_L"],
	"blink_r":["blink_r","Eye_WinkA_R"],
}

var game
var camera:Camera3D
var core
var sk:Skeleton3D
var profile
var muscles
var root:Node
var satisfaction:=0.
var ejaculation:=0.
var contact:=""
var depth:=0.
var aim:=Vector2.ZERO
var aim_target:=Vector2.ZERO
## Extremos do eixo de entrada da peça, independentes do avanço corrente.
## A linha da forma F4 lê estes pontos (recuo total e avanço máximo).
var entry_retreat:=Vector3.ZERO
var entry_limit:=Vector3.ZERO
var last_tip:=Vector3.ZERO
var speed:=0.
var erection:=0.
var lean:=0.
# Tamanho da peça DEPRECIADO (integração Burnice, decisão do dono): o slider
# foi removido e a peça usa sempre o tamanho do modelo (penis_burnice.glb).
# A variável fica travada em 1,0 por compatibilidade; `set_piece_size`
# ignora o valor. Só escala visual; ossos e colisores não mudam.
var piece_size:=1.
var skin_material:StandardMaterial3D=null
# Movimento do tip e acompanhamento da cabeça no contato oral.
var tip_velocity:=Vector3.ZERO
var oral_follow:=0.
# R5: resolvedor da peca (consulta compartilhada). O tip anterior, a posicao
# corrente (o corte na troca de posicao reinicia a varredura) e a telemetria
# da consulta (G6: media em us por tick, lida pela suite permanente).
var _resolve_prev_tip:=Vector3.ZERO
var _resolve_ready:=false
var _resolve_position_id:=""
var contact_us_sum:=0
var contact_us_count:=0
var contact_resolve_us_max:=0
# Contador do resolvedor (diagnostico): ticks em que o clamp de
# deslocamento atuou.
var contact_resolve_clamped:=0
# R5 dent: alvos por tick (m, recomputados em _resolve_piece) e valores
# suavizados (m) por regiao ("oral","vaginal","breast","glute").
# dent_enabled desliga toda a entrada do dent — a consulta da peca e o
# driver da mao (D4: off = off em todo o dent); a saida continua e os
# morphs voltam a zero. G7: a fisica e identica com o dent ligado ou
# desligado — o dent so escreve morphs.
var dent_enabled:=true
var dent_targets:Dictionary={}
var dent_values:Dictionary={}
## Dent por lado dirigido pelas maos (N5): alvos/valores por regiao.
## Pressao em mm (cap por regiao em HAND_DENT_*_CAP); shear em 0..1.
var hand_press_targets:Dictionary={}
var hand_press_values:Dictionary={}
var hand_shear_targets:Dictionary={}
var hand_shear_values:Dictionary={}
## R6 G7 (b): peso so da pose por morph do dent (nome -> 0..1), publicado
## para o refit do envelope. O dent escreve os mesmos morphs que a pose
## (Breast/Butt fix, boca); o envelope usa estes pesos no lugar dos
## pesos cheios, entao o dent visual nao alimenta o contato do tecido.
## VaginaOpen nao tem dono de pose: 0. Atualizado em _dent_write.
var pose_morph_weights:Dictionary={}
var suck_phase:=0.
# Respiração: envelope, fase e altura da inspiração corrente.
var breath:=0.
var breath_phase:=0.
var breath_value:=0.
# Climax: expressão forçada, tremor e jatos.
var climax:=0.
var climax_age:=0.
var shudder:=0.
var spurt_clock:=0.
# Posição sexual corrente: "oral" ou "vaginal". Muda o peso da zona e a reação.
var zone_mode:=""
var spread:=0.
var jiggle_phase:=0.
var face:Dictionary={}
var default_open:=false
var default_eye:=false
# Boca medida na malha pelo morph de abertura. O osso `head` destes rigs fica no
# queixo, então o deslocamento fixo cairia no pescoço e não nos lábios.
var oral_local:=ANCHORS.oral
var oral_jaw:=Vector3(0.,-.025,0.)
# Inserção dinâmica em posição: avanço manual pelo jogador ou automático pela
# personagem, medido em metros além do afastamento inicial.
var manual_insert:=0.
var manual_insert_target:=0.
var manual_override:=false
var auto_insert:=0.
var auto_stroke:=0.
var auto_stroke_phase:=0.
var last_station_advance:=0.
var last_station_aim:=Vector2.ZERO
# Avanço do tip dentro da boca e o vaivém que o acompanha, em metros. O quadro
# não depende deles: a lente fica parada e só a peça desliza.
var oral_feed:=0.
var oral_stroke:=0.
var oral_stroke_phase:=0.
var oral_inside:=0.
var oral_gape:=0.
# O morph abre lábios e filtrum; o centro da região medida cai acima da boca. O
# centro da abertura real dos lábios em repouso/aberto fica abaixo disso.
const MOUTH_DROP:=.008
const ORAL_UP_LIMIT:=.034
const ORAL_DOWN_LIMIT:=.034
const ORAL_SIDE_LIMIT:=.038
# Autonomia e canais de feedback da posição oral.
var auto_near:=0.
var auto_idle:=0.
var auto_nudge:=0.
var auto_lick:=0.
var auto_lick_clock:=0.
var auto_phase:=0.
var auto_hold:=0.
var eye_shut:=0.
var chest_jiggle:=0.
var chest_jiggle_value:=0.
var jiggle_swing:=0.
var soft_chest_lag:=Vector3.ZERO
var soft_hip_lag:=Vector3.ZERO
var soft_ready:=false
var soft_chest_y:=0.0
var soft_chest_v:=0.0
var soft_hip_y:=0.0
var soft_hip_v:=0.0
var saliva:GPUParticles3D

var pivot:Node3D
var form:Node3D
var tip:Marker3D
var sensor:Area3D
var spray:GPUParticles3D
var morph_meshes:Array[MeshInstance3D]=[]
var morph_cache:Dictionary={}
var bone_scale:Dictionary={}
var rest_scale:Dictionary={}
var extra_scale:Dictionary={}
var ease_morphs:Dictionary={}
## Portais e regiões medidos na malha da Burnice. Vazio nas outras.
var authored_contact:Dictionary={}
var cum_root:Node3D
var cum_drops:Array=[]
var cum_life:=0.

var touch_id:=-99
var touch_part:=""
var touch_start:=Vector2.ZERO
var touch_last:=Vector2.ZERO
var touch_axis:=Vector2(0.,-1.)
# Orientacao de referencia do arraste recomputado (sem `pose`), e o
# quadro de fisica em que foi fixada. R6 parte 5 item (a): na oral apos
# o `rear` ajoelhado a camera converge para o enquadramento assentado
# durante o arraste (sobe ~0,34 m) e a projecao do tip cruza a da base
# na tela — o ramo da haste de `_depth_axis()` gira ~150° no meio do
# arraste (passos 13-20 do IN: (-0,32,+0,95) -> (-0,26,-0,97), com a
# haste curta, 12-25 px^2) e o arraste inverte; o OUT herda o eixo
# virado e insere em vez de tirar. A peca nao virou; a projecao
# cruzou. A ancora e o eixo do agarrar (`touch_axis`) e vale para o
# toque inteiro e para o toque seguinte na mesma posicao se vier em
# ate 60 quadros (~12 quadros entre o IN e o OUT): enquanto o eixo
# novo aponta contra a ancora, usa-se a ancora — o arraste reto nao
# acumula mira e a insercao segue o sentido do agarrar. A ancora
# expira apos 60 quadros sem arraste e zera na troca de posicao, para
# uma referencia velha nao virar um arraste novo. So vale no ramo
# recomputado (sem `pose`): o ramo fixo nao usa nem atualiza a ancora.
var drag_anchor:=Vector2.ZERO
var drag_anchor_frame:=-1
var touch_pull:=0.
var aim_grab:=false

var hud:CanvasLayer
var bar:ProgressBar
var depth_bar:ProgressBar
var caption:Label
var flash:=0.

func configure(owner,camera_:Camera3D,body,skin:Skeleton3D,character,settings)->void:
	game=owner
	camera=camera_
	core=body
	sk=skin
	profile=character
	muscles=settings
	root=game.get_tree().current_scene
	_build_mesh()
	_build_sensor()
	_build_hud()
	for mesh in game.get_node("Model").find_children("*","MeshInstance3D",true,false):
		if mesh is MeshInstance3D:
			morph_meshes.append(mesh)
			for i in (mesh.mesh.get_blend_shape_count() if mesh.mesh!=null else 0):
				var shape_name:String=mesh.mesh.get_blend_shape_name(i)
				var id:int=mesh.find_blend_shape_by_name(shape_name)
				if id>=0:
					var key:String=shape_name
					morph_cache[key]=morph_cache.get(key,[])
					morph_cache[key].append({"mesh":mesh,"index":id})
	if not _is_burnice():
		_bind_mouth()
	OpeningMorph.install(self)
	morph_cache.clear()
	morph_meshes.clear()
	for mesh in game.get_node("Model").find_children("*","MeshInstance3D",true,false):
		if mesh is MeshInstance3D:
			morph_meshes.append(mesh)
			for i in (mesh.mesh.get_blend_shape_count() if mesh.mesh!=null else 0):
				var shape_name:String=mesh.mesh.get_blend_shape_name(i)
				var id:int=mesh.find_blend_shape_by_name(shape_name)
				if id>=0:
					var key:String=shape_name
					morph_cache[key]=morph_cache.get(key,[])
					morph_cache[key].append({"mesh":mesh,"index":id})
	_bind_face()
	if _is_burnice():
		_bind_mouth()
	var phys_sk:Skeleton3D=_phys_sk()
	for role in ["chest","pelvis"]:
		var id:int=int(core.ids.get(role,-1))
		if id>=0 and phys_sk!=null:rest_scale[role]=phys_sk.get_bone_pose_scale(id)
	_build_cum()
	_build_saliva()

## Saliva: fios curtos entre a boca e o tip. Não há colisão; o emissor é
## reposicionado no meio do contato e segue o eixo da haste.
func _build_saliva()->void:
	saliva=GPUParticles3D.new()
	saliva.name="Saliva"
	saliva.amount=SALIVA_AMOUNT
	saliva.lifetime=.42
	saliva.emitting=false
	saliva.local_coords=false
	saliva.visibility_aabb=AABB(Vector3(-.25,-.25,-.25),Vector3(.5,.5,.5))
	var process:=ParticleProcessMaterial.new()
	process.direction=Vector3(0.,-.22,-1.)
	process.spread=52.
	process.initial_velocity_min=.03
	process.initial_velocity_max=.13
	process.gravity=Vector3(0.,-2.4,0.)
	process.damping_min=.18
	process.damping_max=.52
	process.scale_min=.28
	process.scale_max=.82
	var strand:=CapsuleMesh.new()
	strand.radius=.0024
	strand.height=.015
	strand.radial_segments=4
	strand.rings=2
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color(.93,.96,.94,.55)
	mat.roughness=.12
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	strand.material=mat
	saliva.draw_pass_1=strand
	saliva.process_material=process
	add_child(saliva)

func _bind_face()->void:
	face.clear()
	for logical in FACE_GROUPS:
		for name in FACE_GROUPS[logical]:
			if morph_cache.has(name):
				face[logical]=name
				break
	for side in BLINK_GROUPS:
		for name in BLINK_GROUPS[side]:
			if morph_cache.has(name):
				face[side]=name
				break
	default_open=morph_cache.has("Mouth_Default")
	default_eye=morph_cache.has("Eye_Default")

## O ponto da boca sai do próprio morph de abertura: quando há abertura clara de
## mandíbula/lábio inferior e superior, usa o vão entre os lábios (e não a
## média total que sobe para o nariz/olhos). Sem morph utilizável, vale `ANCHORS`.
func _bind_mouth()->void:
	if _is_burnice():
		# Centro dos lábios na head_002 (perfil x=0, vão em y≈-0,072 m,
		# borda em z≈0,121 m). Sem morph a âncora da Rosé caía 68 mm fora.
		oral_local=Vector3(0.,-.074,.125)
		oral_jaw=oral_local+Vector3(0.,-.030,0.)
		return
	var head:int=int(core.ids.get("head",-1))
	if head<0:return
	var phys_sk:Skeleton3D=_phys_sk()
	var frame:Transform3D=phys_sk.global_transform*phys_sk.get_bone_global_rest(head)
	var inverse:=frame.affine_inverse()
	for logical in FACE_GROUPS.mouth:
		var values:Array=morph_cache.get(logical,[])
		if values.is_empty():continue
		var item:Dictionary=values[0]
		var mesh:MeshInstance3D=item.mesh
		if mesh==null or mesh.mesh==null:continue
		for surface in mesh.mesh.get_surface_count():
			var point:Vector3=_mouth_point(mesh,surface,int(item.index),inverse)
			if point!=Vector3.ZERO:
				var drop:=MOUTH_DROP/maxf(core.leg,.01)
				oral_local=point+Vector3(0.,-drop,0.)
				oral_jaw=oral_local+Vector3(0.,-.030,0.)
				return

## Centro da abertura da boca numa superfície, já no espaço do osso e em
## unidades de referência. Devolve zero quando não serve.
func _mouth_point(mesh:MeshInstance3D,surface:int,index:int,inverse:Transform3D)->Vector3:
	var base:PackedVector3Array=mesh.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
	var shaped:Array=mesh.mesh.surface_get_blend_shape_arrays(surface)
	if index<0 or index>=shaped.size():return Vector3.ZERO
	var moved:PackedVector3Array=shaped[index][Mesh.ARRAY_VERTEX]
	if moved.is_empty() or moved.size()!=base.size():return Vector3.ZERO
	var peak:=0.
	for i in base.size():peak=maxf(peak,base[i].distance_to(moved[i]))
	if peak<=.0005:return Vector3.ZERO
	var xform:Transform3D=inverse*mesh.global_transform
	var limit:=peak*.25
	var front_z:=-INF
	for i in base.size():
		if base[i].distance_to(moved[i])<limit:continue
		var p:Vector3=xform*base[i]
		front_z=maxf(front_z,p.z)
	var upper_y:=INF
	var lower_y:=-INF
	var lip_z:=0.
	var lip_count:=0
	var sum:=Vector3.ZERO
	var count:=0
	for i in base.size():
		if base[i].distance_to(moved[i])<limit:continue
		var p0:Vector3=xform*base[i]
		var p1:Vector3=xform*moved[i]
		sum+=p0
		count+=1
		if absf(p0.x)<.010 and p0.z>front_z-.016:
			var dy:float=p1.y-p0.y
			if dy>.0008 and p0.y<upper_y:
				upper_y=p0.y
				lip_z+=p0.z
				lip_count+=1
			elif dy<-peak*.35 and p0.y>lower_y:
				lower_y=p0.y
				lip_z+=p0.z
				lip_count+=1
	var point:Vector3=sum/max(count,1)
	if upper_y<INF and lower_y>-INF and lip_count>0 and upper_y>=lower_y-.004:
		point=Vector3(0.,(upper_y+lower_y)*.5,lip_z/lip_count)
	point/=maxf(core.leg,.01)
	if point.length()<.02 or point.length()>.30:return Vector3.ZERO
	return point

## Ponto da boca já no espaço do osso, em metros reais.
func _mouth_local()->Vector3:
	return oral_local*core.leg

func _jaw_local()->Vector3:
	return oral_jaw*core.leg

func _build_mesh()->void:
	pivot=Node3D.new()
	pivot.name="Penis"
	add_child(pivot)
	form=Node3D.new()
	form.name="Form"
	pivot.add_child(form)
	skin_material=StandardMaterial3D.new()
	skin_material.albedo_color=Color(.93,.72,.66)
	skin_material.roughness=.52
	if model_scene!=null:
		var custom:=model_scene.instantiate()
		form.add_child(custom)
		_apply_skin_override(custom)
		_align_piece_model(custom)
	if model_scene==null:
		_build_procedural(skin_material)
	tip=Marker3D.new()
	tip.name="Tip"
	tip.position=Vector3(0.,0.,-TIP_LENGTH)
	pivot.add_child(tip)
	spray=_make_spray()
	tip.add_child(spray)
	_erect()
	_place_attached()

## A haste importada aponta para +Y (o +Z do Blender depois da conversão
## do glTF) e a escala da armadura deixa a glande a ~0,06 m. O marcador
## do tip e o eixo de aproximação usam -Z. TIP_LENGTH 0,141 é o comprimento
## da fonte (penis.001 em yuri_backshots 0,139 m; penis.comdom em
## burnice_blow 0,147 m). -90° em X deita +Y sobre -Z; a escala uniforme
## põe a glande no marcador. form.scale continua esticando esse eixo.
func _align_piece_model(custom:Node3D)->void:
	var tip_y:=0.
	for node in custom.find_children("*","MeshInstance3D",true,false):
		var mi:=node as MeshInstance3D
		if mi.mesh==null:continue
		var box:=mi.get_aabb()
		var xf:=custom.global_transform.affine_inverse()*mi.global_transform
		for i in 8:
			var corner:Vector3=xf*(box.position+Vector3(box.size.x if (i&1)!=0 else 0.,box.size.y if (i&2)!=0 else 0.,box.size.z if (i&4)!=0 else 0.))
			tip_y=maxf(tip_y,corner.y)
	if tip_y<.02:return
	custom.rotation=Vector3(-PI*.5,0.,0.)
	custom.scale=Vector3.ONE*(TIP_LENGTH/tip_y)

## Os materiais skin.coc* do Blender são árvores procedurais sem Principled
## BSDF, então o glTF os exporta como branco padrão — a peça renderizaria
## branca. Restaura a cor de pele do produto (a mesma do procedural) só nas
## superfícies de pele; glare (vidro) e CUM ficam como exportados.
func _apply_skin_override(root:Node)->void:
	if skin_material==null:return
	for node in root.find_children("*","MeshInstance3D",true,false):
		var mi:=node as MeshInstance3D
		var mesh:=mi.mesh
		if mesh==null:continue
		for i in mesh.get_surface_count():
			var mat:=mesh.surface_get_material(i)
			if mat!=null and mat.resource_name.begins_with("skin.coc"):
				mi.set_surface_override_material(i,skin_material)

## A ereção é só escala visual do conjunto. Ossos e colisores não mudam. O
## marcador do tip acompanha o comprimento, senão a malha cresce por baixo dele
## e o glans passeia pelo rosto na estação.
## Tamanho da peça depreciado: o multiplicador é sempre 1,0 (sem slider).
## Brilho branco (V10, P-7 — floreio no instante da alteração de tamanho):
## sem aumento não há emissão; o código fica para o caso de o tamanho
## voltar a variar. Não afeta cena de modelo (só o procedural).
func _erect()->void:
	if form==null:return
	var length:=lerpf(ERECTION_MIN,ERECTION_MAX,erection)*piece_size
	var girth:=(.94+erection*.04)*piece_size
	form.scale=Vector3(girth,girth,length)
	if tip!=null:tip.position=Vector3(0.,0.,-TIP_LENGTH*length)
	if skin_material!=null:
		var glow:=clampf(piece_size-1.,0.,.5)*2.
		skin_material.emission_enabled=glow>0.
		skin_material.emission=Color.WHITE
		skin_material.emission_energy_multiplier=glow

## Tamanho da peça depreciado (integração Burnice): sem slider, a peça fica
## sempre em 1,0. Mantido por compatibilidade; o valor é ignorado.
func set_piece_size(_v:float)->void:
	pass

func _make_spray()->GPUParticles3D:
	var node:=GPUParticles3D.new()
	node.amount=46
	node.lifetime=1.15
	node.one_shot=true
	node.explosiveness=.92
	node.emitting=false
	node.local_coords=false
	var process:=ParticleProcessMaterial.new()
	process.direction=Vector3(0.,-.10,-1.)
	process.spread=13.
	process.initial_velocity_min=1.0
	process.initial_velocity_max=2.4
	process.damping_min=.20
	process.damping_max=.60
	# Gravidade global: com local_coords desligado a queda continua para baixo.
	process.gravity=Vector3(0.,-6.4,0.)
	process.scale_min=.35
	process.scale_max=1.25
	process.angle_min=0.
	process.angle_max=360.
	process.angular_velocity_min=-180.
	process.angular_velocity_max=180.
	node.process_material=process
	var drop:=SphereMesh.new()
	drop.radius=.010
	drop.height=.026
	drop.radial_segments=6
	drop.rings=3
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color(.98,.97,.92)
	mat.roughness=.22
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a=.92
	drop.material=mat
	node.draw_pass_1=drop
	return node

## Manchas de ejaculação: gotas presas ao rosto e ao peito. O ponto sai do
## quadro do osso a cada tick, então o efeito acompanha a cabeça e o tórax.
func _build_cum()->void:
	if cum_root!=null or _phys_sk()==null:return
	cum_root=Node3D.new()
	cum_root.name="Cum"
	_phys_sk().add_child(cum_root)
	for i in 26:
		var on_face:=i<16
		var node:=MeshInstance3D.new()
		var mesh:=SphereMesh.new()
		mesh.radius=1.
		mesh.height=2.
		mesh.radial_segments=6
		mesh.rings=3
		node.mesh=mesh
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=Color(.99,.98,.94)
		mat.roughness=.18
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color.a=0.
		node.material_override=mat
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.visible=false
		cum_root.add_child(node)
		var spread:=.052 if on_face else .085
		var local:Vector3
		if on_face:
			# A frente destes modelos é +Z; o osso da cabeça fica no queixo.
			local=Vector3(randf_range(-spread,spread),randf_range(.055,.185),.128+randf_range(-.012,.012))
		else:
			local=Vector3(randf_range(-spread,spread)*1.35,randf_range(.155,.240),.155+randf_range(-.012,.014))
		cum_drops.append({"node":node,"role":"head" if on_face else "chest","local":local,"size":randf_range(.0035,.0095),"life":0.,"on":false})

## Escolhe onde o climax suja conforme o contato corrente.
func _cum_burst()->void:
	if cum_root==null:return
	cum_life=CUM_LIFE
	var face:bool=not contact.begins_with("breast")
	var chest:bool=contact.begins_with("breast") or contact==""
	var seen:={"head":0,"chest":0}
	for drop in cum_drops:
		var cap:int=13 if drop.role=="head" else 9
		var wanted:bool=(drop.role=="head" and face) or (drop.role=="chest" and chest)
		drop.on=wanted and int(seen[drop.role])<cap
		if drop.on:
			seen[drop.role]=int(seen[drop.role])+1
			drop.life=CUM_LIFE-randf_range(0.,.45)
			drop.node.visible=true
		else:
			drop.node.visible=false
			drop.life=0.

func _cum_step(dt:float)->void:
	if cum_root==null or cum_life<=0.:return
	cum_life=maxf(0.,cum_life-dt)
	for drop in cum_drops:
		if not drop.on:continue
		drop.life=maxf(0.,float(drop.life)-dt)
		if drop.life<=0.:
			drop.on=false
			drop.node.visible=false
			continue
		var id:int=int(core.ids.get(drop.role,-1))
		if id<0:continue
		var frame:=_bone_frame(drop.role)
		var fade:=clampf(drop.life/.9,0.,1.)
		var grow:=clampf((CUM_LIFE-float(drop.life))/.14,0.,1.)
		var squash:=Basis.from_euler(Vector3(randf_range(-.4,.4),randf_range(-.4,.4),0.))
		var size:float=float(drop.size)*(.35+.65*grow)
		drop.node.global_transform=Transform3D(frame.basis*squash.scaled(Vector3(size,size*.62,size)),frame*Vector3(drop.local)*core.leg)
		var mat:StandardMaterial3D=drop.node.material_override
		mat.albedo_color=Color(.99,.98,.94,.94*fade)
	if cum_life<=0.:
		for drop in cum_drops:drop.node.visible=false

func _build_sensor()->void:
	sensor=Area3D.new()
	sensor.collision_layer=2
	sensor.collision_mask=muscles.segment_layer if muscles!=null else 8
	sensor.monitoring=true
	sensor.monitorable=false
	for z in [-.065,-.135]:
		var shape:=CollisionShape3D.new()
		var sphere:=SphereShape3D.new()
		sphere.radius=.042
		shape.shape=sphere
		shape.position=Vector3(0.,0.,z)
		sensor.add_child(shape)
	pivot.add_child(sensor)

func _build_hud()->void:
	hud=CanvasLayer.new()
	hud.layer=5
	add_child(hud)
	var holder:=Control.new()
	holder.mouse_filter=Control.MOUSE_FILTER_IGNORE
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.add_child(holder)
	var box:=VBoxContainer.new()
	box.mouse_filter=Control.MOUSE_FILTER_IGNORE
	box.position=Vector2(0.,12.)
	box.size=Vector2(220.,60.)
	box.anchor_left=.5
	box.anchor_right=.5
	box.offset_left=-110.
	box.offset_right=110.
	holder.add_child(box)
	caption=Label.new()
	caption.text="Satisfação"
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size",12)
	caption.modulate=Color(.98,.90,.95,.85)
	box.add_child(caption)
	bar=ProgressBar.new()
	bar.min_value=0.
	bar.max_value=100.
	bar.show_percentage=false
	bar.custom_minimum_size=Vector2(220.,10.)
	var back:=StyleBoxFlat.new()
	back.bg_color=Color(.12,.09,.13,.55)
	back.set_corner_radius_all(5)
	var fill:=StyleBoxFlat.new()
	fill.bg_color=Color(.96,.42,.62,.95)
	fill.set_corner_radius_all(5)
	bar.add_theme_stylebox_override("background",back)
	bar.add_theme_stylebox_override("fill",fill)
	box.add_child(bar)
	depth_bar=ProgressBar.new()
	depth_bar.min_value=0.
	depth_bar.max_value=100.
	depth_bar.show_percentage=false
	depth_bar.custom_minimum_size=Vector2(220.,6.)
	depth_bar.visible=false
	depth_bar.add_theme_stylebox_override("background",back.duplicate())
	var depth_fill:=fill.duplicate()
	depth_fill.bg_color=Color(.98,.74,.44,.95)
	depth_bar.add_theme_stylebox_override("fill",depth_fill)
	box.add_child(depth_bar)

func blocks_input(pixel:Vector2)->bool:
	return false

func _build_procedural(skin_material:StandardMaterial3D)->void:
	var shaft:=MeshInstance3D.new()
	var capsule:=CapsuleMesh.new()
	capsule.radius=.031
	capsule.height=.24
	shaft.mesh=capsule
	shaft.material_override=skin_material
	# A cápsula nasce no eixo Y; deitada, a base fica na origem e a ponta em -Z.
	shaft.position=Vector3(0.,0.,-.105)
	shaft.rotation.x=-PI*.5
	pivot.add_child(shaft)
	var glans:=MeshInstance3D.new()
	var head_mesh:=SphereMesh.new()
	head_mesh.radius=.037
	head_mesh.height=.075
	glans.mesh=head_mesh
	glans.material_override=skin_material
	glans.position=Vector3(0.,0.,-.225)
	pivot.add_child(glans)
	for side in [-1.,1.]:
		var stone:=MeshInstance3D.new()
		var ball:=SphereMesh.new()
		ball.radius=.033
		ball.height=.06
		stone.mesh=ball
		stone.material_override=skin_material
		stone.position=Vector3(.030*side,-.024,-.018)
		pivot.add_child(stone)

## Repouso e inclinação correntes. A posição oral prende a peça ao quadril.
func _posed()->bool:
	return game!=null and "positions" in game and game.positions!=null and game.positions.id=="oral"

func _form_head_owns()->bool:
	if not _is_burnice() or game==null or game.get("affordances")==null:return false
	return str(game.affordances.active)=="F3" and absf(float(game.affordances.head_shift))>.02

func _rest()->Vector3:
	return REST_POSED if _posed() else REST_OFFSET

func _rest_tilt()->float:
	return TILT_POSED if _posed() else REST_TILT

## Inclinação corrente da peça. Presa na posição oral ela resolve a altura fixa
## do tip a partir do comprimento vigente, então a ereção não mexe no quadro.
func _tip_basis()->Basis:
	var tilt:=deg_to_rad(REST_TILT+aim.y)
	if _posed():
		var reach:=_tip_reach()
		if reach>.01:tilt=asin(clampf(TIP_RISE/reach,-1.,1.))
		return Basis.from_euler(Vector3(tilt+deg_to_rad(aim.y*.35),deg_to_rad(aim.x),0.))
	return Basis.from_euler(Vector3(tilt,deg_to_rad(aim.x),0.))

func _tip_reach()->float:
	return lerpf(ERECTION_MIN,ERECTION_MAX,erection)*TIP_LENGTH*piece_size

## A mira da haste é o approach até o alvo. Se esse vetor aponta para o
## chão, fica a horizontal até o mesmo alvo — o aparelho recusou a haste
## na vertical para baixo. O tip continua no marcador local -Z.
func _approach_level(approach:Vector3)->Vector3:
	if approach.length_squared()<.000001:return Vector3.FORWARD
	approach=approach.normalized()
	if approach.y>=0.:return approach
	var flat:=Vector3(approach.x,0.,approach.z)
	if flat.length_squared()<.0001:return Vector3.FORWARD
	return flat.normalized()

func _channel_character()->bool:
	return _is_burnice()

func _anatomical_inward(kind:String)->Vector3:
	var frame:Transform3D=_bone_frame("head" if kind=="oral" else "pelvis")
	if kind=="oral":return -frame.basis.z.normalized()
	if _is_burnice():return frame.basis.y.normalized()
	if _is_buburosto():return -frame.basis.y.normalized()
	return -frame.basis.z.normalized()

func _channel_depth(kind:String)->float:
	var depth:float=OpeningMorph.HIP_DEPTH if kind=="vaginal" else OpeningMorph.MOUTH_DEPTH
	if _is_burnice() and kind=="oral":
		var low:=game!=null and game.get("positions")!=null and game.positions!=null and str(game.positions.id)=="low_front"
		depth=OpeningMorph.BURNICE_LOW_FRONT_DEPTH if low else OpeningMorph.BURNICE_MOUTH_DEPTH
	elif _is_buburosto() and kind=="vaginal":
		depth=OpeningMorph.BUBU_HIP_DEPTH
	var need:float=_piece_radius(true)+OpeningMorph.FIT_MARGIN
	var wall:float=OpeningMorph.CLEAR_RADIUS+OpeningMorph.EXTRA_PUSH
	if need>wall:return 0.
	return depth

func _insert_past(kind:String)->float:
	if _channel_character() and kind in ["oral","vaginal"]:
		return _channel_depth(kind)
	return INSERT_PAST

func _piece_radius(at_tip:bool)->float:
	var girth:=(.94+erection*.04)*piece_size
	var base:float=ContactQuery.TIP_RADIUS if at_tip else ContactQuery.SHAFT_RADIUS
	return base*girth/.94

func _opening_weight()->float:
	var wall:float=OpeningMorph.CLEAR_RADIUS+OpeningMorph.EXTRA_PUSH
	return clampf((_piece_radius(true)+OpeningMorph.FIT_MARGIN)/wall,0.,1.)

func _channel_near(kind:String)->bool:
	var zone:Dictionary=_zone(kind)
	if zone.is_empty():return false
	var depth:float=float(zone.get("depth",-1.))
	var lateral:float=float(zone.get("lateral",1.))
	return depth>-0.045 and depth<_channel_depth(kind)+0.01 and lateral<0.025

## [AUTORIA] μ por personagem, local e estado. Não é medida de referência
## (docs/SIMILARITY.md §8.5) e não é o atrito do tecido. A sonda deriva o
## mesmo μ da resistência do arraste. Sem pressão normal o ganho fica 1.
const FRICTION_MU:={
	"burnice":{"glute":{"dry":0.34,"wet":0.15},"vaginal":{"dry":0.57,"wet":0.27},"oral":{"dry":0.44,"wet":0.17},"breast":{"dry":0.68,"wet":0.41}},
	"buburosto":{"glute":{"dry":0.29,"wet":0.12},"vaginal":{"dry":0.51,"wet":0.23},"oral":{"dry":0.39,"wet":0.14},"breast":{"dry":0.63,"wet":0.36}},
}

func _friction_key(kind:String)->String:
	if kind.begins_with("breast") or kind=="chest":return "breast"
	if kind.begins_with("glute"):return "glute"
	if kind in ["oral","vaginal"]:return kind
	return ""

func _surface_wet(key:String)->bool:
	if key=="oral":return saliva!=null and saliva.emitting
	return cum_life>0.

func friction_mu(kind:String)->float:
	var who:=""
	if _is_burnice():who="burnice"
	elif _is_buburosto():who="buburosto"
	if who=="":return 0.
	var key:=_friction_key(kind)
	if key=="" or not FRICTION_MU[who].has(key):return 0.
	var row:Dictionary=FRICTION_MU[who][key]
	var mu:float=float(row["wet"] if _surface_wet(key) else row["dry"])
	if key=="oral":
		var zone:Dictionary=_zone("oral")
		if not zone.is_empty() and tip_velocity.dot(zone["forward"])<-0.02:mu*=1.35
	return mu

func friction_gain()->float:
	if not _is_burnice():return 1.
	var kind:=zone_mode if zone_mode!="" else contact
	var key:=_friction_key(kind)
	var region:=key if key in ["oral","vaginal"] else ("breast" if key=="breast" else "glute")
	var normal:=clampf(float(dent_values.get(region,0.))/DENT_CAP,0.,1.)
	return 1./(1.+friction_mu(kind)*normal)

func _place_attached()->void:
	if camera==null:return
	var rest_basis:=_tip_basis()
	var reach:=_tip_reach()
	# Na estação a peça sai do quadril, no mundo: o tip é cravado no ponto e a
	# base fica abaixo da lente. Inclinar a lente não arrasta a peça.
	if _station() and _posed() and game.framing.station_push>0.:
		var mouth:Vector3=anchor("oral")
		var head_frame:Transform3D=_bone_frame("head")
		var lens:Vector3=_lens_transform().origin
		var out:Vector3=(lens-mouth).normalized()
		var normal:Vector3=head_frame.basis.z.normalized()
		var facing:Vector3=(normal*.72+out*.28).normalized()
		if facing.length_squared()<.000001:facing=out
		var direction:Vector3=-facing
		var gap:float=game.framing.station_gap
		if _channel_character():
			# A haste entra pelo eixo da boca, não pela mistura com a lente.
			direction=_anatomical_inward("oral")
			facing=-direction
			var inside:float=maxf(0.,-gap)
			var cap:float=_channel_depth("oral")
			if inside>cap:gap=-cap
		var tip_at:Vector3=mouth+facing*gap
		var base:=Basis.looking_at(direction,Vector3.UP)
		var gap0:=float(game.positions.POSITIONS.get(game.positions.id,{}).get("gap",game.framing.station_gap))
		entry_retreat=mouth+facing*gap0
		entry_limit=mouth+facing*(gap0-_insert_past("oral"))
		var basis:=base
		pivot.global_transform=Transform3D(basis,tip_at-basis*Vector3(0.,0.,-reach))
		return
	# Nas demais posições de estação, a peça nasce fora do volume alvo, alinhada
	# e apontando diretamente para ele, e avança conforme a inserção corrente.
	if _station() and zone_mode!="":
		var lens:=_station_lens_transform()
		var target:=_station_target()
		var base_rest:=lens*_rest()
		var toward:=target-base_rest
		if toward.length_squared()>.000001 and not target.is_equal_approx(Vector3.ZERO):
			if _is_burnice() and zone_mode=="chest":
				var chest_frame:Transform3D=_bone_frame("chest")
				var up_axis:Vector3=chest_frame.basis.y.normalized()
				var front_axis:Vector3=chest_frame.basis.z.normalized()
				var rise:float=CHEST_TIP_UP*core.leg
				var stand_c:=_pose_standoff()
				var adv_c:=_pose_advance()
				var tip_c:Vector3=target+up_axis*rise+front_axis*(stand_c-adv_c)
				var align_c:=Basis.looking_at(up_axis,front_axis)
				entry_retreat=target+up_axis*rise+front_axis*stand_c
				entry_limit=target+up_axis*rise
				pivot.global_transform=Transform3D(align_c,tip_c-align_c*Vector3(0.,0.,-reach))
				return
			var approach:=toward.normalized()
			# Direcao do deslocamento do tip a partir do alvo. Por padrao
			# e o oposto do approach (para fora do alvo). Na oral ela e
			# a direcao para a camera (ver abaixo).
			var tip_dir:Vector3=Vector3.ZERO
			if _channel_character() and zone_mode=="oral":
				# A haste entra pelo eixo da boca, não pela mistura com a lente.
				approach=_anatomical_inward("oral")
				tip_dir=-approach
			elif zone_mode=="oral":
				var head_frame:Transform3D=_bone_frame("head")
				var out:Vector3=(lens.origin-target).normalized()
				var facing:Vector3=(head_frame.basis.z.normalized()*.72+out*.28).normalized()
				if facing.length_squared()>.000001:approach=-facing
				# S25 (print do dono, 2026-12-07): o tip caia ~4,5 cm
				# ABAIXO da boca — o `facing` segue a cabeca inclinada
				# para baixo e o tip era deslocado ao longo dele, entao
				# a peca aparecia como um disco no meio do peito, abaixo
				# do queixo, em vez de ir para a boca. O deslocamento do
				# tip usa a direcao para a camera (`out`): o tip fica
				# diante dos labios, e a haste (approach) continua
				# apontando para dentro da boca.
				tip_dir=out
			elif zone_mode=="vaginal":
				# O eixo de entrada é anatômico — o mesmo `inward` que
				# `_zone` mede — misturado com a horizontal câmera→alvo,
				# nas duas personagens. Na Rosé o `approach` guiado só
				# pela câmera ficava 137–165° do `inward` (R4): arrastar
				# para dentro tirava o tip, o flex empurrava para fora e
				# a peça nascia dentro com avanço zero.
				var inward:Vector3=_anatomical_inward("vaginal")
				var horiz_toward:=Vector3(toward.x,0.,toward.z)
				if horiz_toward.length_squared()>.0001:
					var horiz_n:=horiz_toward.normalized()
					# A horizontal só inclina o approach enquanto
					# concorda com o canal: quando ela se opõe ao
					# inward (prone em transição, câmera atrás contra
					# o eixo pélvico), a mistura jogava o tip para o
					# lado de dentro da âncora e a peça nascia dentro.
					var oppose:=horiz_n.dot(inward)
					if oppose<0.:
						horiz_n-=inward*oppose
					if horiz_n.length_squared()>.0001:
						# R6: o peso de `inward` so vale em prone. A sonda
						# R6-1 media 34-50° fora do `inward` em todas as
						# vaginais, mas o peso global (0,90) custou +1 no
						# entry (low_front manual 0,056 -> -0,025 m, via
						# o historico de puxao de cabeca em rear/chair —
						# bisseccao R6, r6-bisect-weight045.log) e as
						# demais vaginais nao tem sintoma (resolvedor
						# zerado, gates passam). O re-aim fica no prone,
						# que e o escopo; o residuo nas demais fica
						# registrado para a R6 parte 2 / R7.
						# R6 parte 2 item 1: o peso 0,90 estende-se por
						# estacao (rear, chair, stand_lean), medido um
						# de cada vez com a entry depois de cada um.
						# O escopo e o id da estacao (`positions.id`),
						# nao `_present_pose()`: ele e a chave `pose`
						# do morph/maos, e `stand_lean` e "stand" — a
						# forma da parte 1 nao expressa a estacao.
						# (O `rear` ganhou chave `pose` na R6 parte 4;
						# o escopo continua sendo o id, nao a chave.)
						# E so na BUBUROSTO: sem o portao, a Rosé
						# (legada) ia de 4 para 5 falhas na postural
						# (bisseccao r6p2-1: rear sozinho nao move;
						# rear+chair troca a lista; as tres juntas
						# viram o assentamento nas voltas via
						# low_front, dy 0,097->0,140 e 0,095->0,179).
						# Com o portao, a Rosé fica byte-identica a
						# linha de base e a BUBUROSTO mede os mesmos
						# numeros da forma sem portao.
						var inward_w:float=APPROACH_INWARD_WEIGHT if str(game.positions.id)=="prone" or (_is_buburosto() and str(game.positions.id) in ["rear","stand_lean"]) else .45
						if str(game.positions.id)=="chair":inward_w=CHAIR_INWARD_WEIGHT
						# Burnice, measured here: 0.45/0.15 left rear ~15°, chair ~48°
						# and stand_lean ~30° off her pelvic axis. Prone was ~34°
						# after the channel change (it had been ~3°). Not the other
						# character's 0.90.
						if _is_burnice() and str(game.positions.id) in ["prone","rear","chair","stand_lean"]:
							inward_w=.98
						approach=(inward*inward_w+horiz_n.normalized()*(1.-inward_w)).normalized()
					else:
						# A horizontal restante e ruido (opunha-se ao
						# inward e sumiu na projecao): sem ela o approach
						# viraria o toward cru, quase vertical — cair para
						# o eixo anatomico (R6 parte 4 item (c)).
						approach=inward
				else:
					# Sem componente horizontal (toward quase vertical):
					# o approach cru e a singularidade medida na parte 3
					# (tip salta ~85 mm em 1 tick no prone) — cair para
					# o eixo anatomico (R6 parte 4 item (c)).
					approach=inward
			var standoff:=_pose_standoff()
			var advance:=_pose_advance()
			if _channel_character() and zone_mode in ["oral","vaginal"]:
				var past:float=advance-standoff
				var cap:float=_channel_depth(zone_mode)
				if past>cap:advance=standoff+cap
			if zone_mode!="oral":
				# Flattening Burnice's anatomical pitch is what left the shaft off
				# her pelvic axis (chair was 60° with the -0.85 gate). Keep it.
				var keep_pitch:=_is_burnice() and str(game.positions.id) in ["prone","rear","chair","stand_lean"]
				if not keep_pitch:
					approach=_approach_level(approach)
				tip_dir=Vector3.ZERO
			if tip_dir==Vector3.ZERO:tip_dir=-approach
			var tip_at:=target+tip_dir*(standoff-advance)
			entry_retreat=target+tip_dir*standoff
			entry_limit=target-tip_dir*_insert_past(zone_mode)
			var align:=Basis.looking_at(approach,Vector3.UP)
			# S25 feedback item 1: sem `steer` de mira na estacao — a
			# haste fica no eixo de entrada do alvo (ver drag_penis).
			var basis:=align
			var base_at:=tip_at-align*Vector3(0.,0.,-reach)
			pivot.global_transform=Transform3D(basis,base_at)
			return
	# Com o olhar solto a peça fica na estação, não na lente que passeia.
	if _station() and _viewing_free():
		pivot.global_transform=_lens_transform()*Transform3D(rest_basis,_rest())
		return
	pivot.transform=Transform3D(rest_basis,_rest())

## A câmera livre não arrasta a peça. Chamado depois que a lente se move.
func pin_station_piece()->void:
	if not _viewing_free() or not _station():return
	_place_attached()

func _viewing_free()->bool:
	return game!=null and game.framing!=null and bool(game.framing.view_free)

## Posição com chave `pose` ativa. É o guarda que
## impede os puxões de corpo (grip/`_lean`/`_position_look`) de brigarem
## com a pose da estação. Medido na C6: trocar este guarda pelo estado
## apresentado arrasta a pelve na cadeira/stand_lean (~-0,10 m
## de profundidade) — o grip puxa o corpo para um tip desalinhado.
func _pose_active()->bool:
	return _present_pose()!=""

## Avanço corrente do tip além do ponto de chegada, em metros. Positivo é dentro
## da boca; a posição soma isto ao `gap` para a peça deslizar sem mexer a lente.
func oral_advance()->float:
	return clampf(manual_insert+oral_feed+oral_stroke,0.,_max_insert())

func _station_lens_transform()->Transform3D:
	if camera==null:return Transform3D.IDENTITY
	if game!=null and game.framing!=null and game.framing.station:
		var to:Vector3=game.framing.station_look-game.framing.station_eye
		var dir:Vector3=Vector3.FORWARD if to.length_squared()<.000001 else to.normalized()
		return Transform3D(Basis.looking_at(dir,Vector3.UP),game.framing.station_eye)
	return camera.global_transform

func _station_target()->Vector3:
	if zone_mode=="oral":return anchor("oral")
	if zone_mode=="vaginal":return anchor("vaginal")
	if zone_mode=="chest":return (anchor("breast_l")+anchor("breast_r"))*.5
	return Vector3.ZERO

func _pose_standoff()->float:
	if game==null or not ("positions" in game) or game.positions==null:return 0.
	var spec:Dictionary=game.positions.POSITIONS.get(game.positions.id,{})
	if bool(spec.get("hip",false)):return float(spec.get("gap",.060))
	return float(spec.get("push",.085))

func _max_insert()->float:
	if _channel_character() and zone_mode in ["oral","vaginal"]:
		return _pose_standoff()+_channel_depth(zone_mode)
	return _pose_standoff()+INSERT_PAST

func _pose_advance()->float:
	return clampf(manual_insert+auto_insert+auto_stroke,0.,_max_insert())

func _character_acting()->bool:
	if game==null or not ("composer" in game) or game.composer==null:return false
	for key in ["flex","squat","sway"]:
		var entry:Dictionary=game.composer.actions.get(key,{})
		if bool(entry.get("enabled",false)) and not bool(entry.get("paused",false)) and float(entry.get("weight",0.))>.05:
			return true
	return false

func _pose_engaged()->bool:
	if contact=="":return false
	return manual_insert>.015 or auto_insert>.015 or _real_contact(contact)

func _lens_transform()->Transform3D:
	if camera==null:return Transform3D.IDENTITY
	if game!=null and game.framing!=null and game.framing.view_free and game.framing.station:
		var to:Vector3=game.framing.station_look-game.framing.station_eye
		var dir:Vector3=Vector3.FORWARD if to.length_squared()<.000001 else to.normalized()
		return Transform3D(Basis.looking_at(dir,Vector3.UP),game.framing.station_eye)
	return camera.global_transform

## Estação de posição ativa: o quadro manda e a peça responde ao quadril.
func _station()->bool:
	return game!=null and "framing" in game and game.framing!=null and game.framing.station

## Comprimento do tip até a base, sem a câmera. A estação posiciona a lente por
## esta distância e crava o tip no ponto, então o quadro não depende do repouso.
func cam_reach()->float:
	return _tip_reach()

func attach_to(camera_:Camera3D,keep_global:=false)->void:
	camera=camera_
	if pivot.get_parent()!=camera:pivot.reparent(camera,keep_global)
	aim=Vector2.ZERO
	aim_target=Vector2.ZERO
	_place_attached()
	_resolve_reset()

## Posição do tip no espaço da câmera para a ereção corrente. A estação da
## posição usa este ponto, então o quadro não pula na troca de posição.
func cam_tip()->Vector3:
	return _rest()+_tip_basis()*Vector3(0.,0.,-_tip_reach())

func _phys_sk()->Skeleton3D:
	if core!=null and core.get("skin")!=null:return core.skin
	return sk

func _is_buburosto()->bool:
	return profile!=null and str(profile.character_id)=="buburosto"

func _is_burnice()->bool:
	return profile!=null and str(profile.character_id)=="burnice"

func _anchor_local(kind:String)->Vector3:
	if _is_buburosto() and BUBUROSTO_ANCHORS.has(kind):return BUBUROSTO_ANCHORS[kind]
	if _is_burnice() and BURNICE_ANCHORS.has(kind):return BURNICE_ANCHORS[kind]
	return ANCHORS.get(kind,(ANCHORS.breast_l+ANCHORS.breast_r)*.5)

func _model_basis()->Basis:
	var phys_sk:Skeleton3D=_phys_sk()
	if phys_sk==null:return Basis.IDENTITY
	if _is_buburosto():
		var pf:=_bone_frame("pelvis")
		var forward:=-pf.basis.z
		forward.y=0.
		if forward.length_squared()>.0001:
			var f:=forward.normalized()
			var r:=f.cross(Vector3.UP).normalized()
			return Basis(-r,Vector3.UP,f)
	return phys_sk.global_basis

func _bone_frame(role:String)->Transform3D:
	var id:int=int(core.ids.get(role,-1))
	var phys_sk:Skeleton3D=_phys_sk()
	if id<0 or phys_sk==null:return core.bodies[role].global_transform
	return phys_sk.global_transform*phys_sk.get_bone_global_pose(id)

func _bone_point(role:String,local:Vector3)->Vector3:
	var id:int=int(core.ids.get(role,-1))
	var phys_sk:Skeleton3D=_phys_sk()
	if id<0 or phys_sk==null:return core.bodies[role].global_position
	return phys_sk.global_transform*phys_sk.get_bone_global_pose(id)*local

func anchor(kind:String)->Vector3:
	var role:="head" if kind=="oral" else ("chest" if kind.begins_with("breast") else "pelvis")
	var local:Vector3=_mouth_local() if kind=="oral" else _anchor_local(kind)
	if kind!="oral":local*=core.leg
	return _bone_point(role,local)

## Atrás das nádegas, na horizontal: meio dos glúteos menos a vagina.
## Degenerado, cai para -Z do modelo. Não usa `game.sk`.
func rear_horizontal()->Vector3:
	var posterior:Vector3=(anchor("glute_l")+anchor("glute_r"))*.5-anchor("vaginal")
	posterior.y=0.
	if posterior.length_squared()<=.0001:posterior=-_model_basis().z
	if posterior.length_squared()<.0001:return Vector3.FORWARD
	return posterior.normalized()

func _ray_distance(point:Vector3)->float:
	var origin:=camera.global_position
	var direction:=camera.project_ray_normal(camera.unproject_position(point))
	var to:=point-origin
	return (to-direction*to.dot(direction)).length()

func part_at(pixel:Vector2)->String:
	if camera==null:return ""
	var nearest:=""
	var best:=26.
	for kind in ["breast_l","breast_r","glute_l","glute_r"]:
		if core.bodies.is_empty():break
		var point:=anchor(kind)
		if camera.is_position_behind(point):continue
		var on_screen:=camera.unproject_position(point)
		var distance:=on_screen.distance_to(pixel)
		# S25 round 4: a nádega pega no mesmo raio que o seio (26 px). O
		# raio antigo (14 px, "só o centro dela a pega") era menor que um
		# dedo no aparelho (~25 px a 720 px de largura) e o toque caía no
		# arraste do corpo — "não é possível agarrar uma nádega". A
		# nádega divide espaço com o toque de quadril 1.3.5, mas o gesto
		# tenta o toque adulto primeiro e os dois produzem um press por
		# lado; o raio maior só converte mais da nádega em agarre por
		# lado em vez de arraste da pelve.
		var limit:=26.
		if distance<minf(best,limit) and _ray_distance(point)<.12:
			best=minf(best,limit)
			nearest=kind
	return nearest

func shaft_pixel_distance(pixel:Vector2)->float:
	if pivot==null or camera==null or tip==null:return 1e9
	if camera.is_position_behind(tip.global_position) and camera.is_position_behind(pivot.global_position):return 1e9
	var tip_px:=camera.unproject_position(tip.global_position)
	var base_px:=camera.unproject_position(pivot.global_position)
	return pixel.distance_to(Geometry2D.get_closest_point_to_segment(pixel,tip_px,base_px))

func _penis_hit(pixel:Vector2)->bool:
	if pivot==null or camera==null:return false
	if camera.is_position_behind(tip.global_position) and camera.is_position_behind(pivot.global_position):return false
	if not pivot.visible:
		# A peça some quando a lente olha para cima (HIDE_UP), mas o tip
		# continua no quadro: o toque vale se o tip estiver na tela
		# (R4/C9 — trade-off da R3: a câmera oral a 24 q após rear+chair
		# fica abaixo da boca com lens_up 0,549 e o toque falhava embora
		# o ponto médio estivesse sobre a haste).
		var rect:=camera.get_viewport().get_visible_rect()
		if not rect.grow(34.).has_point(camera.unproject_position(tip.global_position)):return false
	return shaft_pixel_distance(pixel)<34.

## A haste ganha do corpo: o controle da peça é a prioridade desta etapa.
func begin_penis_touch(id:int,pixel:Vector2)->bool:
	if _penis_hit(pixel):return begin_grab(id,pixel)
	return begin_touch(id,pixel)

func begin_touch(id:int,pixel:Vector2)->bool:
	var part:=part_at(pixel)
	if part!="":
		touch_id=id
		touch_part=part
		touch_start=pixel
		touch_last=pixel
		touch_axis=_depth_axis()
		touch_pull=0.
		return true
	return false

func begin_grab(id:int,pixel:Vector2)->bool:
	if touch_id!=-99:return false
	touch_id=id
	touch_part=""
	touch_start=pixel
	touch_last=pixel
	touch_axis=_depth_axis()
	touch_pull=0.
	aim_grab=true
	aim_target=aim
	return true

func has_touch(id:int)->bool:
	return touch_id==id

func drag_touch(id:int,pixel:Vector2)->void:
	drag_penis(id,pixel)

func drag_penis(id:int,pixel:Vector2)->void:
	if id!=touch_id:return
	var delta:=pixel-touch_last
	touch_last=pixel
	if aim_grab:
		if _station() and zone_mode!="":
			# Nas posições com `pose` o eixo do arraste é o do agarrar:
			# a haste gira enquanto o corpo assenta e o eixo recomputado
			# a cada passo realimentava a mira (um arraste reto acumulava
			# ±20° e o `steer` tirava o tip da caixa oral em low_front).
			# Sem `pose` (oral/rear) o eixo recomputado fica: o arraste
			# ali move o corpo pelo grip/`_lean` e o eixo fixo mudava a
			# trajetória da pelve a ponto de derrubar a cadeira (R4/C9).
			var depth_axis:=touch_axis if (_pose_active() and touch_axis.length_squared()>.0001) else _depth_axis()
			if not _pose_active():
				# Ancora de orientacao (R6 parte 5 item (a)): ver `drag_anchor`.
				if drag_anchor.length_squared()<.0001 or Engine.get_physics_frames()-drag_anchor_frame>=60:
					drag_anchor=touch_axis if touch_axis.length_squared()>.0001 else depth_axis
				elif depth_axis.dot(drag_anchor)<0.:
					depth_axis=drag_anchor
				drag_anchor_frame=Engine.get_physics_frames()
			var forward_px:=delta.dot(depth_axis)
			var view_h:float=maxf(camera.get_viewport().get_visible_rect().size.y*.22,90.) if camera!=null else 120.
			var gain:float=_max_insert()/view_h
			if manual_insert==0. and not manual_override:
				manual_insert_target=clampf(oral_feed if _posed() else auto_insert,0.,_max_insert())
				manual_insert=manual_insert_target
			manual_insert_target=clampf(manual_insert_target+forward_px*gain*friction_gain(),0.,_max_insert())
			manual_override=true
			# S25 feedback item 1: na estacao a peca so vai em reta ao
			# alvo. O componente lateral do arraste NAO vira mira aqui:
			# um arraste reto acumulava ±20-30 deg de aim (o eixo
			# recomputado a cada passo realimentava o `steer`) e a haste
			# saia do eixo do alvo (ate ~42 deg de aim, haste ate ~90
			# deg fora da reta tip->alvo, medido no
			# s25_piece_lateral_test). A mira livre continua existindo
			# fora da estacao (ramo `else` abaixo, codificado no
			# adult_present_test) — la nao ha alvo para desviar.
			aim_target=Vector2.ZERO
			aim=Vector2.ZERO
		else:
			aim_target=Vector2(clampf(aim_target.x+delta.x*AIM_GAIN,-AIM_LIMIT.x,AIM_LIMIT.x),clampf(aim_target.y+delta.y*AIM_GAIN,-AIM_LIMIT.y,AIM_LIMIT.y))
		return
	if touch_part!="":
		touch_pull=clampf((pixel-touch_start).length()/85.,0.,1.)
		return

## Arrastar para longe do corpo aprofunda; para junto do corpo afasta.
func _depth_axis()->Vector2:
	var host:Vector2=camera.get_viewport().get_visible_rect().size*.5
	var kind:=_nearest_kind()
	if kind=="" and zone_mode!="":kind="breast" if zone_mode=="chest" else zone_mode
	if kind!="":host=camera.unproject_position(anchor(kind)) if kind!="breast" else camera.unproject_position((anchor("breast_l")+anchor("breast_r"))*.5)
	if _station() and pivot!=null and tip!=null and not camera.is_position_behind(tip.global_position):
		var tip_px:=camera.unproject_position(tip.global_position)
		var base_px:=camera.unproject_position(pivot.global_position) if not camera.is_position_behind(pivot.global_position) else tip_px+Vector2(0.,80.)
		var shaft:=tip_px-base_px
		if shaft.length_squared()>16.:return shaft.normalized()
	var base_fallback:Vector2=camera.unproject_position(pivot.global_position) if pivot!=null and not camera.is_position_behind(pivot.global_position) else touch_start
	# Sem toque ativo o `touch_start` e residuo do toque anterior: em
	# low_front a haste fica de frente para a camera (3,3 px na tela, o
	# ramo da haste nao dispara) e o fallback apontava da boca para o
	# ponto do OUT da oral — 22,8° fora do eixo do agarrar. O arraste
	# reto entao virava mira (aim -15°) e o tip acabava 48 mm ao lado
	# da boca (R6/D2). Sem toque, o ponto de partida e a base da peca,
	# que esta na tela e e atual — o eixo fica a ~1° do eixo do agarrar.
	# Com toque ativo o `touch_start` e o do toque atual e se mantem.
	var axis:Vector2=(host-base_fallback) if touch_id==-99 else ((host-touch_start) if host.distance_to(touch_start)>8. else (host-base_fallback))
	return axis.normalized() if axis.length_squared()>.0001 else Vector2(0.,-1.)

func _set_part_morph(part:String,value:float)->void:
	var names:=CHEST_MORPHS if part.begins_with("breast") else HIP_MORPHS
	for name in names:
		if morph_cache.has(name):ease_morphs[name]=value

func _clear_part_morphs()->void:
	for name in CHEST_MORPHS+HIP_MORPHS:ease_morphs[name]=0.

func end_touch(id:int,commit:=true)->void:
	if id!=touch_id:return
	touch_id=-99
	touch_part=""
	aim_grab=false
	_clear_part_morphs()
	_restore_scale("chest")
	_restore_scale("pelvis")

func cancel_touch()->void:
	if touch_id==-99:return
	touch_id=-99
	touch_part=""
	aim_grab=false
	_clear_part_morphs()
	_restore_scale("chest")
	_restore_scale("pelvis")

func touching()->bool:
	return touch_id!=-99

## A posição da cena diz qual zona é a principal. A âncora correspondente fica
## mais larga e rende mais; as outras continuam aceitando o jogador forçar.
func set_zone(kind:String)->void:
	var before:=zone_mode
	zone_mode=kind if kind in ["oral","vaginal","chest"] else ""
	if before!=zone_mode:
		manual_insert=0.
		manual_insert_target=0.
		manual_override=false
		auto_insert=0.
		auto_stroke=0.
		auto_idle=0.
		auto_near=0.
	if zone_mode=="":
		spread=0.
		jiggle_phase=0.
		ease_morphs.erase("hip_press")
	if before=="oral" and zone_mode!="oral":
		auto_near=0.
		auto_nudge=0.
		auto_lick=0.
		auto_hold=0.
		eye_shut=0.
		chest_jiggle=0.
		chest_jiggle_value=0.
		oral_feed=0.
		oral_stroke=0.
		oral_inside=0.
		oral_gape=0.
		if saliva!=null:saliva.emitting=false
	if before=="vaginal" and zone_mode!="vaginal":_restore_scale("pelvis")

func _zone_matches(kind:String)->bool:
	return zone_mode=="oral" and kind=="oral" or zone_mode=="vaginal" and kind=="vaginal"

func _zone_radius(kind:String)->float:
	if zone_mode=="":return ZONE_RADIUS
	if _favored(kind):
		if zone_mode=="oral":return ZONE_RADIUS*1.8
		if zone_mode=="chest":return ZONE_RADIUS*1.6
		return ZONE_RADIUS*1.45
	return ZONE_RADIUS*.92

## A zona do peito entra só no alcance. A taxa de satisfação continua em `_zone_matches`.
func _favored(kind:String)->bool:
	if _zone_matches(kind):return true
	return zone_mode=="chest" and (kind=="breast" or kind.begins_with("breast"))

func _overlap_kind()->String:
	var tip_point:=tip.global_position
	var best:=""
	var best_distance:=INF
	for body in sensor.get_overlapping_bodies():
		var role:Variant=core.bodies.find_key(body)
		if role==null:continue
		var kind:=""
		if role=="head":kind="oral"
		elif role=="pelvis":kind="vaginal"
		elif role=="chest":kind="breast"
		if kind=="":continue
		var distance:=tip_point.distance_to(anchor(kind))
		if _zone_matches(kind) or (zone_mode=="chest" and kind=="breast"):distance*=.6
		if distance<best_distance:
			best_distance=distance
			best=kind
	return best

func _zone(kind:String)->Dictionary:
	# S25 round 4: os seios medem no quadro do PEITO, como `anchor()` —
	# o local dos seios é do peito nas duas personagens (Y≈0, Z=frente
	# do peito). O `role` antigo ("pelvis" para breast_l/r, só "breast"
	# caía no peito) interpretava o mesmo local no osso da pelve e o
	# ponto caía na altura da pelve, atrás (y=0,969, z=−0,144 em
	# chest_close) — a peça encaixada no decote media lateral 0,206 m
	# de um ponto que não é o seio, e o contato nunca lia breast_l/r.
	# A zona "chest" (a que `_nearest_kind` devolve)
	# é o mesmo ponto médio dos seios.
	if kind=="chest":kind="breast"
	var role:="head" if kind=="oral" else ("chest" if kind=="breast" or kind.begins_with("breast") else "pelvis")
	var id:int=int(core.ids.get(role,-1))
	if id<0:return {}
	var local:Vector3=oral_local if kind=="oral" else _anchor_local(kind)
	var frame:=_bone_frame(role)
	# Eixo para dentro da cavidade/região, no mundo:
	# - oral: face aponta +Z em head, então para dentro é -head.z
	# - vaginal na BUBUROSTO: pelvis +Y aponta para baixo/fora, então para dentro é -pelvis.y
	# - vaginal na Burnice: o canal vai do introitus para o interior da
	#   pelve, isto é +pelvis.y (dot 0,978 com introitus→origem da pelve,
	#   medido na malha; a âncora dela fica a -pelvis.y, então o para
	#   dentro é o oposto — mesma regra das duas, sinal trocado)
	# - seios na BUBUROSTO e na Burnice: frente do peito é +chest.z, então para dentro é -chest.z
	# - Rosé legada: frente é -Z do osso (salvo head, cuja face também é +Z);
	#   vaginal para dentro é -pelvis.z, seios para dentro é +chest.z
	var inward:Vector3
	if kind=="oral":
		inward=-frame.basis.z.normalized()
	elif _is_buburosto():
		inward=-frame.basis.y.normalized() if kind=="vaginal" else -frame.basis.z.normalized()
	elif _is_burnice():
		inward=frame.basis.y.normalized() if kind=="vaginal" else -frame.basis.z.normalized()
	elif kind=="vaginal":
		# O +pelvis.z apontava para trás, para fora: a profundidade
		# vaginal da Rosé media "atrás da âncora" como "dentro" — arraste
		# invertido, flex para fora, nascer-dentro (R4/C9, medido).
		inward=-frame.basis.z.normalized()
	else:
		inward=frame.basis.z.normalized()
	var point:Vector3=frame*(local*core.leg)
	var offset:=tip.global_position-point
	var lateral:=(offset-inward*offset.dot(inward)).length()
	var up_offset:float=offset.dot(frame.basis.y.normalized())
	var side_offset:float=offset.dot(frame.basis.x.normalized())
	return {"kind":kind,"role":role,"local":local,"point":point,"forward":inward,"depth":offset.dot(inward),"lateral":lateral,"up":up_offset,"side":side_offset}

func stimulate(kind:String,depth_m:float,dt:float)->void:
	if ejaculation>0.:return
	var rate:=RATE_BASE+clampf(depth_m/ZONE_DEPTH,0.,1.)*RATE_DEPTH
	if kind=="oral":rate*=1.15
	elif kind=="breast":rate*=.9
	if _zone_matches(kind):rate*=1.25
	rate*=clampf(.55+speed*6.,.55,1.7)
	if _is_burnice():
		var felt:=friction_mu(kind)*clampf(float(dent_values.get(_friction_key(kind) if _friction_key(kind) in ["oral","vaginal","breast"] else "glute",0.))/DENT_CAP,0.,1.)
		rate*=1.+felt
	satisfaction=minf(100.,satisfaction+rate*dt)
	if satisfaction>=100.:_ejaculate()

func _ejaculate()->void:
	ejaculation=1.30
	climax=CLIMAX_TIME
	climax_age=0.
	shudder=1.
	spurt_clock=0.
	flash=1.
	satisfaction=100.
	spray.restart()
	spray.emitting=true
	_cum_burst()
	satisfaction_full.emit()
	ejaculated.emit()

## R5 (D2/D3): a peca e contida pela consulta compartilhada — o corpo nao e
## puxado para ela. Varredura do segmento do tip por subpassos (d) + clamp
## do deslocamento por tick no movimento continuo + empurrao da haste para
## fora do volume bloqueador. A troca de posicao e um corte (a peca e cravada
## na nova estacao) e isenta a varredura no tick do corte; o clamp so vale
## depois de assentar, para nao brigar com o deslizamento da estacao/camera.
func _resolve_reset()->void:
	_resolve_ready=false
	_resolve_position_id=""
	# Soltar a peca e um corte para a boca: o contato oral some de uma vez
	# e a boca relaxa no mesmo tick (o teste de climax oral mede isso).
	# So a boca limpa aqui — os morphs de peito/quadril/vagina decaem
	# devagar (7 mm/s) como antes: eles alimentam o envelope (a pele
	# morfada e lida no refit), e limpa-los de uma vez mudava o apoio do
	# corpo (a BUBUROSTO ia 0->2 falhas). A boca (labios) quase nao pesa
	# no envelope da cabeca.
	dent_values.erase("oral")

func _resolve_piece()->void:
	dent_targets.clear()
	if camera==null or pivot==null or tip==null:return
	if game==null or game.get("cloth")==null:return
	if game.cloth.envelope.volumes.is_empty():return
	# Fora da estacao e presa a camera, a peca acompanha a lente: o clamp
	# brigaria com a camera. O contato so acontece na estacao.
	if not _station():return
	var t0:=Time.get_ticks_usec()
	# O eixo da cavidade e o approach da estacao (a peca e alinhada a ele
	# por _place_attached). Fora da estacao a peca nao esculpe o
	# proprio corredor: o eixo e o inward anatomico.
	var axis:=Vector3.ZERO
	if _station():
		axis=-pivot.global_transform.basis.z.normalized()
	var shapes:=ContactQuery.build(self,axis)
	var desired:=tip.global_position
	var position_id:=""
	if game.get("positions")!=null and game.positions!=null:
		position_id=str(game.positions.id)
	if not _resolve_ready or _resolve_position_id!=position_id:
		_resolve_ready=true
		_resolve_position_id=position_id
		_resolve_prev_tip=desired
		_finish_resolve(t0)
		return
	# Contencao (varredura + empurrao) so na estacao e so num alvo com
	# cavidade (oral/vaginal): ali a peca esta dentro de um tubo e nao
	# pode atravessar o corpo. No peito (chest) nao ha cavidade — o
	# contato com a superficie E o ponto do chest_close — e bloquear ali
	# empurrava a peca para longe da zona (vao 0,357). Fora da estacao
	# a peca e movida pelo usuario em direcao ao corpo e PRECISA
	# atravessar o envelope para chegar ao portal (a entrada manual) —
	# bloquear ali quebra a entrada (regressao medida: entry 0->3).
	# Fora da estacao e no peito so vale o clamp do passo (o orcamento
	# de velocidade do arraste).
	var zone_target:=String(shapes.get("target",""))
	var cavity_target:bool=zone_target in ["oral","vaginal"]
	var clamped:=desired
	var sweep_blocked:=false
	# Entrada: se o tip desejado ja esta na boca do portal (profundidade
	# > 0 ao longo do inward e lateral dentro do raio do portal + o raio
	# do tip), o movimento e a entrada pelo portal — nao a travessia do
	# corpo. A varredura nao bloqueia. O teste e pelo portal (inward),
	# nao pelo tubo do approach: o arraste entra ao longo do inward, e o
	# tubo do approach (50° fora) nao cobre o caminho — bloquear ali
	# deixava o tip 10 mm curto em low_front e quebrava a insercao manual.
	# O clamp do passo continua valendo.
	var entering:=false
	var portal:Dictionary=shapes.get("portal",{})
	if cavity_target and not portal.is_empty():
		var anchor:Vector3=portal["center"]
		var inward:Vector3=portal["normal"]
		var rel:Vector3=desired-anchor
		var dep:float=rel.dot(inward)
		var lat:float=(rel-inward*dep).length()
		var tube:float=float(Dictionary(shapes.get("cavity",{})).get("radius",0.0))
		if _is_burnice() and tube>0.0:
			# Só conta como entrada quando o centro cabe no canal aberto.
			entering=dep>-0.008 and lat+ContactQuery.TIP_RADIUS<=tube+0.003
		else:
			entering=dep>0.0 and lat<float(portal.get("radius",0.0))+ContactQuery.TIP_RADIUS
	if cavity_target and not entering:
		var sweep:=ContactQuery.sweep_segment(_resolve_prev_tip,desired,ContactQuery.TIP_RADIUS,shapes)
		if sweep["blocked"]:
			sweep_blocked=true
			clamped=Vector3(sweep["point"])
			if float(sweep["t"])<=0.0:
				# O tip ja nasce penetrando: sai ao longo da normal, limitado
				# ao orcamento por tick — despenetracao continua, sem salto.
				var hit:Dictionary=sweep["hit"]
				var pen:float=minf(float(hit.get("penetration",0.)),ContactQuery.STEP_BUDGET)
				clamped=_resolve_prev_tip+Vector3(hit.get("normal",Vector3.UP))*pen
	if not sweep_blocked:
		# Movimento livre rapido: clamp do deslocamento por tick, so depois
		# de assentar (durante a transicao a estacao/camera deslizam).
		var settled:bool=game==null or game.get("transition_from")==null or game.transition_from.is_empty()
		if settled:
			var delta:=desired-_resolve_prev_tip
			if delta.length()>ContactQuery.STEP_BUDGET:
				contact_resolve_clamped+=1
				clamped=_resolve_prev_tip+delta.normalized()*ContactQuery.STEP_BUDGET
	if not clamped.is_equal_approx(desired):
		pivot.global_position+=clamped-desired
	# Haste: amostras tip->base contra a consulta; empurra o conjunto para
	# fora do volume bloqueador, limitado ao orcamento por tick. Cinco
	# amostras bastam: a haste tem ~0,20 m e o raio e 31 mm, entao as
	# esferas se sobrepoem.
	var tip_now:=tip.global_position
	var base:=pivot.global_position
	var deepest:=ContactQuery.query_point(tip_now,ContactQuery.TIP_RADIUS,shapes)
	var samples:=[
		{"p": tip_now, "r": ContactQuery.TIP_RADIUS},
		{"p": tip_now.lerp(base, .25), "r": ContactQuery.SHAFT_RADIUS},
		{"p": tip_now.lerp(base, .50), "r": ContactQuery.SHAFT_RADIUS},
		{"p": tip_now.lerp(base, .75), "r": ContactQuery.SHAFT_RADIUS},
		{"p": base, "r": ContactQuery.SHAFT_RADIUS},
	]
	for s in samples:
		var p:Vector3=s["p"]
		var r:float=s["r"]
		var hit2:=ContactQuery.query_point(p,r,shapes)
		if not hit2.is_empty() and (deepest.is_empty() or float(hit2["penetration"])>float(deepest["penetration"])):
			deepest=hit2
		# Dent (R5): o estiramento do portal e o raio da peca menos o raio
		# do portal em repouso, quando a amostra esta dentro da cavidade.
		# Desligado (dent_enabled=false), a consulta nao alimenta o dent
		# e os valores decaem a zero — a fisica nao muda (G7).
		var target:=String(shapes.get("target",""))
		if dent_enabled and target in ["oral","vaginal"] and ContactQuery.cavity_depth(p,r,shapes)>=0.0:
			var portal_r:float=float(Dictionary(shapes.get("portal",{})).get("radius",0.))
			var stretch:float=r-portal_r
			if stretch>float(dent_targets.get(target,0.)):
				dent_targets[target]=stretch
	# Dent de pressao: o tip desejado (antes do clamp) dentro de um volume
	# de regiao e o quanto a peca empurraria o tecido — a haste real fica
	# na superficie, o morph mostra a pressao pretendida. O gradiente
	# importa (um toque leve nao e um empurrao fundo), por isso a consulta
	# e no desejado e nao no primeiro ponto bloqueado da varredura.
	var press:=ContactQuery.query_point(desired,ContactQuery.TIP_RADIUS,shapes)
	if dent_enabled and not press.is_empty():
		var region:=String(press.get("region",""))
		var pen:float=float(press.get("penetration",0.))
		if region.begins_with("breast"):
			dent_targets["breast"]=maxf(float(dent_targets.get("breast",0.)),pen)
		elif region.begins_with("glute"):
			dent_targets["glute"]=maxf(float(dent_targets.get("glute",0.)),pen)
		elif region=="chest":
			dent_targets["breast"]=maxf(float(dent_targets.get("breast",0.)),pen)
	# Empurrao da haste so na estacao e so num alvo com cavidade (ver acima):
	# solta, a haste pode encostar no envelope no caminho do portal; no
	# peito, o contato e a apresentacao. E nunca enquanto `entering`: com o
	# tip desejado na boca do portal a estacao esta levando a peca para
	# dentro da cavidade, e o empurrao brigava com ela — medido em R6-1b
	# (prone re-mirado: tip 130 mm fora do eixo, empurrado 480/480 ticks,
	# e o clamp de 25 mm/tick nao conseguia traz-lo de volta). Sem o
	# empurrao, o clamp traz o tip de volta a 25 mm/tick e continua sendo
	# o limite de velocidade do retorno; a varredura ja e pulada em `entering`.
	if not deepest.is_empty() and cavity_target and not entering:
		var normal:Vector3=Vector3(deepest["normal"])
		if normal.length_squared()<0.000001:normal=Vector3.UP
		normal=normal.normalized()
		var out:float=minf(float(deepest["penetration"]),ContactQuery.STEP_BUDGET)
		var slide:=Vector3.ZERO
		if _is_burnice() and not portal.is_empty():
			var toward:Vector3=Vector3(portal["center"])-tip.global_position
			var tangent:Vector3=toward-normal*toward.dot(normal)
			var room:float=maxf(ContactQuery.STEP_BUDGET-out,0.)
			if tangent.length()>0.001 and room>0.:
				slide=tangent.normalized()*minf(tangent.length(),room)
		pivot.global_position+=normal*out+slide
	if _is_burnice() and speed>0.02:
		for region in dent_targets.keys():
			var n:float=float(dent_targets[region])
			dent_targets[region]=n+friction_mu(region)*n*clampf(speed/.25,0.,1.)
	_resolve_prev_tip=tip.global_position
	_finish_resolve(t0)

func _finish_resolve(t0:int)->void:
	var us:=Time.get_ticks_usec()-t0
	contact_us_sum+=us
	contact_us_count+=1
	contact_resolve_us_max=maxi(contact_resolve_us_max,us)

func step(dt:float)->void:
	if camera==null:return
	var moved:=0.
	if _station():
		var adv:=manual_insert+(oral_stroke if _posed() else auto_stroke)
		moved=absf(adv-last_station_advance)+(aim-last_station_aim).length()*.004
		last_station_advance=adv
		last_station_aim=aim
		var world_point:=tip.global_position
		tip_velocity=tip_velocity.lerp((world_point-last_tip)/maxf(dt,.001),clampf(dt*9.,0.,1.))
		last_tip=world_point
	else:
		var moved_point:=_lens_transform()*tip.position
		moved=moved_point.distance_to(last_tip)
		tip_velocity=tip_velocity.lerp((moved_point-last_tip)/maxf(dt,.001),clampf(dt*9.,0.,1.))
		last_tip=moved_point
	speed=lerpf(speed,moved/maxf(dt,.001),.25)
	climax=maxf(0.,climax-dt)
	# O acompanhamento da cabeça cresce com a profundidade e a velocidade reais.
	var follow_want:=0.
	if contact=="oral":follow_want=clampf(.25+clampf(depth/ZONE_DEPTH,0.,1.)*.55+clampf(speed*.9,0.,.60),0.,1.)
	oral_follow=move_toward(oral_follow,follow_want,dt*FOLLOW_EASE)
	# S25 round 4 (decisão do dono): com o olhar solto ("Soltar olhar",
	# observation.detached) a peça some — o sexo só ocorre se uma posição
	# for escolhida. A visibilidade vive aqui, recalculada a cada passo:
	# `step()` sobrescreve `pivot.visible` todo tick, então esconder só
	# em `release()` seria desfeito no tick seguinte.
	if pivot!=null:pivot.visible=not _viewing_free() and not ((-_lens_transform().basis.z).y>HIDE_UP)
	if ejaculation>0.:
		ejaculation=maxf(0.,ejaculation-dt)
		spurt_clock-=dt
		if spurt_clock<=0.:
			spurt_clock=SPURT_GAP
			spray.restart()
		if ejaculation==0.:
			satisfaction=0.
			contact=""
			spray.emitting=false
	aim=aim.lerp(aim_target,clampf(dt*AIM_EASE,0.,1.))
	manual_insert=lerpf(manual_insert,manual_insert_target,clampf(dt*GRAB_EASE,0.,1.))
	_place_attached()
	_resolve_piece()
	depth=0.
	var found:=""
	if ejaculation<=0.:
		found=_attached_contact(dt)
	contact=found
	_oral_feeding(dt)
	_auto_insertion(dt)
	var settling:bool=_station() and game!=null and game.get("transition_from")!=null and not game.transition_from.is_empty() and touch_id==-99 and manual_insert<=.005
	if contact!="" and not settling:
		# Só rende depois que a peça está efetivamente dentro do volume alvo.
		# Em posição com `pose` o estímulo ocioso também não conta (hotfix
		# 1.4.9.2): sem ele a satisfação subia sozinha no peito e as reações
		# arrastavam a pelve atrás do jogador. Agir (`acting`/vaivém) libera.
		var stroking:=speed>.02 or touch_id!=-99
		if _real_contact(contact) and ((not _pose_active()) or stroking):stimulate(contact,depth,dt)
		elif ejaculation<=0.:satisfaction=maxf(0.,satisfaction-DECAY*dt*.5)
	elif ejaculation<=0.:satisfaction=maxf(0.,satisfaction-DECAY*dt)
	if touch_id!=-99 and touch_part!="":_drag_part(dt)
	var target_erection:=1. if ejaculation>0. else clampf(satisfaction/100.,0.,1.)
	if absf(erection-target_erection)>.001:
		erection=move_toward(erection,target_erection,ERECTION_RATE*dt)
		_erect()
	if contact=="":lean=move_toward(lean,0.,dt)
	if bar!=null:bar.value=satisfaction
	if depth_bar!=null:
		depth_bar.visible=touch_id!=-99 and aim_grab
		depth_bar.value=clampf(depth/ZONE_DEPTH,0.,1.)*100.
	if flash>0.:
		flash=maxf(0.,flash-dt*2.)
		bar.modulate=Color(1.,1.-flash*.45,1.-flash*.35,1.)
	elif bar!=null:bar.modulate=Color.WHITE
	_shudder(dt)
	_breathing(dt)
	_chest_jiggle(dt)
	_position_pose(dt)
	_position_look(dt)
	_presentation(dt)
	_autonomy(dt)
	_cum_step(dt)
	_reactions(dt)
	_saliva_step(dt)
	_follow_oral_grip(dt)
	_burnice_head_limit()
	_burnice_chin_up(dt)
	_burnice_prone_face(dt)

func _burnice_head_limit()->void:
	if not _is_burnice() or game==null or core==null or game.profile==null:return
	# Oral yaw has to stay at the neck's 40° stop. Wider than that, the
	# chin-up pull walks the head around yaw and the pitch leaves -30.
	# Prone needs the wider stop: yaw 40 still points the face at the floor.
	var want:=110. if str(game.positions.id)=="prone" else 40.
	if absf(game.profile.head_limit.y-want)<1. and absf(core.profile.head_limit.y-want)<1.:return
	var lim:=Vector3(28.,want,15.)
	game.profile.head_limit=lim
	if game.get("solver")!=null and game.solver.profile!=null:
		game.solver.profile.head_limit=lim
	core.profile.head_limit=lim
	core.update_limits("head")

func _burnice_chin_up(dt:float)->void:
	if not _is_burnice() or game==null:return
	if str(game.positions.id)!="low_front":return
	if _form_head_owns():return
	if core==null:return
	var id_b:int=int(core.ids.get("head",-1))
	if id_b<0:return
	var local_b:Vector3=Vector3(0.,.16,0.)*float(core.leg)
	var crown_b:Vector3=_bone_point("head",local_b)
	var face_axis:Vector3=_bone_frame("head").basis.z.normalized()
	var head_x:Vector3=_bone_frame("head").basis.x.normalized()
	var chest_x:Vector3=_bone_frame("chest").basis.x.normalized()
	# Crown along -face is a pitch torque (chin up). A chest-axis pull
	# rolls the neck onto the stop and the yaw walks off.
	var back:Vector3=-face_axis*.12*float(core.leg)+Vector3.UP*.02*float(core.leg)
	core.apply_grip("head",local_b,crown_b+back,dt)
	# Nose along head +X is a yaw torque with no pitch. Chest X is not
	# head X once the neck is pitched, and that mix killed the chin.
	var yaw_err:float=face_axis.dot(chest_x)
	if absf(yaw_err)<.02:return
	var nose_l:Vector3=Vector3(0.,.02,.10)*float(core.leg)
	var nose:Vector3=_bone_point("head",nose_l)
	var fix:Vector3=-head_x*clampf(yaw_err,-.35,.35)*.04*float(core.leg)
	core.apply_grip("head",nose_l,nose+fix,dt)

func _burnice_prone_face(dt:float)->void:
	if not _is_burnice() or game==null or str(game.positions.id)!="prone":return
	if core==null:return
	var face_up:float=_bone_frame("head").basis.z.dot(Vector3.UP)
	if face_up>=0.02:return
	var id:int=int(core.ids.get("head",-1))
	if id<0:return
	# Negative yaw is the side that lifts the face. Stop at horizontal
	# so the pull does not wind past the joint and flip the head.
	var local:Vector3=Vector3(.12,0.,0.)*float(core.leg)
	var at:Vector3=_bone_point("head",local)
	var yaw:Vector3=_bone_frame("head").basis.z.normalized()
	core.apply_grip("head",local,at+yaw*.06*float(core.leg),dt)

func _oral_box_ok(zone:Dictionary,scale_lim:=1.)->bool:
	if zone.is_empty():return false
	var up:=float(zone.get("up",0.))
	var side:=absf(float(zone.get("side",0.)))
	var lim_scale:=scale_lim*maxf(core.leg,.5)
	return up<=ORAL_UP_LIMIT*lim_scale and up>=-ORAL_DOWN_LIMIT*lim_scale and side<=ORAL_SIDE_LIMIT*lim_scale

func _zone_ok(kind:String,zone:Dictionary)->bool:
	if zone.is_empty():return false
	if zone.depth<=-.12 or zone.depth>=ZONE_DEPTH+.06:return false
	if kind=="oral":return _oral_box_ok(zone,1.35)
	return zone.lateral<_zone_radius(kind)

## Introdução: a peça nasce fora dos lábios e só desliza para dentro quando
## a personagem inicia a ação (autonomia ou movimento) ou o jogador arrasta.
func _oral_feeding(dt:float)->void:
	# O passeio não acumula vaivém. O avanço fica onde o quadro foi solto.
	# Na estacao o olho livre nao zera a alimentacao (R3): a peca fica.
	if _viewing_free() and not _station():return
	var zone:Dictionary=_zone("oral") if zone_mode=="oral" else {}
	oral_inside=float(zone.get("depth",0.))
	var want_feed:=0.
	var acting:=_character_acting()
	if acting and manual_override and manual_insert_target<=.005:manual_override=false
	# Arraste para fora (R4/H-P4-2 fraco, medido): com a peça fora da boca
	# e o gesto solto, o manual não segura mais nada — depth -0,055, sat
	# 10,47→3,47, feed 0 com auto_idle 2,86. A autonomia retoma a partir
	# da profundidade medida. Com a peça dentro o manual continua
	# carregando o avanço (arraste fundo: depth 0,068, sat sobe).
	if manual_override and not touching() and not zone.is_empty() and float(zone.get("depth",0.))<ORAL_ENTRY:
		manual_override=false
	var pose_ready:bool=game==null or game.get("transition_from")==null or game.transition_from.is_empty()
	var auto_ready:bool=pose_ready and not manual_override and (acting or auto_idle>=AUTO_DELAY)
	if zone_mode=="oral" and contact=="oral" and ejaculation<=0. and auto_ready:
		want_feed=ORAL_FEED_MAX
	oral_feed=move_toward(oral_feed,want_feed,dt*(ORAL_FEED_RATE if want_feed>oral_feed else ORAL_FEED_BACK))
	oral_stroke_phase+=dt*ORAL_STROKE_RATE
	# O vaivém só acorda depois de metade da entrada, para a chegada ser limpa.
	var moving:=clampf((oral_feed-ORAL_FEED_MAX*.45)/ORAL_FEED_MAX,0.,1.)
	oral_stroke=sin(oral_stroke_phase)*ORAL_STROKE*moving
	# No oral preso, a cabeça da personagem acompanha a profundidade da peça sem
	# empurrar para fora da linha da boca.
	if _posed() and contact=="oral" and _oral_box_ok(zone,1.0):
		oral_inside=float(zone.get("depth",0.))

## Inserção automática por ação/animação da personagem nas posições de estação
## fora da oral embutida (low_front, rear, chair, prone, stand_lean).
func _auto_insertion(dt:float)->void:
	# Na estacao o olho livre nao zera a insercao (R3): a peca fica.
	if not _station() or _posed():
		auto_insert=move_toward(auto_insert,0.,dt*ORAL_FEED_BACK)
		auto_stroke=move_toward(auto_stroke,0.,dt*ORAL_FEED_BACK)
		return
	var acting:=_character_acting()
	if acting and manual_override and manual_insert_target<=.005:manual_override=false
	# Mesmo reset por profundidade medida (R4/H-P4-2 fraco): a peça fora
	# da zona e o gesto solto liberam a inserção automática.
	if manual_override and not touching() and zone_mode in ["oral","vaginal"]:
		var z:Dictionary=_zone(zone_mode)
		var entry:float=ORAL_ENTRY if zone_mode=="oral" else VAGINAL_ENTRY
		if not z.is_empty() and float(z.get("depth",0.))<entry:
			manual_override=false
	var pose_ready:bool=game==null or game.get("transition_from")==null or game.transition_from.is_empty()
	var want_auto:=0.
	if zone_mode in ["oral","vaginal"] and pose_ready and not manual_override and not touching() and ejaculation<=0. and (acting or auto_idle>=AUTO_DELAY):
		var target_past:=.052 if zone_mode=="oral" else .055
		want_auto=_pose_standoff()+target_past
	auto_insert=move_toward(auto_insert,want_auto,dt*(AUTO_INSERT_RATE if want_auto>auto_insert else ORAL_FEED_BACK))
	auto_stroke_phase+=dt*AUTO_STROKE_RATE
	var standoff:=maxf(_pose_standoff(),.02)
	var active:=clampf((auto_insert-standoff*.7)/maxf(standoff,.02),0.,1.)
	auto_stroke=sin(auto_stroke_phase)*AUTO_STROKE_AMP*active

## Contato efetivo dentro do volume alvo para contabilizar satisfação: a peça
## precisa estar inserida na cavidade (oral ou genital), nunca no ar à frente
## nem acima da boca (região dos olhos/nariz).
func _real_contact(kind:String)->bool:
	var zone:=_zone(kind)
	if zone.is_empty():return false
	if kind=="oral":
		if zone.depth<ORAL_ENTRY or zone.depth>=ZONE_DEPTH+.05:return false
		return _oral_box_ok(zone,1.0)
	elif kind=="vaginal":
		if zone.depth<VAGINAL_ENTRY or zone.depth>=VAGINAL_DEPTH_MAX:return false
	else:
		if zone.depth<=-.035 or zone.depth>=.12:return false
	return zone.lateral<_zone_radius(kind)*.8

## Encosta pelo sensor físico; se ele pega um órgão vizinho, a zona medida manda.
func _attached_contact(dt:float)->String:
	var kind:=_overlap_kind()
	if kind!="" and not _zone_ok(kind,_zone(kind)):kind=""
	if kind=="":
		var best:=""
		var best_lateral:=INF
		for candidate in _contact_kinds():
			var probe:=_zone(candidate)
			if not _zone_ok(candidate,probe):continue
			if probe.lateral>=_zone_radius(candidate)*.9 or probe.lateral>=best_lateral:continue
			best_lateral=probe.lateral
			best=candidate
		kind=best
	if kind=="":return ""
	var zone:=_zone(kind)
	if zone.is_empty():return ""
	# O tip pode ficar acima da boca antes de encaixar ou por mira manual:
	# bloqueia contato/satisfação se estiver na região do nariz/olhos.
	if kind=="oral" and not _oral_box_ok(zone,1.15):return ""
	depth=clampf(absf(zone.depth),0.,ZONE_DEPTH)
	# D2 (R5): o contato nao puxa o corpo para a peca. O grip de fechamento
	# saiu: a peca e contida pela consulta compartilhada (contact_query.gd
	# + _resolve_piece) e segue a ancora pela estacao. O que fica e o _lean
	# (a personagem seguindo a peca com a cabeca), que e acao dela, nao
	# correcao de contato. Historico: o grip de rear ja era peso 0 (R3); o
	# de oral puxava a cabeca 1,6x mais e a pelve derivava 4,9x (R5-1).
	_lean(kind,zone,dt)
	return kind

## Peça solta ou apresentada: o tip é medido contra a âncora mais próxima.
func _contact_kinds()->Array:
	var kinds:=["oral","vaginal","breast_l","breast_r"]
	if zone_mode=="chest":return ["breast","breast_l","breast_r","oral","vaginal"]
	# A zona da posição vai primeiro: em caso de empate, ela vence.
	if zone_mode in ["oral","vaginal"]:
		kinds.erase(zone_mode)
		kinds.push_front(zone_mode)
	return kinds

## Perto, o puxão trabalha inteiro; a 0,55 m ele cede para o puxão do corpo.
func _follow_near(zone:Dictionary)->float:
	return clampf(1.30-pivot.global_position.distance_to(zone.point)/.55,0.,1.)

## Inclinação da cabeça: a coroa é puxada para o eixo, sem escrever no osso.
## O ganho e a antecipação crescem com o movimento real, para a boca acompanhar.
func _lean(kind:String,zone:Dictionary,dt:float)->void:
	# Burnice oral stations. The reference already asks for -30°, but the
	# neck spring (~4 N·m against a 60° error) loses to the chin-down stop.
	# A crown pull along world up is parallel to the head's +Y and makes no
	# pitch moment. Pull the crown back along the face axis — that is the
	# moment that puts the chin on the request. low_front carries a pose
	# key, so this runs before the pose-active return below.
	if _is_burnice() and kind=="oral" and game!=null and str(game.positions.id)=="oral":
		# Ramped, and only once the mouth is in contact. A full pull from
		# the first frame walks yaw into the 40° stop and the pitch never
		# reaches the -30 request.
		if _form_head_owns():
			lean=move_toward(lean,0.,dt*LEAN_EASE)
			return
		var want_short:=1.
		lean=move_toward(lean,want_short,dt*LEAN_EASE)
		if lean<=.01:return
		var id_b:int=int(core.ids.get("head",-1))
		if id_b<0:return
		var local_b:Vector3=Vector3(0.,.16,0.)*float(core.leg)
		var crown_b:Vector3=_bone_point("head",local_b)
		var face_axis:Vector3=_bone_frame("head").basis.z.normalized()
		var back:Vector3=(-face_axis*.12+Vector3.UP*.02)*float(core.leg)
		core.apply_grip("head",local_b,crown_b+back*lean,dt*lean)
		return
	if _is_burnice() and kind=="oral" and game!=null and str(game.positions.id)=="low_front":
		lean=move_toward(lean,0.,dt*LEAN_EASE)
		return
	# REVERSAO R3 (C5): ver _attached_contact. O _lean e catraca por
	# desenho (o alvo e sempre a coroa + um offset para o tip): com o
	# olho solto ele arrastou a cabeca 0,197 m em 20 ciclos no hotfix.
	if _pose_active() or _viewing_free():
		lean=move_toward(lean,0.,dt*LEAN_EASE)
		return
	var want_lean:=1. if kind=="oral" else (.18 if zone_mode=="vaginal" else .45)
	lean=move_toward(lean,want_lean,dt*LEAN_EASE)
	if lean<=.01:return
	var id:int=int(core.ids.get("head",-1))
	if id<0:return
	var local:Vector3=Vector3(0.,.16,0.)*float(core.leg)
	var crown:Vector3=_bone_point("head",local)
	var toward:Vector3=(tip.global_position-crown).normalized()
	if toward.length_squared()<.0001:return
	var follow:=oral_follow if kind=="oral" else 0.
	var near:=_follow_near(zone) if kind=="oral" else 1.
	var lead:Vector3=(tip_velocity*.055*follow).limit_length(.035*core.leg)
	var gain:=.30+.16*follow*near
	# A posição já enquadra o tip; a cabeça não precisa correr atrás com força.
	if zone_mode!="":gain*=.55
	# Na estação o puxão por velocidade só devolve tremor, então ele sai e o
	# ganho fica mais macio.
	if _posed():
		lead=Vector3.ZERO
		gain*=.60
	core.apply_grip("head",local,crown+toward*.02*core.leg*lean+lead,dt*gain*lean)
	if kind=="oral" and not _posed():_oral_track(zone,dt)

## O queixo procura o eixo da haste. Dá torção lateral e vertical à boca para o
## tip não escapar no vaivém; só `apply_grip`, nada de osso.
func _oral_track(zone:Dictionary,dt:float)->void:
	if oral_follow<=.02:return
	# Fora da boca o puxão do corpo já leva a cabeça; o queixo só entra no encaixe.
	if clampf((zone.depth-.05)/.12,0.,1.)>.08:return
	var id:int=int(core.ids.get("head",-1))
	if id<0:return
	var local:Vector3=_jaw_local()
	var jaw:Vector3=_bone_point("head",local)
	var axis_origin:=pivot.global_position
	var axis:=-pivot.global_basis.z.normalized()
	var offset:=jaw-axis_origin
	var closest:=axis_origin+axis*offset.dot(axis)
	var near:=_follow_near(zone)
	core.apply_grip("head",local,jaw+(closest-jaw)*.34*oral_follow*near,dt*TRACK_GAIN*oral_follow*near)

## Zona mais próxima do tip (até 0,16 m): o eixo do arraste da haste.
func _nearest_kind()->String:
	var best:=""
	var best_distance:=INF
	for kind in ["oral","vaginal","breast_l","breast_r"]:
		var distance:=tip.global_position.distance_to(anchor(kind))
		if distance<.16 and distance<best_distance:
			best_distance=distance
			best=kind
	return best

func _drag_part(dt:float)->void:
	var opens:=clampf(pow(maxf(touch_pull,.001),.85),0.,1.)
	_set_part_morph(touch_part,touch_pull)
	if touch_part.begins_with("breast"):
		var side:=-1. if touch_part.ends_with("l") else 1.
		var point:=anchor(touch_part)
		var goal:=point-camera.global_basis.z*.060*opens+camera.global_basis.x*.020*side*opens
		core.apply_grip("chest",_anchor_local(touch_part)*core.leg,goal,dt*.8)
		_morph_scale("chest",Vector3(1.+opens*.09,1.,1.+opens*.14))
		_restore_scale("pelvis")
	else:
		var side:=-1. if touch_part.ends_with("l") else 1.
		var thigh:="thigh_l" if side<0 else "thigh_r"
		var point:=anchor(touch_part)
		var goal:=point+camera.global_basis.x*side*.105*opens-camera.global_basis.z*.030*opens
		core.apply_grip(thigh,Vector3.ZERO,goal,dt*.7)
		core.bodies.pelvis.apply_central_force(camera.global_basis.x*side*opens*18.)
		_morph_scale("pelvis",Vector3(1.+opens*.07,1.,1.+opens*.09))
		_restore_scale("chest")

func _mood(logical:String,value:float)->void:
	if face.has(logical):ease_morphs[face[logical]]=value

## Iniciativa under-desk. Com a posição oral ativa e o jogador parado, ela
## procura o tip, lambe de vez em quando e as mãos passam a segurar a haste.
## O gesto com intensidade corta tudo em poucos décimos.
func _autonomy(dt:float)->void:
	if _viewing_free():
		auto_near=move_toward(auto_near,0.,dt*AUTO_EASE)
		auto_nudge=move_toward(auto_nudge,0.,dt*AUTO_CUT_EASE)
		auto_lick=maxf(0.,auto_lick-dt/maxf(AUTO_LICK_TIME,.001))
		return
	var near:=0.
	var pose_near:=0.
	if zone_mode in ["oral","vaginal"]:
		var zone:=_zone(zone_mode)
		if not zone.is_empty():
			pose_near=_oral_near() if zone_mode=="oral" else clampf(1.-zone.point.distance_to(tip.global_position)/maxf(_zone_radius("vaginal")*2.2,.02),0.,1.)
			# Fora da faixa útil a vontade cai, mas não morre de vez.
			if zone.depth<-.12 or zone.depth>ZONE_DEPTH+.08:pose_near*=.45
			if zone.lateral>_zone_radius(zone_mode)*1.5:pose_near*=.55
			if zone_mode=="oral":near=pose_near
	auto_near=move_toward(auto_near,near,dt*AUTO_EASE)
	var push:=clampf((speed-AUTO_SPEED_CUT)/.22,0.,1.)
	if touching():push=maxf(push,.85)
	var calm:=1.-push
	var pose_ready:bool=not _station() or game==null or game.get("transition_from")==null or game.transition_from.is_empty()
	if pose_near>AUTO_NEAR and calm>.35 and pose_ready:
		auto_idle=minf(auto_idle+dt,AUTO_HOLD_TIME+2.)
	else:
		auto_idle=maxf(0.,auto_idle-dt*2.4)
		auto_lick_clock=0.
	if zone_mode!="oral":
		auto_nudge=move_toward(auto_nudge,0.,dt*AUTO_CUT_EASE)
		auto_lick=maxf(0.,auto_lick-dt/maxf(AUTO_LICK_TIME,.001))
		return
	auto_phase+=dt*(1.4+auto_idle*.8)
	# Pequenos avanços de cabeça em direção ao tip, em onda curta.
	var nudge_want:=auto_near*calm*(.55+.45*sin(auto_phase*2.3))
	auto_nudge=move_toward(auto_nudge,nudge_want,dt*(AUTO_EASE if calm>.35 else AUTO_CUT_EASE))
	if auto_lick>0.:auto_lick=maxf(0.,auto_lick-dt/AUTO_LICK_TIME)
	if near>AUTO_NEAR and calm>.5 and auto_idle>AUTO_DELAY:
		auto_lick_clock+=dt*calm
		if auto_lick_clock>=AUTO_LICK_GAP:
			auto_lick_clock=0.
			auto_lick=1.
	var hold_want:=calm if auto_idle>AUTO_HOLD_TIME and near>AUTO_NEAR+.05 else 0.
	# Burnice: head proximity used to cut the hold after the palm was already
	# on the shaft (one boot reached ~26 mm, then hold went to 0). Keep the
	# hold while her palm is on the tip. Do not block the rise — the oral
	# grip is what brings the palm in on the slow boot.
	if _is_burnice() and hold_want<=0. and auto_hold>0.05 and core!=null and core.bodies.has("palm_l"):
		var palm_at:Vector3=core.bodies.palm_l.global_position
		var near_tip:bool=tip!=null and palm_at.distance_to(tip.global_position)<=0.080
		var grip_at:Vector3=_oral_grip_point()
		var near_grip:bool=grip_at!=Vector3.ZERO and palm_at.distance_to(grip_at)<=0.080
		if near_tip or near_grip:
			hold_want=auto_hold
	auto_hold=move_toward(auto_hold,hold_want,dt*(AUTO_HOLD_EASE if hold_want>auto_hold else AUTO_HOLD_CUT))
	_auto_head(dt)

## O avanço e a lambida viram um puxão leve da coroa, somado ao `_lean`.
func _auto_head(dt:float)->void:
	if _form_head_owns():return
	if _is_burnice() and _posed():
		if auto_nudge<=.005 and auto_lick<=.005:return
		if zone_mode!="oral" or contact!="oral":return
		var id2:int=int(core.ids.get("head",-1))
		if id2<0:return
		var zone2:=_zone("oral")
		if zone2.is_empty():return
		var local2:Vector3=Vector3(0.,.135,0.)*core.leg
		var crown2:Vector3=_bone_point("head",local2)
		var toward2:Vector3=zone2.point+Vector3(0.,-.006,0.)*core.leg-crown2
		if toward2.length_squared()<.00001:return
		var push2:float=(.004*auto_nudge+.005*auto_lick)*core.leg
		core.apply_grip("head",local2,crown2+toward2.normalized()*push2,dt*(.12*auto_nudge+.16*auto_lick))
		return
	if auto_nudge<=.005 and auto_lick<=.005:return
	if zone_mode!="oral" or contact!="oral":return
	var id:int=int(core.ids.get("head",-1))
	if id<0:return
	var zone:=_zone("oral")
	if zone.is_empty():return
	var local:Vector3=Vector3(0.,.135,0.)*core.leg
	var crown:Vector3=_bone_point("head",local)
	var toward:Vector3=zone.point+Vector3(0.,-.012,0.)*core.leg-crown
	if toward.length_squared()<.00001:return
	var push:float=(.011*auto_nudge+.012*auto_lick)*core.leg
	core.apply_grip("head",local,crown+toward.normalized()*push,dt*(.22*auto_nudge+.34*auto_lick))

## Balanço dos seios: achatamento leve em X/Y que segue o vaivém e a lambida.
## Composto junto do repouso, do volume do toque e da respiração.
func _chest_jiggle(dt:float)->void:
	var want:=0.
	if zone_mode=="oral" and contact=="oral":
		var deep:=clampf(depth/ZONE_DEPTH,0.,1.)
		want=clampf(.18+clampf(speed*1.5,0.,.62)+deep*.30+auto_lick*.30,0.,1.)
		want*=clampf(.35+satisfaction*.0065,0.,1.)
	chest_jiggle=move_toward(chest_jiggle,want,dt*3.2)
	jiggle_phase+=dt*(5.2+clampf(speed,0.,1.5)*6.)
	jiggle_swing=sin(jiggle_phase)*chest_jiggle*JIGGLE_MAX
	chest_jiggle_value=jiggle_swing
	if int(core.ids.get("chest",-1))>=0:_compose_scale("chest")

## Atraso visual do peito e do quadril. O Active Body continua a ser o
## motor: isto só escreve morphs que já existem, e volta a zero parado.
func _soft_secondary(_dt:float)->void:
	if core==null or not core.bodies.has("chest") or not core.bodies.has("pelvis"):return
	var chest:Vector3=core.bodies.chest.global_position
	var hip:Vector3=core.bodies.pelvis.global_position
	if _is_burnice():
		_soft_burnice(_dt,chest,hip)
		return
	if not soft_ready:
		soft_chest_lag=chest
		soft_hip_lag=hip
		soft_ready=true
		return
	var follow:=clampf(_dt*7.,0.,1.)
	soft_chest_lag=soft_chest_lag.lerp(chest,follow)
	soft_hip_lag=soft_hip_lag.lerp(hip,follow)
	var chest_w:=clampf(soft_chest_lag.distance_to(chest)/.018,0.,.22)
	var hip_w:=clampf(soft_hip_lag.distance_to(hip)/.018,0.,.22)
	for name in ["breast_press_l","breast_press_r"]:
		if morph_cache.has(name):ease_morphs[name]=maxf(float(ease_morphs.get(name,0.)),chest_w)
	if morph_cache.has("hip_press"):ease_morphs["hip_press"]=maxf(float(ease_morphs.get("hip_press",0.)),hip_w)

func _soft_step(dt:float,drive:float,x:float,v:float)->Vector2:
	var damp:=sqrt(maxf(1.0-SOFT_ZETA*SOFT_ZETA,0.0001))
	var omega:=TAU*SOFT_HZ/damp
	var accel:=omega*omega*(drive-x)-2.0*SOFT_ZETA*omega*v
	v+=accel*dt
	x+=v*dt
	return Vector2(x,v)

func _soft_burnice(dt:float,chest:Vector3,hip:Vector3)->void:
	if not soft_ready:
		soft_chest_y=chest.y
		soft_hip_y=hip.y
		soft_chest_v=0.0
		soft_hip_v=0.0
		soft_ready=true
		return
	if dt<=0.0:return
	var chest_state:=_soft_step(dt,chest.y,soft_chest_y,soft_chest_v)
	var hip_state:=_soft_step(dt,hip.y,soft_hip_y,soft_hip_v)
	soft_chest_y=chest_state.x
	soft_chest_v=chest_state.y
	soft_hip_y=hip_state.x
	soft_hip_v=hip_state.y
	var chest_w:=clampf(absf(soft_chest_y-chest.y)/SOFT_LAG_FULL,0.,1.)
	var hip_w:=clampf(absf(soft_hip_y-hip.y)/SOFT_LAG_FULL,0.,1.)
	for name in ["breast_press_l","breast_press_r"]:
		if morph_cache.has(name):ease_morphs[name]=maxf(float(ease_morphs.get(name,0.)),chest_w)
	if morph_cache.has("hip_press"):
		var drag:=touch_pull if touch_part.begins_with("glute") else 0.0
		ease_morphs["hip_press"]=maxf(drag,hip_w)

## Saliva entre a boca e o tip enquanto houver contato oral e movimento.
func _saliva_step(_dt:float)->void:
	if saliva==null:return
	var flow:=0.
	var mouth:=Vector3.ZERO
	if zone_mode=="oral" and contact=="oral":
		var zone:=_zone("oral")
		if not zone.is_empty():
			mouth=zone.point
			flow=clampf(.20+speed*1.25+clampf(depth/ZONE_DEPTH,0.,1.)*.55+auto_lick*.45,0.,1.)
	saliva.emitting=flow>.05 and speed>.035
	if not saliva.emitting:return
	var tip_point:=tip.global_position
	saliva.global_position=(mouth+tip_point)*.5
	if oral_inside>0.:saliva.global_position=mouth+Vector3(0.,-.012,0.)*core.leg
	var direction:=mouth-tip_point
	if direction.length_squared()>.0001:
		saliva.global_basis=Basis.looking_at(direction.normalized(),Vector3.UP)
	saliva.amount_ratio=clampf(.30+flow,0.,1.)

## Proximidade do tip à boca, de 0 a 1. Serve à abertura da boca e à autonomia.
func _oral_near()->float:
	var zone:=_zone("oral")
	if zone.is_empty():return 0.
	return clampf(1.-zone.point.distance_to(tip.global_position)/maxf(_zone_radius("oral")*2.2,.02),0.,1.)

## Expressões exageradas do contato. A boca acompanha a profundidade real e
## pulsa no ritmo da sucção; a língua e o olhar crescem com velocidade e barra.
func _reactions(dt:float)->void:
	var t:=clampf(depth/ZONE_DEPTH,0.,1.)
	var mouth:=0.
	var smile:=0.
	var tongue:=0.
	var eye_up:=0.
	var brow:=0.
	var blush:=0.
	eye_shut=0.
	# A boca só reage ao contato quando a peça está de fato engajada: em
	# posição com `pose` o contato de nascimento (tip à entrada, sem
	# inserção) não é engajamento — sem isso a boca abria sozinha
	# (0,23–0,46) nas poses orais (hotfix 1.4.9.2). O arraste manual
	# engaja (`manual_insert`/`_real_contact`) e a boca reage a ele.
	var shown:=contact if ((not _pose_active()) or _pose_engaged()) else ""
	if shown=="oral":
		suck_phase+=dt*(SUCK_BASE+clampf(speed,0.,1.6)*SUCK_SPEED)
		var suck:=1.+.14*sin(suck_phase)+.05*sin(suck_phase*2.3+.7)
		var fast:=clampf(speed*.45,0.,.28)
		# Passando de 60% da zona, boca, língua e olhar apertam a resposta.
		var deep:=smoothstep(.55,1.,t)
		# A simples chegada do tip à zona já abre a boca; passado o lábio, o
		# maxilar cai e a abertura fica grande, presa ao vaivém.
		var near:=_oral_near()
		var gape:=ORAL_GAPE_SOFT+clampf(near-.15,0.,1.)*.34
		mouth=clampf(gape*suck*(1.+fast*.8)+deep*.06,0.,1.)
		# A abertura cresce na escala da boca (uns 5,5 cm), não na da zona.
		var gap_t:=clampf(oral_inside/.055,0.,1.)
		if oral_inside>ORAL_ENTRY:mouth=maxf(mouth,ORAL_GAPE_MIN+.26*gap_t)
		oral_gape=maxf(gape,mouth)
		tongue=clampf(.22+.50*t+.26*clampf(speed*.55,0.,1.)+.10*satisfaction/100.+deep*.22,0.,1.)
		tongue=maxf(tongue,auto_lick*.88)
		mouth=maxf(mouth,auto_lick*.30)
		eye_up=clampf(.40+.34*t+.24*deep,0.,1.)
		brow=clampf(.26+.30*t+.38*deep,0.,1.)
		blush=.55+.40*t
		smile=.10*t
		eye_shut=smoothstep(.60,1.,t)
	else:
		suck_phase+=dt*.7
		oral_gape=maxf(0.,oral_gape-dt*3.)
		if contact=="oral":
			# O maxilar acompanha o contato mesmo com a boca fechada: o
			# puxão da cabeça assenta a pose. A boca (morph) continua
			# fechada até o engajamento; só o `oral_gape` se mantém.
			oral_gape=maxf(oral_gape,ORAL_GAPE_SOFT+clampf(_oral_near()-.15,0.,1.)*.34)
		if shown!="":
			# S25 round 4: o contato de peito (chest_close) nao abre a
			# boca em repouso — o piso 0,14 era do engajamento
			# oral/vaginal; no peito a boca fica na respiracao.
			if not shown.begins_with("breast"):
				mouth=.14+.24*t
			eye_up=.20+.30*t
			brow=.18*t
			blush=.30+.25*t
		# Sem contato a respiração alta ainda entreabre a boca.
		mouth=maxf(mouth,breath_value*.12)
	if touch_part!="":blush=maxf(blush,.32)
	if satisfaction>60.:blush=maxf(blush,.30+(satisfaction-60.)/40.*.45)
	if breath_value>.55 and satisfaction>70.:
		mouth=maxf(mouth,.10+breath_value*.16)
		tongue=maxf(tongue,.10*breath_value)
	if touch_pull>.5 and touch_part.begins_with("breast"):mouth=maxf(mouth,.28)
	if climax>0.:
		# O climax vence o contato: boca escancarada, língua fora e rubor no teto.
		climax_age+=dt
		var peak:=clampf(climax/1.7,0.,1.)
		var surge:=clampf(climax_age/.10,0.,1.)
		mouth=maxf(mouth,(.86+.14*peak+.08*sin(climax*24.))*surge)
		tongue=maxf(tongue,.90*surge)
		eye_up=maxf(eye_up,peak*surge)
		brow=maxf(brow,.72*surge)
		blush=maxf(blush,surge)
		smile=maxf(smile,.30*surge)
	if _is_burnice() and _channel_near("oral"):
		mouth=maxf(mouth,_opening_weight())
	_mood("mouth",clampf(mouth,0.,1.))
	_mood("smile",clampf(smile,0.,1.))
	_mood("tongue",clampf(tongue,0.,1.))
	_mood("eye_up",clampf(eye_up,0.,1.))
	_mood("brow",clampf(brow,0.,1.))
	_mood("brow_tension",clampf((t-.55)/.45,0.,1.) if contact=="oral" else 0.)
	_mood("blush",clampf(blush,0.,1.))
	if oral_gape>.30 and contact=="oral":_oral_jaw(dt)
	_dent(dt)
	_soft_secondary(dt)
	var rate:=3.5 if climax<=0. else 8.
	for name in ease_morphs:
		var values:Array=morph_cache.get(name,[])
		if values.is_empty():continue
		var actual:float=values[0].mesh.get_blend_shape_value(int(values[0].index))
		var next:=move_toward(actual,float(ease_morphs[name]),dt*rate)
		for item in values:item.mesh.set_blend_shape_value(int(item.index),next)
	_apply_defaults()
	blink(dt)

## R5 dent: os alvos da consulta (dent_targets, em _resolve_piece) viram
## morphs de pressao da regiao, com entrada rapida e saida lenta. O peso e
## o maximo com os outros donos do morph — mas com os valores frescos deles,
## nao com o alvo acumulado: `maxf` com o alvo acumulado e catraca (o morph
## ficava no pico depois da peca sair — medido em R5-11). So escreve morphs.
func _dent(dt:float)->void:
	for region in ["oral","vaginal","breast","glute"]:
		var target:float=float(dent_targets.get(region,0.))
		var value:float=float(dent_values.get(region,0.))
		var rate:float=DENT_IN_RATE if target>value else DENT_OUT_RATE
		dent_values[region]=move_toward(value,target,dt*rate)
	_dent_write("vaginal","VaginaOpen")
	if face.has("mouth"):_dent_write("oral",String(face["mouth"]))
	_dent_write("breast","Breast fix")
	_dent_write("glute","Butt fix")
	# R6 G7: os morphs por lado nao alimentam o refit do envelope — peso
	# so da pose 0, como VaginaOpen. Inclui contact_left/right, o que fecha
	# o gap pre-existente do hip_contact (que escrevia direto, sem registro).
	for morph in HAND_DENT_ALL_MORPHS:
		if morph_cache.has(morph):
			pose_morph_weights[morph]=0.
	_hand_dent(dt)

func _hand_dent(dt:float)->void:
	for region in HAND_DENT_REGIONS:
		hand_press_targets[region]=0.
		hand_shear_targets[region]=0.
	# Maos visuais (apresentacao + arraste + hip): proximidade da palma.
	# D4: dent_enabled=false desliga todo o dent, a mao incluida — sem
	# entrada, os alvos ficam a zero e os valores decaem a zero.
	if dent_enabled and game!=null and camera!=null and game.has_method("hand_contacts"):
		var shapes:Dictionary=ContactQuery.build(self)
		var ellips:Array=[]
		for sh in shapes.get("blocking",[]):
			if String(sh.get("kind",""))=="ellipsoid":
				ellips.append(sh)
		for h in game.hand_contacts():
			var hp:Vector3=h["point"]
			var normal:Vector3=h.get("normal",Vector3.UP)
			if normal.length_squared()<0.0001:
				normal=Vector3.UP
			var curl:float=clampf(float(h.get("curl",0.)),0.,1.)
			# S25 round 4: `normal` é a direção da palma (para dentro do
			# corpo) — o centro da palma fica do lado de FORA da
			# superfície, contra a normal. Só o sinal muda: o centro da
			# palma (e o dent) fica byte-idêntico ao de antes.
			var palm:Vector3=hp-normal.normalized()*lerpf(0.028,0.004,curl)
			var best:Dictionary={}
			var best_u:=1e9
			for e in ellips:
				var basis:Basis=e["basis"]
				var u:Vector3=(basis.transposed()*(palm-Vector3(e["center"])))/Vector3(e["radii"])
				if u.length()<best_u:
					best_u=u.length()
					best=e
			if best.is_empty() or best_u>=HAND_DENT_PRESS_HI:
				continue
			var region:=String(best.get("name",""))
			if region not in HAND_DENT_REGIONS:
				continue
			var prox:=1.-smoothstep(HAND_DENT_PRESS_LO,HAND_DENT_PRESS_HI,best_u)
			var cap:float=HAND_DENT_BREAST_CAP if region.begins_with("breast") else HAND_DENT_GLUTE_CAP
			var press:float=prox*(0.5+0.5*curl)*cap
			hand_press_targets[region]=maxf(float(hand_press_targets.get(region,0.)),press)
			var rbasis:Basis=best["basis"]
			var side_sign:=-1. if region.ends_with("_l") else 1.
			var sx_out:float=(palm-Vector3(best["center"])).dot(rbasis.x)*side_sign
			var shear:float=prox*clampf(sx_out/HAND_DENT_SHEAR_REF,0.,1.)
			hand_shear_targets[region]=maxf(float(hand_shear_targets.get(region,0.)),shear)
	# Arraste do jogador: o comando dinamico de abrir/fechar.
	if dent_enabled and touch_part in HAND_DENT_REGIONS:
		var opens:=clampf(pow(maxf(touch_pull,.001),.85),0.,1.)
		var cap2:float=HAND_DENT_BREAST_CAP if touch_part.begins_with("breast") else HAND_DENT_GLUTE_CAP
		hand_press_targets[touch_part]=maxf(float(hand_press_targets.get(touch_part,0.)),opens*cap2)
		hand_shear_targets[touch_part]=maxf(float(hand_shear_targets.get(touch_part,0.)),opens)
	if dent_enabled and game!=null and game.get("affordances")!=null:
		var form:=str(game.affordances.active)
		if form in ["F1","F2","F5"]:
			var pulled:=0.
			if game.affordances.pull>.001:pulled=clampf(pow(game.affordances.pull,.85),0.,1.)
			var regions:Array=["breast_l","breast_r"] if form=="F2" else ["glute_l","glute_r"]
			for region in regions:
				var cap_form:float=HAND_DENT_BREAST_CAP if str(region).begins_with("breast") else HAND_DENT_GLUTE_CAP
				hand_press_targets[region]=maxf(float(hand_press_targets.get(region,0.)),pulled*cap_form)
				hand_shear_targets[region]=maxf(float(hand_shear_targets.get(region,0.)),pulled)
	# Dinamica: mesma forma do dent da peca (entrada rapida, saida lenta),
	# valores frescos a cada tick (sem catraca, como _dent_write).
	for region in HAND_DENT_REGIONS:
		var t_press:float=float(hand_press_targets.get(region,0.))
		var v_press:float=float(hand_press_values.get(region,0.))
		var r_press:float=DENT_IN_RATE if t_press>v_press else DENT_OUT_RATE
		hand_press_values[region]=move_toward(v_press,t_press,dt*r_press)
		var t_shear:float=float(hand_shear_targets.get(region,0.))
		var v_shear:float=float(hand_shear_values.get(region,0.))
		var r_shear:float=HAND_DENT_SHEAR_IN if t_shear>v_shear else HAND_DENT_SHEAR_OUT
		hand_shear_values[region]=move_toward(v_shear,t_shear,dt*r_shear)
	# Escrita: morphs novos via ease_morphs (dono unico, o driver); o
	# contato da ndega vai pelo hip_contact (max com o toque do jogador),
	# que e o unico escritor direto de contact_left/right.
	var driver_press:=[0.,0.]
	for region in HAND_DENT_REGIONS:
		var cap3:float=HAND_DENT_BREAST_CAP if region.begins_with("breast") else HAND_DENT_GLUTE_CAP
		var w:float=clampf(float(hand_press_values.get(region,0.))/cap3,0.,1.)
		var morph:String=String(HAND_DENT_PRESS_MORPH[region])
		if _is_burnice() and region.begins_with("breast"):
			morph="breast_dent_l" if region.ends_with("_l") else "breast_dent_r"
		if morph.begins_with("contact"):
			driver_press[0 if region.ends_with("_l") else 1]=w
			if _is_burnice() and morph_cache.has(morph):
				ease_morphs[morph]=w
		elif morph_cache.has(morph):
			ease_morphs[morph]=w
		var smorph:String=String(HAND_DENT_SHEAR_MORPH[region])
		if morph_cache.has(smorph):
			ease_morphs[smorph]=clampf(float(hand_shear_values.get(region,0.)),0.,1.)
	if game!=null and game.get("hip_contact")!=null:
		game.hip_contact.driver_press=driver_press

func _dent_write(region:String,morph:String)->void:
	if not morph_cache.has(morph):return
	var w:float=clampf(float(dent_values.get(region,0.))/DENT_CAP,0.,1.)
	match morph:
		"VaginaOpen":
			pose_morph_weights[morph]=0.
			var exact:float=clampf(float(dent_values.get(region,0.))/DENT_CAP,0.,1.)
			if _is_burnice() and _channel_near("vaginal"):exact=_opening_weight()
			ease_morphs[morph]=exact
		"Breast fix":
			# Pose (0,28 peito / 0,16 superficie) e toque, frescos.
			var pose_amt:=0.
			match _present_pose():
				"chest":pose_amt=.28
				"surface":pose_amt=.16
			var touch:=touch_pull if touch_part.begins_with("breast") else 0.
			pose_morph_weights[morph]=maxf(pose_amt,touch)
			ease_morphs[morph]=maxf(maxf(pose_amt,touch),w)
		"Butt fix":
			# Spread (variavel suavizada) e toque, frescos.
			var touch2:=touch_pull if touch_part!="" and not touch_part.begins_with("breast") else 0.
			pose_morph_weights[morph]=maxf(spread,touch2)
			ease_morphs[morph]=maxf(maxf(spread,touch2),w)
		_:
			if _is_burnice() and region=="oral" and _channel_near("oral"):
				pose_morph_weights[morph]=_opening_weight()
				ease_morphs[morph]=_opening_weight()
			else:
				pose_morph_weights[morph]=float(ease_morphs.get(morph,0.))
				ease_morphs[morph]=maxf(float(ease_morphs.get(morph,0.)),w)

## O maxilar cai junto da abertura: o queixo desce alguns milímetros pelo grip,
## então a boca abre de verdade e não só nos lábios. O ganho é macio para não
## brigar com o queixo erguido da posição.
func _oral_jaw(dt:float)->void:
	var id:int=int(core.ids.get("head",-1))
	if id<0:return
	var local:=_jaw_local()
	var jaw:Vector3=_bone_point("head",local)
	var drop:float=clampf(oral_gape-.30,0.,.7)*.022*core.leg
	core.apply_grip("head",local,jaw-Vector3.UP*drop,dt*.11)

## Respiração visual: o peito incha e sobe. Fica rápida e irregular com a barra
## alta ou a boca ocupada. Só escala visual e um grip leve; o Active Body segue.
func _breathing(dt:float)->void:
	var t:=clampf(depth/ZONE_DEPTH,0.,1.)
	var busy:=0.
	if contact=="oral":busy=clampf(.30+t*.70,0.,1.)
	var want:=clampf(.26+satisfaction*.010,0.,1.)
	want=maxf(want,busy*.92)
	if climax>0.:want=1.
	breath=move_toward(breath,want,dt*BREATH_EASE)
	var rate:=BREATH_BASE+satisfaction*.003+BREATH_HEAT*busy+BREATH_TENSE*(climax/CLIMAX_TIME)
	if climax<=0.:rate*=1.+.16*sin(breath_phase*.37)+.10*sin(breath_phase*1.9)
	breath_phase+=dt*rate
	breath_value=breath*(.5-.5*cos(breath_phase))
	# S25 feedback item 2: a respiracao NAO move o osso do peito. O
	# inchaco por escala (+-5,2% a 0,21 Hz) e a subida por posicao
	# (+8 mm) balancavam o corpo inteiro: o osso do peito vive no
	# esqueleto que o Active Body le (ancoras e sincronizacao) — todo
	# canal por osso vira motor. Medido: zerando so o inchaco, o
	# chair_lean cai de 35 mm para 4,3 mm pico-a-pico (sonda
	# s25-probe-clonly-noswell); a subida por posicao PIOROU (oral
	# 34 mm, chair_lean 205 mm) e foi revertida. O peito volta a
	# respirar por um canal so visual (morph) numa etapa propria —
	# o `breath_value` continua calculado e as reacoes (boca/lingua)
	# continuam lendo ele.
	_compose_scale("chest")
	# S25 feedback item 2: SEM o grip no peito. O grip aplicava, a cada
	# quadro, uma forca periodica no peito (alvo = ponto vivo do osso +
	# UP, ganho do servo rigido): na frequencia da respiracao ele
	# bombeava o modo de balanco do corpo — pelve 78/95/61 mm
	# pico-a-pico na oral, 50-170 mm nas poses, por 30 s (a sonda
	# desligando so este grip mede 21/8/7/13 mm; com os cinco grips
	# de cabeca/peito desligados, 12/4/10/8 mm). A respiracao continua
	# visivel pelo peito subindo e pelo `breath_value`, que as reacoes
	# leem; o Active Body segura o corpo.

## Reação da posição traseira: abre as nádegas e afasta as coxas pelo grip,
## rebola o quadril e mantém o volume visual do pelvis. Nada de osso escrito.
func _position_pose(dt:float)->void:
	# O `spread` (abrir nádegas/coxas) é puxão de corpo: fica sob o
	# guarda de pose, como o grip e o `_lean` — ver `_pose_active()`.
	# Exceção: o `rear` (R6 parte 5 item (b)). Antes da parte 4 o
	# `rear` não tinha chave `pose` e o spread subia nele (0,527
	# medido); a parte 4 deu-lhe `"pose":"rear"` e o guarda passou a
	# zerar o spread e o volume do quadril no ajoelhar — os dois gaps
	# da posição. No `rear` os grips de coxa já são pulados
	# (`id!="rear"` abaixo) e só ficam morfos, escala da pelve e o
	# rebolo — o mesmo que o `rear` em pé já tinha.
	if _pose_active() and str(game.positions.id)!="rear":
		spread=move_toward(spread,0.,dt*2.2)
		return
	var want:=0.
	if zone_mode=="vaginal":
		want=.26
		if contact=="vaginal":want=clampf(.52+clampf(depth/ZONE_DEPTH,0.,1.)*.34,0.,1.)
		if ejaculation>0.:want=1.
	elif zone_mode=="oral" and contact=="oral":want=.48
	spread=move_toward(spread,want,dt*2.2)
	if spread<=.01:return
	for name in HIP_MORPHS:
		if morph_cache.has(name):ease_morphs[name]=maxf(float(ease_morphs.get(name,0.)),spread)
	if zone_mode!="vaginal":return
	# REVERSAO R3 (C6): a projecao horizontal do eixo lateral (C1) foi
	# revertida — a bisseccao mostrou efeito nulo no assentar da
	# cadeira (sonda byte-identica com e sem ela) e ela nao tinha
	# medicao propria em rear. O defeito de rear esta corrigido na
	# fonte pelo corte do grip de pelve (C1/D2); o eixo volta a ser o
	# do modelo.
	var right:=_model_basis().x.normalized()
	for side in [-1.,1.]:
		var role:="thigh_l" if side<0 else "thigh_r"
		var id:int=int(core.ids.get(role,-1))
		if id<0:continue
		var local:Vector3=Vector3(0.,-.05,0.)*core.leg
		var point:Vector3=_bone_point(role,local)
		# O grip de 7,5 cm a ganho 0,16 tirava os dois pés em ~40 quadros
		# (Rosé, estação rear, estado ainda 1). 2,8 cm ainda soltava um pé
		# ao longo de 8 s. O morph continua abrindo o volume; a força lateral
		# não entra nesta estação.
		if game==null or str(game.positions.id)!="rear":
			core.apply_grip(role,local,point+right*side*.075*core.leg*spread,dt*.16*spread)
	# A escala da pelve e volume visual: muda devagar (ease) em vez de
	# seguir o spread no ato. Sem o ease, a escala mergulhava de ~1,02
	# para 1,0 no primeiro tick do rear (o spread recomeça em 0) e o
	# mergulho virava o ramo de yaw da transição rear->chair (a mira
	# inicial da cadeira caía para dot 0,339 — R6P5). Com o ease, a
	# escala acompanha o alvo sem o mergulho e converge em ~1 s, muito
	# antes das medições assentadas da posição.
	var target_scale:=Vector3(1.+spread*.045,1.,1.+spread*.055)
	var cur_scale:Vector3=extra_scale.get("pelvis",Vector3.ONE)
	cur_scale=cur_scale.move_toward(target_scale,dt*.02)
	_morph_scale("pelvis",cur_scale)
	jiggle_phase+=dt*(3.4+clampf(speed,0.,1.5)*2.4)
	var pelvis:RigidBody3D=core.bodies.get("pelvis")
	if pelvis!=null:pelvis.apply_central_force(right*sin(jiggle_phase)*pelvis.mass*core.gravity*.010*spread)

## Na posição oral ela olha para cima, na direção da peça. O `_lean` leva a
## coroa para o eixo, que fica abaixo dos olhos, então o rosto baixaria; aqui a
## coroa volta e sobe um pouco, devolvendo o queixo erguido. Só `apply_grip`.
## Na posição traseira ela olha por cima do ombro para quem está atrás.
func _position_look(dt:float)->void:
	# REVERSAO R3 (C5): ver _attached_contact; o alvo tambem e
	# relativo a coroa (catraca), nao um ponto fixo.
	if _pose_active() or _viewing_free() or climax>0.:return
	var id:int=int(core.ids.get("head",-1))
	if id<0:return
	# S25 feedback item 2: SEM o ramo oral. Na oral o `_lean` ja segura
	# a cabeca na peca (ele roda no `_attached_contact`, antes daqui, e
	# so existe contato oral quando ele rodou) — dois servos rigidos
	# puxando a mesma cabeca para alvos diferentes brigavam e a cabeca
	# oscilava: oral peito/cabeca 22,5/26,2 mm pico-a-pico em regime
	# permanente; so com este ramo desligado, 3,2/8,7 mm (sonda
	# s25-probe-oral-nolook). O ramo vaginal fica: em estacao ele
	# nunca roda (o guarda `_pose_active` retorna antes) e o conflito
	# medido e so o oral.
	if zone_mode!="vaginal" or contact!="vaginal":return
	var local:Vector3=Vector3(0.,.15,0.)*core.leg
	var crown:Vector3=_bone_point("head",local)
	var model_basis:=_model_basis()
	var back:=model_basis.z.normalized()
	var side:=model_basis.x.normalized()
	core.apply_grip("head",local,crown+(back*.045+side*.05)*core.leg,dt*.16*clampf(.6+spread*.4,0.,1.))

## Apresentação corporal. A postura é a base do compositor e o apoio real
## (assento ou chão). Aqui só morph e mãos. Um grip para cima deixava a
## cadeira, a superfície e o de bruços suspensos, e o alvo travado no meio
## da transição contaminava a pose seguinte.
func _present_pose()->String:
	if game==null or not ("positions" in game) or game.positions==null:return ""
	return str(game.positions.POSITIONS.get(game.positions.id,{}).get("pose",""))

func clear_pose_residual()->void:
	_nudge_pose=""
	_nudge_age=0.
	_nudge_goal.clear()
	_rest_chest()
	spread=0.
	drag_anchor=Vector2.ZERO
	drag_anchor_frame=-1
	lean=0.
	manual_insert=0.
	manual_insert_target=0.
	manual_override=false
	auto_insert=0.
	auto_stroke=0.
	oral_feed=0.
	oral_stroke=0.
	auto_idle=0.
	auto_near=0.
	last_station_advance=0.
	last_station_aim=Vector2.ZERO
	# A mira é resíduo da estação anterior: o arraste OUT da oral
	# deixava aim_target travado no limite (±30°) e o `steer` do
	# `_place_attached` deslocava o tip ~10 cm na posição seguinte —
	# em low_front o tip ficava 6–8 cm fora da caixa oral (R4/C9).
	aim=Vector2.ZERO
	aim_target=Vector2.ZERO

func _presentation(_dt:float)->void:
	if core==null or sk==null:return
	var pose:=_present_pose()
	if pose!=_nudge_pose:
		if _nudge_pose!="" or pose=="":_rest_chest()
		spread=0.
		lean=0.
		_nudge_age=0.
		_nudge_goal.clear()
		_nudge_pose=pose
	if pose=="":return
	if pose=="chest":_show_chest(.28)
	elif pose=="surface":_show_chest(.16)
	else:_rest_chest()

var _nudge_pose:=""
var _nudge_age:=0.
var _nudge_goal:={}

func _show_chest(amount:float)->void:
	for name in CHEST_MORPHS:
		if morph_cache.has(name):ease_morphs[name]=maxf(float(ease_morphs.get(name,0.)),amount)

func _rest_chest()->void:
	if touch_part!="":return
	for name in CHEST_MORPHS:
		if ease_morphs.has(name):ease_morphs[name]=0.

func _presentation_hands()->Array:
	if camera==null:return []
	var pose:=_present_pose()
	if pose=="":return []
	# Nenhuma mao de apresentacao em nenhuma pose. Historico dos ramos
	# removidos (todos liam como maos aleatorias flutuando sem braco):
	# - "low" (S25 feedback item 6): duas maos na peca na low_front.
	#   V7 mostra uma mao, dela; V10 nenhuma. A low_front cai no
	#   seguidor de braco `_follow_oral_grip` (a mao real dela).
	# - "chest" (S25 round 4, decisao do dono): duas flutuantes do
	#   parceiro nos seios no chest_close. Pressionar os seios continua
	#   possivel como interacao opcional (toque em breast_l/r).
	# - "chair"/"stand"/"chair_lean" (S25 round 3): duas maos nos
	#   quadris / no encosto. Nenhum video mostra essas maos.
	# - "prone" (S25, print do dono 2026-12-07): as flutuantes do
	#   parceiro (V4, ids -50/-51) estavam sobre as nadegas (2,5 cm do
	#   anchor), mas com a palma virada para a camera, entao liam como
	#   duas maos flutuando no ar. Se voltarem um dia, e com a palma
	#   para dentro do corpo (agarrando).
	# - "surface" esta depreciada e nao mostra maos.
	return []

## Tremor curto do corpo na ejaculação. Força central e torque pequenos.
func _shudder(dt:float)->void:
	shudder=maxf(0.,shudder-dt*1.65)
	if shudder<=0. or core==null:return
	var amp:=shudder*shudder
	for role in ["pelvis","chest"]:
		var body:RigidBody3D=core.bodies.get(role)
		if body==null:continue
		var push:Vector3=Vector3(randf_range(-1.,1.),randf_range(-.55,.55),randf_range(-1.,1.))*body.mass*core.gravity*.11*amp
		body.apply_central_force(push)
		body.apply_torque(Vector3(randf_range(-1.,1.),randf_range(-.5,.5),randf_range(-1.,1.))*body.mass*.022*amp)

## Malhas MMD desligam a boca e o olho base quando outra expressão entra.
func _apply_defaults()->void:
	var busy:=0.
	if default_open:
		for logical in ["mouth","smile","tongue"]:
			busy=maxf(busy,_face_value(logical,0.))
		_apply_morph("Mouth_Default",clampf(1.-busy,0.,1.))
	if default_eye:_apply_morph("Eye_Default",clampf(1.-_face_value("eye_up",0.),0.,1.))

func _face_value(logical:String,fallback:float)->float:
	if not face.has(logical):return fallback
	return float(ease_morphs.get(face[logical],fallback))

var blink_clock:=0.
func blink(dt:float)->void:
	blink_clock=fmod(blink_clock+dt,4.3)
	var value:=clampf(1.-absf(blink_clock-4.0)/.09,0.,1.)
	# No fim do climax os olhos fecham e demoram a abrir.
	if climax>0.:
		var shut:=clampf((climax-1.35)/.65,0.,1.)*.72
		value=maxf(value,shut)
	for side in ["blink_l","blink_r"]:
		if not face.has(side):continue
		var amount:=value*.8
		# Profundidade fecha o olho esquerdo antes e mais; o direito fica na piscada.
		if side=="blink_l":amount=maxf(amount,eye_shut*.95)
		_apply_morph(face[side],amount)

## S25 round 3: a mao dela na oral e a mao REAL dela (esqueleto), nunca
## flutuante. O braco/mão dela e levado ao alvo com o grip do Active Body
## (o mesmo `apply_grip`, nao uma autoridade motora nova) e
## os dedos flexionam nas rotacoes de pose do esqueleto visivel
## (core.skin) — os ossos dos dedos nao tem corpo fisico, entao o sync
## da pele nao sobrescreve a flexao. Eixo de flexao medido na BUBUROSTO
## (sonda r3-finger-axis2): Z local, positivo (0,111 m -> 0,087 m a
## 45 deg/junta); Y nao mexe (e o eixo longo do dedo). Ganho medido na
## sonda r3-arm-reach (engajada): 0,5 leva a palma de 0,273 m para
## 0,039 m do alvo em 10 s, com a pelve a deriva de 0,010 m. Na peca
## solta o ponto e fixo e a palma para a ~0,08-0,11 m: a forca do grip
## satura em max_force (duas chamadas por quadro chegam a 0,041 m, sonda
## r3-arm-reach-det — o limite e o clamp, nao o ganho). Subir max_force
## e decisao de fisica, fora desta rodada; a mao solta chega perto da
## peca em vez de ficar a 0,27 m, e o estado solto reengaja sozinho.
const GRIP_FOLLOW_GAIN:=0.5
const GRIP_FINGER_CURL_DEG:=40.
const GRIP_FINGERS:Dictionary={
	"index":["index1_l","c_index2_l","c_index3_l"],
	"middle":["middle1_l","c_middle2_l","c_middle3_l"],
	"ring":["ring1_l","c_ring2_l","c_ring3_l"],
	"pinky":["pinky1_l","c_pinky2_l","c_pinky3_l"],
	"thumb":["thumb1_l","c_thumb2_l","c_thumb3_l"],
}
var _grip_finger_ids:Dictionary={}
var _grip_finger_rest:Dictionary={}

## Ponto-alvo do grip L na oral: o mesmo ponto que a mao flutuante
## ocupava (repouso -> grip por auto_hold).
## Devolve ZERO quando nao ha grip (fora da oral).
func _oral_grip_point()->Vector3:
	if camera==null or pivot==null:return Vector3.ZERO
	if zone_mode!="oral":return Vector3.ZERO
	var forward:Vector3=-pivot.global_basis.z.normalized()
	var base:Vector3=pivot.global_position+forward*.13
	if _is_burnice():
		return base+forward*.055+camera.global_basis.x*-.018
	var wrap:=clampf(auto_hold,0.,1.)
	var rest:Vector3=base+camera.global_basis.x*-.030
	var grip:Vector3=base+forward*.088+camera.global_basis.x*-.024
	return rest.lerp(grip,wrap)

## A mao real dela segura a haste na oral (V7). Sem grip, os dedos
## voltam ao repouso — o esqueleto nao esquece a rotacao sozinho.
func _follow_oral_grip(dt:float)->void:
	if core==null:return
	var sk:Skeleton3D=core.skin
	if sk==null:return
	var point:=_oral_grip_point()
	if point==Vector3.ZERO:
		_set_grip_fingers(sk,0.,dt)
		return
	core.apply_grip("palm_l",Vector3.ZERO,point,dt*GRIP_FOLLOW_GAIN)
	var shut:=lerpf(.45,.85,clampf(auto_hold,0.,1.))
	_set_grip_fingers(sk,shut,dt)

func _grip_finger_bones(sk:Skeleton3D)->Dictionary:
	if _grip_finger_ids.is_empty():
		for finger in GRIP_FINGERS:
			var ids:=PackedInt32Array()
			for bone_name in GRIP_FINGERS[finger]:
				var id:=sk.find_bone(bone_name)
				if id>=0:
					ids.append(id)
					if not _grip_finger_rest.has(id):
						_grip_finger_rest[id]=sk.get_bone_rest(id).basis.get_rotation_quaternion()
			_grip_finger_ids[finger]=ids
	return _grip_finger_ids

func _set_grip_fingers(sk:Skeleton3D,shut:float,dt:float)->void:
	var bones:=_grip_finger_bones(sk)
	var rate:=clampf(dt*6.,0.,1.)
	for finger in bones:
		var scale:=0.5 if finger=="thumb" else 1.
		var want:=deg_to_rad(GRIP_FINGER_CURL_DEG*scale*shut)
		for id in bones[finger]:
			var rest:Quaternion=_grip_finger_rest.get(id,Quaternion.IDENTITY)
			var target:Quaternion=rest*Quaternion(Vector3.BACK,want)
			sk.set_bone_pose_rotation(id,sk.get_bone_pose_rotation(id).slerp(target,rate))

## Maos visuais: so as flutuantes do parceiro (prone/chest, V4/V11) e a
## mao de toque do jogador — ambas malha Sketchfab. As maos DELA nao
## passam por aqui: a mao real dela vai ao alvo por _follow_oral_grip.
func hand_points()->Array:
	var result:Array=[]
	if camera==null:return result
	if touch_part!="":
		var held:=anchor(touch_part)
		# S25 round 3: o toque do jogador e a mao do parceiro (POV) —
		# malha Sketchfab, nunca a geometrica.
		# S25 round 4: a `normal` é a direção da palma — para DENTRO do
		# corpo (ver hand_item). O sentido antigo (câmera→ponto) virava
		# a palma para a câmera.
		var d:=_hand(held,(held-camera.global_position).normalized(),.62,HAND_ID_TOUCH,"l" if touch_part.ends_with("_l") else ("r" if touch_part.ends_with("_r") else ""))
		d["mesh"]="sketchfab"
		result.append(d)
		return result
	# S25 round 3: nenhuma mao DELA e flutuante. A mao dela na oral e
	# a mao real dela, levada ao alvo por _follow_oral_grip — nao ha
	# entrada aqui para ela. So as flutuantes do parceiro (prone/chest,
	# V4/V11, malha Sketchfab) passam por _presentation_hands().
	return _presentation_hands()

var hand_counter:=0
## S25 round 3: os ids -40/-41 (maos DELA flutuantes) foram removidos —
## a mao dela e a mao real dela, sem id de slot visual. O lado segue a
## convencao do jogo (regiao/ancora): "l" = a mao que pressiona
## breast_l/glute_l — que, medida na BUBUROSTO, e a mao anatomica
## DIREITA (a nomeacao _l/_r do jogo e espelhada em relacao ao esqueleto).
const HAND_ID_TOUCH:=-42
## Maos flutuantes do parceiro (N5 item 3, modo POV): ids fixos no espaco
## de ids de mao do adulto, sem colisao com os dela (-40/-41/-42) nem com
## os ids de toque do jogador (>=0 ou -99). Ressalva (mesma classe do D7
## do item 2): o fallback de _hand() cunharia -50 com hand_counter=10 —
## hoje sem call site, como no item 2; se um dia voltar a ser usado, os
## Modo POV do titjob (V11) e do prone (V4): com partner_hands=true, nas
## poses `chest` e `prone` as maos de apresentacao sao as flutuantes do
## parceiro, nao as dela — mesmos alvos e curls medidos; as maos dela
## (malha, bracos fisicos) ficam onde estao (lados/chao). Default on = POV
## flutuante (V11/V4); V3 (maos dela) e escolha de produto (F4).
var partner_hands:=true
func _hand(point:Vector3,normal:Vector3,curl:float,id:int=-1,side:String="")->Dictionary:
	if id==-1:
		hand_counter=(hand_counter+1)%900
		id=-40-hand_counter
	return {"id":id,"point":point,"normal":normal,"curl":curl,"aperture":.8,"slide":Vector3.ZERO,"tangent":camera.global_basis.x,"on_surface":true,"pixel":camera.unproject_position(point),"side":side}

func _apply_morph(name:String,value:float)->void:
	for item in morph_cache.get(name,[]):
		var mesh:MeshInstance3D=item.mesh
		if is_instance_valid(mesh):mesh.set_blend_shape_value(int(item.index),value)

func _pose_scale(role:String)->Vector3:
	var id:int=int(core.ids.get(role,-1))
	var phys_sk:Skeleton3D=_phys_sk()
	if id<0 or phys_sk==null:return Vector3.ONE
	if not rest_scale.has(role):rest_scale[role]=phys_sk.get_bone_pose_scale(id)
	return rest_scale[role]

## Escala visual sobre o repouso. O volume do toque e a respiração dividem o osso.
func _compose_scale(role:String)->void:
	var id:int=int(core.ids.get(role,-1))
	var phys_sk:Skeleton3D=_phys_sk()
	if id<0 or phys_sk==null:return
	var base:=_pose_scale(role)
	var extra:Vector3=extra_scale.get(role,Vector3.ONE)
	# S25 feedback item 2: SEM o inchaco da respiracao na escala do
	# osso (ver _breathing). A escala vivia no esqueleto que o Active
	# Body le e balancava o corpo a 0,21 Hz.
	var swell:=1.
	var jig:=1.+chest_jiggle_value if role=="chest" else 1.
	var squash:=1.-chest_jiggle_value*.38 if role=="chest" else 1.
	phys_sk.set_bone_pose_scale(id,Vector3(base.x*extra.x*swell*jig,base.y*extra.y*squash,base.z*extra.z*swell*jig))

func _morph_scale(role:String,scale_:Vector3)->void:
	if int(core.ids.get(role,-1))<0:return
	extra_scale[role]=scale_
	_compose_scale(role)

func _restore_scale(role:String)->void:
	extra_scale.erase(role)
	if rest_scale.has(role):_compose_scale(role)
