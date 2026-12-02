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
		if to.length_squared()>.000001:
			var dir:=to.normalized()
			framing.yaw=rad_to_deg(atan2(-dir.x,-dir.z))
			framing.pitch=clampf(-rad_to_deg(asin(clampf(dir.y,-1.,1.))),-65.,65.)
		framing.eye=framing.station_eye
		game.player.position=framing.eye
		game.player.height=clampf(framing.eye.y,game.player.crouch_height,game.player.stand_height)
	detached=true
	framing.view_free=true
	returning=0.
	return true

func restore(game)->bool:
	if game==null or not detached:return false
	if returning>0.:
		_finish(game)
		return true
	if game.positions.active():
		# A estação continua dona da lente. O passeio guardado volta, senão o
		# yaw da estação fica grudado e o próximo ciclo herda o giro.
		_restore_orbit(game)
		detached=false
		game.framing.view_free=false
		returning=0.
		return true
	returning=.45
	return true

func _restore_orbit(game)->void:
	var framing=game.framing
	framing.yaw=saved_yaw
	framing.pitch=saved_pitch
	framing.zoom=saved_zoom
	framing.distance=saved_distance
	framing.target=saved_target
	framing.height=saved_height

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
	breath_phase+=dt*1.15
	var wave:=.5-.5*cos(breath_phase)
	var chest:int=int(game.core.ids.get("chest",-1))
	if chest>=0:
		var local:Vector3=Vector3(0.,.08,0.)*game.core.leg
		var point:Vector3=game.sk.global_transform*game.sk.get_bone_global_pose(chest)*local
		game.core.apply_grip("chest",local,point+Vector3.UP*.005*game.core.leg*wave,dt*.06*wave)
	if float(game.composer.actions.head.weight)>.2:return
	gaze_phase+=dt*.37
	var head:int=int(game.core.ids.get("head",-1))
	if head<0:return
	var crown_local:Vector3=Vector3(0.,.12,0.)*game.core.leg
	var crown:Vector3=game.sk.global_transform*game.sk.get_bone_global_pose(head)*crown_local
	var side:Vector3=game.sk.global_basis.x.normalized()*sin(gaze_phase)*.03*game.core.leg
	game.core.apply_grip("head",crown_local,crown+side+Vector3.UP*.004*game.core.leg,dt*.05)
