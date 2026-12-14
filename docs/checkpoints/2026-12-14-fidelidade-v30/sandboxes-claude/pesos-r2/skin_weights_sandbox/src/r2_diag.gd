extends RefCounted
## Rodada 2 — diagnóstico com contexto. Variantes:
##  euclidiano   : rodada 1 (osso de referência = mais próximo em repouso).
##  pose_ref     : distâncias numa pose de referência (braços abduzidos 80°, coxas 20°),
##                 vértices posados com os PRÓPRIOS pesos em teste.
##  visibilidade : estilo Pinocchio (Baran & Popović 2007): osso elegível só se o segmento
##                 vértice→osso fica dentro do volume (não cruza a malha) e aponta para dentro.
## Espelho de tools/ref_python/sandbox_r2.py (diagnose_v).

const SK = preload("res://src/sk.gd")
const GRID = preload("res://src/grid.gd")
const NB := 17
const TAU_W := 0.10
const EPS_VIS := 0.001


static func closest_on_seg(p: Vector3, a: Vector3, b: Vector3) -> Vector3:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / ab.dot(ab), 0.0, 1.0)
	return a + ab * t


static func make_grid(mesh: Dictionary):
	var g = GRID.new()
	g.build_tris(mesh, 0.03)
	return g


static func pose_ref_fk(sk: Dictionary) -> Dictionary:
	var R: Array = []
	for b in NB:
		R.append(Basis.IDENTITY)
	for n: String in ["upperarm", "thigh"]:
		var deg := 80.0 if n == "upperarm" else 20.0
		R[SK.bi(sk, n + "_L")] = Basis(Vector3(0, 0, 1), deg_to_rad(deg))
		R[SK.bi(sk, n + "_R")] = Basis(Vector3(0, 0, -1), deg_to_rad(deg))
	return SK.fk(sk, R)


## Pré-cálculo independente dos pesos (euclidiano e visibilidade):
## {"D": PackedFloat64Array V*NB, "ref": PackedInt32Array}
static func precompute(sk: Dictionary, mesh: Dictionary, variant: String, grid) -> Dictionary:
	var pos: PackedVector3Array = mesh["pos"]
	var nrm: PackedVector3Array = mesh["normals"]
	var V := pos.size()
	var D := PackedFloat64Array()
	D.resize(V * NB)
	var ref := PackedInt32Array()
	ref.resize(V)
	var n_fallback := 0
	for i in V:
		var best := 0
		for b in NB:
			D[i * NB + b] = SK.seg_dist(pos[i], sk["heads"][b], sk["tails"][b])
			if D[i * NB + b] < D[i * NB + best]:
				best = b
		ref[i] = best
		if variant == "visibilidade":
			var order: Array = []
			for b in NB:
				order.append(b)
			var o := i * NB
			order.sort_custom(func(x, y): return D[o + x] < D[o + y] or (D[o + x] == D[o + y] and x < y))
			var chosen := -1
			for b: int in order:
				var c := closest_on_seg(pos[i], sk["heads"][b], sk["tails"][b])
				if (c - pos[i]).dot(nrm[i]) >= 0.0:
					continue
				if grid.segment_hits(pos[i] - nrm[i] * EPS_VIS, c):
					continue
				chosen = b
				break
			if chosen >= 0:
				ref[i] = chosen
			else:
				n_fallback += 1
	return {"D": D, "ref": ref, "sem_osso_visivel": n_fallback}


static func _flags_from(sk: Dictionary, W: PackedFloat64Array, D: PackedFloat64Array, ref: PackedInt32Array) -> Dictionary:
	var H: Array = sk["hops"]
	var V := ref.size()
	var flagged := PackedByteArray()
	var dominated := PackedByteArray()
	flagged.resize(V); dominated.resize(V)
	flagged.fill(0); dominated.fill(0)
	for i in V:
		var o := i * NB
		var r := ref[i]
		var dref := D[o + r]
		var lim := maxf(2.5 * dref, dref + 0.10)
		var hrow: PackedInt32Array = H[r]
		var dom := 0
		for b in NB:
			if W[o + b] > W[o + dom]:
				dom = b
		for b in NB:
			if W[o + b] >= TAU_W and (hrow[b] >= 2 or D[o + b] > lim):
				flagged[i] = 1
				if b == dom:
					dominated[i] = 1
	return {"flagged": flagged, "dominated": dominated}


## pre: resultado de precompute (ignorado para pose_ref).
static func diagnose(sk: Dictionary, mesh: Dictionary, W: PackedFloat64Array, variant: String, pre: Dictionary) -> Dictionary:
	if variant != "pose_ref":
		return _flags_from(sk, W, pre["D"], pre["ref"])
	var f := pose_ref_fk(sk)
	var posed := SK.lbs(mesh["pos"], W, f)
	var ph: PackedVector3Array = f["ph"]
	var pt: PackedVector3Array = f["pt"]
	var V := posed.size()
	var D := PackedFloat64Array()
	D.resize(V * NB)
	var ref := PackedInt32Array()
	ref.resize(V)
	for i in V:
		var best := 0
		for b in NB:
			D[i * NB + b] = SK.seg_dist(posed[i], ph[b], pt[b])
			if D[i * NB + b] < D[i * NB + best]:
				best = b
		ref[i] = best
	return _flags_from(sk, W, D, ref)
