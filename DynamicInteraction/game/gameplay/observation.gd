extends RefCounted
## A câmera observa. Ela não liga nem desliga a ação.
## Soltar o olhar guarda o quadro; voltar restaura. Interromper é outro caminho.
var detached:=false
var returning:=0.
var saved_eye:=Vector3.ZERO
var saved_yaw:=0.
var saved_pitch:=0.
var saved_zoom:=1.
var saved_distance:=1.
var saved_target:=Vector3.ZERO
var saved_height:=1.
var gaze_phase:=0.
var breath_phase:=0.
## S25 round 3 (item 3): recuo do olho ao soltar o olhar a partir de
## uma estacao, e o FOV fixo da camera solta (a personagem como assunto,
## a peca fora do centro).
const FREE_PULL:=0.9
const FREE_FOV:=55.

func release(game)->bool:
	if game==null or detached:return false
	var framing=game.framing
	saved_eye=framing.eye
	saved_yaw=framing.yaw
	saved_pitch=framing.pitch
	saved_zoom=framing.zoom
	saved_distance=framing.distance
	saved_target=framing.target
	saved_height=framing.height
	if framing.station:
		var to:Vector3=framing.station_look-framing.station_eye
		var dir:=Vector3.FORWARD
		if to.length_squared()>.000001:
			dir=to.normalized()
			framing.yaw=rad_to_deg(atan2(-dir.x,-dir.z))
			framing.pitch=clampf(-rad_to_deg(asin(clampf(dir.y,-1.,1.))),-65.,65.)
		framing.eye=framing.station_eye
		# S25 round 3 (item 3): a camera solta nascia no olho da
		# estacao, com o FOV e a distancia da estacao vazando — a peca
		# ficava no centro da tela (sonda r3-cam-framing: boca e
		# vaginal a (0,50, 0,50)). Ao soltar, o olho recua ao longo do
		# eixo da estacao e mira no centro do corpo, com FOV fixo — a
		# personagem e o assunto, a peca fica fora do centro. Sem
		# corpo (mock de teste), cai no comportamento antigo.
		var center:=_body_center(game)
		if center!=Vector3.ZERO:
			framing.eye=framing.station_eye-dir*FREE_PULL
			var to_center:Vector3=center-framing.eye
			if to_center.length_squared()>.000001:
				var cdir:=to_center.normalized()
				framing.yaw=rad_to_deg(atan2(-cdir.x,-cdir.z))
				framing.pitch=clampf(-rad_to_deg(asin(clampf(cdir.y,-1.,1.))),-65.,65.)
			framing.distance=to_center.length()
			framing.target=center
			# FOV fixo: o zoom e derivado da distancia, da altura e da
			# escala correntes (o FOV livre e
			# 2*atan(zoom*escala*altura/1.04*0.5/distancia)).
			var denom:=maxf(framing.scale_factor*framing.height,0.01)
			framing.zoom=2.*framing.distance*tan(deg_to_rad(FREE_FOV)*.5)*1.04/denom
		game.player.position=framing.eye
		game.player.height=clampf(framing.eye.y,game.player.crouch_height,game.player.stand_height)
	detached=true
	framing.view_free=true
	returning=0.
	return true

## Centro do corpo (meio da pelve e do peito, corpos fisicos). ZERO
## quando nao ha corpo — o release usa o quadro da estacao.
func _body_center(game)->Vector3:
	if game==null:return Vector3.ZERO
	var core=game.get("core")
	if core==null:return Vector3.ZERO
	var bodies=core.get("bodies")
	if bodies==null or not (bodies is Dictionary):return Vector3.ZERO
	var pelvis=bodies.get("pelvis")
	var chest=bodies.get("chest")
	if pelvis==null or chest==null:return Vector3.ZERO
	return (pelvis.global_position+chest.global_position)*.5

func restore(game)->bool:
	if game==null or not detached:return false
	# A volta é imediata. O blend de 0,45 s deixava `detached` preso e o
	# próximo Soltar olhar gravava o passeio por cima do quadro.
	_finish(game)
	return true

func bind(game)->void:
	detached=false
	returning=0.
	if game!=null:game.framing.view_free=false

func step(game,dt:float)->void:
	if game==null or returning<=0.:return
	var tick:=dt if dt>0. else 1./60.
	returning=maxf(0.,returning-tick)
	var framing=game.framing
	var blend:=1.-exp(-tick*7.)
	framing.eye=framing.eye.lerp(saved_eye,blend)
	framing.yaw=lerp_angle(deg_to_rad(framing.yaw),deg_to_rad(saved_yaw),blend)
	framing.yaw=rad_to_deg(framing.yaw)
	framing.pitch=lerpf(framing.pitch,saved_pitch,blend)
	framing.zoom=lerpf(framing.zoom,saved_zoom,blend)
	game.player.position=framing.eye
	game.player.height=framing.eye.y
	if returning==0.:_finish(game)

func _finish(game)->void:
	var framing=game.framing
	returning=0.
	detached=false
	framing.view_free=false
	framing.eye=saved_eye
	framing.yaw=saved_yaw
	framing.pitch=saved_pitch
	framing.zoom=saved_zoom
	framing.distance=saved_distance
	framing.target=saved_target
	framing.height=saved_height
	game.player.position=framing.eye
	game.player.height=clampf(framing.eye.y,game.player.crouch_height,game.player.stand_height)
	game.player.velocity=Vector3.ZERO

## Respiração e olhar só fora de uma posição e com a câmera no quadro.
## Soltar o olhar não puxa o corpo: a lente livre não é um alvo.
func rest(game,dt:float)->void:
	if game==null or detached or game.positions.active():return
	if game.core==null or game.core.bodies.is_empty():return
	# O esqueleto visível é `core.skin`. `game.sk` é a cópia numérica sob `$Model`
	# e não acompanha o corpo físico; o alvo é recalculado a cada quadro.
	var skel:Skeleton3D=game.sk
	if game.core.get("skin")!=null:skel=game.core.skin
	breath_phase+=dt*1.15
	var wave:=.5-.5*cos(breath_phase)
	var chest:int=int(game.core.ids.get("chest",-1))
	if chest>=0:
		var local:Vector3=Vector3(0.,.08,0.)*game.core.leg
		var point:Vector3=skel.global_transform*skel.get_bone_global_pose(chest)*local
		game.core.apply_grip("chest",local,point+Vector3.UP*.005*game.core.leg*wave,dt*.06*wave)
	if float(game.composer.actions.head.weight)>.2:return
	gaze_phase+=dt*.37
	var head:int=int(game.core.ids.get("head",-1))
	if head<0:return
	var crown_local:Vector3=Vector3(0.,.12,0.)*game.core.leg
	var crown:Vector3=skel.global_transform*skel.get_bone_global_pose(head)*crown_local
	var side:Vector3=skel.global_basis.x.normalized()*sin(gaze_phase)*.03*game.core.leg
	game.core.apply_grip("head",crown_local,crown+side+Vector3.UP*.004*game.core.leg,dt*.05)
