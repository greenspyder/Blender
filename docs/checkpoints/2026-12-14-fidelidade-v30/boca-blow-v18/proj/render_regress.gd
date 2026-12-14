extends SceneTree
## V4 regressao floor: ride/cum 300 ticks, politica NAO ligada (so blow).
## Hide dress_001*/panties_001*; body_010* nunca.
const OUT := "/home/hatch/workspace/scratch/boca-blow-v4-2026-12-13/renders"
var vp: SubViewport
func _init() -> void: _run.call_deferred()
func bg(s: Skeleton3D, n: String) -> Vector3:
	var i := s.find_bone(n)
	return (s.global_transform * s.get_bone_global_pose(i)).origin if i >= 0 else Vector3.ZERO
func _run() -> void:
	vp = SubViewport.new(); vp.size = Vector2i(720,720)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	for pose_id in ["ride","cum"]:
		var packed: PackedScene = load("res://ui/menu_v2/pose_stage.tscn")
		var st: Node = packed.instantiate()
		st.set_meta("pose_id", pose_id)
		st.set_meta("pose_script_path", "res://poses/hibana_"+pose_id+".gd")
		vp.add_child(st)
		for i in 12: await process_frame
		st.get_node("CanvasLayer").visible = false
		var model: Node = st.get("_model")
		for n in model.find_children("*","MeshInstance3D",true,false):
			var nm := String(n.name)
			if nm.begins_with("dress_001") or nm.begins_with("panties_001"):
				n.visible = false; print("[hide] ",nm)
		for step in 300: await physics_frame
		var hyb = st.get("_hybrid")
		var core = hyb.core if hyb else null
		var m: Dictionary = hyb.measure() if hyb else {}
		var sk: Skeleton3D = st.get("_skeleton")
		var ref: Skeleton3D = st.get("_pose_skeleton")
		print("[regress] ", JSON.stringify({"pose":pose_id,
			"pelvis_err_mm":snappedf(bg(sk,"DEF-spine").distance_to(bg(ref,"DEF-spine"))*1000,0),
			"pelvis_dy_mm":snappedf(float(m.get("pelvis_dy",0))*1000,0),
			"rms_mm":snappedf(float(m.get("rms",0))*1000,0),
			"max_deg":snappedf(float(m.get("max_deg",0)),1),
			"floor_pose":core.floor_pose if core else false,
			"policy":core.floor_contact_policy if core else false,
			"ramp":snappedf(core.floor_load_ramp,3) if core else -1,
			"support_scale":snappedf(core.support_scale,3) if core else -1,
			"active_support":str(core.active_support) if core else ""}))
		var c: Camera3D = st.get_node("Camera3D")
		c.fov = 42.0
		c.position = Vector3(0.55,1.05,2.35); c.look_at(Vector3(0,0.55,-0.25),Vector3.UP)
		for i in 4: await process_frame
		var img: Image = vp.get_texture().get_image()
		print("[shot] regress_",pose_id," err=",img.save_png(OUT+"/regress_"+pose_id+".png"))
		vp.remove_child(st); st.queue_free()
		for i in 6: await process_frame
	print("[regress] done")
	quit()
