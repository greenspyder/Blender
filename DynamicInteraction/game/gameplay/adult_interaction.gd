extends Node3D
## Visão em primeira pessoa com pênis controlável para cenas adultas.
##
## Como ligar os pontos:
## - Malha: atribua `model_scene` a uma cena cujo nó raiz fique na base e cresça
##   para -Z. Sem cena, a malha procedural abaixo é usada.
## - Bocas/seios/nádegas: as âncoras usam os ossos de `profile.bones`. A boca é
##   relativa a `head`, a vagina/ânus a `pelvis`, os seios a `chest` e as nádegas
##   a `pelvis`. Ajuste `ANCHORS` em metros por osso se o modelo mudar.
## - Reações faciais: `profile.facial_channels` (jaw, smile, blink) é lido aqui.
## - Seios/nádegas: formatos `chest_press` e `hip_press` da personagem.
## - A personagem continua sob o Active Body: só forças via `core.apply_grip`.
## - A barra de satisfação é própria; a mão visual reusa `procedural_hands`.

signal satisfaction_full
signal ejaculated

enum State { ATTACHED, DETACHED }

@export var model_scene:PackedScene

const REST_OFFSET:=Vector3(0.,-.08,-.34)
const REST_TILT:=18.
const DROPPED_HEIGHT:=.78
const AIM_LIMIT:=Vector2(30.,30.)
const HIDE_UP:=.52
const ZONE_RADIUS:=.075
const ZONE_DEPTH:=.18
const RATE_BASE:=5.
const RATE_DEPTH:=26.
const DECAY:=7.
const PULL_RANGE:=.30

# Deslocamento local por tipo de âncora, já escalado por `core.leg`.
const ANCHORS:={
	"oral":Vector3(0.,-.045,-.085),
	"vaginal":Vector3(0.,.012,-.075),
	"breast_l":Vector3(-.095,-.005,-.115),
	"breast_r":Vector3(.095,-.005,-.115),
	"glute_l":Vector3(-.092,.020,.090),
	"glute_r":Vector3(.092,.020,.090),
}
const CHEST_MORPHS:=["chest_press","Breast fix","BreastsSize"]
const HIP_MORPHS:=["hip_press","Butt fix","GlutesSize"]

var game
var camera:Camera3D
var core
var sk:Skeleton3D
var profile
var muscles
var root:Node
var state:=State.ATTACHED
var enabled:=true
var satisfaction:=0.
var ejaculation:=0.
var contact:=""
var depth:=0.
var aim:=Vector2.ZERO
var last_tip:=Vector3.ZERO
var speed:=0.
var sway:=0.

var pivot:Node3D
var tip:Marker3D
var sensor:Area3D
var spray:GPUParticles3D
var morph_meshes:Array[MeshInstance3D]=[]
var morph_cache:Dictionary={}
var bone_scale:Dictionary={}
var ease_morphs:Dictionary={}

var touch_id:=-99
var touch_part:=""
var touch_start:=Vector2.ZERO
var touch_last:=Vector2.ZERO
var touch_pull:=0.
var aim_grab:=false

var hud:CanvasLayer
var bar:ProgressBar
var caption:Label
var detach_button:Button
var mode_button:Button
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

func _build_mesh()->void:
	pivot=Node3D.new()
	pivot.name="Penis"
	add_child(pivot)
	var skin_material:=StandardMaterial3D.new()
	skin_material.albedo_color=Color(.93,.72,.66)
	skin_material.roughness=.52
	if model_scene!=null:
		var custom:=model_scene.instantiate()
		pivot.add_child(custom)
	if model_scene==null:
		_build_procedural(skin_material)
	tip=Marker3D.new()
	tip.name="Tip"
	tip.position=Vector3(0.,0.,-.255)
	pivot.add_child(tip)
	spray=_make_spray()
	tip.add_child(spray)
	_place_attached()

func _make_spray()->GPUParticles3D:
	var node:=GPUParticles3D.new()
	node.amount=18
	node.lifetime=.55
	node.one_shot=true
	node.explosiveness=1.
	node.emitting=false
	var process:=ParticleProcessMaterial.new()
	process.direction=Vector3(0.,0.,-1.)
	process.spread=16.
	process.initial_velocity_min=.8
	process.initial_velocity_max=1.7
	process.gravity=Vector3(0.,-3.2,0.)
	process.scale_min=.5
	process.scale_max=1.4
	node.process_material=process
	var drop:=SphereMesh.new()
	drop.radius=.011
	drop.height=.022
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color(.98,.97,.92)
	mat.roughness=.25
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a=.9
	drop.material=mat
	node.draw_pass_1=drop
	return node

func _build_sensor()->void:
	sensor=Area3D.new()
	sensor.collision_layer=2
	sensor.collision_mask=muscles.segment_layer if muscles!=null else 8
	sensor.monitoring=true
	sensor.monitorable=false
	for z in [-.10,-.20]:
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
	box.size=Vector2(220.,44.)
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
	var buttons:=HBoxContainer.new()
	buttons.position=Vector2(-8.,-96.)
	buttons.anchor_left=1.
	buttons.anchor_top=1.
	buttons.anchor_right=1.
	buttons.anchor_bottom=1.
	buttons.offset_left=-152.
	buttons.offset_top=-172.
	buttons.offset_right=-8.
	buttons.offset_bottom=-90.
	holder.add_child(buttons)
	detach_button=_hud_button(buttons,"Soltar",func():toggle_attach())
	mode_button=_hud_button(buttons,"Adulto",func():set_enabled(not enabled))

func _hud_button(parent:Control,text_:String,action:Callable)->Button:
	var node:=Button.new()
	node.text=text_
	node.custom_minimum_size=Vector2(70.,42.)
	node.pressed.connect(action)
	parent.add_child(node)
	return node

func blocks_input(pixel:Vector2)->bool:
	return enabled and hud!=null and (detach_button.get_global_rect().has_point(pixel) or mode_button.get_global_rect().has_point(pixel))

func set_enabled(value:bool)->void:
	enabled=value
	pivot.visible=value
	if mode_button!=null:mode_button.text="Adulto" if value else "Normal"
	if not value:
		cancel_touch()
		contact=""
		satisfaction=0.
		bar.value=0.
		Reseta()

func Reseta()->void:
	_apply_morph("mouth_open",0.)
	ease_morphs.clear()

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

func _place_attached()->void:
	if camera==null:return
	pivot.transform=Transform3D(Basis.from_euler(Vector3(deg_to_rad(REST_TILT+aim.y),deg_to_rad(aim.x),0.)),REST_OFFSET)

func attach_to(camera_:Camera3D,keep_global:=false)->void:
	camera=camera_
	if pivot.get_parent()!=camera:pivot.reparent(camera,keep_global)
	state=State.ATTACHED
	aim=Vector2.ZERO
	_place_attached()
	if detach_button!=null:detach_button.text="Soltar"

func detach()->void:
	if state==State.DETACHED:return
	cancel_touch()
	var world:=pivot.global_transform
	var scene:Node=game.get_tree().current_scene
	if scene==null:scene=game.get_parent()
	pivot.reparent(scene,false)
	var dropped:=world.origin
	var low:=_dropped_y(world.origin)
	if world.origin.y>low+.05:dropped.y=low
	world.origin=dropped
	pivot.global_transform=world
	state=State.DETACHED
	contact=""
	if detach_button!=null:detach_button.text="Voltar"

func _dropped_y(point:Vector3)->float:
	var ground:=0.
	if game!=null and game.get_viewport()!=null and game.get_viewport().world_3d!=null:
		var mask:int=1
		if "profile" in game and game.profile!=null:mask=int(game.profile.ground_mask)
		var query:=PhysicsRayQueryParameters3D.create(point+Vector3.UP*4.,Vector3(point.x,-6.,point.z),mask)
		query.collide_with_areas=false
		var hit:Dictionary=game.get_viewport().world_3d.direct_space_state.intersect_ray(query)
		if not hit.is_empty():ground=hit.position.y
	return ground+DROPPED_HEIGHT

func reattach()->void:
	if state==State.ATTACHED:return
	var origin:=pivot.global_position
	var forward:=-pivot.global_basis.z.normalized()
	var eye:=origin-forward*.42+Vector3.UP*.08
	var look:=origin+forward*.35
	var direction:=(look-eye).normalized()
	game.framing.eye=eye
	game.framing.yaw=rad_to_deg(atan2(-direction.x,-direction.z))
	game.framing.pitch=clampf(-rad_to_deg(asin(clampf(direction.y,-1.,1.))),-65.,65.)
	game.framing.target=eye+direction*game.framing.distance
	game.player.position=eye
	game.update_camera()
	attach_to(game.camera,true)

func toggle_attach()->void:
	if state==State.ATTACHED:detach()
	else:reattach()

func _bone_point(role:String,local:Vector3)->Vector3:
	var id:int=int(core.ids.get(role,-1))
	if id<0:return core.bodies[role].global_position
	return sk.global_transform*sk.get_bone_global_pose(id)*local

func anchor(kind:String)->Vector3:
	var role:="head" if kind=="oral" else ("chest" if kind.begins_with("breast") else "pelvis")
	return _bone_point(role,ANCHORS[kind]*core.leg)

func anchors()->Dictionary:
	var result:Dictionary={}
	for kind in ANCHORS:result[kind]=anchor(kind)
	return result

func _screen(kind:String)->Vector2:
	return camera.unproject_position(anchor(kind))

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
		# A nádega divide espaço com o toque de quadril 1.3.5; só o centro dela a pega.
		var limit:=14. if kind.begins_with("glute") else 26.
		if distance<minf(best,limit) and _ray_distance(point)<.12:
			best=minf(best,limit)
			nearest=kind
	return nearest

func _penis_hit(pixel:Vector2)->bool:
	if pivot==null or not pivot.visible:return false
	var tip_px:=camera.unproject_position(tip.global_position)
	var base_px:=camera.unproject_position(pivot.global_position)
	return pixel.distance_to(Geometry2D.get_closest_point_to_segment(pixel,tip_px,base_px))<34.

func begin_touch(id:int,pixel:Vector2)->bool:
	if not enabled or state!=State.ATTACHED:return false
	var part:=part_at(pixel)
	if part!="":
		touch_id=id
		touch_part=part
		touch_start=pixel
		touch_last=pixel
		touch_pull=0.
		return true
	if aim_grab==false and _penis_hit(pixel):
		touch_id=id
		touch_part=""
		aim_grab=true
		touch_start=pixel
		touch_last=pixel
		return true
	return false

func has_touch(id:int)->bool:
	return touch_id==id

func drag_touch(id:int,pixel:Vector2)->void:
	if id!=touch_id:return
	var step:=pixel-touch_last
	touch_last=pixel
	if aim_grab:
		aim.x=clampf(aim.x+step.x*.22,-AIM_LIMIT.x,AIM_LIMIT.x)
		aim.y=clampf(aim.y+step.y*.22,-AIM_LIMIT.y,AIM_LIMIT.y)
		_place_attached()
		return
	touch_pull=clampf((pixel-touch_start).length()/85.,0.,1.)
	_set_part_morph(touch_part,touch_pull)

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
		if distance<best_distance:
			best_distance=distance
			best=kind
	return best

func _zone(kind:String)->Dictionary:
	var role:="head" if kind=="oral" else ("chest" if kind=="breast" else "pelvis")
	var id:int=int(core.ids.get(role,-1))
	if id<0:return {}
	var local:Vector3=ANCHORS[kind] if ANCHORS.has(kind) else (ANCHORS.breast_l+ANCHORS.breast_r)*.5
	var frame:=sk.global_transform*sk.get_bone_global_pose(id)
	var forward:=-frame.basis.z.normalized()
	var point:Vector3=frame*local*core.leg
	var offset:=tip.global_position-point
	var lateral:=(offset-forward*offset.dot(forward)).length()
	return {"kind":kind,"role":role,"local":local,"point":point,"forward":forward,"depth":offset.dot(forward),"lateral":lateral}

func stimulate(kind:String,depth_m:float,dt:float)->void:
	if ejaculation>0.:return
	var rate:=RATE_BASE+clampf(depth_m/ZONE_DEPTH,0.,1.)*RATE_DEPTH
	if kind=="oral":rate*=1.15
	elif kind=="breast":rate*=.9
	rate*=clampf(.55+speed*6.,.55,1.7)
	satisfaction=minf(100.,satisfaction+rate*dt)
	if satisfaction>=100.:_ejaculate()

func _ejaculate()->void:
	ejaculation=1.15
	flash=1.
	satisfaction=100.
	spray.restart()
	spray.emitting=true
	satisfaction_full.emit()
	ejaculated.emit()

func step(dt:float)->void:
	if not enabled or camera==null:return
	var moved:=tip.global_position.distance_to(last_tip)
	speed=lerpf(speed,moved/maxf(dt,.001),.25)
	last_tip=tip.global_position
	if pivot!=null:pivot.visible=enabled and not (state==State.ATTACHED and (-camera.global_basis.z).y>HIDE_UP)
	if ejaculation>0.:
		ejaculation=maxf(0.,ejaculation-dt)
		if ejaculation==0.:
			satisfaction=0.
			contact=""
			spray.emitting=false
			if state==State.DETACHED:reattach()
	depth=0.
	var found:=""
	if state==State.ATTACHED and ejaculation<=0.:
		var kind:=_overlap_kind()
		if kind!="":
			var zone:=_zone(kind)
			if not zone.is_empty() and zone.lateral<ZONE_RADIUS and zone.depth>-.045 and zone.depth<ZONE_DEPTH+.06:
				found=kind
				depth=clampf(zone.depth,0.,ZONE_DEPTH)
				if touch_id==-99:
					var weight:=clampf(1.-absf(zone.depth)/PULL_RANGE,0.,1.)
					var goal:Vector3=tip.global_position
					if kind=="oral":
						var point:Vector3=zone.point
						var direction:Vector3=(tip.global_position-point).normalized()
						goal=point+Vector3(0.,-.02,0.)*core.leg
					core.apply_grip(zone.role,zone.local*core.leg,goal,dt*weight)
	contact=found
	if contact!="":stimulate(contact,depth,dt)
	elif ejaculation<=0.:satisfaction=maxf(0.,satisfaction-DECAY*dt)
	if touch_id!=-99 and touch_part!="":_drag_part(dt)
	if bar!=null:bar.value=satisfaction
	if flash>0.:
		flash=maxf(0.,flash-dt*2.)
		bar.modulate=Color(1.,1.-flash*.45,1.-flash*.35,1.)
	elif bar!=null:bar.modulate=Color.WHITE
	_reactions(dt)

func _drag_part(dt:float)->void:
	var opens:=touch_pull
	if touch_part.begins_with("breast"):
		var side:=-1. if touch_part.ends_with("l") else 1.
		var point:=anchor(touch_part)
		var goal:=point-camera.global_basis.z*.045*opens+camera.global_basis.x*.012*side*opens
		core.apply_grip("chest",ANCHORS[touch_part]*core.leg,goal,dt*.8)
		_morph_scale("chest",Vector3(1.+opens*.05,1.,1.+opens*.09))
		_restore_scale("pelvis")
	else:
		var side:=-1. if touch_part.ends_with("l") else 1.
		var thigh:="thigh_l" if side<0 else "thigh_r"
		var point:=anchor(touch_part)
		var goal:=point+camera.global_basis.x*side*.055*opens-camera.global_basis.z*.02*opens
		core.apply_grip(thigh,Vector3.ZERO,goal,dt*.7)
		core.bodies.pelvis.apply_central_force(camera.global_basis.x*side*opens*12.)
		_morph_scale("pelvis",Vector3(1.+opens*.04,1.,1.+opens*.05))
		_restore_scale("chest")

func _reactions(dt:float)->void:
	var target_mouth:=0.
	var target_smile:=0.
	if contact=="oral":target_mouth=.32+clampf(depth/ZONE_DEPTH,0.,1.)*.45
	elif contact!="":target_mouth=.10+clampf(depth/ZONE_DEPTH,0.,1.)*.18
	if contact!="" or touch_id!=-99:target_smile=.22
	ease_morphs["mouth_open"]=target_mouth
	ease_morphs["smile"]=target_smile
	for name in ease_morphs:
		var values:Array=morph_cache.get(name,[])
		if values.is_empty():continue
		var actual:float=values[0].mesh.get_blend_shape_value(int(values[0].index))
		var next:=move_toward(actual,float(ease_morphs[name]),dt*3.5)
		for item in values:item.mesh.set_blend_shape_value(int(item.index),next)
	blink(dt)

var blink_clock:=0.
func blink(dt:float)->void:
	blink_clock=fmod(blink_clock+dt,4.3)
	var value:=clampf(1.-absf(blink_clock-4.0)/.09,0.,1.)
	_apply_morph("blink_l",value*.8)
	_apply_morph("blink_r",value*.8)

## Mãos visuais sobre o pênis e sobre a parte segurada. Reusa procedural_hands.
func hand_points()->Array:
	var result:Array=[]
	if not enabled or camera==null:return result
	if touch_part!="":
		var held:=anchor(touch_part)
		result.append(_hand(held,(camera.global_position-held).normalized(),.62))
		return result
	if contact=="":return result
	var forward:Vector3=-pivot.global_basis.z.normalized()
	var base:Vector3=pivot.global_position+forward*.13
	if contact=="oral":
		result.append(_hand(base,(camera.global_position-base).normalized(),.5))
		return result
	for side in [-1.,1.]:
		var point:Vector3=base+camera.global_basis.x*side*.030+forward*.035
		result.append(_hand(point,(camera.global_position-point).normalized(),.42))
	return result

var hand_counter:=0
func _hand(point:Vector3,normal:Vector3,curl:float)->Dictionary:
	hand_counter=(hand_counter+1)%900
	return {"id":-40-hand_counter,"point":point,"normal":normal,"curl":curl,"aperture":.8,"slide":Vector3.ZERO,"tangent":camera.global_basis.x,"on_surface":true,"pixel":camera.unproject_position(point)}

func _apply_morph(name:String,value:float)->void:
	for item in morph_cache.get(name,[]):
		var mesh:MeshInstance3D=item.mesh
		if is_instance_valid(mesh):mesh.set_blend_shape_value(int(item.index),value)

func _morph_scale(role:String,scale_:Vector3)->void:
	var id:int=int(core.ids.get(role,-1))
	if id<0:return
	if not bone_scale.has(role):bone_scale[role]=sk.get_bone_pose_scale(id)
	sk.set_bone_pose_scale(id,scale_)

func _restore_scale(role:String)->void:
	if not bone_scale.has(role):return
	var id:int=int(core.ids.get(role,-1))
	if id>=0:sk.set_bone_pose_scale(id,bone_scale[role])

