// navel mask parametrizada (v4, offline) — compor DENTRO do shader final
// (squeeze), nunca override paralelo de material body_011* (custo v2:
// antes_material max_local 0.062 > dose 0.019). Dose NAO presumida:
// navel_fill/navel_flat = 0 ate circulo reaparecer medido nas condicoes
// finais (v2: antes 0px escuros; fill10+flat0,5 max_local 0.0185/0.30).
uniform vec3 navel_center = vec3(0.0, 0.415, 0.093); // re-medir posado base final
uniform vec2 navel_sigma = vec2(0.042, 0.050);
uniform float navel_fill = 0.0;  // m (+z); seguro testado: 0.010
uniform float navel_flat = 0.0;  // seguro testado: 0.5 (0.7 sem ganho)
float navel_mask(vec3 wp) {
	// gate superior relativo ao centro, com teto absoluto 0.50/0.54:
	// recentrar p/ cima nunca alcanca o peito H16 (apice y~0.65, disp 0)
	float g0 = min(navel_center.y + 0.085, 0.50);
	float g1 = min(navel_center.y + 0.125, 0.54);
	return exp(-pow((wp.x - navel_center.x) / navel_sigma.x, 2.0))
		* exp(-pow((wp.y - navel_center.y) / navel_sigma.y, 2.0))
		* smoothstep(0.03, 0.07, wp.z) * (1.0 - smoothstep(g0, g1, wp.y));
}
// uso no vertex() do shader final (wp = mundo, apos squeeze):
//   float nm = navel_mask(wp);
//   nw = normalize(mix(nw, normalize(vec3(0.0,-0.08,1.0)),
//                      clamp(navel_flat * nm, 0.0, 0.92)));
//   wp.z += navel_fill * nm;
