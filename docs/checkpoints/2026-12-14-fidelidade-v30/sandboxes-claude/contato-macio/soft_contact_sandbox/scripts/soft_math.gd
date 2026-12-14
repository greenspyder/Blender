## Núcleo matemático do sandbox (porte 1:1 de tools/mirror/softcore.py).
## Convenções: y para cima; objeto avança em -z. Unidades arbitrárias (~metros).
## Sem class_name de propósito: carregado via preload (funciona em --headless -s sem cache de classes globais).
extends RefCounted

# --------------------------------------------------------------------------
# Utilidades
# --------------------------------------------------------------------------

static func sstep(e0: float, e1: float, x: float) -> float:
	var t: float = clampf((x - e0) / (e1 - e0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func softplus(x: float) -> float:
	if x > 20.0:
		return x
	return log(1.0 + exp(x))


static func seg_closest(p: Vector3, a: Vector3, b: Vector3) -> Vector3:
	var d: Vector3 = b - a
	var t: float = clampf((p - a).dot(d) / d.dot(d), 0.0, 1.0)
	return a + d * t

# --------------------------------------------------------------------------
# Geometria procedural
# --------------------------------------------------------------------------

static func _mid(verts: Array, cache: Dictionary, a: int, b: int) -> int:
	var key: int = mini(a, b) * 1000000 + maxi(a, b)
	if cache.has(key):
		return cache[key]
	var p: Vector3 = (verts[a] + verts[b]).normalized()
	verts.append(p)
	cache[key] = verts.size() - 1
	return verts.size() - 1


## Icosfera unitária. Retorna {"v": PackedVector3Array, "f": Array[Vector3i]} (faces com orientação para fora).
static func icosphere(level: int) -> Dictionary:
	var t: float = (1.0 + sqrt(5.0)) / 2.0
	var base: Array = [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0),
		Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t),
		Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
	var verts: Array = []
	for p in base:
		verts.append((p as Vector3).normalized())
	var faces: Array = [Vector3i(0, 11, 5), Vector3i(0, 5, 1), Vector3i(0, 1, 7), Vector3i(0, 7, 10), Vector3i(0, 10, 11),
		Vector3i(1, 5, 9), Vector3i(5, 11, 4), Vector3i(11, 10, 2), Vector3i(10, 7, 6), Vector3i(7, 1, 8),
		Vector3i(3, 9, 4), Vector3i(3, 4, 2), Vector3i(3, 2, 6), Vector3i(3, 6, 8), Vector3i(3, 8, 9),
		Vector3i(4, 9, 5), Vector3i(2, 4, 11), Vector3i(6, 2, 10), Vector3i(8, 6, 7), Vector3i(9, 8, 1)]
	for _l in range(level):
		var cache: Dictionary = {}
		var nf: Array = []
		for f in faces:
			var a: int = f.x
			var b: int = f.y
			var c: int = f.z
			var ab: int = _mid(verts, cache, a, b)
			var bc: int = _mid(verts, cache, b, c)
			var ca: int = _mid(verts, cache, c, a)
			nf.append(Vector3i(a, ab, ca))
			nf.append(Vector3i(b, bc, ab))
			nf.append(Vector3i(c, ca, bc))
			nf.append(Vector3i(ab, bc, ca))
		faces = nf
	return {"v": PackedVector3Array(verts), "f": faces}


## Elipsoide: {"p", "n", "f"}
static func ellipsoid(level: int, radii: Vector3, center: Vector3) -> Dictionary:
	var ico: Dictionary = icosphere(level)
	var u: PackedVector3Array = ico["v"]
	var p := PackedVector3Array()
	var n := PackedVector3Array()
	p.resize(u.size())
	n.resize(u.size())
	for i in range(u.size()):
		p[i] = u[i] * radii + center
		n[i] = (u[i] / radii).normalized()
	return {"p": p, "n": n, "f": ico["f"]}


static func mesh_volume(p: PackedVector3Array, f: Array) -> float:
	var v: float = 0.0
	for tri in f:
		v += p[tri.x].dot(p[tri.y].cross(p[tri.z]))
	return v / 6.0


static func vertex_area_vectors(p: PackedVector3Array, f: Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(p.size())
	for tri in f:
		var a: Vector3 = p[tri.x]
		var av: Vector3 = 0.5 * (p[tri.y] - a).cross(p[tri.z] - a) / 3.0
		out[tri.x] += av
		out[tri.y] += av
		out[tri.z] += av
	return out


static func unique_edges(f: Array) -> Array:
	var seen: Dictionary = {}
	var out: Array = []
	for tri in f:
		for pair in [Vector2i(tri.x, tri.y), Vector2i(tri.y, tri.z), Vector2i(tri.z, tri.x)]:
			var a: int = mini(pair.x, pair.y)
			var b: int = maxi(pair.x, pair.y)
			var key: int = a * 1000000 + b
			if not seen.has(key):
				seen[key] = true
				out.append(Vector2i(a, b))
	return out


static func to_array_mesh(p: PackedVector3Array, f: Array, normals: PackedVector3Array = PackedVector3Array(), colors: PackedColorArray = PackedColorArray()) -> ArrayMesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = p
	var idx := PackedInt32Array()
	idx.resize(f.size() * 3)
	for i in range(f.size()):
		# Godot usa ordem horária como frente: invertemos a ordem anti-horária (para fora) da malha
		idx[3 * i] = f[i].x
		idx[3 * i + 1] = f[i].z
		idx[3 * i + 2] = f[i].y
	arrays[Mesh.ARRAY_INDEX] = idx
	if normals.size() == p.size():
		arrays[Mesh.ARRAY_NORMAL] = normals
	if colors.size() == p.size():
		arrays[Mesh.ARRAY_COLOR] = colors
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m


static func vertex_normals(p: PackedVector3Array, f: Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(p.size())
	for tri in f:
		var nn: Vector3 = (p[tri.y] - p[tri.x]).cross(p[tri.z] - p[tri.x])
		out[tri.x] += nn
		out[tri.y] += nn
		out[tri.z] += nn
	for i in range(out.size()):
		out[i] = out[i].normalized()
	return out

# --------------------------------------------------------------------------
# Campo de abertura lateral (canal) — método proposto
# --------------------------------------------------------------------------

class Canal:
	var S0: Vector3
	var a: Vector3
	var ph: Vector3
	var n: Vector3
	var h: float
	var Lp: float
	var w: float
	var k: float
	var Le: float

	func _init(S0_: Vector3, a_hat: Vector3, h_: float, ph_: Vector3, Lp_: float, w_: float, k_: float, Le_: float) -> void:
		S0 = S0_
		a = a_hat.normalized()
		var p2: Vector3 = ph_ - a * ph_.dot(a)
		ph = p2.normalized()
		h = h_
		Lp = maxf(Lp_, 0.0)
		w = w_
		k = k_
		Le = Le_
		n = a.cross(ph).normalized()

	func side_sign(center: Vector3) -> float:
		return 1.0 if (center - S0).dot(n) >= 0.0 else -1.0

	## Retorna Vector2(s, e): s = coordenada lateral com sinal (positivo = lado da região), e = excesso além do núcleo.
	func coords(p: Vector3, sgn: float) -> Vector2:
		var v: Vector3 = p - S0
		var u_raw: float = v.dot(a)
		var u: float = clampf(u_raw, -h, h)
		var tl_raw: float = v.dot(ph)
		var tl: float = clampf(tl_raw, 0.0, Lp)
		var e: float = sqrt((u_raw - u) * (u_raw - u) + (tl_raw - tl) * (tl_raw - tl))
		return Vector2(v.dot(n) * sgn, e)

	func parting(p: Vector3, sgn: float) -> Vector3:
		var se: Vector2 = coords(p, sgn)
		var x: float = (w - se.x) / k
		var sp: float = x if x > 20.0 else log(1.0 + exp(x))
		var m: float = k * sp
		var tt: float = clampf(se.y / Le, 0.0, 1.0)
		var alpha: float = 1.0 - tt * tt * (3.0 - 2.0 * tt)
		return n * (sgn * m * alpha)

# --------------------------------------------------------------------------
# Linhas de base de contato
# --------------------------------------------------------------------------

static func baseline_radial_project(p: Vector3, a: Vector3, b: Vector3, r: float, margin: float) -> Vector3:
	var q: Vector3 = seg_closest(p, a, b)
	var l: Vector3 = p - q
	var d: float = l.length()
	var rr: float = r * (1.0 + margin)
	if d >= rr:
		return Vector3.ZERO
	return l / maxf(d, 1e-9) * (rr - d)


static func baseline_radial_soft(p: Vector3, a: Vector3, b: Vector3, w: float, k: float) -> Vector3:
	var q: Vector3 = seg_closest(p, a, b)
	var l: Vector3 = p - q
	var d: float = l.length()
	var m: float = k * softplus((w - d) / k)
	return l / maxf(d, 1e-9) * m

# --------------------------------------------------------------------------
# Jiggle: escala de squash com det = 1 -> Vector3(q, s, q)
# --------------------------------------------------------------------------

static func squash_diag(oy: float, R0: float, sigma: float) -> Vector3:
	var s: float = clampf(1.0 + sigma * oy / R0, 0.85, 1.15)
	var q: float = 1.0 / sqrt(s)
	return Vector3(q, s, q)

# --------------------------------------------------------------------------
# Membro (silhueta)
# --------------------------------------------------------------------------

static func limb_mesh(R: float, L1: float, L2: float, density: float, nseg: int = 32, joint_density: float = -1.0,
		joint_zone: float = 1.5, tilt_deg: float = 0.0, cap_rings: int = 6) -> Dictionary:
	var ys: Array = []
	var y: float = L1
	while y > -L2 + 1e-9:
		ys.append(y)
		var dens: float = density
		if joint_density > 0.0 and absf(y) < joint_zone * R:
			dens = joint_density
		y -= R / dens
	ys.append(-L2)
	var phis: Array = []
	for j in range(nseg):
		phis.append(TAU * float(j) / float(nseg))
	var pts: Array = []
	var nr: int = 0
	for i in range(cap_rings - 1, 0, -1):
		var a: float = (PI / 2.0) * float(i) / float(cap_rings)
		var rr: float = R * cos(a)
		var yy: float = L1 + R * sin(a)
		for ph in phis:
			pts.append(Vector3(rr * cos(ph), yy, rr * sin(ph)))
		nr += 1
	var tan_t: float = tan(deg_to_rad(tilt_deg))
	for yv in ys:
		var fade: float = 1.0
		if tilt_deg != 0.0:
			fade = sstep(L1, L1 - 2.0 * R, yv) * sstep(-L2, -L2 + 2.0 * R, yv)
		for ph in phis:
			pts.append(Vector3(R * cos(ph), yv + tan_t * R * cos(ph) * fade, R * sin(ph)))
		nr += 1
	for i in range(1, cap_rings):
		var a2: float = (PI / 2.0) * float(i) / float(cap_rings)
		var rr2: float = R * cos(a2)
		var yy2: float = -L2 - R * sin(a2)
		for ph in phis:
			pts.append(Vector3(rr2 * cos(ph), yy2, rr2 * sin(ph)))
		nr += 1
	var top: int = pts.size()
	var bot: int = pts.size() + 1
	pts.append(Vector3(0, L1 + R, 0))
	pts.append(Vector3(0, -L2 - R, 0))
	var F: Array = []
	for i in range(nr - 1):
		for j in range(nseg):
			var a_: int = i * nseg + j
			var b_: int = i * nseg + (j + 1) % nseg
			var c_: int = (i + 1) * nseg + j
			var d_: int = (i + 1) * nseg + (j + 1) % nseg
			F.append(Vector3i(a_, b_, c_))
			F.append(Vector3i(b_, d_, c_))
	var o: int = (nr - 1) * nseg
	for j in range(nseg):
		F.append(Vector3i(top, (j + 1) % nseg, j))
		F.append(Vector3i(bot, o + j, o + (j + 1) % nseg))
	var P := PackedVector3Array(pts)
	if mesh_volume(P, F) < 0.0:
		for i in range(F.size()):
			F[i] = Vector3i(F[i].x, F[i].z, F[i].y)
	return {"p": P, "f": F}


static func lbs_weight(y: float, R: float) -> float:
	return 1.0 - sstep(-R, R, y)


static func rotz(p: Vector3, th: float) -> Vector3:
	var c: float = cos(th)
	var s: float = sin(th)
	return Vector3(c * p.x - s * p.y, s * p.x + c * p.y, p.z)


static func dqs_angle(w: float, th: float) -> float:
	return 2.0 * atan2(w * sin(th / 2.0), (1.0 - w) + w * cos(th / 2.0))


static func deform_lbs_v(p: Vector3, th: float, R: float) -> Vector3:
	var w: float = lbs_weight(p.y, R)
	return p * (1.0 - w) + rotz(p, th) * w


static func deform_dqs_v(p: Vector3, th: float, R: float) -> Vector3:
	return rotz(p, dqs_angle(lbs_weight(p.y, R), th))


## Retorna Vector4(gx, gy, gz, F): campo smin polinomial das distâncias aos dois ossos e seu gradiente.
static func smin_field(p: Vector3, th: float, L1: float, L2: float, k0R: float) -> Vector4:
	var d2u := Vector3(sin(th), -cos(th), 0.0)
	var q1: Vector3 = seg_closest(p, Vector3.ZERO, Vector3(0, L1, 0))
	var q2: Vector3 = seg_closest(p, Vector3.ZERO, d2u * L2)
	var l1: Vector3 = p - q1
	var l2: Vector3 = p - q2
	var a: float = l1.length()
	var b: float = l2.length()
	var ga: Vector3 = l1 / maxf(a, 1e-12)
	var gb: Vector3 = l2 / maxf(b, 1e-12)
	var k: float = k0R * (1.0 - cos(th)) / 2.0
	if k < 1e-9:
		if a <= b:
			return Vector4(ga.x, ga.y, ga.z, a)
		return Vector4(gb.x, gb.y, gb.z, b)
	var hh: float = maxf(k - absf(a - b), 0.0) / k
	var F: float = minf(a, b) - hh * hh * k / 4.0
	var wa: float = (1.0 - hh / 2.0) if a <= b else (hh / 2.0)
	var g: Vector3 = ga * wa + gb * (1.0 - wa)
	return Vector4(g.x, g.y, g.z, F)


static func deform_implicit_v(p_rest: Vector3, th: float, R: float, L1: float, L2: float, k0R: float, iso_eps: float = 0.0, iters: int = 3) -> Vector3:
	var pd: Vector3 = deform_dqs_v(p_rest, th, R)
	var zeta: float = 1.0 - sstep(1.5 * R, 2.5 * R, absf(p_rest.y))
	if zeta <= 0.0:
		return pd
	var target: float = R + iso_eps * zeta
	var q: Vector3 = pd
	for _i in range(iters):
		var fg: Vector4 = smin_field(q, th, L1, L2, k0R)
		var g := Vector3(fg.x, fg.y, fg.z)
		var gg: float = maxf(g.dot(g), 1e-6)
		q = q - g * ((fg.w - target) / gg)
	return pd + (q - pd) * zeta
