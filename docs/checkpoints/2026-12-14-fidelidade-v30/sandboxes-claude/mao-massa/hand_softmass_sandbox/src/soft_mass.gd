class_name SoftMass
extends RefCounted
## Massa macia de superfície fechada (esfera ou cápsula), resolvida com XPBD em subpassos.
##  - Elasticidade/jiggle: mola amortecida para metas de shape matching (Müller 2005), parametrizada
##    por frequência e razão de amortecimento (Catto, GDC 2011) em vez de "stiffness" de PBD.
##  - Membrana: restrições de distância XPBD com amortecimento (Macklin 2016) -> espalha a
##    indentação (sem cratera).
##  - Volume global de malha fechada (balão PBD, Müller 2007) -> massa "abre caminho" e forma bojo.
##  - Contato mão x triângulo (não só vértice) com atrito posicional (Macklin 2014).

# --- topologia ---
var n: int = 0
var tris := PackedInt32Array()
var ntris: int = 0
var edges := PackedInt32Array()
var edge_rest := PackedFloat32Array()
var vt_off := PackedInt32Array()   # CSR vértice -> triângulos
var vt_idx := PackedInt32Array()
var nb_off := PackedInt32Array()   # CSR vértice -> vizinhos (1-anel)
var nb_idx := PackedInt32Array()

# --- estado ---
var x := PackedVector3Array()
var x_prev := PackedVector3Array()
var v := PackedVector3Array()
var q := PackedVector3Array()            # repouso relativo ao centro de massa de repouso
var rest_normal := PackedVector3Array()  # normal de repouso (local)
var m_p: float = 0.0
var w_p: float = 0.0
var total_mass: float = 0.0
var rest_volume: float = 0.0
var bound_radius: float = 0.0
var shape_name: String = ""
var size_label: String = ""

# --- parâmetros ---
var jiggle_hz: float = 7.0
var zeta: float = 0.15
var edge_stiffness: float = 20.0   # N/m
var edge_damping: float = 0.2      # N s/m
var volume_compliance: float = 0.0
var ground_mu_s: float = 0.6
var ground_mu_k: float = 0.5

# --- shape matching ---
var rot := Quaternion.IDENTITY
var rot_basis := Basis.IDENTITY
var com := Vector3.ZERO
var com_vel := Vector3.ZERO

# --- diagnóstico ---
var last_volume: float = 0.0
var contact_digit := PackedInt32Array()

# retorno de _closest_tri (evita alocação)
var _cp := Vector3.ZERO
var _cb := Vector3.ZERO

# ---------------------------------------------------------------- construção

static func sphere_profile(radius: float, rings: int) -> PackedVector2Array:
	var prof := PackedVector2Array()
	for k in range(rings + 1):
		var th := PI * float(k) / float(rings)
		prof.append(Vector2(radius * cos(th), radius * sin(th)))
	return prof

static func capsule_profile(radius: float, half_h: float, rings: int, cyl_rings: int) -> PackedVector2Array:
	var prof := PackedVector2Array()
	var hr: int = maxi(2, rings / 2)
	for k in range(hr + 1):
		var th := 0.5 * PI * float(k) / float(hr)
		prof.append(Vector2(half_h + radius * cos(th), radius * sin(th)))
	for c in range(1, cyl_rings + 1):
		var t := float(c) / float(cyl_rings + 1)
		prof.append(Vector2(half_h - 2.0 * half_h * t, radius))
	for k in range(hr + 1):
		var th := 0.5 * PI + 0.5 * PI * float(k) / float(hr)
		prof.append(Vector2(-half_h + radius * cos(th), radius * sin(th)))
	return prof

## prof: (y, rho) do polo superior ao inferior. axis_basis gira o eixo Y local.
func build(prof: PackedVector2Array, segs: int, axis_basis: Basis, center: Vector3, mass_kg: float) -> void:
	var verts := PackedVector3Array()
	var ring_start := PackedInt32Array()
	var ring_is_pole := PackedByteArray()
	for pi in range(prof.size()):
		var p := prof[pi]
		ring_start.append(verts.size())
		if p.y < 1e-6:
			ring_is_pole.append(1)
			verts.append(Vector3(0.0, p.x, 0.0))
		else:
			ring_is_pole.append(0)
			for s in range(segs):
				var ph := TAU * float(s) / float(segs)
				verts.append(Vector3(p.y * cos(ph), p.x, p.y * sin(ph)))
	tris = PackedInt32Array()
	for pi in range(prof.size() - 1):
		var a0 := ring_start[pi]
		var b0 := ring_start[pi + 1]
		var ap := ring_is_pole[pi] == 1
		var bp := ring_is_pole[pi + 1] == 1
		for s in range(segs):
			var s1 := (s + 1) % segs
			if ap and bp:
				continue
			elif ap:
				_tri3(a0, b0 + s, b0 + s1)
			elif bp:
				_tri3(a0 + s, b0, a0 + s1)
			else:
				_tri3(a0 + s, b0 + s, b0 + s1)
				_tri3(a0 + s, b0 + s1, a0 + s1)
	ntris = tris.size() / 3
	n = verts.size()
	for i in range(n):
		verts[i] = axis_basis * verts[i]
	# orientação para fora
	if _signed_volume(verts) < 0.0:
		for t in range(ntris):
			var tmp := tris[3 * t + 1]
			tris[3 * t + 1] = tris[3 * t + 2]
			tris[3 * t + 2] = tmp
	var c := Vector3.ZERO
	for i in range(n):
		c += verts[i]
	c /= float(n)
	q.resize(n)
	x.resize(n)
	x_prev.resize(n)
	v.resize(n)
	bound_radius = 0.0
	for i in range(n):
		q[i] = verts[i] - c
		x[i] = center + q[i]
		x_prev[i] = x[i]
		v[i] = Vector3.ZERO
		bound_radius = maxf(bound_radius, q[i].length())
	total_mass = mass_kg
	m_p = mass_kg / float(n)
	w_p = 1.0 / m_p
	rest_volume = _signed_volume(q)
	last_volume = rest_volume
	_build_adjacency()
	rest_normal = _vertex_normals(q)
	com = center
	rot = Quaternion.IDENTITY
	rot_basis = Basis.IDENTITY

func _tri3(a: int, b: int, c: int) -> void:
	tris.append(a)
	tris.append(b)
	tris.append(c)

func _signed_volume(pts: PackedVector3Array) -> float:
	var vol := 0.0
	for t in range(ntris):
		var a := pts[tris[3 * t]]
		var b := pts[tris[3 * t + 1]]
		var cc := pts[tris[3 * t + 2]]
		vol += a.dot(b.cross(cc))
	return vol / 6.0

func _build_adjacency() -> void:
	var seen := {}
	edges = PackedInt32Array()
	edge_rest = PackedFloat32Array()
	var deg := PackedInt32Array()
	deg.resize(n)
	deg.fill(0)
	var tcount := PackedInt32Array()
	tcount.resize(n)
	tcount.fill(0)
	for t in range(ntris):
		for k in range(3):
			var i := tris[3 * t + k]
			var j := tris[3 * t + (k + 1) % 3]
			tcount[i] += 1
			var a := mini(i, j)
			var b := maxi(i, j)
			var key := a * 1000003 + b
			if not seen.has(key):
				seen[key] = true
				edges.append(a)
				edges.append(b)
				edge_rest.append((q[a] - q[b]).length())
				deg[a] += 1
				deg[b] += 1
	# CSR vértice -> triângulos
	vt_off.resize(n + 1)
	vt_off[0] = 0
	for i in range(n):
		vt_off[i + 1] = vt_off[i] + tcount[i]
	vt_idx.resize(vt_off[n])
	var fill := PackedInt32Array()
	fill.resize(n)
	fill.fill(0)
	for t in range(ntris):
		for k in range(3):
			var i := tris[3 * t + k]
			vt_idx[vt_off[i] + fill[i]] = t
			fill[i] += 1
	# CSR vizinhos
	nb_off.resize(n + 1)
	nb_off[0] = 0
	for i in range(n):
		nb_off[i + 1] = nb_off[i] + deg[i]
	nb_idx.resize(nb_off[n])
	fill.fill(0)
	for e in range(edges.size() / 2):
		var a := edges[2 * e]
		var b := edges[2 * e + 1]
		nb_idx[nb_off[a] + fill[a]] = b
		fill[a] += 1
		nb_idx[nb_off[b] + fill[b]] = a
		fill[b] += 1

func _vertex_normals(pts: PackedVector3Array) -> PackedVector3Array:
	var nrm := PackedVector3Array()
	nrm.resize(n)
	nrm.fill(Vector3.ZERO)
	for t in range(ntris):
		var i0 := tris[3 * t]
		var i1 := tris[3 * t + 1]
		var i2 := tris[3 * t + 2]
		var fn := (pts[i1] - pts[i0]).cross(pts[i2] - pts[i0])
		nrm[i0] += fn
		nrm[i1] += fn
		nrm[i2] += fn
	for i in range(n):
		nrm[i] = nrm[i].normalized()
	return nrm

func current_normals() -> PackedVector3Array:
	return _vertex_normals(x)

# ---------------------------------------------------------------- solver

## Uma vez por frame: rotação ótima (extração robusta de rotação, Müller et al. 2016, com warm start).
func update_shape_match() -> void:
	var c := Vector3.ZERO
	for i in range(n):
		c += x[i]
	c /= float(n)
	var ax := Vector3.ZERO
	var ay := Vector3.ZERO
	var az := Vector3.ZERO
	for i in range(n):
		var p := x[i] - c
		var qi := q[i]
		ax += p * qi.x
		ay += p * qi.y
		az += p * qi.z
	var r := rot
	for _it in range(8):
		var b := Basis(r)
		var omega := b.x.cross(ax) + b.y.cross(ay) + b.z.cross(az)
		var den := absf(b.x.dot(ax) + b.y.dot(ay) + b.z.dot(az)) + 1e-9
		omega /= den
		var w := omega.length()
		if w < 1e-9:
			break
		r = (Quaternion(omega / w, w) * r).normalized()
	rot = r
	rot_basis = Basis(r)

func _update_com() -> void:
	var c := Vector3.ZERO
	var cv := Vector3.ZERO
	for i in range(n):
		c += x[i]
		cv += v[i]
	com = c / float(n)
	com_vel = cv / float(n)

## Integra: gravidade + mola amortecida para a meta (implícito no amortecimento).
func predict(h: float, gravity: Vector3) -> void:
	_update_com()
	var om := TAU * jiggle_hz
	var om2 := om * om
	var cdamp := 2.0 * zeta * om * h
	var inv := 1.0 / (1.0 + cdamp)
	for i in range(n):
		var g := com + rot_basis * q[i]
		var vi := (v[i] + h * (gravity - om2 * (x[i] - g)) + cdamp * com_vel) * inv
		v[i] = vi
		x_prev[i] = x[i]
		x[i] = x[i] + vi * h

func solve_edges(h: float) -> void:
	var alpha := 1.0 / maxf(edge_stiffness, 1e-6)
	var at := alpha / (h * h)
	var gamma := alpha * edge_damping / h
	var ne := edges.size() / 2
	for e in range(ne):
		var i := edges[2 * e]
		var j := edges[2 * e + 1]
		var d := x[j] - x[i]
		var l := d.length()
		if l < 1e-9:
			continue
		var nn := d / l
		var cval := l - edge_rest[e]
		var vrel := nn.dot((x[j] - x_prev[j]) - (x[i] - x_prev[i]))
		var dl := (-cval - gamma * vrel) / ((1.0 + gamma) * 2.0 * w_p + at)
		var corr := nn * (w_p * dl)
		x[i] -= corr
		x[j] += corr

func solve_volume(h: float) -> void:
	var grad := PackedVector3Array()
	grad.resize(n)
	grad.fill(Vector3.ZERO)
	var vol := 0.0
	for t in range(ntris):
		var ia := tris[3 * t]
		var ib := tris[3 * t + 1]
		var ic := tris[3 * t + 2]
		var a := x[ia]
		var b := x[ib]
		var c := x[ic]
		vol += a.dot(b.cross(c))
		grad[ia] += b.cross(c)
		grad[ib] += c.cross(a)
		grad[ic] += a.cross(b)
	vol /= 6.0
	last_volume = vol
	var cval := vol - rest_volume
	var den := volume_compliance / (h * h)
	for i in range(n):
		den += w_p * grad[i].length_squared() / 36.0
	if den < 1e-18:
		return
	var dl := -cval / den
	for i in range(n):
		x[i] += grad[i] * (w_p * dl / 6.0)

func solve_ground(_h: float) -> void:
	for i in range(n):
		var p := x[i]
		if p.y < 0.0:
			var pen := -p.y
			p.y = 0.0
			var pp := x_prev[i]
			var tx := p.x - pp.x
			var tz := p.z - pp.z
			var tl := sqrt(tx * tx + tz * tz)
			if tl > 1e-12:
				var k := 1.0
				if tl >= ground_mu_s * pen:
					k = minf(ground_mu_k * pen / tl, 1.0)
				p.x -= tx * k
				p.z -= tz * k
			x[i] = p

func end_substep(h: float) -> void:
	var inv := 1.0 / h
	for i in range(n):
		v[i] = (x[i] - x_prev[i]) * inv

# ---------------------------------------------------------------- contato com a mão

static func closest_t_on_segment(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab := b - a
	var l2 := ab.length_squared()
	if l2 < 1e-18:
		return 0.0
	return clampf((p - a).dot(ab) / l2, 0.0, 1.0)

## Ponto mais próximo em triângulo (Ericson, Real-Time Collision Detection §5.1.5).
func _closest_tri(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> void:
	var ab := b - a
	var ac := c - a
	var ap := p - a
	var d1 := ab.dot(ap)
	var d2 := ac.dot(ap)
	if d1 <= 0.0 and d2 <= 0.0:
		_cp = a; _cb = Vector3(1, 0, 0); return
	var bp := p - b
	var d3 := ab.dot(bp)
	var d4 := ac.dot(bp)
	if d3 >= 0.0 and d4 <= d3:
		_cp = b; _cb = Vector3(0, 1, 0); return
	var vc := d1 * d4 - d3 * d2
	if vc <= 0.0 and d1 >= 0.0 and d3 <= 0.0:
		var vv := d1 / (d1 - d3)
		_cp = a + ab * vv; _cb = Vector3(1.0 - vv, vv, 0.0); return
	var cpv := p - c
	var d5 := ab.dot(cpv)
	var d6 := ac.dot(cpv)
	if d6 >= 0.0 and d5 <= d6:
		_cp = c; _cb = Vector3(0, 0, 1); return
	var vb := d5 * d2 - d1 * d6
	if vb <= 0.0 and d2 >= 0.0 and d6 <= 0.0:
		var ww := d2 / (d2 - d6)
		_cp = a + ac * ww; _cb = Vector3(1.0 - ww, 0.0, ww); return
	var va := d3 * d6 - d5 * d4
	if va <= 0.0 and (d4 - d3) >= 0.0 and (d5 - d6) >= 0.0:
		var w2 := (d4 - d3) / ((d4 - d3) + (d5 - d6))
		_cp = b + (c - b) * w2; _cb = Vector3(0.0, 1.0 - w2, w2); return
	var den := 1.0 / (va + vb + vc)
	var v2 := vb * den
	var w3 := vc * den
	_cp = a + ab * v2 + ac * w3
	_cb = Vector3(1.0 - v2 - w3, v2, w3)

func _face_region() -> bool:
	return _cb.x > 1e-4 and _cb.y > 1e-4 and _cb.z > 1e-4

## Par mais próximo segmento x triângulo por projeção alternada (convexos).
## Retorna t no segmento; _cp/_cb ficam com o ponto/baricêntricas no triângulo.
func _seg_tri_closest(a: Vector3, b: Vector3, p0: Vector3, p1: Vector3, p2: Vector3, iters: int) -> float:
	var t := closest_t_on_segment((p0 + p1 + p2) / 3.0, a, b)
	for _k in range(iters):
		_closest_tri(a.lerp(b, t), p0, p1, p2)
		t = closest_t_on_segment(_cp, a, b)
	_closest_tri(a.lerp(b, t), p0, p1, p2)
	return t

## Seleção de candidatos por frame (CSR por cápsula). margin em metros.
func gather_candidates(hand: ProcHand, margin: float) -> void:
	var nc := hand.cap_r.size()
	var off := PackedInt32Array()
	off.resize(nc + 1)
	var idx := PackedInt32Array()
	var stamp := PackedInt32Array()
	stamp.resize(ntris)
	stamp.fill(-1)
	off[0] = 0
	for c in range(nc):
		var a := hand.cap_a[c]
		var b := hand.cap_b[c]
		var r := hand.cap_r[c]
		var reach := r + margin
		var tc := closest_t_on_segment(com, a, b)
		if (a.lerp(b, tc) - com).length() <= reach + bound_radius * 1.6:
			for i in range(n):
				var p := x[i]
				var t := closest_t_on_segment(p, a, b)
				if (a.lerp(b, t) - p).length_squared() <= reach * reach:
					for k in range(vt_off[i], vt_off[i + 1]):
						var tri := vt_idx[k]
						if stamp[tri] != c:
							stamp[tri] = c
							idx.append(tri)
		off[c + 1] = idx.size()
	hand.cand_off = off
	hand.cand_idx = idx

## Colisão cápsula x triângulo com resposta baricêntrica (alvo cinemático) + atrito posicional.
func collide_hand(hand: ProcHand, h: float, mu_s: float, mu_k: float) -> void:
	var nc := hand.cap_r.size()
	var cforce := PackedFloat32Array()
	cforce.resize(nc)
	cforce.fill(0.0)
	var cgap := PackedFloat32Array()
	cgap.resize(nc)
	cgap.fill(1e9)
	var off := hand.cand_off
	var idx := hand.cand_idx
	var inv_h2 := 1.0 / (h * h)
	for c in range(nc):
		if off[c] == off[c + 1]:
			continue
		var a := hand.cap_a[c]
		var b := hand.cap_b[c]
		var a0 := hand.cap_a_prev[c]
		var b0 := hand.cap_b_prev[c]
		var r := hand.cap_r[c]
		var fsum := 0.0
		var gmin := 1e9
		for k in range(off[c], off[c + 1]):
			var tri := idx[k]
			var i0 := tris[3 * tri]
			var i1 := tris[3 * tri + 1]
			var i2 := tris[3 * tri + 2]
			var p0 := x[i0]
			var p1 := x[i1]
			var p2 := x[i2]
			var t := _seg_tri_closest(a, b, p0, p1, p2, 2)
			var s := a.lerp(b, t)
			var d := _cp - s
			var dist := d.length()
			var fn := (p1 - p0).cross(p2 - p0)
			var fl := fn.length()
			if fl < 1e-14:
				continue
			fn /= fl
			var behind := (s - _cp).dot(fn) < 0.0
			var pen := 0.0
			var nn := Vector3.ZERO
			if behind:
				# só conta como "dentro" se o ponto cai no interior da face e está raso;
				# atrás de aresta/vértice de face virada para longe = vizinho resolve (evita empurrão falso)
				if not _face_region() or dist >= r:
					continue
				pen = r + dist
				nn = -fn
			else:
				gmin = minf(gmin, dist - r)
				if dist >= r:
					continue
				pen = r - dist
				nn = d / dist if dist > 1e-9 else fn
			var bw := _cb
			var bsq := bw.x * bw.x + bw.y * bw.y + bw.z * bw.z
			var kk := pen / bsq
			x[i0] += nn * (kk * bw.x)
			x[i1] += nn * (kk * bw.y)
			x[i2] += nn * (kk * bw.z)
			fsum += m_p * pen / bsq * inv_h2
			# atrito (Macklin 2014): remove deslocamento tangencial relativo
			var s_prev := a0.lerp(b0, t)
			var dp := (x[i0] - x_prev[i0]) * bw.x + (x[i1] - x_prev[i1]) * bw.y + (x[i2] - x_prev[i2]) * bw.z
			var rel := dp - (s - s_prev)
			var tang := rel - nn * nn.dot(rel)
			var tl := tang.length()
			if tl > 1e-12:
				var corr := -tang
				if tl >= mu_s * pen:
					corr = -tang * minf(mu_k * pen / tl, 1.0)
				var kc := 1.0 / bsq
				x[i0] += corr * (kc * bw.x)
				x[i1] += corr * (kc * bw.y)
				x[i2] += corr * (kc * bw.z)
			gmin = minf(gmin, -pen)
		cforce[c] = fsum
		cgap[c] = gmin
	hand.cap_force = cforce
	hand.cap_gap = cgap

## Medição (sem resposta): penetração máxima em mm; preenche contact_digit (membro):
## contact_digit[i] = dígito (0..4), 5 = palma, -1 = sem contato.
func measure_contacts(hand: ProcHand, contact_eps: float) -> float:
	if contact_digit.size() != n:
		contact_digit.resize(n)
	contact_digit.fill(-1)
	var max_pen := 0.0
	var nc := hand.cap_r.size()
	var off := hand.cand_off
	var idx := hand.cand_idx
	for c in range(nc):
		var a := hand.cap_a[c]
		var b := hand.cap_b[c]
		var r := hand.cap_r[c]
		var dg := hand.cap_digit[c]
		var tag := 5 if dg < 0 else dg
		for k in range(off[c], off[c + 1]):
			var tri := idx[k]
			var i0 := tris[3 * tri]
			var i1 := tris[3 * tri + 1]
			var i2 := tris[3 * tri + 2]
			var p0 := x[i0]
			var p1 := x[i1]
			var p2 := x[i2]
			var t := _seg_tri_closest(a, b, p0, p1, p2, 4)
			var s := a.lerp(b, t)
			var dist := (_cp - s).length()
			var fn := (p1 - p0).cross(p2 - p0)
			var behind := (s - _cp).dot(fn) < 0.0
			if behind and (not _face_region() or dist >= r):
				continue
			var pen := (r + dist) if behind else (r - dist)
			max_pen = maxf(max_pen, pen)
			if pen > -contact_eps:
				contact_digit[i0] = tag
				contact_digit[i1] = tag
				contact_digit[i2] = tag
	return max_pen * 1000.0

# ---------------------------------------------------------------- métricas auxiliares

func goal(i: int) -> Vector3:
	return com + rot_basis * q[i]

## Indentação (m): positivo = empurrado para dentro em relação à meta.
func indentation(i: int) -> float:
	return (goal(i) - x[i]).dot(rot_basis * rest_normal[i])

func edge_strain_stats(hi: float) -> Vector2:
	var mx := 0.0
	var cnt := 0
	var ne := edges.size() / 2
	for e in range(ne):
		var s := (x[edges[2 * e + 1]] - x[edges[2 * e]]).length() / edge_rest[e] - 1.0
		mx = maxf(mx, s)
		if s > hi:
			cnt += 1
	return Vector2(mx, float(cnt) / float(maxi(ne, 1)))

func vertical_extent() -> float:
	var lo := 1e9
	var hi := -1e9
	for i in range(n):
		lo = minf(lo, x[i].y)
		hi = maxf(hi, x[i].y)
	return hi - lo

func top_y() -> float:
	var hi := -1e9
	for i in range(n):
		hi = maxf(hi, x[i].y)
	return hi

## Arrays para malha de render (custo medido no headless; upload só na demo).
func build_mesh_arrays() -> Array:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = x.duplicate()
	arr[Mesh.ARRAY_NORMAL] = current_normals()
	arr[Mesh.ARRAY_INDEX] = tris
	return arr
