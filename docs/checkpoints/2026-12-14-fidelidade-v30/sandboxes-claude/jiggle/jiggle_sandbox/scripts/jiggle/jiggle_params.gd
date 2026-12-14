class_name JiggleParams
extends Resource
## Parâmetros compartilhados por todos os ossos de jiggle.
##
## A rigidez é dada em N/m e o amortecimento como razão de amortecimento (zeta),
## como recomendam as referências de springs para jogos (Allen Chou, Daniel Holden):
## zeta separa "quanto oscila" de "quão rápido", e não precisa ser re-ajustado
## quando a massa muda. A frequência natural resulta de sqrt(k/m)/2pi.

@export_range(0.05, 3.0, 0.01, "suffix:kg") var mass: float = 0.5
## 60.45 N/m com 0.5 kg -> fn = 1.75 Hz.
@export_range(1.0, 400.0, 0.05, "suffix:N/m") var stiffness: float = 60.45
@export_range(0.0, 1.5, 0.01) var damping_ratio: float = 0.18
## Rigidez ao longo do osso = stiffness * axial_multiplier (evita "esticar" demais).
@export_range(1.0, 10.0, 0.1) var axial_multiplier: float = 3.0
## Gravidade com compensação: a pose de bind é o equilíbrio com o tronco em pé.
@export_range(0.0, 1.0, 0.01) var gravity_scale: float = 1.0
## 1 = a massa gira em torno do pivô; 0 = só cisalha/translada. 0.4 evita que a
## lateral da massa afunde no tronco em giros fortes (ver README, armadilhas).
@export_range(0.0, 1.0, 0.01) var swing_rotation: float = 0.4
@export_range(0.0, 0.1, 0.001, "suffix:m") var max_displacement: float = 0.035
@export_range(1.0, 80.0, 0.5, "suffix:deg") var cone_degrees: float = 32.0
@export_range(0.5, 1.0, 0.01) var length_min: float = 0.85
@export_range(1.0, 1.5, 0.01) var length_max: float = 1.15


func natural_frequency_hz() -> float:
	return sqrt(stiffness / mass) / TAU


func damped_frequency_hz() -> float:
	return natural_frequency_hz() * sqrt(maxf(0.0, 1.0 - damping_ratio * damping_ratio))


## Coeficiente de amortecimento c = 2 * zeta * sqrt(k * m) para uma rigidez k.
func damping_coefficient(k: float) -> float:
	return 2.0 * damping_ratio * sqrt(k * mass)


static func stiffness_for(frequency_hz: float, p_mass: float) -> float:
	return p_mass * pow(TAU * frequency_hz, 2.0)
