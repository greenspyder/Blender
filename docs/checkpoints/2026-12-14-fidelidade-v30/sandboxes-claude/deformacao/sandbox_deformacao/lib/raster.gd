extends RefCounted
## Rasterizador ortográfico em CPU (determinístico, funciona em --headless, sem GPU).
## Saída por pixel: profundidade (m, maior = mais perto da câmera), normal de face, id de parte.

const MX = preload("res://lib/mx.gd")

const EMPTY := -1.0e9


## Vistas: basis com colunas (right, up, toward_camera).
static func view_basis(name: String) -> Basis:
	match name:
		"frente":   # câmera em +Z olhando -Z
			return Basis(MX.X, MX.Y, MX.Z)
		"lado":     # câmera em +X olhando -X
			return Basis(-MX.Z, MX.Y, MX.X)
		"topo":     # câmera em +Y olhando -Y
			return Basis(MX.X, -MX.Z, MX.Y)
		"diag":
			return Basis(Vector3(1, 0, -1).normalized(), MX.Y, Vector3(1, 0, 1).normalized())
	return Basis()


## Enquadramento comum (quadrado) para várias nuvens de pontos.
static func frame_for(point_sets: Array, vb: Basis, margin: float) -> Dictionary:
	var mn := Vector2(INF, INF)
	var mxv := Vector2(-INF, -INF)
	for ps in point_sets:
		for p in (ps as PackedVector3Array):
			var u := Vector2(p.dot(vb.x), p.dot(vb.y))
			mn = Vector2(minf(mn.x, u.x), minf(mn.y, u.y))
			mxv = Vector2(maxf(mxv.x, u.x), maxf(mxv.y, u.y))
	var c := (mn + mxv) * 0.5
	var half := maxf(mxv.x - mn.x, mxv.y - mn.y) * 0.5 * (1.0 + margin)
	return {"c": c, "half": half}


## vnorm (opcional): normais por vértice -> sombreamento suave interpolado (como o motor).
static func render(pos: PackedVector3Array, idx: PackedInt32Array, part: PackedInt32Array, vb: Basis, frame: Dictionary, N: int, vnorm: PackedVector3Array = PackedVector3Array()) -> Dictionary:
	var depth := PackedFloat32Array()
	depth.resize(N * N)
	depth.fill(EMPTY)
	var nrm := PackedVector3Array()
	nrm.resize(N * N)
	var pid := PackedInt32Array()
	pid.resize(N * N)
	pid.fill(-1)
	var c: Vector2 = frame["c"]
	var half: float = frame["half"]
	var scale := float(N) / (2.0 * half)
	var nt := idx.size() / 3
	var sp := PackedVector3Array()
	sp.resize(pos.size())
	for i in pos.size():
		var p := pos[i]
		sp[i] = Vector3((p.dot(vb.x) - c.x) * scale + N * 0.5, (c.y - p.dot(vb.y)) * scale + N * 0.5, p.dot(vb.z))
	for t in nt:
		var a := sp[idx[t * 3]]
		var b := sp[idx[t * 3 + 1]]
		var cc := sp[idx[t * 3 + 2]]
		var area := (b.x - a.x) * (cc.y - a.y) - (b.y - a.y) * (cc.x - a.x)
		if absf(area) < 1e-12:
			continue
		var x0 := maxi(0, int(floor(minf(a.x, minf(b.x, cc.x)))))
		var x1 := mini(N - 1, int(ceil(maxf(a.x, maxf(b.x, cc.x)))))
		var y0 := maxi(0, int(floor(minf(a.y, minf(b.y, cc.y)))))
		var y1 := mini(N - 1, int(ceil(maxf(a.y, maxf(b.y, cc.y)))))
		if x0 > x1 or y0 > y1:
			continue
		var p0 := pos[idx[t * 3]]
		var fn := (pos[idx[t * 3 + 1]] - p0).cross(pos[idx[t * 3 + 2]] - p0)
		fn = fn.normalized() if fn.length_squared() > 1e-30 else Vector3.ZERO
		var fnv := Vector3(fn.dot(vb.x), fn.dot(vb.y), fn.dot(vb.z))
		var inv_area := 1.0 / area
		var smooth := vnorm.size() == pos.size()
		var n0 := Vector3.ZERO
		var n1 := Vector3.ZERO
		var n2 := Vector3.ZERO
		if smooth:
			n0 = vnorm[idx[t * 3]]
			n1 = vnorm[idx[t * 3 + 1]]
			n2 = vnorm[idx[t * 3 + 2]]
		var tri_part := -1 if part.is_empty() else part[t]
		for y in range(y0, y1 + 1):
			var py := float(y) + 0.5
			for x in range(x0, x1 + 1):
				var px := float(x) + 0.5
				var w0 := ((b.x - px) * (cc.y - py) - (b.y - py) * (cc.x - px)) * inv_area
				var w1 := ((cc.x - px) * (a.y - py) - (cc.y - py) * (a.x - px)) * inv_area
				var w2 := 1.0 - w0 - w1
				if w0 < -1e-6 or w1 < -1e-6 or w2 < -1e-6:
					continue
				var z := w0 * a.z + w1 * b.z + w2 * cc.z
				var k := y * N + x
				if z > depth[k]:
					depth[k] = z
					if smooth:
						var ni := (n0 * w0 + n1 * w1 + n2 * w2).normalized()
						nrm[k] = Vector3(ni.dot(vb.x), ni.dot(vb.y), ni.dot(vb.z))
					else:
						nrm[k] = fnv
					pid[k] = tri_part
	return {"depth": depth, "nrm": nrm, "pid": pid, "N": N, "px_m": 2.0 * half / float(N)}


## Soma por janela (w×w) via imagem integral; retorna valor médio máximo entre janelas
## centradas em pixels da máscara.
static func _window_max(err: PackedFloat32Array, centers: PackedByteArray, N: int, w: int) -> float:
	var S := PackedFloat64Array()
	S.resize((N + 1) * (N + 1))
	for y in N:
		var rowacc := 0.0
		for x in N:
			rowacc += err[y * N + x]
			S[(y + 1) * (N + 1) + (x + 1)] = S[y * (N + 1) + (x + 1)] + rowacc
	var r := w / 2
	var best := 0.0
	for y in range(r, N - r):
		for x in range(r, N - r):
			if centers[y * N + x] == 0:
				continue
			var xa := x - r
			var ya := y - r
			var xb := x + r + 1
			var yb := y + r + 1
			var sm := S[yb * (N + 1) + xb] - S[ya * (N + 1) + xb] - S[yb * (N + 1) + xa] + S[ya * (N + 1) + xa]
			best = maxf(best, sm / float(w * w))
	return best


## Compara render A (teste) com B (referência). Pixels só num dos dois = erro de silhueta
## (profundidade = cap_m, normal = 90°).
static func compare(A: Dictionary, B: Dictionary, win: int, cap_m: float) -> Dictionary:
	var N: int = int(A["N"])
	var da: PackedFloat32Array = A["depth"]
	var db: PackedFloat32Array = B["depth"]
	var na: PackedVector3Array = A["nrm"]
	var nb: PackedVector3Array = B["nrm"]
	var inter := 0
	var uni := 0
	var ed := PackedFloat32Array()
	ed.resize(N * N)
	var en := PackedFloat32Array()
	en.resize(N * N)
	var centers := PackedByteArray()
	centers.resize(N * N)
	var vals_d := PackedFloat32Array()
	var vals_n := PackedFloat32Array()
	for k in N * N:
		var ia := da[k] > EMPTY * 0.5
		var ib := db[k] > EMPTY * 0.5
		if ia or ib:
			uni += 1
			centers[k] = 1
			if ia and ib:
				inter += 1
				ed[k] = absf(da[k] - db[k])
				en[k] = rad_to_deg(na[k].angle_to(nb[k]))
			else:
				ed[k] = cap_m
				en[k] = 90.0
			vals_d.append(ed[k])
			vals_n.append(en[k])
	var iou := 1.0 if uni == 0 else float(inter) / float(uni)
	return {
		"iou": iou,
		"depth_mean": MX.mean(vals_d), "depth_p95": MX.percentile(vals_d, 0.95),
		"depth_win_max": _window_max(ed, centers, N, win),
		"nrm_mean": MX.mean(vals_n), "nrm_p95": MX.percentile(vals_n, 0.95),
		"nrm_win_max": _window_max(en, centers, N, win),
		"err_depth": ed, "err_nrm": en,
	}


static func shade_image(R: Dictionary) -> Image:
	var N: int = int(R["N"])
	var img := Image.create_empty(N, N, false, Image.FORMAT_RGB8)
	var depth: PackedFloat32Array = R["depth"]
	var nrm: PackedVector3Array = R["nrm"]
	var L := Vector3(-0.4, 0.6, 0.7).normalized()
	for y in N:
		for x in N:
			var k := y * N + x
			if depth[k] <= EMPTY * 0.5:
				img.set_pixel(x, y, Color(0.12, 0.12, 0.14))
			else:
				var l := clampf(nrm[k].dot(L), 0.0, 1.0) * 0.8 + 0.15
				img.set_pixel(x, y, Color(l, l * 0.92, l * 0.85))
	return img


static func heat_image(err: PackedFloat32Array, N: int, vmax: float) -> Image:
	var img := Image.create_empty(N, N, false, Image.FORMAT_RGB8)
	for y in N:
		for x in N:
			var v := clampf(err[y * N + x] / vmax, 0.0, 1.0)
			img.set_pixel(x, y, Color(v, 0.15 * (1.0 - v), 1.0 - v) if v > 0.0 else Color(0, 0, 0))
	return img
