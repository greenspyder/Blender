class_name GraspCriteria
extends RefCounted
## Limiares declarados ANTES de rodar (ver CRITERIA.md). Não editar após ver resultados.

const DECLARED_ON := "2026-12-13"

const MIN_DIGITS_CONTACT := 4
const MAX_PEN_MM := 0.5
const MAX_FORCE_OVERSHOOT := 1.5
const MAX_FORCE_ERR := 0.25
const MAX_VOL_ERR_HOLD := 0.02
const MIN_BULGE_RATIO := 0.15
const MIN_BULGE_MM := 0.3
const MAX_CRATER_RATIO := 0.65
const CRATER_MIN_INDENT_MM := 1.0
const MAX_SLIP_MM := 10.0
const MIN_LIFT_RATIO := 0.9
const MAX_EDGE_STRAIN := 0.35
const STRAIN_HI := 0.20
const MAX_FRAC_STRAIN_HI := 0.01
const JIGGLE_F_MIN := 4.0
const JIGGLE_F_MAX := 11.0
const JIGGLE_ZETA_MIN := 0.05
const JIGGLE_ZETA_MAX := 0.35
const MAX_SETTLE_S := 1.0
const MAX_POP_RATIO := 1.5
const MAX_VOL_ERR_RUN := 0.03
const MAX_COST_P95_MS_DESKTOP := 1.0
const MOBILE_FACTOR_ASSUMED := 4.0
const MAX_COST_P95_MS_MOBILE_EST := 4.0

## Avalia um ciclo; devolve Dictionary nome_criterio -> bool.
static func eval_cycle(c: Dictionary) -> Dictionary:
	var r := {}
	r["1a_contato"] = int(c.get("digits_in_contact", 0)) >= MIN_DIGITS_CONTACT
	r["1b_pen_fechar"] = float(c.get("max_pen_close_hold_mm", INF)) <= MAX_PEN_MM
	r["1c_para_na_superficie"] = float(c.get("force_overshoot", INF)) <= MAX_FORCE_OVERSHOOT
	r["2a_forca_por_dedo"] = float(c.get("force_err_median", INF)) <= MAX_FORCE_ERR
	r["2b_volume_segurar"] = float(c.get("vol_err_hold", INF)) <= MAX_VOL_ERR_HOLD
	var mi := float(c.get("mean_indent_mm", 0.0))
	var bu := float(c.get("bulge_mm", 0.0))
	r["2c_bojo"] = mi > 0.0 and bu >= MIN_BULGE_MM and bu / mi >= MIN_BULGE_RATIO
	r["2d_sem_cratera"] = float(c.get("crater_ratio_max", INF)) <= MAX_CRATER_RATIO
	r["3a_escorregamento"] = float(c.get("slip_mm", INF)) <= MAX_SLIP_MM
	r["3b_levantou"] = float(c.get("lift_ratio", 0.0)) >= MIN_LIFT_RATIO
	r["3c_strain_max"] = float(c.get("edge_strain_max", INF)) <= MAX_EDGE_STRAIN
	r["3d_strain_frac"] = float(c.get("frac_strain_hi_max", INF)) <= MAX_FRAC_STRAIN_HI
	r["3e_pen_mover"] = float(c.get("max_pen_move_mm", INF)) <= MAX_PEN_MM
	var f := float(c.get("jiggle_f_hz", NAN))
	var z := float(c.get("jiggle_zeta", NAN))
	r["4a_freq"] = not is_nan(f) and f >= JIGGLE_F_MIN and f <= JIGGLE_F_MAX
	r["4b_amort"] = not is_nan(z) and z >= JIGGLE_ZETA_MIN and z <= JIGGLE_ZETA_MAX
	r["4c_assentamento"] = float(c.get("settle_s", INF)) <= MAX_SETTLE_S
	r["4d_sem_pop"] = float(c.get("pop_ratio", INF)) <= MAX_POP_RATIO
	return r
