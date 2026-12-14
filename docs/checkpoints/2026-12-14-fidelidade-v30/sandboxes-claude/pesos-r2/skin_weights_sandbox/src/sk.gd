extends RefCounted
## Esqueleto procedural, poses, cinemática direta (FK) e LBS em CPU.
## Matemática idêntica à réplica tools/ref_python/sandbox_ref.py.
## Convenção: Y para cima, personagem olhando para +Z, lado L em +X.
## Na pose de repouso todos os ossos têm orientação identidade, então a
## matriz de skinning é S_b(x) = Rg_b * (x - head_b) + head_posado_b.

const NB := 17
const ARM_ANGLE_DEG := 8.0
const POSES := ["ajoelhado", "braco_atras", "peito_fechado", "torcao_antebraco"]


static func adir_l() -> Vector3:
	var a := deg_to_rad(ARM_ANGLE_DEG)
	return Vector3(sin(a), -cos(a), 0.0)


static func _m(v: Vector3, mir: bool) -> Vector3:
	return Vector3(-v.x, v.y, v.z) if mir else v


static func _add(sk: Dictionary, n: String, p: int, h: Vector3, t: Vector3) -> void:
	sk["names"].append(n)
	sk["parents"].append(p)
	sk["heads"].append(h)
	sk["tails"].append(t)


static func build() -> Dictionary:
	var sk := {"names": [], "parents": [], "heads": [], "tails": []}
	_add(sk, "pelvis", -1, Vector3(0, 0.95, 0), Vector3(0, 1.05, 0))
	_add(sk, "spine", 0, Vector3(0, 1.05, 0), Vector3(0, 1.25, 0))
	_add(sk, "chest", 1, Vector3(0, 1.25, 0), Vector3(0, 1.47, 0))
	var ad := adir_l()
	var sh := Vector3(0.21, 1.44, 0.0)
	var el := sh + ad * 0.28
	var wr := el + ad * 0.25
	var ht := wr + ad * 0.08
	for side: String in ["L", "R"]:
		var mir := side == "R"
		var base: int = sk["names"].size()
		_add(sk, "clav_" + side, 2, _m(Vector3(0.03, 1.44, 0), mir), _m(sh, mir))
		_add(sk, "upperarm_" + side, base, _m(sh, mir), _m(el, mir))
		_add(sk, "forearm_" + side, base + 1, _m(el, mir), _m(wr, mir))
		_add(sk, "hand_" + side, base + 2, _m(wr, mir), _m(ht, mir))
	for side: String in ["L", "R"]:
		var mir := side == "R"
		var base: int = sk["names"].size()
		_add(sk, "thigh_" + side, 0, _m(Vector3(0.09, 0.95, 0), mir), _m(Vector3(0.09, 0.52, 0), mir))
		_add(sk, "shin_" + side, base, _m(Vector3(0.09, 0.52, 0), mir), _m(Vector3(0.09, 0.08, 0), mir))
		_add(sk, "foot_" + side, base + 1, _m(Vector3(0.09, 0.08, 0), mir), _m(Vector3(0.09, 0.03, 0.15), mir))
	var index := {}
	for i in sk["names"].size():
		index[sk["names"][i]] = i
	sk["index"] = index
	sk["hops"] = _hops(sk)
	return sk


static func bi(sk: Dictionary, n: String) -> int:
	return sk["index"][n]


static func _hops(sk: Dictionary) -> Array:
	var adj: Array = []
	for b in NB:
		adj.append([])
	for b in NB:
		var p: int = sk["parents"][b]
		if p >= 0:
			adj[b].append(p)
			adj[p].append(b)
	var H: Array = []
	for s in NB:
		var row := PackedInt32Array()
		row.resize(NB)
		row.fill(99)
		row[s] = 0
		var q: Array = [s]
		while q.size() > 0:
			var n: int = q.pop_front()
			for m: int in adj[n]:
				if row[m] == 99:
					row[m] = row[n] + 1
					q.append(m)
		H.append(row)
	return H


static func pose_defs() -> Dictionary:
	var X := Vector3(1, 0, 0)
	var Y := Vector3(0, 1, 0)
	var Z := Vector3(0, 0, 1)
	return {
		"ajoelhado": {"thigh_L": [[X, -90.0]], "shin_L": [[X, 150.0]], "foot_L": [[X, 40.0]]},
		"braco_atras": {"clav_L": [[Y, 20.0]], "upperarm_L": [[X, 60.0], [Z, -25.0]], "forearm_L": [[X, -90.0]]},
		"peito_fechado": {"spine": [[X, 25.0]], "chest": [[X, 20.0]], "clav_L": [[Y, -25.0]],
			"upperarm_L": [[X, -90.0], [Y, -60.0]], "forearm_L": [[X, -60.0]]},
		"torcao_antebraco": {"hand_L": [[adir_l(), 150.0]]},
	}


## Rotações locais; ossos *_L são espelhados para *_R (eixo (x,-y,-z)).
static func local_rotations(sk: Dictionary, pose_name: String, alpha: float) -> Array:
	var R: Array = []
	for b in NB:
		R.append(Basis.IDENTITY)
	var defs: Dictionary = pose_defs()[pose_name]
	for bname: String in defs:
		var targets: Array = [[bname, false]]
		if bname.ends_with("_L"):
			targets.append([bname.substr(0, bname.length() - 1) + "R", true])
		for tg: Array in targets:
			var M := Basis.IDENTITY
			for op: Array in defs[bname]:
				var ax: Vector3 = op[0]
				if tg[1]:
					ax = Vector3(ax.x, -ax.y, -ax.z)
				M = Basis(ax.normalized(), deg_to_rad(float(op[1]) * alpha)) * M
			R[bi(sk, tg[0])] = M
	return R


## Retorna {"rg": Array[Basis], "ph": PackedVector3Array, "pt": PackedVector3Array, "xf": Array[Transform3D]}
static func fk(sk: Dictionary, rloc: Array) -> Dictionary:
	var rg: Array = []
	rg.resize(NB)
	var ph := PackedVector3Array()
	ph.resize(NB)
	var pt := PackedVector3Array()
	pt.resize(NB)
	var xf: Array = []
	xf.resize(NB)
	for b in NB:
		var p: int = sk["parents"][b]
		var hb: Vector3 = sk["heads"][b]
		if p < 0:
			rg[b] = rloc[b]
			ph[b] = hb
		else:
			var rp: Basis = rg[p]
			rg[b] = rp * (rloc[b] as Basis)
			ph[b] = rp * (hb - (sk["heads"][p] as Vector3)) + ph[p]
		var rb: Basis = rg[b]
		pt[b] = rb * ((sk["tails"][b] as Vector3) - hb) + ph[b]
		xf[b] = Transform3D(rb, ph[b] - rb * hb)
	return {"rg": rg, "ph": ph, "pt": pt, "xf": xf}


## LBS em CPU com pesos densos (V*NB).
static func lbs(pos: PackedVector3Array, W: PackedFloat64Array, f: Dictionary) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(pos.size())
	var xf: Array = f["xf"]
	for i in pos.size():
		var p := pos[i]
		var acc := Vector3.ZERO
		var o := i * NB
		for b in NB:
			var w := W[o + b]
			if w > 0.0:
				acc += ((xf[b] as Transform3D) * p) * w
		out[i] = acc
	return out


static func seg_dist(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / ab.dot(ab), 0.0, 1.0)
	return p.distance_to(a + ab * t)
