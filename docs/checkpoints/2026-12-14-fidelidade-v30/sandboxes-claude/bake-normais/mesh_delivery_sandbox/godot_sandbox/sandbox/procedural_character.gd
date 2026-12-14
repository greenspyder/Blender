## Personagem genérico procedural (torso com duas massas redondas e sulco), esqueleto, skin, morph,
## 3 materiais nomeados. Porta direta de sim/core.py (Torso) + sim/normals.py (técnicas).
class_name ProcChar
extends RefCounted

const MASS_TC: Array[float] = [-0.42, 0.42]
const MASS_HC := 0.64
const MASS_AT := 0.55
const MASS_AH := 0.13
const AMP := 0.06
const GROOVE_BAND := 0.06
const BONES := [["raiz", -1, 0.0], ["coluna", 0, 0.35], ["peito", 1, 0.58], ["pescoco", 2, 0.9]]
const MATERIAL_NAMES: Array[String] = ["Pele_Procedural", "Detalhe_Rampa", "Acessorio_Plano"]
const ACC_COLOR_LINEAR := Color(0.2, 0.3, 0.6)

var n_theta := 192
var n_h := 96
var shape := "round"
var groove := 0.01

# grade soldada
var theta := PackedFloat32Array()
var hh := PackedFloat32Array()
var pos := PackedVector3Array()
var pos_morph := PackedVector3Array()
var tris := PackedInt32Array()
var vnormal := PackedVector3Array()
var mass_w := PackedFloat32Array()
var mass_id := PackedInt32Array()
var spheres: Array = []   # [[centro: Vector3, raio: float], ...]


func _init(p_shape := "round", p_groove := 0.01, p_n_theta := 192, p_n_h := 96) -> void:
	shape = p_shape
	groove = p_groove
	n_theta = p_n_theta
	n_h = p_n_h
	_build_grid()


static func ellipse_r(h: float) -> Vector2:
	return Vector2(0.155 * (1.0 - 0.08 * exp(-pow((h - 0.35) / 0.12, 2.0))), 0.105)


static func rho(t: float, h: float, i: int) -> float:
	return sqrt(pow((t - MASS_TC[i]) / MASS_AT, 2.0) + pow((h - MASS_HC) / MASS_AH, 2.0))


func displacement(t: float, h: float, morph: float) -> float:
	var amp := AMP * (1.0 + 0.3 * morph)
	var ps: Array[float] = []
	for i in 2:
		var r := rho(t, h, i)
		var p: float
		if shape == "round":
			p = pow(maxf(1.0 - r * r, 0.0), 1.2)
		else:
			p = pow(maxf(1.0 - pow(r, 6.0), 0.0), 1.2)
		ps.append(amp * p)
	var k := 0.004
	var m := maxf(ps[0], ps[1])
	var d := m + k * log(exp((ps[0] - m) / k) + exp((ps[1] - m) / k)) - k * log(2.0)
	d = maxf(d, 0.0)
	var env := exp(-pow((h - MASS_HC) / (MASS_AH * 0.9), 2.0))
	return d - groove * exp(-pow(t / 0.07, 2.0)) * env


func surface(t: float, h: float, morph := 0.0) -> Vector3:
	var r := ellipse_r(h)
	var s := sin(t)
	var c := cos(t)
	var nb := Vector3(s / r.x, 0.0, c / r.y).normalized()
	return Vector3(r.x * s, h, r.y * c) + nb * displacement(t, h, morph)


func _build_grid() -> void:
	for i in n_h + 1:
		var h := float(i) / n_h
		for j in n_theta:
			var t := -PI + TAU * j / n_theta
			theta.append(t)
			hh.append(h)
			pos.append(surface(t, h))
			pos_morph.append(surface(t, h, 1.0))
			var r0 := rho(t, h, 0)
			var r1 := rho(t, h, 1)
			mass_id.append(0 if r0 <= r1 else 1)
			mass_w.append(1.0 - smoothstep(0.7, 1.0, minf(r0, r1)))
	for i in n_h:
		for j in n_theta:
			var a := i * n_theta + j
			var b := i * n_theta + (j + 1) % n_theta
			var c := (i + 1) * n_theta + j
			var d := (i + 1) * n_theta + (j + 1) % n_theta
			tris.append_array([a, b, d, a, d, c])
	# orientação para fora
	var acc := 0.0
	for f in tris.size() / 3:
		var p0 := pos[tris[3 * f]]
		var fn := (pos[tris[3 * f + 1]] - p0).cross(pos[tris[3 * f + 2]] - p0)
		var cen := (p0 + pos[tris[3 * f + 1]] + pos[tris[3 * f + 2]]) / 3.0
		acc += fn.dot(Vector3(cen.x, 0.0, cen.z))
	if acc < 0.0:
		for f in tris.size() / 3:
			var tmp := tris[3 * f + 1]
			tris[3 * f + 1] = tris[3 * f + 2]
			tris[3 * f + 2] = tmp
	vnormal = angle_weighted_normals(pos)


func angle_weighted_normals(p: PackedVector3Array) -> PackedVector3Array:
	var n := PackedVector3Array()
	n.resize(p.size())
	for f in tris.size() / 3:
		var ids := [tris[3 * f], tris[3 * f + 1], tris[3 * f + 2]]
		var fn := (p[ids[1]] - p[ids[0]]).cross(p[ids[2]] - p[ids[0]]).normalized()
		for k in 3:
			var a: Vector3 = p[ids[(k + 1) % 3]] - p[ids[k]]
			var b: Vector3 = p[ids[(k + 2) % 3]] - p[ids[k]]
			n[ids[k]] += fn * a.angle_to(b)
	for i in n.size():
		n[i] = n[i].normalized()
	return n


## Ajusta esferas-proxy por massa na geometria REDONDA (mínimos quadrados).
static func fit_proxies() -> Array:
	var ref := ProcChar.new("round", 0.01, 96, 48)
	var out: Array = []
	for m in 2:
		# sistema normal 4x4 para |p|^2 = 2c.p + k
		var ata := []
		for i in 4:
			ata.append([0.0, 0.0, 0.0, 0.0])
		var atb := [0.0, 0.0, 0.0, 0.0]
		for v in ref.pos.size():
			if ref.mass_id[v] != m or ProcChar.rho(ref.theta[v], ref.hh[v], m) >= 0.6:
				continue
			var p := ref.pos[v]
			var row := [2.0 * p.x, 2.0 * p.y, 2.0 * p.z, 1.0]
			var rhs := p.length_squared()
			for i in 4:
				atb[i] += row[i] * rhs
				for j in 4:
					ata[i][j] += row[i] * row[j]
		var x := _solve4(ata, atb)
		var c := Vector3(x[0], x[1], x[2])
		out.append([c, sqrt(x[3] + c.length_squared())])
	return out


static func _solve4(a: Array, b: Array) -> Array:
	var n := 4
	for i in n:
		var piv := i
		for r in range(i + 1, n):
			if absf(a[r][i]) > absf(a[piv][i]):
				piv = r
		var tmp = a[i]; a[i] = a[piv]; a[piv] = tmp
		var tb = b[i]; b[i] = b[piv]; b[piv] = tb
		for r in range(i + 1, n):
			var f: float = a[r][i] / a[i][i]
			for c in range(i, n):
				a[r][c] -= f * a[i][c]
			b[r] -= f * b[i]
	var x := [0.0, 0.0, 0.0, 0.0]
	for i in range(n - 1, -1, -1):
		var s: float = b[i]
		for c in range(i + 1, n):
			s -= a[i][c] * x[c]
		x[i] = s / a[i][i]
	return x


## Normais por vértice da técnica (exceto "flat", tratada na divisão de vértices).
func technique_normals(tech: String, proxies: Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(pos.size())
	for v in pos.size():
		var n := vnormal[v]
		if tech == "smooth" or tech == "flat":
			out[v] = n
			continue
		var hard := 1.0 if minf(rho(theta[v], hh[v], 0), rho(theta[v], hh[v], 1)) < 1.0 else 0.0
		var tn: Vector3
		var w := hard
		if tech == "transfer_capsule":
			var a: Vector3 = proxies[0][0]
			var b: Vector3 = proxies[1][0]
			var ab := b - a
			var tt := clampf((pos[v] - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
			tn = (pos[v] - (a + ab * tt)).normalized()
		else:
			tn = (pos[v] - (proxies[mass_id[v]][0] as Vector3)).normalized()
			if tech == "region_sphere":
				w = mass_w[v] * smoothstep(0.0, GROOVE_BAND, absf(theta[v]))
		out[v] = (n * (1.0 - w) + tn * w).normalized()
	return out


static func skin_weights(h: float) -> Array:
	var centers := [0.0, 0.35, 0.58, 0.9]
	var w := PackedFloat32Array()
	var s := 0.0
	for c in centers:
		var x := exp(-pow((h - c) / 0.12, 2.0))
		w.append(x)
		s += x
	for i in 4:
		w[i] /= s
	return [PackedInt32Array([0, 1, 2, 3]), w]


func face_material(f: int) -> int:
	var hc := (hh[tris[3 * f]] + hh[tris[3 * f + 1]] + hh[tris[3 * f + 2]]) / 3.0
	return 1 if hc < 0.2 else (2 if hc > 0.9 else 0)


func face_island(f: int) -> int:
	var ref := theta[tris[3 * f]]
	var s := 0.0
	for k in 3:
		var t := theta[tris[3 * f + k]]
		s += ref + atan2(sin(t - ref), cos(t - ref))
	var cen := s / 3.0
	cen = atan2(sin(cen), cos(cen))
	return 0 if absf(cen) < PI / 2.0 else 1


static func uv_layout(t: float, h: float, island: int) -> Vector2:
	var g := 32.0 / 1024.0
	var split := 0.62
	var v := g / 2.0 + (1.0 - g) * h
	if island == 0:
		return Vector2(g / 2.0 + (split - g) * (t + PI / 2.0) / PI, v)
	return Vector2(split + g / 2.0 + (1.0 - split - g) * (t - PI / 2.0) / PI, v)


## Constrói ArrayMesh com uma superfície por material; vértices duplicados por ilha de UV
## (e por face, se tech == "flat"). UV2 = (theta desembrulhado, h) para o shader procedural.
func build_mesh(tech: String, proxies: Array) -> ArrayMesh:
	var nrm := technique_normals(tech, proxies)
	var mnrm := technique_normals(tech, proxies)   # morph: mantém a normal editada (simplificação documentada)
	var mesh := ArrayMesh.new()
	mesh.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
	mesh.add_blend_shape("respira")
	for mi in 3:
		var V := PackedVector3Array(); var N := PackedVector3Array(); var TG := PackedFloat32Array()
		var UV := PackedVector2Array(); var UV2 := PackedVector2Array()
		var BO := PackedInt32Array(); var WE := PackedFloat32Array(); var IDX := PackedInt32Array()
		var MV := PackedVector3Array(); var MN := PackedVector3Array(); var MT := PackedFloat32Array()
		var remap := {}
		for f in tris.size() / 3:
			if face_material(f) != mi:
				continue
			var isl := face_island(f)
			var fn := Vector3.ZERO
			if tech == "flat":
				fn = (pos[tris[3 * f + 1]] - pos[tris[3 * f]]).cross(pos[tris[3 * f + 2]] - pos[tris[3 * f]]).normalized()
			for k in 3:
				var v := tris[3 * f + k]
				var key := Vector3i(v, isl, f if tech == "flat" else -1)
				if not remap.has(key):
					remap[key] = V.size()
					var t := theta[v]
					if isl == 1:
						t = fposmod(t, TAU)
					var n: Vector3 = fn if tech == "flat" else nrm[v]
					V.append(pos[v]); N.append(n)
					var tg := Vector3(cos(theta[v]), 0.0, -sin(theta[v]))
					tg = (tg - n * n.dot(tg)).normalized()
					TG.append_array([tg.x, tg.y, tg.z, 1.0])
					UV.append(uv_layout(t, hh[v], isl)); UV2.append(Vector2(t, hh[v]))
					var sw := skin_weights(hh[v])
					BO.append_array(sw[0]); WE.append_array(sw[1])
					MV.append(pos_morph[v]); MN.append(fn if tech == "flat" else mnrm[v])
					MT.append_array([tg.x, tg.y, tg.z, 1.0])
				IDX.append(remap[key])
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = V; arr[Mesh.ARRAY_NORMAL] = N; arr[Mesh.ARRAY_TANGENT] = TG
		arr[Mesh.ARRAY_TEX_UV] = UV; arr[Mesh.ARRAY_TEX_UV2] = UV2
		arr[Mesh.ARRAY_BONES] = BO; arr[Mesh.ARRAY_WEIGHTS] = WE; arr[Mesh.ARRAY_INDEX] = IDX
		var bs := []
		bs.resize(Mesh.ARRAY_MAX)
		bs[Mesh.ARRAY_VERTEX] = MV; bs[Mesh.ARRAY_NORMAL] = MN; bs[Mesh.ARRAY_TANGENT] = MT
		var bsa: Array[Array] = [bs]
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, bsa)
		mesh.surface_set_name(mesh.get_surface_count() - 1, MATERIAL_NAMES[mi])
	return mesh


## Materiais "como autorados": 2 ShaderMaterial procedurais + 1 StandardMaterial3D.
static func authored_materials() -> Array[Material]:
	var sh := load("res://shaders/procedural_lit.gdshader") as Shader
	var out: Array[Material] = []
	for i in 2:
		var m := ShaderMaterial.new()
		m.shader = sh
		m.resource_name = MATERIAL_NAMES[i]
		out.append(m)
	var acc := StandardMaterial3D.new()
	acc.resource_name = MATERIAL_NAMES[2]
	acc.albedo_color = ACC_COLOR_LINEAR.linear_to_srgb()
	acc.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	acc.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
	acc.roughness = 1.0
	out.append(acc)
	return out


## Monta a cena: Node3D > Skeleton3D > MeshInstance3D (com Skin).
static func build_scene(mesh: ArrayMesh, materials: Array) -> Node3D:
	var root := Node3D.new()
	root.name = "Personagem"
	var skel := Skeleton3D.new()
	skel.name = "Esqueleto"
	root.add_child(skel)
	var skin := Skin.new()
	for b in BONES:
		skel.add_bone(b[0])
		var idx := skel.get_bone_count() - 1
		var parent_h: float = 0.0 if b[1] < 0 else BONES[b[1]][2]
		if b[1] >= 0:
			skel.set_bone_parent(idx, b[1])
		skel.set_bone_rest(idx, Transform3D(Basis(), Vector3(0, b[2] - parent_h, 0)))
		skin.add_named_bind(b[0], Transform3D(Basis(), Vector3(0, -b[2], 0)))
	skel.reset_bone_poses()
	var mi := MeshInstance3D.new()
	mi.name = "Torso"
	mi.mesh = mesh
	for i in mesh.get_surface_count():
		mesh.surface_set_material(i, materials[i])
	skel.add_child(mi)
	mi.skin = skin
	mi.skeleton = NodePath("..")
	return root


static func apply_pose(scene: Node, pose: Dictionary) -> void:
	var skel := find_skeleton(scene)
	skel.reset_bone_poses()
	for bone_name in pose:
		var idx := skel.find_bone(bone_name)
		var ax: Vector3 = {"x": Vector3.RIGHT, "y": Vector3.UP, "z": Vector3.BACK}[pose[bone_name][0]]
		skel.set_bone_pose_rotation(idx, Quaternion(ax, deg_to_rad(pose[bone_name][1])))


static func find_skeleton(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n
	for c in n.get_children():
		var s := find_skeleton(c)
		if s:
			return s
	return null


static func find_meshes(n: Node) -> Array:
	var out := []
	_collect_meshes(n, out)
	return out


static func _collect_meshes(n: Node, out: Array) -> void:
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		_collect_meshes(c, out)


const POSES := {
	"repouso": {},
	"flexao_45": {"coluna": ["x", 45]},
	"flexao_90": {"coluna": ["x", 90]},
	"torcao_45": {"peito": ["y", 45]},
	"torcao_90": {"peito": ["y", 90]},
	"extrema_combinada": {"coluna": ["x", 70], "peito": ["y", 80]},
}
