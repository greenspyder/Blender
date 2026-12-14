extends RefCounted
## Rodada 2 — transferência com consistência geodésica e correção de meio gradiente.
## Espelho de tools/ref_python/sandbox_r2.py (consistency, gradients, weights_from).
##
## Consistência geodésica: o ponto casado de um vértice-alvo deve ficar, NA FONTE, a
## distância geodésica compatível com os pontos casados dos vizinhos do alvo. Numa costura
## côncava (virilha) o ponto errado está perto em linha reta mas longe (ou desconectado)
## pela superfície — o que normais alinhadas não conseguem distinguir.
## Meio gradiente: w(q) = Σ b_k (w_k + ½ g_k·(q − p_k)); exata para campos quadráticos
## (a interpolação linear e a média das expansões de Taylor erram com sinais opostos).

const GRID = preload("res://src/grid.gd")
const GEO = preload("res://src/geo.gd")
const NB := 17


## Matches: {"tri": PackedInt32Array, "bary": PackedVector3Array, "q": PackedVector3Array, "d": PackedFloat64Array}
static func empty_matches(n: int) -> Dictionary:
	var m := {"tri": PackedInt32Array(), "bary": PackedVector3Array(), "q": PackedVector3Array(), "d": PackedFloat64Array()}
	m["tri"].resize(n)
	m["bary"].resize(n)
	m["q"].resize(n)
	m["d"].resize(n)
	return m


static func match_all(src: Dictionary, tgt: Dictionary, grid, by_region: bool) -> Dictionary:
	var tp: PackedVector3Array = tgt["pos"]
	var tpart: PackedInt32Array = tgt["part"]
	var sp: PackedVector3Array = src["pos"]
	var st: PackedInt32Array = src["tris"]
	var tri := PackedInt32Array()
	var bary := PackedVector3Array()
	var q := PackedVector3Array()
	var d := PackedFloat64Array()
	for i in tp.size():
		var r: Array = grid.closest(tp[i], tpart[i] if by_region else -1)
		var t: int = r[0]
		var bc: Vector3 = r[1]
		tri.append(t)
		bary.append(bc)
		q.append(sp[st[3 * t]] * bc.x + sp[st[3 * t + 1]] * bc.y + sp[st[3 * t + 2]] * bc.z)
		d.append(r[2])
	return {"tri": tri, "bary": bary, "q": q, "d": d}


# ------------------------------------------------------------------ grafo e geodésica
static func src_graph(src: Dictionary) -> Dictionary:
	var pos: PackedVector3Array = src["pos"]
	var E: PackedInt32Array = src["edges"]
	var nbr: Array = []
	var nbl: Array = []
	for i in pos.size():
		nbr.append(PackedInt32Array())
		nbl.append(PackedFloat64Array())
	var tot := 0.0
	for e in range(0, E.size(), 2):
		var a := E[e]
		var b := E[e + 1]
		var l := pos[a].distance_to(pos[b])
		tot += l
		var ra: PackedInt32Array = nbr[a]
		ra.append(b)
		nbr[a] = ra
		var rb: PackedInt32Array = nbr[b]
		rb.append(a)
		nbr[b] = rb
		var la: PackedFloat64Array = nbl[a]
		la.append(l)
		nbl[a] = la
		var lb: PackedFloat64Array = nbl[b]
		lb.append(l)
		nbl[b] = lb
	var vt: Array = []
	for i in pos.size():
		vt.append(PackedInt32Array())
	var T: PackedInt32Array = src["tris"]
	for t in T.size() / 3:
		for k in 3:
			var arr: PackedInt32Array = vt[T[3 * t + k]]
			arr.append(t)
			vt[T[3 * t + k]] = arr
	return {"nbr": nbr, "nbl": nbl, "h": tot / (E.size() / 2), "vert_tris": vt}


static func _hpush(hk: PackedFloat64Array, hv: PackedInt32Array, k: float, v: int) -> void:
	hk.append(k)
	hv.append(v)
	var i := hk.size() - 1
	while i > 0:
		var p := (i - 1) >> 1
		if hk[p] <= hk[i]:
			break
		var tk := hk[p]
		hk[p] = hk[i]
		hk[i] = tk
		var tv := hv[p]
		hv[p] = hv[i]
		hv[i] = tv
		i = p


static func _hpop(hk: PackedFloat64Array, hv: PackedInt32Array) -> Array:
	var k := hk[0]
	var v := hv[0]
	var last := hk.size() - 1
	hk[0] = hk[last]
	hv[0] = hv[last]
	hk.resize(last)
	hv.resize(last)
	var i := 0
	var n := hk.size()
	while true:
		var l := 2 * i + 1
		var r := l + 1
		var m := i
		if l < n and hk[l] < hk[m]:
			m = l
		if r < n and hk[r] < hk[m]:
			m = r
		if m == i:
			break
		var tk := hk[m]
		hk[m] = hk[i]
		hk[i] = tk
		var tv := hv[m]
		hv[m] = hv[i]
		hv[i] = tv
		i = m
	return [k, v]


## Dijkstra limitado: {vértice: distância} para distâncias ≤ radius.
static func geo_ball(g: Dictionary, seeds: Array, radius: float) -> Dictionary:
	var dist := {}
	var hk := PackedFloat64Array()
	var hv := PackedInt32Array()
	for s: int in seeds:
		if not dist.has(s):
			dist[s] = 0.0
			_hpush(hk, hv, 0.0, s)
	var nbr: Array = g["nbr"]
	var nbl: Array = g["nbl"]
	while hk.size() > 0:
		var kv := _hpop(hk, hv)
		var d: float = kv[0]
		var v: int = kv[1]
		if d > float(dist.get(v, INF)):
			continue
		var ns: PackedInt32Array = nbr[v]
		var ls: PackedFloat64Array = nbl[v]
		for k in ns.size():
			var nd := d + ls[k]
			var w := ns[k]
			if nd <= radius and nd < float(dist.get(w, INF)):
				dist[w] = nd
				_hpush(hk, hv, nd, w)
	return dist


static func _argmax3(b: Vector3) -> int:
	if b.x >= b.y and b.x >= b.z:
		return 0
	return 1 if b.y >= b.z else 2


static func consistency(src: Dictionary, tgt: Dictionary, m: Dictionary, g: Dictionary, ring2: Array) -> Dictionary:
	var st: PackedInt32Array = src["tris"]
	var sp: PackedVector3Array = src["pos"]
	var tp: PackedVector3Array = tgt["pos"]
	var h: float = g["h"]
	var vt: Array = g["vert_tris"]
	var mt: PackedInt32Array = m["tri"]
	var mb: PackedVector3Array = m["bary"]
	var anchor := PackedInt32Array()
	for i in tp.size():
		anchor.append(st[3 * mt[i] + _argmax3(mb[i])])
	var ot: PackedInt32Array = (m["tri"] as PackedInt32Array).duplicate()
	var ob: PackedVector3Array = (m["bary"] as PackedVector3Array).duplicate()
	var oq: PackedVector3Array = (m["q"] as PackedVector3Array).duplicate()
	var od: PackedFloat64Array = (m["d"] as PackedFloat64Array).duplicate()
	var n_inc := 0
	var n_fix := 0
	for i in tp.size():
		var js: PackedInt32Array = ring2[i]
		if js.is_empty():
			continue
		var G := PackedFloat64Array()
		var gmax := 0.0
		var dmax := 0.0
		for j in js:
			var dij := tp[i].distance_to(tp[j])
			dmax = maxf(dmax, dij)
			G.append(2.0 * dij + 2.0 * h)
			gmax = maxf(gmax, 2.0 * dij + 2.0 * h)
		var ball := geo_ball(g, [anchor[i]], gmax)
		var ncons := 0
		var seeds := {}
		for k in js.size():
			var aj := anchor[js[k]]
			if float(ball.get(aj, INF)) <= G[k]:
				ncons += 1
			else:
				seeds[aj] = true
		if 2 * ncons < js.size():
			n_inc += 1
			var region := geo_ball(g, seeds.keys(), 2.0 * dmax + 2.0 * h)
			var cand := {}
			for v: int in region:
				for t in (vt[v] as PackedInt32Array):
					if region.has(st[3 * t]) and region.has(st[3 * t + 1]) and region.has(st[3 * t + 2]):
						cand[t] = true
			if cand.is_empty():
				continue
			var keys: Array = cand.keys()
			keys.sort()
			var best := INF
			var bt := -1
			var bb := Vector3.ZERO
			for t: int in keys:
				var a := sp[st[3 * t]]
				var b := sp[st[3 * t + 1]]
				var c := sp[st[3 * t + 2]]
				var bc := GRID.closest_bary(tp[i], a, b, c)
				var dd := tp[i].distance_to(a * bc.x + b * bc.y + c * bc.z)
				if dd < best:
					best = dd
					bt = t
					bb = bc
			ot[i] = bt
			ob[i] = bb
			oq[i] = sp[st[3 * bt]] * bb.x + sp[st[3 * bt + 1]] * bb.y + sp[st[3 * bt + 2]] * bb.z
			od[i] = best
			n_fix += 1
	return {"tri": ot, "bary": ob, "q": oq, "d": od, "info": {"inconsistentes": n_inc, "reprojetados": n_fix}}


# ------------------------------------------------------------------ meio gradiente
## Gradiente por vértice-fonte (mínimos quadrados no anel-1, ridge λ = 1e-3·média|d|²).
## Retorna PackedFloat64Array V*3*NB (layout: [v][eixo][osso]).
static func gradients(src: Dictionary, Ws: PackedFloat64Array) -> PackedFloat64Array:
	var pos: PackedVector3Array = src["pos"]
	var adj: Array = src["adj"]
	var V := pos.size()
	var sum := 0.0
	var cnt := 0
	for k in V:
		for j in (adj[k] as PackedInt32Array):
			sum += pos[j].distance_squared_to(pos[k])
			cnt += 1
	var lam := 1e-3 * sum / cnt
	var G := PackedFloat64Array()
	G.resize(V * 3 * NB)
	G.fill(0.0)
	for k in V:
		var a00 := lam
		var a01 := 0.0
		var a02 := 0.0
		var a11 := lam
		var a12 := 0.0
		var a22 := lam
		var nb: PackedInt32Array = adj[k]
		var rhs := PackedFloat64Array()
		rhs.resize(3 * NB)
		rhs.fill(0.0)
		for j in nb:
			var dx: float = pos[j].x - pos[k].x
			var dy: float = pos[j].y - pos[k].y
			var dz: float = pos[j].z - pos[k].z
			a00 += dx * dx
			a01 += dx * dy
			a02 += dx * dz
			a11 += dy * dy
			a12 += dy * dz
			a22 += dz * dz
			for b in NB:
				var dw := Ws[j * NB + b] - Ws[k * NB + b]
				rhs[b] += dx * dw
				rhs[NB + b] += dy * dw
				rhs[2 * NB + b] += dz * dw
		# inversa simétrica 3x3 (dupla precisão)
		var c00 := a11 * a22 - a12 * a12
		var c01 := a02 * a12 - a01 * a22
		var c02 := a01 * a12 - a02 * a11
		var c11 := a00 * a22 - a02 * a02
		var c12 := a01 * a02 - a00 * a12
		var c22 := a00 * a11 - a01 * a01
		var det := a00 * c00 + a01 * c01 + a02 * c02
		var inv := 1.0 / det
		for b in NB:
			var rx := rhs[b]
			var ry := rhs[NB + b]
			var rz := rhs[2 * NB + b]
			G[(k * 3 + 0) * NB + b] = (c00 * rx + c01 * ry + c02 * rz) * inv
			G[(k * 3 + 1) * NB + b] = (c01 * rx + c11 * ry + c12 * rz) * inv
			G[(k * 3 + 2) * NB + b] = (c02 * rx + c12 * ry + c22 * rz) * inv
	return G


static func weights_from(src: Dictionary, Ws: PackedFloat64Array, G: PackedFloat64Array, m: Dictionary, mg: bool) -> PackedFloat64Array:
	var st: PackedInt32Array = src["tris"]
	var sp: PackedVector3Array = src["pos"]
	var mt: PackedInt32Array = m["tri"]
	var mb: PackedVector3Array = m["bary"]
	var mq: PackedVector3Array = m["q"]
	var n := mt.size()
	var W := PackedFloat64Array()
	W.resize(n * NB)
	W.fill(0.0)
	for i in n:
		var bc := mb[i]
		var bw := [bc.x, bc.y, bc.z]
		for k in 3:
			var v := st[3 * mt[i] + k]
			var wk: float = bw[k]
			var dq := mq[i] - sp[v]
			for b in NB:
				var w := Ws[v * NB + b]
				if mg:
					w += 0.5 * (dq.x * G[(v * 3) * NB + b] + dq.y * G[(v * 3 + 1) * NB + b] + dq.z * G[(v * 3 + 2) * NB + b])
				W[i * NB + b] += wk * w
	for i in n:
		var s := 0.0
		for b in NB:
			if W[i * NB + b] < 0.0:
				W[i * NB + b] = 0.0
			s += W[i * NB + b]
		for b in NB:
			W[i * NB + b] /= s
	return W


static func robust_flags(src: Dictionary, tgt: Dictionary, m: Dictionary) -> PackedByteArray:
	var tp: PackedVector3Array = tgt["pos"]
	var tn: PackedVector3Array = tgt["normals"]
	var sn: PackedVector3Array = src["normals"]
	var st: PackedInt32Array = src["tris"]
	var mt: PackedInt32Array = m["tri"]
	var mb: PackedVector3Array = m["bary"]
	var md: PackedFloat64Array = m["d"]
	var lo := tp[0]
	var hi := tp[0]
	for p in tp:
		lo = lo.min(p)
		hi = hi.max(p)
	var dthr := 0.05 * (hi - lo).length()
	var cos_t := cos(deg_to_rad(35.0))
	var ok := PackedByteArray()
	ok.resize(tp.size())
	for i in tp.size():
		var t := mt[i]
		var n := (sn[st[3 * t]] * mb[i].x + sn[st[3 * t + 1]] * mb[i].y + sn[st[3 * t + 2]] * mb[i].z).normalized()
		ok[i] = 1 if (md[i] <= dthr and n.dot(tn[i]) >= cos_t) else 0
	return ok
