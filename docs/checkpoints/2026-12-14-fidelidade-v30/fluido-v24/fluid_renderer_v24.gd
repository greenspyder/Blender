extends Node3D
## Menu V2 — fluido renderizado (cum / gozar dentro).
##
## Reconstrói o fluido desenhado pelo amplected (Grease Pencil `cum.001`,
## `hibana_cum.blend`) a partir dos traços bakados (`fluid_<pose>.json`):
## cada onda é um ou mais loops fechados (o traço do artista volta para
## perto do início) e o preenchimento branco é o INTERIOR do loop — é
## isso que faz o depósito/poça, não uma fita fina. O material do traço
## é `Black.004`: fill branco (1,1,1,1) opaco, stroke escondido.
##
## Depois das ondas, o gozar dentro vaza/escorre por gravidade (filete +
## gotejamento + poça), com as taxas da pose (`inside_*_leak_rate`,
## `inside_*_drip_rate`, `pool_grow_rate`).
##
## O fluido é estado, não osso: o palco chama `update_fluid(frame, time)`
## em `_drive_motion` (o corpo da `cum` está congelado no source).

const FLUID_DATA_PATH_FMT := "res://ui/menu_v2/fluid_%s.json"
const FLOOR_Y := 0.02
const GRAVITY := 9.8
const STREAK_RADIUS := 0.004
const DRIP_MAX_RADIUS := 0.008
const POOL_MAX_RADIUS := 0.12
## Rebuild das malhas das ondas só quando o frame muda pelo menos isto
## (o loop é interpolado continuamente, mas 0,25 frame já é invisível).
const FRAME_QUANTUM := 0.25
## V2 proto: espessura/brilho do depósito e filetes múltiplos.
const RIM_RADIUS := 0.0055
const STREAK_COUNT := 5
const STREAK_OFFSETS := [Vector3(0,0,0), Vector3(0.018,0,0.006), Vector3(-0.016,0,0.010), Vector3(0.008,0,-0.014), Vector3(-0.010,0,-0.008)]
const STREAK_LEN_FRAC := [1.0, 0.72, 0.58, 0.42, 0.85]
const STREAK_RADII := [0.0075, 0.0055, 0.0048, 0.0038, 0.0062]

var _pose: RefCounted = null
var _skeleton: Skeleton3D = null
var _waves: Array = []
var _loops: Array = [] # {wave, frames, points, mesh, last_key}
var _flat_mat: StandardMaterial3D = null
var _vol_mat: StandardMaterial3D = null
var _streak: MeshInstance3D = null
var _drip: MeshInstance3D = null
var _pool: MeshInstance3D = null
var _leak_anchor := Vector3.ZERO
var _waves_end_frame := 0.0
var _waves_end_time := 0.0
var _fps := 24.0
var _focus_start := 740.0
var _leak_rate := 0.12
var _drip_rate := 0.08
var _pool_rate := 0.10
var _zone := "vaginal"
var _ready := false
var _oral_mode := false
var _streaks: Array = []
var _beads: Array = []
var _deposit_blobs: Array = []
var _pool_splats: Array = []
## V6 proto: FLUID_MODE=off|v2|v3|v4|v5|v6 (default v6 no scratch).
## v6 = contraste pocas (bake_v6: borda neutra opaca/nucleo branco/
## domo barriga-pelve maior), filetes esticados finos com necking +
## contas alongadas no tangente + material tubo fosco separado, cap
## oral malha UNICA (sem intersecoes de elipsoides), palco neutro liso.
## v5 = material translucido/brilho (alpha + vertex tint por espessura
## + rim), domo sombreado (normais bakadas), bordas suaves (saia dupla
## com fade), filetes so na pele do tronco (bake_v5.py), cap oral com
## janela bege menor. Gramatica: depositado, nunca jato/pulso.
var _mode := "v24"
var _floor_ao: MeshInstance3D = null
var _v3_loops: Array = [] # {frames, keys:[{points,normals,heights}], tris, mesh, last_key}
var _v3_leak_paths: Array = [] # [{points:[Vector3], normals:[Vector3]}]
var _v3_pool_center := Vector3.ZERO
var _v3_patch_mat: StandardMaterial3D = null
var _tube_mat: StandardMaterial3D = null
var _cap_mesh_v6: ArrayMesh = null
var _cap_key_v9 := ""
var _chan_dir_v9 := Vector2(0.72, -0.69)
var _chan_ctr_v9 := Vector2(0.0, 0.012)
var _piece_depth_v9 := 0.0
var _pool_ao: MeshInstance3D = null
var _pool_mesh_v8_cache: ArrayMesh = null
var _bead_mesh_v18_cache: ArrayMesh = null
var _bead_mesh_v19_cache: ArrayMesh = null
var _bead_mesh_v20_cache: ArrayMesh = null
var _bead_mesh_v21_cache: ArrayMesh = null
var _bead_mesh_v22_cache: ArrayMesh = null
var _bead_mesh_v23_cache: ArrayMesh = null


## Liga o fluido à pose. Falso quando a pose não tem fluido ou não há
## dados bakados — o palco ignora o fluido nesse caso.
func setup(pose: RefCounted, skeleton: Skeleton3D, pose_id: String) -> bool:
	_pose = pose
	_skeleton = skeleton
	var env_mode := OS.get_environment("FLUID_MODE")
	if env_mode in ["off", "v2", "v3", "v4", "v5", "v6", "v7", "v7a", "v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		_mode = env_mode
	print("[FluidRenderer] mode=", _mode, " pose=", pose_id)
	if _mode == "off":
		return false
	if not _pose.has_method("fluid_waves"):
		# V2: blow não tem fluid_waves nem fluid_blow.json — estado oral
		# procedural ancorado na boca (gozar dentro: entra, fica, vaza).
		if _pose.has_method("fluid_amount") and _pose.has_method("oral_anchor"):
			return _setup_oral()
		return false
	_waves = _pose.fluid_waves()
	if _waves.is_empty():
		return false
	# Taxas do gozar dentro (zona da pose).
	_zone = str(_pose.primary_zone()) if _pose.has_method("primary_zone") else "vaginal"
	if _zone == "oral":
		if _pose.has_method("inside_oral_leak_rate"):
			_leak_rate = float(_pose.inside_oral_leak_rate())
		if _pose.has_method("inside_oral_drip_rate"):
			_drip_rate = float(_pose.inside_oral_drip_rate())
	else:
		if _pose.has_method("inside_vaginal_leak_rate"):
			_leak_rate = float(_pose.inside_vaginal_leak_rate())
		if _pose.has_method("inside_vaginal_drip_rate"):
			_drip_rate = float(_pose.inside_vaginal_drip_rate())
	if _pose.has_method("pool_grow_rate"):
		_pool_rate = float(_pose.pool_grow_rate())
	# Frame -> tempo (inverso de frame_for_time, por duas amostras).
	if _pose.has_method("frame_for_time"):
		_focus_start = float(_pose.frame_for_time(0.0))
		_fps = float(_pose.frame_for_time(1.0)) - _focus_start
		if _fps <= 0.0:
			_fps = 24.0
	# Fim das ondas (última onda).
	_waves_end_frame = 0.0
	for w in _waves:
		_waves_end_frame = maxf(_waves_end_frame, float(w.get("end", 0.0)))
	_waves_end_time = (_waves_end_frame - _focus_start) / _fps
	if _mode in ["v3", "v4", "v5", "v6", "v7", "v7a", "v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		return _setup_v3(pose_id)
	# Dados bakados (loops resampleados, em coordenadas Godot).
	var path: String = FLUID_DATA_PATH_FMT % pose_id
	if not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	if not data.has("waves"):
		return false
	var baked: Array = data["waves"]
	# Materiais: depósito = branco plano (o fill do GP é sem luz);
	# filete/gota/poça = branco com um pouco de sombra (volume).
	# V2: depósito com volume/brilho (não decalque plano sem luz).
	_flat_mat = StandardMaterial3D.new()
	_flat_mat.albedo_color = Color(1.0, 0.995, 0.98, 1.0)
	_flat_mat.roughness = 0.16
	_flat_mat.metallic = 0.0
	_flat_mat.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	_flat_mat.clearcoat_enabled = true
	_flat_mat.clearcoat = 0.7
	_flat_mat.clearcoat_roughness = 0.25
	_flat_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var gloss := 0.35
	if _pose.has_method("fluid_gloss"):
		gloss = float(_pose.fluid_gloss())
	_vol_mat = StandardMaterial3D.new()
	_vol_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	_vol_mat.roughness = 0.14
	_vol_mat.clearcoat_enabled = true
	_vol_mat.clearcoat = 0.8
	_vol_mat.clearcoat_roughness = 0.2
	_vol_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	# Uma malha por loop (onda 1 tem 2 loops a partir de f788).
	_loops.clear()
	for wi in baked.size():
		var bw: Dictionary = baked[wi]
		for li in (bw.get("loops", []) as Array).size():
			var loop: Dictionary = (bw["loops"] as Array)[li]
			var mesh_instance := MeshInstance3D.new()
			mesh_instance.material_override = _flat_mat
			mesh_instance.visible = false
			mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mesh_instance)
			var rim := MeshInstance3D.new()
			rim.material_override = _vol_mat
			rim.visible = false
			rim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(rim)
			_loops.append({
				"wave": wi, "frames": loop.get("frames", []),
				"points": loop.get("points", []),
				"mesh": mesh_instance, "rim": rim, "last_key": -1.0,
			})
	if _loops.is_empty():
		return false
	# Âncora do vazamento: o ponto mais baixo do depósito (cheio).
	_leak_anchor = _deposit_low_point()
	# Filete (cilindro unitário, escalado por transform).
	_streak = MeshInstance3D.new()
	var streak_mesh := CylinderMesh.new()
	streak_mesh.top_radius = 1.0
	streak_mesh.bottom_radius = 1.0
	streak_mesh.height = 1.0
	streak_mesh.radial_segments = 8
	_streak.mesh = streak_mesh
	_streak.material_override = _vol_mat
	_streak.visible = false
	_streak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_streak)
	# Gota (esfera unitária).
	_drip = MeshInstance3D.new()
	var drip_mesh := SphereMesh.new()
	drip_mesh.radius = 1.0
	drip_mesh.height = 2.0
	drip_mesh.radial_segments = 12
	drip_mesh.rings = 6
	_drip.mesh = drip_mesh
	_drip.material_override = _vol_mat
	_drip.visible = false
	_drip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_drip)
	# Poça (disco unitário no chão).
	_pool = MeshInstance3D.new()
	var pool_mesh := CylinderMesh.new()
	pool_mesh.top_radius = 1.0
	pool_mesh.bottom_radius = 1.0
	pool_mesh.height = 1.0
	pool_mesh.radial_segments = 24
	_pool.mesh = pool_mesh
	_pool.material_override = _vol_mat
	_pool.visible = false
	_pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_pool)
	_build_leak_rig()
	_ready = true
	return true


## Ponto mais baixo do depósito quando todas as ondas estão cheias.
func _deposit_low_point() -> Vector3:
	var low := Vector3(0.0, 1e9, 0.0)
	var found := false
	for loop in _loops:
		var pts: Array = loop["points"]
		if pts.is_empty():
			continue
		var last: Array = pts[pts.size() - 1]
		for p in last:
			var v := Vector3(float(p[0]), float(p[1]), float(p[2]))
			if v.y < low.y:
				low = v
				found = true
	return low if found else Vector3.ZERO


## Interpolação do loop no frame: entre os dois keyframes que cercam o
## frame (loops resampleados para o mesmo N, mesma origem de arco).
## Vazio quando o frame é anterior ao primeiro keyframe do loop.
func _loop_at(loop: Dictionary, frame: float) -> PackedVector3Array:
	var frames: Array = loop["frames"]
	var points: Array = loop["points"]
	if frames.is_empty() or points.is_empty():
		return PackedVector3Array()
	if frame < float(frames[0]):
		return PackedVector3Array()
	if frame >= float(frames[frames.size() - 1]):
		return _to_vec3(points[points.size() - 1])
	var i := 0
	while i < frames.size() - 1 and float(frames[i + 1]) <= frame:
		i += 1
	var f0 := float(frames[i])
	var f1 := float(frames[i + 1])
	var t := 0.0 if f1 <= f0 else clampf((frame - f0) / (f1 - f0), 0.0, 1.0)
	var a: Array = points[i]
	var b: Array = points[i + 1]
	var out := PackedVector3Array()
	out.resize(a.size())
	for k in a.size():
		var va := Vector3(float(a[k][0]), float(a[k][1]), float(a[k][2]))
		var vb := Vector3(float(b[k][0]), float(b[k][1]), float(b[k][2]))
		out[k] = va.lerp(vb, t)
	return out


func _to_vec3(arr: Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(arr.size())
	for k in arr.size():
		out[k] = Vector3(float(arr[k][0]), float(arr[k][1]), float(arr[k][2]))
	return out


## Triangula o interior do loop (plano de melhor ajuste + triangulação
## 2D). O loop é 3D (deitado sobre o corpo); a projeção é só para
## triangular — os vértices ficam nos pontos 3D originais.
func _loop_mesh(points: PackedVector3Array) -> ArrayMesh:
	if points.size() < 3:
		return null
	# Normal do plano (Newell).
	var n := Vector3.ZERO
	for i in points.size():
		var a: Vector3 = points[i]
		var b: Vector3 = points[(i + 1) % points.size()]
		n.x += (a.y - b.y) * (a.z + b.z)
		n.y += (a.z - b.z) * (a.x + b.x)
		n.z += (a.x - b.x) * (a.y + b.y)
	if n.length() < 1e-9:
		return null
	n = n.normalized()
	# Base 2D: descarta o eixo dominante da normal.
	var ax := 0
	if absf(n.y) > absf(n.x) and absf(n.y) > absf(n.z):
		ax = 1
	elif absf(n.z) > absf(n.x) and absf(n.z) > absf(n.y):
		ax = 2
	var poly := PackedVector2Array()
	for p in points:
		if ax == 0:
			poly.append(Vector2(p.y, p.z))
		elif ax == 1:
			poly.append(Vector2(p.x, p.z))
		else:
			poly.append(Vector2(p.x, p.y))
	var tris := Geometry2D.triangulate_polygon(poly)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(n)
	if tris.is_empty():
		# Fallback: leque a partir do centróide.
		var c := Vector3.ZERO
		for p in points:
			c += p
		c /= float(points.size())
		for i in points.size():
			st.add_vertex(c)
			st.add_vertex(points[i])
			st.add_vertex(points[(i + 1) % points.size()])
	else:
		for idx in tris:
			st.add_vertex(points[idx])
	return st.commit()


## Posição global de um osso no esqueleto da pele (ou ZERO).
func _bone_global(bone_name: String) -> Vector3:
	if _skeleton == null:
		return Vector3.ZERO
	var idx := _skeleton.find_bone(bone_name)
	if idx < 0:
		return Vector3.ZERO
	return _skeleton.get_bone_global_pose(idx).origin


## Atualiza o fluido no frame/tempo do palco. Chamado em
## `_drive_motion` (o corpo da `cum` está congelado; só o fluido anima).
func update_fluid(frame: float, time: float) -> void:
	if not _ready:
		return
	if _oral_mode:
		if _mode in ["v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
			_update_oral_v10(frame, time)
		elif _mode in ["v9", "v9a", "v9b"]:
			_update_oral_v9(frame, time)
		elif _mode in ["v8", "v8a"]:
			_update_oral_v8(frame, time)
		elif _mode in ["v7", "v7a"]:
			_update_oral_v7(frame, time)
		elif _mode == "v6":
			_update_oral_v6(frame, time)
		elif _mode == "v5":
			_update_oral_v5(frame, time)
		elif _mode == "v4":
			_update_oral_v4(frame, time)
		elif _mode == "v3":
			_update_oral_v3(frame, time)
		else:
			_update_oral(frame, time)
		return
	if _mode in ["v3", "v4", "v5", "v6", "v7", "v7a", "v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		_update_v3(frame, time)
		return
	# Ondas: cada loop aparece no seu primeiro keyframe e segura cheio.
	for loop in _loops:
		var mesh: MeshInstance3D = loop["mesh"]
		var pts := _loop_at(loop, frame)
		var rim: MeshInstance3D = loop.get("rim", null)
		if pts.size() < 3:
			mesh.visible = false
			if rim != null: rim.visible = false
			continue
		mesh.visible = true
		if rim != null: rim.visible = true
		var key := floorf(frame / FRAME_QUANTUM)
		if key != float(loop["last_key"]):
			loop["last_key"] = key
			var m := _loop_mesh(pts)
			if m != null:
				mesh.mesh = m
			if rim != null:
				var radii := PackedFloat32Array()
				for k in pts.size(): radii.append(RIM_RADIUS)
				rim.mesh = _tube_mesh(pts, radii, true)
	# Gozar dentro: depois das ondas, o fluido vaza/escorre.
	var leak_t := maxf(0.0, time - _waves_end_time)
	# direção: âncora -> joelhos se para baixo, senão gravidade
	var dir := Vector3(0.0, -1.0, 0.0)
	# V2: gravidade pura (direção aos joelhos virava aglomerado no cum)
	dir = Vector3(0.0, -1.0, 0.05).normalized()
	_update_leak_v2(leak_t, dir)


func _update_leak(leak_t: float) -> void:
	if leak_t <= 0.0 or _leak_anchor == Vector3.ZERO:
		_streak.visible = false
		_drip.visible = false
		_pool.visible = false
		return
	var leak_frac := clampf(leak_t * _leak_rate, 0.0, 1.0)
	# Direção do filete: da âncora para os joelhos (meio dos dois
	# DEF-shin), se for para baixo; senão, reto para baixo.
	var knee := Vector3.ZERO
	var kl := _bone_global("DEF-shin.L")
	var kr := _bone_global("DEF-shin.R")
	if kl != Vector3.ZERO and kr != Vector3.ZERO:
		knee = (kl + kr) * 0.5
	var dir := Vector3(0.0, -1.0, 0.0)
	if knee != Vector3.ZERO:
		var d := (knee - _leak_anchor)
		if d.length() > 0.01 and d.y < -0.05:
			dir = d.normalized()
	# Comprimento do filete: até o chão, na direção.
	var max_len := 0.3
	if dir.y < -0.01:
		max_len = clampf((_leak_anchor.y - FLOOR_Y) / -dir.y, 0.05, 1.5)
	var length := leak_frac * max_len
	var tip := _leak_anchor + dir * length
	# Filete: cilindro da âncora até a ponta.
	_streak.visible = length > 0.005
	if _streak.visible:
		var mid := (_leak_anchor + tip) * 0.5
		var q := Quaternion(Vector3.UP, dir)
		_streak.transform = Transform3D(Basis(q), mid)
		_streak.scale = Vector3(STREAK_RADIUS, length, STREAK_RADIUS)
	# Gota: cresce na ponta (drip_rate), depois cai com a gravidade.
	var grow_time := 1.0 / maxf(_drip_rate, 0.01)
	var drip_r := DRIP_MAX_RADIUS * clampf(leak_t * _drip_rate, 0.0, 1.0)
	_drip.visible = drip_r > 0.0005
	if _drip.visible:
		var drip_pos := tip
		if leak_frac >= 1.0 and drip_r >= DRIP_MAX_RADIUS - 1e-6:
			# Ciclo de queda: cai da ponta até o chão, espera 1 s, repete.
			var h := maxf(tip.y - FLOOR_Y, 0.05)
			var fall_time := sqrt(2.0 * h / GRAVITY)
			var cycle := fall_time + 1.0
			var full_time := 1.0 / maxf(_leak_rate, 0.01)
			var ct := fmod(maxf(leak_t - full_time, 0.0), cycle)
			if ct < fall_time:
				var dy := 0.5 * GRAVITY * ct * ct
				drip_pos = tip + Vector3(0.0, -dy, 0.0)
				drip_pos.y = maxf(drip_pos.y, FLOOR_Y)
			else:
				drip_pos = tip
		_drip.transform = Transform3D(Basis(), drip_pos)
		_drip.scale = Vector3(drip_r, drip_r, drip_r)
	# Poça: disco no chão, abaixo da pelve, crescendo (pool_rate).
	var pool_frac := clampf(leak_t * _pool_rate, 0.0, 1.0)
	var pool_r := pool_frac * POOL_MAX_RADIUS
	_pool.visible = pool_r > 0.005
	if _pool.visible:
		var pelvis := _bone_global("DEF-spine")
		var c := Vector3(_leak_anchor.x, FLOOR_Y + 0.001, _leak_anchor.z)
		if pelvis != Vector3.ZERO:
			c = Vector3(pelvis.x, FLOOR_Y + 0.001, pelvis.z)
		_pool.transform = Transform3D(Basis(), c)
		_pool.scale = Vector3(pool_r, 0.002, pool_r)


## ---- V2 proto helpers ----
func _make_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.995, 0.98, 1.0)
	m.roughness = 0.14
	m.clearcoat_enabled = true
	m.clearcoat = 0.8
	m.clearcoat_roughness = 0.2
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func _build_leak_rig() -> void:
	_streaks.clear(); _beads.clear(); _pool_splats.clear()
	for i in STREAK_COUNT:
		var mi := MeshInstance3D.new()
		mi.material_override = _vol_mat
		mi.visible = false
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		_streaks.append(mi)
		for b in 3:
			var bead := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 1.0; sm.height = 2.0
			sm.radial_segments = 72 if _mode in ["v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (48 if _mode in ["v16", "v16a"] else (36 if _mode in ["v13", "v13a", "v14", "v14a", "v15", "v15a"] else (28 if _mode in ["v12", "v12a", "v12b"] else (28 if _mode in ["v11", "v11a", "v11b"] else (20 if _mode in ["v5", "v6"] else 12)))))
			sm.rings = 48 if _mode in ["v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (32 if _mode in ["v16", "v16a"] else (24 if _mode in ["v13", "v13a", "v14", "v14a", "v15", "v15a"] else (18 if _mode in ["v12", "v12a", "v12b"] else (18 if _mode in ["v11", "v11a", "v11b"] else (12 if _mode in ["v5", "v6"] else 6)))))
			bead.mesh = _bead_mesh_v23() if _mode in ["v23", "v23a", "v24", "v24a"] else (_bead_mesh_v22() if _mode in ["v22", "v22a"] else (_bead_mesh_v21() if _mode in ["v21", "v21a"] else (_bead_mesh_v20() if _mode in ["v20", "v20a"] else (_bead_mesh_v19() if _mode in ["v19", "v19a"] else (_bead_mesh_v18() if _mode in ["v18", "v18a"] else sm)))))
			bead.material_override = _vol_mat
			bead.visible = false
			bead.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(bead)
			_beads.append(bead)
	for i in 6:
		var sp := MeshInstance3D.new()
		if _mode in ["v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
			sp.mesh = _pool_mesh_v8(false)
		elif _mode in ["v5", "v6"]:
			var sm2 := SphereMesh.new()
			sm2.radius = 1.0; sm2.height = 2.0; sm2.radial_segments = 24; sm2.rings = 12
			sp.mesh = sm2
		else:
			var cm := CylinderMesh.new()
			cm.top_radius = 1.0; cm.bottom_radius = 1.0; cm.height = 1.0; cm.radial_segments = 20
			sp.mesh = cm
		sp.material_override = _vol_mat
		sp.visible = false
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(sp)
		_pool_splats.append(sp)

func _setup_oral() -> bool:
	_oral_mode = true
	_zone = "oral"
	_flat_mat = _make_mat()
	_vol_mat = _make_mat()
	if _pose.has_method("frame_for_time"):
		_focus_start = float(_pose.frame_for_time(0.0))
		_fps = float(_pose.frame_for_time(1.0)) - _focus_start
		if _fps <= 0.0: _fps = 24.0
	# fluido oral: f722..775 no blow (fluid_amount>0); vazamento depois.
	_waves_end_frame = _focus_start + 145.0
	_waves_end_time = (_waves_end_frame - _focus_start) / _fps
	_leak_rate = 0.16
	_drip_rate = 0.10
	_pool_rate = 0.10
	# depósito na boca: aglomerado de esferas achatadas (massa grossa V30)
	_deposit_blobs.clear()
	for i in 5:
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 16; sm.rings = 8
		mi.mesh = sm
		mi.material_override = _vol_mat
		mi.visible = false
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		_deposit_blobs.append(mi)
	_build_leak_rig()
	if _mode in ["v3", "v4", "v5", "v6", "v7", "v7a", "v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		_vol_mat = _v3_mat()
		for mi in _streaks: mi.material_override = _vol_mat
		for b in _beads: b.material_override = _vol_mat
		for sp in _pool_splats: sp.material_override = _vol_mat
		for db in _deposit_blobs: db.material_override = _vol_mat
		_apply_tube_mat()
		_pool = MeshInstance3D.new()
		if _mode in ["v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
			_pool.mesh = _pool_mesh_v8(false)
		elif _mode in ["v5", "v6", "v7", "v7a"]:
			var pool_sphere := SphereMesh.new()
			pool_sphere.radius = 1.0; pool_sphere.height = 2.0
			pool_sphere.radial_segments = 36; pool_sphere.rings = 18
			_pool.mesh = pool_sphere
		else:
			var pool_mesh := CylinderMesh.new()
			pool_mesh.top_radius = 1.0; pool_mesh.bottom_radius = 1.0; pool_mesh.height = 1.0; pool_mesh.radial_segments = 28
			_pool.mesh = pool_mesh
		_pool.material_override = _vol_mat
		_pool.visible = false
		_pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_pool)
	if _mode in ["v4", "v5", "v6", "v7", "v7a", "v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		_build_floor()
	_ready = true
	return true

func _mouth_global() -> Vector3:
	if _skeleton == null:
		return Vector3.ZERO
	for bn in ["DEF-jaw", "DEF-spine.006", "head"]:
		var idx := _skeleton.find_bone(bn)
		if idx >= 0:
			var gt: Transform3D = _skeleton.global_transform * _skeleton.get_bone_global_pose(idx)
			# oral_anchor não é local do osso (medido: 0,32 m fora);
			# âncora = origem do DEF-jaw posado.
			return gt.origin
	return Vector3.ZERO

## Tubo afunilado ao longo de pontos (filete/rim), raio por ponto.
func _tube_mesh(points: PackedVector3Array, radii: PackedFloat32Array, closed: bool) -> ArrayMesh:
	if points.size() < 2:
		return null
	var sides := 96 if _mode in ["v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (72 if _mode in ["v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a"] else (48 if _mode in ["v16", "v16a"] else (36 if _mode in ["v13", "v13a", "v14", "v14a", "v15", "v15a"] else (28 if _mode in ["v12", "v12a", "v12b"] else (24 if _mode in ["v11", "v11a", "v11b"] else (16 if _mode in ["v6", "v9", "v9a", "v9b", "v10", "v10a", "v10b"] else (14 if _mode == "v5" else 8)))))))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := points.size()
	var rings: Array = []
	var ring_normals: Array = []
	var side_prev := Vector3.ZERO
	for i in n:
		var p: Vector3 = points[i]
		var p_prev: Vector3 = points[(i - 1 + n) % n] if closed else points[maxi(i - 1, 0)]
		var p_next: Vector3 = points[(i + 1) % n] if closed else points[mini(i + 1, n - 1)]
		var tangent := (p_next - p_prev)
		if tangent.length() < 1e-6: tangent = Vector3.DOWN
		tangent = tangent.normalized()
		var side: Vector3
		if _mode in ["v5", "v6", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] and side_prev != Vector3.ZERO:
			# transporte paralelo: frame nao torce entre aneis (sem listras)
			side = side_prev - tangent * side_prev.dot(tangent)
			if side.length() < 0.1:
				side = tangent.cross(Vector3.UP)
				if side.length() < 0.1: side = tangent.cross(Vector3.RIGHT)
			side = side.normalized()
		else:
			side = tangent.cross(Vector3.UP)
			if side.length() < 0.1: side = tangent.cross(Vector3.RIGHT)
			side = side.normalized()
		side_prev = side
		var up := side.cross(tangent).normalized()
		var ring := PackedVector3Array()
		var ring_n := PackedVector3Array()
		var r: float = radii[mini(i, radii.size() - 1)]
		var slope := 0.0
		if _mode in ["v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
			var r_prev: float = radii[mini(maxi(i - 1, 0), radii.size() - 1)]
			var r_next: float = radii[mini(mini(i + 1, n - 1), radii.size() - 1)]
			var ds := maxf((p_next - p_prev).length(), 1e-6)
			slope = (r_next - r_prev) / ds
		for k in sides:
			var a := TAU * float(k) / float(sides)
			var radial: Vector3 = (side * cos(a) + up * sin(a)).normalized()
			ring.append(p + radial * r)
			ring_n.append((radial - tangent * slope).normalized() if _mode in ["v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else radial)
		rings.append(ring)
		ring_normals.append(ring_n)
	var seg := n if closed else n - 1
	for i in seg:
		var j := (i + 1) % n
		for k in sides:
			var k2 := (k + 1) % sides
			var a: Vector3 = rings[i][k]; var b: Vector3 = rings[i][k2]
			var c: Vector3 = rings[j][k]; var d: Vector3 = rings[j][k2]
			if _mode in ["v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
				# v10: cor POR VERTICE (v9 setava 1 cor/quad): faixa de
				# highlight ESTREITA (pow6) + gradiente longitudinal
				# raiz->ponta (ponta mais escura/translucida, sem fundir)
				var fi := float(i) / float(maxi(n - 1, 1)) if not closed else 0.0
				var fj := float(j) / float(maxi(n - 1, 1)) if not closed else 0.0
				st.set_color(_tube_color_v10(fi, k, sides)); st.set_normal(ring_normals[i][k]); st.add_vertex(a)
				st.set_color(_tube_color_v10(fj, k, sides)); st.set_normal(ring_normals[j][k]); st.add_vertex(c)
				st.set_color(_tube_color_v10(fi, k2, sides)); st.set_normal(ring_normals[i][k2]); st.add_vertex(b)
				st.set_color(_tube_color_v10(fi, k2, sides)); st.set_normal(ring_normals[i][k2]); st.add_vertex(b)
				st.set_color(_tube_color_v10(fj, k, sides)); st.set_normal(ring_normals[j][k]); st.add_vertex(c)
				st.set_color(_tube_color_v10(fj, k2, sides)); st.set_normal(ring_normals[j][k2]); st.add_vertex(d)
			elif _mode in ["v5", "v6", "v9", "v9a", "v9b"]:
				var lum_t := 0.72 + 0.28 * clampf(sin(TAU * float(k) / float(sides)) * 0.5 + 0.5, 0.0, 1.0)
				st.set_color(Color(lum_t, lum_t, lum_t * 1.01, 0.95) if _mode in ["v9", "v9a", "v9b"] else (Color(0.97, 0.965, 0.95, 0.95) if _mode == "v6" else Color(0.93, 0.91, 0.87, 0.85)))
				st.set_normal(ring_normals[i][k]); st.add_vertex(a)
				st.set_normal(ring_normals[j][k]); st.add_vertex(c)
				st.set_normal(ring_normals[i][k2]); st.add_vertex(b)
				st.set_normal(ring_normals[i][k2]); st.add_vertex(b)
				st.set_normal(ring_normals[j][k]); st.add_vertex(c)
				st.set_normal(ring_normals[j][k2]); st.add_vertex(d)
			else:
				st.add_vertex(a); st.add_vertex(c); st.add_vertex(b)
				st.add_vertex(b); st.add_vertex(c); st.add_vertex(d)
	if _mode not in ["v5", "v6", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		st.generate_normals()
	return st.commit()

func _update_oral(frame: float, time: float) -> void:
	var amt := 0.0
	if _pose.has_method("fluid_amount"):
		amt = clampf(float(_pose.fluid_amount(frame)), 0.0, 1.0)
	var mouth := _mouth_global()
	_leak_anchor = mouth + Vector3(0, -0.02, 0.01)
	var offs := [Vector3(0,0,0), Vector3(0.028,-0.012,0.004), Vector3(-0.028,-0.010,0.004), Vector3(0.012,0.016,-0.002), Vector3(-0.014,0.014,-0.002)]
	var scales := [Vector3(0.040,0.026,0.024), Vector3(0.024,0.034,0.020), Vector3(0.022,0.030,0.019), Vector3(0.026,0.016,0.018), Vector3(0.024,0.015,0.017)]
	for i in _deposit_blobs.size():
		var mi: MeshInstance3D = _deposit_blobs[i]
		mi.visible = amt > 0.02
		if mi.visible:
			var g := 0.35 + 0.65 * amt
			mi.transform = Transform3D(Basis(), mouth + offs[i] * g)
			mi.scale = scales[i] * g
	var leak_t := maxf(0.0, time - _waves_end_time)
	# filetes começam ainda no fim das ondas (transborda), como V30
	if amt > 0.55:
		leak_t = maxf(leak_t, (amt - 0.55) * 2.0)
	_update_leak_v2(leak_t, Vector3(0, -1, 0.12).normalized())

func _update_leak_v2(leak_t: float, dir: Vector3) -> void:
	if _streak != null: _streak.visible = false
	if leak_t <= 0.0 or _leak_anchor == Vector3.ZERO:
		for mi in _streaks: mi.visible = false
		for b in _beads: b.visible = false
		for sp in _pool_splats: sp.visible = false
		if _pool != null: _pool.visible = false
		if _drip != null: _drip.visible = false
		return
	var leak_frac := clampf(leak_t * _leak_rate, 0.0, 1.0)
	var max_len := 0.3
	if dir.y < -0.01:
		max_len = clampf((_leak_anchor.y - FLOOR_Y) / -dir.y, 0.05, 0.34)
	var side := dir.cross(Vector3.FORWARD)
	if side.length() < 0.1: side = Vector3.RIGHT
	side = side.normalized()
	var bead_i := 0
	for i in _streaks.size():
		var frac: float = STREAK_LEN_FRAC[i]
		var length := leak_frac * max_len * frac
		var mi: MeshInstance3D = _streaks[i]
		mi.visible = length > 0.01
		var start: Vector3 = _leak_anchor + STREAK_OFFSETS[i]
		if mi.visible:
			var pts := PackedVector3Array()
			var radii := PackedFloat32Array()
			var steps := 7
			for k in steps + 1:
				var f := float(k) / float(steps)
				var wob := sin(f * 5.0 + float(i) * 1.7) * 0.006 * f
				pts.append(start + dir * (length * f) + side * wob + Vector3(0, 0, sin(f * 3.0 + i) * 0.003 * f))
				radii.append(STREAK_RADII[i] * (1.0 - 0.55 * f) * (0.7 + 0.3 * leak_frac))
			mi.mesh = _tube_mesh(pts, radii, false)
			# contas ao longo do filete + gota na ponta
			for b in 3:
				var bead: MeshInstance3D = _beads[bead_i]; bead_i += 1
				var f: float = [0.35, 0.68, 1.0][b]
				var bp: Vector3 = start + dir * (length * f)
				var br: float = STREAK_RADII[i] * (1.5 if b == 2 else 1.15)
				bead.visible = length * f > 0.02
				bead.transform = Transform3D(Basis(), bp)
				bead.scale = Vector3(br, br * (1.5 if b == 2 else 1.1), br)
		else:
			bead_i += 3
	# gota caindo (reusa _drip quando existe; oral cria via beads da ponta)
	if _drip != null:
		var tip: Vector3 = _leak_anchor + dir * (leak_frac * max_len)
		var grow := clampf(leak_t * _drip_rate, 0.0, 1.0)
		_drip.visible = grow > 0.05 and leak_frac > 0.3
		if _drip.visible:
			var pos := tip
			if leak_frac >= 1.0:
				var h := maxf(tip.y - FLOOR_Y, 0.05)
				var fall := sqrt(2.0 * h / GRAVITY)
				var ct := fmod(maxf(leak_t - 1.0 / maxf(_leak_rate, 0.01), 0.0), fall + 0.8)
				if ct < fall:
					pos = tip + Vector3(0, -0.5 * GRAVITY * ct * ct, 0)
					pos.y = maxf(pos.y, FLOOR_Y + 0.006)
			var dr := DRIP_MAX_RADIUS * grow
			_drip.transform = Transform3D(Basis(), pos)
			_drip.scale = Vector3(dr, dr * 1.45, dr)
	# poça irregular: disco principal + satélites/estrias
	var pool_frac := clampf(leak_t * _pool_rate, 0.0, 1.0)
	var pool_r := pool_frac * POOL_MAX_RADIUS
	var center := Vector3(_leak_anchor.x, FLOOR_Y + 0.0015, _leak_anchor.z)
	if _pool != null:
		_pool.visible = pool_r > 0.005
		if _pool.visible:
			_pool.transform = Transform3D(Basis(Vector3.UP, 0.4), center)
			_pool.scale = Vector3(pool_r, 0.0022, pool_r * 0.78)
	var sat_offs := [Vector3(0.09,0,0.03), Vector3(-0.08,0,0.05), Vector3(0.04,0,-0.09), Vector3(-0.05,0,-0.07), Vector3(0.13,0,-0.02), Vector3(0.0,0,0.11)]
	var sat_scales := [0.45, 0.36, 0.30, 0.26, 0.20, 0.24]
	for i in _pool_splats.size():
		var sp: MeshInstance3D = _pool_splats[i]
		var sr: float = pool_r * float(sat_scales[i])
		sp.visible = sr > 0.004
		if sp.visible:
			sp.transform = Transform3D(Basis(Vector3.UP, float(i) * 0.9), center + sat_offs[i] * pool_frac + Vector3(0, 0.0004 * i, 0))
			sp.scale = Vector3(sr, 0.0018, sr * 0.65)

## ---- V3 proto: deposito conforme a superficie ----
## Bake offline (bake_v3.py): loops registrados (similaridade escala~0,95,
## rot~49deg) a pele posada, dilatados +5mm, projetados NN-triangulo +
## offset 1,2mm, interior em grade projetado, alturas em domo. Aqui so
## monta a malha (topo + borda arredondada + saia ate a pele) e anima
## crescimento/vazamento aderido. Gramatica: depositado, nunca jato.
func _v6_tube_mat() -> StandardMaterial3D:
	# Filete fosco: mata a "fita brilhante" (roughness alto, specular baixo)
	# mantendo leitura molhada pelo clearcoat fraco. Alpha+priority10 idem.
	# v8: branco neutro brilhante (specular/rim/backlight brancos).
	var m := StandardMaterial3D.new()
	if _mode in ["v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		# filete com MASSA: albedo tonemapped, rough 0,22 (brilho
		# alongado no eixo, nao fita), sem emissao, rim baixo.
		var a9 := _mode in ["v9a", "v10a", "v11a"]
		var b9 := _mode in ["v9b", "v10b", "v11b"]
		m.albedo_color = Color(0.78, 0.79, 0.81, 0.96) if a9 else (Color(0.88, 0.885, 0.89, 0.88) if b9 else Color(0.82, 0.83, 0.845, 0.94))
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
		m.roughness = 0.44 if a9 else (0.30 if b9 else 0.38)
		m.metallic = 0.0
		m.metallic_specular = 0.30 if a9 else (0.50 if b9 else 0.38)
		m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
		m.clearcoat_enabled = true
		m.clearcoat = 0.45
		m.clearcoat_roughness = 0.14
		m.rim_enabled = true
		m.rim = 0.16
		m.rim_tint = 0.10
		m.backlight_enabled = true
		m.backlight = Color(0.05, 0.055, 0.065, 1.0)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.render_priority = 10
		if _mode in ["v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
			# v10 ponta/conta: highlight LOCAL (faixa vertex), nao
			# lifts globais: specular/clearcoat/rim/backlight caem,
			# roughness sobe; albedo cai (vertex carrega o gradiente)
			m.albedo_color = Color(0.80, 0.81, 0.83, 0.94) if a9 else (Color(0.90, 0.905, 0.91, 0.84) if b9 else Color(0.86, 0.865, 0.88, 0.92))
			m.roughness = 0.52 if a9 else (0.42 if b9 else 0.47)
			m.metallic_specular = 0.26 if a9 else (0.40 if b9 else 0.33)
			m.clearcoat = 0.30
			m.clearcoat_roughness = 0.24
			m.rim = 0.09
			m.backlight = Color(0.03, 0.033, 0.04, 1.0)
			if _mode in ["v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
				m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
				m.roughness = 0.50 if a9 else (0.44 if b9 else (0.44 if _mode == "v12" else 0.48))
				if _mode in ["v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
					m.albedo_color = Color(0.865, 0.87, 0.885, 0.93)
					m.metallic_specular = 0.27
					m.clearcoat = 0.22
					m.clearcoat_roughness = 0.32
					m.roughness = 0.54
					m.rim = 0.10
					if _mode in ["v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
						m.metallic_specular = 0.20
						m.clearcoat = 0.12
						m.clearcoat_roughness = 0.44
						m.roughness = 0.60
						m.rim = 0.07
					if _mode in ["v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
						var dose_t := _dose14()
						m.albedo_color = Color(0.885, 0.87 - 0.01 * dose_t, 0.875 - 0.018 * dose_t, 0.92)
						m.backlight = Color(0.08 + 0.05 * dose_t, 0.05 + 0.025 * dose_t, 0.045 + 0.018 * dose_t, 1.0)
						m.roughness = 0.64
						m.metallic_specular = 0.18
						m.clearcoat = 0.10
						m.rim = 0.06
					if _mode in ["v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
						var dose_t17 := _dose14()
						m.albedo_color = Color(0.895, 0.875 - 0.008 * dose_t17, 0.875 - 0.014 * dose_t17, 0.92)
						m.backlight = Color(0.09 + 0.03 * dose_t17, 0.07 + 0.02 * dose_t17, 0.08 + 0.015 * dose_t17, 1.0)
						m.roughness = 0.72
						m.metallic_specular = 0.12
						m.clearcoat = 0.05
						m.clearcoat_roughness = 0.55
						m.rim = 0.10
						m.rim_tint = 0.35
					if _mode in ["v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
						# v21 filete opaco fosco: alfa 0,98 (fundo
						# nao atravessa), backlight/rim minimos.
						var dose_t21 := _dose14()
						m.albedo_color = Color(0.93, 0.915 - 0.008 * dose_t21, 0.915 - 0.014 * dose_t21, 0.98)
						m.backlight = Color(0.030 + 0.010 * dose_t21, 0.026 + 0.007 * dose_t21, 0.028 + 0.005 * dose_t21, 1.0)
						m.roughness = 0.62
						m.metallic_specular = 0.16
						m.clearcoat = 0.08
						m.clearcoat_roughness = 0.50
						m.rim = 0.05
						m.rim_tint = 0.25
					if _mode in ["v22", "v22a", "v23", "v23a", "v24", "v24a"]:
						# v22 filete: mais fosco/opaco, sem blob.
						var dose_t22 := _dose14()
						m.albedo_color = Color(0.94, 0.928 - 0.006 * dose_t22, 0.928 - 0.010 * dose_t22, 0.99)
						m.backlight = Color(0.024 + 0.008 * dose_t22, 0.021 + 0.005 * dose_t22, 0.022 + 0.004 * dose_t22, 1.0)
						m.roughness = 0.70
						m.metallic_specular = 0.10
						m.clearcoat = 0.04
						m.clearcoat_roughness = 0.55
						m.rim = 0.03
						m.rim_tint = 0.20
					if _mode in ["v23", "v23a", "v24", "v24a"]:
						# v23 filete chapado/opaco, sem blob especular.
						var dose_t23 := _dose14()
						m.albedo_color = Color(0.97, 0.958 - 0.006 * dose_t23, 0.958 - 0.010 * dose_t23, 0.99)
						m.backlight = Color(0.020 + 0.006 * dose_t23, 0.018 + 0.004 * dose_t23, 0.019 + 0.003 * dose_t23, 1.0)
						m.roughness = 0.74
						m.metallic_specular = 0.08
						m.clearcoat = 0.03
						m.clearcoat_roughness = 0.60
						m.rim = 0.02
						m.rim_tint = 0.18
						m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		return m
	if _mode in ["v8", "v8a"]:
		var a8 := _mode == "v8a"
		m.albedo_color = Color(0.98, 0.98, 0.975, 0.94 if a8 else 0.98)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = 0.18 if a8 else 0.10
		m.metallic = 0.0
		m.metallic_specular = 0.70 if a8 else 0.90
		m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
		m.clearcoat_enabled = true
		m.clearcoat = 1.0
		m.clearcoat_roughness = 0.05
		m.rim_enabled = true
		m.rim = 0.50
		m.rim_tint = 0.15
		m.backlight_enabled = true
		m.backlight = Color(0.38, 0.38, 0.36, 1.0)
		m.emission_enabled = true
		m.emission = Color(1.0, 1.0, 1.0, 1.0)
		m.emission_energy_multiplier = 0.01 if a8 else 0.02
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.render_priority = 10
		return m
	m.albedo_color = Color(0.99, 0.985, 0.97, 0.97)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 0.34
	m.metallic = 0.0
	m.metallic_specular = 0.32
	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	m.clearcoat_enabled = true
	m.clearcoat = 0.55
	m.clearcoat_roughness = 0.20
	m.rim_enabled = true
	m.rim = 0.18
	m.rim_tint = 0.85
	m.backlight_enabled = true
	m.backlight = Color(0.16, 0.14, 0.11, 1.0)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.render_priority = 10
	return m

func _apply_tube_mat() -> void:
	if _mode not in ["v6", "v7", "v7a", "v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		return
	if _tube_mat == null:
		_tube_mat = _v6_tube_mat()
	for mi in _streaks: mi.material_override = _tube_mat
	for b in _beads: b.material_override = _bead_mat_v10() if _mode in ["v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else _tube_mat
	if _drip != null: _drip.material_override = _tube_mat

func _v3_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	if _mode in ["v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		# v9 TONEMAP LOCAL: albedo 0,86 (nao 0,98) + emissao 0 +
		# rim/backlight baixos => nucleo NAO satura; gradiente vem
		# das vertex colors (sombra fria borda -> nucleo 0,94) e o
		# highlight especular (rough 0,34, specular 0,55, clearcoat
		# fino) aparece como faixa, nao funde no branco chapado.
		# diffuse TOON = banda de sombra legivel (rampa), specular
		# SchlickGGX mantem brilho molhado. v9a=contraste alto
		# (albedo menor/sombra funda), v9b=translucido suave.
		var a9 := _mode in ["v9a", "v10a", "v11a"]
		var b9 := _mode in ["v9b", "v10b", "v11b"]
		m.albedo_color = Color(0.92, 0.925, 0.94, 1.0) if a9 else (Color(0.98, 0.98, 0.985, 1.0) if b9 else Color(0.96, 0.965, 0.975, 1.0))
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
		m.roughness = 0.42 if a9 else (0.30 if b9 else 0.34)
		m.metallic = 0.0
		m.metallic_specular = 0.45 if a9 else (0.60 if b9 else 0.55)
		m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
		m.clearcoat_enabled = true
		m.clearcoat = 0.85
		m.clearcoat_roughness = 0.10
		m.rim_enabled = true
		m.rim = 0.30 if a9 else (0.42 if b9 else 0.36)
		m.rim_tint = 0.10
		m.backlight_enabled = true
		m.backlight = Color(0.10, 0.11, 0.13, 1.0) if a9 else (Color(0.22, 0.23, 0.25, 1.0) if b9 else Color(0.15, 0.16, 0.18, 1.0))
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.render_priority = 10
		if _mode in ["v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
			m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
			m.clearcoat = 0.55
			m.clearcoat_roughness = 0.18
			m.rim = 0.20 if a9 else (0.30 if b9 else 0.24)
			m.metallic_specular = 0.36 if a9 else (0.48 if b9 else 0.42)
			if _mode in ["v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
				m.albedo_color = Color(0.955, 0.96, 0.97, 1.0)
				m.roughness = 0.38
				m.metallic_specular = 0.38
				m.rim = 0.22
				if _mode in ["v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
					m.roughness = 0.46
					m.metallic_specular = 0.32
					m.clearcoat = 0.42
					m.clearcoat_roughness = 0.28
					m.rim = 0.17
				if _mode in ["v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
					var dose_c := _dose14()
					m.albedo_color = Color(0.985, 0.975 - 0.012 * dose_c, 0.965 - 0.025 * dose_c, 1.0)
					m.backlight = Color(0.12 + 0.08 * dose_c, 0.08 + 0.04 * dose_c, 0.07 + 0.03 * dose_c, 1.0)
					m.roughness = 0.60
					m.metallic_specular = 0.24
					m.clearcoat = 0.26
					m.clearcoat_roughness = 0.44
					m.rim = 0.10
					m.rim_tint = 0.30
				if _mode in ["v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
					var dose_c16 := _dose14()
					m.albedo_color = Color(0.98, 0.98 - 0.006 * dose_c16, 0.982 - 0.010 * dose_c16, 1.0)
					m.backlight = Color(0.07 + 0.03 * dose_c16, 0.065 + 0.02 * dose_c16, 0.07 + 0.015 * dose_c16, 1.0)
					m.rim_tint = 0.15
				if _mode in ["v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
					var dose_c17 := _dose14()
					m.albedo_color = Color(0.98, 0.975 - 0.006 * dose_c17, 0.975 - 0.010 * dose_c17, 1.0)
					m.backlight = Color(0.08 + 0.03 * dose_c17, 0.065 + 0.02 * dose_c17, 0.075 + 0.015 * dose_c17, 1.0)
					m.roughness = 0.68
					m.metallic_specular = 0.16
					m.clearcoat = 0.12
					m.clearcoat_roughness = 0.55
					m.rim = 0.12
					m.rim_tint = 0.30
		return m
	if _mode in ["v8", "v8a"]:
		# v8: BRANCO neutro (albedo 0,995/0,995/0,99, sem o creme
		# 0,955/0,945/0,925 da v7) + specular forte + clearcoat fino +
		# rim da cor da LUZ (rim_tint 0,15) + backlight branco +
		# emissao branca fraca (o fill do amplected e (1,1,1) sem luz;
		# emissao 0,03 levanta a massa p/ branco sem achatar o domo).
		# v8a: variante translucida p/ o Lucas julgar (alfa bakado
		# menor, emissao 0,07, roughness maior, backlight maior).
		var a8 := _mode == "v8a"
		m.albedo_color = Color(0.98, 0.98, 0.975, 1.0)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = 0.26 if a8 else 0.20
		m.metallic = 0.0
		m.metallic_specular = 0.60 if a8 else 0.75
		m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
		m.clearcoat_enabled = true
		m.clearcoat = 1.0
		m.clearcoat_roughness = 0.08 if a8 else 0.03
		m.rim_enabled = true
		m.rim = 0.45 if a8 else 0.55
		m.rim_tint = 0.15
		m.backlight_enabled = true
		m.backlight = Color(0.42, 0.42, 0.40, 1.0) if a8 else Color(0.35, 0.35, 0.34, 1.0)
		m.emission_enabled = true
		m.emission = Color(1.0, 1.0, 1.0, 1.0)
		m.emission_energy_multiplier = 0.015 if a8 else 0.03
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.render_priority = 10
		return m
	if _mode in ["v7", "v7a"]:
		# v7: translucidez recuperada (albedo menor, roughness maior,
		# rim/backlight quentes) sobre cores bakadas v7; v7a = params
		# v6 (contraste) sobre cores v6+recorte manga. Priority 10.
		var a := _mode == "v7a"
		m.albedo_color = Color(0.965, 0.96, 0.945, 1.0) if a else Color(0.955, 0.945, 0.925, 1.0)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = 0.22 if a else 0.27
		m.metallic = 0.0
		m.metallic_specular = 0.62 if a else 0.52
		m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
		m.clearcoat_enabled = true
		m.clearcoat = 1.0 if a else 0.85
		m.clearcoat_roughness = 0.06 if a else 0.14
		m.rim_enabled = true
		m.rim = 0.32 if a else 0.40
		m.rim_tint = 0.85
		m.backlight_enabled = true
		m.backlight = Color(0.18, 0.16, 0.13, 1.0) if a else Color(0.30, 0.26, 0.20, 1.0)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.render_priority = 10
		return m
	if _mode == "v6":
		# Contraste: albedo branco puro x vertex tint neutro/opaco (bake_v6),
		# domo sombreia (tilt 2,3), rim mais forte p/ separar da pele clara.
		m.albedo_color = Color(0.965, 0.96, 0.945, 1.0)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = 0.22
		m.metallic = 0.0
		m.metallic_specular = 0.62
		m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
		m.clearcoat_enabled = true
		m.clearcoat = 1.0
		m.clearcoat_roughness = 0.06
		m.rim_enabled = true
		m.rim = 0.32
		m.rim_tint = 0.85
		m.backlight_enabled = true
		m.backlight = Color(0.18, 0.16, 0.13, 1.0)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.render_priority = 10
		return m
	if _mode == "v5":
		# Translucido quente: alpha global 0,96 x vertex tint (borda fina
		# quente/alfa 0,50 -> centro espesso claro/alfa 0,98, bake_v5).
		# Rim + clearcoat + specular = brilho molhado; SSS/transmitancia
		# declarados (podem ser inertes em gl_compatibility).
		m.albedo_color = Color(0.97, 0.96, 0.93, 0.98)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = 0.22
		m.metallic = 0.0
		m.metallic_specular = 0.7
		m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
		m.clearcoat_enabled = true
		m.clearcoat = 1.0
		m.clearcoat_roughness = 0.08
		m.rim_enabled = true
		m.rim = 0.3
		m.rim_tint = 0.9
		# SSS/transmitancia NAO ligar: em gl_compatibility alem de inertes
		# (warning Forward+) o material some no render (medido v5).
		m.backlight_enabled = true
		m.backlight = Color(0.25, 0.22, 0.18, 1.0)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		# render_priority alto: sem isso o fluido alpha some atras dos
		# transparentes da cena (lineart/cabelo escrevem depth antes).
		# Medido: alpha+priority10 visivel; alpha/depth-pre-pass invisivel.
		m.render_priority = 10
		return m
	if _mode == "v4":
		m.albedo_color = Color(0.955, 0.965, 0.985, 1.0)
		m.roughness = 0.24
	else:
		m.albedo_color = Color(1.0, 0.997, 0.99, 1.0)
		m.roughness = 0.08
	m.metallic = 0.0
	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	m.clearcoat_enabled = true
	m.clearcoat = 0.65 if _mode == "v4" else 1.0
	m.clearcoat_roughness = 0.12
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func _setup_v3(pose_id: String) -> bool:
	var file_mode: String = {"v10": "v9", "v10a": "v9a", "v10b": "v9b", "v13": "v12b", "v13a": "v12b", "v14": "v12b", "v14a": "v12b", "v15": "v12b", "v15a": "v12b", "v16": "v12b", "v16a": "v12b", "v17": "v12b", "v17a": "v12b", "v18": "v12b", "v18a": "v12b", "v19": "v12b", "v19a": "v12b", "v20": "v12b", "v20a": "v12b", "v21": "v12b", "v21a": "v12b", "v22": "v12b", "v22a": "v12b", "v23": "v12b", "v23a": "v12b", "v24": "v12b", "v24a": "v12b"}.get(_mode, _mode)
	var path := "res://ui/menu_v2/fluid_%s_%s.json" % [pose_id, file_mode]
	if not FileAccess.file_exists(path):
		push_warning("[FluidRenderer] v3 sem bake: " + path)
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	_v3_patch_mat = _v3_mat()
	_flat_mat = _v3_patch_mat
	_vol_mat = _v3_patch_mat
	_v3_loops.clear()
	var low := Vector3(0, 1e9, 0)
	for w in data.get("waves", []):
		for loop in (w as Dictionary).get("loops", []):
			var mi := MeshInstance3D.new()
			mi.material_override = _v3_patch_mat
			mi.visible = false
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mi)
			var keys: Array = []
			for k in loop["keys"]:
				keys.append({"points": _arr_to_vec3(k["points"]), "normals": _arr_to_vec3(k["normals"])})
			var heights := PackedFloat32Array()
			for h in loop["heights"]:
				heights.append(float(h))
			var colors: Array = []
			for c in loop.get("colors", []):
				colors.append(Color(float(c[0]), float(c[1]), float(c[2]), float(c[3])))
			_v3_loops.append({"frames": loop["frames"], "keys": keys, "heights": heights,
				"colors": colors,
				"tris": loop["tris"], "boundary": int(loop["boundary_count"]),
				"mesh": mi, "last_key": -1.0})
			var last_pts: Array = keys[keys.size() - 1]["points"]
			for p in last_pts:
				if (p as Vector3).y < low.y:
					low = p
	if _v3_loops.is_empty():
		return false
	_leak_anchor = low
	_v3_leak_paths.clear()
	for p in data.get("leak_paths", []):
		_v3_leak_paths.append({"points": _arr_to_vec3(p["points"]), "normals": _arr_to_vec3(p["normals"])})
	var pc: Array = data.get("pool_center", [low.x, FLOOR_Y, low.z])
	_v3_pool_center = Vector3(float(pc[0]), float(pc[1]), float(pc[2]))
	# gota + poca (mesmo rig do v2)
	_drip = MeshInstance3D.new()
	var drip_mesh := SphereMesh.new()
	drip_mesh.radius = 1.0; drip_mesh.height = 2.0; drip_mesh.radial_segments = 14; drip_mesh.rings = 8
	_drip.mesh = drip_mesh
	_drip.material_override = _vol_mat
	_drip.visible = false
	_drip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_drip)
	_pool = MeshInstance3D.new()
	if _mode in ["v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		_pool.mesh = _pool_mesh_v8(false)
	elif _mode in ["v5", "v6", "v7", "v7a"]:
		var pool_sphere := SphereMesh.new()
		pool_sphere.radius = 1.0; pool_sphere.height = 2.0
		pool_sphere.radial_segments = 36; pool_sphere.rings = 18
		_pool.mesh = pool_sphere
	else:
		var pool_mesh := CylinderMesh.new()
		pool_mesh.top_radius = 1.0; pool_mesh.bottom_radius = 1.0; pool_mesh.height = 1.0; pool_mesh.radial_segments = 28
		_pool.mesh = pool_mesh
	_pool.material_override = _vol_mat
	_pool.visible = false
	_pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_pool)
	_build_leak_rig()
	_apply_tube_mat()
	_ready = true
	if _mode in ["v4", "v5", "v6", "v7", "v7a", "v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		_build_floor()
	print("[FluidRenderer] ", _mode, " loops=", _v3_loops.size(), " leak_paths=", _v3_leak_paths.size(), " pool=", _v3_pool_center)
	return true

func _arr_to_vec3(arr: Array) -> Array:
	var out: Array = []
	for p in arr:
		out.append(Vector3(float(p[0]), float(p[1]), float(p[2])))
	return out

func _patch_mesh(loop: Dictionary, frame: float) -> ArrayMesh:
	var frames: Array = loop["frames"]
	var keys: Array = loop["keys"]
	if frame < float(frames[0]):
		return null
	var i := 0
	while i < frames.size() - 1 and float(frames[i + 1]) <= frame:
		i += 1
	var t := 0.0
	if i < frames.size() - 1:
		var f0 := float(frames[i]); var f1 := float(frames[i + 1])
		t = 0.0 if f1 <= f0 else clampf((frame - f0) / (f1 - f0), 0.0, 1.0)
	var ka: Dictionary = keys[i]
	var kb: Dictionary = keys[mini(i + 1, keys.size() - 1)]
	var pa: Array = ka["points"]; var pb: Array = kb["points"]
	var na: Array = ka["normals"]; var nb_: Array = kb["normals"]
	var heights: PackedFloat32Array = loop["heights"]
	var n := pa.size()
	var pts: Array = []; var nrms: Array = []; var top: Array = []
	var centroid := Vector3.ZERO
	for k in n:
		var p: Vector3 = (pa[k] as Vector3).lerp(pb[k], t)
		var nn: Vector3 = ((na[k] as Vector3).lerp(nb_[k], t)).normalized()
		pts.append(p); nrms.append(nn)
		top.append(p + nn * ((0.0010 if _mode in ["v4", "v5", "v6", "v7", "v7a", "v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else 0.0012) + heights[k]))
		centroid += p
	centroid /= float(n)
	var colors: Array = loop.get("colors", [])
	var use_colors := _mode in ["v5", "v6", "v7", "v7a", "v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] and colors.size() == n
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for tri in loop["tris"]:
		for idx in tri:
			st.set_normal(nrms[int(idx)])
			if use_colors:
				st.set_color(colors[int(idx)])
			st.add_vertex(top[int(idx)])
	# borda arredondada: anel expandido baixo + saia ate a pele
	var boundary := int(loop["boundary"])
	for k in boundary:
		var k2 := (k + 1) % boundary
		var out_k: Vector3 = (pts[k] - centroid)
		out_k = (out_k - nrms[k] * out_k.dot(nrms[k]))
		out_k = out_k.normalized() if out_k.length() > 0.001 else Vector3.ZERO
		var out_k2: Vector3 = (pts[k2] - centroid)
		out_k2 = (out_k2 - nrms[k2] * out_k2.dot(nrms[k2]))
		out_k2 = out_k2.normalized() if out_k2.length() > 0.001 else Vector3.ZERO
		if _mode in ["v5", "v6", "v7", "v7a", "v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
			# saia dupla com fade de alfa: borda funde na pele, sem degrau
			var ring_a: Vector3 = pts[k] + out_k * (0.0065 if _dose14() > 0.0 else 0.004) + nrms[k] * (0.0010 + heights[k] * 0.45)
			var ring_a2: Vector3 = pts[k2] + out_k2 * (0.0065 if _dose14() > 0.0 else 0.004) + nrms[k2] * (0.0010 + heights[k2] * 0.45)
			var ring_b: Vector3 = pts[k] + out_k * (0.015 if _dose14() > 0.0 else 0.0095) + nrms[k] * 0.0004
			var ring_b2: Vector3 = pts[k2] + out_k2 * (0.015 if _dose14() > 0.0 else 0.0095) + nrms[k2] * 0.0004
			var base_k: Vector3 = pts[k] + nrms[k] * 0.0001
			var base_k2: Vector3 = pts[k2] + nrms[k2] * 0.0001
			var col_edge: Color = colors[k] if use_colors else Color(1, 1, 1, 0.5)
			var col_edge2: Color = colors[k2] if use_colors else Color(1, 1, 1, 0.5)
			var fa: float = {"v9":0.70,"v9a":0.78,"v9b":0.55,"v10":0.70,"v10a":0.78,"v10b":0.55,"v11":0.70,"v11a":0.78,"v11b":0.55,"v12":0.70,"v12a":0.74,"v12b":0.66,"v13":0.64,"v13a":0.63,"v14":0.66,"v14a":0.63,"v15":0.66,"v15a":0.63,"v16":0.66,"v16a":0.63,"v17":0.66,"v17a":0.63,"v18":0.66,"v18a":0.63,"v19":0.66,"v19a":0.63,"v20":0.66,"v20a":0.63,"v21":0.66,"v21a":0.63,"v22":0.66,"v22a":0.63,"v23":0.66,"v23a":0.63,"v24":0.66,"v24a":0.63,"v8":0.80,"v8a":0.62,"v6":0.86,"v7a":0.86,"v7":0.74}.get(_mode, 0.62)
			var fb: float = {"v9":0.32,"v9a":0.40,"v9b":0.22,"v10":0.32,"v10a":0.40,"v10b":0.22,"v11":0.32,"v11a":0.40,"v11b":0.22,"v12":0.33,"v12a":0.35,"v12b":0.29,"v13":0.28,"v13a":0.27,"v14":0.32,"v14a":0.29,"v15":0.32,"v15a":0.29,"v16":0.32,"v16a":0.29,"v17":0.32,"v17a":0.29,"v18":0.32,"v18a":0.29,"v19":0.32,"v19a":0.29,"v20":0.32,"v20a":0.29,"v21":0.32,"v21a":0.29,"v22":0.32,"v22a":0.29,"v23":0.32,"v23a":0.29,"v24":0.32,"v24a":0.29,"v8":0.42,"v8a":0.28,"v6":0.55,"v7a":0.55,"v7":0.40}.get(_mode, 0.30)
			var f0: float = {"v9":0.04,"v9a":0.04,"v9b":0.025,"v10":0.04,"v10a":0.04,"v10b":0.025,"v11":0.04,"v11a":0.04,"v11b":0.025,"v12":0.04,"v12a":0.04,"v12b":0.03,"v13":0.03,"v13a":0.03,"v14":0.05,"v14a":0.04,"v15":0.05,"v15a":0.04,"v16":0.05,"v16a":0.04,"v17":0.05,"v17a":0.04,"v18":0.05,"v18a":0.04,"v19":0.05,"v19a":0.04,"v20":0.05,"v20a":0.04,"v21":0.05,"v21a":0.04,"v22":0.05,"v22a":0.04,"v23":0.05,"v23a":0.04,"v24":0.05,"v24a":0.04,"v8":0.05,"v8a":0.03,"v6":0.10,"v7a":0.10,"v7":0.06}.get(_mode, 0.04)
			var col_a := Color(col_edge.r, col_edge.g, col_edge.b, col_edge.a * fa)
			var col_a2 := Color(col_edge2.r, col_edge2.g, col_edge2.b, col_edge2.a * fa)
			var col_b := Color(col_edge.r, col_edge.g, col_edge.b, col_edge.a * fb)
			var col_b2 := Color(col_edge2.r, col_edge2.g, col_edge2.b, col_edge2.a * fb)
			var col_0 := Color(col_edge.r, col_edge.g, col_edge.b, f0)
			var col_02 := Color(col_edge2.r, col_edge2.g, col_edge2.b, f0)
			var dose_p := _dose14()
			if dose_p > 0.0:
				var warm_p := Color(0.96, 0.83, 0.76, 1.0)
				col_a = col_a.lerp(Color(warm_p.r, warm_p.g, warm_p.b, col_a.a), 0.15 * dose_p)
				col_a2 = col_a2.lerp(Color(warm_p.r, warm_p.g, warm_p.b, col_a2.a), 0.15 * dose_p)
				col_b = col_b.lerp(Color(warm_p.r, warm_p.g, warm_p.b, col_b.a), 0.30 * dose_p)
				col_b2 = col_b2.lerp(Color(warm_p.r, warm_p.g, warm_p.b, col_b2.a), 0.30 * dose_p)
				col_0 = Color(warm_p.r, warm_p.g, warm_p.b, f0)
				col_02 = Color(warm_p.r, warm_p.g, warm_p.b, f0)
			# topo -> anel A -> anel B -> pele (2 triangulos por faixa)
			st.set_normal(nrms[k]); st.set_color(col_edge); st.add_vertex(top[k])
			st.set_normal(nrms[k2]); st.set_color(col_a2); st.add_vertex(ring_a2)
			st.set_normal(nrms[k]); st.set_color(col_a); st.add_vertex(ring_a)
			st.set_normal(nrms[k]); st.set_color(col_edge); st.add_vertex(top[k])
			st.set_normal(nrms[k2]); st.set_color(col_edge2); st.add_vertex(top[k2])
			st.set_normal(nrms[k2]); st.set_color(col_a2); st.add_vertex(ring_a2)
			st.set_normal(nrms[k]); st.set_color(col_a); st.add_vertex(ring_a)
			st.set_normal(nrms[k2]); st.set_color(col_b2); st.add_vertex(ring_b2)
			st.set_normal(nrms[k]); st.set_color(col_b); st.add_vertex(ring_b)
			st.set_normal(nrms[k]); st.set_color(col_a); st.add_vertex(ring_a)
			st.set_normal(nrms[k2]); st.set_color(col_a2); st.add_vertex(ring_a2)
			st.set_normal(nrms[k2]); st.set_color(col_b2); st.add_vertex(ring_b2)
			st.set_normal(nrms[k]); st.set_color(col_b); st.add_vertex(ring_b)
			st.set_normal(nrms[k2]); st.set_color(col_02); st.add_vertex(base_k2)
			st.set_normal(nrms[k]); st.set_color(col_0); st.add_vertex(base_k)
			st.set_normal(nrms[k]); st.set_color(col_b); st.add_vertex(ring_b)
			st.set_normal(nrms[k2]); st.set_color(col_b2); st.add_vertex(ring_b2)
			st.set_normal(nrms[k2]); st.set_color(col_02); st.add_vertex(base_k2)
		else:
			var ring_w := 0.0045 if _mode == "v4" else 0.0028
			var ring_k: Vector3 = pts[k] + out_k * ring_w + nrms[k] * 0.0006
			var ring_k2: Vector3 = pts[k2] + out_k2 * ring_w + nrms[k2] * 0.0006
			st.set_normal(nrms[k]); st.add_vertex(top[k])
			st.set_normal(nrms[k2]); st.add_vertex(ring_k2)
			st.set_normal(nrms[k]); st.add_vertex(ring_k)
			st.set_normal(nrms[k]); st.add_vertex(top[k])
			st.set_normal(nrms[k2]); st.add_vertex(top[k2])
			st.set_normal(nrms[k2]); st.add_vertex(ring_k2)
			st.set_normal(nrms[k]); st.add_vertex(ring_k)
			st.set_normal(nrms[k2]); st.add_vertex(pts[k2] + nrms[k2] * 0.0002)
			st.set_normal(nrms[k]); st.add_vertex(pts[k] + nrms[k] * 0.0002)
	return st.commit()

func _update_v3(frame: float, time: float) -> void:
	for loop in _v3_loops:
		var mi: MeshInstance3D = loop["mesh"]
		var frames: Array = loop["frames"]
		mi.visible = frame >= float(frames[0])
		if not mi.visible:
			continue
		var key := floorf(frame / FRAME_QUANTUM)
		if key != float(loop["last_key"]):
			loop["last_key"] = key
			var m := _patch_mesh(loop, frame)
			if m != null:
				mi.mesh = m
	var leak_t := maxf(0.0, time - _waves_end_time)
	_update_leak_v3(leak_t)

## Vazamento aderido: filetes grossos ao longo de caminhos bakados sobre
## a pele (centro a 0,35*r da superficie = meio-embutido), contas, gota
## caindo da ponta mais baixa e poca fora de baixo do masculino.
func _orient_bead(bead: MeshInstance3D, pos: Vector3, tangent: Vector3, r: float, len_factor: float) -> void:
	var y := tangent.normalized() if tangent.length() > 1e-6 else Vector3.DOWN
	var x := y.cross(Vector3.FORWARD)
	if x.length() < 0.1: x = y.cross(Vector3.RIGHT)
	x = x.normalized()
	var z := x.cross(y).normalized()
	bead.transform = Transform3D(Basis(x, y, z), pos)
	bead.scale = Vector3(r, r * len_factor, r)

func _update_leak_v3(leak_t: float) -> void:
	if _streak != null: _streak.visible = false
	if leak_t <= 0.0:
		for mi in _streaks: mi.visible = false
		for b in _beads: b.visible = false
		for sp in _pool_splats: sp.visible = false
		if _pool != null: _pool.visible = false
		if _drip != null: _drip.visible = false
		return
	var leak_frac := clampf(leak_t * _leak_rate * 1.6, 0.0, 1.0)
	var bead_i := 0
	var radii_main := [0.0076, 0.0070, 0.0060, 0.0055, 0.0068] if _mode in ["v6", "v7", "v7a", "v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else ([0.009, 0.0085, 0.007, 0.0065, 0.008] if _mode == "v5" else ([0.015, 0.012, 0.0105, 0.0095, 0.0135] if _mode == "v4" else [0.0115, 0.009, 0.0078, 0.007, 0.010]))
	for i in mini(_streaks.size(), _v3_leak_paths.size()):
		var path: Dictionary = _v3_leak_paths[i]
		var pts_all: Array = path["points"]
		var nrms_all: Array = path["normals"]
		var count := int(floor(lerpf(2.0, float(pts_all.size()), leak_frac)))
		count = clampi(count, 0, pts_all.size())
		var mi: MeshInstance3D = _streaks[i]
		mi.visible = count >= 3
		if mi.visible:
			var pts := PackedVector3Array()
			var radii := PackedFloat32Array()
			for k in count:
				var f := float(k) / float(maxi(count - 1, 1))
				var taper := 0.68 if _mode in ["v6", "v7", "v7a", "v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (0.52 if _mode == "v5" else 0.45)
				var r: float = radii_main[i] * (1.0 - taper * pow(f, 1.25)) * (0.65 + 0.35 * leak_frac)
				if _mode in ["v6", "v7", "v7a", "v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
					# necking: raio ondula ao longo (esticado, nao fita uniforme)
					r *= 1.0 + 0.24 * sin(f * 10.0 + float(i) * 2.3) * 4.0 * f * (1.0 - f)
				pts.append((pts_all[k] as Vector3) + (nrms_all[k] as Vector3) * r * 0.35)
				radii.append(r)
			mi.mesh = _tube_mesh(pts, radii, false)
			for b in 3:
				var bead: MeshInstance3D = _beads[bead_i]; bead_i += 1
				var f: float = [0.4, 0.72, 1.0][b]
				var idx := clampi(int(f * float(count - 1)), 0, count - 1)
				var br: float = radii_main[i] * ((0.92 if b == 2 else 0.78) if _mode in ["v6", "v7", "v7a", "v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else ((1.2 if b == 2 else 0.95) if _mode == "v5" else (1.35 if b == 2 else 1.05)))
				bead.visible = count > 5
				if _mode in ["v6", "v7", "v7a", "v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
					# conta alongada no tangente do caminho (gota esticada)
					var tang: Vector3 = pts[mini(idx + 1, count - 1)] - pts[maxi(idx - 1, 0)]
					_orient_bead(bead, pts[idx], tang, br, (1.48 if b == 2 else 1.24) if _mode in ["v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else ((1.55 if b == 2 else 1.30) if _mode in ["v19", "v19a"] else (2.1 if b == 2 else 1.7)))
				else:
					bead.transform = Transform3D(Basis(), pts[idx])
					bead.scale = Vector3(br, br * (1.45 if b == 2 else 1.1), br)
		else:
			bead_i += 3
	# gota: cai da ponta do caminho mais longo/baixo ate a poca
	if _drip != null and not _v3_leak_paths.is_empty():
		var best_end := Vector3.ZERO
		var best_y := 1e9
		for p in _v3_leak_paths:
			var end: Vector3 = (p["points"] as Array)[(p["points"] as Array).size() - 1]
			if end.y < best_y:
				best_y = end.y; best_end = end
		var grow := clampf(leak_t * _drip_rate, 0.0, 1.0)
		_drip.visible = grow > 0.05 and leak_frac > 0.45
		if _drip.visible:
			var pos := best_end
			if leak_frac >= 1.0:
				var h := maxf(best_end.y - FLOOR_Y, 0.05)
				var fall := sqrt(2.0 * h / GRAVITY)
				var ct := fmod(maxf(leak_t - 1.0 / maxf(_leak_rate, 0.01), 0.0), fall + 0.9)
				if ct < fall:
					pos = best_end.lerp(Vector3(_v3_pool_center.x, FLOOR_Y + 0.008, _v3_pool_center.z), ct / fall)
					pos.y = maxf(best_end.y - 0.5 * GRAVITY * ct * ct, FLOOR_Y + 0.008)
			var dr := 0.0105 * grow
			_drip.transform = Transform3D(Basis(), pos)
			_drip.scale = Vector3(dr, dr * 1.5, dr)
	_update_pool_v3(leak_t, _v3_pool_center)


## ---- V8 poca: borda irregular + AO de contato ----
## Disco unitario (raio 1 em XZ, altura 1 em Y) com lobos 2/3/5
## (+-18% no raio), domo baixo e alfa que funde na borda; a versao
## AO e o mesmo contorno x1,18, preto, alfa radial 0,34->0.
func _pool_mesh_v8(ao: bool) -> ArrayMesh:
	var segs := 84 if _mode in ["v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (72 if _mode in ["v11", "v11a", "v11b"] else 56)
	var rings := [0.0, 0.14, 0.28, 0.42, 0.55, 0.67, 0.78, 0.87, 0.93, 0.97, 1.0] if _mode in ["v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else ([0.0, 0.18, 0.35, 0.50, 0.65, 0.78, 0.88, 0.95, 1.0] if _mode in ["v11", "v11a", "v11b"] else [0.0, 0.35, 0.65, 0.85, 1.0])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid: Array = []
	for ri in rings.size():
		var fr: float = rings[ri]
		var row: Array = []
		for si in segs:
			var ang := TAU * float(si) / float(segs)
			var lobe := 1.0 + 0.10 * sin(ang * 2.0 + 0.7) + 0.06 * sin(ang * 3.0 + 2.1) + 0.035 * sin(ang * 5.0 + 4.0)
			var r := fr * lobe * (1.18 if ao else 1.0)
			var y := 0.0 if ao else pow(maxf(1.0 - fr * fr, 0.0), 0.7)
			var col: Color
			if ao:
				col = Color(0, 0, 0, 0.34 * pow(1.0 - fr, 1.4))
			else:
				if _mode in ["v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
					var core_a := 0.90 if _mode in ["v9a", "v10a", "v11a"] else (0.72 if _mode in ["v9b", "v10b", "v11b"] else 0.82)
					var edge_a := 0.34 if _mode in ["v9a", "v10a", "v11a"] else (0.16 if _mode in ["v9b", "v10b", "v11b"] else 0.24)
					var alpha9 := lerpf(core_a, edge_a, pow(fr, 1.8))
					var lum9 := lerpf(0.94, 0.68, pow(fr, 1.5))
					if _mode in ["v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
						alpha9 = lerpf(core_a, edge_a, smoothstep(0.0, 1.0, fr))
						lum9 = lerpf(0.96 if _mode in ["v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else 0.94, 0.71, smoothstep(0.0, 1.0, fr)) + (0.008 if _mode in ["v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else 0.006) * sin(ang * 23.0 + fr * 41.0)
					var dose_q := _dose14()
					col = Color(lum9 * (1.0 + 0.02 * dose_q * fr),
						lum9 * (1.005 - 0.02 * dose_q * fr),
						lum9 * (1.03 - 0.07 * dose_q * fr), alpha9)
				else:
					var a_edge := 0.30 if _mode == "v8a" else 0.45
					var alpha := lerpf(0.96 if _mode == "v8" else 0.88, a_edge, pow(fr, 2.2))
					col = Color(1.0, 1.0, 1.0, alpha)
			var nrm := Vector3(cos(ang) * fr * 0.55, 1.0, sin(ang) * fr * 0.55).normalized()
			row.append([Vector3(cos(ang) * r, y, sin(ang) * r), col, nrm])
		grid.append(row)
	for ri in rings.size() - 1:
		for si in segs:
			var sj := (si + 1) % segs
			for tri in [[grid[ri][si], grid[ri + 1][si], grid[ri][sj]],
					[grid[ri][sj], grid[ri + 1][si], grid[ri + 1][sj]]]:
				for v in tri:
					st.set_normal(v[2]); st.set_color(v[1]); st.add_vertex(v[0])
	return st.commit()

func _ensure_pool_ao_v8() -> void:
	if _mode not in ["v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] or _pool_ao != null:
		return
	_pool_ao = MeshInstance3D.new()
	_pool_ao.mesh = _pool_mesh_v8(true)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1, 1, 1, 1)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 1.0
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.render_priority = 9
	_pool_ao.material_override = m
	_pool_ao.visible = false
	_pool_ao.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_pool_ao)

func _update_pool_v3(leak_t: float, center: Vector3) -> void:
	var pool_frac := clampf(leak_t * _pool_rate * 1.5, 0.0, 1.0)
	var pool_r := pool_frac * (0.100 if _mode in ["v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (0.108 if _mode in ["v4", "v5", "v6", "v7", "v7a"] else 0.092))
	if _mode in ["v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		_ensure_pool_ao_v8()
		if _pool_ao != null:
			_pool_ao.visible = pool_r > 0.005
			if _pool_ao.visible:
				_pool_ao.transform = Transform3D(Basis(Vector3.UP, 0.4), Vector3(center.x, FLOOR_Y + 0.0006, center.z))
				_pool_ao.scale = Vector3(pool_r, 1.0, pool_r * 0.8)
	if _floor_ao != null:
		_floor_ao.position = Vector3(center.x, 0.0155, center.z)
	if _pool != null:
		_pool.visible = pool_r > 0.005
		if _pool.visible:
			_pool.transform = Transform3D(Basis(Vector3.UP, 0.4), center)
			_pool.scale = Vector3(pool_r, 0.0032 if _mode in ["v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (0.0045 if _mode in ["v8", "v8a"] else (0.006 if _mode in ["v5", "v6", "v7", "v7a"] else (0.0055 if _mode == "v4" else 0.0026))), pool_r * 0.8)
	var sat_offs := [Vector3(0.10,0,0.035), Vector3(-0.09,0,0.055), Vector3(0.045,0,-0.10), Vector3(-0.055,0,-0.075), Vector3(0.145,0,-0.02), Vector3(0.0,0,0.12)]
	var sat_scales := [0.48, 0.38, 0.32, 0.27, 0.21, 0.25]
	for i in _pool_splats.size():
		var sp: MeshInstance3D = _pool_splats[i]
		var sr: float = pool_r * float(sat_scales[i])
		sp.visible = sr > 0.004
		if sp.visible:
			sp.transform = Transform3D(Basis(Vector3.UP, float(i) * 0.9), center + sat_offs[i] * pool_frac + Vector3(0, 0.0004 * i, 0))
			sp.scale = Vector3(sr, 0.0032 if _mode in ["v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (0.0045 if _mode in ["v5", "v6", "v7", "v7a"] else (0.004 if _mode == "v4" else 0.002)), sr * 0.65)

## Oral V3: massa grossa achatada contra o rosto (frame do DEF-jaw),
## filetes grossos por gravidade a partir do queixo, sem jato/pulso.
func _update_oral_v3(frame: float, time: float) -> void:
	var amt := 0.0
	if _pose.has_method("fluid_amount"):
		amt = clampf(float(_pose.fluid_amount(frame)), 0.0, 1.0)
	var mouth := _mouth_global()
	# frame do rosto a partir da base do DEF-jaw posado
	var right := Vector3.RIGHT
	var fwd := Vector3(0.58, -0.05, -0.81).normalized()
	if _skeleton != null:
		var idx := _skeleton.find_bone("DEF-jaw")
		if idx >= 0:
			var gt: Transform3D = _skeleton.global_transform * _skeleton.get_bone_global_pose(idx)
			right = gt.basis.x.normalized()
			# normal da pele perto da boca ~ -0,74*z + 0,53*y da base do jaw (medido t10)
			fwd = (-0.74 * gt.basis.z.normalized() + 0.53 * gt.basis.y.normalized()).normalized()
	var up := fwd.cross(right).normalized()
	if up.y < 0.0:
		up = -up
	right = up.cross(fwd).normalized()
	var face_basis := Basis(right, up, fwd)
	_leak_anchor = mouth - up * 0.035 + fwd * 0.015
	# massa: elipsoides achatados ao longo de fwd, largos como o V30
	var offs := [Vector2(0, 0.012), Vector2(0.042, 0.002), Vector2(-0.042, 0.004),
		Vector2(0.018, 0.032), Vector2(-0.020, 0.030), Vector2(0.062, -0.012), Vector2(-0.060, -0.010)]
	var scales := [Vector3(0.055, 0.032, 0.020), Vector3(0.034, 0.038, 0.017), Vector3(0.032, 0.034, 0.016),
		Vector3(0.034, 0.020, 0.015), Vector3(0.032, 0.019, 0.014), Vector3(0.024, 0.030, 0.013), Vector3(0.022, 0.027, 0.012)]
	while _deposit_blobs.size() < offs.size():
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 18; sm.rings = 10
		mi.mesh = sm
		mi.material_override = _v3_mat()
		mi.visible = false
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		_deposit_blobs.append(mi)
	for i in _deposit_blobs.size():
		var mi: MeshInstance3D = _deposit_blobs[i]
		mi.visible = amt > 0.02
		if mi.visible:
			var g := 0.3 + 0.7 * amt
			var center: Vector3 = mouth + right * offs[i].x * g + up * (offs[i].y + 0.022) * g + fwd * 0.030
			mi.transform = Transform3D(face_basis, center)
			mi.scale = scales[i] * g
	var leak_t := maxf(0.0, time - _waves_end_time)
	if amt > 0.5:
		leak_t = maxf(leak_t, (amt - 0.5) * 2.4)
	_update_leak_oral_v3(leak_t, mouth, right, up, fwd)

func _update_leak_oral_v3(leak_t: float, mouth: Vector3, right: Vector3, up: Vector3, fwd: Vector3) -> void:
	if leak_t <= 0.0:
		for mi in _streaks: mi.visible = false
		for b in _beads: b.visible = false
		for sp in _pool_splats: sp.visible = false
		if _pool != null: _pool.visible = false
		if _drip != null: _drip.visible = false
		return
	var leak_frac := clampf(leak_t * 0.22, 0.0, 1.0)
	var starts := [Vector2(0.0, -0.016), Vector2(0.038, -0.012), Vector2(-0.038, -0.010),
		Vector2(0.018, -0.020), Vector2(-0.018, -0.018)]
	var lens := [0.20, 0.16, 0.145, 0.18, 0.125]
	var radii_main := [0.016, 0.0115, 0.010, 0.0135, 0.009]
	var bead_i := 0
	for i in _streaks.size():
		var length: float = leak_frac * lens[i]
		var mi: MeshInstance3D = _streaks[i]
		mi.visible = length > 0.012
		var start: Vector3 = mouth + right * starts[i].x + up * starts[i].y + fwd * 0.016
		if mi.visible:
			var pts := PackedVector3Array()
			var radii := PackedFloat32Array()
			var steps := 9
			for k in steps + 1:
				var f := float(k) / float(steps)
				# desce o queixo (segue o rosto no inicio) e depois gravidade
				var p: Vector3 = start + Vector3(0, -length * f, 0) \
					+ fwd * (0.010 * sin(f * PI * 0.7) - 0.012 * f * f) \
					+ right * sin(f * 4.0 + float(i) * 1.7) * 0.004 * f
				pts.append(p)
				radii.append(radii_main[i] * (1.0 - 0.38 * f) * (0.75 + 0.25 * leak_frac))
			mi.mesh = _tube_mesh(pts, radii, false)
			for b in 3:
				var bead: MeshInstance3D = _beads[bead_i]; bead_i += 1
				var f: float = [0.38, 0.7, 1.0][b]
				var br: float = radii_main[i] * (1.18 if b == 2 else 0.92)
				bead.visible = b == 2 and length * f > 0.025
				bead.transform = Transform3D(Basis(), pts[int(f * steps)])
				bead.scale = Vector3(br, br * (1.55 if b == 2 else 1.15), br)
		else:
			bead_i += 3
	var pool_center := Vector3(mouth.x + fwd.x * 0.05, FLOOR_Y + 0.0015, mouth.z + fwd.z * 0.05)
	_update_pool_v3(leak_t, pool_center)

## ---- V4: chão de palco scratch (a poça lê sobre chão, não mancha) ----
func _build_floor() -> void:
	if _mode in ["v7", "v7a", "v8", "v8a", "v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		# Chao neutro com textura sutil (ruido suave +-5%, sem xadrez)
		# + AO em dois discos (contato forte + halo). v6 era chapado.
		var img7 := Image.create(256, 256, false, Image.FORMAT_RGB8)
		for y in 256:
			for x in 256:
				# value-noise hash 2 oitavas (sem padrao periodico)
				var n := 0.0
				for oct in [[32.0, 0.65], [11.0, 0.35]]:
					var cell: float = oct[0]
					var gx := float(x) / cell; var gy := float(y) / cell
					var ix := int(floor(gx)); var iy := int(floor(gy))
					var fx := gx - ix; var fy := gy - iy
					fx = fx * fx * (3.0 - 2.0 * fx); fy = fy * fy * (3.0 - 2.0 * fy)
					var h00 := fposmod(sin(float(ix * 127 + iy * 311)) * 43758.5, 1.0)
					var h10 := fposmod(sin(float((ix + 1) * 127 + iy * 311)) * 43758.5, 1.0)
					var h01 := fposmod(sin(float(ix * 127 + (iy + 1) * 311)) * 43758.5, 1.0)
					var h11 := fposmod(sin(float((ix + 1) * 127 + (iy + 1) * 311)) * 43758.5, 1.0)
					n += oct[1] * lerpf(lerpf(h00, h10, fx), lerpf(h01, h11, fx), fy)
				var base := Color(0.19, 0.195, 0.21)
				img7.set_pixel(x, y, base * (0.94 + 0.12 * clampf(n, 0.0, 1.0)))
		var mat7 := StandardMaterial3D.new()
		mat7.albedo_texture = ImageTexture.create_from_image(img7)
		mat7.uv1_scale = Vector3(3.0, 3.0, 1.0)
		mat7.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		mat7.roughness = 0.94
		var floor7 := MeshInstance3D.new()
		var plane7 := PlaneMesh.new()
		plane7.size = Vector2(5.0, 5.0)
		floor7.mesh = plane7
		floor7.material_override = mat7
		floor7.position = Vector3(0.1, 0.014, 0.0)
		floor7.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(floor7)
		for spec in [[0.62, 0.47, 0.16], [0.42, 0.32, 0.24]]:
			var ao_mi := MeshInstance3D.new()
			var disc7 := CylinderMesh.new()
			disc7.top_radius = 1.0; disc7.bottom_radius = 1.0; disc7.height = 1.0; disc7.radial_segments = 40
			ao_mi.mesh = disc7
			var ao7 := StandardMaterial3D.new()
			ao7.albedo_color = Color(0, 0, 0, spec[2])
			ao7.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			ao7.roughness = 1.0
			ao_mi.material_override = ao7
			ao_mi.scale = Vector3(spec[0], 0.0012, spec[1])
			ao_mi.position = Vector3(0.19, 0.0155, 0.22)
			ao_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(ao_mi)
			_floor_ao = ao_mi
		return
	if _mode == "v6":
		# Palco neutro liso (sem xadrez): cinza quente fosco, AO suave.
		var mat6 := StandardMaterial3D.new()
		mat6.albedo_color = Color(0.20, 0.205, 0.22)
		mat6.roughness = 0.96
		var floor6 := MeshInstance3D.new()
		var plane6 := PlaneMesh.new()
		plane6.size = Vector2(5.0, 5.0)
		floor6.mesh = plane6
		floor6.material_override = mat6
		floor6.position = Vector3(0.1, 0.014, 0.0)
		floor6.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(floor6)
		_floor_ao = MeshInstance3D.new()
		var disc6 := CylinderMesh.new()
		disc6.top_radius = 1.0; disc6.bottom_radius = 1.0; disc6.height = 1.0; disc6.radial_segments = 36
		_floor_ao.mesh = disc6
		var ao6 := StandardMaterial3D.new()
		ao6.albedo_color = Color(0, 0, 0, 0.26)
		ao6.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ao6.roughness = 1.0
		_floor_ao.material_override = ao6
		_floor_ao.scale = Vector3(0.55, 0.0012, 0.42)
		_floor_ao.position = Vector3(0.19, 0.0155, 0.22)
		_floor_ao.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_floor_ao)
		return
	var img := Image.create(128, 128, false, Image.FORMAT_RGB8)
	for y in 128:
		for x in 128:
			var c := Color(0.195, 0.21, 0.24) if ((x / 32) + (y / 32)) % 2 == 0 else Color(0.165, 0.18, 0.205)
			img.set_pixel(x, y, c)
	var tex := ImageTexture.create_from_image(img)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.uv1_scale = Vector3(14, 14, 1)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.roughness = 0.95
	var floor_mi := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(5.0, 5.0)
	floor_mi.mesh = plane
	floor_mi.material_override = mat
	floor_mi.position = Vector3(0.1, 0.014, 0.0)
	floor_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(floor_mi)
	# disco de contato (AO falso) sob a poça/personagens
	_floor_ao = MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 1.0; disc.bottom_radius = 1.0; disc.height = 1.0; disc.radial_segments = 36
	_floor_ao.mesh = disc
	var ao_mat := StandardMaterial3D.new()
	ao_mat.albedo_color = Color(0, 0, 0, 0.38)
	ao_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ao_mat.roughness = 1.0
	_floor_ao.material_override = ao_mat
	_floor_ao.scale = Vector3(0.55, 0.0012, 0.42)
	_floor_ao.position = Vector3(0.19, 0.0155, 0.22)
	_floor_ao.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_floor_ao)

## ---- V4 oral: massa COBRE boca+peça (tipo V30 ato 3) ----
## A v3 flanqueava: blobs a fwd 0,030 ficavam atrás da superfície da peça
## bege que cobre a boca. V4: cap largo a fwd 0,058-0,070 (na frente da
## peça), lóbulos laterais/inferior envolvendo, filetes grossos descendo
## da borda do cap na frente do queixo/peça. Sem jato, sem pulso.
func _update_oral_v4(frame: float, time: float) -> void:
	var amt := 0.0
	if _pose.has_method("fluid_amount"):
		amt = clampf(float(_pose.fluid_amount(frame)), 0.0, 1.0)
	var mouth := _mouth_global()
	var right := Vector3.RIGHT
	var fwd := Vector3(0.58, -0.05, -0.81).normalized()
	if _skeleton != null:
		var idx := _skeleton.find_bone("DEF-jaw")
		if idx >= 0:
			var gt: Transform3D = _skeleton.global_transform * _skeleton.get_bone_global_pose(idx)
			right = gt.basis.x.normalized()
			fwd = (-0.74 * gt.basis.z.normalized() + 0.53 * gt.basis.y.normalized()).normalized()
	var up := fwd.cross(right).normalized()
	if up.y < 0.0:
		up = -up
	right = up.cross(fwd).normalized()
	var face_basis := Basis(right, up, fwd)
	_leak_anchor = mouth - up * 0.04 + fwd * 0.06
	# (right, up, fwd) offsets + scales: cap central, laterais, inferior, topo
	var offs := [Vector3(0, 0.046, 0.068), Vector3(0.058, 0.030, 0.060),
		Vector3(-0.058, 0.032, 0.060), Vector3(0, -0.006, 0.064),
		Vector3(0.030, 0.008, 0.066), Vector3(-0.032, 0.010, 0.066),
		Vector3(0.012, 0.068, 0.056)]
	var scales := [Vector3(0.070, 0.034, 0.030), Vector3(0.034, 0.044, 0.025),
		Vector3(0.034, 0.044, 0.025), Vector3(0.048, 0.038, 0.027),
		Vector3(0.036, 0.034, 0.024), Vector3(0.036, 0.034, 0.024),
		Vector3(0.042, 0.020, 0.022)]
	while _deposit_blobs.size() < offs.size():
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 20; sm.rings = 12
		mi.mesh = sm
		mi.material_override = _v3_mat()
		mi.visible = false
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		_deposit_blobs.append(mi)
	for i in _deposit_blobs.size():
		var mi: MeshInstance3D = _deposit_blobs[i]
		mi.visible = amt > 0.02 and i < offs.size()
		if mi.visible:
			var g := 0.35 + 0.65 * amt
			var center: Vector3 = mouth + right * offs[i].x * g + up * offs[i].y * g + fwd * offs[i].z
			mi.transform = Transform3D(face_basis, center)
			mi.scale = scales[i] * g
	var leak_t := maxf(0.0, time - _waves_end_time)
	if amt > 0.5:
		leak_t = maxf(leak_t, (amt - 0.5) * 2.4)
	_update_leak_oral_v4(leak_t, mouth, right, up, fwd)

func _update_leak_oral_v4(leak_t: float, mouth: Vector3, right: Vector3, up: Vector3, fwd: Vector3) -> void:
	if leak_t <= 0.0:
		for mi in _streaks: mi.visible = false
		for b in _beads: b.visible = false
		for sp in _pool_splats: sp.visible = false
		if _pool != null: _pool.visible = false
		return
	var leak_frac := clampf(leak_t * 0.22, 0.0, 1.0)
	# 3 filetes grossos fundidos ao cap (centro + bordas, como o V30),
	# descendo na frente da peça/queixo por gravidade.
	var starts := [Vector3(0.0, -0.014, 0.072), Vector3(0.046, -0.002, 0.068),
		Vector3(-0.046, 0.0, 0.068), Vector3(0.020, -0.020, 0.070),
		Vector3(-0.022, -0.018, 0.070)]
	var lens := [0.23, 0.17, 0.155, 0.19, 0.14]
	var radii_main := [0.020, 0.015, 0.014, 0.016, 0.0125]
	var bead_i := 0
	for i in _streaks.size():
		var length: float = leak_frac * lens[i]
		var mi: MeshInstance3D = _streaks[i]
		mi.visible = length > 0.012
		var start: Vector3 = mouth + right * starts[i].x + up * starts[i].y + fwd * starts[i].z
		if mi.visible:
			var pts := PackedVector3Array()
			var radii := PackedFloat32Array()
			var steps := 9
			for k in steps + 1:
				var f := float(k) / float(steps)
				var p: Vector3 = start + Vector3(0, -length * f, 0) \
					+ fwd * (0.006 * sin(f * PI * 0.7) - 0.010 * f * f) \
					+ right * sin(f * 3.0 + float(i) * 1.7) * 0.003 * f
				pts.append(p)
				radii.append(radii_main[i] * (1.0 - 0.35 * f) * (0.75 + 0.25 * leak_frac))
			mi.mesh = _tube_mesh(pts, radii, false)
			for b in 3:
				var bead: MeshInstance3D = _beads[bead_i]; bead_i += 1
				var f: float = [0.4, 0.72, 1.0][b]
				var br: float = radii_main[i] * (1.25 if b == 2 else 0.95)
				bead.visible = b == 2 and length * f > 0.025
				bead.transform = Transform3D(Basis(), pts[int(f * steps)])
				bead.scale = Vector3(br, br * 1.5, br)
		else:
			bead_i += 3
	var pool_center := Vector3(mouth.x + fwd.x * 0.06, FLOOR_Y + 0.0015, mouth.z + fwd.z * 0.06)
	_update_pool_v3(leak_t, pool_center)

## ---- V5 oral: cap com janela bege menor + filetes afunilados ----
## V4: ponta bege exposta maior que a haste exposta do V30 e filetes
## como colunas brancas. V5: lobulo centro-baixo na frente da peca
## (fwd 0,074) fecha o centro da janela, laterais/inferior mais para
## dentro, filetes mais finos com taper forte e contas menores,
## nascendo dentro do cap. Sem jato, sem pulso.
func _update_oral_v5(frame: float, time: float) -> void:
	var amt := 0.0
	if _pose.has_method("fluid_amount"):
		amt = clampf(float(_pose.fluid_amount(frame)), 0.0, 1.0)
	var mouth := _mouth_global()
	var right := Vector3.RIGHT
	var fwd := Vector3(0.58, -0.05, -0.81).normalized()
	if _skeleton != null:
		var idx := _skeleton.find_bone("DEF-jaw")
		if idx >= 0:
			var gt: Transform3D = _skeleton.global_transform * _skeleton.get_bone_global_pose(idx)
			right = gt.basis.x.normalized()
			fwd = (-0.74 * gt.basis.z.normalized() + 0.53 * gt.basis.y.normalized()).normalized()
	var up := fwd.cross(right).normalized()
	if up.y < 0.0:
		up = -up
	right = up.cross(fwd).normalized()
	var face_basis := Basis(right, up, fwd)
	_leak_anchor = mouth - up * 0.04 + fwd * 0.06
	# cap, laterais, inferior, meios, topo, centro-baixo (fecha a janela)
	var offs := [Vector3(0, 0.042, 0.070), Vector3(0.052, 0.026, 0.064),
		Vector3(-0.052, 0.028, 0.064), Vector3(0, -0.002, 0.068),
		Vector3(0.028, 0.006, 0.070), Vector3(-0.030, 0.008, 0.070),
		Vector3(0.010, 0.064, 0.058), Vector3(0, 0.018, 0.074)]
	var scales := [Vector3(0.072, 0.036, 0.030), Vector3(0.036, 0.046, 0.026),
		Vector3(0.036, 0.046, 0.026), Vector3(0.052, 0.040, 0.028),
		Vector3(0.038, 0.036, 0.025), Vector3(0.038, 0.036, 0.025),
		Vector3(0.044, 0.021, 0.022), Vector3(0.034, 0.026, 0.026)]
	while _deposit_blobs.size() < offs.size():
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 24; sm.rings = 16
		mi.mesh = sm
		mi.material_override = _v3_mat()
		mi.visible = false
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		_deposit_blobs.append(mi)
	for i in _deposit_blobs.size():
		var mi: MeshInstance3D = _deposit_blobs[i]
		mi.visible = amt > 0.02 and i < offs.size()
		if mi.visible:
			var g := 0.35 + 0.65 * amt
			var center: Vector3 = mouth + right * offs[i].x * g + up * offs[i].y * g + fwd * offs[i].z
			mi.transform = Transform3D(face_basis, center)
			mi.scale = scales[i] * g
	var leak_t := maxf(0.0, time - _waves_end_time)
	if amt > 0.5:
		leak_t = maxf(leak_t, (amt - 0.5) * 2.4)
	_update_leak_oral_v5(leak_t, mouth, right, up, fwd)

func _update_leak_oral_v5(leak_t: float, mouth: Vector3, right: Vector3, up: Vector3, fwd: Vector3) -> void:
	if leak_t <= 0.0:
		for mi in _streaks: mi.visible = false
		for b in _beads: b.visible = false
		for sp in _pool_splats: sp.visible = false
		if _pool != null: _pool.visible = false
		return
	var leak_frac := clampf(leak_t * 0.22, 0.0, 1.0)
	# filetes nascem dentro do cap, afunilam forte, convergem ao centro
	var starts := [Vector3(0.0, 0.004, 0.072), Vector3(0.044, 0.006, 0.068),
		Vector3(-0.044, 0.008, 0.068), Vector3(0.020, -0.006, 0.070),
		Vector3(-0.022, -0.004, 0.070)]
	var lens := [0.21, 0.16, 0.145, 0.175, 0.13]
	var radii_main := [0.014, 0.011, 0.010, 0.012, 0.009]
	var bead_i := 0
	for i in _streaks.size():
		var length: float = leak_frac * lens[i]
		var mi: MeshInstance3D = _streaks[i]
		mi.visible = length > 0.012
		if mi.visible:
			var pts := PackedVector3Array()
			var radii := PackedFloat32Array()
			var steps := 14
			for k in steps + 1:
				var f := float(k) / float(steps)
				var p: Vector3 = mouth \
					+ right * (starts[i].x * (1.0 - 0.28 * f) + sin(f * 3.0 + float(i) * 1.7) * 0.003 * f) \
					+ up * starts[i].y + Vector3(0, -length * f, 0) \
					+ fwd * (starts[i].z + 0.006 * sin(f * PI * 0.7) - 0.010 * f * f)
				pts.append(p)
				radii.append(radii_main[i] * (1.0 - 0.52 * pow(f, 1.4)) * (0.75 + 0.25 * leak_frac))
			mi.mesh = _tube_mesh(pts, radii, false)
			for b in 3:
				var bead: MeshInstance3D = _beads[bead_i]; bead_i += 1
				var f: float = [0.4, 0.72, 1.0][b]
				var br: float = radii_main[i] * (0.95 if b == 2 else 0.8)
				bead.visible = b == 2 and length * f > 0.025
				bead.transform = Transform3D(Basis(), pts[int(f * steps)])
				bead.scale = Vector3(br, br * 1.35, br)
		else:
			bead_i += 3
	var pool_center := Vector3(mouth.x + fwd.x * 0.06, FLOOR_Y + 0.0015, mouth.z + fwd.z * 0.06)
	_update_pool_v3(leak_t, pool_center)

## ---- V6 oral: cap de malha UNICA + filetes esticados ----
## V5: 8 elipsoides intersectando (costuras visiveis) e filetes
## "coluna com ovo". V6: UMA superficie parametrica (aneis elipticos
## com perfil autorado largura/profundidade x altura, ponta de gota
## embaixo) = zero intersecao interna; 3 filetes finos longos com
## necking/taper forte e conta de ponta alongada. Depositado, sem
## jato, sem pulso.
func _cap_mesh_build_v6() -> ArrayMesh:
	# perfil: [y, meia-largura, meia-profundidade, centro_fwd]
	var prof := [
		[-0.064, 0.003, 0.003, 0.060],
		[-0.052, 0.018, 0.014, 0.063],
		[-0.036, 0.042, 0.022, 0.066],
		[-0.018, 0.064, 0.027, 0.068],
		[0.002, 0.076, 0.030, 0.068],
		[0.022, 0.078, 0.030, 0.067],
		[0.042, 0.077, 0.029, 0.066],
		[0.058, 0.066, 0.025, 0.063],
		[0.072, 0.046, 0.019, 0.058],
		[0.082, 0.006, 0.006, 0.052],
	]
	var rings := 30
	var segs := 40
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid: Array = []
	for ri in rings:
		var t := float(ri) / float(rings - 1)
		var y := lerpf(-0.064, 0.082, t)
		# interpola perfil (suave)
		var w := 0.003; var d := 0.003; var cz := 0.060
		for pi in prof.size() - 1:
			var a: Array = prof[pi]; var b: Array = prof[pi + 1]
			if y >= float(a[0]) and y <= float(b[0]):
				var f := (y - float(a[0])) / maxf(float(b[0]) - float(a[0]), 1e-6)
				f = f * f * (3.0 - 2.0 * f)
				w = lerpf(float(a[1]), float(b[1]), f)
				d = lerpf(float(a[2]), float(b[2]), f)
				cz = lerpf(float(a[3]), float(b[3]), f)
				break
		var row: Array = []
		for si in segs:
			var ang := TAU * float(si) / float(segs)
			# lobulacao suave da silhueta (massa, nao elipsoide perfeito)
			var lobe := 1.0 + 0.05 * sin(ang * 3.0 + y * 40.0) + 0.03 * sin(ang * 5.0 - y * 25.0)
			var x := cos(ang) * w * lobe + 0.004 * sin(y * 30.0)
			var z := cz + sin(ang) * d * lobe
			# frente (sin>0) branca/opaca; laterais/fundo levemente quentes
			var front := clampf(sin(ang) * 0.5 + 0.5, 0.0, 1.0)
			var col := Color(lerpf(0.95, 1.0, front), lerpf(0.93, 1.0, front),
				lerpf(0.90, 0.995, front), lerpf(0.93, 1.0, front))
			row.append([Vector3(x, y, z), col])
		grid.append(row)
	for ri in rings - 1:
		for si in segs:
			var sj := (si + 1) % segs
			var a: Array = grid[ri][si]; var b: Array = grid[ri][sj]
			var c: Array = grid[ri + 1][si]; var e: Array = grid[ri + 1][sj]
			st.set_color(a[1]); st.add_vertex(a[0])
			st.set_color(c[1]); st.add_vertex(c[0])
			st.set_color(b[1]); st.add_vertex(b[0])
			st.set_color(b[1]); st.add_vertex(b[0])
			st.set_color(c[1]); st.add_vertex(c[0])
			st.set_color(e[1]); st.add_vertex(e[0])
	st.index()
	st.generate_normals()
	return st.commit()

func _update_oral_v6(frame: float, time: float) -> void:
	var amt := 0.0
	if _pose.has_method("fluid_amount"):
		amt = clampf(float(_pose.fluid_amount(frame)), 0.0, 1.0)
	var mouth := _mouth_global()
	var right := Vector3.RIGHT
	var fwd := Vector3(0.58, -0.05, -0.81).normalized()
	if _skeleton != null:
		var idx := _skeleton.find_bone("DEF-jaw")
		if idx >= 0:
			var gt: Transform3D = _skeleton.global_transform * _skeleton.get_bone_global_pose(idx)
			right = gt.basis.x.normalized()
			fwd = (-0.74 * gt.basis.z.normalized() + 0.53 * gt.basis.y.normalized()).normalized()
	var up := fwd.cross(right).normalized()
	if up.y < 0.0:
		up = -up
	right = up.cross(fwd).normalized()
	var face_basis := Basis(right, up, fwd)
	_leak_anchor = mouth - up * 0.04 + fwd * 0.06
	if _cap_mesh_v6 == null:
		_cap_mesh_v6 = _cap_mesh_build_v6()
	for i in _deposit_blobs.size():
		var mi: MeshInstance3D = _deposit_blobs[i]
		mi.visible = amt > 0.02 and i == 0
		if mi.visible:
			mi.mesh = _cap_mesh_v6
			mi.material_override = _v3_mat()
			var g := 0.35 + 0.65 * amt
			mi.transform = Transform3D(face_basis, mouth)
			mi.scale = Vector3(g, g, 1.0)
	var leak_t := maxf(0.0, time - _waves_end_time)
	if amt > 0.5:
		leak_t = maxf(leak_t, (amt - 0.5) * 2.4)
	_update_leak_oral_v6(leak_t, mouth, right, up, fwd)

func _update_leak_oral_v6(leak_t: float, mouth: Vector3, right: Vector3, up: Vector3, fwd: Vector3) -> void:
	if leak_t <= 0.0:
		for mi in _streaks: mi.visible = false
		for b in _beads: b.visible = false
		for sp in _pool_splats: sp.visible = false
		if _pool != null: _pool.visible = false
		return
	var leak_frac := clampf(leak_t * 0.22, 0.0, 1.0)
	# 3 filetes esticados (centro + laterais, como V30), nascem dentro
	# do cap, afunilam forte com necking, conta de ponta alongada.
	var starts := [Vector3(0.0, -0.014, 0.068), Vector3(0.040, -0.004, 0.064),
		Vector3(-0.040, -0.002, 0.064)]
	var lens := [0.225, 0.18, 0.16]
	var radii_main := [0.012, 0.0098, 0.0092]
	var bead_i := 0
	for i in _streaks.size():
		var mi: MeshInstance3D = _streaks[i]
		if i >= starts.size():
			mi.visible = false
			for b in 3:
				_beads[bead_i].visible = false; bead_i += 1
			continue
		var length: float = leak_frac * lens[i]
		mi.visible = length > 0.012
		if mi.visible:
			var pts := PackedVector3Array()
			var radii := PackedFloat32Array()
			var steps := 72 if _mode in ["v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (48 if _mode in ["v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a"] else (24 if _mode in ["v14", "v14a", "v15", "v15a", "v16", "v16a"] else 18))
			for k in steps + 1:
				var f := float(k) / float(steps)
				var p: Vector3 = mouth \
					+ right * (starts[i].x * (1.0 - 0.34 * f) + sin(f * 3.4 + float(i) * 1.9) * 0.0025 * f) \
					+ up * starts[i].y + Vector3(0, -length * f, 0) \
					+ fwd * (starts[i].z + 0.005 * sin(f * PI * 0.7) - 0.012 * f * f)
				pts.append(p)
				var r: float = radii_main[i] * (1.0 - 0.72 * pow(f, 1.3)) * (0.75 + 0.25 * leak_frac)
				r *= 1.0 + 0.26 * sin(f * 11.0 + float(i) * 2.1) * 4.0 * f * (1.0 - f)
				radii.append(maxf(r, 0.0016))
			mi.mesh = _tube_mesh(pts, radii, false)
			for b in 3:
				var bead: MeshInstance3D = _beads[bead_i]; bead_i += 1
				bead.visible = b == 2 and length > 0.03
				if bead.visible:
					var br: float = radii_main[i] * 0.74
					_orient_bead(bead, pts[steps] + Vector3(0, -br * 1.1, 0),
						Vector3.DOWN, br, 2.6)
		else:
			bead_i += 3
	var pool_center := Vector3(mouth.x + fwd.x * 0.06, FLOOR_Y + 0.0015, mouth.z + fwd.z * 0.06)
	_update_pool_v3(leak_t, pool_center)

## ---- V7 oral: cap unico maior/fundo + filetes com massa ----
func _cap_mesh_build_v7() -> ArrayMesh:
	# perfil: [y, meia-largura, meia-profundidade, centro_fwd]
	# v7: perfil mais alto/largo/fundo que a uniao dos lobulos v5
	# (frente cz+d ate 0,112 vs 0,098 v6; topo 0,094) p/ cobrir o
	# oval bege central sem intersecao (malha unica mantida).
	var prof := [
		[-0.070, 0.004, 0.004, 0.062],
		[-0.056, 0.024, 0.018, 0.066],
		[-0.038, 0.052, 0.027, 0.071],
		[-0.018, 0.074, 0.033, 0.075],
		[0.002, 0.082, 0.036, 0.075],
		[0.024, 0.084, 0.036, 0.074],
		[0.044, 0.082, 0.034, 0.072],
		[0.062, 0.070, 0.029, 0.068],
		[0.078, 0.048, 0.022, 0.062],
		[0.090, 0.006, 0.006, 0.054],
	]
	var rings := 30
	var segs := 40
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid: Array = []
	for ri in rings:
		var t := float(ri) / float(rings - 1)
		var y := lerpf(-0.070, 0.090, t)
		# interpola perfil (suave)
		var w := 0.003; var d := 0.003; var cz := 0.060
		for pi in prof.size() - 1:
			var a: Array = prof[pi]; var b: Array = prof[pi + 1]
			if y >= float(a[0]) and y <= float(b[0]):
				var f := (y - float(a[0])) / maxf(float(b[0]) - float(a[0]), 1e-6)
				f = f * f * (3.0 - 2.0 * f)
				w = lerpf(float(a[1]), float(b[1]), f)
				d = lerpf(float(a[2]), float(b[2]), f)
				cz = lerpf(float(a[3]), float(b[3]), f)
				break
		var row: Array = []
		for si in segs:
			var ang := TAU * float(si) / float(segs)
			# lobulacao suave da silhueta (massa, nao elipsoide perfeito)
			var lobe := 1.0 + 0.05 * sin(ang * 3.0 + y * 40.0) + 0.03 * sin(ang * 5.0 - y * 25.0)
			var x := cos(ang) * w * lobe + 0.004 * sin(y * 30.0)
			var z := cz + sin(ang) * d * lobe
			# frente (sin>0) branca/opaca; laterais/fundo levemente quentes
			var front := clampf(sin(ang) * 0.5 + 0.5, 0.0, 1.0)
			var warm := clampf((-y + 0.02) * 6.0, 0.0, 1.0)  # embaixo mais quente/escuro
			var col := Color(lerpf(0.94, 1.0, front) - 0.05 * warm,
				lerpf(0.92, 1.0, front) - 0.07 * warm,
				lerpf(0.89, 0.995, front) - 0.09 * warm, lerpf(0.94, 1.0, front))
			row.append([Vector3(x, y, z), col])
		grid.append(row)
	for ri in rings - 1:
		for si in segs:
			var sj := (si + 1) % segs
			var a: Array = grid[ri][si]; var b: Array = grid[ri][sj]
			var c: Array = grid[ri + 1][si]; var e: Array = grid[ri + 1][sj]
			st.set_color(a[1]); st.add_vertex(a[0])
			st.set_color(c[1]); st.add_vertex(c[0])
			st.set_color(b[1]); st.add_vertex(b[0])
			st.set_color(b[1]); st.add_vertex(b[0])
			st.set_color(c[1]); st.add_vertex(c[0])
			st.set_color(e[1]); st.add_vertex(e[0])
	st.index()
	st.generate_normals()
	return st.commit()

func _update_oral_v7(frame: float, time: float) -> void:
	var amt := 0.0
	if _pose.has_method("fluid_amount"):
		amt = clampf(float(_pose.fluid_amount(frame)), 0.0, 1.0)
	var mouth := _mouth_global()
	var right := Vector3.RIGHT
	var fwd := Vector3(0.58, -0.05, -0.81).normalized()
	if _skeleton != null:
		var idx := _skeleton.find_bone("DEF-jaw")
		if idx >= 0:
			var gt: Transform3D = _skeleton.global_transform * _skeleton.get_bone_global_pose(idx)
			right = gt.basis.x.normalized()
			fwd = (-0.74 * gt.basis.z.normalized() + 0.53 * gt.basis.y.normalized()).normalized()
	var up := fwd.cross(right).normalized()
	if up.y < 0.0:
		up = -up
	right = up.cross(fwd).normalized()
	var face_basis := Basis(right, up, fwd)
	_leak_anchor = mouth - up * 0.04 + fwd * 0.06
	if _cap_mesh_v6 == null:
		_cap_mesh_v6 = _cap_mesh_build_v7()
	for i in _deposit_blobs.size():
		var mi: MeshInstance3D = _deposit_blobs[i]
		mi.visible = amt > 0.02 and i == 0
		if mi.visible:
			mi.mesh = _cap_mesh_v6
			mi.material_override = _v3_mat()
			var g := 0.35 + 0.65 * amt
			mi.transform = Transform3D(face_basis, mouth)
			mi.scale = Vector3(g, g, 1.0)
	var leak_t := maxf(0.0, time - _waves_end_time)
	if amt > 0.5:
		leak_t = maxf(leak_t, (amt - 0.5) * 2.4)
	_update_leak_oral_v7(leak_t, mouth, right, up, fwd)

func _update_leak_oral_v7(leak_t: float, mouth: Vector3, right: Vector3, up: Vector3, fwd: Vector3) -> void:
	if leak_t <= 0.0:
		for mi in _streaks: mi.visible = false
		for b in _beads: b.visible = false
		for sp in _pool_splats: sp.visible = false
		if _pool != null: _pool.visible = false
		return
	var leak_frac := clampf(leak_t * 0.22, 0.0, 1.0)
	# 3 filetes esticados (centro + laterais, como V30), nascem dentro
	# do cap, afunilam forte com necking, conta de ponta alongada.
	var starts := [Vector3(0.0, -0.016, 0.074), Vector3(0.044, -0.006, 0.070),
		Vector3(-0.044, -0.004, 0.070)]
	var lens := [0.1768, 0.1456, 0.1300] if _mode in ["v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else ([0.170, 0.140, 0.125] if _mode in ["v14", "v14a", "v15", "v15a"] else [0.225, 0.18, 0.16])
	var radii_main := [0.0183, 0.0149, 0.0137] if _mode in ["v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else ([0.0220, 0.0180, 0.0165] if _mode in ["v14", "v14a", "v15", "v15a"] else ([0.0185, 0.0150, 0.0138] if _mode in ["v9", "v9a", "v9b", "v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a"] else [0.0155, 0.0128, 0.0118]))
	var bead_i := 0
	for i in _streaks.size():
		var mi: MeshInstance3D = _streaks[i]
		if i >= starts.size():
			mi.visible = false
			for b in 3:
				_beads[bead_i].visible = false; bead_i += 1
			continue
		var length: float = leak_frac * lens[i]
		mi.visible = length > 0.012
		if mi.visible:
			var pts := PackedVector3Array()
			var radii := PackedFloat32Array()
			var steps := 72 if _mode in ["v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (48 if _mode in ["v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a"] else (24 if _mode in ["v14", "v14a", "v15", "v15a", "v16", "v16a"] else 18))
			for k in steps + 1:
				var f := float(k) / float(steps)
				var p: Vector3 = mouth \
					+ right * (starts[i].x * (1.0 - 0.34 * f) + sin(f * 3.4 + float(i) * 1.9) * 0.0025 * f) \
					+ up * starts[i].y + Vector3(0, -length * f, 0) \
					+ fwd * (starts[i].z + 0.005 * sin(f * PI * 0.7) - 0.012 * f * f)
				pts.append(p)
				var r: float = radii_main[i] * (1.0 - (0.65 if _mode in ["v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (0.62 if _mode in ["v14", "v14a", "v15", "v15a"] else (0.72 if _mode in ["v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a"] else (0.66 if _mode in ["v9", "v9a", "v9b"] else 0.58)))) * pow(f, 1.3)) * (0.75 + 0.25 * leak_frac)
				r *= 1.0 + (0.04 if _mode in ["v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (0.10 if _mode in ["v14", "v14a", "v15", "v15a"] else 0.18)) * sin(f * 11.0 + float(i) * 2.1) * 4.0 * f * (1.0 - f)
				if _mode in ["v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
					# necking de gravidade: fio afina (pinch-off) logo
					# antes do bojo da conta, sem encurtar o filete
					var pinch := exp(-pow((f - 0.865) / 0.075, 2.0))
					r *= 1.0 - 0.34 * pinch
				if _mode in ["v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
					# v20: filete central fino/irregular (V30) -
					# taper progressivo forte (razao sobre o
					# generico 0,65 f^1,3), neckings secundarios,
					# pinch final mais fundo, ondulacao multi-seno
					# e sway da linha central (envelope sin pi f:
					# raiz e conta ficam presas).
					var taper20 := 0.79 if i == 0 else 0.72
					r *= (1.0 - taper20 * pow(f, 0.9)) / (1.0 - 0.65 * pow(f, 1.3))
					var env20 := 4.0 * f * (1.0 - f)
					r *= 1.0 + env20 * (0.085 * sin(f * 23.0 + float(i) * 2.7) + 0.05 * sin(f * 41.0 + 1.3 + float(i))) - 0.20 * exp(-pow((f - 0.58) / 0.055, 2.0)) - 0.10 * exp(-pow((f - 0.34) / 0.045, 2.0))
					r *= 1.0 - 0.16 * exp(-pow((f - 0.885) / 0.06, 2.0))
					var sway20 := sin(PI * f)
					pts[k] += right * (sin(f * 7.3 + float(i) * 1.7) * 0.0020 + sin(f * 13.7 + 1.3) * 0.0009) * sway20 + fwd * sin(f * 9.1 + float(i)) * 0.0012 * sway20
				radii.append(maxf(r, 0.0016))
			mi.mesh = _tube_mesh(pts, radii, false)
			for b in 3:
				var bead: MeshInstance3D = _beads[bead_i]; bead_i += 1
				bead.visible = b == 2 and length > 0.03
				if bead.visible:
					var br: float = radii_main[i] * (0.79 if _mode in ["v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (0.80 if _mode in ["v19", "v19a"] else (0.85 if _mode in ["v16", "v16a", "v17", "v17a", "v18", "v18a"] else (0.76 if _mode in ["v15", "v15a"] else (1.00 if _mode in ["v14", "v14a"] else (0.90 if _mode in ["v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a"] else (1.02 if _mode in ["v9", "v9a", "v9b"] else 0.86)))))))
					_orient_bead(bead, pts[steps] + Vector3(0, -br * 1.1, 0),
						Vector3.DOWN, br, 1.32 if _mode in ["v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (1.24 if _mode in ["v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a"] else (1.50 if _mode in ["v15", "v15a"] else (1.75 if _mode in ["v14", "v14a"] else (1.95 if _mode in ["v10", "v10a", "v10b", "v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a"] else 2.2)))))
		else:
			bead_i += 3
	var pool_center := Vector3(mouth.x + fwd.x * 0.06, FLOOR_Y + 0.0015, mouth.z + fwd.z * 0.06)
	_update_pool_v3(leak_t, pool_center)


## ---- V8 oral: cap branco com RECORTE DIAGONAL (peca cruza visivel) ----
## No V30 o fluido e revestimento branco fino e a peca cruza diagonal
## visivel; o cap v7 cobria boca/peca como mascara creme. V8: mesma
## malha unica, mas (1) canal diagonal no plano do rosto (direcao
## baixo-direita, como o V30) com alfa->0 no centro do canal e sulco
## geometrico (frente recua) + cristas nas bordas do canal que pegam
## specular/rim; (2) cor branca neutra (sem gradiente quente);
## (3) bancos do canal na frente da peca (perfil v7). A peca atras do canal aparece;
## fora do canal nao ha oval bege (frente funda o bastante).
func _cap_mesh_build_v8() -> ArrayMesh:
	var prof := [
		[-0.070, 0.004, 0.004, 0.062],
		[-0.056, 0.024, 0.018, 0.066],
		[-0.038, 0.052, 0.027, 0.071],
		[-0.018, 0.074, 0.033, 0.075],
		[0.002, 0.082, 0.036, 0.075],
		[0.024, 0.084, 0.036, 0.074],
		[0.044, 0.082, 0.034, 0.072],
		[0.062, 0.070, 0.029, 0.068],
		[0.078, 0.048, 0.022, 0.062],
		[0.090, 0.006, 0.006, 0.054],
	]
	var rings := 36
	var segs := 48
	# canal diagonal: centro (0, 0,012), direcao baixo-direita
	var chan_c := Vector2(0.0, 0.012)
	var chan_d := Vector2(0.72, -0.69).normalized()
	var a8 := _mode == "v8a"
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid: Array = []
	for ri in rings:
		var t := float(ri) / float(rings - 1)
		var y := lerpf(-0.070, 0.090, t)
		var w := 0.003; var d := 0.003; var cz := 0.060
		for pi in prof.size() - 1:
			var a: Array = prof[pi]; var b: Array = prof[pi + 1]
			if y >= float(a[0]) and y <= float(b[0]):
				var f := (y - float(a[0])) / maxf(float(b[0]) - float(a[0]), 1e-6)
				f = f * f * (3.0 - 2.0 * f)
				w = lerpf(float(a[1]), float(b[1]), f)
				d = lerpf(float(a[2]), float(b[2]), f)
				cz = lerpf(float(a[3]), float(b[3]), f)
				break
		var row: Array = []
		for si in segs:
			var ang := TAU * float(si) / float(segs)
			var lobe := 1.0 + 0.05 * sin(ang * 3.0 + y * 40.0) + 0.03 * sin(ang * 5.0 - y * 25.0)
			var x := cos(ang) * w * lobe + 0.004 * sin(y * 30.0)
			var z := cz + sin(ang) * d * lobe
			var front := clampf(sin(ang) * 0.5 + 0.5, 0.0, 1.0)
			# distancia perpendicular ao canal diagonal (plano do rosto)
			var rel := Vector2(x, y) - chan_c
			var along := rel.dot(chan_d)
			var perp := absf(rel.x * chan_d.y - rel.y * chan_d.x)
			# canal so onde a peca cruza (along -0,075..0,085, fade nas pontas)
			var along_f := smoothstep(-0.095, -0.055, along) * (1.0 - smoothstep(0.065, 0.105, along))
			var chan := (1.0 - smoothstep(0.015, 0.031, perp)) * along_f
			var ridge := exp(-pow((perp - 0.034) / 0.010, 2.0)) * along_f
			# sulco: frente recua no canal; cristas avancam nas bordas
			z -= 0.026 * chan * front
			z += 0.006 * ridge * front
			var alpha := lerpf(0.90 if a8 else 0.96, 1.0, front)
			alpha *= 1.0 - 0.97 * chan
			# branco neutro; crista do canal mais clara (brilho de borda)
			var base := lerpf(0.93, 0.985, front)
			var col := Color(base, base, base * 0.998, alpha)
			row.append([Vector3(x, y, z), col])
		grid.append(row)
	for ri in rings - 1:
		for si in segs:
			var sj := (si + 1) % segs
			var a: Array = grid[ri][si]; var b: Array = grid[ri][sj]
			var c: Array = grid[ri + 1][si]; var e: Array = grid[ri + 1][sj]
			st.set_color(a[1]); st.add_vertex(a[0])
			st.set_color(c[1]); st.add_vertex(c[0])
			st.set_color(b[1]); st.add_vertex(b[0])
			st.set_color(b[1]); st.add_vertex(b[0])
			st.set_color(c[1]); st.add_vertex(c[0])
			st.set_color(e[1]); st.add_vertex(e[0])
	st.index()
	st.generate_normals()
	return st.commit()

func _update_oral_v8(frame: float, time: float) -> void:
	var amt := 0.0
	if _pose.has_method("fluid_amount"):
		amt = clampf(float(_pose.fluid_amount(frame)), 0.0, 1.0)
	var mouth := _mouth_global()
	var right := Vector3.RIGHT
	var fwd := Vector3(0.58, -0.05, -0.81).normalized()
	if _skeleton != null:
		var idx := _skeleton.find_bone("DEF-jaw")
		if idx >= 0:
			var gt: Transform3D = _skeleton.global_transform * _skeleton.get_bone_global_pose(idx)
			right = gt.basis.x.normalized()
			fwd = (-0.74 * gt.basis.z.normalized() + 0.53 * gt.basis.y.normalized()).normalized()
	var up := fwd.cross(right).normalized()
	if up.y < 0.0:
		up = -up
	right = up.cross(fwd).normalized()
	var face_basis := Basis(right, up, fwd)
	_leak_anchor = mouth - up * 0.04 + fwd * 0.06
	if _cap_mesh_v6 == null:
		_cap_mesh_v6 = _cap_mesh_build_v8()
	for i in _deposit_blobs.size():
		var mi: MeshInstance3D = _deposit_blobs[i]
		mi.visible = amt > 0.02 and i == 0
		if mi.visible:
			mi.mesh = _cap_mesh_v6
			mi.material_override = _cap_mat_v8()
			var g := 0.35 + 0.65 * amt
			mi.transform = Transform3D(face_basis, mouth)
			mi.scale = Vector3(g, g, 1.0)
	var leak_t := maxf(0.0, time - _waves_end_time)
	if amt > 0.5:
		leak_t = maxf(leak_t, (amt - 0.5) * 2.4)
	_update_leak_oral_v7(leak_t, mouth, right, up, fwd)

## Material do cap: sem escrita de depth + cull front (winding). Com
## DEPTH_DRAW_ALWAYS o gradiente de alfa do canal gerava listras
## (frente escreve depth, fundo/linhas falham no teste); sem depth
## write a peca opaca atras do canal aparece e a borda funde.
func _cap_mat_v8() -> StandardMaterial3D:
	var m := _v3_mat()
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.cull_mode = BaseMaterial3D.CULL_FRONT  # winding do cap: frente e back-facing
	if _mode in ["v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		# v21 cap opaco fosco: sem backlight/rim lavando a
		# sombra (massa branca chapada da v20), albedo menor.
		var dose_cap21 := _dose14()
		m.albedo_color = Color(0.965, 0.958 - 0.006 * dose_cap21, 0.958 - 0.010 * dose_cap21, 1.0)
		m.backlight = Color(0.030 + 0.010 * dose_cap21, 0.026 + 0.007 * dose_cap21, 0.028 + 0.005 * dose_cap21, 1.0)
		m.roughness = 0.58
		m.metallic_specular = 0.18
		m.clearcoat = 0.08
		m.clearcoat_roughness = 0.50
		m.rim = 0.05
		m.rim_tint = 0.25
	return m

## ---- V9 oral: tonemap local + canal SEGUE O EIXO DA PECA ----
## Canal nao e mais autorado fixo (v8: dir (0,72;-0,69) no plano do
## rosto): direcao = projecao do eixo real da peca (PoseStage.
## piece_axis(), base->ponta) no plano do rosto (right/up); centro
## desloca com piece_depth() (fase do movimento: entra/sai) e com
## fluid_amount. Rebuild quantizado (dir 2deg / centro 2mm) p/ nao
## reconstruir malha todo frame. Canal mais ESTREITO (perp fade
## 0,009..0,020 vs 0,015..0,031 v8) e LONGO (along -0,11..0,12):
## faixa da peca fina como V30, nao faixa larga/curta. Vertex
## gradient: sombra fria nas bordas/baixo (0,62..0,72 azulado
## leve), nucleo 0,93, crista do canal 1,0 so na linha da borda
## (highlight), sulco geometrico mantido. Sem emissao no material.
func _cap_mesh_build_v9(chan_d: Vector2, chan_c: Vector2) -> ArrayMesh:
	var prof := [
		[-0.070, 0.004, 0.004, 0.062],
		[-0.056, 0.024, 0.018, 0.066],
		[-0.038, 0.052, 0.027, 0.071],
		[-0.018, 0.074, 0.033, 0.075],
		[0.002, 0.082, 0.036, 0.075],
		[0.024, 0.084, 0.036, 0.074],
		[0.044, 0.082, 0.034, 0.072],
		[0.062, 0.070, 0.029, 0.068],
		[0.078, 0.048, 0.022, 0.062],
		[0.090, 0.006, 0.006, 0.054],
	]
	var rings := 44
	var segs := 56
	var a9 := _mode in ["v9a", "v10a", "v11a"]
	var b9 := _mode in ["v9b", "v10b", "v11b"]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid: Array = []
	for ri in rings:
		var t := float(ri) / float(rings - 1)
		var y := lerpf(-0.070, 0.090, t)
		var w := 0.003; var d := 0.003; var cz := 0.060
		for pi in prof.size() - 1:
			var a: Array = prof[pi]; var b: Array = prof[pi + 1]
			if y >= float(a[0]) and y <= float(b[0]):
				var f := (y - float(a[0])) / maxf(float(b[0]) - float(a[0]), 1e-6)
				f = f * f * (3.0 - 2.0 * f)
				w = lerpf(float(a[1]), float(b[1]), f)
				d = lerpf(float(a[2]), float(b[2]), f)
				cz = lerpf(float(a[3]), float(b[3]), f)
				break
		var row: Array = []
		for si in segs:
			var ang := TAU * float(si) / float(segs)
			var lobe := 1.0 + 0.05 * sin(ang * 3.0 + y * 40.0) + 0.03 * sin(ang * 5.0 - y * 25.0)
			var x := cos(ang) * w * lobe + 0.004 * sin(y * 30.0)
			var z := cz + sin(ang) * d * lobe
			var front := clampf(sin(ang) * 0.5 + 0.5, 0.0, 1.0)
			var rel := Vector2(x, y) - chan_c
			var along := rel.dot(chan_d)
			var perp := absf(rel.x * chan_d.y - rel.y * chan_d.x)
			var along_f := smoothstep(-0.115, -0.070, along) * (1.0 - smoothstep(0.085, 0.125, along))
			var chan := (1.0 - smoothstep(0.009, 0.020, perp)) * along_f
			var ridge := exp(-pow((perp - 0.023) / 0.006, 2.0)) * along_f
			z -= 0.024 * chan * front
			z += 0.007 * ridge * front
			var alpha := lerpf(0.82 if b9 else 0.92, 0.97, front)
			alpha *= 1.0 - 0.97 * chan
			# gradiente tonemap: baixo/borda = sombra fria; nucleo
			# frontal-alto = 0,93; crista = highlight 1,0 (linha fina)
			var shade := clampf(front * 0.75 + clampf((y + 0.02) / 0.09, 0.0, 1.0) * 0.45, 0.0, 1.0)
			var lo := 0.60 if a9 else (0.76 if b9 else 0.70)
			var hi := 0.98 if a9 else (0.97 if b9 else 0.965)
			var lum := lerpf(lo, hi, pow(shade, 1.35))
			lum = lerpf(lum, 1.0, ridge * front * 0.85)
			lum *= 1.0 - 0.18 * chan
			var col := Color(lum * 0.985, lum * 0.995, lum * 1.02, alpha)
			row.append([Vector3(x, y, z), col])
		grid.append(row)
	for ri in rings - 1:
		for si in segs:
			var sj := (si + 1) % segs
			var a: Array = grid[ri][si]; var b: Array = grid[ri][sj]
			var c: Array = grid[ri + 1][si]; var e: Array = grid[ri + 1][sj]
			st.set_color(a[1]); st.add_vertex(a[0])
			st.set_color(c[1]); st.add_vertex(c[0])
			st.set_color(b[1]); st.add_vertex(b[0])
			st.set_color(b[1]); st.add_vertex(b[0])
			st.set_color(c[1]); st.add_vertex(c[0])
			st.set_color(e[1]); st.add_vertex(e[0])
	st.index()
	st.generate_normals()
	return st.commit()

func _update_oral_v9(frame: float, time: float) -> void:
	var amt := 0.0
	if _pose.has_method("fluid_amount"):
		amt = clampf(float(_pose.fluid_amount(frame)), 0.0, 1.0)
	var mouth := _mouth_global()
	var right := Vector3.RIGHT
	var fwd := Vector3(0.58, -0.05, -0.81).normalized()
	if _skeleton != null:
		var idx := _skeleton.find_bone("DEF-jaw")
		if idx >= 0:
			var gt: Transform3D = _skeleton.global_transform * _skeleton.get_bone_global_pose(idx)
			right = gt.basis.x.normalized()
			fwd = (-0.74 * gt.basis.z.normalized() + 0.53 * gt.basis.y.normalized()).normalized()
	var up := fwd.cross(right).normalized()
	if up.y < 0.0:
		up = -up
	right = up.cross(fwd).normalized()
	var face_basis := Basis(right, up, fwd)
	_leak_anchor = mouth - up * 0.04 + fwd * 0.06
	# eixo real da peca -> projecao no plano do rosto; depth = fase
	var chan_d := Vector2(0.72, -0.69).normalized()
	var depth := 0.0
	var parent := get_parent()
	if parent != null and parent.has_method("piece_axis"):
		var axis: Vector3 = parent.piece_axis()
		if axis.length() > 0.1:
			var proj := Vector2(axis.dot(right), axis.dot(up))
			if proj.length() > 0.15:
				chan_d = proj.normalized()
		if parent.has_method("piece_depth"):
			depth = float(parent.piece_depth())
	_piece_depth_v9 = depth
	# centro do canal segue a fase: entra (depth+) empurra o canal
	# ao longo do eixo projetado; amt abre o canal p/ baixo (vaza)
	var chan_c := Vector2(0.0, 0.012) + chan_d * clampf(depth, -0.06, 0.06) * 0.55
	chan_c.y -= (amt - 0.5) * 0.010
	_chan_dir_v9 = chan_d
	_chan_ctr_v9 = chan_c
	var key := "%s|%.2f|%.2f|%.2f|%.2f" % [_mode, chan_d.x, chan_d.y, chan_c.x, chan_c.y]
	if _cap_mesh_v6 == null or key != _cap_key_v9:
		_cap_key_v9 = key
		_cap_mesh_v6 = _cap_mesh_build_v9(chan_d, chan_c)
		print("[FluidRenderer] v9 canal dir=", chan_d, " ctr=", chan_c, " depth=", depth)
	for i in _deposit_blobs.size():
		var mi: MeshInstance3D = _deposit_blobs[i]
		mi.visible = amt > 0.02 and i == 0
		if mi.visible:
			mi.mesh = _cap_mesh_v6
			mi.material_override = _cap_mat_v8()
			var g := 0.35 + 0.65 * amt
			mi.transform = Transform3D(face_basis, mouth)
			mi.scale = Vector3(g, g, 1.0)
	var leak_t := maxf(0.0, time - _waves_end_time)
	if amt > 0.5:
		leak_t = maxf(leak_t, (amt - 0.5) * 2.4)
	_update_leak_oral_v7(leak_t, mouth, right, up, fwd)


## ---- V10: highlight ponta/conta + cap silhueta (sem barba) ----
## Referencias: highlight estreito pow(NdotH) / Fresnel em bandas
## (toon liquid) + espessura->alfa (fino translucido, grosso opaco);
## Godot rim/clearcoat sao lifts globais (saturam a conta inteira),
## entao o highlight mora nas vertex colors e os lifts caem.
func _dose14() -> float:
	return 0.30 if _mode in ["v14", "v15", "v16", "v17", "v18", "v19", "v20", "v21", "v22", "v23", "v24"] else (0.60 if _mode in ["v14a", "v15a", "v16a", "v17a", "v18a", "v19a", "v20a", "v21a", "v22a", "v23a", "v24a"] else 0.0)

func _tube_color_v10(f: float, k: int, sides: int) -> Color:
	if _mode in ["v24", "v24a"]:
		# v24 filete: formula v23 EXATA (piso 0,875 hl 0,095
		# pow0,9, long 0,94, alfa/rosy v23) x atenuacao
		# desacoplada: ORAL so na raiz f<0.35 (branco boca
		# recua, ponta/conta exatas v23); CUM constante
		# 0.06 (streaks do tronco recuam sem banding).
		var ang24 := TAU * float(k) / float(sides)
		var s24 := sin(ang24)
		var hl24 := pow(maxf(s24, 0.0), 0.9)
		var long24 := lerpf(1.0, 0.94, pow(f, 1.2))
		var att24 := (1.0 - 0.14 * (1.0 - smoothstep(0.04, 0.35, f))) if _oral_mode else (1.0 - 0.06)
		var lum24 := (0.875 + 0.020 * smoothstep(-1.0, 1.0, s24) + 0.095 * hl24) * long24 * att24
		lum24 = clampf(lum24 + 0.0012 * sin(float(k) * 1.3 + f * 60.0), 0.34, 0.99)
		var edge24 := pow(1.0 - absf(s24), 2.0)
		var alpha24 := lerpf(0.99, 0.95, pow(f, 1.5)) * (1.0 - 0.10 * edge24)
		var rosy24 := 0.016 * edge24 * (0.7 + 0.6 * _dose14())
		return Color(minf(lum24 * (1.0 + rosy24), 0.99),
			lum24 * (1.0 - 0.35 * rosy24),
			lum24 * (1.0 - 0.60 * rosy24), alpha24)
	if _mode in ["v23", "v23a"]:
		# v23 filete CHAPADO: piso 0.875 hl 0.095 pow0.9
		# (range transversal ~0,13 vs 0,20 v22 => dx/px menor no
		# tubo estreito, banding ponta cai sem engrossar), long
		# 0,94, alfa v22; raio/taper/neckings/sway intactos.
		var ang23 := TAU * float(k) / float(sides)
		var s23 := sin(ang23)
		var hl23 := pow(maxf(s23, 0.0), 0.9)
		var long23 := lerpf(1.0, 0.94, pow(f, 1.2))
		var lum23 := (0.875 + 0.020 * smoothstep(-1.0, 1.0, s23) + 0.095 * hl23) * long23
		lum23 = clampf(lum23 + 0.0012 * sin(float(k) * 1.3 + f * 60.0), 0.34, 0.99)
		var edge23 := pow(1.0 - absf(s23), 2.0)
		var alpha23 := lerpf(0.99, 0.95, pow(f, 1.5)) * (1.0 - 0.10 * edge23)
		var rosy23 := 0.016 * edge23 * (0.7 + 0.6 * _dose14())
		return Color(minf(lum23 * (1.0 + rosy23), 0.99),
			lum23 * (1.0 - 0.35 * rosy23),
			lum23 * (1.0 - 0.60 * rosy23), alpha23)
	if _mode in ["v22", "v22a"]:
		# v22 filete: hl LARGO pow0.9 coef 0.17 (branco
		# ponta p/ meio do alvo por area, sem degrau), faixa
		# comprimida, alfa alto v21; raio/taper intactos.
		var ang22 := TAU * float(k) / float(sides)
		var s22 := sin(ang22)
		var hl22 := pow(maxf(s22, 0.0), 0.9)
		var long22 := lerpf(1.0, 0.90, pow(f, 1.2))
		var lum22 := (0.718 + 0.035 * smoothstep(-1.0, 1.0, s22) + 0.17 * hl22) * long22
		lum22 = clampf(lum22 + 0.0015 * sin(float(k) * 1.3 + f * 60.0), 0.34, 0.99)
		var edge22 := pow(1.0 - absf(s22), 2.0)
		var alpha22 := lerpf(0.99, 0.95, pow(f, 1.5)) * (1.0 - 0.10 * edge22)
		var rosy22 := 0.018 * edge22 * (0.7 + 0.6 * _dose14())
		return Color(minf(lum22 * (1.0 + rosy22), 0.99),
			lum22 * (1.0 - 0.35 * rosy22),
			lum22 * (1.0 - 0.60 * rosy22), alpha22)
	if _mode in ["v21", "v21a"]:
		# v21 filete: faixa de luminancia comprimida (base
		# sobe/pico desce/hl largo pow1,45) + alfa alto: o
		# fundo nao atravessa (linha horizontal some) e o dx
		# do gradiente cai; raio/taper v20 intactos.
		var ang21 := TAU * float(k) / float(sides)
		var s21 := sin(ang21)
		var hl21 := pow(maxf(s21, 0.0), 1.15)
		var long21 := lerpf(1.0, 0.88, pow(f, 1.2))
		var lum21 := (0.72 + 0.045 * smoothstep(-1.0, 1.0, s21) + 0.16 * hl21) * long21
		lum21 = clampf(lum21 + 0.0025 * sin(float(k) * 2.1 + f * 140.0), 0.34, 0.99)
		var edge21 := pow(1.0 - absf(s21), 2.0)
		var alpha21 := lerpf(0.99, 0.94, pow(f, 1.5)) * (1.0 - 0.14 * edge21)
		var rosy21 := 0.020 * edge21 * (0.7 + 0.6 * _dose14())
		return Color(minf(lum21 * (1.0 + rosy21), 0.99),
			lum21 * (1.0 - 0.35 * rosy21),
			lum21 * (1.0 - 0.60 * rosy21), alpha21)
	if _mode in ["v20", "v20a"]:
		# v20 filete fino: base/sombra mais fundas, highlight
		# focado mais alto (area menor nao derruba branco
		# ponta), borda translucida, rosy minimo.
		var ang20 := TAU * float(k) / float(sides)
		var s20 := sin(ang20)
		var hl20 := pow(maxf(s20, 0.0), 1.90)
		var long20 := lerpf(1.0, 0.84, pow(f, 1.2))
		var lum20 := (0.655 + 0.11 * smoothstep(-1.0, 1.0, s20) + 0.185 * hl20) * long20
		lum20 = clampf(lum20 + 0.003 * sin(float(k) * 78.233 + f * 311.7), 0.30, 0.99)
		var edge20 := pow(1.0 - absf(s20), 2.0)
		var alpha20 := lerpf(0.97, 0.80, pow(f, 1.5)) * (1.0 - 0.32 * edge20)
		var rosy20 := 0.028 * edge20 * (0.7 + 0.6 * _dose14())
		return Color(minf(lum20 * (1.0 + rosy20), 0.99),
			lum20 * (1.0 - 0.35 * rosy20),
			lum20 * (1.0 - 0.60 * rosy20), alpha20)
	if _mode in ["v19", "v19a"]:
		# v19 filete menos palido: base/sombra mais fundas, pico
		# de highlight preservado (branco ponta nao estoura),
		# borda rosada cortada (warm da v18 recua), dither igual.
		var ang19 := TAU * float(k) / float(sides)
		var s19 := sin(ang19)
		var hl19 := pow(maxf(s19, 0.0), 1.650)
		var long19 := lerpf(1.0, 0.88, pow(f, 1.2))
		var lum19 := (0.625 + 0.155 * smoothstep(-1.0, 1.0, s19) + 0.19 * hl19) * long19
		lum19 = clampf(lum19 + 0.003 * sin(float(k) * 78.233 + f * 311.7), 0.32, 0.985)
		var edge19 := pow(1.0 - absf(s19), 2.0)
		var alpha19 := lerpf(0.97, 0.82, pow(f, 1.5)) * (1.0 - 0.260 * edge19)
		var rosy19 := 0.034 * edge19 * (0.7 + 0.6 * _dose14())
		return Color(minf(lum19 * (1.0 + rosy19), 0.99),
			lum19 * (1.0 - 0.35 * rosy19),
			lum19 * (1.0 - 0.60 * rosy19), alpha19)
	if _mode in ["v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		# v17: sem clamp/plato; pico so no centro, borda silhueta
		# translucida rosada (espessura optica ->0 na borda).
		var ang17 := TAU * float(k) / float(sides)
		var s17 := sin(ang17)
		var hl17 := pow(maxf(s17, 0.0), 1.650)
		var long17 := lerpf(1.0, 0.90, pow(f, 1.2))
		var lum17 := (0.665 + 0.175 * smoothstep(-1.0, 1.0, s17) + 0.165 * hl17) * long17
		lum17 = clampf(lum17 + 0.003 * sin(float(k) * 78.233 + f * 311.7), 0.35, 0.985)
		var edge17 := pow(1.0 - absf(s17), 2.0)
		var alpha17 := lerpf(0.97, 0.84, pow(f, 1.5)) * (1.0 - 0.220 * edge17)
		var rosy17 := 0.060 * edge17 * (0.7 + 0.6 * _dose14())
		return Color(minf(lum17 * (1.0 + rosy17), 0.99),
			lum17 * (1.0 - 0.35 * rosy17),
			lum17 * (1.0 - 0.60 * rosy17), alpha17)
	var a10 := _mode in ["v10a", "v11a"]
	var b10 := _mode in ["v10b", "v11b"]
	var ang := TAU * float(k) / float(sides)
	var v11 := _mode in ["v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]
	var v12 := _mode in ["v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]
	var v13 := _mode in ["v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]
	# v11 banding: pow4 + base smoothstep = rampa continua (v10 pow6 +
	# pow1,5 quantizava em degraus com diffuse TOON); dither +-0,007
	# v12 branco sem banding: hl pow2,6 (faixa mais larga, borda mais
	# suave) + coef maior; branco sobe por AREA, nao por degrau
	var hl := pow(maxf(sin(ang), 0.0), 2.4 if _mode in ["v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (2.4 if v13 else ((3.2 if _mode == "v12" else 3.4) if v12 else (4.0 if v11 else 6.0))))  # faixa estreita, nao metade do tubo
	var base := (0.60 if a10 else (0.72 if b10 else (0.70 if v13 else (0.68 if v12 else 0.67)))) \
		+ (0.26 if a10 else 0.24) * (smoothstep(0.0, 1.0, clampf(sin(ang) * 0.5 + 0.5, 0.0, 1.0)) if v11 else pow(clampf(sin(ang) * 0.5 + 0.5, 0.0, 1.0), 1.5))
	var long := lerpf(1.0, 0.82 if a10 else (0.90 if b10 else 0.86), pow(f, 1.2))
	var lum := clampf((base + (0.36 if a10 else (0.40 if v13 else ((0.50 if _mode == "v12" else 0.45) if v12 else (0.40 if v11 and not b10 else 0.32)))) * hl) * long, 0.40, 0.975 if v13 else (0.98 if v12 else 0.97))
	if v11:
		lum = clampf(lum + (0.006 if _mode in ["v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (0.0025 if v13 else (0.005 if v12 else 0.007))) * sin(float(k) * 12.9898 + f * 78.233), 0.40, 0.975 if v13 else (0.98 if v12 else 0.97))
	var alpha := lerpf(0.97, 0.72 if b10 else 0.82, pow(f, 1.5))
	if b10: alpha *= 0.88
	var dose := _dose14()
	if dose > 0.0:
		var thin_t := 1.0 - clampf(sin(ang), 0.0, 1.0)
		alpha *= 1.0 - 0.10 * dose * thin_t
		var tint16 := 0.55 if _mode in ["v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else 1.0
		return Color(lum * (0.99 + 0.03 * dose * thin_t * tint16),
			lum * (1.0 - 0.035 * dose * thin_t * tint16),
			lum * (1.015 - 0.10 * dose * thin_t * tint16), alpha)
	return Color(lum * 0.99, lum, lum * 1.015, alpha)

func _bead_mesh_v18() -> ArrayMesh:
	# Conta com VOLUME (v18): a SphereMesh v17 nao tem vertex
	# color e o albedo uniforme lia ovo branco chapado. Espaco
	# local da conta: y = tangente (ponta oral: p/ baixo, polo
	# +y = inferior), -z = camera frontal, x = lateral.
	# highlight localizado sup-esq-frente + sombra inferior +
	# borda lateral rosada translucida (espessura ->0).
	if _bead_mesh_v18_cache != null:
		return _bead_mesh_v18_cache
	var segs := 72
	var rings := 48
	var hl_dir := Vector3(-0.34, -0.52, -0.78).normalized()
	var dose_v := _dose14()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid: Array = []
	for ri in rings + 1:
		var phi := PI * float(ri) / float(rings)
		var row: Array = []
		for si in segs + 1:
			var th := TAU * float(si) / float(segs)
			var nv := Vector3(sin(phi) * cos(th), cos(phi), sin(phi) * sin(th))
			var hl := pow(maxf(nv.dot(hl_dir), 0.0), 2.0)
			var inf := smoothstep(-0.15, 1.0, nv.y)
			var edge := pow(absf(nv.x), 2.5) * (0.35 + 0.65 * smoothstep(-0.2, 0.8, nv.y))
			var lum := 0.9675 + 0.11 * hl - 0.275 * inf - 0.08 * pow(maxf(nv.z, 0.0), 2.0)
			lum = clampf(lum + 0.009 * sin(nv.x * 127.1 + nv.y * 311.7 + nv.z * 74.7), 0.30, 0.995)
			var rosy := (1.0 - 0.7 * hl) * (0.085 * edge * (0.7 + 0.6 * dose_v) + 0.35 * 0.085 * inf * (0.7 + 0.6 * dose_v))
			var col := Color(minf(lum * (1.0 + rosy), 0.995),
				lum * (1.0 - 0.45 * rosy), lum * (1.0 - 0.75 * rosy),
				1.0 - 0.15 * edge)
			row.append([nv, col])
		grid.append(row)
	for ri in rings:
		for si in segs:
			var a: Array = grid[ri][si]; var b: Array = grid[ri][si + 1]
			var c: Array = grid[ri + 1][si]; var d: Array = grid[ri + 1][si + 1]
			for v in [a, b, c, b, d, c]:
				st.set_normal(v[0])
				st.set_color(v[1])
				st.add_vertex(v[0])
	_bead_mesh_v18_cache = st.commit()
	return _bead_mesh_v18_cache

func _bead_mesh_v19() -> ArrayMesh:
	# Conta TEARDROP PENDENTE (v19): esfera unitaria deformada -
	# pescoco afunilado/estendido no polo -y (raiz no filete),
	# bojo redondo no polo +y (ponta de baixo, gravidade),
	# alongamento assimetrico. Vertex color: highlight localizado
	# mais focado, sombra inferior mais funda e NEUTRA (rosy da
	# v18 cortado), alfa menor na borda/pescoco (translucidez).
	if _bead_mesh_v19_cache != null:
		return _bead_mesh_v19_cache
	var segs := 72
	var rings := 56
	var hl_dir := Vector3(-0.34, -0.52, -0.78).normalized()
	var dose_v := _dose14()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid: Array = []
	for ri in rings + 1:
		var phi := PI * float(ri) / float(rings)
		var row: Array = []
		for si in segs + 1:
			var th := TAU * float(si) / float(segs)
			var nv := Vector3(sin(phi) * cos(th), cos(phi), sin(phi) * sin(th))
			var neck := 1.0 - smoothstep(-0.92, -0.05, nv.y)
			var bulge := smoothstep(0.0, 0.72, nv.y) * (1.0 - smoothstep(0.72, 1.0, nv.y))
			var xz := (1.0 - 0.58 * pow(neck, 1.35)) * (1.0 + 0.07 * bulge)
			var yy := nv.y * 1.16 + 0.20 * smoothstep(0.15, 1.0, nv.y) - 0.46 * pow(neck, 1.6)
			var pos := Vector3(nv.x * xz, yy, nv.z * xz)
			var nrm := Vector3(nv.x, nv.y * 0.82 - 0.18 * neck, nv.z).normalized()
			var hl := pow(maxf(nv.dot(hl_dir), 0.0), 2.6)
			var inf := smoothstep(-0.15, 1.0, nv.y)
			var edge := pow(absf(nv.x), 2.5) * (0.35 + 0.65 * smoothstep(-0.2, 0.8, nv.y))
			var lum := 0.962 + 0.11 * hl - 0.44 * inf - 0.08 * pow(maxf(nv.z, 0.0), 2.0)
			lum = clampf(lum + 0.009 * sin(nv.x * 127.1 + nv.y * 311.7 + nv.z * 74.7), 0.28, 0.995)
			var rosy := (1.0 - 0.7 * hl) * (0.046 * edge * (0.7 + 0.6 * dose_v) + 0.18 * 0.046 * inf * (0.7 + 0.6 * dose_v))
			var col := Color(minf(lum * (1.0 + rosy), 0.995),
				lum * (1.0 - 0.45 * rosy), lum * (1.0 - 0.75 * rosy),
				1.0 - 0.22 * edge - 0.20 * neck)
			row.append([pos, nrm, col])
		grid.append(row)
	for ri in rings:
		for si in segs:
			var a: Array = grid[ri][si]; var b: Array = grid[ri][si + 1]
			var c: Array = grid[ri + 1][si]; var d: Array = grid[ri + 1][si + 1]
			for v in [a, b, c, b, d, c]:
				st.set_normal(v[1])
				st.set_color(v[2])
				st.add_vertex(v[0])
	_bead_mesh_v19_cache = st.commit()
	return _bead_mesh_v19_cache

func _bead_mesh_v20() -> ArrayMesh:
	# Conta v20: teardrop v19 mais estreita/alongada, sombra
	# do bojo funda concentrada no polo inferior/lateral-baixo
	# (v19 palida: gradiente linear lavado pelo backlight),
	# highlight focado preserva branco, alfa borda/pescoco menor.
	if _bead_mesh_v20_cache != null:
		return _bead_mesh_v20_cache
	var segs := 72
	var rings := 56
	var hl_dir := Vector3(-0.34, -0.52, -0.78).normalized()
	var dose_v := _dose14()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid: Array = []
	for ri in rings + 1:
		var phi := PI * float(ri) / float(rings)
		var row: Array = []
		for si in segs + 1:
			var th := TAU * float(si) / float(segs)
			var nv := Vector3(sin(phi) * cos(th), cos(phi), sin(phi) * sin(th))
			var neck := 1.0 - smoothstep(-0.92, -0.05, nv.y)
			var bulge := smoothstep(0.0, 0.72, nv.y) * (1.0 - smoothstep(0.72, 1.0, nv.y))
			var xz := (1.0 - 0.60 * pow(neck, 1.35)) * (1.0 + 0.02 * bulge)
			var yy := nv.y * 1.22 + 0.22 * smoothstep(0.15, 1.0, nv.y) - 0.46 * pow(neck, 1.6)
			var pos := Vector3(nv.x * xz, yy, nv.z * xz)
			var nrm := Vector3(nv.x, nv.y * 0.82 - 0.18 * neck, nv.z).normalized()
			var hl := pow(maxf(nv.dot(hl_dir), 0.0), 3.0)
			var inf := smoothstep(-0.15, 1.0, nv.y)
			var edge := pow(absf(nv.x), 2.5) * (0.35 + 0.65 * smoothstep(-0.2, 0.8, nv.y))
			var lum := 0.9705 + 0.132 * hl - 0.52 * pow(inf, 1.18) - 0.08 * edge * inf - 0.08 * pow(maxf(nv.z, 0.0), 2.0)
			lum = clampf(lum + 0.009 * sin(nv.x * 127.1 + nv.y * 311.7 + nv.z * 74.7), 0.26, 0.995)
			var rosy := (1.0 - 0.7 * hl) * (0.040 * edge * (0.7 + 0.6 * dose_v) + 0.18 * 0.040 * inf * (0.7 + 0.6 * dose_v))
			var col := Color(minf(lum * (1.0 + rosy), 0.995),
				lum * (1.0 - 0.45 * rosy), lum * (1.0 - 0.75 * rosy),
				1.0 - 0.28 * edge - 0.24 * neck)
			row.append([pos, nrm, col])
		grid.append(row)
	for ri in rings:
		for si in segs:
			var a: Array = grid[ri][si]; var b: Array = grid[ri][si + 1]
			var c: Array = grid[ri + 1][si]; var d: Array = grid[ri + 1][si + 1]
			for v in [a, b, c, b, d, c]:
				st.set_normal(v[1])
				st.set_color(v[2])
				st.add_vertex(v[0])
	_bead_mesh_v20_cache = st.commit()
	return _bead_mesh_v20_cache

func _bead_mesh_v21() -> ArrayMesh:
	# Conta v21: forma teardrop v20 EXATA; bojo OPACO (alfa
	# borda/pescoco alto, sem vidro), sombra larga quintica
	# (meio do bojo escurece, gradiente espalhado = sem linha/
	# degrau), hl largo pow1,9, dither fino, malha 96x80.
	if _bead_mesh_v21_cache != null:
		return _bead_mesh_v21_cache
	var segs := 96
	var rings := 80
	var hl_dir := Vector3(-0.34, -0.52, -0.78).normalized()
	var dose_v := _dose14()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid: Array = []
	for ri in rings + 1:
		var phi := PI * float(ri) / float(rings)
		var row: Array = []
		for si in segs + 1:
			var th := TAU * float(si) / float(segs)
			var nv := Vector3(sin(phi) * cos(th), cos(phi), sin(phi) * sin(th))
			var neck := 1.0 - smoothstep(-0.92, -0.05, nv.y)
			var bulge := smoothstep(0.0, 0.72, nv.y) * (1.0 - smoothstep(0.72, 1.0, nv.y))
			var xz := (1.0 - 0.60 * pow(neck, 1.35)) * (1.0 + 0.02 * bulge)
			var yy := nv.y * 1.22 + 0.22 * smoothstep(0.15, 1.0, nv.y) - 0.46 * pow(neck, 1.6)
			var pos := Vector3(nv.x * xz, yy, nv.z * xz)
			var nrm := Vector3(nv.x, nv.y * 0.82 - 0.18 * neck, nv.z).normalized()
			var hl := pow(maxf(nv.dot(hl_dir), 0.0), 1.9)
			var inf_r := clampf((nv.y + 0.65) / 1.70, 0.0, 1.0)
			var inf := inf_r * inf_r * inf_r * (inf_r * (inf_r * 6.0 - 15.0) + 10.0)
			var edge := pow(absf(nv.x), 2.5) * (0.35 + 0.65 * smoothstep(-0.2, 0.8, nv.y))
			var lum := 0.97 + 0.14 * hl - 0.4 * inf - 0.05 * edge * inf - 0.03 * edge - 0.04 * pow(maxf(nv.z, 0.0), 2.0)
			lum = clampf(lum + 0.004 * sin(nv.x * 61.0 + nv.y * 149.0 + nv.z * 37.0), 0.26, 0.995)
			var rosy := (1.0 - 0.7 * hl) * (0.032 * edge * (0.7 + 0.6 * dose_v) + 0.18 * 0.032 * inf * (0.7 + 0.6 * dose_v))
			var col := Color(minf(lum * (1.0 + rosy), 0.995),
				lum * (1.0 - 0.45 * rosy), lum * (1.0 - 0.75 * rosy),
				1.0 - 0.16 * edge - 0.12 * neck)
			row.append([pos, nrm, col])
		grid.append(row)
	for ri in rings:
		for si in segs:
			var a: Array = grid[ri][si]; var b: Array = grid[ri][si + 1]
			var c: Array = grid[ri + 1][si]; var d: Array = grid[ri + 1][si + 1]
			for v in [a, b, c, b, d, c]:
				st.set_normal(v[1])
				st.set_color(v[2])
				st.add_vertex(v[0])
	_bead_mesh_v21_cache = st.commit()
	return _bead_mesh_v21_cache

func _bead_mesh_v22() -> ArrayMesh:
	# Conta v22: forma teardrop v21 EXATA; hl largo pow1.32
	# coef 0.16 (branco conta p/ meio do alvo por area), sombra
	# quintica larga 0.345 (menos cinza no polo/meio, dy menor),
	# edge largo pow1,6 coef menor (rim cinza/degrau recua).
	if _bead_mesh_v22_cache != null:
		return _bead_mesh_v22_cache
	var segs := 96
	var rings := 80
	var hl_dir := Vector3(-0.34, -0.52, -0.78).normalized()
	var dose_v := _dose14()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid: Array = []
	for ri in rings + 1:
		var phi := PI * float(ri) / float(rings)
		var row: Array = []
		for si in segs + 1:
			var th := TAU * float(si) / float(segs)
			var nv := Vector3(sin(phi) * cos(th), cos(phi), sin(phi) * sin(th))
			var neck := 1.0 - smoothstep(-0.92, -0.05, nv.y)
			var bulge := smoothstep(0.0, 0.72, nv.y) * (1.0 - smoothstep(0.72, 1.0, nv.y))
			var xz := (1.0 - 0.60 * pow(neck, 1.35)) * (1.0 + 0.02 * bulge)
			var yy := nv.y * 1.22 + 0.22 * smoothstep(0.15, 1.0, nv.y) - 0.46 * pow(neck, 1.6)
			var pos := Vector3(nv.x * xz, yy, nv.z * xz)
			var nrm := Vector3(nv.x, nv.y * 0.82 - 0.18 * neck, nv.z).normalized()
			var hl := pow(maxf(nv.dot(hl_dir), 0.0), 1.32)
			var inf_r := clampf((nv.y + 0.65) / 1.70, 0.0, 1.0)
			var inf := inf_r * inf_r * inf_r * (inf_r * (inf_r * 6.0 - 15.0) + 10.0)
			var edge := pow(absf(nv.x), 1.6) * (0.35 + 0.65 * smoothstep(-0.2, 0.8, nv.y))
			var lum := 0.971 + 0.16 * hl - 0.345 * inf - 0.030 * edge * inf - 0.018 * edge - 0.02 * pow(maxf(nv.z, 0.0), 2.0)
			lum = clampf(lum + 0.002 * sin(nv.x * 31.0 + nv.y * 71.0 + nv.z * 19.0), 0.26, 0.995)
			var rosy := (1.0 - 0.7 * hl) * (0.028 * edge * (0.7 + 0.6 * dose_v) + 0.18 * 0.028 * inf * (0.7 + 0.6 * dose_v))
			var col := Color(minf(lum * (1.0 + rosy), 0.995),
				lum * (1.0 - 0.45 * rosy), lum * (1.0 - 0.75 * rosy),
				1.0 - 0.16 * edge - 0.12 * neck)
			row.append([pos, nrm, col])
		grid.append(row)
	for ri in rings:
		for si in segs:
			var a: Array = grid[ri][si]; var b: Array = grid[ri][si + 1]
			var c: Array = grid[ri + 1][si]; var d: Array = grid[ri + 1][si + 1]
			for v in [a, b, c, b, d, c]:
				st.set_normal(v[1])
				st.set_color(v[2])
				st.add_vertex(v[0])
	_bead_mesh_v22_cache = st.commit()
	return _bead_mesh_v22_cache

func _bead_mesh_v23() -> ArrayMesh:
	# Conta v23 CHAPADA/amplected: forma teardrop v22 EXATA;
	# lum autorada em faixa final: BASE 0.972 + HL 0.018 pow1.1
	# (sem clamp/kink), sombra 0.18 SO na zona do polo
	# smoothstep(0,35,1,inf) = uma banda larga suave (volume),
	# resto massa branca uniforme tipo V30; edge/rosy/alfa v22.
	if _bead_mesh_v23_cache != null:
		return _bead_mesh_v23_cache
	var segs := 96
	var rings := 80
	var hl_dir := Vector3(-0.34, -0.52, -0.78).normalized()
	var dose_v := _dose14()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid: Array = []
	for ri in rings + 1:
		var phi := PI * float(ri) / float(rings)
		var row: Array = []
		for si in segs + 1:
			var th := TAU * float(si) / float(segs)
			var nv := Vector3(sin(phi) * cos(th), cos(phi), sin(phi) * sin(th))
			var neck := 1.0 - smoothstep(-0.92, -0.05, nv.y)
			var bulge := smoothstep(0.0, 0.72, nv.y) * (1.0 - smoothstep(0.72, 1.0, nv.y))
			var xz := (1.0 - 0.60 * pow(neck, 1.35)) * (1.0 + 0.02 * bulge)
			var yy := nv.y * 1.22 + 0.22 * smoothstep(0.15, 1.0, nv.y) - 0.46 * pow(neck, 1.6)
			var pos := Vector3(nv.x * xz, yy, nv.z * xz)
			var nrm := Vector3(nv.x, nv.y * 0.82 - 0.18 * neck, nv.z).normalized()
			var hl := pow(maxf(nv.dot(hl_dir), 0.0), 1.1)
			var inf_r := clampf((nv.y + 0.65) / 1.70, 0.0, 1.0)
			var inf := inf_r * inf_r * inf_r * (inf_r * (inf_r * 6.0 - 15.0) + 10.0)
			var pole := smoothstep(0.35, 1.0, inf)
			var edge := pow(absf(nv.x), 1.6) * (0.35 + 0.65 * smoothstep(-0.2, 0.8, nv.y))
			var lum := 0.972 + 0.018 * hl - 0.18 * pole - 0.020 * edge * pole - 0.012 * edge - 0.015 * pow(maxf(nv.z, 0.0), 2.0)
			lum = clampf(lum + 0.0015 * sin(nv.x * 31.0 + nv.y * 71.0 + nv.z * 19.0), 0.26, 0.995)
			var rosy := (1.0 - 0.7 * hl) * (0.028 * edge * (0.7 + 0.6 * dose_v) + 0.18 * 0.028 * inf * (0.7 + 0.6 * dose_v))
			var col := Color(minf(lum * (1.0 + rosy), 0.995),
				lum * (1.0 - 0.45 * rosy), lum * (1.0 - 0.75 * rosy),
				1.0 - 0.16 * edge - 0.12 * neck)
			row.append([pos, nrm, col])
		grid.append(row)
	for ri in rings:
		for si in segs:
			var a: Array = grid[ri][si]; var b: Array = grid[ri][si + 1]
			var c: Array = grid[ri + 1][si]; var d: Array = grid[ri + 1][si + 1]
			for v in [a, b, c, b, d, c]:
				st.set_normal(v[1])
				st.set_color(v[2])
				st.add_vertex(v[0])
	_bead_mesh_v23_cache = st.commit()
	return _bead_mesh_v23_cache

func _bead_mat_v10() -> StandardMaterial3D:
	# Conta translucida: sem vertex color na esfera, o material v9
	# (specular+clearcoat+rim) estourava a conta inteira p/ branco.
	var a10 := _mode in ["v10a", "v11a"]
	var b10 := _mode in ["v10b", "v11b"]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.79, 0.80, 0.82, 0.90) if a10 else (Color(0.89, 0.895, 0.905, 0.74) if b10 else Color(0.905, 0.91, 0.925, 0.89) if _mode == "v12" else (Color(0.915, 0.92, 0.935, 0.89) if _mode == "v12a" else (Color(0.925, 0.93, 0.945, 0.90) if _mode == "v12b" else (Color(0.93, 0.935, 0.95, 0.90) if _mode in ["v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (Color(0.90, 0.905, 0.92, 0.88) if _mode == "v11" else Color(0.85, 0.855, 0.87, 0.85))))))
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP if _mode in ["v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else BaseMaterial3D.DIFFUSE_TOON
	m.roughness = 0.54 if a10 else (0.42 if b10 else (0.46 if _mode == "v12" else (0.48 if _mode == "v12a" else (0.38 if _mode == "v12b" else (0.48 if _mode in ["v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else 0.48)))))
	m.metallic = 0.0
	m.metallic_specular = 0.24 if a10 else (0.36 if b10 else (0.29 if _mode == "v12" else (0.28 if _mode == "v12a" else (0.33 if _mode == "v12b" else (0.24 if _mode in ["v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else 0.30)))))
	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	m.clearcoat_enabled = true
	m.clearcoat = 0.17 if _mode in ["v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (0.24 if _mode in ["v12", "v12a", "v12b"] else 0.32)
	m.clearcoat_roughness = 0.44 if _mode in ["v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (0.34 if _mode in ["v12", "v12a", "v12b"] else 0.26)
	m.rim_enabled = true
	m.rim = 0.08 if _mode in ["v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (0.12 if _mode in ["v12", "v12a", "v12b"] else 0.08)
	m.rim_tint = 0.10
	m.backlight_enabled = true
	m.backlight = Color(0.04, 0.045, 0.055, 1.0)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.render_priority = 10
	if _mode in ["v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		var dose_b := _dose14()
		m.albedo_color = Color(0.94, 0.925 - 0.015 * dose_b, 0.93 - 0.03 * dose_b, 0.90 - 0.03 * dose_b)
		m.backlight = Color(0.09 + 0.06 * dose_b, 0.055 + 0.03 * dose_b, 0.05 + 0.02 * dose_b, 1.0)
		m.roughness = 0.52
		m.metallic_specular = 0.20
		m.clearcoat = 0.14
		m.clearcoat_roughness = 0.42
		m.rim = 0.10
		m.rim_tint = 0.30
	if _mode in ["v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		var dose_b15 := _dose14()
		m.albedo_color = Color(0.945, 0.95 - 0.006 * dose_b15, 0.96 - 0.010 * dose_b15, 0.93)
		m.backlight = Color(0.055 + 0.02 * dose_b15, 0.05 + 0.01 * dose_b15, 0.055 + 0.008 * dose_b15, 1.0)
		m.roughness = 0.46
		m.metallic_specular = 0.26
		m.clearcoat = 0.18
		m.clearcoat_roughness = 0.40
		m.rim = 0.08
		m.rim_tint = 0.15
	if _mode in ["v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		var dose_b16 := _dose14()
		m.albedo_color = Color(0.94, 0.945 - 0.006 * dose_b16, 0.955 - 0.010 * dose_b16, 0.92)
		m.roughness = 0.54
		m.metallic_specular = 0.22
		m.clearcoat = 0.14
		m.rim = 0.06
	if _mode in ["v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		var dose_b17 := _dose14()
		m.albedo_color = Color(0.95, 0.938 - 0.006 * dose_b17, 0.945 - 0.010 * dose_b17, 0.91)
		m.backlight = Color(0.085 + 0.03 * dose_b17, 0.065 + 0.02 * dose_b17, 0.075 + 0.015 * dose_b17, 1.0)
		m.roughness = 0.56
		m.metallic_specular = 0.20
		m.clearcoat = 0.10
		m.clearcoat_roughness = 0.50
		m.rim = 0.06
		m.rim_tint = 0.35
	if _mode in ["v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		# v18 volume da conta: vertex color carrega highlight/
		# sombra/borda; specular+clearcoat focados (blob local),
		# rim fica 0,06 (maior estourou banding na calib v17).
		var dose_b18 := _dose14()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.albedo_color = Color(0.98, 0.98 - 0.008 - 0.006 * dose_b18, 0.98 - 0.006 - 0.010 * dose_b18, 0.92)
		m.backlight = Color(0.10 + 0.03 * dose_b18, 0.065 + 0.02 * dose_b18, 0.070 + 0.015 * dose_b18, 1.0)
		m.roughness = 0.41
		m.metallic_specular = 0.31
		m.clearcoat = 0.19
		m.clearcoat_roughness = 0.30
		m.rim = 0.06
		m.rim_tint = 0.55
	if _mode in ["v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		# v19: sombra translucida equilibrada - backlight neutro
		# (menos rosa que v18), specular/clearcoat focados iguais,
		# albedo 0.978 (branco conta alvo 3-4 sem estourar).
		var dose_b19 := _dose14()
		m.albedo_color = Color(0.978, 0.978 - 0.006 - 0.005 * dose_b19, 0.978 - 0.004 - 0.008 * dose_b19, 0.92)
		m.backlight = Color(0.085 + 0.022 * dose_b19, 0.072 + 0.016 * dose_b19, 0.076 + 0.013 * dose_b19, 1.0)
		m.roughness = 0.43
		m.metallic_specular = 0.30
		m.clearcoat = 0.18
		m.clearcoat_roughness = 0.32
		m.rim = 0.06
		m.rim_tint = 0.40
	if _mode in ["v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		# v20: backlight reduzido (lavava a sombra do bojo),
		# albedo 0.98, specular/clearcoat focados, rim menor.
		var dose_b20 := _dose14()
		m.albedo_color = Color(0.98, 0.98 - 0.006 - 0.005 * dose_b20, 0.98 - 0.004 - 0.008 * dose_b20, 0.92)
		m.backlight = Color(0.062 + 0.016 * dose_b20, 0.054 + 0.012 * dose_b20, 0.058 + 0.010 * dose_b20, 1.0)
		m.roughness = 0.45
		m.metallic_specular = 0.29
		m.clearcoat = 0.16
		m.clearcoat_roughness = 0.34
		m.rim = 0.05
		m.rim_tint = 0.30
	if _mode in ["v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		# v21: massa opaca fosca (menos vidro): alfa 0,985,
		# backlight/rim/clearcoat minimos, cull_back sem a
		# camada de tras, albedo 0.98 compensa a opacidade.
		var dose_b21 := _dose14()
		m.albedo_color = Color(0.98, 0.98 - 0.006 - 0.005 * dose_b21, 0.98 - 0.004 - 0.008 * dose_b21, 0.985)
		m.backlight = Color(0.026 + 0.008 * dose_b21, 0.023 + 0.006 * dose_b21, 0.025 + 0.005 * dose_b21, 1.0)
		m.roughness = 0.54
		m.metallic_specular = 0.22
		m.clearcoat = 0.08
		m.clearcoat_roughness = 0.50
		m.rim = 0.03
		m.rim_tint = 0.25
		m.cull_mode = BaseMaterial3D.CULL_BACK
	if _mode in ["v22", "v22a", "v23", "v23a", "v24", "v24a"]:
		# v22 conta: mais fosca (blob especular nao degraua),
		# albedo 0,985/alfa 0,99 (menos cinza, opaco v21+).
		var dose_b22 := _dose14()
		m.albedo_color = Color(0.985, 0.985 - 0.005 - 0.004 * dose_b22, 0.985 - 0.003 - 0.006 * dose_b22, 0.99)
		m.backlight = Color(0.022 + 0.006 * dose_b22, 0.020 + 0.005 * dose_b22, 0.021 + 0.004 * dose_b22, 1.0)
		m.roughness = 0.62
		m.metallic_specular = 0.15
		m.clearcoat = 0.04
		m.clearcoat_roughness = 0.55
		m.rim = 0.02
		m.rim_tint = 0.20
		m.cull_mode = BaseMaterial3D.CULL_BACK
	if _mode in ["v23", "v23a", "v24", "v24a"]:
		# v23 conta chapada: albedo 0,99/alfa 0,99, fosca; se
		# UNSHADED, lum autorada e a massa final (sem cinza PBR).
		var dose_b23 := _dose14()
		m.albedo_color = Color(0.99, 0.99 - 0.005 - 0.004 * dose_b23, 0.99 - 0.003 - 0.006 * dose_b23, 0.99)
		m.backlight = Color(0.018 + 0.005 * dose_b23, 0.016 + 0.004 * dose_b23, 0.017 + 0.003 * dose_b23, 1.0)
		m.roughness = 0.66
		m.metallic_specular = 0.12
		m.clearcoat = 0.03
		m.clearcoat_roughness = 0.60
		m.rim = 0.015
		m.rim_tint = 0.18
		m.cull_mode = BaseMaterial3D.CULL_BACK
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if _mode in ["v24", "v24a"] and not _oral_mode:
		# v24 conta do cum/tronco: albedo x0.955 sobre
		# o 0,99 da v23 (streaks recuam); conta oral intocada.
		var dose_b24 := _dose14()
		m.albedo_color = Color(0.99 * 0.955, (0.99 - 0.005 - 0.004 * dose_b24) * 0.955, (0.99 - 0.003 - 0.006 * dose_b24) * 0.955, 0.99)
	return m

## Cap v10: silhueta recortada (labio/queixo), nao oval-barba.
## Perfil mais estreito/curto que v9 (w max 0,066 vs 0,084; y
## -0,052..0,074 vs -0,070..0,090), espessura variavel (lados e
## borda inferior finos), 3 linguas de escorrimento na borda de
## baixo com fade de alfa na ponta, recorte eliptico do labio,
## canal da peca mantido (segue eixo/depth como v9).
func _cap_mesh_build_v10(chan_d: Vector2, chan_c: Vector2) -> ArrayMesh:
	var prof := [
		[-0.052, 0.003, 0.003, 0.058],
		[-0.044, 0.020, 0.013, 0.062],
		[-0.030, 0.042, 0.021, 0.067],
		[-0.014, 0.062, 0.031, 0.076],
		[0.002, 0.070, 0.034, 0.078],
		[0.020, 0.071, 0.034, 0.077],
		[0.038, 0.066, 0.031, 0.074],
		[0.054, 0.052, 0.023, 0.065],
		[0.066, 0.036, 0.017, 0.060],
		[0.074, 0.004, 0.004, 0.054],
	]
	var rings := 96 if _mode in ["v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (64 if _mode in ["v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a"] else (56 if _mode in ["v12", "v12a", "v12b"] else 48))
	var segs := 108 if _mode in ["v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (72 if _mode in ["v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a"] else (64 if _mode in ["v12", "v12a", "v12b"] else 56))
	var a10 := _mode in ["v10a", "v11a"]
	var b10 := _mode in ["v10b", "v11b"]
	var v11 := _mode in ["v11", "v11a", "v11b", "v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]
	var v12 := _mode in ["v12", "v12a", "v12b", "v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]
	var v13 := _mode in ["v13", "v13a", "v14", "v14a", "v15", "v15a", "v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]
	var tongues := [[-0.038, 0.011, 0.020], [-0.004, 0.014, 0.027], [0.034, 0.010, 0.016]]
	if v12:
		# cap v12 mais cheio rumo ao V30 (v11 fino, bege 5,28%):
		# v12 meio largura x1,14/prof x1,32; v12a so LARGURA x1,20
		# (prof=v11); v12b so PROFUNDIDADE x1,45 (largura=v11).
		# Espessura->alfa: grosso opaco/branco, fino translucido.
		var kw := 1.085 if v13 else (1.14 if _mode == "v12" else (1.20 if _mode == "v12a" else 1.085))
		var kd := (1.60 if _mode == "v13" else 1.75) if v13 else (1.32 if _mode == "v12" else (1.18 if _mode == "v12a" else 1.45))
		for pi2 in prof.size():
			prof[pi2][1] = float(prof[pi2][1]) * kw
			prof[pi2][2] = float(prof[pi2][2]) * kd
		for tg2 in tongues:
			tg2[2] = float(tg2[2]) * (0.62 if v13 else 0.70)
	elif v11:
		# cap intermediario v9<->v10: mais massa que v10 (bege down),
		# sem voltar a oval-barba da v9; linguas mais curtas
		for pi2 in prof.size():
			prof[pi2][1] = float(prof[pi2][1]) * (1.11 if a10 else 1.085)
			prof[pi2][2] = float(prof[pi2][2]) * 1.18
		for tg2 in tongues:
			tg2[2] = float(tg2[2]) * 0.8
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid: Array = []
	for ri in rings:
		var t := float(ri) / float(rings - 1)
		var y := lerpf(-0.052, 0.074, t)
		var w := 0.003; var d := 0.003; var cz := 0.058
		for pi in prof.size() - 1:
			var a: Array = prof[pi]; var b: Array = prof[pi + 1]
			if y >= float(a[0]) and y <= float(b[0]):
				var f := (y - float(a[0])) / maxf(float(b[0]) - float(a[0]), 1e-6)
				f = f * f * (3.0 - 2.0 * f)
				w = lerpf(float(a[1]), float(b[1]), f)
				d = lerpf(float(a[2]), float(b[2]), f)
				cz = lerpf(float(a[3]), float(b[3]), f)
				break
		var row: Array = []
		for si in segs:
			var ang := TAU * float(si) / float(segs)
			var lobe := 1.0 + 0.07 * sin(ang * 3.0 + y * 46.0) + 0.045 * sin(ang * 5.0 - y * 31.0) + 0.03 * sin(ang * 2.0 + 1.3)
			var x := cos(ang) * w * lobe + 0.003 * sin(y * 34.0)
			var front := clampf(sin(ang) * 0.5 + 0.5, 0.0, 1.0)
			# espessura variavel: lados finos, frente cheia so no centro
			var thick := 1.0 - 0.38 * pow(absf(cos(ang)), 2.0) - 0.22 * clampf((-y - 0.01) / 0.04, 0.0, 1.0)
			var z := cz + sin(ang) * d * lobe * thick
			# linguas de escorrimento na borda inferior (frente)
			var tongue := 0.0
			for tg in tongues:
				tongue += float(tg[2]) * exp(-pow((x - float(tg[0])) / float(tg[1]), 2.0))
			var yv := y - tongue * clampf((-y + 0.004) / 0.042, 0.0, 1.0) * front
			var rel := Vector2(x, yv) - chan_c
			var along := rel.dot(chan_d)
			var perp := absf(rel.x * chan_d.y - rel.y * chan_d.x)
			var along_f := smoothstep(-0.115, -0.070, along) * (1.0 - smoothstep(0.085, 0.125, along))
			var chan := (1.0 - smoothstep(0.009, 0.020, perp)) * along_f
			var ridge := exp(-pow((perp - 0.023) / 0.006, 2.0)) * along_f
			z -= 0.022 * chan * front
			z += 0.006 * ridge * front
			var alpha := lerpf(0.84 if b10 else (0.92 if _dose14() > 0.0 else (0.95 if v13 else 0.92)), 0.98, front)
			alpha *= 1.0 - 0.97 * chan
			# recorte do labio: elipse da boca abre (peca/labio leem)
			var ell := sqrt(pow(x / 0.034, 2.0) + pow((yv - 0.014) / 0.023, 2.0))
			alpha *= lerpf(0.86 if _dose14() > 0.0 else (0.88 if v13 else (0.80 if v12 else (0.72 if v11 else 0.55))), 1.0, smoothstep(0.40, 1.25, ell) if _dose14() > 0.0 else smoothstep(0.55, 1.10, ell))
			# fade borda inferior/laterais: silhueta funde, sem degrau
			alpha *= lerpf(0.40 if _dose14() > 0.0 else (0.46 if v13 else (0.38 if v12 else (0.30 if v11 else 0.18))), 1.0, smoothstep(-0.088, -0.028, yv) if _dose14() > 0.0 else smoothstep(-0.078, -0.038, yv))
			alpha *= 1.0 - (0.30 if _dose14() > 0.0 else 0.38) * pow(absf(cos(ang)), 2.2 if _dose14() > 0.0 else 3.0)
			var shade := clampf(front * 0.75 + clampf((yv + 0.02) / 0.09, 0.0, 1.0) * 0.45, 0.0, 1.0)
			var lo := 0.60 if a10 else (0.76 if b10 else (0.72 if v12 else 0.70))
			var hi := 0.97 if a10 else (0.96 if b10 else (0.98 if v12 else 0.965))
			var lum := lerpf(lo, hi, smoothstep(0.0, 1.0, shade) if v11 else pow(shade, 1.35))
			if _mode in ["v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"]:
				# v21 cap: lo/hi comprimidos + smootherstep
				# (sombra larga no baixo/borda, nucleo sem
				# estourar branco chapado na boca).
				var sh21 := clampf(shade, 0.0, 1.0)
				lum = lerpf(0.64, 0.945, sh21 * sh21 * sh21 * (sh21 * (sh21 * 6.0 - 15.0) + 10.0))
			if v11:
				lum += (0.001 if _mode in ["v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (0.002 if v13 else (0.004 if v12 else 0.006))) * sin(float(si) * 12.9898 + float(ri) * 7.233)
			lum = lerpf(lum, 0.965 if _mode in ["v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (0.99 if v12 else 0.97), ridge * front * 0.80)
			lum *= 1.0 - 0.18 * chan
			var col := Color(lum * 0.985, lum * 0.995, lum * 1.02, alpha)
			var dose14 := _dose14()
			if dose14 > 0.0:
				# caminho optico: frente x espessura x profundidade
				var path14 := front * thick * (0.35 + 0.65 * clampf(d / 0.060, 0.0, 1.0))
				var thin14 := 1.0 - smoothstep(0.08, 0.62, path14)
				thin14 = maxf(thin14, (1.0 - smoothstep(0.40, 1.25, ell)) * 0.70)
				thin14 *= 1.0 - 0.80 * ridge * front
				alpha *= 1.0 - (0.07 if _mode in ["v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (0.13 if _mode in ["v15", "v15a"] else 0.16)) * dose14 * thin14
				col = Color(minf(lum * (0.985 + 0.05 * dose14 * thin14), 0.99),
					lum * (0.995 - (0.015 if _mode in ["v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (0.045 if _mode in ["v15", "v15a"] else 0.06)) * dose14 * thin14),
					lum * (1.02 - (0.04 if _mode in ["v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a", "v20", "v20a", "v21", "v21a", "v22", "v22a", "v23", "v23a", "v24", "v24a"] else (0.16 if _mode in ["v15", "v15a"] else 0.21)) * dose14 * thin14), alpha)
			row.append([Vector3(x, yv, z), col])
		grid.append(row)
	for ri in rings - 1:
		for si in segs:
			var sj := (si + 1) % segs
			var a: Array = grid[ri][si]; var b: Array = grid[ri][sj]
			var c: Array = grid[ri + 1][si]; var e: Array = grid[ri + 1][sj]
			st.set_color(a[1]); st.add_vertex(a[0])
			st.set_color(c[1]); st.add_vertex(c[0])
			st.set_color(b[1]); st.add_vertex(b[0])
			st.set_color(b[1]); st.add_vertex(b[0])
			st.set_color(c[1]); st.add_vertex(c[0])
			st.set_color(e[1]); st.add_vertex(e[0])
	st.index()
	st.generate_normals()
	return st.commit()

func _update_oral_v10(frame: float, time: float) -> void:
	var amt := 0.0
	if _pose.has_method("fluid_amount"):
		amt = clampf(float(_pose.fluid_amount(frame)), 0.0, 1.0)
	var mouth := _mouth_global()
	var right := Vector3.RIGHT
	var fwd := Vector3(0.58, -0.05, -0.81).normalized()
	if _skeleton != null:
		var idx := _skeleton.find_bone("DEF-jaw")
		if idx >= 0:
			var gt: Transform3D = _skeleton.global_transform * _skeleton.get_bone_global_pose(idx)
			right = gt.basis.x.normalized()
			fwd = (-0.74 * gt.basis.z.normalized() + 0.53 * gt.basis.y.normalized()).normalized()
	var up := fwd.cross(right).normalized()
	if up.y < 0.0:
		up = -up
	right = up.cross(fwd).normalized()
	var face_basis := Basis(right, up, fwd)
	_leak_anchor = mouth - up * 0.04 + fwd * 0.06
	var chan_d := Vector2(0.72, -0.69).normalized()
	var depth := 0.0
	var parent := get_parent()
	if parent != null and parent.has_method("piece_axis"):
		var axis: Vector3 = parent.piece_axis()
		if axis.length() > 0.1:
			var proj := Vector2(axis.dot(right), axis.dot(up))
			if proj.length() > 0.15:
				chan_d = proj.normalized()
		if parent.has_method("piece_depth"):
			depth = float(parent.piece_depth())
	_piece_depth_v9 = depth
	var chan_c := Vector2(0.0, 0.012) + chan_d * clampf(depth, -0.06, 0.06) * 0.55
	chan_c.y -= (amt - 0.5) * 0.010
	_chan_dir_v9 = chan_d
	_chan_ctr_v9 = chan_c
	var key := "%s|%.2f|%.2f|%.2f|%.2f" % [_mode, chan_d.x, chan_d.y, chan_c.x, chan_c.y]
	if _cap_mesh_v6 == null or key != _cap_key_v9:
		_cap_key_v9 = key
		_cap_mesh_v6 = _cap_mesh_build_v10(chan_d, chan_c)
		print("[FluidRenderer] canal dir=", chan_d, " ctr=", chan_c, " depth=", depth)
	for i in _deposit_blobs.size():
		var mi: MeshInstance3D = _deposit_blobs[i]
		mi.visible = amt > 0.02 and i == 0
		if mi.visible:
			mi.mesh = _cap_mesh_v6
			mi.material_override = _cap_mat_v8()
			var g := 0.35 + 0.65 * amt
			mi.transform = Transform3D(face_basis, mouth)
			mi.scale = Vector3(g, g, 1.0)
	var leak_t := maxf(0.0, time - _waves_end_time)
	if amt > 0.5:
		leak_t = maxf(leak_t, (amt - 0.5) * 2.4)
	_update_leak_oral_v7(leak_t, mouth, right, up, fwd)
