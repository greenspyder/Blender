class_name Containment
extends RefCounted
## Contenção: quanto do domo ainda está sob o painel.
##
## Para cada linha que cruza a massa, mede a fração do vão angular da massa
## [theta_m - alpha, theta_m + alpha] que continua coberta pelo painel (lado de fora
## da borda), ponderada pelo perfil da massa. A contenção c cai com smoothstep
## quando a parte liberada passa de ~metade — o tecido justo segura o domo até a
## borda passar do ápice e então solta, como na peça real. A transição é contínua
## no tempo, então a massa nunca salta de posição; o lag/overshoot vem da mola.

const SurfaceScript := preload("res://scripts/core/torso_surface.gd")
const OpeningScript := preload("res://scripts/core/panel_opening.gd")

var release_lo := 0.35
var release_hi := 0.65


func coverage(s: SurfaceScript, op: OpeningScript, progress: float, k: int) -> float:
	var f: Dictionary = s.mass_frames[k]
	var thm: float = f["theta"]
	var alpha: float = s.mass_radius / float(f["dsdth"])
	var num := 0.0
	var den := 0.0
	for j: int in s.n_rows:
		var dy := s.row_y[j] - s.mass_y
		if absf(dy) >= s.mass_radius:
			continue
		var wy := 1.0 - (dy / s.mass_radius) * (dy / s.mass_radius)
		var g := op.gap_at(s.row_y[j], progress)
		var cov := 0.0
		if thm < 0.0:
			cov = clampf(-g - (thm - alpha), 0.0, 2.0 * alpha) / (2.0 * alpha)
		else:
			cov = clampf((thm + alpha) - g, 0.0, 2.0 * alpha) / (2.0 * alpha)
		num += wy * cov
		den += wy
	return num / den if den > 0.0 else 0.0


func containment(cov: float) -> float:
	return 1.0 - smoothstep(release_lo, release_hi, 1.0 - cov)
