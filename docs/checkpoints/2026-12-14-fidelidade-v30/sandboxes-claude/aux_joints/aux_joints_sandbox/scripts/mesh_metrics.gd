extends RefCounted
## Métricas sobre a malha deformada: volume total, volume por região (fatias entre anéis),
## ângulo diedral máximo entre faces vizinhas (lateral) e raio relativo dos anéis.

const Cfg = preload("res://scripts/limb_config.gd")
const Builder = preload("res://scripts/limb_builder.gd")

var indices: PackedInt32Array
var nlat := 0
var pairs := PackedInt32Array()          # pares de faces laterais que dividem uma aresta
var band_mid := PackedFloat64Array()     # y de repouso do meio de cada fatia
var rest_band := PackedFloat64Array()
var rest_total := 0.0
var fan_sign := 1.0


func _init(mesh: Dictionary) -> void:
	indices = mesh["indices"]
	nlat = mesh["nlat_tris"]
	var edges := {}
	for f in nlat:
		for e in 3:
			var a := indices[f * 3 + e]
			var b := indices[f * 3 + (e + 1) % 3]
			var key := mini(a, b) * 1000003 + maxi(a, b)
			if edges.has(key):
				edges[key].append(f)
			else:
				edges[key] = [f]
	for key in edges:
		var l: Array = edges[key]
		if l.size() == 2:
			pairs.append(l[0])
			pairs.append(l[1])
	for i in Cfg.RINGS - 1:
		band_mid.append(0.5 * (Builder.ring_y(i) + Builder.ring_y(i + 1)))
	var rest: PackedVector3Array = mesh["rest"]
	rest_total = signed_volume(rest)
	var parts := _band_parts(rest)
	var lat: PackedFloat64Array = parts[0]
	var fan: PackedFloat64Array = parts[1]
	var lsum := 0.0
	for x in lat:
		lsum += x
	var d := fan[fan.size() - 1] - fan[0]
	fan_sign = 1.0 if absf(lsum + d - rest_total) < absf(lsum - d - rest_total) else -1.0
	rest_band = band_volumes(rest)


func signed_volume(p: PackedVector3Array) -> float:
	var vol := 0.0
	for t in range(0, indices.size(), 3):
		vol += p[indices[t]].dot(p[indices[t + 1]].cross(p[indices[t + 2]]))
	return vol / 6.0


func _band_parts(p: PackedVector3Array) -> Array:
	var S := Cfg.SEGS
	var fan := PackedFloat64Array()
	for i in Cfg.RINGS:
		var c := Vector3.ZERO
		for j in S:
			c += p[i * S + j]
		c /= float(S)
		var f := 0.0
		for j in S:
			f += c.dot(p[i * S + j].cross(p[i * S + (j + 1) % S]))
		fan.append(f / 6.0)
	var lat := PackedFloat64Array()
	lat.resize(Cfg.RINGS - 1)
	for t in nlat:
		var a := p[indices[t * 3]]
		var b := p[indices[t * 3 + 1]]
		var c := p[indices[t * 3 + 2]]
		lat[t / (2 * S)] += a.dot(b.cross(c)) / 6.0
	return [lat, fan]


func band_volumes(p: PackedVector3Array) -> PackedFloat64Array:
	var parts := _band_parts(p)
	var lat: PackedFloat64Array = parts[0]
	var fan: PackedFloat64Array = parts[1]
	var out := PackedFloat64Array()
	out.resize(lat.size())
	for i in lat.size():
		out[i] = lat[i] + (fan[i + 1] - fan[i]) * fan_sign
	return out


func region_ratio(bands: PackedFloat64Array, region: Vector2) -> float:
	var num := 0.0
	var den := 0.0
	for i in bands.size():
		if band_mid[i] >= region.x - 1e-9 and band_mid[i] <= region.y + 1e-9:  # epsilon: mid da banda de fronteira pode cair 1 ulp abaixo do limite (numpy inclui)
			num += bands[i]
			den += rest_band[i]
	return num / den if den != 0.0 else 0.0


## Retorna [diedro máximo em graus, nº de triângulos degenerados].
func dihedral_max(p: PackedVector3Array) -> Array:
	var normals := PackedVector3Array()
	normals.resize(nlat)
	var bad := PackedByteArray()
	bad.resize(nlat)
	var ndeg := 0
	for f in nlat:
		var a := p[indices[f * 3]]
		var n := (p[indices[f * 3 + 1]] - a).cross(p[indices[f * 3 + 2]] - a)
		var l := n.length()
		if l < 1e-10:
			bad[f] = 1
			ndeg += 1
		else:
			normals[f] = n / l
	var mx := 0.0
	for k in range(0, pairs.size(), 2):
		var f0 := pairs[k]
		var f1 := pairs[k + 1]
		if bad[f0] == 1 or bad[f1] == 1:
			continue
		var ang := rad_to_deg(acos(clampf(normals[f0].dot(normals[f1]), -1.0, 1.0)))
		mx = maxf(mx, ang)
	return [mx, ndeg]


## Raio médio de cada anel relativo ao raio de repouso.
func ring_radii(p: PackedVector3Array) -> PackedFloat64Array:
	var S := Cfg.SEGS
	var out := PackedFloat64Array()
	for i in Cfg.RINGS:
		var c := Vector3.ZERO
		for j in S:
			c += p[i * S + j]
		c /= float(S)
		var r := 0.0
		for j in S:
			r += p[i * S + j].distance_to(c)
		out.append(r / float(S) / Cfg.RADIUS)
	return out


func evaluate(p: PackedVector3Array, region: Vector2) -> Dictionary:
	var bands := band_volumes(p)
	var dh := dihedral_max(p)
	var rr := ring_radii(p)
	var rmin := INF
	var rmax := 0.0
	for r in rr:
		rmin = minf(rmin, r)
		rmax = maxf(rmax, r)
	return {
		"vol_region": region_ratio(bands, region),
		"vol_total": signed_volume(p) / rest_total,
		"dihedral_max": dh[0],
		"min_ring_radius": rmin,
		"max_ring_radius": rmax,
		"degenerate": dh[1],
	}
