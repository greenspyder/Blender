extends SceneTree
const OUT := "/home/hatch/workspace/scratch/boca-blow-postura-2026-12-13/renders"
var stage: Node
var vp: SubViewport
func _init() -> void: _run.call_deferred()
func bg(s: Skeleton3D, n: String) -> Vector3:
	var i := s.find_bone(n)
	if i < 0: return Vector3(999,999,999)
	return (s.global_transform * s.get_bone_global_pose(i)).origin
func shot(name: String) -> void:
	for i in 4: await process_frame
	var img: Image = vp.get_texture().get_image()
	print("[shot] ", name, " err=", img.save_png(OUT + "/" + name + ".png"))
func _run() -> void:
	var packed: PackedScene = load("res://ui/menu_v2/pose_stage.tscn")
	stage = packed.instantiate()
	stage.set_meta("pose_id", "blow")
	stage.set_meta("pose_script_path", "res://poses/hibana_blow.gd")
	vp = SubViewport.new(); vp.size = Vector2i(720,720)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp); vp.add_child(stage); stage.set_process(false)
	for i in 12: await process_frame
	stage.get_node("CanvasLayer").visible = false
	var la = stage.get_node("Camera3D").find_child("RealtimeLineart", true, false)
	if la: la.visible = false
	var hyb = stage.get("_hybrid")
	if hyb: hyb.set_process(false); hyb.set_physics_process(false)
	var model: Node = stage.get("_model")
	for n in model.find_children("*", "MeshInstance3D", true, false):
		var nm := String(n.name)
		if nm.begins_with("dress_001") or nm.begins_with("panties_001"):
			n.visible = false; print("[hide] ", nm)
		else: print("[visible] ", nm)
	stage.set("_time", 1.25); stage.call("_drive_motion")
	if hyb: hyb.sync_skin()
	for i in 6: await process_frame
	var skin: Skeleton3D = stage.get("_skeleton")
	print("[bones] count=", skin.get_bone_count())
	for i in skin.get_bone_count():
		var bn := skin.get_bone_name(i)
		if bn.contains("spine") or bn.contains("neck") or bn.contains("head") or bn.contains("jaw") or bn.contains("lip") or bn.contains("cheek") or bn.contains("chin") or bn.contains("thigh") or bn.contains("shin") or bn.contains("foot") or bn.contains("upper_arm") or bn.contains("forearm") or bn.contains("hand") or bn == "DEF-spine":
			print("[bone] ", bn, " parent=", skin.get_bone_name(skin.get_bone_parent(i)) if skin.get_bone_parent(i)>=0 else "-", " world=", bg(skin,bn))
	var lip_t := (bg(skin,"DEF-lip.T.L")+bg(skin,"DEF-lip.T.R"))*0.5
	var lip_b := (bg(skin,"DEF-lip.B.L")+bg(skin,"DEF-lip.B.R"))*0.5
	var mouth := (lip_t+lip_b)*0.5
	print("[mouth] ", mouth, " lip_gap_mm=", lip_t.distance_to(lip_b)*1000.0)
	print("[piece] axis=", stage.get("_piece_axis"), " root=", stage.get("_piece_root_w"), " tip=", stage.get("_piece_tip_w"), " tip-mouth_mm=", (stage.get("_piece_tip_w") as Vector3).distance_to(mouth)*1000.0)
	var male_skel: Skeleton3D = stage.get("_male_skeleton")
	if male_skel:
		for bn in ["DEF-spine","DEF-spine.001","DEF-spine.003","DEF-spine.006","DEF-thigh.L","DEF-thigh.R"]:
			print("[male-bone] ", bn, " ", bg(male_skel,bn))
	# AABB global dos meshes visiveis dela
	var aabb := AABB(); var first := true
	for n in model.find_children("*", "MeshInstance3D", true, false):
		if not n.visible: continue
		var a: AABB = n.global_transform * n.get_aabb()
		aabb = a if first else aabb.merge(a); first = false
	print("[aabb-hibana] pos=", aabb.position, " size=", aabb.size, " center=", aabb.get_center())
	var cam: Camera3D = stage.get_node("Camera3D")
	var c := aabb.get_center(); var d := maxf(aabb.size.length()*0.85, 1.2)
	cam.fov = 42.0
	var views := {"diag_wide_front": c+Vector3(0,0.15,d), "diag_wide_side": c+Vector3(d,0.15,0), "diag_wide_top": c+Vector3(d*0.55,d*0.75,d*0.55), "diag_wide_stagecam": Vector3(1.908,0.666,-1.582)}
	for v in views:
		cam.position = views[v]; cam.look_at(c, Vector3.UP)
		await shot(v)
	# close boca: direcao facing = boca - spine006
	var facing := (mouth - bg(skin,"DEF-spine.006")).normalized()
	var side := Vector3.UP.cross(facing).normalized()
	if side.length() < 0.1: side = Vector3.RIGHT
	print("[facing] ", facing, " side=", side)
	cam.fov = 34.0
	cam.position = mouth + facing*0.42 + Vector3.UP*0.10 + side*0.16
	cam.look_at(mouth, Vector3.UP)
	await shot("diag_close_boca")
	print("[diag] done")
	quit()
