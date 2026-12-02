extends Node3D
## Mãos visuais. Sem colisor e sem escrita no esqueleto ou no Active Body.

var slots:Dictionary={}
var fade:Dictionary={}

func _ready()->void:
	name="PlayerHands"

func sync(camera:Camera3D,rig,contacts:Array,dt:float)->void:
	var alive:Dictionary={}
	var step:=1.-exp(-11.*maxf(dt,0.001))
	for item in contacts:
		var id=item.id
		alive[id]=true
		var hand=slots.get(id)
		if hand==null:
			hand=make_hand()
			add_child(hand)
			slots[id]=hand
			fade[id]=0.
		var normal:Vector3=item.get("normal",Vector3.UP)
		if normal.length_squared()<0.0001:normal=Vector3.UP
		normal=normal.normalized()
		var goal:Vector3=item.point+normal*0.028
		if rig!=null and camera!=null:goal=rig.push_from_camera(camera,goal,camera.near+0.1)
		if float(fade[id])<=0.02:hand.global_position=goal
		else:hand.global_position=hand.global_position.lerp(goal,step)
		orient(hand,item,step)
		pose(hand,clampf(float(item.get("curl",0.12)),0.,1.),step)
		fade[id]=move_toward(float(fade[id]),1.,dt*7.)
		reveal(hand,float(fade[id]))
	var stale:Array=[]
	for id in slots:
		if alive.has(id):continue
		fade[id]=move_toward(float(fade[id]),0.,dt*5.5)
		reveal(slots[id],float(fade[id]))
		if float(fade[id])<=0.02:stale.append(id)
	for id in stale:
		slots[id].queue_free()
		slots.erase(id)
		fade.erase(id)

func orient(hand:Node3D,item:Dictionary,blend:float)->void:
	var normal:Vector3=item.get("normal",Vector3.UP)
	if normal.length_squared()<0.0001:return
	normal=normal.normalized()
	var slide:Vector3=item.get("slide",Vector3.ZERO)
	var tangent:Vector3=slide-normal*slide.dot(normal)
	if tangent.length()<0.012:
		var fallback:Vector3=item.get("tangent",Vector3.RIGHT)
		tangent=fallback-normal*fallback.dot(normal)
	if tangent.length_squared()<0.000001:tangent=Vector3.FORWARD
	tangent=tangent.normalized()
	var z:=-tangent
	var x:=normal.cross(z)
	if x.length_squared()<0.000001:return
	x=x.normalized()
	var y:=z.cross(x).normalized()
	if y.dot(normal)<0.:
		x=-x
		y=-y
	var shown:=hand.scale
	var current:=Quaternion(hand.global_basis.orthonormalized())
	var next:=current.slerp(Quaternion(Basis(x,y,z).orthonormalized()),blend)
	hand.global_transform=Transform3D(Basis(next).scaled(shown),hand.global_position)

func pose(hand:Node3D,curl:float,blend:float)->void:
	var spread:=(1.-curl)*0.16
	for child in hand.get_children():
		var finger:=str(child.name)
		if not finger.begins_with("finger"):continue
		var index:=finger.right(1).to_int() if finger!="finger_thumb" else -1
		if finger=="finger_thumb":
			child.rotation.z=lerp_angle(child.rotation.z,deg_to_rad(34.+18.*curl),blend)
			child.rotation.y=lerp_angle(child.rotation.y,deg_to_rad(-18.-34.*curl),blend)
		else:
			child.rotation.y=lerp_angle(child.rotation.y,deg_to_rad((float(index)-1.5)*spread),blend)
			bend(child,deg_to_rad(-26.*curl),blend)
		var middle:Node=child.get_node_or_null("middle")
		if middle!=null:bend(middle,deg_to_rad(-42.*curl),blend)
		var outer:Node=child.get_node_or_null("outer")
		if outer==null and middle!=null:outer=middle.get_node_or_null("outer")
		if outer!=null:bend(outer,deg_to_rad(-34.*curl),blend)

func bend(joint:Node3D,target:float,blend:float)->void:
	joint.rotation.x=lerp_angle(joint.rotation.x,target,blend)

func clear()->void:
	for id in slots:slots[id].queue_free()
	slots.clear()
	fade.clear()

func make_hand()->Node3D:
	var root:=Node3D.new()
	var skin:=material(Color(0.99,0.76,0.69))
	var nail:=material(Color(1.,0.86,0.84))
	add_mesh(root,"palm",palm_mesh(),Vector3(0,-0.002,0.004),Vector3(1.15,0.38,1.28),skin)
	var pad:=SphereMesh.new()
	pad.radius=0.026
	pad.height=0.052
	add_mesh(root,"pad",pad,Vector3(0.01,-0.008,0.01),Vector3(0.9,0.42,0.95),skin)
	for i in 4:
		var pivot:=Node3D.new()
		pivot.name="finger%d"%i
		pivot.position=Vector3(-0.028+float(i)*0.0185,0.002,-0.034)
		root.add_child(pivot)
		add_segment(pivot,"base",0.0072,0.026,skin)
		var middle:=Node3D.new()
		middle.name="middle"
		middle.position=Vector3(0,0,-0.026)
		pivot.add_child(middle)
		add_segment(middle,"mid",0.0064,0.022,skin)
		var outer:=Node3D.new()
		outer.name="outer"
		outer.position=Vector3(0,0,-0.022)
		middle.add_child(outer)
		add_segment(outer,"tip",0.0054,0.018,skin if i==0 else nail)
	var thumb:=Node3D.new()
	thumb.name="finger_thumb"
	thumb.position=Vector3(0.034,-0.002,0.006)
	root.add_child(thumb)
	add_segment(thumb,"base",0.008,0.024,skin)
	var middle:=Node3D.new()
	middle.name="middle"
	middle.position=Vector3(0.004,0,-0.022)
	thumb.add_child(middle)
	add_segment(middle,"tip",0.0068,0.02,nail)
	return root

func palm_mesh()->SphereMesh:
	var mesh:=SphereMesh.new()
	mesh.radius=0.034
	mesh.height=0.068
	return mesh

func add_segment(pivot:Node3D,part_name:String,radius:float,length:float,skin:StandardMaterial3D)->void:
	var mesh:=CapsuleMesh.new()
	mesh.radius=radius
	mesh.height=length+radius*2.
	add_mesh(pivot,part_name,mesh,Vector3(0,0,-length*0.5),Vector3.ONE,skin,deg_to_rad(-90.))

func add_mesh(root:Node3D,part_name:String,mesh:Mesh,at:Vector3,scale_value:Vector3,skin:StandardMaterial3D,pitch:=0.)->void:
	var part:=MeshInstance3D.new()
	part.name=part_name
	part.mesh=mesh
	part.position=at
	part.scale=scale_value
	part.rotation.x=pitch
	part.material_override=skin.duplicate()
	part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(part)

func material(color:Color)->StandardMaterial3D:
	var surface:=StandardMaterial3D.new()
	surface.albedo_color=Color(color.r,color.g,color.b,0.)
	surface.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	surface.roughness=0.46
	surface.metallic=0.
	surface.rim_enabled=true
	surface.rim=0.18
	surface.rim_tint=0.35
	return surface

func reveal(root:Node3D,amount:float)->void:
	var shown:=clampf(amount,0.,1.)
	root.scale=Vector3.ONE*lerpf(0.84,1.,shown)
	root.visible=shown>0.01
	paint(root,shown)

func paint(root:Node3D,amount:float)->void:
	paint_node(root,amount)

func paint_node(node:Node,amount:float)->void:
	if node is MeshInstance3D and node.material_override is StandardMaterial3D:
		var color:Color=node.material_override.albedo_color
		if node.name=="tip":color=Color(1.,0.86,0.84,amount)
		else:color=Color(0.99,0.76,0.69,amount)
		node.material_override.albedo_color=color
	for child in node.get_children():paint_node(child,amount)
