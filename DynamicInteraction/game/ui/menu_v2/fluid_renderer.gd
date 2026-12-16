extends Node3D
## Menu V2 — fluido renderizado (cum / gozar dentro).
##
## Reconstrói o fluido desenhado pelo amplected (Grease Pencil `cum.001`,
## `hibana_cum.blend` / `hibana_blow.blend`) a partir dos traços bakados
## (`fluid_<pose>.json`): cada parte do evento é um ou mais loops fechados
## (o traço do artista volta para perto do início) e o preenchimento
## branco é o INTERIOR do loop — é isso que faz o depósito/poça, não uma
## fita fina. O material do traço é `Black.004`: fill branco (1,1,1,1)
## opaco, stroke escondido.
##
## Gramática (V30-C10, D-N9 — decisão do dono 2026-12-09): UM ÚNICO
## EVENTO CRESCENTE por ato, não três ondas. As camadas do GP são partes
## de um só evento: o depósito cresce continuamente do início ao fim do
## evento (filete → fio contínuo → gotejamento por gravidade), sem jato
## aéreo e sem pulso da peça, e persiste como estado. No `cum` as três
## camadas foram re-temporizadas para ladrilhar [f779, f839] sem vãos
## (antes: três ondas com pausa de 4 frames entre a 1ª e a 2ª); no `blow`
## as quatro camadas já se sobrepõem continuamente em [f722, f775] e os
## tempos desenhados foram mantidos. A forma é o desenho da fonte — só a
## gramática mudou.
##
## Depois do evento, o gozar dentro vaza/escorre por gravidade (filete +
## gotejamento + poça), com as taxas da pose (`inside_*_leak_rate`,
## `inside_*_drip_rate`, `pool_grow_rate`).
##
## O fluido é estado, não osso: o palco chama `update_fluid(frame, time)`
## em `_drive_motion` (o corpo da `cum` está congelado no source; o `blow`
## congela em f694 e só o fluido anima depois).

const FLUID_DATA_PATH_FMT := "res://ui/menu_v2/fluid_%s.json"
const FLOOR_Y := 0.02
const GRAVITY := 9.8
const STREAK_RADIUS := 0.004
const DRIP_MAX_RADIUS := 0.008
const POOL_MAX_RADIUS := 0.12
## Rebuild das malhas dos loops só quando o frame muda pelo menos isto
## (o loop é interpolado continuamente, mas 0,25 frame já é invisível).
const FRAME_QUANTUM := 0.25

var _pose: RefCounted = null
var _skeleton: Skeleton3D = null
var _event: Dictionary = {}
var _loops: Array = [] # {part, frames, points, mesh, last_key}
var _flat_mat: StandardMaterial3D = null
var _vol_mat: StandardMaterial3D = null
var _streak: MeshInstance3D = null
var _drip: MeshInstance3D = null
var _pool: MeshInstance3D = null
var _leak_anchor := Vector3.ZERO
var _event_end_frame := 0.0
var _event_end_time := 0.0
var _fps := 24.0
var _focus_start := 740.0
var _leak_rate := 0.12
var _drip_rate := 0.08
var _pool_rate := 0.10
var _zone := "vaginal"
var _widen := 1.0
var _ready := false


## Liga o fluido à pose. Falso quando a pose não tem fluido ou não há
## dados bakados — o palco ignora o fluido nesse caso.
func setup(pose: RefCounted, skeleton: Skeleton3D, pose_id: String) -> bool:
	_pose = pose
	_skeleton = skeleton
	if not _pose.has_method("fluid_event"):
		return false
	_event = _pose.fluid_event()
	if _event.is_empty():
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
	# Fim do evento (última parte).
	_event_end_frame = float(_event.get("end", 0.0))
	_event_end_time = (_event_end_frame - _focus_start) / _fps
	# Dados bakados (loops resampleados, em coordenadas Godot).
	# blow_grossa reusa o fluido bakado da blow (mesmo evento/ancora).
	var data_pose_id := "blow" if pose_id == "blow_grossa" else pose_id
	var path: String = FLUID_DATA_PATH_FMT % data_pose_id
	if not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	if not data.has("event"):
		return false
	var baked: Array = (data["event"] as Dictionary).get("parts", [])
	# Materiais: depósito = branco plano (o fill do GP é sem luz);
	# filete/gota/poça = branco com um pouco de sombra (volume).
	# O depósito é frente-e-verso: o traço do Grease Pencil é
	# desenhado dos dois lados no Blender, e a normal do loop
	# (Newell) aponta para dentro/para baixo no `cum` — com culling
	# o depósito era invisível de todas as câmaras do palco.
	_flat_mat = StandardMaterial3D.new()
	_flat_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flat_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	_flat_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	# Alargamento do deposito por pose (cum: filetes liam fio fino
	# contra os filetes grossos da referencia; blow nao define = 1).
	if _pose.has_method("fluid_widen"):
		_widen = clampf(float(_pose.fluid_widen()), 1.0, 1.6)
	var gloss := 0.35
	if _pose.has_method("fluid_gloss"):
		gloss = float(_pose.fluid_gloss())
	_vol_mat = StandardMaterial3D.new()
	_vol_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	_vol_mat.roughness = clampf(1.0 - gloss, 0.0, 1.0)
	# Uma malha por loop (o evento do `cum` tem 4 loops; o do `blow`, 4).
	_loops.clear()
	for pi in baked.size():
		var bp: Dictionary = baked[pi]
		for li in (bp.get("loops", []) as Array).size():
			var loop: Dictionary = (bp["loops"] as Array)[li]
			var mesh_instance := MeshInstance3D.new()
			mesh_instance.material_override = _flat_mat
			mesh_instance.visible = false
			mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mesh_instance)
			_loops.append({
				"part": pi, "frames": loop.get("frames", []),
				"points": loop.get("points", []),
				"mesh": mesh_instance, "last_key": -1.0,
			})
	if _loops.is_empty():
		return false
	# Âncora do depósito: os pontos assados estão no mundo do `.blend`;
	# o palco põe a personagem noutro lugar (o rest do GLB ≠ o rest
	# do Blender). A pose dá o ponto de referência no `.blend`
	# (`fluid_anchor_blend`, coords Godot) e os ossos do palco cujo
	# ponto médio é o mesmo ponto anatómico (`fluid_anchor_bones`).
	# A translação T = palco − .blend é aplicada a todos os pontos
	# do depósito (o fluido cai por gravidade, por isso a orientação
	# é vertical no mundo nos dois quadros — só a translação muda).
	# `cum`: âncora = centro do quadril (média das coxas);
	# `blow`: âncora = boca (DEF-jaw, que só roda, não translada).
	var anchor: Vector3 = _fluid_anchor()
	# Algumas poses foram desenhadas com a personagem virada para o
	# lado oposto ao do palco (o `blow`: `.blend` de frente para +Z,
	# palco de frente para −Z). Nesse caso a pose pede o giro de
	# 180° em Y ao redor da âncora antes de transladar (fluid_flip_y)
	# — sem ele o depósito cai espelhado frente-trás (no `blow`, 191 mm
	# atrás da boca, sobre o peito). A translação sozinha não resolve.
	var flip := false
	if _pose.has_method("fluid_flip_y"):
		flip = bool(_pose.fluid_flip_y())
	if anchor != Vector3.INF:
		var blend_anchor: Vector3 = _pose.fluid_anchor_blend()
		var offset: Vector3 = anchor - blend_anchor
		for lp in _loops:
			var pts: Array = lp["points"]
			# "points" é array de keyframes; cada keyframe é array de
			# pontos [x, y, z]. O resto do renderer lê-nos assim.
			for ki in pts.size():
				var kf: Array = pts[ki]
				for pi in kf.size():
					var p: Array = kf[pi]
					var v := Vector3(float(p[0]), float(p[1]), float(p[2]))
					if flip:
						v = Vector3(2.0 * blend_anchor.x - v.x, v.y, 2.0 * blend_anchor.z - v.z)
					v += offset
					kf[pi] = [v.x, v.y, v.z]
	# Deslocamento fino da pose (fluid_offset): pousa o deposito
	# sobre ela quando a ancora anatomica nao basta (cum, frente 8).
	if _pose.has_method("fluid_offset"):
		var foff: Vector3 = _pose.fluid_offset()
		if foff != Vector3.ZERO:
			for lp in _loops:
				for kf in lp["points"]:
					for pi in kf.size():
						var p: Array = kf[pi]
						kf[pi] = [float(p[0]) + foff.x, float(p[1]) + foff.y,
							float(p[2]) + foff.z]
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
	_ready = true
	return true


## Ponto de referência no palco: ponto médio global dos ossos
## `fluid_anchor_bones()` da pose (mundo do palco). Vector3.INF
## quando a pose não define âncora — nesse caso o depósito fica
## nas coords assadas (sem translação).
func _fluid_anchor() -> Vector3:
	if _pose == null or not _pose.has_method("fluid_anchor_bones"):
		return Vector3.INF
	var bones: Array = _pose.fluid_anchor_bones()
	if bones.is_empty() or _skeleton == null:
		return Vector3.INF
	var sum := Vector3.ZERO
	var n := 0
	for bname in bones:
		var idx := _skeleton.find_bone(String(bname))
		if idx < 0:
			continue
		sum += (_skeleton.global_transform * _skeleton.get_bone_global_pose(idx)).origin
		n += 1
	if n == 0:
		return Vector3.INF
	return sum / float(n)


## Ponto mais baixo do depósito quando o evento está cheio.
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
	if _widen > 1.001:
		var cen := Vector3.ZERO
		for p in points:
			cen += p
		cen /= float(points.size())
		var wide := PackedVector3Array()
		wide.resize(points.size())
		for i in points.size():
			wide[i] = cen + (points[i] - cen) * _widen
		points = wide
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
	# Base 2D: a projecao com MAIOR area do poligono (nao o eixo dominante
	# da normal). Um laco vertical fino (fita no peito: comprimento em Y,
	# largura em X, normal ~X) colapsa para uma linha na projecao (y,z)
	# do eixo dominante -- area zero, triangulacao vazia, e o fallback
	# (leque do centroide, dentro do corpo) fica quase todo ocluso.
	# A projecao de maior area ((x,y) para a fita) preserva a fita.
	# Os vertices continuam 3D; so a triangulacao usa a projecao.
	var best_ax := 0
	var best_area := -1.0
	for cand in 3:
		var a2 := 0.0
		for i in points.size():
			var pa: Vector3 = points[i]
			var pb: Vector3 = points[(i + 1) % points.size()]
			var ua := pa.y if cand == 0 else (pa.x if cand == 1 else pa.x)
			var va := pa.z if cand == 0 else (pa.z if cand == 1 else pa.y)
			var ub := pb.y if cand == 0 else (pb.x if cand == 1 else pb.x)
			var vb := pb.z if cand == 0 else (pb.z if cand == 1 else pb.y)
			a2 += ua * vb - ub * va
		if absf(a2) > best_area:
			best_area = absf(a2)
			best_ax = cand
	var ax := best_ax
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
## Inclui global_transform do esqueleto (o _fluid_anchor() já
## incluía; este estava sem — referenciais misturados).
func _bone_global(bone_name: String) -> Vector3:
	if _skeleton == null:
		return Vector3.ZERO
	var idx := _skeleton.find_bone(bone_name)
	if idx < 0:
		return Vector3.ZERO
	return (_skeleton.global_transform * _skeleton.get_bone_global_pose(idx)).origin


## Atualiza o fluido no frame/tempo do palco. Chamado em
## `_drive_motion` (o corpo da `cum` está congelado; só o fluido anima).
func update_fluid(frame: float, time: float) -> void:
	if not _ready:
		return
	# Evento: cada loop aparece no seu primeiro keyframe e segura cheio.
	for loop in _loops:
		var mesh: MeshInstance3D = loop["mesh"]
		var pts := _loop_at(loop, frame)
		if pts.size() < 3:
			mesh.visible = false
			continue
		mesh.visible = true
		var key := floorf(frame / FRAME_QUANTUM)
		if key != float(loop["last_key"]):
			loop["last_key"] = key
			var m := _loop_mesh(pts)
			if m != null:
				mesh.mesh = m
	# Gozar dentro: depois do evento, o fluido vaza/escorre.
	var leak_t := maxf(0.0, time - _event_end_time)
	_update_leak(leak_t)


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
