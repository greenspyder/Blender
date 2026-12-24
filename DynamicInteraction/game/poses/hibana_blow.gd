extends "res://poses/blow_body.gd"
## O corpo da pose esta em blow_body.gd.
## POSE_ID fica neste arquivo, e nao no corpo, porque hibana_blow_grossa
## tambem declara POSE_ID e o GDScript nao deixa o filho redeclarar const.
const POSE_ID := ID
const POSE_NAME := DISPLAY_NAME

## Padronizacao do contato (2026-12-24): mesma escala oral
## autorizada da blow_grossa (mecanismo unico, mira por pose;
## fora na funda aceito, nao encolher alem do autorizado).
func piece_root_scale(_time_s: float) -> Vector3:
	return Vector3(1.74264, 1.61679, 1.61711) * Vector3(0.87, 0.77, 0.77)

## Papada/bochecha acompanham a coluna (padronizacao 2026-12-24,
## mesmos valores da blow_grossa): massa abre p/ os lados com o
## engajamento, peca contida dentro, queixo nunca avanca.
## PAPADA_BONE_MM=0 volta a papada (bochecha base fica).
func sample(t: float) -> Dictionary:
	var out: Dictionary = super.sample(t)
	var frac := lip_fraction(frame_for_time(t))
	var cheek_f := 0.88 + 0.12 * frac
	var _pap_env := OS.get_environment("PAPADA_BONE_MM")
	var _pap_m := (float(_pap_env) / 1000.0) if _pap_env != "" else 0.010
	for side in ["L", "R"]:
		var sg := 1.0 if side == "L" else -1.0
		out["DEF-cheek.B." + side] = {"rot": Vector3.ZERO, "pos": Vector3(sg * (0.018 * cheek_f + _pap_m * frac), 0.0, 0.0)}
		out["DEF-cheek.T." + side] = {"rot": Vector3.ZERO, "pos": Vector3(sg * 0.018 * 0.7 * cheek_f, 0.0, 0.0)}
		out["DEF-jaw." + side] = {"rot": Vector3.ZERO, "pos": Vector3(sg * (0.010 * cheek_f + _pap_m * 0.8 * frac), 0.0, 0.0)}
		out["DEF-chin." + side] = {"rot": Vector3.ZERO, "pos": Vector3(sg * 0.005 * frac, 0.0, 0.0)}
	return out


func bone_names() -> Array:
	var out: Array = super.bone_names()
	for bone in ["DEF-cheek.B.L", "DEF-cheek.B.R", "DEF-cheek.T.L",
			"DEF-cheek.T.R", "DEF-jaw.L", "DEF-jaw.R",
			"DEF-chin.L", "DEF-chin.R"]:
		if not out.has(bone):
			out.append(bone)
	return out
