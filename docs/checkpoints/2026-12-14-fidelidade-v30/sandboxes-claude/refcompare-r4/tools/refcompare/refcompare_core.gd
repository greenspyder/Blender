extends RefCounted
## Comparador de referência — núcleo. Espelho de python_mirror/compare.py (v3).
## Imagens: PackedFloat64Array em ordem de linha (idx = y*W + x), centros de pixel em (i+0,5, j+0,5).
## Entradas por vista: Y premultiplicado, alfa, rótulos (referência); Y, alfa, rótulos opcionais (candidata).

const Fig = preload("res://tools/refcompare/refcompare_figure.gd")

const TAU_VIS := 0.04        # erro local visível (pré-declarado)
const TAU_SIL := 1.5         # px de silhueta visível (pré-declarado)
const BODY_MM := 1650.0      # altura do corpo declarada (px -> mm)
const GROW := 12             # px de crescimento dos rótulos para fora da silhueta
const NARROW_MIN_LEN := 2.5
const NARROW_RATIO := 1.5
const REGION_GATE := 0.03
const ELONG_VINCO := 3.0
const MIN_WIDTH := 1.0       # v4 (S1): invasão estreita exige largura média >= 1 px
const FRAME_MARGIN := 2.0    # v3: a menos disso da borda da candidata = fora do quadro
const OUT_COST := 0.5        # v3: custo de alinhamento de pixel fora do quadro, × α_R
const GRAD_EDGE := 0.05      # degrau de luminância por px que conta como borda
const BIG := 1.0e20     # "infinito" local (não usar o nome INF, que é constante embutida)


# ------------------------------------------------------------------ utilidades
static func _isnull(v) -> bool:
	return typeof(v) == TYPE_NIL


static func bilinear(img: PackedFloat64Array, w: int, h: int, qx: float, qy: float) -> float:
	var fx := qx - 0.5
	var fy := qy - 0.5
	var x0 := int(floor(fx))
	var y0 := int(floor(fy))
	var ax := fx - x0
	var ay := fy - y0
	var out := 0.0
	for dy in [0, 1]:
		var wy: float = ay if dy == 1 else 1.0 - ay
		var yy: int = y0 + dy
		if yy < 0 or yy >= h:
			continue
		for dx in [0, 1]:
			var wx: float = ax if dx == 1 else 1.0 - ax
			var xx: int = x0 + dx
			if xx < 0 or xx >= w:
				continue
			out += wx * wy * img[yy * w + xx]
	return out


static func moments(a: PackedFloat64Array, w: int, h: int) -> Array:
	var m := 0.0
	var sx := 0.0
	var sy := 0.0
	for j in range(h):
		for i in range(w):
			var v := a[j * w + i]
			m += v
			sx += v * (i + 0.5)
			sy += v * (j + 0.5)
	var cx := sx / m
	var cy := sy / m
	var mxx := 0.0
	var myy := 0.0
	var mxy := 0.0
	for j in range(h):
		for i in range(w):
			var v := a[j * w + i]
			var dx := i + 0.5 - cx
			var dy := j + 0.5 - cy
			mxx += v * dx * dx
			myy += v * dy * dy
			mxy += v * dx * dy
	mxx /= m
	myy /= m
	mxy /= m
	return [m, cx, cy, 0.5 * atan2(2.0 * mxy, mxx - myy)]


## Média em janela (2r+1)², preenchimento com zero (igual a uniform_filter mode=constant).
static func box(img: PackedFloat64Array, w: int, h: int, r: int) -> PackedFloat64Array:
	var k := 2 * r + 1
	var tmp := PackedFloat64Array(); tmp.resize(w * h)
	var out := PackedFloat64Array(); out.resize(w * h)
	for j in range(h):
		for i in range(w):
			var s := 0.0
			for d in range(-r, r + 1):
				var x := i + d
				if x >= 0 and x < w:
					s += img[j * w + x]
			tmp[j * w + i] = s
	for j in range(h):
		for i in range(w):
			var s := 0.0
			for d in range(-r, r + 1):
				var y := j + d
				if y >= 0 and y < h:
					s += tmp[y * w + i]
			out[j * w + i] = s / float(k * k)
	return out


## Dilatação com elemento quadrado (2r+1)², separável.
static func dilate(mask: PackedByteArray, w: int, h: int, r: int) -> PackedByteArray:
	var tmp := PackedByteArray(); tmp.resize(w * h)
	var out := PackedByteArray(); out.resize(w * h)
	for j in range(h):
		for i in range(w):
			var v := 0
			for d in range(maxi(0, i - r), mini(w - 1, i + r) + 1):
				if mask[j * w + d] != 0:
					v = 1
					break
			tmp[j * w + i] = v
	for j in range(h):
		for i in range(w):
			var v := 0
			for d in range(maxi(0, j - r), mini(h - 1, j + r) + 1):
				if tmp[d * w + i] != 0:
					v = 1
					break
			out[j * w + i] = v
	return out


## Transformada de distância euclidiana exata (Felzenszwalb & Huttenlocher).
## Distância de cada pixel com mask != 0 até o pixel mais próximo com mask == 0 (igual a scipy edt(mask)).
static func edt(mask: PackedByteArray, w: int, h: int) -> PackedFloat64Array:
	var f := PackedFloat64Array(); f.resize(w * h)
	for idx in range(w * h):
		f[idx] = BIG if mask[idx] != 0 else 0.0
	var tmp := PackedFloat64Array(); tmp.resize(w * h)
	var col := PackedFloat64Array(); col.resize(h)
	for i in range(w):
		for j in range(h):
			col[j] = f[j * w + i]
		var d := _edt1d(col)
		for j in range(h):
			tmp[j * w + i] = d[j]
	var row := PackedFloat64Array(); row.resize(w)
	var out := PackedFloat64Array(); out.resize(w * h)
	for j in range(h):
		for i in range(w):
			row[i] = tmp[j * w + i]
		var d2 := _edt1d(row)
		for i in range(w):
			out[j * w + i] = sqrt(d2[i])
	return out


static func _edt1d(f: PackedFloat64Array) -> PackedFloat64Array:
	var n := f.size()
	var d := PackedFloat64Array(); d.resize(n)
	var v := PackedInt32Array(); v.resize(n)
	var z := PackedFloat64Array(); z.resize(n + 1)
	var k := 0
	var first := -1
	for q in range(n):
		if f[q] < BIG:
			first = q
			break
	if first < 0:
		d.fill(BIG)
		return d
	v[0] = first
	z[0] = -BIG
	z[1] = BIG
	for q in range(first + 1, n):
		if f[q] >= BIG:
			continue
		var s := ((f[q] + q * q) - (f[v[k]] + v[k] * v[k])) / (2.0 * q - 2.0 * v[k])
		while s <= z[k]:
			k -= 1
			s = ((f[q] + q * q) - (f[v[k]] + v[k] * v[k])) / (2.0 * q - 2.0 * v[k])
		k += 1
		v[k] = q
		z[k] = s
		z[k + 1] = BIG
	k = 0
	for q in range(n):
		while z[k + 1] < q:
			k += 1
		d[q] = (q - v[k]) * (q - v[k]) + f[v[k]]
	return d


# ------------------------------------------------------------------ alinhamento
static func _map(p: Array, mref: Array, PX: float, PY: float) -> Vector2:
	var s := exp(float(p[2]))
	var th := deg_to_rad(float(p[3]))
	var c := cos(th)
	var sn := sin(th)
	var dx := PX - float(mref[0])
	var dy := PY - float(mref[1])
	return Vector2(s * (c * dx - sn * dy) + mref[0] + p[0], s * (sn * dx + c * dy) + mref[1] + p[1])


static func inside_frame(q: Vector2, w: int, h: int) -> bool:
	return q.x >= FRAME_MARGIN and q.x <= w - FRAME_MARGIN and q.y >= FRAME_MARGIN and q.y <= h - FRAME_MARGIN


## Similaridade (translação, escala, rotação) que leva a referência à candidata. Inicializa por momentos e
## refina por descida coordenada minimizando a soma L1 |aR − aC∘T| (robusta a defeitos locais).
static func align(aR: PackedFloat64Array, aC: PackedFloat64Array, w: int, h: int) -> Dictionary:
	var MR := moments(aR, w, h)
	var MC := moments(aC, w, h)
	var s0 := sqrt(MC[0] / MR[0])
	var dth := rad_to_deg(MC[3] - MR[3])
	dth = fposmod(dth + 90.0, 180.0) - 90.0
	var params: Array = [MC[1] - MR[1], MC[2] - MR[2], log(s0), dth]
	var mref: Array = [MR[1], MR[2]]
	# estágio grosso: grade a cada 3 px; estágio fino: faixa de 8 px em torno da borda
	var gx := PackedFloat64Array()
	var gy := PackedFloat64Array()
	var gr := PackedFloat64Array()
	for j in range(h):
		for i in range(w):
			if j % 3 == 0 and i % 3 == 0:
				gx.append(i + 0.5)
				gy.append(j + 0.5)
				gr.append(aR[j * w + i])
	var edge := PackedByteArray(); edge.resize(w * h)
	for idx in range(w * h):
		edge[idx] = 1 if (aR[idx] > 0.01 and aR[idx] < 0.99) else 0
	var band := dilate(edge, w, h, 8)
	var bx := PackedFloat64Array()
	var by := PackedFloat64Array()
	var br := PackedFloat64Array()
	var be := PackedByteArray()
	for j in range(h):
		for i in range(w):
			if band[j * w + i] != 0:
				bx.append(i + 0.5)
				by.append(j + 0.5)
				br.append(aR[j * w + i])
				be.append(edge[j * w + i])
	var stages := [[gx, gy, gr, [4.0, 4.0, 0.02, 1.0], 0.25], [bx, by, br, [0.5, 0.5, 0.004, 0.2], 0.01]]
	var evals := 0
	for stg in stages:
		var PX: PackedFloat64Array = stg[0]
		var PY: PackedFloat64Array = stg[1]
		var ref: PackedFloat64Array = stg[2]
		var steps: Array = (stg[3] as Array).duplicate()
		var stop: float = stg[4]
		var best := _align_cost(params, mref, PX, PY, ref, aC, w, h)
		evals += 1
		while float(steps[0]) >= stop:
			var improved := false
			for k in range(4):
				for sgn in [1.0, -1.0]:
					var trial: Array = params.duplicate()
					trial[k] = float(trial[k]) + sgn * float(steps[k])
					var c := _align_cost(trial, mref, PX, PY, ref, aC, w, h)
					evals += 1
					if c < best - 1e-9:
						best = c
						params = trial
						improved = true
						break
			if not improved:
				for k in range(4):
					steps[k] = float(steps[k]) * 0.5
	# resíduo: soma |Δα| na faixa (dentro do quadro) / pixels de borda dentro do quadro
	var l1 := 0.0
	var perim := 0
	for n in range(bx.size()):
		var q := _map(params, mref, bx[n], by[n])
		if inside_frame(q, w, h):
			l1 += absf(br[n] - bilinear(aC, w, h, q.x, q.y))
			perim += be[n]
	return {"params": params, "mref": mref, "residual_px": l1 / maxf(perim, 1.0), "evals": evals}


static func _align_cost(p: Array, mref: Array, PX: PackedFloat64Array, PY: PackedFloat64Array,
		ref: PackedFloat64Array, aC: PackedFloat64Array, w: int, h: int) -> float:
	var s := exp(float(p[2]))
	var th := deg_to_rad(float(p[3]))
	var c := cos(th) * s
	var sn := sin(th) * s
	var mx: float = mref[0]
	var my: float = mref[1]
	var tx: float = p[0]
	var ty: float = p[1]
	var total := 0.0
	for n in range(PX.size()):
		var dx := PX[n] - mx
		var dy := PY[n] - my
		var qx := c * dx - sn * dy + mx + tx
		var qy := sn * dx + c * dy + my + ty
		if qx >= FRAME_MARGIN and qx <= w - FRAME_MARGIN and qy >= FRAME_MARGIN and qy <= h - FRAME_MARGIN:
			total += absf(ref[n] - bilinear(aC, w, h, qx, qy))
		else:
			total += OUT_COST * ref[n]
	return total


## Converte para a convenção do gerador: Q = s R (P − c) + c + t, c = centro da tela.
static func to_camera(al: Dictionary, ccx: float = Fig.CX, ccy: float = Fig.CY) -> Array:
	var p: Array = al["params"]
	var s := exp(float(p[2]))
	var th := deg_to_rad(float(p[3]))
	var c := cos(th)
	var sn := sin(th)
	var mx: float = al["mref"][0]
	var my: float = al["mref"][1]
	var rx := s * (c * (mx - ccx) - sn * (my - ccy))
	var ry := s * (sn * (mx - ccx) + c * (my - ccy))
	return [mx + p[0] - ccx - rx, my + p[1] - ccy - ry, s, p[3]]


static func warp(al: Dictionary, img: PackedFloat64Array, w: int, h: int) -> PackedFloat64Array:
	var out := PackedFloat64Array(); out.resize(w * h)
	for j in range(h):
		for i in range(w):
			var q := _map(al["params"], al["mref"], i + 0.5, j + 0.5)
			out[j * w + i] = bilinear(img, w, h, q.x, q.y)
	return out


static func warp_nearest(al: Dictionary, img: PackedInt32Array, w: int, h: int) -> PackedInt32Array:
	var out := PackedInt32Array(); out.resize(w * h)
	for j in range(h):
		for i in range(w):
			var q := _map(al["params"], al["mref"], i + 0.5, j + 0.5)
			var xx := int(floor(q.x))
			var yy := int(floor(q.y))
			if xx >= 0 and xx < w and yy >= 0 and yy < h:
				out[j * w + i] = img[yy * w + xx]
	return out


static func frame_mask(al: Dictionary, w: int, h: int) -> PackedByteArray:
	var out := PackedByteArray(); out.resize(w * h)
	for j in range(h):
		for i in range(w):
			out[j * w + i] = 1 if inside_frame(_map(al["params"], al["mref"], i + 0.5, j + 0.5), w, h) else 0
	return out


# ------------------------------------------------------------------ mapas
static func grad_mag(Y: PackedFloat64Array, w: int, h: int) -> PackedFloat64Array:
	var out := PackedFloat64Array(); out.resize(w * h)
	for j in range(h):
		for i in range(w):
			var xl := maxi(i - 1, 0)
			var xr := mini(i + 1, w - 1)
			var yu := maxi(j - 1, 0)
			var yd := mini(j + 1, h - 1)
			var gx := absf(Y[j * w + xr] - Y[j * w + xl]) * 0.5
			var gy := absf(Y[yd * w + i] - Y[yu * w + i]) * 0.5
			out[j * w + i] = maxf(gx, gy)
	return out


## Retorna [e, e_w]. Na faixa de borda (alfa parcial ou degrau de luminância, dilatada 1 px) usa tolerância
## simétrica por intervalo: distância de C(p) ao [mín, máx] de R na 3×3, e vice-versa.
static func error_map(YR: PackedFloat64Array, aR: PackedFloat64Array, YC: PackedFloat64Array,
		aC: PackedFloat64Array, w: int, h: int) -> Array:
	var N := w * h
	var gR := grad_mag(YR, w, h)
	var gC := grad_mag(YC, w, h)
	var raw := PackedByteArray(); raw.resize(N)
	for idx in range(N):
		var b := (aR[idx] > 0.02 and aR[idx] < 0.98) or (aC[idx] > 0.02 and aC[idx] < 0.98)
		b = b or gR[idx] > GRAD_EDGE or gC[idx] > GRAD_EDGE
		raw[idx] = 1 if b else 0
	var band := dilate(raw, w, h, 1)
	var e := PackedFloat64Array(); e.resize(N)
	for j in range(h):
		for i in range(w):
			var idx := j * w + i
			if band[idx] == 0:
				e[idx] = absf(YR[idx] - YC[idx])
				continue
			var loR := BIG
			var hiR := -BIG
			var loC := BIG
			var hiC := -BIG
			for dy in [-1, 0, 1]:
				var yy: int = clampi(j + dy, 0, h - 1)
				for dx in [-1, 0, 1]:
					var xx: int = clampi(i + dx, 0, w - 1)
					var r := YR[yy * w + xx]
					var c := YC[yy * w + xx]
					loR = minf(loR, r)
					hiR = maxf(hiR, r)
					loC = minf(loC, c)
					hiC = maxf(hiC, c)
			var e1 := maxf(0.0, maxf(loR - YC[idx], YC[idx] - hiR))
			var e2 := maxf(0.0, maxf(loC - YR[idx], YR[idx] - hiC))
			e[idx] = maxf(e1, e2)
	return [e, box(e, w, h, 2)]


## Crescimento determinístico dos rótulos para o fundo (ordem: esq, dir, cima, baixo), GROW passos.
static func grow_labels(lab: PackedInt32Array, w: int, h: int, steps: int = GROW) -> PackedInt32Array:
	var g := lab.duplicate()
	for _it in range(steps):
		var prev := g.duplicate()
		for j in range(h):
			for i in range(w):
				var idx := j * w + i
				if prev[idx] != 0:
					continue
				var v := 0
				if i - 1 >= 0 and prev[idx - 1] != 0:
					v = prev[idx - 1]
				elif i + 1 < w and prev[idx + 1] != 0:
					v = prev[idx + 1]
				elif j - 1 >= 0 and prev[idx - w] != 0:
					v = prev[idx - w]
				elif j + 1 < h and prev[idx + w] != 0:
					v = prev[idx + w]
				if v != 0:
					g[idx] = v
	return g


static func region_stats(labR: PackedInt32Array, labC: PackedInt32Array, w: int, h: int) -> Dictionary:
	var AR := PackedInt64Array(); AR.resize(13)
	var AC := PackedInt64Array(); AC.resize(13)
	var sxR := PackedFloat64Array(); sxR.resize(13)
	var syR := PackedFloat64Array(); syR.resize(13)
	var sxC := PackedFloat64Array(); sxC.resize(13)
	var syC := PackedFloat64Array(); syC.resize(13)
	for j in range(h):
		for i in range(w):
			var idx := j * w + i
			var a := labR[idx]
			var c := labC[idx]
			if a > 0:
				AR[a] += 1
				sxR[a] += i
				syR[a] += j
			if c > 0:
				AC[c] += 1
				sxC[c] += i
				syC[c] += j
	var st := {}
	for L in range(1, 13):
		if AR[L] == 0:
			continue
		var cR := Vector2(sxR[L] / AR[L] + 0.5, syR[L] / AR[L] + 0.5)
		var cC := cR
		if AC[L] > 0:
			cC = Vector2(sxC[L] / AC[L] + 0.5, syC[L] / AC[L] + 0.5)
		var req := sqrt(AR[L] / PI)
		var dA := float(AC[L] - AR[L]) / AR[L]
		var dcx := cC.x - cR.x
		var dcy := cC.y - cR.y
		st[L] = {"AR": AR[L], "AC": AC[L], "dA": dA, "dcx": dcx, "dcy": dcy, "cR": cR, "cC": cC,
			"size_score": absf(dA) / 2.0, "shift_score": Vector2(dcx, dcy).length() / req,
			"dsep": 0.0, "dsep_self": 0.0}
	for L in st.keys():
		var o: int = Fig.PAIRS.get(L, -1)
		if st.has(o):
			var s: Dictionary = st[L]
			var so: Dictionary = st[o]
			s["dsep"] = absf(so["cC"].x - s["cC"].x) - absf(so["cR"].x - s["cR"].x)
			var away := 1.0 if s["cR"].x > so["cR"].x else -1.0
			s["dsep_self"] = s["dcx"] * away
	return st


static func direction_text(s: Dictionary) -> Array:
	var out: Array = []
	if s["size_score"] >= REGION_GATE:
		out.append("maior" if s["dA"] > 0 else "menor")
	if s["shift_score"] >= REGION_GATE:
		if absf(s["dcy"]) >= 0.5:
			out.append("mais baixo" if s["dcy"] > 0 else "mais alto")
		if absf(s["dsep_self"]) >= 0.5:
			out.append("mais separado" if s["dsep_self"] > 0 else "mais junto")
	return out


# ------------------------------------------------------------------ silhueta
static func _gradient(a: PackedFloat64Array, w: int, h: int) -> Array:
	# igual a numpy.gradient: diferença central no interior, unilateral nas bordas
	var gx := PackedFloat64Array(); gx.resize(w * h)
	var gy := PackedFloat64Array(); gy.resize(w * h)
	for j in range(h):
		for i in range(w):
			var idx := j * w + i
			if i == 0:
				gx[idx] = a[idx + 1] - a[idx]
			elif i == w - 1:
				gx[idx] = a[idx] - a[idx - 1]
			else:
				gx[idx] = (a[idx + 1] - a[idx - 1]) * 0.5
			if j == 0:
				gy[idx] = a[idx + w] - a[idx]
			elif j == h - 1:
				gy[idx] = a[idx] - a[idx - w]
			else:
				gy[idx] = (a[idx + w] - a[idx - w]) * 0.5
	return [gx, gy]


static func _edges(getter: Callable, n: int) -> Array:
	var out: Array = []
	for i in range(n - 1):
		var a0: float = getter.call(i)
		var a1: float = getter.call(i + 1)
		if (a0 < 0.5) != (a1 < 0.5):
			out.append([i + 0.5 + (0.5 - a0) / (a1 - a0), 1 if a1 > a0 else -1, i])
	return out


## Amostras de borda: varredura por linha (bordas ~verticais) e por coluna (~horizontais), subpixel em α = 0,5.
static func edge_samples(aR: PackedFloat64Array, aC: PackedFloat64Array, labG: PackedInt32Array,
		w: int, h: int) -> Array:
	var samples: Array = []
	var G := _gradient(aR, w, h)
	var gx: PackedFloat64Array = G[0]
	var gy: PackedFloat64Array = G[1]
	for axis in ["row", "col"]:
		var nlines: int = h if axis == "row" else w
		var nlen: int = w if axis == "row" else h
		for j in range(nlines):
			var getR: Callable
			var getC: Callable
			if axis == "row":
				getR = func(i: int) -> float: return aR[j * w + i]
				getC = func(i: int) -> float: return aC[j * w + i]
			else:
				getR = func(i: int) -> float: return aR[i * w + j]
				getC = func(i: int) -> float: return aC[i * w + j]
			var eR := _edges(getR, nlen)
			var eC := _edges(getC, nlen)
			for er in eR:
				var pos: float = er[0]
				var pol: int = er[1]
				var i: int = er[2]
				var ip: int = i if pol < 0 else i + 1
				var io: int = i + 1 if pol < 0 else i
				var idp: int = (j * w + ip) if axis == "row" else (ip * w + j)
				var ido: int = (j * w + io) if axis == "row" else (io * w + j)
				var GA: PackedFloat64Array = gx if axis == "row" else gy
				var GB: PackedFloat64Array = gy if axis == "row" else gx
				if absf(GA[idp]) + absf(GA[ido]) < absf(GB[idp]) + absf(GB[ido]):
					continue
				var best := BIG
				var found := false
				for ec in eC:
					if ec[1] == pol and absf(ec[0] - pos) <= 20.0 and (not found or absf(ec[0] - pos) < absf(best - pos)):
						best = ec[0]
						found = true
				var lab: int = labG[idp]
				var x: float = pos if axis == "row" else j + 0.5
				var y: float = j + 0.5 if axis == "row" else pos
				if not found:
					samples.append({"axis": axis, "x": x, "y": y, "pol": pol, "d": null, "label": lab, "curv": 0.0})
					continue
				var d: float = (pos - best) if pol > 0 else (best - pos)   # + = candidata para fora
				samples.append({"axis": axis, "x": x, "y": y, "pol": pol, "d": d, "label": lab, "curv": 0.0})
	return samples


## d''(t) ao longo da borda, ligando amostras em linhas/colunas vizinhas (mesma polaridade, |Δ| ≤ 2 px).
static func link_curvature(samples: Array) -> Array:
	var index := {}
	for k in range(samples.size()):
		var s: Dictionary = samples[k]
		if _isnull(s["d"]):
			continue
		var along: float = s["y"] if s["axis"] == "row" else s["x"]
		var key := "%s|%d|%d" % [s["axis"], int(floor(along)), s["pol"]]
		if not index.has(key):
			index[key] = []
		index[key].append(k)
	for s in samples:
		s["curv"] = 0.0
		if _isnull(s["d"]):
			continue
		var along: float = s["y"] if s["axis"] == "row" else s["x"]
		var across: float = s["x"] if s["axis"] == "row" else s["y"]
		var nb: Array = []
		for o in [-1, 1]:
			var key := "%s|%d|%d" % [s["axis"], int(floor(along)) + o, s["pol"]]
			var bestd := BIG
			var bestv = null
			for m in index.get(key, []):
				var t: Dictionary = samples[m]
				var ac: float = t["x"] if t["axis"] == "row" else t["y"]
				if absf(ac - across) <= 2.0 and absf(ac - across) < bestd:
					bestd = absf(ac - across)
					bestv = t["d"]
			nb.append(bestv)
		if not _isnull(nb[0]) and not _isnull(nb[1]):
			s["curv"] = float(nb[0]) - 2.0 * float(s["d"]) + float(nb[1])
	return samples


static func height_profile(samples: Array, body_bot: float, mm_per_px: float) -> Array:
	var prof := {}
	for s in samples:
		if s["axis"] != "row" or _isnull(s["d"]):
			continue
		var y := int(floor(s["y"]))
		if not prof.has(y):
			prof[y] = {"left": null, "right": null, "left_x": 1e9, "right_x": -1e9}
		var p: Dictionary = prof[y]
		if s["pol"] > 0 and s["x"] < p["left_x"]:
			p["left_x"] = s["x"]
			p["left"] = s["d"]
		if s["pol"] < 0 and s["x"] > p["right_x"]:
			p["right_x"] = s["x"]
			p["right"] = s["d"]
	var ys := prof.keys()
	ys.sort()
	var rows: Array = []
	for y in ys:
		var p: Dictionary = prof[y]
		rows.append({"y": y, "altura_mm": snappedf((body_bot - (y + 0.5)) * mm_per_px, 0.1),
			"esq_px": null if _isnull(p["left"]) else snappedf(p["left"], 0.001),
			"dir_px": null if _isnull(p["right"]) else snappedf(p["right"], 0.001)})
	return rows


static func _stable_sort(arr: Array, less: Callable) -> Array:
	# ordenação por inserção estável (listas pequenas); sort_custom do Godot não é estável
	var out := arr.duplicate()
	for i in range(1, out.size()):
		var x = out[i]
		var j := i - 1
		while j >= 0 and less.call(x, out[j]):
			out[j + 1] = out[j]
			j -= 1
		out[j + 1] = x
	return out


## Trechos contínuos (ao longo da borda) fora/dentro de τ_sil.
static func sil_segments(samples: Array, mm_per_px: float) -> Array:
	var groups := {}
	var order: Array = []
	for s in samples:
		if _isnull(s["d"]) or absf(s["d"]) <= TAU_SIL:
			continue
		var sign := "fora" if s["d"] > 0 else "dentro"
		var key := [s["axis"], s["pol"], sign, s["label"]]
		var ks := str(key)
		if not groups.has(ks):
			groups[ks] = {"key": key, "items": []}
			order.append(ks)
		groups[ks]["items"].append(s)
	var segs: Array = []
	for ks in order:
		var key: Array = groups[ks]["key"]
		var axis: String = key[0]
		var L: Array = _stable_sort(groups[ks]["items"], func(a, b): return (a["y"] if axis == "row" else a["x"]) < (b["y"] if axis == "row" else b["x"]))
		var cur: Array = [L[0]]
		for n in range(1, L.size()):
			var t: Dictionary = L[n]
			var pa: Dictionary = cur[-1]
			var along_gap: float = (t["y"] - pa["y"]) if axis == "row" else (t["x"] - pa["x"])
			var across_gap: float = absf((t["x"] - pa["x"]) if axis == "row" else (t["y"] - pa["y"]))
			if along_gap <= 1.5 and across_gap <= 3.0:
				cur.append(t)
			else:
				segs.append([axis, key[2], key[3], cur])
				cur = [t]
		segs.append([axis, key[2], key[3], cur])
	var out: Array = []
	for sg in segs:
		var axis: String = sg[0]
		var cur: Array = sg[3]
		var mx := 0.0
		var lo := BIG
		var hi := -BIG
		var pk := 0.0
		for t in cur:
			mx = maxf(mx, absf(t["d"]))
			var al: float = t["y"] if axis == "row" else t["x"]
			lo = minf(lo, al)
			hi = maxf(hi, al)
			pk = maxf(pk, absf(t["curv"]))
		out.append({"regiao": Fig.LABELS[sg[2]], "lado": sg[1], "eixo": "altura" if axis == "row" else "largura",
			"de": snappedf(lo, 0.1), "ate": snappedf(hi, 0.1), "max_px": snappedf(mx, 0.01),
			"max_mm": snappedf(mx * mm_per_px, 0.1), "pico_curvatura": snappedf(pk, 0.01)})
	return _stable_sort(out, func(a, b): return a["max_px"] > b["max_px"])


# ------------------------------------------------------------------ análise de uma vista
static func analyze_view(YR: PackedFloat64Array, aR: PackedFloat64Array, labR: PackedInt32Array,
		YC: PackedFloat64Array, aC: PackedFloat64Array, labC, w: int, h: int) -> Dictionary:
	var N := w * h
	var al := align(aR, aC, w, h)
	var YCw := warp(al, YC, w, h)
	var aCw := warp(al, aC, w, h)
	var has_lab: bool = not _isnull(labC)
	var labCw := PackedInt32Array()
	if has_lab:
		labCw = warp_nearest(al, labC, w, h)
	var em := error_map(YR, aR, YCw, aCw, w, h)
	var e: PackedFloat64Array = em[0]
	var inframe := frame_mask(al, w, h)
	for idx in range(N):
		if inframe[idx] == 0:
			e[idx] = 0.0
	var ew := box(e, w, h, 2)
	for idx in range(N):
		if inframe[idx] == 0:
			ew[idx] = 0.0
	var labG := grow_labels(labR, w, h)
	var fora_px := 0
	var fora_reg := {}
	for idx in range(N):
		if aR[idx] >= 0.5 and inframe[idx] == 0:
			fora_px += 1
			if labR[idx] > 0:
				var nm: String = Fig.LABELS[labR[idx]]
				fora_reg[nm] = int(fora_reg.get(nm, 0)) + 1
	var top := -1
	var bot := -1
	for j in range(h):
		for i in range(w):
			if aR[j * w + i] > 0.5:
				if top < 0:
					top = j
				bot = j
				break
	var body_top := float(top)
	var body_bot := float(bot + 1)
	var mm_per_px := BODY_MM / (body_bot - body_top)
	var raw_samples := edge_samples(aR, aCw, labG, w, h)
	var samples: Array = []
	for s in raw_samples:
		var xi := mini(int(s["x"]), w - 1)
		var yi := mini(int(s["y"]), h - 1)
		if inframe[yi * w + xi] != 0:
			samples.append(s)
	samples = link_curvature(samples)
	var stats := {}
	var labR_in := PackedInt32Array(); labR_in.resize(N)
	var labC_in := PackedInt32Array(); labC_in.resize(N)
	if has_lab:
		for idx in range(N):
			labR_in[idx] = labR[idx] if inframe[idx] != 0 else 0
			labC_in[idx] = labCw[idx] if inframe[idx] != 0 else 0
		stats = region_stats(labR_in, labC_in, w, h)
	var fgR := PackedByteArray(); fgR.resize(N)
	var bgR := PackedByteArray(); bgR.resize(N)
	for idx in range(N):
		fgR[idx] = 1 if aR[idx] >= 0.5 else 0
		bgR[idx] = 1 - fgR[idx]
	var dist_out := edt(bgR, w, h)   # para pixels fora: distância até o corpo
	var dist_in := edt(fgR, w, h)    # para pixels dentro: distância até o fundo
	var vis := PackedByteArray(); vis.resize(N)
	for idx in range(N):
		vis[idx] = 1 if ew[idx] > TAU_VIS else 0
	var comps := connected_components(vis, w, h)
	var blobs: Array = []
	var edt_cache := {}
	var ctx := {"w": w, "h": h, "ew": ew, "e": e, "YR": YR, "YC": YCw, "aR": aR, "aC": aCw, "labG": labG,
		"samples": samples, "stats": stats, "dist_out": dist_out, "dist_in": dist_in, "labR": labR,
		"labC": labCw if has_lab else null, "edt_cache": edt_cache}
	for comp in comps:
		blobs.append(blob_features(comp, ctx))
	var regions: Array = []
	for L in range(1, 13):
		var any := false
		var mx := 0.0
		var aff := 0
		for idx in range(N):
			if labG[idx] == L:
				any = true
				mx = maxf(mx, ew[idx])
				if vis[idx] != 0:
					aff += 1
		if not any:
			continue
		var r := {"regiao": Fig.LABELS[L], "erro_local_max": snappedf(mx, 0.0001), "area_afetada_px": aff}
		if stats.has(L):
			var s: Dictionary = stats[L]
			r["dA_rel"] = snappedf(s["dA"], 0.0001)
			r["dcy_px"] = snappedf(s["dcy"], 0.01)
			r["dsep_px"] = snappedf(s["dsep_self"], 0.01)
			r["direcao"] = direction_text(s)
		regions.append(r)
	var ew_max := 0.0
	for idx in range(N):
		ew_max = maxf(ew_max, ew[idx])
	return {"align": al, "camera_est": to_camera(al, w * 0.5, h * 0.5), "fora_do_quadro": {"px": fora_px, "regioes": fora_reg},
		"ew": ew, "e": e, "vis": vis, "blobs": blobs, "regions": regions, "samples": samples,
		"mm_per_px": mm_per_px, "profile": height_profile(samples, body_bot, mm_per_px),
		"segments": sil_segments(samples, mm_per_px), "ew_max": ew_max, "YCw": YCw, "aCw": aCw}


## Componentes 8-conexas, em ordem de varredura do primeiro pixel (igual a scipy.ndimage.label).
static func connected_components(mask: PackedByteArray, w: int, h: int) -> Array:
	var seen := PackedByteArray(); seen.resize(w * h)
	var comps: Array = []
	for start in range(w * h):
		if mask[start] == 0 or seen[start] != 0:
			continue
		var pix := PackedInt32Array()
		var stack := PackedInt32Array([start])
		seen[start] = 1
		while stack.size() > 0:
			var idx := stack[stack.size() - 1]
			stack.remove_at(stack.size() - 1)
			pix.append(idx)
			var x := idx % w
			var y := idx / w
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					var xx: int = x + dx
					var yy: int = y + dy
					if xx < 0 or yy < 0 or xx >= w or yy >= h:
						continue
					var n := yy * w + xx
					if mask[n] != 0 and seen[n] == 0:
						seen[n] = 1
						stack.append(n)
		pix.sort()
		comps.append(pix)
	return comps


static func _region_edt(ctx: Dictionary, L: int) -> Array:
	var cache: Dictionary = ctx["edt_cache"]
	if not cache.has(L):
		var w: int = ctx["w"]
		var h: int = ctx["h"]
		var labR: PackedInt32Array = ctx["labR"]
		var inr := PackedByteArray(); inr.resize(w * h)
		var outr := PackedByteArray(); outr.resize(w * h)
		for idx in range(w * h):
			inr[idx] = 1 if labR[idx] == L else 0
			outr[idx] = 1 - inr[idx]
		cache[L] = [edt(outr, w, h), edt(inr, w, h)]
	return cache[L]


## v2: se um rótulo ganhou pixels no blob numa invasão estreita (forma de farpa), o blob é dele.
static func invading_region(pix: PackedInt32Array, ctx: Dictionary, default_region: int) -> int:
	var labR: PackedInt32Array = ctx["labR"]
	var labC: PackedInt32Array = ctx["labC"]
	var gained := {}
	for idx in pix:
		var c := labC[idx]
		if c > 0 and c != labR[idx]:
			if not gained.has(c):
				gained[c] = []
			gained[c].append(idx)
	var ks := gained.keys()
	ks.sort()
	var best := default_region
	var bestP := -1.0
	for L in ks:
		var present := false
		for idx in range(labR.size()):
			if labR[idx] == L:
				present = true
				break
		if not present:
			continue
		var d_out: PackedFloat64Array = _region_edt(ctx, L)[0]
		var P := 0.0
		for idx in gained[L]:
			P = maxf(P, d_out[idx])
		var A: int = gained[L].size()
		if P >= NARROW_MIN_LEN and P >= NARROW_RATIO * (A / P) and A / P >= MIN_WIDTH and P > bestP:
			best = L
			bestP = P
	return best


static func blob_features(pix: PackedInt32Array, ctx: Dictionary) -> Dictionary:
	var w: int = ctx["w"]
	var h: int = ctx["h"]
	var ew: PackedFloat64Array = ctx["ew"]
	var e: PackedFloat64Array = ctx["e"]
	var YR: PackedFloat64Array = ctx["YR"]
	var YC: PackedFloat64Array = ctx["YC"]
	var aR: PackedFloat64Array = ctx["aR"]
	var aC: PackedFloat64Array = ctx["aC"]
	var labG: PackedInt32Array = ctx["labG"]
	var labR: PackedInt32Array = ctx["labR"]
	var area := pix.size()
	var mass := 0.0
	var peak := 0.0
	var counts := PackedInt32Array(); counts.resize(13)
	var any_lab := false
	var x0 := w
	var y0 := h
	var x1 := -1
	var y1 := -1
	var interior := 0
	var dl := 0.0
	var inblob := PackedByteArray(); inblob.resize(w * h)
	for idx in pix:
		inblob[idx] = 1
		mass += ew[idx]
		peak = maxf(peak, ew[idx])
		if labG[idx] > 0:
			counts[labG[idx]] += 1
			any_lab = true
		var x := idx % w
		var y := idx / w
		x0 = mini(x0, x)
		y0 = mini(y0, y)
		x1 = maxi(x1, x)
		y1 = maxi(y1, y)
		if aR[idx] > 0.98 and aC[idx] > 0.98:
			interior += 1
		dl += YC[idx] - YR[idx]
	var region := 0
	if any_lab:
		for L in range(1, 13):
			if counts[L] > counts[region]:
				region = L
	var has_lab: bool = not _isnull(ctx["labC"])
	if has_lab:
		region = invading_region(pix, ctx, region)
	var A_out := 0
	var A_in := 0
	var P_out := 0.0
	var P_in := 0.0
	var d_out: PackedFloat64Array = ctx["dist_out"]
	var d_in: PackedFloat64Array = ctx["dist_in"]
	if has_lab and region > 0:
		var D := _region_edt(ctx, region)
		d_out = D[0]
		d_in = D[1]
		var labC: PackedInt32Array = ctx["labC"]
		for idx in pix:
			if labC[idx] == region and labR[idx] != region:
				A_out += 1
				P_out = maxf(P_out, d_out[idx])
			if labR[idx] == region and labC[idx] != region:
				A_in += 1
				P_in = maxf(P_in, d_in[idx])
	else:
		for idx in pix:
			if aC[idx] - aR[idx] > 0.25:
				A_out += 1
				P_out = maxf(P_out, d_out[idx])
			if aR[idx] - aC[idx] > 0.25:
				A_in += 1
				P_in = maxf(P_in, d_in[idx])
	var w_out := A_out / maxf(P_out, 1e-6) if A_out > 0 else 0.0
	var w_in := A_in / maxf(P_in, 1e-6) if A_in > 0 else 0.0
	var elong := weighted_elongation(pix, e, w)
	# amostras de silhueta dentro do blob dilatado 2 px
	var md := dilate(inblob, w, h, 2)
	var curv := 0.0
	var sil_out := 0.0
	var sil_in := 0.0
	for s in ctx["samples"]:
		if _isnull(s["d"]):
			continue
		var xi := int(s["x"])
		var yi := int(s["y"])
		if yi >= 0 and yi < h and xi >= 0 and xi < w and md[yi * w + xi] != 0:
			curv = maxf(curv, absf(s["curv"]))
			sil_out = maxf(sil_out, s["d"])
			sil_in = maxf(sil_in, -float(s["d"]))
	# v4: pixels do blob que mudaram de rótulo e quais regiões eles envolvem (regra de secundários)
	var lab_changed := 0
	var involve := {}
	if has_lab:
		var labCx: PackedInt32Array = ctx["labC"]
		for idx in pix:
			var lr := labR[idx]
			var lc := labCx[idx]
			if lr != lc:
				lab_changed += 1
				if lr > 0:
					involve[lr] = int(involve.get(lr, 0)) + 1
				if lc > 0 and lc != lr:
					involve[lc] = int(involve.get(lc, 0)) + 1
	var f := {"area": area, "mass": mass, "peak": peak, "region": region, "A_out": A_out, "A_in": A_in,
		"lab_changed": lab_changed, "involve": involve,
		"P_out": P_out, "P_in": P_in, "w_out": w_out, "w_in": w_in, "interior": float(interior) / area,
		"elong": elong, "curv": curv, "sil_out": sil_out, "sil_in": sil_in, "dlum": dl / area,
		"bbox": [x0, y0, x1, y1], "pix": pix}
	var cls := classify(f, ctx["stats"].get(region))
	f["type"] = cls[0]
	f["type_conf"] = cls[1]
	f["why"] = cls[2]
	f["det_conf"] = minf(1.0, peak / TAU_VIS - 1.0)
	return f


## Alongamento pelos momentos de 2ª ordem do erro BRUTO (sem a janela 5×5), pesado por e.
static func weighted_elongation(pix: PackedInt32Array, e: PackedFloat64Array, w: int) -> float:
	var W := 0.0
	var mx := 0.0
	var my := 0.0
	for idx in pix:
		var v := e[idx]
		W += v
		mx += v * (idx % w)
		my += v * (idx / w)
	if pix.size() < 3 or W <= 1e-9:
		return 1.0
	mx /= W
	my /= W
	var sxx := 0.0
	var syy := 0.0
	var sxy := 0.0
	for idx in pix:
		var v := e[idx]
		var dx := (idx % w) - mx
		var dy := (idx / w) - my
		sxx += v * dx * dx
		syy += v * dy * dy
		sxy += v * dx * dy
	sxx /= W
	syy /= W
	sxy /= W
	var tr := sxx + syy
	var det := sxx * syy - sxy * sxy
	var disc := sqrt(maxf(tr * tr / 4.0 - det, 0.0))
	return sqrt(maxf(tr / 2.0 + disc, 1e-9) / maxf(tr / 2.0 - disc, 1e-2))


static func _conf(margin: float) -> float:
	return clampf((margin - 1.0) / 2.0 + 0.5, 0.0, 1.0)


## Regras de tipo, em ordem (ajustadas só no DEV; ver CRITERIOS.md).
static func classify(f: Dictionary, st) -> Array:
	if f["P_out"] >= NARROW_MIN_LEN and f["P_out"] >= NARROW_RATIO * f["w_out"] and f["w_out"] >= MIN_WIDTH:
		return ["farpa", _conf(f["P_out"] / maxf(NARROW_RATIO * f["w_out"], NARROW_MIN_LEN)),
			"saliência fina: %.1f px para fora, largura média %.1f px" % [f["P_out"], f["w_out"]]]
	if f["P_in"] >= NARROW_MIN_LEN and f["P_in"] >= NARROW_RATIO * f["w_in"] and f["w_in"] >= MIN_WIDTH:
		return ["dobra", _conf(f["P_in"] / maxf(NARROW_RATIO * f["w_in"], NARROW_MIN_LEN)),
			"entalhe estreito: %.1f px para dentro, largura média %.1f px" % [f["P_in"], f["w_in"]]]
	if not _isnull(st) and maxf(st["size_score"], st["shift_score"]) >= REGION_GATE:
		if st["shift_score"] > st["size_score"]:
			return ["massa_deslocada", _conf(st["shift_score"] / maxf(st["size_score"], REGION_GATE)),
				"centro da região deslocado (%+.1f, %+.1f) px, área %+.1f%%" % [st["dcx"], st["dcy"], st["dA"] * 100.0]]
		var t := "massa_maior" if st["dA"] > 0 else "massa_menor"
		return [t, _conf(st["size_score"] / maxf(st["shift_score"], REGION_GATE)),
			"área visível da região %+.1f%%" % [st["dA"] * 100.0]]
	if f["A_in"] > 2 * f["A_out"] and f["A_in"] >= 10:
		return ["massa_menor", 0.5, "massa para dentro, ampla, sem mudança de região mensurável"]
	if f["A_out"] > 2 * f["A_in"] and f["A_out"] >= 10:
		return ["massa_maior", 0.5, "massa para fora, ampla, sem mudança de região mensurável"]
	if f["A_out"] >= 10 and f["A_in"] >= 10:
		return ["massa_deslocada", 0.4, "massa para dentro e para fora na mesma região"]
	if f["interior"] >= 0.8 and f["elong"] >= ELONG_VINCO:
		return ["vinco", _conf(f["elong"] / ELONG_VINCO),
			"linha interna alongada (%.1f:1), %s" % [f["elong"], "mais escura" if f["dlum"] < 0 else "mais clara"]]
	return ["sombreamento", 0.3, "diferença de tom sem mudança de forma mensurável"]
