extends RefCounted
## Figura procedural genérica (elipsoides) + defeitos plantados.
## Espelho exato de python_mirror/figure.py. Nenhum asset externo.
## Saída de render(): { "y": PackedFloat64Array (luminância premultiplicada), "a": alfa, "lab": rótulos, "w", "h" }

const W := 240
const H := 480
const CX := 120.0
const CY := 240.0
const SKIN := 0.85
const HAIR := 0.45
const MAX_FRAG := 8

const LABELS := {
	0: "fundo", 1: "cabeca", 2: "cabelo", 3: "peito_E", 4: "peito_D", 5: "barriga",
	6: "nadega_E", 7: "nadega_D", 8: "coxa_E", 9: "coxa_D", 10: "braco_E", 11: "braco_D",
	12: "outros",
}
const PAIRS := {3: 4, 4: 3, 6: 7, 7: 6, 8: 9, 9: 8, 10: 11, 11: 10}
const MIRROR_LABEL := {4: 3, 7: 6, 9: 8, 11: 10}


static func light() -> Vector3:
	return Vector3(-0.35, -0.45, 0.82).normalized()


static func _prim(label: int, x: float, y: float, z: float, rx: float, ry: float, rz: float,
		ang: float, alb: float) -> Dictionary:
	return {"label": label, "c": [x, y, z], "r": [rx, ry, rz], "ang": ang, "alb": alb}


static func base_body() -> Array:
	var P: Array = []
	var spec := [
		# label, x, y, z, rx, ry, rz, ang, alb, espelhar
		[2, 120, 56, -8, 34, 40, 30, 0.0, HAIR, false],
		[2, 120, 112, -22, 28, 46, 10, 0.0, HAIR, false],
		[1, 120, 64, 0, 29, 37, 29, 0.0, SKIN, false],
		[12, 120, 106, 0, 13, 20, 12, 0.0, SKIN, false],
		[12, 120, 166, 0, 46, 56, 26, 0.0, SKIN, false],
		[12, 76, 130, 0, 17, 15, 15, 0.0, SKIN, true],
		[4, 101, 162, 18, 20, 18, 15, 0.0, SKIN, true],
		[5, 120, 226, 6, 40, 38, 24, 0.0, SKIN, false],
		[12, 120, 268, 0, 48, 32, 28, 0.0, SKIN, false],
		[7, 99, 282, -20, 26, 26, 20, 0.0, SKIN, true],
		[9, 101, 340, 0, 22, 58, 22, 3.0, SKIN, true],
		[12, 104, 420, 0, 14, 46, 14, 1.0, SKIN, true],
		[11, 62, 178, 0, 11, 46, 11, 9.0, SKIN, true],
		[11, 50, 258, 0, 9, 42, 9, 5.0, SKIN, true],
	]
	for s in spec:
		P.append(_prim(s[0], float(s[1]), float(s[2]), float(s[3]), float(s[4]), float(s[5]), float(s[6]), s[7], s[8]))
		if s[9]:
			var ml: int = MIRROR_LABEL.get(s[0], s[0])
			P.append(_prim(ml, 240.0 - float(s[1]), float(s[2]), float(s[3]), float(s[4]), float(s[5]), float(s[6]), -s[7], s[8]))
	return P


static func _copy(p: Dictionary) -> Dictionary:
	return {"label": p["label"], "c": (p["c"] as Array).duplicate(), "r": (p["r"] as Array).duplicate(),
		"ang": p["ang"], "alb": p["alb"]}


static func view_transform(P: Array, view: String) -> Array:
	var out: Array = []
	for p in P:
		var q := _copy(p)
		if view == "costas":  # espelha x e inverte z: rótulos anatômicos continuam corretos
			q["c"] = [240.0 - p["c"][0], p["c"][1], -p["c"][2]]
			q["ang"] = -p["ang"]
		out.append(q)
	return out


## Retorna [primitivas, vincos, entalhes]. Defeitos em coordenadas da vista FRONTAL canônica.
static func apply_defects(P_in: Array, defects: Array) -> Array:
	var P: Array = []
	for p in P_in:
		P.append(_copy(p))
	var vincos: Array = []
	var carves: Array = []
	for d in defects:
		var k: String = d["kind"]
		if k == "massa" or k == "massa+":
			for p in P:
				if p["label"] == d["label"]:
					p["r"] = [p["r"][0] * d["sx"], p["r"][1] * d["sy"], p["r"][2] * d["sz"]]
		elif k == "desloca":
			for p in P:
				if p["label"] == d["label"]:
					p["c"] = [p["c"][0] + d["dx"], p["c"][1] + d["dy"], p["c"][2] + d.get("dz", 0.0)]
		elif k == "farpa":
			var L: float = d["length"]
			var base: float = d["base"]
			var a := deg_to_rad(float(d["ang"]))
			var cx: float = d["x"] + cos(a) * L * 0.5
			var cy: float = d["y"] + sin(a) * L * 0.5
			P.append(_prim(d["label"], cx, cy, d.get("z", 30.0), L * 0.5 + 1.0, base * 0.5, base * 0.5,
				d["ang"], d.get("alb", SKIN)))
		elif k == "vinco":
			vincos.append({"label": d["label"], "a": [d["x0"], d["y0"]], "b": [d["x1"], d["y1"]],
				"sigma": d.get("sigma", 1.2), "depth": d.get("depth", 0.35)})
		elif k == "dobra":
			var a2 := deg_to_rad(float(d["ang"]))
			var dep: float = d["depth"]
			var wid: float = d["width"]
			var ccx: float = d["x"] + cos(a2) * dep * 0.5
			var ccy: float = d["y"] + sin(a2) * dep * 0.5
			carves.append({"label": d["label"], "c": [ccx, ccy], "r": [dep * 0.5 + 1.0, wid * 0.5], "ang": d["ang"]})
			var tipx: float = d["x"] + cos(a2) * dep
			var tipy: float = d["y"] + sin(a2) * dep
			vincos.append({"label": d["label"], "a": [tipx, tipy],
				"b": [tipx + cos(a2) * dep * 2.0, tipy + sin(a2) * dep * 2.0], "sigma": 1.0, "depth": 0.30})
	return [P, vincos, carves]


## Cobertura analítica de elipse (AA por distância assinada aproximada). Retorna [cov, u, v, q].
static func _ellipse_cov(px: float, py: float, c: Array, rx: float, ry: float, ang_deg: float, s: float) -> Array:
	var a := deg_to_rad(ang_deg)
	var ca := cos(a)
	var sa := sin(a)
	var dx := px - float(c[0])
	var dy := py - float(c[1])
	var u := ca * dx + sa * dy
	var v := -sa * dx + ca * dy
	var q := (u / rx) * (u / rx) + (v / ry) * (v / ry)
	var f := sqrt(q)
	var g := sqrt((u / (rx * rx)) * (u / (rx * rx)) + (v / (ry * ry)) * (v / (ry * ry))) / maxf(f, 1e-6)
	var sd := (f - 1.0) / maxf(g, 1e-6) * s
	return [clampf(0.5 - sd, 0.0, 1.0), u, v, q]


static func _seg_dist(px: float, py: float, a: Array, b: Array) -> float:
	var vx: float = b[0] - a[0]
	var vy: float = b[1] - a[1]
	var L2 := vx * vx + vy * vy
	var t := clampf(((px - a[0]) * vx + (py - a[1]) * vy) / maxf(L2, 1e-9), 0.0, 1.0)
	return Vector2(px - (a[0] + t * vx), py - (a[1] + t * vy)).length()


## cam = [tx, ty, s, theta_deg]: ponto canônico p vai para P = s R(theta)(p - c) + c + t.
static func render(view: String, defects: Array, cam: Array) -> Dictionary:
	var tx: float = cam[0]
	var ty: float = cam[1]
	var s: float = cam[2]
	var th := deg_to_rad(float(cam[3]))
	var ct := cos(th)
	var st := sin(th)
	var res := apply_defects(base_body(), defects)
	var P: Array = view_transform(res[0], view)
	var vincos: Array = res[1]
	var carves: Array = res[2]
	if view == "costas":
		var vv: Array = []
		for v in vincos:
			var nv: Dictionary = v.duplicate(true)
			nv["a"] = [240.0 - v["a"][0], v["a"][1]]
			nv["b"] = [240.0 - v["b"][0], v["b"][1]]
			vv.append(nv)
		vincos = vv
		var cc2: Array = []
		for k in carves:
			var nk: Dictionary = k.duplicate(true)
			nk["c"] = [240.0 - k["c"][0], k["c"][1]]
			nk["ang"] = 180.0 - k["ang"]
			cc2.append(nk)
		carves = cc2
	var N := W * H
	# fragmentos por pixel, ordenados por z decrescente (ordem de inserção estável em empate)
	var fz := PackedFloat64Array(); fz.resize(N * MAX_FRAG)
	var fc := PackedFloat64Array(); fc.resize(N * MAX_FRAG)
	var fs := PackedFloat64Array(); fs.resize(N * MAX_FRAG)
	var fl := PackedInt32Array(); fl.resize(N * MAX_FRAG)
	var fn := PackedInt32Array(); fn.resize(N)
	var Lt := light()
	var overflow := false
	for p in P:
		var rx: float = p["r"][0]
		var ry: float = p["r"][1]
		var rz: float = p["r"][2]
		var pc: Array = p["c"]
		var lab: int = p["label"]
		# caixa da primitiva em coordenadas de imagem (raio máximo + margem de AA)
		var R := maxf(rx, ry) * s + 3.0
		var pcx: float = pc[0]
		var pcy: float = pc[1]
		var pcz: float = pc[2]
		var cxi: float = s * (ct * (pcx - CX) - st * (pcy - CY)) + CX + tx
		var cyi: float = s * (st * (pcx - CX) + ct * (pcy - CY)) + CY + ty
		var x0 := maxi(0, int(floor(cxi - R)))
		var x1 := mini(W - 1, int(ceil(cxi + R)))
		var y0 := maxi(0, int(floor(cyi - R)))
		var y1 := mini(H - 1, int(ceil(cyi + R)))
		var a := deg_to_rad(float(p["ang"]))
		var ca := cos(a)
		var sa := sin(a)
		var my_carves: Array = []
		for cv in carves:
			if cv["label"] == lab:
				my_carves.append(cv)
		var my_vincos: Array = []
		if view == "frente":  # o vinco é marcado na superfície frontal
			for vc in vincos:
				if vc["label"] == lab:
					my_vincos.append(vc)
		for j in range(y0, y1 + 1):
			for i in range(x0, x1 + 1):
				var dx := i + 0.5 - CX - tx
				var dy := j + 0.5 - CY - ty
				var px := (ct * dx + st * dy) / s + CX
				var py := (-st * dx + ct * dy) / s + CY
				var e := _ellipse_cov(px, py, pc, rx, ry, p["ang"], s)
				var cov: float = e[0]
				for cv in my_carves:
					var ce := _ellipse_cov(px, py, cv["c"], cv["r"][0], cv["r"][1], cv["ang"], s)
					cov = cov * (1.0 - float(ce[0]))
				if cov <= 0.0:
					continue
				var u: float = e[1]
				var v: float = e[2]
				var q: float = e[3]
				var w := sqrt(1.0 - minf(q, 1.0))
				var z: float = pcz + rz * w
				var nu := u / (rx * rx)
				var nv := v / (ry * ry)
				var nz := w / rz
				var nx := ca * nu - sa * nv
				var ny := sa * nu + ca * nv
				var nl := sqrt(nx * nx + ny * ny + nz * nz) + 1e-9
				var lam := maxf(0.0, (nx * Lt.x + ny * Lt.y + nz * Lt.z) / nl)
				var sh: float = p["alb"] * (0.25 + 0.75 * lam)
				for vc in my_vincos:
					var d := _seg_dist(px, py, vc["a"], vc["b"])
					sh = sh * (1.0 - vc["depth"] * exp(-d * d / (2.0 * vc["sigma"] * vc["sigma"])))
				# inserção ordenada (z decrescente; empate mantém a primeira — igual ao argsort estável)
				var idx := j * W + i
				var n := fn[idx]
				if n >= MAX_FRAG:
					overflow = true
					continue
				var base := idx * MAX_FRAG
				var pos := n
				while pos > 0 and fz[base + pos - 1] < z:
					fz[base + pos] = fz[base + pos - 1]
					fc[base + pos] = fc[base + pos - 1]
					fs[base + pos] = fs[base + pos - 1]
					fl[base + pos] = fl[base + pos - 1]
					pos -= 1
				fz[base + pos] = z
				fc[base + pos] = cov
				fs[base + pos] = sh
				fl[base + pos] = lab
				fn[idx] = n + 1
	if overflow:
		push_warning("refcompare_figure: mais de %d primitivas sobrepostas num pixel" % MAX_FRAG)
	var Y := PackedFloat64Array(); Y.resize(N)
	var A := PackedFloat64Array(); A.resize(N)
	var LB := PackedInt32Array(); LB.resize(N)
	var wl := PackedFloat64Array(); wl.resize(13)
	for idx in range(N):
		var n := fn[idx]
		if n == 0:
			continue
		var acc := 0.0
		var col := 0.0
		wl.fill(0.0)
		var base := idx * MAX_FRAG
		for r in range(n):
			var a2 := fc[base + r] * (1.0 - acc)
			col += a2 * fs[base + r]
			acc += a2
			wl[fl[base + r]] += a2
		Y[idx] = col
		A[idx] = acc
		if acc >= 0.5:
			var best := 1
			for L in range(2, 13):
				if wl[L] > wl[best]:
					best = L
			LB[idx] = best
	return {"y": Y, "a": A, "lab": LB, "w": W, "h": H}
