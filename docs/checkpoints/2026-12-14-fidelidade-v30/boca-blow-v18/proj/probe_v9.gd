extends SceneTree
const OUT := "/home/hatch/workspace/scratch/boca-blow-v9-2026-12-14/renders"
var vp: SubViewport
func _init() -> void: _run.call_deferred()
func bg(s: Skeleton3D, n: String) -> Vector3:
	var i := s.find_bone(n)
	return (s.global_transform * s.get_bone_global_pose(i)).origin if i >= 0 else Vector3.ZERO
func shot(name: String) -> void:
	for i in 4: await process_frame
	var img: Image = vp.get_texture().get_image()
	print("[shot] ", name, " err=", img.save_png(OUT+"/"+name+".png"))
func marker(parent: Node, p: Vector3, c: Color, r := 0.004) -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new(); sm.radius = r; sm.height = r*2
	mi.mesh = sm
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mi.set_surface_override_material(0, m)
	parent.add_child(mi); mi.global_position = p

func _run() -> void:
	vp = SubViewport.new(); vp.size = Vector2i(720,720)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var packed: PackedScene = load("res://ui/menu_v2/pose_stage.tscn")
	var st: Node = packed.instantiate()
	st.set_meta("pose_id","blow")
	st.set_meta("pose_script_path","res://poses/hibana_blow.gd")
	vp.add_child(st)
	for i in 12: await process_frame
	st.get_node("CanvasLayer").visible = false
	var cam: Camera3D = st.get_node("Camera3D")
	var la = cam.find_child("RealtimeLineart", true, false)
	if la: la.visible = false
	var model: Node = st.get("_model")
	for n in model.find_children("*","MeshInstance3D",true,false):
		var nm := String(n.name)
		if nm.begins_with("dress_001") or nm.begins_with("panties_001"):
			n.visible = false; print("[hide] ",nm)
	st.set_process(false)
	for n in st.find_children("*","",true,false):
		n.set_physics_process(false); n.set_process(false)
	# masculino M como v8 baked
	var male_model: Node3D = st.get("_male_model")
	male_model.position += Vector3(-0.142984,-0.003082,-0.055984)
	var hyb = st.get("_hybrid"); hyb.sync_skin(); hyb.snap_to_reference()
	for n in st.find_children("*","RigidBody3D",true,false):
		n.freeze = true
	for i in 6: await process_frame
	hyb.sync_skin()
	for i in 3: await process_frame
	var skin: Skeleton3D = st.get("_skeleton")
	# ossos faciais
	for i in skin.get_bone_count():
		var bn := skin.get_bone_name(i)
		if bn.contains("lip") or bn.contains("jaw") or bn.contains("chin") or bn.contains("cheek") or bn.contains("forehead") or bn.contains("nose") or bn.contains("brow") or bn.contains("eye") or bn.contains("spine.006") or bn.contains("teeth") or bn.contains("tongue"):
			print("[bone] ",bn," ",bg(skin,bn))
	var mouth_bones := (bg(skin,"DEF-lip.T.L")+bg(skin,"DEF-lip.T.R")+bg(skin,"DEF-lip.B.L")+bg(skin,"DEF-lip.B.R"))*0.25
	var forehead := (bg(skin,"DEF-forehead.L")+bg(skin,"DEF-forehead.R"))*0.5
	var chin := bg(skin,"DEF-chin")
	var head_up := (forehead-chin).normalized()
	var corner_l := (bg(skin,"DEF-lip.T.L.001")+bg(skin,"DEF-lip.B.L.001"))*0.5
	var corner_r := (bg(skin,"DEF-lip.T.R.001")+bg(skin,"DEF-lip.B.R.001"))*0.5
	var side := (corner_r-corner_l).normalized()
	var facing := head_up.cross(side).normalized()
	if facing.dot(mouth_bones-bg(skin,"DEF-spine.006")) < 0.0: facing = -facing
	side = facing.cross(head_up).normalized()
	head_up = side.cross(facing).normalized()
	print("[frame] mouth_bones=",mouth_bones," forehead=",forehead," chin=",chin)
	print("[frame] head_up=",head_up," side=",side," facing=",facing)
	print("[frame] corner_l=",corner_l," corner_r=",corner_r," mouth_w_mm=",corner_l.distance_to(corner_r)*1000)
	print("[frame] forehead-chin_mm=",forehead.distance_to(chin)*1000," mouth-chin_mm=",mouth_bones.distance_to(chin)*1000)
	# head mesh surfaces
	print("[xform] model=",model.global_transform if model is Node3D else "?")
	print("[xform] skin=",skin.global_transform)
	var head: MeshInstance3D = null
	for n in model.find_children("*","MeshInstance3D",true,false):
		print("[mesh] ",n.name," visible=",n.visible," surfaces=",n.mesh.get_surface_count() if n.mesh else -1)
		if String(n.name) == "head_002": head = n
	print("[xform] head=",head.global_transform," skeleton_path=",head.skeleton)
	# skinning mats
	var mats := []
	for bi in head.skin.get_bind_count():
		var bname := head.skin.get_bind_name(bi)
		var bidx := skin.find_bone(bname)
		if bidx < 0: bidx = head.skin.get_bind_bone(bi)
		mats.append(skin.global_transform * skin.get_bone_global_pose(bidx) * head.skin.get_bind_pose(bi))
	for bi in head.skin.get_bind_count():
		var bn2 := head.skin.get_bind_name(bi)
		if bn2.contains("lip") or bn2=="DEF-spine.006":
			print("[bind] ",bn2," pose_origin=",head.skin.get_bind_pose(bi).origin)
	for si in head.mesh.get_surface_count():
		var mat = head.mesh.surface_get_material(si)
		var matname := "?"
		var texpath := ""
		if mat:
			matname = mat.resource_name
			if mat is StandardMaterial3D and mat.albedo_texture:
				texpath = mat.albedo_texture.resource_path
		var arr := head.mesh.surface_get_arrays(si)
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		var uvs: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
		var per := bones.size() / maxi(verts.size(),1)
		var c := Vector3.ZERO; var mn := Vector3(9,9,9); var mx := Vector3(-9,-9,-9)
		# coords no quadro da face relativas a mouth_bones: (side, head_up, facing) mm
		var fmn := Vector3(9,9,9); var fmx := Vector3(-9,-9,-9)
		var lip_c := Vector3.ZERO; var lip_w := 0.0; var lip_n := 0
		var t_c := Vector3.ZERO; var t_w := 0.0
		var b_c := Vector3.ZERO; var b_w := 0.0
		var uv_mn := Vector2(9,9); var uv_mx := Vector2(-9,-9)
		for vi in verts.size():
			var acc := Vector3.ZERO; var lw := 0.0; var tw := 0.0; var bw := 0.0
			for k in per:
				var w := weights[vi*per+k]
				if w > 0.0001:
					acc += w * (mats[bones[vi*per+k]] * verts[vi])
					var bn := head.skin.get_bind_name(bones[vi*per+k])
					if bn.begins_with("DEF-lip"):
						lw += w
						if bn.begins_with("DEF-lip.T"): tw += w
						if bn.begins_with("DEF-lip.B"): bw += w
			c += acc; mn = mn.min(acc); mx = mx.max(acc)
			var rel := acc - mouth_bones
			var fc := Vector3(rel.dot(side), rel.dot(head_up), rel.dot(facing))*1000.0
			fmn = fmn.min(fc); fmx = fmx.max(fc)
			if lw >= 0.5: lip_c += acc*lw; lip_w += lw; lip_n += 1
			if tw >= 0.5: t_c += acc*tw; t_w += tw
			if bw >= 0.5: b_c += acc*bw; b_w += bw
			if vi < uvs.size():
				uv_mn = uv_mn.min(uvs[vi]); uv_mx = uv_mx.max(uvs[vi])
		var rmn := Vector3(9,9,9); var rmx := Vector3(-9,-9,-9)
		for v in verts: rmn=rmn.min(v); rmx=rmx.max(v)
		print("[raw] ",si," bbox_min=",rmn," bbox_max=",rmx)
		c /= verts.size()
		var relc := c - mouth_bones
		print("[surf] ",si," mat=",matname," tex=",texpath," verts=",verts.size(),
			" centroid_face_mm=",Vector3(relc.dot(side),relc.dot(head_up),relc.dot(facing))*1000,
			" bbox_face_min_mm=",fmn," bbox_face_max_mm=",fmx,
			" uv_min=",uv_mn," uv_max=",uv_mx," lipverts=",lip_n)
		if lip_w > 0:
			var lc := lip_c/lip_w; var r := lc-mouth_bones
			print("[surf-lip] ",si," centroid=",lc," face_mm=",Vector3(r.dot(side),r.dot(head_up),r.dot(facing))*1000)
		if t_w > 0:
			var tc := t_c/t_w; var r2 := tc-mouth_bones
			print("[surf-lipT] ",si," centroid=",tc," face_mm=",Vector3(r2.dot(side),r2.dot(head_up),r2.dot(facing))*1000)
		if b_w > 0:
			var bc := b_c/b_w; var r3 := bc-mouth_bones
			print("[surf-lipB] ",si," centroid=",bc," face_mm=",Vector3(r3.dot(side),r3.dot(head_up),r3.dot(facing))*1000)
	for si2 in [6,8]:
		var mm := StandardMaterial3D.new()
		mm.albedo_color = Color(1,0,0) if si2==6 else Color(1,0.2,0.8)
		mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		head.set_surface_override_material(si2, mm)
	# marcadores candidatos + renders frontal / 3-4 (sem peca no caminho: esconde peca so na sonda)
	var penis: Node3D = st.get("_penis")
	if penis: penis.visible = false
	var male_m: Node3D = st.get("_male_model")
	if male_m: male_m.visible = false
	var s006 := skin.find_bone("DEF-spine.006")
	var oral_anchor_w: Vector3 = (skin.global_transform * skin.get_bone_global_pose(s006)) * Vector3(0,-0.030,0.138)
	print("[cand] oral_anchor_dict=",oral_anchor_w," dist_bones_mm=",oral_anchor_w.distance_to(mouth_bones)*1000)
	marker(st, oral_anchor_w, Color(0,1,1), 0.006)
	# grade de calibracao no quadro da face (origem mouth_bones): side x head_up, facing=-0.085
	for n in model.find_children("*","MeshInstance3D",true,false):
		if String(n.name).begins_with("hair_front"): n.visible=false; print("[probe-hide-hair] ",n.name)
	for si in range(-3,4):
		for ui in range(-1,6):
			var gp: Vector3 = mouth_bones + side*(si*0.020) + head_up*(ui*0.020) - facing*0.085
			var col := Color(1,1,1)
			if si==0 and ui==2: col=Color(1,0,1)
			elif si==0: col=Color(1,0.5,0)
			elif ui==2: col=Color(0,0.7,1)
			marker(st, gp, col, 0.0035 if col!=Color(1,0,1) else 0.006)
	print("[grid] magenta=side0,up40,facing-85; laranja=side0; azul=up40; passo20mm")
	marker(st, mouth_bones, Color(1,0,0), 0.005)
	marker(st, corner_l, Color(0,1,0))
	marker(st, corner_r, Color(0,0,1))
	marker(st, chin, Color(1,1,0))
	marker(st, forehead, Color(1,0,1))
	var target := mouth_bones + head_up*0.03 - facing*0.04
	cam.fov = 32.0
	cam.position = target + facing*0.65
	cam.look_at(target, head_up)
	await shot("probe_face_frontal")
	cam.position = target + (facing*0.75 + side*0.55 + head_up*0.18).normalized()*0.65
	cam.look_at(target, head_up)
	await shot("probe_face_34")
	cam.position = target + (facing*0.35 + side*0.9).normalized()*0.65
	cam.look_at(target, head_up)
	await shot("probe_face_lado")
	print("[probe] done")
	quit()
