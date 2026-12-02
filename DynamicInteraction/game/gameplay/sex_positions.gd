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
	"oral":{"name":"Oral / Frontal","primary":"oral","base":6,"zoom":.62,"reach":.58,"height":.17,"floor":.05,"push":.018,"lens":.235,"shift":.09,"gap":.022,"hip":true},
	"rear":{"name":"Traseira / Nádegas","primary":"vaginal","base":3,"zoom":1.50,"reach":.60,"height":.16,"floor":.10,"push":.045},
}
const ORDER:=["free","oral","rear"]
const BLEND:=2.4
const TRACK:=7.

var game
var adult
var id:="free"
var blend:=0.
var eye:=Vector3.ZERO
var look:=Vector3.ZERO
var want_eye:=Vector3.ZERO
var want_look:=Vector3.ZERO

func configure(owner)->void:
	game=owner
	adult=owner.adult

func list()->Array:return ORDER

func name_of(key:String)->String:
	return String(POSITIONS.get(key,POSITIONS.free).name)

func primary()->String:
	return String(POSITIONS.get(id,POSITIONS.free).primary)

func active()->bool:return id!="free"

func select(next:String)->void:
	if not POSITIONS.has(next) or next==id:return
	id=next
	blend=0.
	want()
	eye=game.framing.eye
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
	if point.is_equal_approx(Vector3.ZERO):return
	var spec:Dictionary=POSITIONS[id]
	var up:=Vector3.UP
	var frame:Transform3D=adult._bone_frame("head" if kind=="oral" else "pelvis")
	var back:Vector3
	if kind=="oral":
		# Em frente ao rosto, um pouco acima. A horizontal do modelo evita que o
		# olhar caia no alto da cabeça quando ela está com o queixo baixo.
		var horizontal:Vector3=game.sk.global_basis.z
		horizontal.y=0.
		if horizontal.length_squared()<.0001:horizontal=Vector3.BACK
		back=(horizontal.normalized()+up*.12).normalized()
	else:back=frame.basis.z.normalized()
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
		want_eye=_floor(point-basis*adult.cam_tip()-direction*float(spec.push),float(spec.floor))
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
	if id=="free":
		blend=move_toward(blend,0.,dt*BLEND)
		if blend<=0.:return
	else:blend=move_toward(blend,1.,dt*BLEND)
	want()
	var ease:=clampf(dt*lerpf(BLEND,TRACK,blend),0.,1.)
	eye=eye.lerp(want_eye,ease)
	look=look.lerp(want_look,ease)
	game.framing.station=true
	game.framing.station_eye=eye
	game.framing.station_look=look
