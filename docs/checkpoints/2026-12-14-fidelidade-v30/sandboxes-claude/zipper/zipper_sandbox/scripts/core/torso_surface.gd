class_name TorsoSurface
extends RefCounted
## Superfície procedural do tronco: cilindro elíptico com afinamento na cintura,
## mais duas massas pareadas (domos) somadas ao longo da normal.
##
## Cada massa é um "osso" de translação. A deformação é LBS (linear blend skinning)
## restrita a translação:  p = p_rest + wL * dL + wR * dR
## O tecido é avaliado SOBRE esta malha deformada, então usa exatamente os mesmos
## pesos e não tem atraso próprio.
##
## Grade: n_rows linhas horizontais (y constante) x n_theta colunas (theta em volta,
## theta = 0 aponta para +Z, frente do tronco). Índice = j * n_theta + i.

var n_theta := 128
var n_rows := 48
var height := 0.50
var radius_x := 0.150
var radius_z := 0.110
var taper := 0.12
var mass_theta := 0.55          ## ângulo de cada massa a partir da frente (rad)
var mass_y := 0.33
var mass_radius := 0.075        ## raio do domo medido sobre a superfície (m)
var mass_height := 0.055        ## altura do domo (m)
var weight_radius_mul := 1.15   ## raio de influência do osso / raio do domo

var d_theta := 0.0
var row_y := PackedFloat32Array()
var rest := PackedVector3Array()
var pos := PackedVector3Array()
var nrm := PackedVector3Array()
var w_left := PackedFloat32Array()
var w_right := PackedFloat32Array()
var indices := PackedInt32Array()
## Por massa: {"n": Vector3, "up": Vector3, "lat": Vector3, "dsdth": float, "theta": float}
var mass_frames: Array[Dictionary] = []

var _deform_idx := PackedInt32Array()   # vértices com peso > 0
var _normal_idx := PackedInt32Array()   # vértices cuja normal depende dos deformados


func idx(j: int, i: int) -> int:
	return j * n_theta + posmod(i, n_theta)


func theta_of(i: int) -> float:
	return -PI + float(i) * d_theta


func row_scale(y: float) -> float:
	var t := 1.0 - y / height
	return 1.0 - taper * t * t


func build() -> void:
	d_theta = TAU / float(n_theta)
	var count := n_theta * n_rows
	row_y.resize(n_rows)
	rest.resize(count)
	w_left.resize(count)
	w_right.resize(count)
	for j: int in n_rows:
		row_y[j] = height * float(j) / float(n_rows - 1)

	mass_frames.clear()
	for k: int in 2:
		var sgn := -1.0 if k == 0 else 1.0
		var thm := sgn * mass_theta
		var dsdth := row_scale(mass_y) * Vector2(radius_x * cos(thm), radius_z * sin(thm)).length()
		var n := Vector3(sin(thm) / radius_x, 0.0, cos(thm) / radius_z).normalized()
		var lat := Vector3.UP.cross(n)
		mass_frames.append({"n": n, "up": Vector3.UP, "lat": lat, "dsdth": dsdth, "theta": thm})

	var w_radius := mass_radius * weight_radius_mul
	for j: int in n_rows:
		var y := row_y[j]
		var sc := row_scale(y)
		for i: int in n_theta:
			var th := theta_of(i)
			var p := Vector3(radius_x * sc * sin(th), y, radius_z * sc * cos(th))
			var nb := Vector3(sin(th) / radius_x, 0.0, cos(th) / radius_z).normalized()
			var wk := PackedFloat32Array([0.0, 0.0])
			for k: int in 2:
				var f: Dictionary = mass_frames[k]
				var dth := wrapf(th - float(f["theta"]), -PI, PI)
				var r := Vector2(dth * float(f["dsdth"]), y - mass_y).length()
				var q := clampf(1.0 - (r / mass_radius) * (r / mass_radius), 0.0, 1.0)
				p += nb * (mass_height * q * q)
				var qw := clampf(1.0 - (r / w_radius) * (r / w_radius), 0.0, 1.0)
				wk[k] = qw * qw
			var id := j * n_theta + i
			rest[id] = p
			w_left[id] = wk[0]
			w_right[id] = wk[1]

	pos = rest.duplicate()
	nrm.resize(count)
	for j: int in n_rows:
		for i: int in n_theta:
			nrm[j * n_theta + i] = _normal_at(j, i)

	# Conjuntos esparsos: só a região dos domos muda por frame.
	var mark := PackedByteArray()
	mark.resize(count)
	_deform_idx = PackedInt32Array()
	for id: int in count:
		if w_left[id] > 0.0 or w_right[id] > 0.0:
			_deform_idx.append(id)
			var j := id / n_theta
			var i := id % n_theta
			for dj: int in range(-1, 2):
				var jj := j + dj
				if jj < 0 or jj >= n_rows:
					continue
				for di: int in range(-1, 2):
					mark[idx(jj, i + di)] = 1
	_normal_idx = PackedInt32Array()
	for id: int in count:
		if mark[id] == 1:
			_normal_idx.append(id)

	# Triângulos (Godot usa sentido horário como face frontal).
	indices = PackedInt32Array()
	for j: int in n_rows - 1:
		for i: int in n_theta:
			var a := idx(j, i)
			var b := idx(j, i + 1)
			var c := idx(j + 1, i + 1)
			var d := idx(j + 1, i)
			indices.append_array(PackedInt32Array([a, c, b, a, d, c]))


## Aplica os ossos das massas (deslocamentos no espaço local do tronco).
func deform(d_left: Vector3, d_right: Vector3) -> void:
	for id: int in _deform_idx:
		pos[id] = rest[id] + d_left * w_left[id] + d_right * w_right[id]
	for id: int in _normal_idx:
		nrm[id] = _normal_at(id / n_theta, id % n_theta)


func _normal_at(j: int, i: int) -> Vector3:
	var pt := pos[idx(j, i + 1)] - pos[idx(j, i - 1)]
	var py := pos[idx(mini(j + 1, n_rows - 1), i)] - pos[idx(maxi(j - 1, 0), i)]
	return pt.cross(py).normalized()
