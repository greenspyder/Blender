## Cenário de contato (porte 1:1 de tools/mirror/contact_sim.py :: run()).
## Duas massas elipsoidais lado a lado + objeto cilíndrico (cápsula vertical) entrando na costura.
## Caminho CPU (referência medida). O shader contact_parting.gdshader implementa o mesmo campo na GPU.
extends RefCounted

const SoftMath = preload("res://scripts/soft_math.gd")

const DT: float = 1.0 / 60.0
const P := {
	"radii": Vector3(0.16, 0.17, 0.15), "cx": 0.162, "g_min": 0.002,
	"rod_h": 0.25, "rod_z0": 0.30, "rod_zmin": 0.0, "margin": 0.10, "k_rel": 0.5, "Le_rel": 2.0,
	"release_omega": 30.0,
	"jig_freq": 2.5, "jig_zeta": 0.12, "jig_couple": 0.3, "jig_sigma": 1.0, "jig_clamp_rel": 0.25,
	"root_ax": 0.015, "root_fx": 0.9, "root_ay": 0.025, "root_fy": 1.8,
	"seam_facing_min": -0.25, "rim_lo": -0.7, "rim_hi": 0.2, "bulge_cap_rel": 0.5,
	# rodada 2
	"act_rel": 0.5, "lim_knee": 0.6, "lim_k_mult": 8.0, "mask_lo": 0.0, "mask_hi": 0.5,
}
const IMPULSES: Array = [[10.0, 0.6], [30.0, 0.6], [52.0, 0.6]]
const SPEEDS: Array = [[0.1, 2], [0.5, 4], [2.0, 6]]

var method: String
## método base sem sufixo de alcance: "R2A_Le1.50" -> "R2A" (Le_rel = 1.50)
var base: String
var D: float
var r: float
var w: float
var k: float
var Le: float
var R0: float
var regions: Array = []
var n_frames: int
var sched_z := PackedFloat64Array()
var sched_phase: PackedStringArray = PackedStringArray()
var sched_speed := PackedFloat64Array()
var sched_cycle := PackedInt32Array()
var frame: int = 0
var c_state: float = 0.0
var c_vel: float = 0.0
var clamp_hits: int = 0
var canal: SoftMath.Canal
var rod_a: Vector3
var rod_b: Vector3
var last_amp: Array = [0.0, 0.0]
var last_root: Vector3 = Vector3.ZERO
## false = só estado (jiggle, canal, amplitude do bojo); deformação por vértice fica no shader
var cpu_vertices: bool = true
## parâmetros sobrescrevíveis (variantes pós-hoc rotuladas)
var params: Dictionary = {}


func _init(method_: String, D_: float, level: int = 3, duration: float = 60.0, overrides: Dictionary = {}) -> void:
	params = P.duplicate()
	for key in overrides:
		params[key] = overrides[key]
	method = method_
	base = method_
	if method_.contains("_Le"):
		var parts: PackedStringArray = method_.split("_Le")
		base = parts[0]
		params["Le_rel"] = float(parts[1])
	D = D_
	r = D / 2.0
	w = r * (1.0 + params["margin"])
	k = params["k_rel"] * w
	Le = params["Le_rel"] * w
	var radii: Vector3 = params["radii"]
	R0 = radii.x
	for side in [-1.0, 1.0]:
		var c := Vector3(side * params["cx"], 0.0, 0.0)
		var e: Dictionary = SoftMath.ellipsoid(level, radii, c)
		var Pr: PackedVector3Array = e["p"]
		var Nr: PackedVector3Array = e["n"]
		var F: Array = e["f"]
		var u_nb := Vector3(-side, 0.0, 0.0)
		var AV: PackedVector3Array = SoftMath.vertex_area_vectors(Pr, F)
		var cand := PackedInt32Array()
		var beta := PackedFloat32Array()
		beta.resize(Pr.size())
		var den0: float = 0.0
		for i in range(Pr.size()):
			var facing: float = Nr[i].dot(u_nb)
			if facing > params["seam_facing_min"]:
				cand.append(i)
			var x: float = clampf((facing - params["rim_lo"]) / (params["rim_hi"] - params["rim_lo"]), 0.0, 1.0)
			beta[i] = 16.0 * x * x * (1.0 - x) * (1.0 - x)
			den0 += beta[i] * Nr[i].dot(AV[i])
		# rodada 2: peso do bojo com máscara direcional (avanço -z) e coeficientes da cúbica de volume, em repouso
		var bmask := PackedFloat32Array()
		bmask.resize(Pr.size())
		for i in range(Pr.size()):
			bmask[i] = beta[i] * (1.0 - SoftMath.sstep(params["mask_lo"], params["mask_hi"], Nr[i].dot(Vector3(0, 0, -1))))
		var cub: Vector3 = bulge_cubic(Pr, Nr, F, bmask)
		regions.append({
			"cub": cub, "act": 1.0,
			"c": c, "Pr": Pr, "Nr": Nr, "F": F, "AV": AV, "V0": SoftMath.mesh_volume(Pr, F), "u_nb": u_nb,
			"beta": beta, "den0": den0, "cand": cand, "edges": SoftMath.unique_edges(F),
			"o": Vector3.ZERO, "ov": Vector3.ZERO, "S": Vector3.ONE,
			"Pa": PackedVector3Array(), "Na": PackedVector3Array(), "Pf": PackedVector3Array(), "disp": PackedVector3Array(),
		})
	n_frames = int(round(duration / DT))
	_build_schedule()


func _build_schedule() -> void:
	sched_z.resize(n_frames)
	sched_phase.resize(n_frames)
	sched_speed.resize(n_frames)
	sched_cycle.resize(n_frames)
	for i in range(n_frames):
		sched_z[i] = params["rod_z0"]
		sched_phase[i] = "free"
		sched_speed[i] = 0.0
		sched_cycle[i] = -1
	var tt: float = 1.0
	var ci: int = 0
	var span: float = params["rod_z0"] - params["rod_zmin"]
	for sv in SPEEDS:
		var v: float = sv[0]
		for _c in range(int(sv[1])):
			var ti: float = span / v
			for ph in [["insert", ti], ["hold", 1.0], ["retract", ti], ["wait", 1.5]]:
				var name: String = ph[0]
				var dur: float = ph[1]
				for i in range(n_frames):
					var t: float = i * DT
					if t >= tt and t < tt + dur:
						if name == "insert":
							sched_z[i] = params["rod_z0"] - v * (t - tt)
						elif name == "hold":
							sched_z[i] = params["rod_zmin"]
						elif name == "retract":
							sched_z[i] = params["rod_zmin"] + v * (t - tt)
						sched_phase[i] = name
						sched_speed[i] = v
						sched_cycle[i] = ci
				tt += dur
			ci += 1


func done() -> bool:
	return frame >= n_frames


## Avança um quadro. Deixa em regions[i]["Pf"] as posições finais e em ["disp"] o deslocamento de contato.
func step() -> void:
	var i: int = frame
	var t: float = i * DT
	var wx: float = TAU * params["root_fx"]
	var wy: float = TAU * params["root_fy"]
	var root := Vector3(params["root_ax"] * sin(wx * t), params["root_ay"] * sin(wy * t), 0.0)
	var acc_root := Vector3(-params["root_ax"] * wx * wx * sin(wx * t), -params["root_ay"] * wy * wy * sin(wy * t), 0.0)
	for imp in IMPULSES:
		if int(round(imp[0] / DT)) == i:
			for g in regions:
				g["ov"] = g["ov"] - Vector3(0.0, imp[1], 0.0)
	var K: float = pow(TAU * params["jig_freq"], 2.0)
	var Cd: float = 2.0 * params["jig_zeta"] * sqrt(K)
	var Kc: float = params["jig_couple"] * K
	var oL: Vector3 = regions[0]["o"]
	var oR: Vector3 = regions[1]["o"]
	for gi in range(2):
		var g: Dictionary = regions[gi]
		var onb: Vector3 = oR if gi == 0 else oL
		var acc: Vector3 = -K * g["o"] - Cd * g["ov"] - acc_root - Kc * (g["o"] - onb)
		if base.begins_with("R2C"):
			var lim2: float = params["jig_clamp_rel"] * R0
			var knee: float = params["lim_knee"] * lim2
			var on: float = (g["o"] as Vector3).length()
			if on > knee:
				acc = acc - (g["o"] as Vector3) * (params["lim_k_mult"] * K * (on - knee) / on)
		g["ov"] = g["ov"] + acc * DT
		g["o"] = g["o"] + g["ov"] * DT
		var nrm: float = (g["o"] as Vector3).length()
		var lim: float = params["jig_clamp_rel"] * R0
		if nrm > lim:
			clamp_hits += 1
			g["o"] = g["o"] * (lim / nrm)
	for g in regions:
		g["S"] = SoftMath.squash_diag((g["o"] as Vector3).y, R0, params["jig_sigma"])
	var need: float = R0 * regions[0]["S"].x + R0 * regions[1]["S"].x + params["g_min"]
	var sep: float = (regions[1]["c"] + regions[1]["o"] - regions[0]["c"] - regions[0]["o"]).x
	if sep < need:
		var corr: float = need - sep
		regions[0]["o"] = regions[0]["o"] - Vector3(corr / 2.0, 0, 0)
		regions[1]["o"] = regions[1]["o"] + Vector3(corr / 2.0, 0, 0)
		var rv: float = regions[1]["ov"].x - regions[0]["ov"].x
		if rv < 0.0:
			var m_: float = 0.5 * (regions[1]["ov"].x + regions[0]["ov"].x)
			regions[0]["ov"] = Vector3(m_, regions[0]["ov"].y, regions[0]["ov"].z)
			regions[1]["ov"] = Vector3(m_, regions[1]["ov"].y, regions[1]["ov"].z)
	# objeto e canal (liberação com mola criticamente amortecida)
	var z: float = sched_z[i]
	rod_a = Vector3(0, -params["rod_h"], z)
	rod_b = Vector3(0, params["rod_h"], z)
	var c_rod: float = params["rod_z0"] - z
	if c_rod >= c_state:
		c_vel = (c_rod - c_state) / DT if i > 0 else 0.0
		c_state = c_rod
	else:
		var om: float = params["release_omega"]
		var acc_c: float = -om * om * (c_state - c_rod) - 2.0 * om * c_vel
		c_vel += acc_c * DT
		c_state += c_vel * DT
		if c_state < c_rod:
			c_state = c_rod
			c_vel = 0.0
	canal = SoftMath.Canal.new(Vector3(0, 0, params["rod_z0"]), Vector3.UP, params["rod_h"], Vector3(0, 0, -1), c_state + w, w, k, Le)
	last_root = root
	if not cpu_vertices:
		for gi in range(2):
			last_amp[gi] = bulge_amplitude_only(gi, root) if (method == "M" or base.begins_with("R2")) else 0.0
		frame += 1
		return
	for gi in range(2):
		var g: Dictionary = regions[gi]
		var S: Vector3 = g["S"]
		var Sinv: Vector3 = Vector3.ONE / S
		var c: Vector3 = g["c"]
		var base_pos: Vector3 = root + c + g["o"]
		var Pr: PackedVector3Array = g["Pr"]
		var Nr: PackedVector3Array = g["Nr"]
		var nv: int = Pr.size()
		var Pa := PackedVector3Array()
		var Na := PackedVector3Array()
		var disp := PackedVector3Array()
		Pa.resize(nv)
		Na.resize(nv)
		disp.resize(nv)
		for vi in range(nv):
			Pa[vi] = base_pos + (Pr[vi] - c) * S
			Na[vi] = (Nr[vi] * Sinv).normalized()
		var sgn: float = canal.side_sign(base_pos)
		if method == "B1":
			for vi in range(nv):
				disp[vi] = SoftMath.baseline_radial_project(Pa[vi], rod_a, rod_b, r, params["margin"])
		elif method == "B2":
			for vi in range(nv):
				disp[vi] = SoftMath.baseline_radial_soft(Pa[vi], rod_a, rod_b, w, k)
		elif method == "M" or method == "M_nb" or base.begins_with("R2"):
			var act: float = 1.0
			if base == "R2C":
				act = activation(g, Pa)
			g["act"] = act
			for vi in range(nv):
				disp[vi] = canal.parting(Pa[vi], sgn) * act
			if base.begins_with("R2"):
				var amp2: float = bulge_amplitude_r2(g, disp, Sinv, Na)
				last_amp[gi] = amp2
				var bm: PackedFloat32Array = g["beta"]
				for vi in range(nv):
					if bm[vi] > 0.0:
						var mk: float = 1.0 - SoftMath.sstep(params["mask_lo"], params["mask_hi"], Na[vi].dot(Vector3(0, 0, -1)))
						disp[vi] += Na[vi] * (amp2 * bm[vi] * mk)
			if method == "M":
				var amp: float = bulge_amplitude(g, disp, Sinv)
				last_amp[gi] = amp
				var beta: PackedFloat32Array = g["beta"]
				for vi in range(nv):
					if beta[vi] > 0.0:
						disp[vi] += Na[vi] * (amp * beta[vi])
		var Pf := PackedVector3Array()
		Pf.resize(nv)
		for vi in range(nv):
			Pf[vi] = Pa[vi] + disp[vi]
		g["Pa"] = Pa
		g["Na"] = Na
		g["disp"] = disp
		g["Pf"] = Pf
	frame += 1


## Amplitude do bojo: -dV_est / den0, com dV_est de 1a ordem no conjunto da costura (é o laço que roda na CPU por quadro).
func bulge_amplitude(g: Dictionary, disp: PackedVector3Array, Sinv: Vector3) -> float:
	var cand: PackedInt32Array = g["cand"]
	var AV: PackedVector3Array = g["AV"]
	var dV: float = 0.0
	for vi in cand:
		dV += disp[vi].dot(AV[vi] * Sinv)
	return clampf(-dV / g["den0"], 0.0, params["bulge_cap_rel"] * R0)


## Rodada 2: ativação por proximidade. gap_min = menor distância (posição só com jiggle) dos vértices da costura à superfície do objeto.
func activation(g: Dictionary, Pa: PackedVector3Array) -> float:
	var cand: PackedInt32Array = g["cand"]
	var gmin: float = 1e9
	for vi in cand:
		gmin = minf(gmin, Pa[vi].distance_to(SoftMath.seg_closest(Pa[vi], rod_a, rod_b)))
	return 1.0 - SoftMath.sstep(0.0, params["act_rel"] * w, gmin - r)


## Rodada 2: amplitude do bojo. R2A = linear com denominador mascarado por quadro; R2C = raiz da cúbica (coef. em repouso).
func bulge_amplitude_r2(g: Dictionary, disp: PackedVector3Array, Sinv: Vector3, Na: PackedVector3Array) -> float:
	var cand: PackedInt32Array = g["cand"]
	var AV: PackedVector3Array = g["AV"]
	var dV: float = 0.0
	for vi in cand:
		dV += disp[vi].dot(AV[vi] * Sinv)
	var cap: float = params["bulge_cap_rel"] * R0
	if base == "R2A":
		var beta: PackedFloat32Array = g["beta"]
		var den: float = 0.0
		for vi in range(beta.size()):
			if beta[vi] > 0.0:
				var mk: float = 1.0 - SoftMath.sstep(params["mask_lo"], params["mask_hi"], Na[vi].dot(Vector3(0, 0, -1)))
				den += beta[vi] * mk * Na[vi].dot(AV[vi] * Sinv)
		return clampf(-dV / den, 0.0, cap) if den > 1e-12 else 0.0
	var cub: Vector3 = g["cub"]
	var a: float = -dV / cub.x
	for _it in range(4):
		var gg: float = cub.x * a + cub.y * a * a + cub.z * a * a * a + dV
		var dg: float = cub.x + 2.0 * cub.y * a + 3.0 * cub.z * a * a
		if absf(dg) < 1e-12:
			break
		a -= gg / dg
	return clampf(a, 0.0, cap)


## Coeficientes (c1, c2, c3) do volume adicionado por P + a*w*N (exato para malha triangular).
static func bulge_cubic(Pr: PackedVector3Array, Nr: PackedVector3Array, F: Array, wts: PackedFloat32Array) -> Vector3:
	var c1: float = 0.0
	var c2: float = 0.0
	var c3: float = 0.0
	for tri in F:
		var p0: Vector3 = Pr[tri.x]
		var p1: Vector3 = Pr[tri.y]
		var p2: Vector3 = Pr[tri.z]
		var b0: Vector3 = Nr[tri.x] * wts[tri.x]
		var b1: Vector3 = Nr[tri.y] * wts[tri.y]
		var b2: Vector3 = Nr[tri.z] * wts[tri.z]
		c1 += b0.dot(p1.cross(p2)) + p0.dot(b1.cross(p2)) + p0.dot(p1.cross(b2))
		c2 += b0.dot(b1.cross(p2)) + b0.dot(p1.cross(b2)) + p0.dot(b1.cross(b2))
		c3 += b0.dot(b1.cross(b2))
	return Vector3(c1, c2, c3) / 6.0


## Versão do laço de amplitude que não precisa do campo completo (usada no modo shader do demo).
func bulge_amplitude_only(gi: int, root: Vector3) -> float:
	var g: Dictionary = regions[gi]
	var S: Vector3 = g["S"]
	var Sinv: Vector3 = Vector3.ONE / S
	var c: Vector3 = g["c"]
	var base_pos: Vector3 = root + c + g["o"]
	var sgn: float = canal.side_sign(base_pos)
	var cand: PackedInt32Array = g["cand"]
	var AV: PackedVector3Array = g["AV"]
	var Pr: PackedVector3Array = g["Pr"]
	var dV: float = 0.0
	var act: float = 1.0
	if self.base == "R2C":
		var Pa := PackedVector3Array()
		Pa.resize(Pr.size())
		for vi in cand:
			Pa[vi] = base_pos + (Pr[vi] - c) * S
		act = activation(g, Pa)
	g["act"] = act
	for vi in cand:
		var pa: Vector3 = base_pos + (Pr[vi] - c) * S
		dV += canal.parting(pa, sgn).dot(AV[vi] * Sinv) * act
	if self.base.begins_with("R2"):
		# modo shader: só o ramo cúbico (R2C) é exato aqui; R2A usa a mesma cúbica como aproximação do denominador
		var cub: Vector3 = g["cub"]
		var a: float = -dV / cub.x
		for _it in range(4):
			a -= (cub.x * a + cub.y * a * a + cub.z * a * a * a + dV) / (cub.x + 2.0 * cub.y * a + 3.0 * cub.z * a * a)
		return clampf(a, 0.0, params["bulge_cap_rel"] * R0)
	return clampf(-dV / g["den0"], 0.0, params["bulge_cap_rel"] * R0)

# --------------------------------------------------------------------------
# Métricas baratas por quadro (as caras — interpenetração e abertura do canal — são calculadas
# por tools/analyze_godot.py a partir dos dumps, com o mesmo código do espelho)
# --------------------------------------------------------------------------

func frame_metrics() -> Dictionary:
	var ph := Vector3(0, 0, -1)
	var out: Dictionary = {}
	var crater: float = 0.0
	var lateral: float = 0.0
	var maxdisp: float = 0.0
	for g in regions:
		var disp: PackedVector3Array = g["disp"]
		for d in disp:
			crater = maxf(crater, d.dot(ph))
			lateral = maxf(lateral, absf(d.dot(canal.n)))
			maxdisp = maxf(maxdisp, d.length())
	out["crater"] = crater / r
	out["lateral"] = lateral / r
	out["maxdisp"] = maxdisp / r
	out["volL"] = absf(SoftMath.mesh_volume(regions[0]["Pf"], regions[0]["F"]) - regions[0]["V0"]) / regions[0]["V0"]
	out["volR"] = absf(SoftMath.mesh_volume(regions[1]["Pf"], regions[1]["F"]) - regions[1]["V0"]) / regions[1]["V0"]
	var cmin: float = 1e9
	var lo: Vector3 = Vector3(-r - 0.05, -params["rod_h"] - r - 0.05, sched_z[frame - 1] - r - 0.05)
	var hi: Vector3 = Vector3(r + 0.05, params["rod_h"] + r + 0.05, sched_z[frame - 1] + r + 0.05)
	for g in regions:
		var Pf: PackedVector3Array = g["Pf"]
		var F: Array = g["F"]
		var E: Array = g["edges"]
		for p in Pf:
			cmin = minf(cmin, _rod_dist(p, lo, hi))
		for tri in F:
			cmin = minf(cmin, _rod_dist((Pf[tri.x] + Pf[tri.y] + Pf[tri.z]) / 3.0, lo, hi))
		for e in E:
			cmin = minf(cmin, _rod_dist(0.5 * (Pf[e.x] + Pf[e.y]), lo, hi))
	out["clear"] = (cmin - r) / r
	return out


func _rod_dist(p: Vector3, lo: Vector3, hi: Vector3) -> float:
	# pré-filtro por caixa: fora da caixa a distância é >= 0.05 + r (não muda o mínimo relevante)
	if p.x < lo.x or p.x > hi.x or p.y < lo.y or p.y > hi.y or p.z < lo.z or p.z > hi.z:
		return 0.05 + r
	return p.distance_to(SoftMath.seg_closest(p, rod_a, rod_b))
