extends RefCounted
## Boca em movimento genérica (padrão r4 facelab, adaptado — padrão, não forma:
## nenhum ponto/morph de personagem aqui dentro, tudo vem do chamador).
##
## - Mandíbula e canais da língua com mola criticamente amortecida exata:
##   mesmo resultado em qualquer fps, nunca passa do alvo. A saída da
##   mandíbula é um escalar 0..1 — queixo não avança por construção, quem
##   transforma em morph/osso é o chamador.
## - Teto contínuo da língua para fora conforme a abertura: a ponta recolhe
##   junto com o fechamento em vez de saltar quando o espaço acaba.
## - Contato resolvido no espaço dos PESOS: pontos-sonda da língua são
##   empurrados para fora de caixas orientadas (dentes), das curvas dos
##   lábios e do palato corrigindo os pesos dos canais pelo jacobiano
##   (delta do canal · direção de saída). Nada atravessa sem deformar
##   vértice extra.
## - Bochecha acompanha a abertura (afunda ao abrir, com inércia) e o
##   "sugar" (cheek_suck) é limitado para não puxar o forro para o molar.
##
## Unidade: mm, referencial da cabeça do chamador.
##
## Uso:
##   const MouthContact = preload("res://mouth_contact.gd")
##   var mouth = MouthContact.new()   # ou .new({&"channels": [...], ...})
##   mouth.set_tongue_deltas(deltas)  # Array[Dictionary]: por sonda,
##                                    #   {canal: Vector3 delta_mm_por_peso_1}
##   # por frame, ANTES de montar os pesos finais:
##   var jaw := mouth.jaw(alvo_abertura, dt)
##   # ... chamador monta pesos (mixer dele) e avalia as sondas sem os
##   # canais da língua; DEPOIS:
##   var pesos := mouth.step(pesos_alvo, {
##       &"base_points": PackedVector3Array,  # sondas sem canais da língua
##       &"obstacles": [{&"c": Vector3, &"ax": [t, u, n], &"e": Vector3,
##                       &"sy": -1.0}],       # caixas: centro/eixos/meias-extensões
##       &"lip_up": PackedVector3Array,       # opcional, x crescente
##       &"lip_low": PackedVector3Array,      # opcional
##       &"palate": Callable(x, z) -> float,  # opcional, altura do palato
##       &"cheek_base": PackedVector3Array,   # opcional (p/ limitar o sugar)
##       &"cheek_delta": PackedVector3Array,  # opcional, delta do cheek_suck
##   }, dt)
##   # pesos devolvidos = alvo com canais da língua corrigidos +
##   # cheek_hollow/cheek_suck. sy: -1 caixa acima (dente de cima, saída
##   # para baixo), +1 caixa abaixo (dente de baixo, saída para cima).

const DEFAULTS := {
	&"channels": ["tongue_up", "tongue_out", "tongue_side_l", "tongue_side_r", "tongue_curl"],
	&"out_channel": 1,        # índice do canal "para fora" (teto por abertura)
	&"jaw_w": 48.0,           # rad/s da mola da mandíbula
	&"tongue_w": 26.0,        # rad/s da mola dos canais
	&"cheek_w": 13.0,
	&"cheek_open": 0.42,      # afundamento alvo por abertura
	&"cheek_vel": 0.035,      # idem por velocidade de abertura
	&"cheek_max": 0.62,
	&"skin": 0.25,            # mm de folga p/ lábio/palato/bochecha
	&"skin_tooth": 0.75,      # mm de folga p/ caixa de dente
	&"over": 0.5,             # peso da saída vertical na escolha da penetração
	&"iters": 30,             # iterações do solver de contato
	&"retract": 0.1,          # recolhimento quando o jacobiano não resolve
	&"out_w": 70.0,           # 1/s da suavização de saída
	&"lip_band_mm": 3.5,      # faixa em z onde a curva do lábio vale
	# [abertura, teto do canal "para fora"] — medir na malha de destino.
	&"out_cap": [[0.0, 0.0], [0.09, 0.0], [0.12, 0.22], [0.18, 0.37],
		[0.27, 0.52], [0.36, 0.67], [0.42, 0.82], [0.5, 0.92], [0.9, 0.92]],
}

var jaw_open := 0.0
var cheek := 0.0
var x := PackedFloat64Array()  # pesos internos dos canais (pré-suavização)
var last_hits := 0  # iterações de contato do último passo (diagnóstico/custo)

var _cfg: Dictionary
var _channels: Array = []
var _v := PackedFloat64Array()
var _out := PackedFloat64Array()
var _jaw_v := 0.0
var _cheek_v := 0.0
var _deltas: Array = []  # por sonda: {canal: Vector3}
var _flat := PackedVector3Array()  # deltas achatados [sonda * canais + canal]
var _ob_src: Array = []
var _ob_c := PackedVector3Array()
var _ob_e := PackedVector3Array()
var _ob_r2 := PackedFloat64Array()
var _ob_ax: Array = []
var _ob_sy := PackedFloat64Array()


func _init(config: Dictionary = {}) -> void:
	_cfg = DEFAULTS.duplicate()
	for k in config:
		_cfg[k] = config[k]
	_channels = _cfg[&"channels"]
	x.resize(_channels.size())
	_v.resize(_channels.size())
	_out.resize(_channels.size())


func set_tongue_deltas(deltas: Array) -> void:
	_deltas = deltas
	_flat.resize(deltas.size() * _channels.size())
	for i in deltas.size():
		for k in _channels.size():
			_flat[i * _channels.size() + k] = deltas[i].get(_channels[k], Vector3.ZERO)


## Mola criticamente amortecida exata: independe do fps, nunca passa do alvo.
static func spring(pos: float, vel: float, goal: float, w: float, dt: float) -> Vector2:
	var e := exp(-w * dt)
	var d := pos - goal
	var c := vel + w * d
	return Vector2(goal + (d + c * dt) * e, (vel - w * c * dt) * e)


## Chame antes de montar os pesos finais: abertura com inércia, 0..1.
func jaw(goal: float, dt: float) -> float:
	var r := spring(jaw_open, _jaw_v, clampf(goal, 0.0, 1.0), float(_cfg[&"jaw_w"]), dt)
	jaw_open = clampf(r.x, 0.0, 1.0)
	_jaw_v = r.y
	return jaw_open


func jaw_velocity() -> float:
	return _jaw_v


## Corrige os pesos-alvo e devolve um Dictionary novo (o alvo não é tocado).
func step(targets: Dictionary, ctx: Dictionary, dt: float) -> Dictionary:
	var n := _channels.size()
	for i in n:
		var r := spring(x[i], _v[i], float(targets.get(_channels[i], 0.0)),
			float(_cfg[&"tongue_w"]), dt)
		x[i] = clampf(r.x, 0.0, 1.0)
		_v[i] = r.y
	var out_i := int(_cfg[&"out_channel"])
	if out_i >= 0:
		x[out_i] = minf(x[out_i], _cap(jaw_open))
	var x0 := x.duplicate()
	var hits := 0
	var most := 0.0
	for i in n:
		most = maxf(most, x[i])
	if most > 1e-3 or jaw_open > 1e-3:
		hits = _solve_tongue(ctx)
	last_hits = hits
	var w := targets.duplicate()
	for i in n:
		if hits > 0:
			# A correção de contato entra na velocidade: sem isto o canal
			# volta a empurrar contra o obstáculo no frame seguinte.
			_v[i] += (x[i] - x0[i]) / maxf(dt, 1e-4)
		_v[i] = clampf(_v[i], -40.0, 40.0)
		_out[i] += (x[i] - _out[i]) * (1.0 - exp(-float(_cfg[&"out_w"]) * dt))
		if i == out_i:
			_out[i] = minf(_out[i], _cap(jaw_open))
		w[_channels[i]] = _out[i]
	_solve_cheek(w, ctx, dt)
	return w


func _cap(m: float) -> float:
	var t: Array = _cfg[&"out_cap"]
	var i := 0
	while i < t.size() - 2 and float(t[i + 1][0]) < m:
		i += 1
	return lerpf(float(t[i][1]), float(t[i + 1][1]),
		clampf(inverse_lerp(float(t[i][0]), float(t[i + 1][0]), m), 0.0, 1.0))


func _point(base: Vector3, probe: int) -> Vector3:
	var p := base
	var off := probe * _channels.size()
	for k in _channels.size():
		p += _flat[off + k] * x[k]
	return p


func _solve_tongue(ctx: Dictionary) -> int:
	var base: PackedVector3Array = ctx.get(&"base_points", PackedVector3Array())
	if base.is_empty() or _deltas.is_empty():
		return 0
	var obstacles: Array = ctx.get(&"obstacles", [])
	var lip_up: PackedVector3Array = ctx.get(&"lip_up", PackedVector3Array())
	var lip_low: PackedVector3Array = ctx.get(&"lip_low", PackedVector3Array())
	var palate: Callable = ctx.get(&"palate", Callable())
	var skin := float(_cfg[&"skin"])
	var tooth := float(_cfg[&"skin_tooth"])
	var over := float(_cfg[&"over"])
	var lip_z := 0.0
	var has_lips := not lip_up.is_empty() and not lip_low.is_empty()
	if has_lips:
		var fu := -1e9
		var fl := -1e9
		for q in lip_up:
			fu = maxf(fu, q.z)
		for q in lip_low:
			fl = maxf(fl, q.z)
		lip_z = 0.5 * (fu + fl)
	# Caixas achatadas e cacheadas pela identidade do Array: se o chamador
	# reusar o mesmo Array (dentes de cima parados), custo zero; se montar
	# outro (mandíbula mexeu), achata de novo. Laço interno sem Dictionary.
	var nc := _channels.size()
	if not is_same(obstacles, _ob_src):
		_ob_src = obstacles
		_ob_c.clear(); _ob_e.clear(); _ob_r2.clear(); _ob_ax.clear(); _ob_sy.clear()
		for t in obstacles:
			var e: Vector3 = (t[&"e"] as Vector3) + Vector3.ONE * tooth
			_ob_c.append(t[&"c"])
			_ob_e.append(e)
			_ob_r2.append(e.length_squared())
			_ob_ax.append(t[&"ax"])
			_ob_sy.append(float(t.get(&"sy", -1.0)))
	var ob_c := _ob_c
	var ob_e := _ob_e
	var ob_ax := _ob_ax
	var ob_sy := _ob_sy
	var iters := int(_cfg[&"iters"])
	var hits := 0
	var pts := PackedVector3Array()
	pts.resize(base.size())
	for it in iters:
		for i in base.size():
			pts[i] = _point(base[i], i)
		var at := -1
		var push := Vector3.ZERO
		var depth := 0.0
		var best := -1.0
		# Caixas orientadas (dentes): penetração mais funda manda.
		for i in pts.size():
			for oi in ob_c.size():
				var ax: Array = ob_ax[oi]
				var r: Vector3 = pts[i] - ob_c[oi]
				if r.length_squared() > _ob_r2[oi]:
					continue
				var l := Vector3(r.dot(ax[0]), r.dot(ax[1]), r.dot(ax[2]))
				var e := ob_e[oi]
				if absf(l.x) >= e.x or absf(l.y) >= e.y or absf(l.z) >= e.z:
					continue
				var sy := ob_sy[oi]
				# x nunca é a saída (deslizar de lado não resolve dente);
				# y sai no sentido oposto ao lado da caixa.
				var g := Vector3(e.x - absf(l.x) + 9.0, (e.y - sy * l.y) * over, e.z - absf(l.z))
				var axis := g.min_axis_index()
				if g[axis] > best:
					best = g[axis]
					depth = g.y / over if axis == 1 else g[axis]
					at = i
					push = (ax[axis] as Vector3) * (sy if axis == 1
						else (1.0 if l[axis] + 1e-12 >= 0.0 else -1.0))
		# Curvas dos lábios, só na faixa da boca.
		if has_lips:
			var da := -1e9
			var db := -1e9
			var ia := 0
			var ib := 0
			for i in pts.size():
				if absf(pts[i].z - lip_z) >= float(_cfg[&"lip_band_mm"]):
					continue
				var a := pts[i].y - (_curve(pts[i].x, lip_up) - skin)
				var b := _curve(pts[i].x, lip_low) + skin - pts[i].y
				if a > da:
					da = a
					ia = i
				if b > db:
					db = b
					ib = i
			if da > depth:
				depth = da
				at = ia
				push = Vector3.DOWN
			if db > depth:
				depth = db
				at = ib
				push = Vector3.UP
		# Palato: altura máxima por (x, z). palate_min (opcional) é a menor
		# altura do palato: se nenhuma sonda chega lá, nem chama o Callable.
		if palate.is_valid() and not (ctx.has(&"palate_min")
				and _max_y(pts) + skin <= float(ctx[&"palate_min"])):
			var dr := -1e9
			var ir := 0
			for i in pts.size():
				var r := pts[i].y + skin - float(palate.call(pts[i].x, pts[i].z))
				if r > dr:
					dr = r
					ir = i
			if dr > depth:
				depth = dr
				at = ir
				push = Vector3.DOWN
		if at < 0 or depth < 0.02:  # 0,02 mm << folga; não perseguir ruído
			break
		hits += 1
		var jac := PackedFloat64Array()
		jac.resize(nc)
		var n2 := 0.0
		for k in nc:
			var q := _flat[at * nc + k].dot(push)
			if (x[k] <= 0.0 and q < 0.0) or (x[k] >= 1.0 and q > 0.0):
				q = 0.0
			jac[k] = q
			n2 += q * q
		if n2 < 0.6 or it >= iters * 0.6:
			# Jacobiano fraco ou solver cansado: recolhe em vez de tremer.
			var out_i := int(_cfg[&"out_channel"])
			if out_i >= 0:
				x[out_i] = maxf(0.0, x[out_i] - float(_cfg[&"retract"]))
			for k in _channels.size():
				if k != out_i:
					x[k] *= 0.86
		else:
			for k in _channels.size():
				x[k] = clampf(x[k] + jac[k] * minf(depth * 1.05, 3.0) / n2, 0.0, 1.0)
	return hits


static func _curve(px: float, pts: PackedVector3Array) -> float:
	var n := pts.size()
	if px <= pts[0].x:
		return pts[0].y
	if px >= pts[n - 1].x:
		return pts[n - 1].y
	var i := 0
	while i < n - 2 and pts[i + 1].x < px:
		i += 1
	var h := pts[i + 1].x - pts[i].x
	return pts[i + 1].y if h < 1e-12 else pts[i].y + (pts[i + 1].y - pts[i].y) * (px - pts[i].x) / h


func _solve_cheek(w: Dictionary, ctx: Dictionary, dt: float) -> void:
	var goal := minf(float(_cfg[&"cheek_max"]),
		float(_cfg[&"cheek_open"]) * jaw_open + float(_cfg[&"cheek_vel"]) * maxf(0.0, _jaw_v)) \
		* (1.0 - float(w.get("cheek_puff", 0.0)))
	var r := spring(cheek, _cheek_v, goal, float(_cfg[&"cheek_w"]), dt)
	cheek = clampf(r.x, 0.0, 1.0)
	_cheek_v = r.y
	var total := float(w.get("cheek_suck", 0.0))
	w["cheek_hollow"] = cheek * (1.0 - total)
	# Limita o sugar para o forro não entrar na caixa do molar.
	var base: PackedVector3Array = ctx.get(&"cheek_base", PackedVector3Array())
	var delta: PackedVector3Array = ctx.get(&"cheek_delta", PackedVector3Array())
	var obstacles: Array = ctx.get(&"obstacles", [])
	if total > 0.0 and not base.is_empty() and base.size() == delta.size():
		var skin := float(_cfg[&"skin"])
		for it in 4:
			var worst := -1.0
			for i in base.size():
				var dl := delta[i]
				var q := base[i] + dl * total
				for t in obstacles:
					var ax: Array = t[&"ax"]
					var e: Vector3 = t[&"e"]
					var rel: Vector3 = q - (t[&"c"] as Vector3)
					var ln := rel.dot(ax[2])
					if absf(rel.dot(ax[0])) < e.x + skin and absf(rel.dot(ax[1])) < e.y + skin \
							and absf(ln) < e.z + skin:
						worst = maxf(worst, (e.z + skin - ln) / maxf(-dl.dot(ax[2]), 0.5))
			if worst < 0.0:
				break
			total = maxf(0.0, total - worst * 1.02)
	w["cheek_suck"] = total


static func _max_y(pts: PackedVector3Array) -> float:
	var m := -1e9
	for q in pts:
		m = maxf(m, q.y)
	return m
