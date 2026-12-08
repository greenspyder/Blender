extends RefCounted
## Posições sexuais: base do corpo, quadro de câmera e zona principal.
##
## A câmera não é um alvo fixo: ela é calculada a partir do tip. O pênis continua
## preso à câmera, então o tip cai exatamente na âncora da posição (boca ou
## vagina) e o quadro sai sempre enquadrado, mesmo com a personagem se mexendo.
## O jogador ainda inclina poucos graus em torno do enquadramento (aim_view).
##
## `primary` marca a zona que a posição favorece. A personagem reage mais nela em
## `adult_interaction.set_zone`, mas as outras âncoras continuam acessíveis.

const POSITIONS:={
	"free":{"name":"Livre","primary":"","base":-1,"zoom":2.62,"reach":.52,"height":.10,"floor":.06,"push":.045},
	# Quadro sob a mesa: sentado, olhando para baixo na cara dela. O `height`
	# eleva a lente acima da boca e o `shift` desce o quadro. O `gap` deixa o tip
	# na entrada dos lábios e o avanço da peça o introduz a partir daí.
	# S25 round 3: o olho estava a 0,401 m (zoom alto em 1a pessoa) — `lens`
	# 0,235 -> 0,55 poe o olho a ~0,72 m, como as demais estacoes, e `zoom`
	# 0,62 -> 0,92 (FOV 51,65°, como a low_front) mantem o rosto em plano
	# medio (V3: rosto ~35% do quadro). `shift` -0,04 poe a boca a y~0,42
	# (V3 0,39 / V10 0,42) em vez de 0,65. Valores medidos na sonda
	# r3-cam-framing; ver VISUAL_COMPARE_2_2.md §2.
	"oral":{"name":"Oral / Frontal","primary":"oral","base":6,"zoom":.92,"reach":.58,"height":.10,"floor":.05,"push":.018,"lens":.55,"shift":-.04,"gap":.055,"hip":true},
	# S25 round 3: FOV 33° (zoom 1,50) com altura de quadro 0,444 m nao
	# cabia cabeca+pelve+peca (~0,95 m, V5/V15). `zoom` 1,50 -> 1,00
	# (FOV 48°) e `pull` 0,50 m afastam o olho para ~1,25 m (quadro
	# ~1,11 m); `shift` +0,03 desce o conteudo para a cabeca entrar.
	# `pull` so afasta o olho — nao mexe no `push` (standoff da peca).
	# Fase 2-2, pose assada: a cabeca saia do quadro (ndc y -0,03) porque
	# o olho ainda mirava a pelve de perto. `pull` 0,50 -> 0,85.
	"rear":{"name":"Traseira / Nádegas","primary":"vaginal","base":6,"zoom":1.00,"reach":.60,"height":.10,"floor":.10,"push":.090,"pull":.85,"shift":.03,"pose":"rear"},
	# Apresentação corporal. A base é a do compositor e precisa ser a que o
	# corpo consegue sustentar. Cadeira usa o assento. De bruços e deitada
	# usam o chão. Inclinação e agachada ficam nos pés. `pose` só pede morph
	# e mãos; não levanta o corpo no ar.
	# Fase 2-2: com a pose da viewport no repouso a cabeca saia do quadro
	# (cadeira ndc y -0,67 a 0,77 m; prone -0,05 a 0,77 m; em pe -0,18 a
	# 0,65 m; frontal baixa com a pelve em y 1,34). O `pull` so afasta o
	# olho. Depois: cadeira 1,96 m (cabeca y 0,07), prone 1,67 m (0,20),
	# em pe 1,47 m (0,06), traseira 1,61 m (0,09). Referencia
	# yuri_backshots ~1,1–1,6 m, lente 45 mm (FOV 44°).
	# D8: on Burnice this station settles nearly upright (trunk ~20° from
	# vertical, base 1). "Inclinada" is the name; the body stays a seated pose.
	"chair":{"name":"Cadeira inclinada","primary":"vaginal","base":1,"zoom":1.05,"reach":.52,"height":.10,"floor":.08,"push":.085,"pull":1.20,"face":"back","pose":"chair"},
	# Variante da cadeira (N3/V2): ajoelhada de frente para o encosto, tronco
	# inclinado sobre ele. Mesma base de ajoelhar da oral (6), mesmo quadro
	# da cadeira; o encosto e corpo estatico com altura/posicao conhecidas.
	# S25 round 4 (decisao do dono, ZIP e94a5d2): DEPRECIADA — "cadeira no
	# encosto" toda bugada; trabalhar com o que ja temos. Mesmo padrao da
	# D5/Surface: o registro a preserva, mas nao e jogavel por nenhum caminho.
	"chair_lean":{"name":"Cadeira no encosto","primary":"vaginal","base":6,"zoom":1.05,"reach":.52,"height":.10,"floor":.08,"push":.085,"face":"back","pose":"chair_lean","variant_of":"chair","deprecated":true},
	# D6: base 2 is the authored squat (feet planted, pelvis ~0.60 m on
	# Burnice). Not retargeted to a kneel — that would change the station.
	"low_front":{"name":"Frontal baixa","primary":"oral","base":2,"zoom":.92,"reach":.44,"height":.02,"floor":.06,"push":.085,"pull":.55,"shift":.02,"face":"front","pose":"low"},
	"prone":{"name":"De bruços elevada","primary":"vaginal","base":8,"zoom":1.15,"reach":.42,"height":-.06,"floor":.04,"push":.085,"pull":.90,"face":"back","pose":"prone"},
	"stand_lean":{"name":"Em pé inclinada","primary":"vaginal","base":0,"zoom":1.15,"reach":1.00,"height":.12,"floor":.10,"push":.085,"pull":2.45,"face":"back","pose":"stand"},
	"chest_close":{"name":"Frontal aproximada","primary":"chest","base":3,"zoom":.72,"reach":.34,"height":-.14,"floor":.06,"push":.075,"shift":.02,"face":"front","pose":"chest"},
	"surface":{"name":"Sobre superfície","primary":"chest","base":7,"zoom":.95,"reach":.46,"height":.20,"floor":.08,"push":.075,"face":"front","pose":"surface","deprecated":true},
}
const ORDER:=["free","oral","rear","chair","chair_lean","low_front","prone","stand_lean","chest_close","surface"]
const BLEND:=2.4
const TRACK:=7.
# Corte para close frontal em rear (N2): a V1 corta rear<->frontal em 9,2 /
# 31,2 / 45,6 / 54,3 s, sem travelling. O ciclo aqui e 20 s, com o corte
# entre 9 s e 13 s de cada ciclo — o primeiro corte cai nos 9,2 s da V1.
# O corte e so camera: `cut_active` no overlay, sem `view_free`, entao
# `_lean`, `_position_look` e a lente da peca continuam iguais.
# S25 round 4 (decisão do dono): o corte AUTOMÁTICO está DESLIGADO — a
# câmera ia para a frente dela sozinha, sem controle do usuário. O
# mecanismo (constantes + ramo do overlay) fica dormente para um gatilho
# explícito futuro; nada mais liga `cut_active`.
const CUT_PERIOD:=20.
const CUT_START:=9.
const CUT_LENGTH:=4.
const CUT_DISTANCE:=.45

var game
var adult
var id:="free"
var blend:=0.
var eye:=Vector3.ZERO
var look:=Vector3.ZERO
var want_eye:=Vector3.ZERO
var want_look:=Vector3.ZERO
var cut_time:=0.

func configure(owner)->void:
	game=owner
	adult=owner.adult

func list()->Array:return ORDER

## Registro completo, incluindo posições depreciadas (histórico).
## A lista jogável é list_playable().
func is_deprecated(key:String)->bool:
	return bool(POSITIONS.get(key,{}).get("deprecated",false))

func list_playable()->Array:
	var out:Array=[]
	for key in ORDER:
		if not is_deprecated(key):out.append(key)
	return out

func name_of(key:String)->String:
	return String(POSITIONS.get(key,POSITIONS.free).name)

func primary()->String:
	return String(POSITIONS.get(id,POSITIONS.free).primary)

func active()->bool:return id!="free"

func select(next:String)->void:
	if not POSITIONS.has(next) or next==id or is_deprecated(next):return
	id=next
	blend=0.
	want()
	var prev_dir:Vector3=(Vector3(game.framing.eye)-want_look).normalized()
	var next_dir:Vector3=(want_eye-want_look).normalized()
	if id!="free" and prev_dir.dot(next_dir)<.15:eye=want_eye
	else:eye=game.framing.eye
	look=want_look
	game.framing.station=true
	game.framing.station_eye=eye
	game.framing.station_look=look

func leave()->void:
	# Sem posição anterior a câmera fica onde o jogador deixou (eye é zero).
	if eye!=Vector3.ZERO:game.framing.eye=eye
	game.framing.station=false
	game.framing.station_yaw=0.
	game.framing.station_pitch=0.
	game.framing.station_shift=0.
	game.framing.station_push=0.
	game.framing.station_gap=0.
	id="free"
	blend=0.

## Quadro desejado: a âncora manda no alvo e o tip é retirado dele. Assim o
## pênis fica centrado na zona em qualquer altura ou inclinação da personagem.
func want()->void:
	if adult==null or not POSITIONS.has(id):return
	var kind:=primary()
	if kind=="":return
	var point:Vector3=adult.anchor(kind)
	var spec:Dictionary=POSITIONS[id]
	if str(spec.get("pose",""))!="" and kind=="chest":
		point=(adult.anchor("breast_l")+adult.anchor("breast_r"))*.5
	if point.is_equal_approx(Vector3.ZERO):return
	var up:=Vector3.UP
	var frame:Transform3D=adult._bone_frame("head" if kind=="oral" else "pelvis")
	var back:Vector3
	var pose:=str(spec.get("pose",""))
	if pose!="":
		var model_basis:Basis=adult._model_basis() if adult.has_method("_model_basis") else game.sk.global_basis
		if str(spec.get("face","back"))=="front":
			var horizontal:Vector3=model_basis.z
			horizontal.y=0.
			if horizontal.length_squared()<.0001:horizontal=Vector3.BACK
			back=horizontal.normalized()
		elif pose=="prone":
			# De bruços o eixo da pelve aponta para o chão. Atrás fica na horizontal do modelo.
			var rear:Vector3=-model_basis.z
			rear.y=0.
			if rear.length_squared()<.0001:rear=Vector3.FORWARD
			back=rear.normalized()
		else:
			# Lado das nádegas. Um único referencial: meio dos glúteos menos a vagina.
			back=adult.rear_horizontal() if adult.has_method("rear_horizontal") else -model_basis.z.normalized()
	elif kind=="oral":
		# Em frente ao rosto, um pouco acima. A horizontal do modelo evita que o
		# olhar caia no alto da cabeça quando ela está com o queixo baixo.
		var model_basis:Basis=adult._model_basis() if adult.has_method("_model_basis") else game.sk.global_basis
		var horizontal:Vector3=model_basis.z
		horizontal.y=0.
		if horizontal.length_squared()<.0001:horizontal=Vector3.BACK
		back=(horizontal.normalized()+up*.12).normalized()
	else:
		back=adult.rear_horizontal() if adult.has_method("rear_horizontal") else -adult._model_basis().z.normalized()
	var look_target:Vector3=point
	var hint:Vector3=look_target+back*float(spec.reach)+up*float(spec.height)
	var to_point:=look_target-hint
	var direction:=back if to_point.length_squared()<.000001 else to_point.normalized()
	var basis:=Basis.looking_at(direction,up)
	# O tip em espaço de câmera já inclui a ereção corrente da peça. Na posição
	# do quadril a lente sai por uma distância fixa e o tip é cravado no ponto;
	# nas outras a peça continua em frente à lente, como antes.
	if bool(spec.get("hip",false)):
		var distance:float=adult.cam_reach()+float(spec.push)+float(spec.get("lens",0.))
		want_eye=_floor(point-direction*distance,float(spec.floor))
		# O tip nasce à frente dos lábios, na distância de conforto; sem isso ele
		# é cravado na âncora e parece colado. O quadro não depende disso: a
		# lente continua na mesma distância da boca. O avanço da peça soma ao gap
		# e o portão da barra só libera depois dos lábios.
		game.framing.station_push=maxf(distance-float(spec.get("gap",0.))+adult.oral_advance(),.05)
		game.framing.station_gap=float(spec.get("gap",0.))-adult.oral_advance()
	else:
		# `pull` (S25 round 3) so afasta o olho da estacao — nao toca o
		# `push`, que define o standoff da peca (`_pose_standoff`).
		want_eye=_floor(point-basis*adult.cam_tip()-direction*(float(spec.push)+float(spec.get("pull",0.))),float(spec.floor))
		game.framing.station_push=-1.
		game.framing.station_gap=0.
	# O desvio vertical da lente desce o quadro para o rosto inteiro entrar, sem
	# mexer na mira.
	want_look=look_target
	game.framing.station_shift=float(spec.get("shift",0.))

func _floor(point:Vector3,clearance:float)->Vector3:
	if game==null or game.camera==null:return point
	var space:PhysicsDirectSpaceState3D=game.get_world_3d().direct_space_state
	var mask:int=game.profile.ground_mask if game.profile!=null else 1
	var ground:float=game.player.ground_y(space,mask,point)
	if point.y<ground+clearance:point.y=ground+clearance
	return point

func step(dt:float)->void:
	var parked:=id!="free" and game!=null and game.get("observation")!=null and bool(game.observation.detached)
	var held_eye:=eye
	var held_look:=look
	if id=="free":
		blend=move_toward(blend,0.,dt*BLEND)
		if blend<=0.:return
	else:blend=move_toward(blend,1.,dt*BLEND)
	want()
	# S25 round 4 (decisão do dono): o corte automático para close frontal
	# em rear (N2) está DESLIGADO — a câmera saltava para a frente dela
	# sozinha, 4 s a cada 20 s, sem entrada do usuário. O `cut_active`
	# fica sempre falso; o mecanismo (constantes + ramo do overlay) fica
	# dormente para um gatilho explícito futuro. A variante do olhar para
	# trás continua sendo a do V15 (~135°, cabeça + tronco), não o corte.
	cut_time=0.
	game.framing.cut_active=false
	# Soltar o olhar congela o quadro. A estação não persegue o corpo nem o passeio.
	if parked:
		eye=held_eye
		look=held_look
		game.framing.station=true
		game.framing.station_eye=eye
		game.framing.station_look=look
		return
	var ease:=clampf(dt*lerpf(BLEND,TRACK,blend),0.,1.)
	eye=eye.lerp(want_eye,ease)
	look=look.lerp(want_look,ease)
	game.framing.station=true
	game.framing.station_eye=eye
	game.framing.station_look=look
