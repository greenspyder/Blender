extends RefCounted
## Transferência de pesos entre malhas de densidades diferentes.
## Métodos:
##  - vizinho: vértice-fonte mais próximo (Blender "Nearest Vertex").
##  - projecao: ponto mais próximo na superfície + interpolação baricêntrica
##    (Maya "Closest point on surface"; Blender "Nearest Face Interpolated").
##  - projecao_regiao: igual, restrita a triângulos da mesma parte/região
##    (equivale a máscara de grupo/"influence association" por região).
##  - robusta: Abdrashitov et al. 2023 — casa por distância (0.05·diag) e
##    ângulo de normal (35°); não casados recebem pesos por inpainting
##    harmônico (simplificação declarada: Laplaciano de grafo uniforme).

const NB := 17


const GRID = preload("res://src/grid.gd")


static func normalize_rows(W: PackedFloat64Array) -> PackedFloat64Array:
	var nv := W.size() / NB
	for i in nv:
		var o := i * NB
		var s := 0.0
		for b in NB:
			if W[o + b] < 0.0:
				W[o + b] = 0.0
			s += W[o + b]
		if s > 0.0:
			for b in NB:
				W[o + b] /= s
	return W


## Retorna {"W": PackedFloat64Array, "info": Dictionary}
static func transfer(src: Dictionary, Wsrc: PackedFloat64Array, tgt: Dictionary, method: String) -> Dictionary:
	var tpos: PackedVector3Array = tgt["pos"]
	var nT := tpos.size()
	var W := PackedFloat64Array()
	W.resize(nT * NB)
	W.fill(0.0)
	var info := {}
	if method == "vizinho":
		var g = GRID.new()
		g.build_points(src, 0.03)
		for i in nT:
			var r: Array = g.closest(tpos[i])
			var j: int = r[0]
			for b in NB:
				W[i * NB + b] = Wsrc[j * NB + b]
		return {"W": W, "info": info}
	var grid = GRID.new()
	grid.build_tris(src, 0.03)
	var stris: PackedInt32Array = src["tris"]
	var snorm: PackedVector3Array = src["normals"]
	var tnorm: PackedVector3Array = tgt["normals"]
	var tpart: PackedInt32Array = tgt["part"]
	var matched := PackedByteArray()
	matched.resize(nT)
	matched.fill(1)
	var lo := tpos[0]
	var hi := tpos[0]
	for p in tpos:
		lo = lo.min(p)
		hi = hi.max(p)
	var dthr := 0.05 * (hi - lo).length()
	var cos_t := cos(deg_to_rad(35.0))
	for i in nT:
		var pf := tpart[i] if method == "projecao_regiao" else -1
		var r: Array = grid.closest(tpos[i], pf)
		var t: int = r[0]
		var bc: Vector3 = r[1]
		var d: float = r[2]
		var ia := stris[3 * t]
		var ib := stris[3 * t + 1]
		var ic := stris[3 * t + 2]
		for b in NB:
			W[i * NB + b] = bc.x * Wsrc[ia * NB + b] + bc.y * Wsrc[ib * NB + b] + bc.z * Wsrc[ic * NB + b]
		if method == "robusta":
			var n := (snorm[ia] * bc.x + snorm[ib] * bc.y + snorm[ic] * bc.z).normalized()
			matched[i] = 1 if (d <= dthr and n.dot(tnorm[i]) >= cos_t) else 0
	if method == "robusta":
		var nm := 0
		for i in nT:
			if matched[i] == 0:
				nm += 1
		W = inpaint(tgt, W, matched)
		info = {"nao_casados": nm, "D_m": dthr, "angulo_graus": 35.0}
	W = normalize_rows(W)
	return {"W": W, "info": info}


## Inpainting harmônico por Gauss-Seidel; componentes sem vértice casado
## mantêm o peso do ponto mais próximo (mesma regra da réplica Python).
static func inpaint(mesh: Dictionary, W: PackedFloat64Array, matched: PackedByteArray) -> PackedFloat64Array:
	var adj: Array = mesh["adj"]
	var nv := adj.size()
	var comp := PackedInt32Array()
	comp.resize(nv)
	comp.fill(-1)
	var comp_has := []
	var nc := 0
	for s in nv:
		if comp[s] != -1:
			continue
		var q: Array = [s]
		comp[s] = nc
		var has := false
		while q.size() > 0:
			var v: int = q.pop_back()
			if matched[v] == 1:
				has = true
			for n: int in adj[v]:
				if comp[n] == -1:
					comp[n] = nc
					q.append(n)
		comp_has.append(has)
		nc += 1
	var U := PackedInt32Array()
	for i in nv:
		if matched[i] == 0 and comp_has[comp[i]]:
			U.append(i)
	if U.is_empty():
		return W
	var acc := PackedFloat64Array()
	acc.resize(NB)
	for it in 20000:
		var maxch := 0.0
		for i in U:
			acc.fill(0.0)
			var nb: PackedInt32Array = adj[i]
			for j in nb:
				for b in NB:
					acc[b] += W[j * NB + b]
			var inv := 1.0 / nb.size()
			for b in NB:
				var v := acc[b] * inv
				maxch = maxf(maxch, absf(v - W[i * NB + b]))
				W[i * NB + b] = v
		if maxch < 1e-10:
			break
	return W
