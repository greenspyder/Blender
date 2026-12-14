extends RefCounted
## Métricas geométricas por quadro (sem render).

const MX = preload("res://lib/mx.gd")


static func face_normals(pos: PackedVector3Array, idx: PackedInt32Array) -> PackedVector3Array:
	var nt := idx.size() / 3
	var fn := PackedVector3Array()
	fn.resize(nt)
	for t in nt:
		var a := pos[idx[t * 3]]
		var b := pos[idx[t * 3 + 1]]
		var c := pos[idx[t * 3 + 2]]
		var nn := (b - a).cross(c - a)
		var l := nn.length()
		fn[t] = nn / l if l > 1e-20 else Vector3.ZERO
	return fn


static func vertex_normals(pos: PackedVector3Array, idx: PackedInt32Array) -> PackedVector3Array:
	var vn := PackedVector3Array()
	vn.resize(pos.size())
	for t in idx.size() / 3:
		var i0 := idx[t * 3]
		var i1 := idx[t * 3 + 1]
		var i2 := idx[t * 3 + 2]
		var nn := (pos[i1] - pos[i0]).cross(pos[i2] - pos[i0])
		vn[i0] += nn
		vn[i1] += nn
		vn[i2] += nn
	for i in vn.size():
		vn[i] = vn[i].normalized() if vn[i].length_squared() > 1e-30 else Vector3.UP
	return vn


## Volume fechado (teorema da divergência).
static func volume(pos: PackedVector3Array, idx: PackedInt32Array) -> float:
	var v := 0.0
	for t in idx.size() / 3:
		var a := pos[idx[t * 3]]
		var b := pos[idx[t * 3 + 1]]
		var c := pos[idx[t * 3 + 2]]
		v += a.dot(b.cross(c))
	return v / 6.0


## Volume de região aberta: tetraedros até a linha central de REFERÊNCIA (origem comum
## para malha deformada e referência → comparação consistente).
static func region_volume(pos: PackedVector3Array, idx: PackedInt32Array, tris: PackedInt32Array, center: PackedVector3Array) -> float:
	var v := 0.0
	for t in tris:
		var i0 := idx[t * 3]
		var i1 := idx[t * 3 + 1]
		var i2 := idx[t * 3 + 2]
		var o := (center[i0] + center[i1] + center[i2]) / 3.0
		var a := pos[i0] - o
		var b := pos[i1] - o
		var c := pos[i2] - o
		v += a.dot(b.cross(c))
	return v / 6.0


## Diedro (graus) por aresta interna = ângulo entre normais das faces adjacentes.
static func dihedrals(fn: PackedVector3Array, edge_f: PackedInt32Array) -> PackedFloat32Array:
	var ne := edge_f.size() / 2
	var out := PackedFloat32Array()
	out.resize(ne)
	for e in ne:
		var d := clampf(fn[edge_f[e * 2]].dot(fn[edge_f[e * 2 + 1]]), -1.0, 1.0)
		out[e] = rad_to_deg(acos(d))
	return out


## Excesso máximo de diedro (pose − referência) nas arestas cujos 2 vértices estão em `vmask`.
static func dihedral_excess_max(dh: PackedFloat32Array, dh_ref: PackedFloat32Array, edge_v: PackedInt32Array, vmask: PackedByteArray) -> Dictionary:
	var mx := 0.0
	var mabs := 0.0
	for e in dh.size():
		if vmask[edge_v[e * 2]] == 0 or vmask[edge_v[e * 2 + 1]] == 0:
			continue
		mx = maxf(mx, dh[e] - dh_ref[e])
		mabs = maxf(mabs, dh[e])
	return {"excess": mx, "abs": mabs}


## Erro de forma por vértice = componente normal de (p − ref) (deslizamento tangencial
## não muda a forma). Janela = média no 1-anel. Retorna mean/p95/max e max da janela (m).
static func shape_error(pos: PackedVector3Array, ref: PackedVector3Array, ref_n: PackedVector3Array, ring1: Array, verts: PackedInt32Array) -> Dictionary:
	var n := pos.size()
	var e := PackedFloat32Array()
	e.resize(n)
	for i in n:
		e[i] = absf((pos[i] - ref[i]).dot(ref_n[i]))
	var vals := PackedFloat32Array()
	var wmax := 0.0
	var emax := 0.0
	for i in verts:
		vals.append(e[i])
		emax = maxf(emax, e[i])
		var r: PackedInt32Array = ring1[i]
		var acc := e[i]
		for j in r:
			acc += e[j]
		wmax = maxf(wmax, acc / float(r.size() + 1))
	return {"mean": MX.mean(vals), "p95": MX.percentile(vals, 0.95), "max": emax, "win_max": wmax}


## Torção da seção num anel: ângulo entre o vetor (vértice phi=0 − centróide do anel)
## na pose e na referência, medido em torno do eixo local do anel.
static func ring_twist_error_deg(pos: PackedVector3Array, ref: PackedVector3Array, spec: Dictionary, ring_idx: int) -> float:
	var na: int = int(spec["na"])
	var base := ring_idx * na
	var cp := Vector3.ZERO
	var cr := Vector3.ZERO
	for j in na:
		cp += pos[base + j]
		cr += ref[base + j]
	cp /= float(na)
	cr /= float(na)
	# eixo local do anel ~ normal do plano do anel (referência)
	var ax := (ref[base + na / 4] - cr).cross(ref[base] - cr).normalized()
	var vp := pos[base] - cp
	var vr := ref[base] - cr
	vp -= ax * vp.dot(ax)
	vr -= ax * vr.dot(ax)
	if vp.length() < 1e-9 or vr.length() < 1e-9:
		return 0.0
	return rad_to_deg(vp.angle_to(vr))


## Profundidade do sulco entre duas massas: distância do vértice da linha média ao
## segmento que une os dois ápices (no mesmo anel). Retorna metros.
static func valley_depth(pos: PackedVector3Array, apex_l: int, apex_r: int, mid: int) -> float:
	var a := pos[apex_l]
	var b := pos[apex_r]
	var m := pos[mid]
	var ab := b - a
	var t := clampf((m - a).dot(ab) / maxf(ab.length_squared(), 1e-12), 0.0, 1.0)
	return (a + ab * t).distance_to(m)


## Altura de uma massa: distância do ápice ao plano médio dos vértices do contorno.
static func bump_height(pos: PackedVector3Array, apex: int, rim: PackedInt32Array) -> float:
	if rim.size() < 3:
		return 0.0
	var c := Vector3.ZERO
	for i in rim:
		c += pos[i]
	c /= float(rim.size())
	# normal do plano: média de produtos vetoriais em leque
	var nn := Vector3.ZERO
	for k in rim.size():
		var p0 := pos[rim[k]] - c
		var p1 := pos[rim[(k + 1) % rim.size()]] - c
		nn += p0.cross(p1)
	if nn.length() < 1e-12:
		return 0.0
	nn = nn.normalized()
	return absf((pos[apex] - c).dot(nn))
