extends RefCounted
## Erecao por atrito + lubrificacao (Lucas 2026-12-16: peca dura
## igual em blow — la lia murcha; mecanismo em que fica duro com o
## atrito e a lubrificacao). Porte do modelo simulado em scratch
## (erecao-atrito-2026-12-16/modelo_erecao_atrito.py), equacoes
## identicas; o palco alimenta pressao/velocidade axial/fracao de
## contato medidas (canal/garganta via internal_anatomy, seios+maos
## na titjob) e aplica a geometria.
##
## Estado: hardness h e lubrificacao L em [0,1].
## Estimulo S = mu(L) * pressao * |v_axial| * fracao_contato, com
## mu seco 0,45 -> lubrificado 0,12 e velocidade sustentavel
## 0,45+0,55*L: seco agarra e trava o vaivem; lubrificado desliza
## rapido e fundo, entao o trabalho de atrito por segundo SOBE com
## a lubrificacao — e assim que ele fica duro com os dois.
## Geometria RELATIVA ao tamanho NORMAL duro autorado da pose, que
## e o teto e nunca e ultrapassado (Lucas: nao diminuir a peca;
## murcho e o estado inicial, duro = autorado):
##   comprimento x lerp(0,72, 1, ease(h))
##   diametro    x lerp(0,78, 1, ease(h))
##   dobra       lerp(38deg, 2deg, h) — referencia do estado; no
##   palco a dobra autorada da haste interpola p/ a rigida (4deg).

const K_UP := 0.90
const K_DOWN := 0.030
const K_LUB := 0.20
const DECAY_L := 0.008
const MU_DRY := 0.45
const MU_LUB := 0.12
const STIMULUS_NORM := 0.012

## h0 inicial, pressao, v_pico, fracao, freq do ciclo, zona.
## blow engajada: dura desde o quadro (h0 1). O 0,55 deixava ~10 graus
## de dobra mole e o centro da glande ~31 mm fora do eixo da pele,
## com a haste abaixo do tamanho duro. Fora da boca a haste fica
## reta; a dobra inserida, se houver, segue o tubo.
## ride/amazon ja engajadas duras; titjob seios+maos; boner gradual
## (a curva de crescimento do root ja e o visual; o estado aqui
## acompanha o mesmo estimulo). ass = canal como amazon; cum =
## climax, h segurado (hold) p/ nao murchar com o corpo congelado.
const POSE_PARAMS := {
	"blow": {"h0": 1.0, "pressure": 0.85, "v_peak": 0.16,
		"contact_frac": 0.75, "freq": 1.10, "zone": "garganta"},
	"blow_grossa": {"h0": 1.0, "pressure": 0.85, "v_peak": 0.16,
		"contact_frac": 0.75, "freq": 1.10, "zone": "garganta"},
	"ride": {"h0": 0.90, "pressure": 0.70, "v_peak": 0.14,
		"contact_frac": 0.65, "freq": 1.33, "zone": "canal"},
	"amazon": {"h0": 0.88, "pressure": 0.75, "v_peak": 0.12,
		"contact_frac": 0.70, "freq": 0.90, "zone": "canal"},
	"ass": {"h0": 0.88, "pressure": 0.70, "v_peak": 0.12,
		"contact_frac": 0.65, "freq": 0.80, "zone": "canal"},
	"titjob": {"h0": 0.80, "pressure": 0.55, "v_peak": 0.18,
		"contact_frac": 0.45, "freq": 2.40, "zone": "seios+maos"},
	"boner": {"h0": 0.15, "pressure": 0.35, "v_peak": 0.05,
		"contact_frac": 0.30, "freq": 0.50, "zone": "mao/gradual"},
	"cum": {"h0": 0.97, "pressure": 0.60, "v_peak": 0.05,
		"contact_frac": 0.60, "freq": 0.30, "zone": "canal",
		"hold": true},
}

var pose_id := ""
var hardness := 1.0
var lubrication := 0.15
var stimulus := 0.0
var _hold := false


func reset(p_pose_id: String) -> void:
	pose_id = p_pose_id
	var params: Dictionary = POSE_PARAMS.get(pose_id, {})
	hardness = float(params.get("h0", 1.0))
	lubrication = 0.15
	stimulus = 0.0
	_hold = bool(params.get("hold", false))


static func params_for(p_pose_id: String) -> Dictionary:
	return POSE_PARAMS.get(p_pose_id, {})


## Avanca o estado. pressure 0..1, axial_speed m/s (modulo),
## contact_frac 0..1. Sem atrito (estimulo 0) decai lento — nao
## colapsa dentro do ciclo (sem repetir o murcho da ride).
func step(delta: float, pressure: float, axial_speed: float,
		contact_frac: float) -> Dictionary:
	if delta <= 0.0:
		return state()
	var mu := lerpf(MU_DRY, MU_LUB, lubrication)
	var v_eff := absf(axial_speed) * (0.45 + 0.55 * lubrication)
	stimulus = clampf(mu * clampf(pressure, 0.0, 1.0) * v_eff
		* clampf(contact_frac, 0.0, 1.0) / STIMULUS_NORM, 0.0, 1.0)
	if not _hold:
		hardness += (K_UP * stimulus * (1.0 - hardness)
			- K_DOWN * (1.0 - stimulus) * hardness) * delta
	lubrication += (K_LUB * stimulus * (1.0 - lubrication)
		- DECAY_L * lubrication) * delta
	hardness = clampf(hardness, 0.0, 1.0)
	lubrication = clampf(lubrication, 0.0, 1.0)
	return state()


static func geometry(h: float) -> Dictionary:
	var e := h * h * (3.0 - 2.0 * h)
	return {
		"length_factor": lerpf(0.72, 1.0, e),
		"diameter_factor": lerpf(0.78, 1.0, e),
		"bend_deg": lerpf(38.0, 2.0, h),
		"ease": e,
	}


func state() -> Dictionary:
	var g := geometry(hardness)
	return {
		"pose": pose_id,
		"hardness": hardness,
		"lubrication": lubrication,
		"stimulus": stimulus,
		"length_factor": g["length_factor"],
		"diameter_factor": g["diameter_factor"],
		"bend_deg": g["bend_deg"],
	}
