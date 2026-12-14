extends SceneTree
## Prototipo scratch boca blow: antecipacao proximidade+velocidade, selo,
## succao na retirada, bloqueio desalinhado, limite+resistencia como estado.
## ANTES: jaw cosseno livre do frame (atual), peca independente (sem clamp).
## DEPOIS: controlador. Peca via set_piece_depth real do palco.
const OUT := "/home/hatch/workspace/scratch/boca-blow-prototipo-2026-12-13/renders"
const JAW_MAX_DEG := 12.0
const DEPTH_MAX := 0.055 # m alem do plano do labio
const ALIGN_MAX := 0.018
const PIECE_RADIUS := 0.021

var stage: Node
var vp: SubViewport
var skel: Skeleton3D # pose skeleton (alvo dos overrides)
var skin: Skeleton3D
var mouth := Vector3.ZERO
var facing := Vector3(0, 0, 1)
var side := Vector3(1, 0, 0)
var axis := Vector3.ZERO
var tip0 := Vector3.ZERO
var depth_at_lip := 0.0
var base_pose: Dictionary
var face_bones := ["DEF-jaw", "DEF-lip.T.L", "DEF-lip.B.L", "DEF-lip.T.R", "DEF-lip.B.R", "DEF-cheek.B.L", "DEF-cheek.B.R", "DEF-chin"]
var face_base_pos := {}
var jaw_deg := 0.0
var resistance := 0.0
var suction := 0.0
var head_follow := Vector3.ZERO
var penis_node: Node3D
var penis_base_pos := Vector3.ZERO
var rest_rot := {}
var rest_pos := {}

func _init() -> void:
	_run.call_deferred()

func _bg(s: Skeleton3D, name: String) -> Vector3:
	var idx := s.find_bone(name)
	return (s.global_transform * s.get_bone_global_pose(idx)).origin

func _sync() -> void:
	var hyb = stage.get("_hybrid")
	if hyb != null:
		hyb.sync_skin()

func _setup() -> void:
	var packed: PackedScene = load("res://ui/menu_v2/pose_stage.tscn")
	stage = packed.instantiate()
	stage.set_meta("pose_id", "base")
	stage.set_meta("pose_script_path", "res://poses/hibana_base.gd")
	stage.set_process(false)
	vp = SubViewport.new()
	vp.size = Vector2i(600, 600)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	vp.add_child(stage)
	stage.set_process(false)
	for i in 10:
		await process_frame
	stage.get_node("CanvasLayer").visible = false
	var male = stage.get("_male_model")
	if male != null:
		male.visible = false
		print("[hide] male_model (oclusao do close; peca mantida)")
	var la = stage.get_node("Camera3D").find_child("RealtimeLineart", true, false)
	if la != null:
		la.visible = false
	var hyb0 = stage.get("_hybrid")
	if hyb0 != null:
		hyb0.set_process(false)
		hyb0.set_physics_process(false)
		print("[proto] hybrid process desligado (present() sobrescrevia cabeca)")
	skin = stage.get("_skeleton")
	skel = stage.get("_pose_skeleton")
	if skel == null:
		skel = skin
	base_pose = stage.get("_base_pose")
	var model: Node = stage.get("_model")
	for n in model.find_children("*", "MeshInstance3D", true, false):
		var nm := String(n.name).to_lower()
		if nm.contains("dress") or nm.contains("panties"):
			n.visible = false
			print("[hide] ", n.name)
		else:
			print("[visible] ", n.name)
	stage.set("_time", 1.25) # frame 660, meio do foco
	stage.call("_drive_motion")
	_sync()
	for i in 4:
		await process_frame
	var lip_t := (_bg(skin, "DEF-lip.T.L") + _bg(skin, "DEF-lip.T.R")) * 0.5
	var lip_b := (_bg(skin, "DEF-lip.B.L") + _bg(skin, "DEF-lip.B.R")) * 0.5
	mouth = (lip_t + lip_b) * 0.5
	var spine := _bg(skin, "DEF-spine.006")
	facing = mouth - spine
	facing.y *= 0.4
	facing = facing.normalized()
	side = Vector3.UP.cross(facing).normalized()
	axis = stage.get("_piece_axis")
	tip0 = stage.get("_piece_tip_w")
	penis_node = stage.get("_penis")
	if penis_node == null:
		var ps: PackedScene = load("res://assets/penis_hibana.glb")
		penis_node = ps.instantiate()
		stage.get_node("Model").add_child(penis_node)
		for i in 4:
			await process_frame
		var pskel: Skeleton3D = penis_node.find_child("Skeleton3D", true, false)
		var b0 := _bg(pskel, "DEF-Bone")
		var t0 := _bg(pskel, "DEF-Bone.002")
		print("[piece-rest] base=", b0, " tip=", t0)
		# orienta eixo base->ponta para dentro da boca (inclinado p/ cima)
		var desired_axis := (-facing + Vector3.UP * 0.18).normalized()
		var cur_axis := (t0 - b0).normalized()
		var q := Quaternion(cur_axis, desired_axis)
		penis_node.global_transform = Transform3D(Basis(q), penis_node.global_position)
		for i in 4:
			await process_frame
		tip0 = _bg(pskel, "DEF-Bone.002")
		axis = desired_axis
		print("[piece-oriented] tip0=", tip0, " axis=", axis)
	depth_at_lip = (mouth - tip0).dot(axis)
	if penis_node != null:
		penis_base_pos = penis_node.position
	print("[setup] mouth=", mouth, " facing=", facing, " axis=", axis, " tip0=", tip0, " depth_at_lip_mm=", depth_at_lip * 1000.0, " lip_gap_mm=", lip_t.distance_to(lip_b) * 1000.0)
	for bname in ["DEF-jaw_master", "DEF-lip.B.L", "DEF-lip.B.R", "DEF-lip.B.L.001", "DEF-lip.B.R.001"]:
		var bi := skin.find_bone(bname)
		if bi >= 0:
			rest_rot[bname] = skin.get_bone_pose_rotation(bi)
			rest_pos[bname] = skin.get_bone_pose_position(bi)
	print("[rest] captured ", rest_rot.keys())
	_apply_jaw(0.0)
	_apply_suction(0.0)
	for i in 6:
		await process_frame
	for b in face_bones:
		face_base_pos[b] = _bg(skin, b)
	face_base_pos["DEF-spine.006"] = _bg(skin, "DEF-spine.006")
	var cam: Camera3D = stage.get_node("Camera3D")
	cam.fov = 34.0
	var fh := Vector3(facing.x, 0, facing.z).normalized()
	cam.position = mouth + fh * 0.33 + Vector3.UP * 0.19 + side * 0.15
	cam.look_at(mouth - Vector3.UP * 0.02, Vector3.UP)
	print("[setup] cam=", cam.position)

func _apply_jaw(deg: float) -> void:
	# DEF-jaw e folha (nao move labio/queixo: ver hierarquia GLB).
	# Atuador real: DEF-jaw_master (queixo/dentes/lingua) + DEF-lip.B desce.
	for s2 in [skel, skin]:
		var idx: int = s2.find_bone("DEF-jaw_master")
		if idx >= 0 and rest_rot.has("DEF-jaw_master"):
			s2.set_bone_pose_rotation(idx, rest_rot["DEF-jaw_master"] * Quaternion(Vector3.RIGHT, deg_to_rad(deg)))
		for bname in ["DEF-lip.B.L", "DEF-lip.B.R", "DEF-lip.B.L.001", "DEF-lip.B.R.001"]:
			var bi: int = s2.find_bone(bname)
			if bi >= 0 and rest_pos.has(bname):
				s2.set_bone_pose_position(bi, rest_pos[bname] + Vector3(0, -0.0016 * deg, 0.0004 * deg))

func _apply_suction(k: float) -> void:
	for bname in ["DEF-cheek.B.L", "DEF-cheek.B.R"]:
		for s2 in [skel, skin]:
			var idx: int = s2.find_bone(bname)
			if idx >= 0:
				s2.set_bone_pose_scale(idx, Vector3(1.0 - 0.30 * k, 1.0 - 0.12 * k, 1.0 - 0.30 * k))
	var idx2 := skel.find_bone("DEF-spine.006")
	if idx2 >= 0:
		var base: Dictionary = base_pose.get("DEF-spine.006", {"pos": Vector3.ZERO})
		var parent := skel.get_bone_parent(idx2)
		var pbasis := Basis.IDENTITY
		if parent >= 0:
			pbasis = (skel.global_transform * skel.get_bone_global_pose(parent)).basis
		skel.set_bone_pose_position(idx2, base["pos"] + pbasis.inverse() * head_follow)
		var idx3 := skin.find_bone("DEF-spine.006")
		if idx3 >= 0:
			skin.set_bone_pose_position(idx3, base["pos"] + pbasis.inverse() * head_follow)

## s = distancia ponta->plano do labio (m, >0 fora). depth do palco = depth_at_lip - s
func _place(s: float, a: float) -> void:
	stage.call("set_piece_depth", 0.0)
	if penis_node != null:
		var mount: Node3D = stage.get_node("Model")
		var desired_tip := mouth - axis * s + side * a
		var offset_w := desired_tip - tip0
		penis_node.position = penis_base_pos + mount.global_transform.affine_inverse().basis * offset_w

func _measure(tag: String, s: float, a: float) -> void:
	var lip_t := (_bg(skin, "DEF-lip.T.L") + _bg(skin, "DEF-lip.T.R")) * 0.5
	var lip_b := _bg(skin, "DEF-chin")
	var spine_d: Vector3 = _bg(skin, "DEF-spine.006") - face_base_pos["DEF-spine.006"]
	var max_local := 0.0
	var max_bone := ""
	for b in face_bones:
		var d: float = ((_bg(skin, b) - face_base_pos[b]) - spine_d).length()
		if d > max_local:
			max_local = d
			max_bone = b
	print("[measure] ", JSON.stringify({
		"tag": tag, "s_mm": snappedf(s * 1000.0, 0.1), "align_mm": a * 1000.0,
		"jaw_deg": snappedf(jaw_deg, 0.01), "lip_gap_mm": snappedf(lip_t.distance_to(lip_b) * 1000.0, 0.1),
		"resistance": snappedf(resistance, 0.001), "suction": snappedf(suction, 0.001),
		"tip_inside": s < 0.0, "max_local_mm": snappedf(max_local * 1000.0, 0.1), "max_local_bone": max_bone}))

func _shot(name: String) -> void:
	for i in 3:
		await process_frame
	var img: Image = vp.get_texture().get_image()
	print("[shot] ", name, " err=", img.save_png(OUT + "/" + name + ".png"))

func _control(s_cmd: float, a: float, vel: float, dt: float) -> float:
	var s := s_cmd
	var blocked := a > ALIGN_MAX and s < 0.004
	if blocked:
		s = maxf(s, 0.004)
	var depth := maxf(0.0, -s)
	var r_t := clampf(depth / DEPTH_MAX, 0.0, 1.0)
	r_t = r_t * r_t * (0.7 + 0.3 * clampf(PIECE_RADIUS / 0.021, 0.5, 1.6))
	resistance = lerpf(resistance, clampf(r_t, 0.0, 1.0), clampf(dt * 6.0, 0.0, 1.0))
	var over := depth > DEPTH_MAX
	if over:
		s = -DEPTH_MAX
	var prox := clampf(1.0 - maxf(s, 0.0) / 0.16, 0.0, 1.0)
	var speed_k := clampf(vel / 0.35, 0.0, 1.0)
	var thick_k := clampf((PIECE_RADIUS - 0.014) / 0.014, 0.0, 1.0)
	var anticipate := prox * (0.55 + 0.45 * speed_k) * (0.8 + 0.35 * thick_k)
	var seal := 0.78 + 0.22 * thick_k
	var target := 0.0
	if blocked:
		target = 0.18
	elif s > 0.0:
		target = clampf(anticipate, 0.0, 1.0)
	else:
		target = seal
	var withdrawing := vel < -0.02 and s > -0.02 and s < 0.06 and not blocked
	suction = lerpf(suction, 1.0 if withdrawing else 0.0, clampf(dt * 5.0, 0.0, 1.0))
	if withdrawing:
		target = maxf(target, seal * (1.0 - clampf(s / 0.06, 0.0, 1.0)))
		head_follow = facing * clampf(s, 0.0, 0.035) * suction
	else:
		head_follow = head_follow.lerp(Vector3.ZERO, clampf(dt * 5.0, 0.0, 1.0))
	if over:
		head_follow = -facing * 0.02
		target = 1.0
	jaw_deg = lerpf(jaw_deg, target * JAW_MAX_DEG, clampf(dt * 10.0, 0.0, 1.0))
	_apply_jaw(jaw_deg)
	_apply_suction(suction)
	return s

func _run() -> void:
	await _setup()
	var phases := [
		["1_aproximacao", 0.10, 0.0, 0.30],
		["2_contato_alinhado", -0.040, 0.0, 0.18],
		["3_retirada_succao", 0.030, 0.0, -0.22],
		["4_bloqueio_desalinhado", -0.040, 0.045, 0.25],
		["5_limite_profundidade", -0.14, 0.0, 0.30],
	]
	var frame := 635.0
	for ph in []:
		for step in 8:
			frame += 0.4
			var phase := fposmod(frame - 635.0, 70.0) / 70.0
			jaw_deg = 10.0 * 0.5 * (1.0 - cos(TAU * phase))
			resistance = 0.0
			suction = 0.0
			head_follow = Vector3.ZERO
			_apply_jaw(jaw_deg)
			_apply_suction(0.0)
			_place(ph[1], ph[2])
			await process_frame
		_measure("antes_" + ph[0], ph[1], ph[2])
		await _shot("antes_" + ph[0])
	jaw_deg = 0.0
	resistance = 0.0
	suction = 0.0
	head_follow = Vector3.ZERO
	# pre-roll: aproximacao de longe (antecipacao nasce antes do contato)
	for i in 11:
		var s_pre := lerpf(0.16, 0.10, i / 10.0)
		_control(s_pre, 0.0, 0.30, 1.0 / 30.0)
		_place(s_pre, 0.0)
		await process_frame
	for ph in [phases[4]]:
		var s_eff: float = ph[1]
		for step in 10:
			s_eff = _control(ph[1], ph[2], ph[3], 1.0 / 60.0)
			_place(s_eff, ph[2])
			await process_frame
		_measure("depois_" + ph[0], s_eff, ph[2])
		await _shot("depois_" + ph[0])
	print("[proto] done")
	quit()
