extends RefCounted
## Forma de REFERÊNCIA analítica ("escultura ideal") para uma pose.
## Pose = {theta: dobra (rad), alpha: azimute do eixo de dobra (rad), tau: torção distal (rad)}.
##
## Modelo (declarado antes de rodar, ver README §Referência):
##  * Segmento A fixo; segmento B rígido no osso B (rotação em torno do pivô O = origem).
##  * Zona de dobra s ∈ [-d, d]: linha central = arco tangente às duas retas (círculo inscrito
##    no ângulo), seções perpendiculares à linha central.
##  * Volume da zona preservado: seção escalada por σ(f) = 1 + κ·sin²(πf), κ resolvido
##    para que ∫σ² = 2d / comprimento_do_arco (Pappus).
##  * Contato: pontos do lado A que cruzam o plano de simetria entre A e B são projetados
##    nele (achatamento de contato coxa/panturrilha, barriga dobrada). Sem compensação de
##    volume do contato — por isso o volume é comparado contra a própria referência.
##  * Torção distribuída linearmente de s=0 até s_hand; além disso, rígida (mão/pé).

const MX = preload("res://lib/mx.gd")


static func bend_axis(alpha: float) -> Vector3:
	return MX.Z.rotated(MX.X, alpha)


static func evaluate(spec: Dictionary, pose: Dictionary) -> Dictionary:
	var theta: float = pose.get("theta", 0.0)
	var alpha: float = pose.get("alpha", 0.0)
	var tau: float = pose.get("tau", 0.0)
	var d: float = spec["d"]
	var s_hand: float = spec["s_hand"]
	var sarr: PackedFloat32Array = spec["s"]
	var qarr: PackedVector3Array = spec["q"]
	var n := sarr.size()
	var k := bend_axis(alpha)
	var d_in := k.cross(MX.X)
	var R := MX.rot(k, theta)
	var uB := R * MX.X
	var bent := absf(theta) > 1e-5
	var rho := 0.0
	var C := Vector3.ZERO
	var kappa := 0.0
	var n_plane := MX.X
	if bent:
		rho = d / tan(0.5 * theta)
		C = Vector3(-d, 0, 0) + d_in * rho
		var ell := rho * theta
		var rr := 2.0 * d / ell
		kappa = (-1.0 + sqrt(maxf(0.0, 1.0 + 1.5 * (rr - 1.0)))) / 0.75
		n_plane = (uB + MX.X).normalized()
	var P0 := Vector3(-d, 0, 0)
	var out := PackedVector3Array()
	out.resize(n)
	var cen := PackedVector3Array()
	cen.resize(n)
	for i in n:
		var s := sarr[i]
		var q := qarr[i]
		var tau_s := 0.0
		if s > 0.0 and absf(tau) > 0.0:
			tau_s = tau * clampf(s / s_hand, 0.0, 1.0)
		var q1 := q
		if tau_s != 0.0:
			q1 = q.rotated(MX.X, tau_s)
		var p: Vector3
		var c: Vector3
		if not bent or s <= -d:
			c = Vector3(s, 0, 0)
			p = c + q1
			if not bent and s > 0.0:
				p = c + q1
		elif s >= d:
			c = uB * s
			p = c + R * q1
		else:
			var f := (s + d) / (2.0 * d)
			var Rf := MX.rot(k, theta * f)
			c = C + Rf * (P0 - C)
			var sn := sin(PI * f)
			var sig := 1.0 + kappa * sn * sn
			p = c + Rf * (q1 * sig)
		if bent:
			var sd := p.dot(n_plane)
			if (s < 0.0 and sd > 0.0) or (s >= 0.0 and sd < 0.0):
				p -= n_plane * sd
		out[i] = p
		cen[i] = c
	return {"pos": out, "center": cen, "rho": rho, "kappa": kappa}


## Ângulo a partir do qual a fibra interna da referência cruza o plano de contato
## (sem bulge): θ_contato = 2·atan(d / a_interno).
static func theta_contact(spec: Dictionary) -> float:
	return 2.0 * atan(float(spec["d"]) / float(spec["a"]))
