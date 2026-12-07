extends Node3D
## Mãos visuais. Sem colisor e sem escrita no esqueleto ou no Active Body.
## As mãos flutuantes do parceiro (slots -50/-51) usam a malha do Sketchfab
## (hands_vr.fbx, PolyOne Studio, CC BY 4.0 — ver assets/hands/CREDITS.md)
## em vez da mão procedural; as mãos dela e as de apresentação dos outros
## ramos continuam procedurais. A malha tem as DUAS mãos num único skinned
## mesh; mostra-se uma só colapsando o osso raiz da outra (J_Left/J_Right)
## para escala zero. O curl foi medido por sonda (s25_probe_hands_curl*.gd):
## +30 deg por junta em torno do X local do osso enrola o dedo para a
## palma, nos dois lados; o polegar fica no repouso (eixo não verificado).

const HAND_SCENE:="res://assets/hands/hands_vr.fbx"
const PARTNER_IDS:=[-50,-51]
const SKETCHFAB_SCALE:=0.9
const CURL_PER_JOINT:=deg_to_rad(30.)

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
			if int(id) in PARTNER_IDS:
				hand=make_sketchfab_hand(str(item.get("side","l")))
			else:
				hand=make_hand()
			add_child(hand)
			slots[id]=hand
			fade[id]=0.
		var normal:Vector3=item.get("normal",Vector3.UP)
		if normal.length_squared()<0.0001:normal=Vector3.UP
		normal=normal.normalized()
		var curl:=clampf(float(item.get("curl",0.12)),0.,1.)
		var opening:=clampf(float(item.get("aperture",1.-curl*.5)),.25,1.)
		var goal:Vector3=item.point+normal*(.02+.018*(1.-curl))
		if rig!=null and camera!=null:goal=rig.push_from_camera(camera,goal,camera.near+0.1)
		if float(fade[id])<=0.02:hand.global_position=goal
		else:hand.global_position=hand.global_position.lerp(goal,step)
		orient(hand,item,step)
		pose(hand,curl,opening,step)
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

func pose(hand:Node3D,curl:float,opening:float,blend:float)->void:
	var shut:=smoothstep(0.,1.,clampf(curl,0.,1.))
	if hand.has_meta("sketchfab"):
		var sk:Skeleton3D=hand.get_meta("skeleton")
		var target:=Quaternion(Vector3.RIGHT,CURL_PER_JOINT*shut)
		for bone in hand.get_meta("finger_bones"):
			var idx:=int(bone)
			sk.set_bone_pose_rotation(idx,sk.get_bone_pose_rotation(idx).slerp(target,blend))
		return
	var spread:=lerpf(.05,.2,clampf(opening,0.,1.))*(1.-shut*.6)
	for child in hand.get_children():
		var finger:=str(child.name)
		if not finger.begins_with("finger"):continue
		if finger=="finger_thumb":
			child.rotation.z=lerp_angle(child.rotation.z,deg_to_rad(lerpf(28.,52.,shut)),blend)
			child.rotation.y=lerp_angle(child.rotation.y,deg_to_rad(lerpf(-16.,-48.,shut)),blend)
			bend(child,deg_to_rad(lerpf(-8.,-46.,shut)),blend)
			var thumb_tip:Node=child.get_node_or_null("middle")
			if thumb_tip!=null:bend(thumb_tip,deg_to_rad(lerpf(-6.,-62.,shut)),blend)
			continue
		var index:=finger.right(1).to_int()
		var local:=clampf(shut*lerpf(.86,1.05,float(index)/3.),0.,1.)
		child.rotation.y=lerp_angle(child.rotation.y,(float(index)-1.5)*spread,blend)
		child.rotation.y=clampf(child.rotation.y,deg_to_rad(-18.),deg_to_rad(18.))
		bend(child,deg_to_rad(lerpf(-6.,-72.,local)),blend)
		var middle:Node=child.get_node_or_null("middle")
		if middle!=null:bend(middle,deg_to_rad(lerpf(-4.,-88.,local)),blend)
		var outer:Node=middle.get_node_or_null("outer") if middle!=null else null
		if outer!=null:bend(outer,deg_to_rad(lerpf(-2.,-70.,local)),blend)

func bend(joint:Node3D,target:float,blend:float)->void:
	joint.rotation.x=lerp_angle(joint.rotation.x,clampf(target,deg_to_rad(-95.),deg_to_rad(12.)),blend)

func clear()->void:
	for id in slots:slots[id].queue_free()
	slots.clear()
	fade.clear()

## Mão flutuante do parceiro com a malha do Sketchfab. A raiz do nó é o
## centro da palma (como na mão procedural), para o `sync` a colocar no
## alvo; os dedos apontam para -Z da raiz e a palma para +Y (a normal).
## Nomeação espelhada (N5 item 2): "l" do jogo = mão anatômica DIREITA —
## o parceiro encara ela, então a mão que pressiona breast_l/glute_l é a
## direita dele (J_Right); "r" é a esquerda dele (J_Left). A palma da mão
## esquerda está para -X e a da direita para +X no FBX (palmas voltadas
## uma para a outra), então a rotação modelo->raiz depende do lado.
func make_sketchfab_hand(side:String)->Node3D:
	var root:=Node3D.new()
	root.set_meta("sketchfab",true)
	var scene:PackedScene=load(HAND_SCENE)
	var model:Node3D=scene.instantiate()
	root.add_child(model)
	var sk:Skeleton3D=model.get_node("Skeleton3D")
	sk.reset_bone_poses()
	var keep:String="J_Right" if side=="l" else "J_Left"
	var drop:String="J_Left" if side=="l" else "J_Right"
	sk.set_bone_pose_scale(sk.find_bone(drop),Vector3.ZERO)
	var mesh_node:MeshInstance3D=sk.get_node("SM_HandsVR_Male")
	var mat:StandardMaterial3D=mesh_node.mesh.surface_get_material(0).duplicate()
	mat.albedo_color=Color(0.99,0.76,0.69,1.)
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness=0.8
	mesh_node.material_override=mat
	var fingers:Array=[]
	for finger in ["Index","Middle","Ring","Pinky"]:
		for joint in [1,2,3]:
			fingers.append(sk.find_bone(keep+"_Hand"+finger+str(joint)))
	root.set_meta("finger_bones",fingers)
	root.set_meta("skeleton",sk)
	var rot:=Basis(Vector3(0,1,0),Vector3(0,0,1),Vector3(1,0,0)) if side=="l" else Basis(Vector3(0,-1,0),Vector3(0,0,1),Vector3(-1,0,0))
	var wrist:Vector3=sk.get_bone_global_rest(sk.find_bone(keep+"_Hand")).origin
	var bases:=Vector3.ZERO
	for finger in ["Index","Middle","Ring","Pinky"]:
		bases+=sk.get_bone_global_rest(sk.find_bone(keep+"_Hand"+finger+"1")).origin
	bases/=4.
	var palm:Vector3=(wrist+bases)*0.5
	model.transform=Transform3D(rot.scaled(Vector3.ONE*SKETCHFAB_SCALE),rot*(-palm)*SKETCHFAB_SCALE)
	return root

func make_hand()->Node3D:
	var root:=Node3D.new()
	var skin:=material(Color(0.99,0.76,0.69))
	var nail:=material(Color(1.,0.86,0.84))
	add_mesh(root,"palm",palm_mesh(),Vector3(0,-0.004,0.006),Vector3(1.35,0.42,1.05),skin)
	var pad:=SphereMesh.new()
	pad.radius=0.02
	pad.height=0.04
	add_mesh(root,"pad",pad,Vector3(0.012,-0.01,0.012),Vector3(1.1,0.55,1.15),skin)
	var lengths:=[0.026,0.031,0.029,0.023]
	var radii:=[0.0074,0.0076,0.0072,0.0064]
	for i in 4:
		var pivot:=Node3D.new()
		pivot.name="finger%d"%i
		pivot.position=Vector3(-0.03+float(i)*0.02,0.001,-0.038+absf(float(i)-1.5)*0.002)
		root.add_child(pivot)
		var length:float=lengths[i]
		add_segment(pivot,"base",radii[i],length,skin)
		var middle:=Node3D.new()
		middle.name="middle"
		middle.position=Vector3(0,0,-length)
		pivot.add_child(middle)
		var mid_length:=length*.86
		add_segment(middle,"mid",radii[i]*.88,mid_length,skin)
		var outer:=Node3D.new()
		outer.name="outer"
		outer.position=Vector3(0,0,-mid_length)
		middle.add_child(outer)
		add_segment(outer,"tip",radii[i]*.72,length*.7,nail)
	var thumb:=Node3D.new()
	thumb.name="finger_thumb"
	thumb.position=Vector3(0.038,-0.004,0.01)
	thumb.rotation.z=deg_to_rad(28.)
	root.add_child(thumb)
	add_segment(thumb,"base",0.0082,0.022,skin)
	var thumb_mid:=Node3D.new()
	thumb_mid.name="middle"
	thumb_mid.position=Vector3(0.002,0,-0.022)
	thumb.add_child(thumb_mid)
	add_segment(thumb_mid,"tip",0.0066,0.018,nail)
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
