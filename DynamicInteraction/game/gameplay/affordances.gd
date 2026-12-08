extends RefCounted
## Camada de descoberta das interações. Estado só: qual forma está ativa,
## quais a pose oferece, a visibilidade do olho e os extremos da linha.
## Não escreve no esqueleto nem no Active Body. As mãos entram por
## `hand_contacts()` do jogo; o HUD só lê este estado.

const HEAD_RANGE:=.045
const HIP_OPEN:=.105
const HIP_IN:=.030
const CHEST_IN:=.060
const CHEST_SIDE:=.020
const PULL_PX:=85.
const ID_A:=-60
const ID_B:=-61

const POSE_FORMS:={
	"rear":["F1","F4","F5"],
	"chair":["F1","F4"],
	"prone":["F1","F4","F5"],
	"stand_lean":["F1","F4"],
	"chest_close":["F2","F4"],
	"oral":["F3","F4"],
	"low_front":["F3","F4"],
	"free":["F3","F5"],
}

const GLYPH:={
	"F1":"hands_hip",
	"F2":"hands_chest",
	"F3":"hand_head",
	"F4":"piece_advance",
	"F5":"hands_open_hip",
}

const INSTRUCTION:={
	"F1":"Arraste para os lados para abrir e fechar os dois lados juntos.",
	"F2":"Arraste para cima para juntar ao centro.",
	"F3":"Arraste para mover a cabeça para frente ou para trás.",
	"F4":"Arraste ao longo da linha para avançar e recuar.",
	"F5":"Arraste para os lados para abrir.",
}

var game
var visible:=true
var active:=""
var pull:=0.
## F3: -1 para trás, +1 para a frente. 0 deixa a mão na âncora da boca.
var head_shift:=0.
var gesture_id:=-99
var gesture_origin:=Vector2.ZERO
var gesture_pull:=0.
var gesture_shift:=0.
var gesture_insert:=0.

func bind(owner)->void:
	game=owner

func release()->void:
	active=""
	pull=0.
	head_shift=0.
	_end_gesture()

func select(form_id:String)->void:
	if form_id=="" or not _offered_ids().has(form_id):return
	active=form_id
	pull=0.
	head_shift=0.
	_end_gesture()

func instruction()->String:
	if active=="":return ""
	return String(INSTRUCTION.get(active,""))

func _pose()->String:
	if game==null or game.positions==null:return "free"
	return str(game.positions.id)

func _offered_ids()->Array:
	var pose:=_pose()
	if game!=null and game.positions!=null and game.positions.is_deprecated(pose):return []
	return POSE_FORMS.get(pose,[]).duplicate()

func _anchor(kind:String)->Vector3:
	if game==null or game.adult==null:return Vector3.ZERO
	return game.adult.anchor(kind)

func _on_screen(point:Vector3)->bool:
	var camera:Camera3D=game.camera if game!=null else null
	if camera==null:return false
	if camera.is_position_behind(point):return false
	var pixel:Vector2=camera.unproject_position(point)
	return camera.get_viewport().get_visible_rect().has_point(pixel)

func _head_point()->Vector3:
	if game==null or game.adult==null:return Vector3.ZERO
	return game.adult._bone_point("head",Vector3(0.,.135,0.)*game.adult.core.leg)

func _hip_mid()->Vector3:
	return (_anchor("glute_l")+_anchor("glute_r"))*.5

func _chest_mid()->Vector3:
	return (_anchor("breast_l")+_anchor("breast_r"))*.5

func anchor_of(form_id:String)->Vector3:
	match form_id:
		"F1","F5":return _hip_mid()
		"F2":return _chest_mid()
		"F3":return _head_point()
		"F4":
			if game!=null and game.adult!=null and game.adult.tip!=null:
				return game.adult.tip.global_position
			return Vector3.ZERO
	return Vector3.ZERO

## Ícones que a pose oferece e cuja âncora está no quadro. Com uma forma
## ativa os outros ficam (esbatidos no HUD) para a troca ser um toque.
func icons()->Array:
	if not visible:return []
	var out:Array=[]
	for form_id in _offered_ids():
		var point:Vector3=anchor_of(form_id)
		if not _on_screen(point):continue
		out.append(form_id)
	return out

func _opens()->float:
	return clampf(pow(maxf(pull,.001),.85),0.,1.)

func _camera()->Camera3D:
	return game.camera if game!=null else null

func _side_of(part:String)->float:
	return -1. if part.ends_with("l") else 1.

func hip_goal(part:String,opens:float)->Vector3:
	var point:=_anchor(part)
	if game!=null and game.adult!=null and game.adult._is_burnice():
		var frame:Transform3D=game.adult._bone_frame("pelvis")
		var lateral:Vector3=frame.basis.x.normalized()
		var side:=_side_of(part)
		var outward:Vector3=point-frame.origin
		if outward.length_squared()<.0001:outward=frame.basis.z
		outward=outward.normalized()
		return point+lateral*side*HIP_OPEN*opens+outward*.012*opens
	var camera:=_camera()
	if camera==null:return point
	var side2:=_side_of(part)
	return point+camera.global_basis.x*side2*HIP_OPEN*opens-camera.global_basis.z*HIP_IN*opens

func chest_goal(part:String,opens:float)->Vector3:
	var point:=_anchor(part)
	if game!=null and game.adult!=null and game.adult._is_burnice():
		var frame:Transform3D=game.adult._bone_frame("chest")
		var lateral:Vector3=frame.basis.x.normalized()
		var front:Vector3=frame.basis.z.normalized()
		var side:=_side_of(part)
		var medial:Vector3=-lateral*side
		var along:float=(_chest_mid()-point).dot(medial)
		var travel:float=minf(CHEST_IN*opens,maxf(along-.012,0.))
		return point+medial*travel+front*.016
	var camera:=_camera()
	if camera==null:return point
	var side2:=_side_of(part)
	return point-camera.global_basis.z*CHEST_IN*opens+camera.global_basis.x*CHEST_SIDE*side2*opens

func _facing()->Vector3:
	var camera:=_camera()
	var mouth:=_anchor("oral")
	if camera==null:return Vector3.FORWARD
	var out:Vector3=camera.global_position-mouth
	if out.length_squared()<.000001:return Vector3.FORWARD
	return out.normalized()

func head_goal()->Vector3:
	return _anchor("oral")+_facing()*head_shift*HEAD_RANGE

func line_world()->Array:
	if active=="":return []
	match active:
		"F1","F5":
			return [hip_goal("glute_l",1.),hip_goal("glute_r",1.)]
		"F2":
			var mid:=_chest_mid()
			var up:=Vector3.UP
			if game!=null and game.adult!=null:
				up=game.adult._bone_frame("chest").basis.y.normalized()
				return [mid,mid+up*game.adult.CHEST_TIP_UP*game.adult.core.leg]
			return [mid,mid+up*HEAD_RANGE]
		"F3":
			var mouth:=_anchor("oral")
			var facing:=_facing()
			return [mouth-facing*HEAD_RANGE,mouth+facing*HEAD_RANGE]
		"F4":
			if game==null or game.adult==null:return []
			return [game.adult.entry_retreat,game.adult.entry_limit]
	return []

func _pixel_to_segment(pixel:Vector2,a:Vector2,b:Vector2)->float:
	var ab:=b-a
	var den:=ab.length_squared()
	if den<1.:return pixel.distance_to(a)
	var t:=clampf((pixel-a).dot(ab)/den,0.,1.)
	return pixel.distance_to(a+ab*t)

func _line_pixel_distance(pixel:Vector2)->float:
	var camera:Camera3D=_camera()
	var ends:Array=line_world()
	if camera==null or ends.size()!=2:return 1e9
	if camera.is_position_behind(ends[0]) or camera.is_position_behind(ends[1]):return 1e9
	return _pixel_to_segment(pixel,camera.unproject_position(ends[0]),camera.unproject_position(ends[1]))

func _own_part_distance(pixel:Vector2)->float:
	if game==null or game.adult==null or _camera()==null:return 1e9
	var kinds:Array=[]
	match active:
		"F1","F5":kinds=["glute_l","glute_r"]
		"F2":kinds=["breast_l","breast_r"]
		"F3":kinds=["oral"]
		_:return 1e9
	var best:=1e9
	var camera:=_camera()
	for kind in kinds:
		var point:Vector3=game.adult.anchor(str(kind))
		if camera.is_position_behind(point):continue
		best=minf(best,camera.unproject_position(point).distance_to(pixel))
	return best

## A forma ganha quando o dedo está na linha ou na âncora dela e mais
## perto disso do que da haste. A haste no meio do eixo continua a soltar
## a forma (T6). Sem isto o quadril e o peito, cheios na tela, soltavam
## F2/F5 no primeiro arraste.
func claims_gesture(pixel:Vector2)->bool:
	if active=="" or game==null:return false
	var line_d:=_line_pixel_distance(pixel)
	if active=="F4":
		return line_d<=56. or (game.adult!=null and game.adult._penis_hit(pixel))
	var form_d:=minf(line_d,_own_part_distance(pixel))
	if form_d>56.:return false
	var shaft:=1e9
	if game.adult!=null:shaft=game.adult.shaft_pixel_distance(pixel)
	return form_d<=shaft

func _hand(point:Vector3,id:int,side:String)->Dictionary:
	var camera:=_camera()
	var normal:=Vector3.UP
	if camera!=null:
		normal=point-camera.global_position
	if normal.length_squared()<.0001:normal=Vector3.UP
	var curl:=lerpf(.30,.85,clampf(pull,0.,1.)) if active!="" else .30
	return game.adult._hand(point,normal.normalized(),curl,id,side)

## Ramo de `hand_contacts()`. F4 não injeta mãos. Ids estáveis -60/-61.
func hands()->Array:
	if active=="" or game==null or game.adult==null:return []
	var found:Array=[]
	match active:
		"F1","F5":
			var opens:=_opens()
			found.append(_hand(hip_goal("glute_l",opens),ID_A,"l"))
			found.append(_hand(hip_goal("glute_r",opens),ID_B,"r"))
		"F2":
			var opens2:=_opens()
			found.append(_hand(chest_goal("breast_l",opens2),ID_A,"l"))
			found.append(_hand(chest_goal("breast_r",opens2),ID_B,"r"))
		"F3":
			# Uma mão. O sufixo da âncora oral não diz o lado; "r" é a mão
			# única do parceiro (a confirmar — Apêndice A não cobre F3).
			found.append(_hand(head_goal(),ID_A,"r"))
	for item in found:
		item["mesh"]="sketchfab"
	return found

func _end_gesture()->void:
	gesture_id=-99

func begin_gesture(id:int,pixel:Vector2)->void:
	if active=="":return
	gesture_id=id
	gesture_origin=pixel
	gesture_pull=pull
	gesture_shift=head_shift
	gesture_insert=0.
	if game!=null and game.adult!=null:gesture_insert=game.adult.manual_insert_target

func drag_gesture(pixel:Vector2)->void:
	if gesture_id==-99 or active=="":return
	var delta:Vector2=pixel-gesture_origin
	match active:
		"F1":
			pull=clampf(gesture_pull+delta.x/PULL_PX,0.,1.)
		"F5":
			pull=clampf(gesture_pull+absf(delta.x)/PULL_PX,0.,1.)
		"F2":
			pull=clampf(gesture_pull+(gesture_origin.y-pixel.y)/PULL_PX,0.,1.)
		"F3":
			head_shift=clampf(gesture_shift+(gesture_origin.y-pixel.y)/PULL_PX,-1.,1.)
		"F4":
			_drag_piece(delta)

func _drag_piece(delta:Vector2)->void:
	var adult=game.adult
	if adult==null or adult.camera==null:return
	var retreat:Vector3=adult.entry_retreat
	var limit:Vector3=adult.entry_limit
	var camera:Camera3D=adult.camera
	if camera.is_position_behind(retreat) and camera.is_position_behind(limit):return
	var a:=camera.unproject_position(retreat)
	var b:=camera.unproject_position(limit)
	var axis:=b-a
	var span:float=adult._max_insert()
	var pix:float=axis.length()
	if pix<4.:
		axis=Vector2(0.,-1.)
		pix=40.
	else:
		axis=axis/pix
	var gain:float=span/maxf(pix,40.)
	if adult.manual_insert==0. and not adult.manual_override:
		adult.manual_insert_target=clampf(adult.oral_feed if adult._posed() else adult.auto_insert,0.,span)
		adult.manual_insert=adult.manual_insert_target
		gesture_insert=adult.manual_insert_target
	adult.manual_insert_target=clampf(gesture_insert+delta.dot(axis)*gain*adult.friction_gain(),0.,span)
	adult.manual_override=true

func end_gesture(id:int)->void:
	if id!=gesture_id:return
	gesture_id=-99

func has_gesture(id:int)->bool:
	return gesture_id==id
