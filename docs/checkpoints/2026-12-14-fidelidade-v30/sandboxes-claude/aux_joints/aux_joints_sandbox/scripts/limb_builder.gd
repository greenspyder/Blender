extends RefCounted
## Geometria procedural (cilindro fechado) e pesos de skin. Espelha tools/reference_model.py.

const Cfg = preload("res://scripts/limb_config.gd")
const Table = preload("res://scripts/aux_rig_table.gd")


static func smooth(e0: float, e1: float, x: float) -> float:
	var t := clampf((x - e0) / (e1 - e0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func ring_y(i: int) -> float:
	return Cfg.Y0 + (Cfg.Y1 - Cfg.Y0) * float(i) / float(Cfg.RINGS - 1)


## Retorna {rest, indices, nlat_tris}. Índices orientados para volume positivo (normal para fora).
static func build_mesh() -> Dictionary:
	var rest := PackedVector3Array()
	for i in Cfg.RINGS:
		var y := ring_y(i)
		for j in Cfg.SEGS:
			var a := TAU * float(j) / float(Cfg.SEGS)
			rest.append(Vector3(Cfg.RADIUS * cos(a), y, Cfg.RADIUS * sin(a)))
	rest.append(Vector3(0.0, Cfg.Y0, 0.0))
	rest.append(Vector3(0.0, Cfg.Y1, 0.0))
	var idx := PackedInt32Array()
	var S := Cfg.SEGS
	for i in Cfg.RINGS - 1:
		for j in S:
			var a := i * S + j
			var b := i * S + (j + 1) % S
			var c := (i + 1) * S + (j + 1) % S
			var d := (i + 1) * S + j
			idx.append_array(PackedInt32Array([a, c, b, a, d, c]))
	var nlat: int = idx.size() / 3
	var cb := Cfg.RINGS * S
	var ct := cb + 1
	for j in S:
		idx.append_array(PackedInt32Array([cb, j, (j + 1) % S]))
		var top := (Cfg.RINGS - 1) * S
		idx.append_array(PackedInt32Array([ct, top + (j + 1) % S, top + j]))
	var vol := 0.0
	for t in range(0, idx.size(), 3):
		vol += rest[idx[t]].dot(rest[idx[t + 1]].cross(rest[idx[t + 2]]))
	if vol < 0.0:
		for t in range(0, idx.size(), 3):
			var tmp := idx[t + 1]
			idx[t + 1] = idx[t + 2]
			idx[t + 2] = tmp
	return {"rest": rest, "indices": idx, "nlat_tris": nlat}


static func bone_names(n_twist: int, helper: bool) -> PackedStringArray:
	var names := PackedStringArray(["U", "D", "E"])
	for k in range(1, n_twist + 1):
		names.append("T%d" % k)
	if helper:
		names.append("H")
	return names


## Pesos com até 4 influências por vértice, ordenadas por peso decrescente.
## Retorna {bones: PackedInt32Array (4/vértice), weights: PackedFloat64Array (4/vértice)}.
static func build_weights(rest: PackedVector3Array, n_twist: int, helper: bool, zone: Vector2) -> Dictionary:
	var names := bone_names(n_twist, helper)
	var iU := names.find("U")
	var iD := names.find("D")
	var iE := names.find("E")
	var iH := names.find("H")
	var chain := PackedInt32Array([iD])
	for k in range(1, n_twist + 1):
		chain.append(names.find("T%d" % k))
	chain.append(iE)
	var bones := PackedInt32Array()
	var weights := PackedFloat64Array()
	for v in rest.size():
		var y := rest[v].y
		var w := {}
		var wD := smooth(-Cfg.ELBOW_BAND, Cfg.ELBOW_BAND, y)
		var wU := 1.0 - wD
		var dpart := wD
		if helper:
			var wH := 1.0 - absf(2.0 * wD - 1.0)
			w[iU] = maxf(0.0, wU - wH * 0.5)
			w[iH] = wH
			dpart = maxf(0.0, wD - wH * 0.5)
		else:
			w[iU] = wU
		var u := smooth(zone.x, zone.y, y)
		var m := chain.size() - 1
		var s := u * float(m)
		var k0 := mini(int(floor(s)), m - 1)
		var frac := s - float(k0)
		var a := chain[k0]
		var b := chain[k0 + 1]
		w[a] = float(w.get(a, 0.0)) + dpart * (1.0 - frac)
		w[b] = float(w.get(b, 0.0)) + dpart * frac
		var pairs: Array = []
		for key in w.keys():
			var val: float = w[key]
			if val > 1e-12:
				pairs.append([val, int(key)])
		pairs.sort_custom(func(p, q): return p[0] > q[0])
		for slot in 4:
			if slot < pairs.size():
				bones.append(pairs[slot][1])
				weights.append(pairs[slot][0])
			else:
				bones.append(0)
				weights.append(0.0)
	return {"names": names, "bones": bones, "weights": weights}


## Offset de repouso de cada osso em relação ao pai, e o índice do pai.
static func bone_layout(n_twist: int, helper: bool, zone: Vector2) -> Array:
	var out: Array = []
	out.append({"name": "U", "parent": "", "offset": Vector3(0, -1, 0)})
	out.append({"name": "D", "parent": "U", "offset": Vector3(0, 1, 0)})
	out.append({"name": "E", "parent": "D", "offset": Vector3(0, 1, 0)})
	for k in range(1, n_twist + 1):
		out.append({"name": "T%d" % k, "parent": "D",
			"offset": Vector3(0.0, Table.twist_bone_y(k, n_twist, zone), 0.0)})
	if helper:
		out.append({"name": "H", "parent": "U", "offset": Vector3(0, 1, 0)})
	return out
