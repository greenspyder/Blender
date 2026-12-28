extends RefCounted
## Parede do canal vaginal por contato (Lucas 2026-12-17: fisica de
## contato, nao massa forcada; a peca nao encolhe, quem cede e o
## canal). Variantes estaticas no GLB medidas na sonda ride
## (alargar fundo/tabela por anel/uniforme 53 mm) PIORARAM os
## cruzamentos peca x parede (1071 -> 1150-1696 pares/fase): a peca
## nao esta coaxial (lateral 14-25 mm) e a parede larga encontra
## flanco/base. A parede abraçando a haste posada (expande onde
## aperta, recolhe onde sobra cone vazio) cortou para ~335/fase.
##
## Implementacao: a superficie canal.vaginal (1153 verts) e extraida
## para um MeshInstance3D proprio em coordenadas de mundo; a original
## fica invisivel. Cada frame os verts sao skinned na CPU, movidos
## radialmente em relacao ao segmento base->meio->ponta da peca ate
## o raio-alvo da tabela por profundidade, suavizados pelas arestas
## e a malha e reconstruida (2280 tris, barato).

## Raio-alvo da parede (m) por fracao s ao longo da peca
## (0 = base, 1 = ponta): haste ~34 mm de raio de contato, glande
## um pouco mais larga perto da ponta. Medido: haste real 22-31 mm
## de raio (secao eliptica), margem de contato por cima.
# Lucas 2026-12-17 (raio-X): a tabela antiga (31-40 mm) ficava
# DENTRO da peca (haste r~50 mm posada) — a parede nao esticava
# ao diametro dela. Tabela no diametro real + folga fina.
const RADIUS_TABLE := [[0.0, 0.038], [0.5, 0.044], [0.82, 0.048],
	[0.95, 0.054], [1.0, 0.050]]
const MAX_DISP := 0.060

var _mi: MeshInstance3D = null
var _verts := PackedVector3Array()
var _bones := PackedInt32Array()
var _weights := PackedFloat32Array()
var _per := 4
var _bind_bones: Array = []
var _bind_poses: Array = []
var _indices := PackedInt32Array()
var _uv := PackedVector2Array()
var _material: Material = null
var _edges_a := PackedInt32Array()
var _edges_b := PackedInt32Array()
var last_max_disp_mm := 0.0
var last_moved := 0


static func radius_target(s: float) -> float:
	var t := clampf(s, 0.0, 1.0)
	for i in range(RADIUS_TABLE.size() - 1):
		var a: Array = RADIUS_TABLE[i]
		var b: Array = RADIUS_TABLE[i + 1]
		if t <= float(b[0]):
			var k := (t - float(a[0])) / maxf(float(b[0]) - float(a[0]), 1e-6)
			return lerpf(float(a[1]), float(b[1]), k)
	return float(RADIUS_TABLE[RADIUS_TABLE.size() - 1][1])


## Coleta a superficie e cria a copia deformavel. Retorna false se a
## superficie nao existe (pose sem canal vaginal autorado).
func setup(model: Node3D, skeleton: Skeleton3D, parent: Node) -> bool:
	if _mi != null:
		return true
	if model == null or skeleton == null:
		return false
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or mi.skin == null:
			continue
		for surf in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(surf)
			if mat == null or String(mat.resource_name) != "canal.vaginal":
				continue
			var arr := mi.mesh.surface_get_arrays(surf)
			_verts = arr[Mesh.ARRAY_VERTEX]
			_bones = arr[Mesh.ARRAY_BONES]
			_weights = arr[Mesh.ARRAY_WEIGHTS]
			_indices = arr[Mesh.ARRAY_INDEX]
			_uv = arr[Mesh.ARRAY_TEX_UV]
			if _verts.is_empty() or _bones.is_empty() or _indices.is_empty():
				return false
			_per = _bones.size() / _verts.size()
			_material = mat
			for i in mi.skin.get_bind_count():
				_bind_bones.append(skeleton.find_bone(mi.skin.get_bind_name(i)))
				_bind_poses.append(mi.skin.get_bind_pose(i))
			_build_edges()
			# Original invisivel; a copia deformavel assume o desenho.
			var hide := StandardMaterial3D.new()
			hide.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			hide.albedo_color = Color(0, 0, 0, 0)
			hide.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
			hide.render_priority = -2
			mi.set_surface_override_material(surf, hide)
			# Copia do material: alpha segue o contato (update).
			# Sem peca alinhada a parede autorada vazava como tubo
			# mauve segmentado entre as coxas (amazon, lateral
			# 46-100 mm, forca 0) -- fundo so existe com contato.
			var wall_mat := (_material as StandardMaterial3D).duplicate() as StandardMaterial3D
			wall_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			# Cor por vertice: rgb mauve, alpha = fade pelo plano
			# da entrada (update). Albedo branco x cor do vertice.
			wall_mat.vertex_color_use_as_albedo = true
			wall_mat.albedo_color = Color(1.0, 1.0, 1.0, 0.0)
			wall_mat.roughness = 0.85
			_material = wall_mat
			_mi = MeshInstance3D.new()
			_mi.name = "CanalVaginalContato"
			parent.add_child(_mi)
			print("[CanalWall] superficie extraida: %d verts, %d tris" % [
				_verts.size(), _indices.size() / 3])
			return true
	return false


func _build_edges() -> void:
	var seen := {}
	for j in range(0, _indices.size(), 3):
		for e in [[_indices[j], _indices[j + 1]],
				[_indices[j + 1], _indices[j + 2]],
				[_indices[j + 2], _indices[j]]]:
			var key := "%d_%d" % [mini(e[0], e[1]), maxi(e[0], e[1])]
			if not seen.has(key):
				seen[key] = true
				_edges_a.append(e[0])
				_edges_b.append(e[1])


## Deforma a parede ao redor da peca posada. piece_pts = [base, meio,
## ponta] no mundo; strength 0..1 (fade pela profundidade inserida).
func update(skeleton: Skeleton3D, piece_pts: Array, strength: float,
		entry: Vector3 = Vector3.ZERO,
		canal_axis: Vector3 = Vector3.ZERO) -> void:
	if _mi == null or skeleton == null or piece_pts.size() < 3:
		return
	# Fundo/parede so com contato alinhado: fade pela mesma forca
	# que deforma a parede (profundidade + lateral). Retirada rasa
	# volta ao desenho da entrada (lineart), sem tubo solto.
	if _material is StandardMaterial3D:
		var a := clampf(strength * 1.6, 0.0, 1.0)
		(_material as StandardMaterial3D).albedo_color.a = a
	_mi.visible = strength > 0.02
	# Invisivel nao skinna nem reconstrói: opening/sem contato pagava
	# 1153 verts + rebuild por frame pra desenhar nada (proxy local
	# canal 0,30 ms/frame). Ao voltar o contato o proximo update
	# reconstrói na pose vigente. CANAL_WALL_SKIP=0 volta ao antigo.
	if strength <= 0.02 and OS.get_environment("CANAL_WALL_SKIP") != "0":
		last_max_disp_mm = 0.0
		last_moved = 0
		return
	var bone_xf: Array = []
	bone_xf.resize(_bind_bones.size())
	var pos := PackedVector3Array()
	pos.resize(_verts.size())
	for vi in _verts.size():
		var p := Vector3.ZERO
		var wsum := 0.0
		for k in _per:
			var w := _weights[vi * _per + k]
			if w <= 0.001:
				continue
			var bind_i: int = _bones[vi * _per + k]
			if bone_xf[bind_i] == null:
				var bi: int = _bind_bones[bind_i]
				bone_xf[bind_i] = (skeleton.global_transform
					* skeleton.get_bone_global_pose(bi)
					* _bind_poses[bind_i]) if bi >= 0 else Transform3D.IDENTITY
			p += (bone_xf[bind_i] * _verts[vi]) * w
			wsum += w
		pos[vi] = p / wsum if wsum > 0.0 else _verts[vi]
	last_max_disp_mm = 0.0
	last_moved = 0
	var s_arr := PackedFloat32Array()
	s_arr.resize(pos.size())
	var s_entry := -1.0
	if strength > 0.001:
		var seg_len: Array = []
		var total := 0.0
		for i in range(piece_pts.size() - 1):
			var l: float = (piece_pts[i + 1] as Vector3).distance_to(piece_pts[i])
			seg_len.append(l)
			total += l
		if total > 0.01:
			# s da entrada ao longo da peca: parede antes desse
			# plano esta fora da pelve (bloco rosa amazon frente,
			# sonda esconder CANAL_WALL=0 provou o dono) e some
			# por alpha; fundo inserido fica. CANAL_WALL_FADE=0 volta.
			if entry != Vector3.ZERO \
					and OS.get_environment("CANAL_WALL_FADE") != "0":
				var acc_e := 0.0
				var best_de := 1e9
				for i in range(piece_pts.size() - 1):
					var ae: Vector3 = piece_pts[i]
					var abe: Vector3 = (piece_pts[i + 1] as Vector3) - ae
					var te := clampf((entry - ae).dot(abe) \
						/ maxf(abe.length_squared(), 1e-9), 0.0, 1.0)
					var de := entry.distance_to(ae + abe * te)
					if de < best_de:
						best_de = de
						s_entry = (acc_e + te * seg_len[i]) / total
					acc_e += seg_len[i]
			for vi in pos.size():
				var best_d := 1e9
				var best_q := Vector3.ZERO
				var best_s := 0.0
				var acc := 0.0
				for i in range(piece_pts.size() - 1):
					var a: Vector3 = piece_pts[i]
					var ab: Vector3 = (piece_pts[i + 1] as Vector3) - a
					var l2 := ab.length_squared()
					var t := clampf((pos[vi] - a).dot(ab) / maxf(l2, 1e-9), 0.0, 1.0)
					var q := a + ab * t
					var d := pos[vi].distance_to(q)
					if d < best_d:
						best_d = d
						best_q = q
						best_s = (acc + t * seg_len[i]) / total
					acc += seg_len[i]
				s_arr[vi] = best_s
				# Peso: regiao inserida; some na base e alem da ponta.
				var peso := clampf((best_s - 0.12) / 0.25, 0.0, 1.0) \
					* clampf((1.06 - best_s) / 0.08, 0.0, 1.0) * strength
				if peso <= 0.001 or best_d < 1e-6:
					continue
				var falta := clampf(radius_target(best_s) - best_d,
					-MAX_DISP, MAX_DISP) * peso
				if absf(falta) < 0.0005:
					continue
				pos[vi] += (pos[vi] - best_q) / best_d * falta
				last_moved += 1
				last_max_disp_mm = maxf(last_max_disp_mm, absf(falta) * 1000.0)
			# Tampa do fundo: verts alem da ponta recolhem para a
			# cupula da glande (parede nao passa da glande no fundo).
			# Loop 124aeb98: cupula r28 mm centrada 16 mm atras da
			# ponta, tampa total em 15 mm — alem da ponta 24 -> ~11 mm
			# e pares menores que a cupula r34/0,85 anterior.
			var tip: Vector3 = piece_pts[piece_pts.size() - 1]
			var prev: Vector3 = piece_pts[piece_pts.size() - 2]
			var axis := (tip - prev).normalized()
			# Lucas 2026-12-17: canal mais comprido — a cupula nasce
			# alem da ponta (era 16 mm atras, encurtando a parede).
			var cen := tip + axis * 0.018
			for vi in pos.size():
				var along := (pos[vi] - tip).dot(axis)
				if along <= 0.0:
					continue
				var rel := pos[vi] - cen
				var r := rel.length()
				if r < 1e-6:
					continue
				var alvo := cen + rel / r * 0.040
				var k := clampf(along / 0.030, 0.0, 1.0) * strength
				pos[vi] = pos[vi].lerp(alvo, k)
			pos = _smooth(pos, 6, 0.4)
	var colors := PackedColorArray()
	colors.resize(pos.size())
	for vi in pos.size():
		var fade := 1.0
		if s_entry >= 0.0:
			fade = smoothstep(s_entry - 0.02, s_entry + 0.10, s_arr[vi])
			# Lateral do tubo fora do plano da entrada tambem
			# vazava (bloco amazon e a parede do tubo, nao o
			# trecho pre-entrada): fade pelo eixo do canal.
			if canal_axis != Vector3.ZERO:
				var along_c := (pos[vi] - entry).dot(canal_axis.normalized())
				fade = minf(fade, smoothstep(-0.005, 0.035, along_c))
		colors[vi] = Color(0.36, 0.17, 0.18, fade) # fundo escuro, nao bloco rosa
	_rebuild(pos, colors)


func _smooth(pos: PackedVector3Array, iters: int, lam: float) -> PackedVector3Array:
	var out := pos.duplicate()
	for _it in iters:
		var acc := PackedVector3Array()
		acc.resize(out.size())
		var cnt := PackedFloat32Array()
		cnt.resize(out.size())
		for e in _edges_a.size():
			var a := _edges_a[e]
			var b := _edges_b[e]
			acc[a] += out[b]
			cnt[a] += 1.0
			acc[b] += out[a]
			cnt[b] += 1.0
		for vi in out.size():
			if cnt[vi] > 0.0:
				out[vi] += (acc[vi] / cnt[vi] - out[vi]) * lam
	return out


func _rebuild(pos: PackedVector3Array, colors: PackedColorArray) -> void:
	var normals := PackedVector3Array()
	normals.resize(pos.size())
	for j in range(0, _indices.size(), 3):
		var a := _indices[j]
		var b := _indices[j + 1]
		var c := _indices[j + 2]
		var fn := (pos[b] - pos[a]).cross(pos[c] - pos[a])
		normals[a] += fn
		normals[b] += fn
		normals[c] += fn
	for vi in normals.size():
		var l := normals[vi].length()
		normals[vi] = normals[vi] / l if l > 1e-12 else Vector3.UP
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos
	arr[Mesh.ARRAY_NORMAL] = normals
	arr[Mesh.ARRAY_TEX_UV] = _uv
	arr[Mesh.ARRAY_COLOR] = colors
	arr[Mesh.ARRAY_INDEX] = _indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	if _material != null:
		mesh.surface_set_material(0, _material)
	_mi.mesh = mesh
