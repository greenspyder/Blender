extends Node3D
## Mãos visuais, só durante contato. Não participam da física.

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
		if camera!=null and camera.global_position.distance_squared_to(hand.global_position)>0.0001:
			hand.look_at(camera.global_position,Vector3.UP)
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

func clear()->void:
	for id in slots:
		slots[id].queue_free()
	slots.clear()
	fade.clear()

func make_hand()->Node3D:
	var root:=Node3D.new()
	add_box(root,Vector3(0.09,0.018,0.07),Vector3.ZERO)
	for i in 4:
		add_box(root,Vector3(0.014,0.012,0.045),Vector3(-0.03+float(i)*0.02,0.01,-0.045))
	add_box(root,Vector3(0.016,0.014,0.032),Vector3(0.048,0.004,-0.01))
	return root

func add_box(root:Node3D,size:Vector3,at:Vector3)->void:
	var part:=MeshInstance3D.new()
	var mesh:=BoxMesh.new()
	mesh.size=size
	part.mesh=mesh
	part.position=at
	var material:=StandardMaterial3D.new()
	material.albedo_color=Color(0.96,0.78,0.74,0.)
	material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	material.roughness=0.72
	part.material_override=material
	part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(part)

func paint(root:Node3D,amount:float)->void:
	var color:=Color(0.96,0.78,0.74,clampf(amount,0.,1.))
	for part in root.get_children():
		if part is MeshInstance3D and part.material_override is StandardMaterial3D:
			part.material_override.albedo_color=color
