class_name HairSim
extends RefCounted
## Mechas como cadeias de partículas (equivalente a cadeia de ossos: segmento k = osso k).
## Modelos:
##   0 "vrm"    : spring bone ingênuo estilo VRM 0.x (stiffness/drag sem unidade, 1 passo por tick).
##   1 "spring" : mola em unidades SI (frequência f [Hz], amortecimento ζ, arrasto [1/s]) até o alvo
##                de repouso LOCAL (frame do pai), integrada em subpassos (Small Steps),
##                seguida de projeções na ordem raiz→ponta: limite de cone, comprimento (FTL),
##                colisão esfera/cápsula, guarda de rosto (franja).
## Este arquivo é espelhado linha a linha por ref_port/hairref.c — manter os dois em sincronia.

const UP := Vector3(0, 1, 0)
const EYE_MIN := Vector3(-0.065, -0.025, 0.080)
const EYE_MAX := Vector3(0.065, 0.020, 0.170)

# --- estado por partícula ---
var x := PackedVector3Array()
var v := PackedVector3Array()
var xs := PackedVector3Array()     # posição no início do subpasso
var vs := PackedVector3Array()     # velocidade no início do subpasso
var xprev := PackedVector3Array()  # posição anterior (modelo vrm)
var rest := PackedVector3Array()   # direção de repouso (espaço da cabeça) do segmento que termina na partícula
var seg_len := PackedFloat32Array()
var omega := PackedFloat32Array()  # 2πf por partícula (0 = sem mola)

# --- por mecha ---
var starts := PackedInt32Array()
var counts := PackedInt32Array()
var is_bang := PackedInt32Array()
var root_local := PackedVector3Array()
var s_model := PackedInt32Array()
var s_zeta := PackedFloat32Array()
var s_drag := PackedFloat32Array()
var s_cone_cos := PackedFloat32Array()
var s_cone_sin := PackedFloat32Array()
var s_cone_on := PackedInt32Array()
var s_asym := PackedFloat32Array()
var s_guard := PackedInt32Array()
var s_collide := PackedInt32Array()
var s_vrm_stiff := PackedFloat32Array()
var s_vrm_drag := PackedFloat32Array()
var s_vrm_gpow := PackedFloat32Array()
var s_slide := PackedInt32Array()      # v2: iterações colisão→re-comprimento (deslizar em vez de esticar)
var s_kink_on := PackedInt32Array()    # v2: limite de dobra relativo ao segmento pai
var s_kink_cos := PackedFloat32Array()
var s_kink_sin := PackedFloat32Array()
var s_damp_root := PackedInt32Array()  # v2: amortecimento relativo à raiz (não ao pai)
var s_inel := PackedInt32Array()       # v3: contato inelástico (correção de colisão não vira velocidade para fora)
var s_kis := PackedInt32Array()        # v4: limite de dobra reaplicado dentro do laço de deslize (faz a mecha "fazer ponte" em vincos)
var s_predrape := PackedInt32Array()   # v5: repouso pré-assentado no spawn
var s_alpha := PackedFloat32Array()    # v5: escala de inércia (fração do movimento rígido da cabeça herdada sem velocidade)
var prev_H := Vector3.ZERO
var prev_R := Basis.IDENTITY
var cn := PackedVector3Array()
var pc_col := PackedInt32Array()        # paridade: colisor mais fundo da partícula no último subpasso (-1 = nenhum)
var pc_depth := PackedFloat64Array()    # paridade: profundidade antes do empurrão
var legacy_inelastic := false           # true = gatilho antigo |p - p_livre| > 1e-9 (sensível à precisão; só reproduz v3–v5)
var guard_push := 0.0         # v3: deslocamento de correção de colisão/guarda no subpasso

var n_strands := 0
var substeps := 4
var grav := Vector3(0, -9.81, 0)
var r_hit := 0.01
var r_vis := 0.004
var guard_x := 0.075
var guard_y := 0.024
var guard_z := 0.06

# --- métricas do último tick ---
var m_pen := 0.0
var m_kink := 0.0
var m_free_tip := 0.0
var m_eye := 0
var m_dist := 0.0
var m_stretch := 0.0
var contact_gap := 0.013


static func layout(scale: int) -> Array:
	## Retorna lista de [elev_deg, az_deg, length_m, n_seg, bang(0/1)] — idêntica a hairref.c
	var out: Array = []
	var rows := [[15.0, 11, 75.0, 285.0], [40.0, 9, 90.0, 270.0], [65.0, 7, 105.0, 255.0]]
	for row in rows:
		var n: int = int(row[1]) * scale
		for i in n:
			var az: float = float(row[2]) + (float(row[3]) - float(row[2])) * float(i) / float(n - 1)
			var length := 0.45 if absf(az - 180.0) <= 60.0 else 0.32
			out.append([float(row[0]), az, length, 9, 0])
	var bang_az := [-40.0, -20.0, 20.0, 40.0]
	var nb := 4 * scale
	for i in nb:
		var az: float
		if scale == 1:
			az = bang_az[i]
		else:
			az = -40.0 + 80.0 * float(i) / float(nb - 1)
			if absf(az) < 10.0:
				az = 10.0 if az >= 0.0 else -10.0
		out.append([40.0, az, 0.07, 3, 1])
	return out


static func rest_dirs(el_deg: float, az_deg: float, n_seg: int, bang: int) -> PackedVector3Array:
	var el := deg_to_rad(el_deg)
	var az := deg_to_rad(az_deg)
	var t1 := Vector3(sin(az) * sin(el), -cos(el), cos(az) * sin(el))
	var D: Vector3
	if bang == 1:
		D = Vector3(signf(az_deg) * 1.0, -0.7, 0.5).normalized()
	else:
		D = Vector3(0.35 * sin(az), -1.0, 0.35 * cos(az)).normalized()
	var out := PackedVector3Array()
	for k in range(1, n_seg + 1):
		var w := minf(1.0, float(k - 1) / 2.0)
		out.append(t1.lerp(D, w).normalized())
	return out


func build(long_m: Dictionary, bang_m: Dictionary, common: Dictionary, scale: int, body: BodyRig) -> void:
	substeps = int(common["substeps"])
	grav = Vector3(0.0, -float(common["gravity"]), 0.0)
	r_hit = float(common["r_hit"])
	r_vis = float(common["r_vis"])
	guard_x = float(common["guard_x"])
	guard_y = float(common["guard_y"])
	guard_z = float(common["guard_z"])
	var lay := layout(scale)
	n_strands = lay.size()
	var R := body.R_head
	var H := body.head_center
	for s in n_strands:
		var e: Array = lay[s]
		var el: float = e[0]
		var az: float = e[1]
		var length: float = e[2]
		var nseg: int = e[3]
		var bang: int = e[4]
		var m: Dictionary = bang_m if bang == 1 else long_m
		var elr := deg_to_rad(el)
		var azr := deg_to_rad(az)
		var rl := Vector3(sin(azr) * cos(elr), sin(elr), cos(azr) * cos(elr)) * 0.115
		starts.append(x.size())
		counts.append(nseg + 1)
		is_bang.append(bang)
		root_local.append(rl)
		s_model.append(0 if String(m["model"]) == "vrm" else 1)
		s_zeta.append(float(m.get("zeta", 0.0)))
		s_drag.append(float(m.get("drag", 0.0)))
		var cone := deg_to_rad(float(m.get("cone_deg", 0.0)))
		s_cone_on.append(1 if cone > 0.0 else 0)
		s_cone_cos.append(cos(cone))
		s_cone_sin.append(sin(cone))
		s_asym.append(float(m.get("asym", 1.0)))
		s_guard.append(1 if bool(m.get("guard", false)) else 0)
		s_collide.append(1 if bool(m.get("collide", false)) else 0)
		s_vrm_stiff.append(float(m.get("vrm_stiffness", 0.0)))
		s_vrm_drag.append(float(m.get("vrm_drag", 0.0)))
		s_vrm_gpow.append(float(m.get("vrm_gravity_power", 0.0)))
		s_slide.append(int(m.get("slide_iters", 0)))
		var kk := deg_to_rad(float(m.get("kink_deg", 0.0)))
		s_kink_on.append(1 if kk > 0.0 else 0)
		s_kink_cos.append(cos(kk))
		s_kink_sin.append(sin(kk))
		s_damp_root.append(1 if String(m.get("damp_ref", "parent")) == "root" else 0)
		s_inel.append(1 if bool(m.get("inelastic", false)) else 0)
		s_kis.append(1 if bool(m.get("kink_in_slide", false)) else 0)
		s_predrape.append(1 if bool(m.get("rest_predrape", false)) else 0)
		s_alpha.append(float(m.get("inertia_alpha", 0.0)))
		var dirs := rest_dirs(el, az, nseg, bang)
		var seg := length / float(nseg)
		var fr := float(m.get("f_root", 0.0))
		var ft := float(m.get("f_tip", 0.0))
		var nspring := int(m.get("spring_segments", -1))
		var p := H + R * rl
		# partícula 0 (raiz)
		x.append(p); v.append(Vector3.ZERO); rest.append(Vector3.ZERO); seg_len.append(0.0); omega.append(0.0)
		for k in range(1, nseg + 1):
			p += R * dirs[k - 1] * seg
			x.append(p)
			v.append(Vector3.ZERO)
			rest.append(dirs[k - 1])
			seg_len.append(seg)
			var f := fr + (ft - fr) * float(k - 1) / float(maxi(1, nseg - 1))
			if nspring >= 0 and k > nspring:
				f = 0.0
			omega.append(TAU * f)
		# v5: repouso pré-assentado — re-anda a cadeia na pose inicial tirando-a dos colisores
		if s_predrape[s] == 1:
			var st0 := starts[s]
			for k in range(1, nseg + 1):
				var i := st0 + k
				var q := x[i - 1] + R * rest[i] * seg_len[i]
				for _it in 4:
					q = body.push_out(q, r_hit + 0.002)
					var dd := q - x[i - 1]
					var dl := dd.length()
					if dl > 1e-9:
						q = x[i - 1] + dd * (seg_len[i] / dl)
				rest[i] = body.R_head_inv * (q - x[i - 1]).normalized()
				x[i] = q
	prev_H = H
	prev_R = R
	xs = x.duplicate()
	vs = v.duplicate()
	xprev = x.duplicate()
	cn = PackedVector3Array()
	cn.resize(x.size())
	pc_col.resize(x.size())
	pc_col.fill(-1)
	pc_depth.resize(x.size())


static func arc_rotate(from_dir: Vector3, to_dir: Vector3, vec: Vector3) -> Vector3:
	## Rotação mínima que leva from_dir em to_dir, aplicada a vec (Rodrigues).
	var c := from_dir.dot(to_dir)
	if c > 0.9999999:
		return vec
	var axis := from_dir.cross(to_dir)
	var s := axis.length()
	if s < 1e-7:
		var pp := from_dir.cross(Vector3(1, 0, 0))
		if pp.length_squared() < 1e-8:
			pp = from_dir.cross(Vector3(0, 0, 1))
		pp = pp.normalized()
		return vec * -1.0 + pp * (2.0 * pp.dot(vec))
	axis /= s
	# Rodrigues com cos = c, sin = s
	return vec * c + axis.cross(vec) * s + axis * (axis.dot(vec) * (1.0 - c))


## Direção de repouso local do segmento que termina em i (índice k na mecha), usando posições P.
func _local_rest(P: PackedVector3Array, i: int, k: int, R: Basis) -> Vector3:
	var rw := R * rest[i]
	if k == 1:
		return rw
	var parent_rest := R * rest[i - 1]
	var pc := P[i - 1] - P[i - 2]
	var pl := pc.length()
	if pl < 1e-9:
		return rw
	return arc_rotate(parent_rest, pc / pl, rw)


func _clamp_cone(dir: Vector3, r: Vector3, cc: float, cs: float) -> Vector3:
	var c := dir.dot(r)
	if c >= cc:
		return dir
	var perp := dir - r * c
	var pl := perp.length()
	if pl < 1e-7:
		perp = r.cross(Vector3(1, 0, 0))
		if perp.length_squared() < 1e-8:
			perp = r.cross(Vector3(0, 0, 1))
		perp = perp.normalized()
	else:
		perp /= pl
	return r * cc + perp * cs


func _guard(p: Vector3, H: Vector3, R: Basis, Rinv: Basis) -> Vector3:
	var l := Rinv * (p - H)
	guard_push = 0.0
	if l.z > guard_z and absf(l.x) < guard_x and l.y < guard_y:
		guard_push = guard_y - l.y
		l.y = guard_y
		return H + R * l
	return p


func tick(t0: float, dt: float, body: BodyRig) -> void:
	var h := dt / float(substeps)
	for si in substeps:
		body.set_time(t0 + h * float(si + 1))
		_substep_spring(h, body)
		prev_H = body.head_center
		prev_R = body.R_head
	_step_vrm(dt, body)


func _substep_spring(h: float, body: BodyRig) -> void:
	var R := body.R_head
	var Rinv := body.R_head_inv
	var H := body.head_center
	var up := R * UP
	for s in n_strands:
		if s_model[s] != 1:
			continue
		var st := starts[s]
		var n := counts[s]
		for k in n:
			xs[st + k] = x[st + k]
			vs[st + k] = v[st + k]
		var alpha := s_alpha[s]
		if alpha > 0.0:
			# v5: escala de inércia — leva a fração alfa do movimento rígido da cabeça, sem virar velocidade
			var dR := R * prev_R.transposed()
			for k in range(1, n):
				var c := H + dR * (xs[st + k] - prev_H)
				xs[st + k] = xs[st + k] + (c - xs[st + k]) * alpha
		var root_new := H + R * root_local[s]
		v[st] = (root_new - xs[st]) / h
		x[st] = root_new
		var zeta := s_zeta[s]
		var drag := s_drag[s]
		var asym := s_asym[s]
		# 1) integração (forças em unidades SI) usando o estado do início do subpasso
		for k in range(1, n):
			var i := st + k
			var d := _local_rest(xs, i, k, R)
			var target := xs[i - 1] + d * seg_len[i]
			var e := target - xs[i]
			var w := omega[i]
			var a := grav
			if w > 0.0:
				var eu := e.dot(up)
				if asym > 1.0 and eu > 0.0:
					e += up * (eu * (asym - 1.0))
				a += e * (w * w)
			var vpar: Vector3 = v[st] * (1.0 - alpha) if (k == 1 or s_damp_root[s] == 1) else vs[i - 1]
			a -= (vs[i] - vpar) * (2.0 * zeta * w + drag)
			var vi := vs[i] + a * h
			x[i] = xs[i] + vi * h
		# 2) projeções raiz→ponta: cone, comprimento, colisão, guarda
		for k in range(1, n):
			var i := st + k
			var dc := x[i] - x[i - 1]
			var L := dc.length()
			var r := _local_rest(x, i, k, R)
			var dir: Vector3 = dc / L if L > 1e-9 else r
			if s_cone_on[s] == 1:
				dir = _clamp_cone(dir, r, s_cone_cos[s], s_cone_sin[s])
			var pd: Vector3 = (x[i - 1] - x[i - 2]).normalized() if k >= 2 else r
			if s_kink_on[s] == 1 and k >= 2:
				dir = _clamp_cone(dir, pd, s_kink_cos[s], s_kink_sin[s])
			var p := x[i - 1] + dir * seg_len[i]
			var p_free := p
			var cacc := Vector3.ZERO  # soma de normal×profundidade dos empurrões reais (colisão/guarda)
			pc_col[i] = -1
			pc_depth[i] = 0.0
			if s_collide[s] == 1:
				for _it in s_slide[s]:
					p = body.push_out(p, r_hit)
					if body.last_col >= 0:
						cacc += body.last_n * body.last_depth
						if body.last_depth > pc_depth[i]:
							pc_col[i] = body.last_col
							pc_depth[i] = body.last_depth
					var dd := p - x[i - 1]
					var dl := dd.length()
					if dl > 1e-9:
						var d2 := dd / dl
						if s_kis[s] == 1 and s_kink_on[s] == 1 and k >= 2:
							d2 = _clamp_cone(d2, pd, s_kink_cos[s], s_kink_sin[s])
						p = x[i - 1] + d2 * seg_len[i]
				p = body.push_out(p, r_hit)
				if body.last_col >= 0:
					cacc += body.last_n * body.last_depth
					if body.last_depth > pc_depth[i]:
						pc_col[i] = body.last_col
						pc_depth[i] = body.last_depth
			if s_guard[s] == 1:
				p = _guard(p, H, R, Rinv)
				if guard_push > 0.0:
					cacc += up * guard_push
			cn[i] = (p - p_free) if legacy_inelastic else cacc
			x[i] = p
		# 3) velocidade PBD (v3: contato inelástico remove a componente "para fora" injetada pela correção)
		for k in range(1, n):
			var i := st + k
			var vel := (x[i] - xs[i]) / h
			if s_inel[s] == 1:
				var cl := cn[i].length()
				if (cl > 1e-9) if legacy_inelastic else (cl > 0.0):
					var nn := cn[i] / cl
					var vn := vel.dot(nn)
					if vn > 0.0:
						vel -= nn * vn
			v[i] = vel


func _step_vrm(dt: float, body: BodyRig) -> void:
	var R := body.R_head
	var H := body.head_center
	var gdir := Vector3(0, -1, 0)
	for s in n_strands:
		if s_model[s] != 0:
			continue
		var st := starts[s]
		var n := counts[s]
		x[st] = H + R * root_local[s]
		var stiff := s_vrm_stiff[s]
		var dr := s_vrm_drag[s]
		var gp := s_vrm_gpow[s]
		for k in range(1, n):
			var i := st + k
			var d := _local_rest(x, i, k, R)
			var inertia := (x[i] - xprev[i]) * (1.0 - dr)
			var nxt := x[i] + inertia + d * (stiff * dt) + gdir * (gp * dt)
			var dd := nxt - x[i - 1]
			var dl := dd.length()
			if dl > 1e-9:
				nxt = x[i - 1] + dd * (seg_len[i] / dl)
			if s_collide[s] == 1:
				nxt = body.push_out(nxt, r_hit)
			xprev[i] = x[i]
			x[i] = nxt


func _in_eye(l: Vector3) -> bool:
	return l.x > EYE_MIN.x and l.x < EYE_MAX.x and l.y > EYE_MIN.y and l.y < EYE_MAX.y and l.z > EYE_MIN.z and l.z < EYE_MAX.z


## Calcula métricas primitivas do estado atual. Retorna as pontas no espaço da cabeça.
func compute_metrics(body: BodyRig) -> PackedVector3Array:
	var R := body.R_head
	var Rinv := body.R_head_inv
	var H := body.head_center
	m_pen = 0.0
	m_kink = 0.0
	m_free_tip = 0.0
	m_eye = 0
	m_dist = 0.0
	m_stretch = 0.0
	var tips := PackedVector3Array()
	var down := Vector3(0, -1, 0)
	for s in n_strands:
		var st := starts[s]
		var n := counts[s]
		for k in range(1, n):
			var i := st + k
			var p := x[i]
			if is_nan(p.x) or is_nan(p.y) or is_nan(p.z):
				m_dist = 1e9
				continue
			var dist := (p - H).length()
			if dist > m_dist:
				m_dist = dist
			var mid := (p + x[i - 1]) * 0.5
			var pen := body.penetration(p, r_vis)
			if k >= 2:
				pen = maxf(pen, body.penetration(mid, r_vis))
			if pen > m_pen:
				m_pen = pen
			var seg := p - x[i - 1]
			var sl := seg.length()
			var st_pct := absf(sl / seg_len[i] - 1.0) * 100.0
			if st_pct > m_stretch:
				m_stretch = st_pct
			if k >= 2:
				var prev := x[i - 1] - x[i - 2]
				var pl := prev.length()
				if sl > 1e-9 and pl > 1e-9:
					var ang := rad_to_deg(acos(clampf(seg.dot(prev) / (sl * pl), -1.0, 1.0)))
					if ang > m_kink:
						m_kink = ang
			if _in_eye(Rinv * (p - H)):
				m_eye += 1
			if _in_eye(Rinv * (mid - H)):
				m_eye += 1
		var last := st + n - 1
		if is_bang[s] == 0:
			var a := x[last]
			var b := x[last - 1]
			if body.min_gap(a) > contact_gap and body.min_gap(b) > contact_gap:
				var sd := a - b
				var sdl := sd.length()
				if sdl > 1e-9:
					var ft := rad_to_deg(acos(clampf(sd.dot(down) / sdl, -1.0, 1.0)))
					if ft > m_free_tip:
						m_free_tip = ft
		tips.append(Rinv * (x[last] - H))
	return tips
