extends RefCounted
## Ponte de saliva genérica (padrão r4 facelab, adaptado — sem personagem/malha).
##
## Volume conservado: reservatório + filme das pontas + volume dos segmentos
## + excesso coletado = constante (total()). A ponte só nasce por contato
## (distância entre âncoras < dc), afina por estiramento (raio =
## sqrt(V/(PI*L))) e por escoamento capilar do meio para as pontas
## (raio ~ exp(-t/3*lambda)), rompe quando o menor raio < rc, e o resto
## recolhe para o filme das pontas. Tempo/fase de animação nunca é gatilho.
##
## Unidade: mm (âncoras, raios, volumes em mm3). O chamador fornece as
## âncoras já deformadas (ex.: pontos de lábio/língua avaliados na CPU ou
## nós do esqueleto convertidos para mm) a cada passo.
##
## Uso:
##   const SalivaBridge = preload("res://saliva_bridge.gd")  # ajuste o caminho
##   var saliva = SalivaBridge.new()          # ou .new({&"rc": 0.03, ...})
##   saliva.add_bridge("labio_centro")        # uma por par de âncoras
##   # por frame:
##   saliva.step(PackedVector3Array([a0, a1]), PackedVector3Array([b0, b1]), dt, down)
##   saliva.build(immediate_mesh, transform_mm_para_mundo)  # opcional
##
## Gota que desliza na pele NÃO está aqui: depende da malha de cada projeto.
## O excesso de filme sai por collect_excess() já contabilizado, para o
## sistema de gotas do chamador consumir sem quebrar a conservação.

const SIDES := 8
enum Mode { FREE, JOINED, SNAPPED }

const DEFAULTS := {
	&"dc": 0.9,        # mm: abaixo disto há contato e a ponte nasce
	&"vb": 1.1,        # mm3: volume alvo da ponte cheia
	&"kf": 0.1,        # s: constante de enchimento a partir do filme
	&"lam": 0.16,      # s: relaxação capilar (afinamento)
	&"rc": 0.028,      # mm: raio crítico de ruptura
	&"w": 38.0,        # rad/s: mola dos nós em volta da catenária
	&"z": 0.42,        # amortecimento da mola dos nós
	&"sag": 0.03,      # flecha da catenária (escala com gap^2 * raio)
	&"hold": 0.9,      # mm3: filme que cada ponta segura (metade p/ cada lado)
	&"kref": 2.5,      # s: reposição do filme a partir do reservatório
	&"vret": 22.0,     # 1/s: velocidade de recolhimento após a ruptura
	&"nodes": 12,      # nós por ponte
	&"reservoir": 40.0 # mm3 iniciais
}

var breaks: Array = []  # [[nome, comprimento_mm_na_ruptura], ...] na ordem
var modes := PackedInt32Array()
var thinnest := PackedFloat64Array()  # menor raio atual de cada ponte (mm)

var _p: Dictionary
var _n := 12
var _names: Array[String] = []
var _film: Array[PackedFloat64Array] = []  # [ponte][ponta 0/1] mm3
var _x: Array[PackedVector3Array] = []
var _v: Array[PackedVector3Array] = []
var _vol: Array[PackedFloat64Array] = []   # por segmento
var _rad: Array[PackedFloat64Array] = []   # por segmento
var _cut := PackedInt32Array()
var _back := PackedFloat64Array()          # 0..1 recolhimento pós-ruptura
var _tank := 0.0
var _collected := 0.0  # excesso entregue ao chamador (gotas etc.)
var _a := PackedVector3Array()
var _b := PackedVector3Array()


func _init(config: Dictionary = {}) -> void:
	_p = DEFAULTS.duplicate()
	for k in config:
		_p[k] = config[k]
	_n = maxi(3, int(_p[&"nodes"]))
	_tank = float(_p[&"reservoir"])


func add_bridge(bridge_name: String) -> int:
	_names.append(bridge_name)
	modes.append(Mode.FREE)
	thinnest.append(0.2)
	_cut.append(0)
	_back.append(0.0)
	var half := float(_p[&"hold"]) * 0.5
	_film.append(PackedFloat64Array([half, half]))
	var zero := PackedVector3Array()
	zero.resize(_n)
	_x.append(zero)
	_v.append(zero.duplicate())
	var empty := PackedFloat64Array()
	empty.resize(_n - 1)
	_vol.append(empty)
	_rad.append(empty.duplicate())
	return modes.size() - 1


func bridge_count() -> int:
	return modes.size()


## Tudo o que existe (mm3). Tem de ser constante: é a sonda de conservação.
func total() -> float:
	var s := _tank + _collected
	for i in modes.size():
		s += _film[i][0] + _film[i][1] + _sum(_vol[i])
	return s


func film(s: int) -> Vector2:
	return Vector2(_film[s][0], _film[s][1])


func points(s: int) -> PackedVector3Array:
	return _x[s]


## Raio de desenho por nó (mm), com o pé de filme nas pontas.
func profile(s: int) -> PackedFloat64Array:
	var out := PackedFloat64Array()
	var rad := _rad[s]
	for i in _n:
		var u := float(i) / (_n - 1)
		var r := rad[0] if i == 0 else (rad[_n - 2] if i == _n - 1 else 0.5 * (rad[i] + rad[i - 1]))
		# Teto do pe = gota do filme da ponta: filme de 2 mm3 vira
		# gota de raio ~0,78 mm ((3V/4PI)^(1/3)); o teto antigo de
		# 0,55 mm era dose do sandbox e achatava a gota legivel.
		var foot := minf(0.85, 0.9 * sqrt(maxf(_film[s][0], 0.0))) * exp(-u * _n / 1.1) \
			+ minf(0.85, 0.9 * sqrt(maxf(_film[s][1], 0.0))) * exp(-(1.0 - u) * _n / 1.1)
		# Contas (beads-on-string): fio esticado concentra volume em
		# gotas ao longo do comprimento e afina o pescoco entre elas
		# -- e assim que saliva le no still, nao como tubo uniforme
		# (tubo uniforme fino some; grosso vira icicle). So com a
		# ponte esticada; ponte curta fica lisa.
		var gap := _a[s].distance_to(_b[s]) if s < _a.size() else 0.0
		var stretch := clampf((gap - 6.0) / 18.0, 0.0, 1.0)
		var bead := exp(-pow((u - 0.38) / 0.10, 2.0)) \
			+ 0.75 * exp(-pow((u - 0.70) / 0.09, 2.0))
		var bead_k := 1.30
		var bead_env := OS.get_environment("SALIVA_BEAD")
		if bead_env != "":
			bead_k = float(bead_env)
		elif OS.get_environment("SALIVA_VOL") != "0":
			bead_k = 2.05
		var rr := minf(0.85, r) * (1.0 + stretch * (bead_k * bead - 0.35))
		out.append(maxf(rr, 0.0) + 0.8 * foot)
	return out


## Retira o filme acima de `cap` da ponta indicada (0/1) e devolve o volume
## (mm3), já contabilizado em total() como coletado. É a porta para o
## sistema de gotas do chamador: ele decide se vira gota, brilho ou nada.
func collect_excess(s: int, side: int, cap: float) -> float:
	var excess := maxf(0.0, _film[s][side] - cap)
	_film[s][side] -= excess
	_collected += excess
	return excess


## a/b: âncoras em mm, um par por ponte. down: gravidade unitária no mesmo
## referencial das âncoras.
func step(a: PackedVector3Array, b: PackedVector3Array, dt: float, down := Vector3.DOWN) -> void:
	_a = a
	_b = b
	for s in modes.size():
		_step_bridge(s, dt, down)


func _step_bridge(s: int, dt: float, down: Vector3) -> void:
	var pa := _a[s]
	var pb := _b[s]
	var gap := pa.distance_to(pb)
	var near := float(_p[&"dc"])
	var vol := _vol[s]
	var pts := _x[s]
	var vel := _v[s]
	# Reposição/devolução do filme: só mexe com o reservatório, nunca cria volume.
	for k in 2:
		var q := (1.0 - exp(-dt / float(_p[&"kref"]))) * (float(_p[&"hold"]) * 0.5 - _film[s][k])
		if q > 0.0:
			q = minf(q, maxf(_tank, 0.0))
		elif modes[s] != Mode.FREE:
			q = 0.0  # ponte viva não devolve filme: ele é a fonte do enchimento
		else:
			q = maxf(q, -_film[s][k])
		_film[s][k] += q
		_tank -= q
	if gap < near:
		if modes[s] != Mode.JOINED:
			if modes[s] == Mode.SNAPPED:
				var rest := _sum(vol)
				_film[s][0] += rest * 0.5
				_film[s][1] += rest * 0.5
			modes[s] = Mode.JOINED
			_back[s] = 0.0
			vol.fill(0.0)
			for i in _n:
				pts[i] = pa.lerp(pb, float(i) / (_n - 1))
				vel[i] = Vector3.ZERO
		var want := (1.0 - exp(-dt / float(_p[&"kf"]))) * (float(_p[&"vb"]) - _sum(vol))
		if want > 0.0:
			var qa := minf(want * 0.5, _film[s][0])
			var qb := minf(want * 0.5, _film[s][1])
			_film[s][0] -= qa
			_film[s][1] -= qb
			for i in _n - 1:
				vol[i] += (qa + qb) / (_n - 1)
	if modes[s] == Mode.FREE:
		_store(s, vol, pts, vel)
		return
	_move(s, pa, pb, gap, dt, down, pts, vel)
	if modes[s] == Mode.JOINED and gap >= near:
		_drain(s, pa, pb, gap, dt, down, vol)
	var rad := _rad[s]
	var least := 1e9
	var at := 0
	for i in _n - 1:
		rad[i] = sqrt(maxf(vol[i], 0.0) / (PI * maxf(1e-4, pts[i].distance_to(pts[i + 1]))))
		if rad[i] < least:
			least = rad[i]
			at = i
	thinnest[s] = least
	if modes[s] == Mode.JOINED and gap >= near and least < float(_p[&"rc"]):
		modes[s] = Mode.SNAPPED
		_cut[s] = at
		_back[s] = 0.0
		breaks.append([_names[s], gap])
	if modes[s] == Mode.SNAPPED:
		_recoil(s, dt, vol, rad)
	_rad[s] = rad
	_store(s, vol, pts, vel)


func _store(s: int, vol: PackedFloat64Array, pts: PackedVector3Array, vel: PackedVector3Array) -> void:
	_vol[s] = vol
	_x[s] = pts
	_v[s] = vel


## Mola subamortecida exata em volta da catenária: independe do fps.
func _move(s: int, pa: Vector3, pb: Vector3, gap: float, dt: float, down: Vector3,
		pts: PackedVector3Array, vel: PackedVector3Array) -> void:
	var w := float(_p[&"w"])
	var z := float(_p[&"z"])
	var wd := w * sqrt(1.0 - z * z)
	var e := exp(-z * w * dt)
	var co := cos(wd * dt)
	var si := sin(wd * dt)
	for i in range(1, _n - 1):
		var u := float(i) / (_n - 1)
		var sag := minf(float(_p[&"sag"]) * 4.0 * u * (1.0 - u) * gap * gap
			* (thinnest[s] if thinnest[s] > 0.0 else 0.2), 0.35 * gap)
		var goal := pa.lerp(pb, u) + down * sag
		var d := pts[i] - goal
		var v := vel[i]
		pts[i] = goal + (d * co + (v + d * z * w) / wd * si) * e
		vel[i] = (v * co - (v * z * w + d * w * w) / wd * si) * e
	pts[0] = pa
	pts[_n - 1] = pb


## Escoamento capilar do meio para as pontas; a ponta de baixo recebe mais.
func _drain(s: int, pa: Vector3, pb: Vector3, gap: float, dt: float, down: Vector3,
		vol: PackedFloat64Array) -> void:
	var mid := (_n - 1) / 2.0
	var out := 0.0
	for i in _n - 1:
		var q := vol[i] * (1.0 - exp(-2.0 * dt / (3.0 * float(_p[&"lam"]))
			* (1.0 - absf(i - mid) / (mid + 1.0))))
		vol[i] -= q
		out += q
	var tilt := down.dot(pb - pa) / gap if gap > 0.0 else 0.0
	var qa := out * (0.5 - 0.175 * tilt)
	var qb := out - qa
	vol[0] += qa * 0.3
	_film[s][0] += qa * 0.7
	vol[_n - 2] += qb * 0.3
	_film[s][1] += qb * 0.7


func _recoil(s: int, dt: float, vol: PackedFloat64Array, rad: PackedFloat64Array) -> void:
	var k0 := _back[s]
	var k1 := k0 + (1.0 - k0) * (1.0 - exp(-dt * float(_p[&"vret"])))
	if k1 > 0.985:
		k1 = 1.0
	var f := (k1 - k0) / (1.0 - k0) if k0 < 1.0 else 1.0
	for i in _n - 1:
		var q := vol[i] * f
		vol[i] -= q
		_film[s][0 if i <= _cut[s] else 1] += q
	_back[s] = k1
	if k1 >= 1.0:
		modes[s] = Mode.FREE
		_back[s] = 0.0
		for i in _n - 1:
			_film[s][0 if i <= _cut[s] else 1] += vol[i]
			vol[i] = 0.0
			rad[i] = 0.0


static func _sum(a: PackedFloat64Array) -> float:
	var s := 0.0
	for q in a:
		s += q
	return s


## Tubos das pontes vivas num ImmediateMesh. `place` leva mm (referencial
## das âncoras) para o espaço onde a malha vive — ex.: cabeça global *
## inverso do repouso * escala 0.001 se o jogo trabalha em metros.
func build(mesh: ImmediateMesh, place: Transform3D) -> void:
	mesh.clear_surfaces()
	var tris: Array = []  # pares [posição_mm, normal_mm]
	for s in modes.size():
		if modes[s] == Mode.FREE or _a.is_empty() or _a[s].distance_to(_b[s]) < float(_p[&"dc"]):
			continue
		var r := profile(s)
		var x := _x[s]
		if modes[s] == Mode.JOINED:
			_tube(tris, x, r)
			continue
		var k := _cut[s]
		var e := 1.0 - _back[s]
		if k > 0:
			_tube(tris, _pull(x.slice(0, k + 1), x[0], e), _taper(r.slice(0, k + 1)))
		if _n - k - 2 > 0:
			var xb := x.slice(k + 1)
			var rb := r.slice(k + 1)
			xb.reverse()
			rb.reverse()
			_tube(tris, _pull(xb, x[_n - 1], e), _taper(rb))
	if tris.is_empty():
		return
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in tris:
		mesh.surface_set_normal((place.basis * (v[1] as Vector3)).normalized())
		mesh.surface_add_vertex(place * (v[0] as Vector3))
	mesh.surface_end()


static func _pull(x: PackedVector3Array, root: Vector3, e: float) -> PackedVector3Array:
	var out := x.duplicate()
	for i in out.size():
		out[i] = root + (out[i] - root) * e
	return out


static func _taper(r: PackedFloat64Array) -> PackedFloat64Array:
	var out := r.duplicate()
	for i in out.size():
		out[i] *= 1.0 - 0.85 * i / maxf(1.0, out.size() - 1.0)
	return out


static func _tube(tris: Array, x: PackedVector3Array, r: PackedFloat64Array) -> void:
	var rings: Array = []
	var last := x.size() - 1
	for i in x.size():
		var t := (x[mini(last, i + 1)] - x[maxi(0, i - 1)]).normalized()
		# Referencial estável mesmo com o tubo alinhado a BACK.
		var ref := Vector3.BACK if absf(t.dot(Vector3.BACK)) < 0.9 else Vector3.UP
		var u := t.cross(ref).normalized()
		var w := t.cross(u)
		var ring := []
		for k in SIDES:
			var d := u * cos(TAU * k / SIDES) + w * sin(TAU * k / SIDES)
			ring.append([x[i] + d * r[i], d])
		rings.append(ring)
	for i in rings.size() - 1:
		for j in SIDES:
			var k := (j + 1) % SIDES
			for v in [rings[i][j], rings[i][k], rings[i + 1][k],
					rings[i][j], rings[i + 1][k], rings[i + 1][j]]:
				tris.append(v)
