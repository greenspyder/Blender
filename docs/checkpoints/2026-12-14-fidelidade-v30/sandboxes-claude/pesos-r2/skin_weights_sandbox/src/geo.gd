extends RefCounted
## Geometria procedural (tubos por parte do corpo), pesos "verdade",
## adjacência, normais, arestas e anéis-k. Nenhum asset externo.

const SK = preload("res://src/sk.gd")
const NB := 17
const REGIONS := ["abdomen", "peito", "coxa", "canela", "pe", "braco", "antebraco"]
const B_TRUE := 0.05
const B_RAW := 0.005


static func ss(e0: float, e1: float, x: float) -> float:
	var t := clampf((x - e0) / (e1 - e0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func interp(xs: Array, ys: Array, x: float) -> float:
	if x <= float(xs[0]):
		return ys[0]
	for k in range(1, xs.size()):
		if x <= float(xs[k]):
			var t := (x - float(xs[k - 1])) / (float(xs[k]) - float(xs[k - 1]))
			return lerpf(float(ys[k - 1]), float(ys[k]), t)
	return ys[ys.size() - 1]


static func parts_spec(sk: Dictionary) -> Array:
	var P: Array = []
	P.append({"name": "torso", "side": 0, "p0": Vector3(0, 0.97, 0), "p1": Vector3(0, 1.50, 0),
		"ts": [0.0, 0.08, 0.23, 0.38, 0.53], "sx": [0.165, 0.16, 0.13, 0.15, 0.16],
		"sz": [0.11, 0.105, 0.095, 0.11, 0.10], "seg_hi": 36, "seg_lo": 16})
	for si in 2:
		var side := "L" if si == 0 else "R"
		var mir := si == 1
		var sh: Vector3 = sk["heads"][SK.bi(sk, "upperarm_" + side)]
		var tip: Vector3 = sk["tails"][SK.bi(sk, "hand_" + side)]
		P.append({"name": "arm_" + side, "side": si + 1, "p0": sh, "p1": tip,
			"ts": [0.0, 0.28, 0.53, 0.61], "sx": [0.045, 0.04, 0.03, 0.025], "sz": null, "seg_hi": 18, "seg_lo": 10})
		P.append({"name": "leg_" + side, "side": si + 1, "p0": SK._m(Vector3(0.09, 0.97, 0), mir),
			"p1": SK._m(Vector3(0.09, 0.07, 0), mir),
			"ts": [0.0, 0.03, 0.45, 0.67, 0.90], "sx": [0.078, 0.078, 0.05, 0.055, 0.04], "sz": null, "seg_hi": 24, "seg_lo": 12})
		P.append({"name": "foot_" + side, "side": si + 1, "p0": SK._m(Vector3(0.09, 0.06, -0.05), mir),
			"p1": SK._m(Vector3(0.09, 0.03, 0.17), mir),
			"ts": [0.0, 0.05, 0.222], "sx": [0.04, 0.042, 0.03], "sz": null, "seg_hi": 14, "seg_lo": 8})
	return P


static func region_index(spec: Dictionary, s: float, p: Vector3) -> int:
	var n: String = spec["name"]
	if n == "torso":
		return 1 if p.y >= 1.25 - 1e-6 else 0
	if n.begins_with("leg"):
		return 2 if s < 0.45 - 1e-6 else 3
	if n.begins_with("foot"):
		return 4
	return 5 if s < 0.28 - 1e-6 else 6


## density: "hi" (anéis a 0.012 m) ou "lo" (0.035 m, fase deslocada meia célula).
static func build_mesh(sk: Dictionary, density: String, offset: float) -> Dictionary:
	var spacing := 0.012 if density == "hi" else 0.035
	var pos := PackedVector3Array()
	var part := PackedInt32Array()
	var sval := PackedFloat64Array()
	var tris := PackedInt32Array()
	var specs := parts_spec(sk)
	for pi in specs.size():
		var sp: Dictionary = specs[pi]
		var p0: Vector3 = sp["p0"]
		var d: Vector3 = (sp["p1"] as Vector3) - p0
		var L := d.length()
		d = d / L
		var ref := Vector3(0, 0, 1) if absf(d.z) < 0.9 else Vector3(0, 1, 0)
		var u := ref.cross(d).normalized()
		var v := d.cross(u)
		var M: int = sp["seg_hi"] if density == "hi" else sp["seg_lo"]
		var phase := 0.0 if density == "hi" else PI / M
		var nr := maxi(2, int(round(L / spacing)) + 1)
		var base := pos.size()
		for i in nr:
			var s := L * i / (nr - 1)
			var rx := interp(sp["ts"], sp["sx"], s) + offset
			var rz := rx
			if sp["sz"] != null:
				rz = interp(sp["ts"], sp["sz"], s) + offset
			for j in M:
				var a := TAU * j / M + phase
				pos.append(p0 + d * s + u * (rx * cos(a)) + v * (rz * sin(a)))
				part.append(pi)
				sval.append(s)
		var tstart := tris.size()
		for i in nr - 1:
			for j in M:
				var a := base + i * M + j
				var b := base + i * M + (j + 1) % M
				var c := base + (i + 1) * M + j
				var dd := base + (i + 1) * M + (j + 1) % M
				tris.append_array(PackedInt32Array([a, c, b, b, c, dd]))
		# orientar para fora
		var acc := 0.0
		for t in range(tstart, tris.size(), 3):
			var A := pos[tris[t]]
			var n := (pos[tris[t + 1]] - A).cross(pos[tris[t + 2]] - A)
			var cen := (A + pos[tris[t + 1]] + pos[tris[t + 2]]) / 3.0
			var rel := cen - p0
			var radial := rel - d * rel.dot(d)
			acc += n.dot(radial)
		if acc < 0.0:
			for t in range(tstart, tris.size(), 3):
				var tmp := tris[t + 1]
				tris[t + 1] = tris[t + 2]
				tris[t + 2] = tmp
	var region := PackedInt32Array()
	var side := PackedInt32Array()
	for i in pos.size():
		var sp: Dictionary = specs[part[i]]
		region.append(region_index(sp, sval[i], pos[i]))
		side.append(sp["side"])
	var mesh := {"pos": pos, "tris": tris, "part": part, "s": sval, "region": region, "side": side}
	mesh["normals"] = vertex_normals(pos, tris)
	mesh["adj"] = adjacency(pos.size(), tris)
	mesh["edges"] = edges_of(pos.size(), tris)
	return mesh


static func vertex_normals(pos: PackedVector3Array, tris: PackedInt32Array) -> PackedVector3Array:
	var vn := PackedVector3Array()
	vn.resize(pos.size())
	for t in range(0, tris.size(), 3):
		var a := pos[tris[t]]
		var n := (pos[tris[t + 1]] - a).cross(pos[tris[t + 2]] - a)
		for k in 3:
			vn[tris[t + k]] += n
	for i in vn.size():
		vn[i] = vn[i].normalized()
	return vn


static func adjacency(nv: int, tris: PackedInt32Array) -> Array:
	var sets: Array = []
	for i in nv:
		sets.append({})
	for t in range(0, tris.size(), 3):
		var a := tris[t]
		var b := tris[t + 1]
		var c := tris[t + 2]
		sets[a][b] = true; sets[a][c] = true
		sets[b][a] = true; sets[b][c] = true
		sets[c][a] = true; sets[c][b] = true
	var out: Array = []
	for i in nv:
		var arr := PackedInt32Array(sets[i].keys())
		arr.sort()
		out.append(arr)
	return out


static func edges_of(nv: int, tris: PackedInt32Array) -> PackedInt32Array:
	var seen := {}
	var e := PackedInt32Array()
	for t in range(0, tris.size(), 3):
		for k in 3:
			var a := tris[t + k]
			var b := tris[t + (k + 1) % 3]
			var lo := mini(a, b)
			var hi := maxi(a, b)
			var key := lo * nv + hi
			if not seen.has(key):
				seen[key] = true
				e.append(lo)
				e.append(hi)
	return e


static func k_ring(mesh: Dictionary, k: int) -> Array:
	var adj: Array = mesh["adj"]
	var out: Array = []
	for i in adj.size():
		var seen := {i: true}
		var front: Array = [i]
		for _r in k:
			var nxt: Array = []
			for v: int in front:
				for n: int in adj[v]:
					if not seen.has(n):
						seen[n] = true
						nxt.append(n)
			front = nxt
		seen.erase(i)
		var arr := PackedInt32Array(seen.keys())
		arr.sort()
		out.append(arr)
	return out


# ------------------------------------------------------------- pesos verdade
static func _chain(W: PackedFloat64Array, row: int, s: float, bones: Array, joints: Array, b: float) -> PackedFloat64Array:
	var S: Array = []
	for j: float in joints:
		S.append(ss(j - b, j + b, s))
	var o := row * NB
	W[o + int(bones[0])] += 1.0 - float(S[0])
	for k in range(1, bones.size() - 1):
		W[o + int(bones[k])] += float(S[k - 1]) - float(S[k])
	W[o + int(bones[bones.size() - 1])] += float(S[S.size() - 1])
	return W


static func truth_weights(sk: Dictionary, mesh: Dictionary, b: float) -> PackedFloat64Array:
	var specs := parts_spec(sk)
	var pos: PackedVector3Array = mesh["pos"]
	var W := PackedFloat64Array()
	W.resize(pos.size() * NB)
	W.fill(0.0)
	for i in pos.size():
		var sp: Dictionary = specs[mesh["part"][i]]
		var s: float = mesh["s"][i]
		var p := pos[i]
		var n: String = sp["name"]
		var side := "L" if int(sp["side"]) == 1 else "R"
		if n == "torso":
			W = _chain(W, i, p.y, [SK.bi(sk, "pelvis"), SK.bi(sk, "spine"), SK.bi(sk, "chest")], [1.05, 1.25], b)
			for si in 2:
				var sd := "L" if si == 0 else "R"
				var sgn := 1.0 if si == 0 else -1.0
				var c := ss(1.34, 1.46, p.y) * ss(0.05, 0.14, sgn * p.x) * 0.7
				for bb in NB:
					W[i * NB + bb] *= (1.0 - c)
				W[i * NB + SK.bi(sk, "clav_" + sd)] += c
		elif n.begins_with("leg"):
			W = _chain(W, i, s, [SK.bi(sk, "pelvis"), SK.bi(sk, "thigh_" + side), SK.bi(sk, "shin_" + side),
				SK.bi(sk, "foot_" + side)], [0.02, 0.45, 0.89], b)
		elif n.begins_with("foot"):
			var p0: Vector3 = sp["p0"]
			var d: Vector3 = ((sp["p1"] as Vector3) - p0).normalized()
			var sj: float = ((sk["heads"][SK.bi(sk, "foot_" + side)] as Vector3) - p0).dot(d)
			W = _chain(W, i, s, [SK.bi(sk, "shin_" + side), SK.bi(sk, "foot_" + side)], [sj], maxf(b, 0.005))
		else:
			W = _chain(W, i, s, [SK.bi(sk, "clav_" + side), SK.bi(sk, "upperarm_" + side),
				SK.bi(sk, "forearm_" + side), SK.bi(sk, "hand_" + side)], [0.02, 0.28, 0.53], b)
	return W


static func hash01(i: int, k: int) -> float:
	var x := sin(i * 12.9898 + k * 78.233) * 43758.5453
	return x - floorf(x)


## "Ruído de pintura": até 3 ossos vizinhos (1 salto do dominante) com +0.02.
static func add_paint_noise(sk: Dictionary, W0: PackedFloat64Array) -> PackedFloat64Array:
	var W := W0.duplicate()
	var nv := W.size() / NB
	var H: Array = sk["hops"]
	for i in nv:
		var o := i * NB
		var dom := 0
		for b in NB:
			if W[o + b] > W[o + dom]:
				dom = b
		var added := 0
		var hrow: PackedInt32Array = H[dom]
		for b in NB:
			if added >= 3:
				break
			if hrow[b] == 1 and W[o + b] <= 0.0 and hash01(i, b) > 0.4:
				W[o + b] += 0.02
				added += 1
		var sum := 0.0
		for b in NB:
			sum += W[o + b]
		for b in NB:
			W[o + b] /= sum
	return W
