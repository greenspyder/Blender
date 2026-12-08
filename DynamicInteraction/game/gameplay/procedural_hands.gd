extends Node3D
## Maos visuais flutuantes do parceiro (POV, V4/V11). Sem colisor e sem
## escrita no esqueleto ou no Active Body. So a malha do Sketchfab
## (hands_vr.fbx, PolyOne Studio, CC BY 4.0 — ver assets/hands/CREDITS.md)
## e renderizada: o `sync` so cria slot para contato com
## `mesh=="sketchfab"`; qualquer outro contato e ignorado (sem slot).
## S25 round 3: a mao geometrica/procedural (`make_hand`, palma de
## SphereMesh + dedos de CapsuleMesh) FOI DESCARTADA — nenhuma mao no
## jogo renderiza como geometrica. As maos DELA nao passam por aqui: a
## mao real dela vai ao alvo pelo esqueleto (`_follow_oral_grip`).
## A malha tem as DUAS mãos num único skinned mesh; mostra-se uma só
## colapsando o osso raiz da outra (J_Left/J_Right) para escala zero.
## O curl fecha a pegada (MCP 70°, PIP 85°, DIP 55°, polegar 50° em +X
## local). O polegar fica no repouso só quando o curl é zero.

const HAND_SCENE:="res://assets/hands/hands_vr.fbx"
const SKETCHFAB_SCALE:=0.9
## Pegada: MCP/PIP/DIP não fecham o mesmo ângulo. A palma encosta
## (vão de 28 mm aberta para 4 mm fechada). O polegar usa +X local —
## medido na malha: +45° em J_Right_HandThumb aproxima a ponta da palma
## (produto 0,55; Y 0,43; Z 0,18).
const GRASP_MCP:=deg_to_rad(70.)
const GRASP_PIP:=deg_to_rad(85.)
const GRASP_DIP:=deg_to_rad(55.)
const GRASP_THUMB:=deg_to_rad(50.)
const PALM_GAP_OPEN:=0.028
const PALM_GAP_SHUT:=0.004

var slots:Dictionary={}
var fade:Dictionary={}

func _ready()->void:
	name="PlayerHands"

func sync(camera:Camera3D,rig,contacts:Array,dt:float)->void:
	var alive:Dictionary={}
	var step:=1.-exp(-11.*maxf(dt,0.001))
	for item in contacts:
		var id=item.id
		# So contato com malha Sketchfab vira slot. Sem "mesh" nao ha
		# slot — nunca renderizar uma mao geometrica como contorno.
		if str(item.get("mesh",""))!="sketchfab":continue
		alive[id]=true
		var hand=slots.get(id)
		if hand==null:
			hand=make_sketchfab_hand(str(item.get("side","l")))
			add_child(hand)
			slots[id]=hand
			fade[id]=0.
		var normal:Vector3=item.get("normal",Vector3.UP)
		if normal.length_squared()<0.0001:normal=Vector3.UP
		normal=normal.normalized()
		var curl:=clampf(float(item.get("curl",0.12)),0.,1.)
		var opening:=clampf(float(item.get("aperture",1.-curl*.5)),.25,1.)
		var gap:=lerpf(PALM_GAP_OPEN,PALM_GAP_SHUT,curl)
		var goal:Vector3=item.point-normal*gap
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
	var sk:Skeleton3D=hand.get_meta("skeleton")
	var bends:Array=[GRASP_MCP,GRASP_PIP,GRASP_DIP]
	var fingers:Array=hand.get_meta("finger_bones")
	for i in fingers.size():
		var idx:=int(fingers[i])
		var target:=Quaternion(Vector3.RIGHT,float(bends[i%3])*shut)
		sk.set_bone_pose_rotation(idx,sk.get_bone_pose_rotation(idx).slerp(target,blend))
	if hand.has_meta("thumb_bones"):
		var thumb:=Quaternion(Vector3.RIGHT,GRASP_THUMB*shut)
		for bone in hand.get_meta("thumb_bones"):
			var idx2:=int(bone)
			sk.set_bone_pose_rotation(idx2,sk.get_bone_pose_rotation(idx2).slerp(thumb,blend))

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
	var thumbs:Array=[]
	for joint in [1,2,3]:
		var thumb_id:=sk.find_bone(keep+"_HandThumb"+str(joint))
		if thumb_id>=0:thumbs.append(thumb_id)
	root.set_meta("thumb_bones",thumbs)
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
		node.material_override.albedo_color=Color(color.r,color.g,color.b,amount)
	for child in node.get_children():paint_node(child,amount)
