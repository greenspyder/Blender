extends Node3D
## Mãos visuais articuladas. Não têm colisor e não escrevem no esqueleto.

var slots:Dictionary={}
var fade:Dictionary={}

func _ready()->void:
	name="PlayerHands"

func sync(camera:Camera3D,rig,contacts:Array,dt:float)->void:
	var alive:Dictionary={}
	for item in contacts:
		var id=item.id
		alive[id]=true
		var hand=slots.get(id)
		if hand==null:
			hand=make_hand()
			add_child(hand)
			slots[id]=hand
			fade[id]=0.
		var goal:Vector3=rig.place_hand(camera,item.pixel,item.point,item.on_surface)
		var blend:=1.-exp(-14.*maxf(dt,0.001))
		if float(fade[id])<=0.:hand.global_position=goal
		else:hand.global_position=hand.global_position.lerp(goal,blend)
		aim(hand,camera,item)
		var curl:=clampf(float(item.get("curl",0.35)),0.,1.)
		pose(hand,curl)
		fade[id]=move_toward(float(fade[id]),1.,dt*8.)
		hand.visible=true
		paint(hand,float(fade[id]))
	var stale:Array=[]
	for id in slots:
		if alive.has(id):continue
		fade[id]=move_toward(float(fade[id]),0.,dt*10.)
		paint(slots[id],float(fade[id]))
		if float(fade[id])<=0.01:stale.append(id)
	for id in stale:
		slots[id].queue_free()
		slots.erase(id)
		fade.erase(id)

func aim(hand:Node3D,camera:Camera3D,item:Dictionary)->void:
	var normal:Vector3=item.get("normal",Vector3.UP)
	if normal.length_squared()<0.0001 and camera!=null:normal=-camera.global_basis.z
	if normal.length_squared()<0.0001:return
	var up:=Vector3.UP
	if absf(normal.normalized().dot(up))>0.92:up=Vector3.FORWARD
	var look:=hand.global_position+normal.normalized()*0.2
	if look.distance_squared_to(hand.global_position)>0.0001:hand.look_at(look,up)

func pose(hand:Node3D,curl:float)->void:
	for child in hand.get_children():
		if not str(child.name).begins_with("finger"):continue
		child.rotation.x=deg_to_rad(-58.*curl)
		var outer:Node=child.get_node_or_null("outer")
		if outer!=null:outer.rotation.x=deg_to_rad(-46.*curl)

func clear()->void:
	for id in slots:
		slots[id].queue_free()
	slots.clear()
	fade.clear()

func make_hand()->Node3D:
	var root:=Node3D.new()
	add_box(root,"palm",Vector3(0.086,0.02,0.064),Vector3.ZERO)
	for i in 4:
		var pivot:=Node3D.new()
		pivot.name="finger%d"%i
		pivot.position=Vector3(-0.03+float(i)*0.02,0.006,-0.03)
		root.add_child(pivot)
		add_box(pivot,"base",Vector3(0.014,0.012,0.026),Vector3(0,0,-0.014))
		var outer:=Node3D.new()
		outer.name="outer"
		outer.position=Vector3(0,0,-0.026)
		pivot.add_child(outer)
		add_box(outer,"tip",Vector3(0.012,0.01,0.022),Vector3(0,0,-0.012))
	var thumb:=Node3D.new()
	thumb.name="finger_thumb"
	thumb.position=Vector3(0.046,0.004,-0.004)
	thumb.rotation.z=deg_to_rad(28.)
	root.add_child(thumb)
	add_box(thumb,"base",Vector3(0.016,0.012,0.024),Vector3(0.008,0,-0.008))
	var outer:=Node3D.new()
	outer.name="outer"
	outer.position=Vector3(0.012,0,-0.016)
	thumb.add_child(outer)
	add_box(outer,"tip",Vector3(0.014,0.01,0.018),Vector3(0.006,0,-0.008))
	return root

func add_box(root:Node3D,part_name:String,size:Vector3,at:Vector3)->void:
	var part:=MeshInstance3D.new()
	part.name=part_name
	var mesh:=BoxMesh.new()
	mesh.size=size
	part.mesh=mesh
	part.position=at
	var material:=StandardMaterial3D.new()
	material.albedo_color=Color(0.97,0.8,0.76,0.)
	material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	material.roughness=0.64
	part.material_override=material
	part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(part)

func paint(root:Node3D,amount:float)->void:
	var color:=Color(0.97,0.8,0.76,clampf(amount,0.,1.))
	paint_node(root,color)

func paint_node(node:Node,color:Color)->void:
	if node is MeshInstance3D and node.material_override is StandardMaterial3D:
		node.material_override.albedo_color=color
	for child in node.get_children():
		paint_node(child,color)
