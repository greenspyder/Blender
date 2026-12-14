## GERADO por tools/mirror/joint_sim.py (LUT de volume do método IMP_V, topologia T8). Não editar à mão.
## eps(theta): deslocamento da iso-superfície (unidades) para que o volume da malha volte ao de repouso.
## Atenção (ver README): a partir de ~120 graus a malha auto-intersecciona na dobra interna e a bisseção satura no limite -0.1 R.
extends RefCounted

const THETA_DEG: Array = [0.0, 5.0, 10.0, 15.0, 20.0, 25.0, 30.0, 35.0, 40.0, 45.0, 50.0, 55.0, 60.0, 65.0, 70.0, 75.0, 80.0, 85.0, 90.0, 95.0, 100.0, 105.0, 110.0, 115.0, 120.0, 125.0, 130.0, 135.0, 140.0, 145.0, 150.0]
const EPS: Array = [-0.000000000, -0.000000364, -0.000004497, -0.000015372, -0.000037359, -0.000073711, -0.000127802, -0.000202063, -0.000299955, -0.000421872, -0.000570286, -0.000746069, -0.000948212, -0.001177337, -0.001431698, -0.001707811, -0.002002903, -0.002310274, -0.002622835, -0.002932815, -0.003230562, -0.003509366, -0.003762140, -0.003980447, -0.004177295, -0.004392195, -0.004689049, -0.012000000, -0.012000000, -0.012000000, -0.012000000]


static func eval_eps(theta_rad: float) -> float:
	var td: float = rad_to_deg(theta_rad)
	if td <= THETA_DEG[0]:
		return EPS[0]
	for i in range(1, THETA_DEG.size()):
		if td <= THETA_DEG[i]:
			var u: float = (td - THETA_DEG[i - 1]) / (THETA_DEG[i] - THETA_DEG[i - 1])
			return lerpf(EPS[i - 1], EPS[i], u)
	return EPS[EPS.size() - 1]
