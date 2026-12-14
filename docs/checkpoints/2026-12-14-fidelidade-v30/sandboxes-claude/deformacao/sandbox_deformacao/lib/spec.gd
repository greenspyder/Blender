extends RefCounted
## Construção procedural de corpos de prova (tubo de seção elíptica com massas).
## Eixo do membro = +X; junta em s = 0; segmento A em s<0, segmento B em s>0.
## Seção: y = a·cos(phi), z = b·sin(phi). phi = 0 aponta para +Y (lado interno da dobra).

const MX = preload("res://lib/mx.gd")


## Distribuição de loops axiais. cfg: L1, L2, spacing_out, zones=[[s0,s1,spacing],...].
## Dentro de uma zona o espaçamento da zona SUBSTITUI o externo (permite zona esparsa).
static func loops_from(cfg: Dictionary) -> PackedFloat32Array:
	var L1: float = cfg["L1"]
	var L2: float = cfg["L2"]
	var base: float = cfg["spacing_out"]
	var zones: Array = cfg.get("zones", [])
	var out := PackedFloat32Array()
	var s := -L1
	out.append(s)
	var guard := 0
	while s < L2 - 1e-7 and guard < 100000:
		guard += 1
		var sp := base
		for z in zones:
			if s >= float(z[0]) - 1e-7 and s < float(z[1]) - 1e-7:
				sp = float(z[2])
		var nxt := s + sp
		for z in zones:
			var z0 := float(z[0])
			var z1 := float(z[1])
			if s < z0 - 1e-7 and nxt > z0 + 1e-7:
				nxt = z0
			if s < z1 - 1e-7 and nxt > z1 + 1e-7:
				nxt = z1
		nxt = minf(nxt, L2)
		# evita anel degenerado colado
		if nxt - s < 1e-5:
			nxt = minf(s + 1e-5, L2)
		out.append(nxt)
		s = nxt
	return out


static func phis_uniform(n: int) -> PackedFloat32Array:
	var o := PackedFloat32Array()
	for j in n:
		o.append(TAU * float(j) / float(n))
	return o


## Amostras angulares concentradas perto de `centers` (densidade 1 + gain·gauss).
static func phis_adaptive(n: int, centers: Array, sigma: float, gain: float) -> PackedFloat32Array:
	var bins := 2880
	var cdf := PackedFloat64Array()
	cdf.resize(bins + 1)
	cdf[0] = 0.0
	for i in bins:
		var ph := TAU * (float(i) + 0.5) / float(bins)
		var dens := 1.0
		for c in centers:
			var dp := MX.wrap_pi(ph - float(c))
			dens += gain * exp(-dp * dp / (2.0 * sigma * sigma))
		cdf[i + 1] = cdf[i] + dens
	var total := cdf[bins]
	var o := PackedFloat32Array()
	var k := 0
	for j in n:
		var target := total * float(j) / float(n)
		while k < bins and cdf[k + 1] < target:
			k += 1
		var span := cdf[k + 1] - cdf[k]
		var fr := 0.0 if span <= 0.0 else (target - cdf[k]) / span
		o.append(TAU * (float(k) + fr) / float(bins))
	return o


## Offset local da seção (0, y, z) incluindo massas (bumps) ao longo da normal.
static func section_offset(a: float, b: float, ph: float, s: float, bumps: Array) -> Vector3:
	var e := Vector3(0.0, a * cos(ph), b * sin(ph))
	if bumps.is_empty():
		return e
	var n := Vector3(0.0, cos(ph) / a, sin(ph) / b).normalized()
	var rmean := 0.5 * (a + b)
	var disp := 0.0
	for bp in bumps:
		var ds := s - float(bp["s"])
		var darc := MX.wrap_pi(ph - float(bp["phi"])) * rmean
		var w: float = bp["w"]
		disp += float(bp["h"]) * exp(-(ds * ds + darc * darc) / (2.0 * w * w))
	return e + n * disp


## Monta malha fechada (tampas em leque). Retorna Dictionary com arrays por vértice.
static func build(cfg: Dictionary) -> Dictionary:
	var a: float = cfg["a"]
	var b: float = cfg["b"]
	var bumps: Array = cfg.get("bumps", [])
	var loops := loops_from(cfg)
	var phis: PackedFloat32Array = cfg["phis"]
	var na := phis.size()
	var nr := loops.size()
	var pos := PackedVector3Array()
	var q := PackedVector3Array()
	var sarr := PackedFloat32Array()
	var parr := PackedFloat32Array()
	var ring := PackedInt32Array()
	for r in nr:
		var s := loops[r]
		for j in na:
			var ph := phis[j]
			var off := section_offset(a, b, ph, s, bumps)
			q.append(off)
			pos.append(Vector3(s, 0, 0) + off)
			sarr.append(s)
			parr.append(ph)
			ring.append(r)
	var c0 := pos.size()
	pos.append(Vector3(loops[0], 0, 0)); q.append(Vector3.ZERO); sarr.append(loops[0]); parr.append(0.0); ring.append(-1)
	var c1 := pos.size()
	pos.append(Vector3(loops[nr - 1], 0, 0)); q.append(Vector3.ZERO); sarr.append(loops[nr - 1]); parr.append(0.0); ring.append(-2)
	var idx := PackedInt32Array()
	for r in nr - 1:
		for j in na:
			var j1 := (j + 1) % na
			var v00 := r * na + j
			var v01 := r * na + j1
			var v10 := (r + 1) * na + j
			var v11 := (r + 1) * na + j1
			idx.append(v00); idx.append(v01); idx.append(v10)
			idx.append(v01); idx.append(v11); idx.append(v10)
	for j in na:
		var j1 := (j + 1) % na
		idx.append(c0); idx.append(j1); idx.append(j)
		var base := (nr - 1) * na
		idx.append(c1); idx.append(base + j); idx.append(base + j1)
	var spec := {
		"cfg": cfg, "a": a, "b": b, "L1": cfg["L1"], "L2": cfg["L2"],
		"d": cfg["d"], "s_hand": cfg.get("s_hand", float(cfg["L2"]) * 0.8),
		"pos": pos, "q": q, "s": sarr, "phi": parr, "ring": ring,
		"idx": idx, "na": na, "nr": nr, "loops": loops,
	}
	_build_topology(spec)
	return spec


## Adjacência: arestas -> 2 faces, 1-anel de vértices.
static func _build_topology(spec: Dictionary) -> void:
	var idx: PackedInt32Array = spec["idx"]
	var nv: int = int((spec["pos"] as PackedVector3Array).size())
	var ntri := idx.size() / 3
	var edge_map := {}
	var nbr: Array = []
	nbr.resize(nv)
	for i in nv:
		nbr[i] = {}
	for t in ntri:
		for e in 3:
			var va := idx[t * 3 + e]
			var vb := idx[t * 3 + (e + 1) % 3]
			var lo := mini(va, vb)
			var hi := maxi(va, vb)
			var key := lo * nv + hi
			if edge_map.has(key):
				(edge_map[key] as Array).append(t)
			else:
				edge_map[key] = [t]
			(nbr[va] as Dictionary)[vb] = true
			(nbr[vb] as Dictionary)[va] = true
	var e_v := PackedInt32Array()
	var e_f := PackedInt32Array()
	for key in edge_map.keys():
		var fl: Array = edge_map[key]
		if fl.size() == 2:
			e_v.append(int(key) / nv)
			e_v.append(int(key) % nv)
			e_f.append(fl[0])
			e_f.append(fl[1])
	var ring1: Array = []
	ring1.resize(nv)
	for i in nv:
		var p := PackedInt32Array()
		for k in (nbr[i] as Dictionary).keys():
			p.append(int(k))
		ring1[i] = p
	spec["edge_v"] = e_v
	spec["edge_f"] = e_f
	spec["ring1"] = ring1
	spec["ntri"] = ntri


## Máscara suave 1 dentro de [lo,hi], cai a 0 em `fall` metros fora.
static func mask_range(spec: Dictionary, lo: float, hi: float, fall: float) -> PackedFloat32Array:
	var s: PackedFloat32Array = spec["s"]
	var m := PackedFloat32Array()
	m.resize(s.size())
	for i in s.size():
		var x := s[i]
		var v := 1.0
		if x < lo:
			v = 1.0 - MX.smooth01((lo - x) / fall)
		elif x > hi:
			v = 1.0 - MX.smooth01((x - hi) / fall)
		m[i] = v
	return m


## Índices dos vértices numa faixa de s (para regiões).
static func verts_in(spec: Dictionary, lo: float, hi: float) -> PackedInt32Array:
	var s: PackedFloat32Array = spec["s"]
	var o := PackedInt32Array()
	for i in s.size():
		if s[i] >= lo and s[i] <= hi:
			o.append(i)
	return o


## Triângulos cujo centróide (em s) cai na faixa.
static func tris_in(spec: Dictionary, lo: float, hi: float) -> PackedInt32Array:
	var s: PackedFloat32Array = spec["s"]
	var idx: PackedInt32Array = spec["idx"]
	var o := PackedInt32Array()
	for t in idx.size() / 3:
		var sc := (s[idx[t * 3]] + s[idx[t * 3 + 1]] + s[idx[t * 3 + 2]]) / 3.0
		if sc >= lo and sc <= hi:
			o.append(t)
	return o


## Vértice mais próximo (no espaço de repouso) de um ponto paramétrico.
static func nearest_vertex(spec: Dictionary, p: Vector3) -> int:
	var pos: PackedVector3Array = spec["pos"]
	var best := -1
	var bd := INF
	for i in pos.size():
		var dd := pos[i].distance_squared_to(p)
		if dd < bd:
			bd = dd
			best = i
	return best
