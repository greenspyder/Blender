extends SceneTree
func _init() -> void: _run.call_deferred()
func bg(s: Skeleton3D, n: String) -> Vector3:
	var i := s.find_bone(n)
	return (s.global_transform * s.get_bone_global_pose(i)).origin if i >= 0 else Vector3(999,999,999)
func _run() -> void:
	var vp := SubViewport.new(); vp.size = Vector2i(720,720)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var st: Node = load("res://ui/menu_v2/pose_stage.tscn").instantiate()
	st.set_meta("pose_id","blow"); st.set_meta("pose_script_path","res://poses/hibana_blow.gd")
	vp.add_child(st)
	for i in 12: await process_frame
	st.set_process(false)
	var skin: Skeleton3D = st.get("_skeleton")
	var ref: Skeleton3D = st.get("_pose_skeleton")
	var male: Skeleton3D = st.get("_male_skeleton")
	var hyb = st.get("_hybrid"); var core = hyb.core
	print("[piece_root_w] ", st.get("_piece_root_w"), " axis=", st.get("_piece_axis"))
	for bn in ["DEF-spine","DEF-spine.001","DEF-spine.002","DEF-spine.003","DEF-spine.004","DEF-spine.005","DEF-spine.006","DEF-thigh.L","DEF-shin.L","DEF-foot.L","DEF-thigh.R","DEF-shin.R","DEF-foot.R","DEF-upper_arm.L","DEF-forearm.L","DEF-hand.L","DEF-upper_arm.R","DEF-forearm.R","DEF-hand.R","DEF-breast.L","DEF-breast.R","DEF-lip.T.L.001","DEF-lip.T.R.001","DEF-forehead.L","DEF-forehead.R","DEF-chin"]:
		print("[her_ref] ", bn, " ", bg(ref,bn), " parent=", ref.get_bone_parent(ref.find_bone(bn)))
	for bn in ["DEF-spine","DEF-spine.001","DEF-spine.002","DEF-spine.003","DEF-spine.006","DEF-thigh.L","DEF-shin.L","DEF-foot.L","DEF-thigh.R","DEF-shin.R","DEF-foot.R","DEF-upper_arm.L","DEF-hand.L","DEF-upper_arm.R","DEF-hand.R"]:
		print("[male] ", bn, " ", bg(male,bn), " parent=", male.get_bone_parent(male.find_bone(bn)))
	print("[male_model] pos=", (st.get("_male_model") as Node3D).position, " global=", (st.get("_male_model") as Node3D).global_position)
	print("[her_model] pos=", (st.get("_model") as Node3D).position, " mount=", (st.get("_mount") as Node3D).global_position if st.get("_mount") else "?")
	for role in hyb._roles:
		var b: RigidBody3D = core.bodies[role]
		print("[seg] ", role, " pos=", b.global_position, " target=", core.targets[role].origin if core.targets.has(role) else Vector3.ZERO)
	var model: Node = st.get("_model")
	for n in model.find_children("*","MeshInstance3D",true,false):
		var mi := n as MeshInstance3D
		var mats := []
		for si in mi.mesh.get_surface_count():
			var m = mi.get_surface_override_material(si)
			if m == null: m = mi.mesh.surface_get_material(si)
			mats.append(str(si)+":"+(m.resource_name if m else "null")+":"+ (str(m.albedo_color) if m is StandardMaterial3D else (m.get_class() if m else "")))
		print("[mesh] ", mi.name, " visible=", mi.visible, " surfaces=", mi.mesh.get_surface_count(), " blendshapes=", mi.mesh.get_blend_shape_count(), " mats=", mats)
	quit()
