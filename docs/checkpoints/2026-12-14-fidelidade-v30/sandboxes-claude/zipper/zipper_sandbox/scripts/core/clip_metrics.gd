class_name ClipMetrics
extends RefCounted
## Verificação independente de clipping: distância com sinal de pontos do tecido até a
## malha TRIANGULADA do corpo deformado (não até a superfície analítica). Para cada
## ponto testa 3 colunas x 2 faixas x 2 triângulos ao redor da célula onde ele está.
## Sinal pela normal da face mais próxima. < 0 = dentro do corpo/massa.

const SurfaceScript := preload("res://scripts/core/torso_surface.gd")
const OpeningScript := preload("res://scripts/core/panel_opening.gd")


## Ponto mais próximo num triângulo (Ericson, Real-Time Collision Detection, 5.1.5).
static func closest_point_triangle(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> Vector3:
	var ab := b - a
	var ac := c - a
	var ap := p - a
	var d1 := ab.dot(ap)
	var d2 := ac.dot(ap)
	if d1 <= 0.0 and d2 <= 0.0:
		return a
	var bp := p - b
	var d3 := ab.dot(bp)
	var d4 := ac.dot(bp)
	if d3 >= 0.0 and d4 <= d3:
		return b
	var vc := d1 * d4 - d3 * d2
	if vc <= 0.0 and d1 >= 0.0 and d3 <= 0.0:
		return a + ab * (d1 / (d1 - d3))
	var cp := p - c
	var d5 := ab.dot(cp)
	var d6 := ac.dot(cp)
	if d6 >= 0.0 and d5 <= d6:
		return c
	var vb := d5 * d2 - d1 * d6
	if vb <= 0.0 and d2 >= 0.0 and d6 <= 0.0:
		return a + ac * (d2 / (d2 - d6))
	var va := d3 * d6 - d5 * d4
	if va <= 0.0 and (d4 - d3) >= 0.0 and (d5 - d6) >= 0.0:
		return b + (c - b) * ((d4 - d3) / ((d4 - d3) + (d5 - d6)))
	var denom := 1.0 / (va + vb + vc)
	return a + ab * (vb * denom) + ac * (vc * denom)


static func signed_distance(s: SurfaceScript, p: Vector3, theta: float, jrow: int) -> float:
	var ic := floori((theta + PI) / s.d_theta)
	var best := INF
	var sgn := 1.0
	for dj: int in [-1, 0]:
		var j0 := clampi(jrow + int(dj), 0, s.n_rows - 2)
		for di: int in [-1, 0, 1]:
			var i0 := ic + int(di)
			var a := s.pos[s.idx(j0, i0)]
			var b := s.pos[s.idx(j0, i0 + 1)]
			var c := s.pos[s.idx(j0 + 1, i0 + 1)]
			var d := s.pos[s.idx(j0 + 1, i0)]
			for t: int in 2:
				var t1 := b if t == 0 else c
				var t2 := c if t == 0 else d
				var q := closest_point_triangle(p, a, t1, t2)
				var dv := p - q
				var dist := dv.length()
				if dist < best:
					best = dist
					var fn := (t1 - a).cross(t2 - a)
					sgn = -1.0 if dv.dot(fn) < 0.0 else 1.0
	return best * sgn


## theta_window: só mede colunas com |theta| < janela (PI = tudo). centroids: testa também
## o centro de cada triângulo do tecido (pega afundamento de corda no interior das faces).
static func measure(s: SurfaceScript, op: OpeningScript, theta_window: float = PI, centroids: bool = true) -> Dictionary:
	var inside := 0
	var min_d := INF
	var min_edge := INF
	var tri_inside := 0
	var min_tri := INF
	for panel: int in 2:
		for r: int in op.rows_c:
			var j := r + 1
			for c: int in op.cols:
				var id := op.vid(panel, r, c)
				var th := op.cloth_theta[id]
				if absf(th) > theta_window:
					continue
				var sd := signed_distance(s, op.cloth_pos[id], th, j)
				if sd < 0.0:
					inside += 1
				min_d = minf(min_d, sd)
				if c == op.cols - 1:
					min_edge = minf(min_edge, sd)
				if centroids and r < op.rows_c - 1 and c < op.cols - 1:
					var a := op.cloth_pos[id]
					var b := op.cloth_pos[op.vid(panel, r, c + 1)]
					var cc := op.cloth_pos[op.vid(panel, r + 1, c + 1)]
					var dd := op.cloth_pos[op.vid(panel, r + 1, c)]
					var tha := op.cloth_theta[id]
					var thb := op.cloth_theta[op.vid(panel, r, c + 1)]
					var thc := op.cloth_theta[op.vid(panel, r + 1, c + 1)]
					var thd := op.cloth_theta[op.vid(panel, r + 1, c)]
					var s1 := signed_distance(s, (a + b + cc) / 3.0, (tha + thb + thc) / 3.0, j + 1)
					var s2 := signed_distance(s, (a + cc + dd) / 3.0, (tha + thc + thd) / 3.0, j + 1)
					if s1 < 0.0:
						tri_inside += 1
					if s2 < 0.0:
						tri_inside += 1
					min_tri = minf(min_tri, minf(s1, s2))
	return {
		"inside": inside,
		"min_mm": min_d * 1000.0,
		"edge_min_mm": min_edge * 1000.0,
		"tri_inside": tri_inside,
		"tri_min_mm": min_tri * 1000.0,
	}
