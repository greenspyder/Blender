// Mesma função de albedo procedural da simulação (sim/core.py: albedo_procedural). Saída LINEAR.
// UV2 = (theta desembrulhado, h).
const float R_ARC = 0.13;
const float DOT_MM[8] = {1.0, 2.0, 3.0, 4.0, 6.0, 8.0, 12.0, 16.0};
const float LINE_H[3] = {0.30, 0.32, 0.34};
const float LINE_MM[3] = {1.0, 2.0, 4.0};

vec3 albedo_procedural(float theta, float h) {
	theta = atan(sin(theta), cos(theta));
	float t = smoothstep(0.2, 0.95, h);
	vec3 col = mix(vec3(0.45, 0.28, 0.22), vec3(0.62, 0.42, 0.33), t);
	float band = 0.6 * exp(-pow((h - 0.5) / 0.03, 2.0));
	col = mix(col, vec3(0.55, 0.30, 0.35), band);
	if (h < 0.2) {
		col = clamp(h / 0.2, 0.0, 1.0) * 0.2 * vec3(1.0, 0.9, 0.8);
	}
	float s_arc = theta * R_ARC;
	vec3 dotc = vec3(0.08, 0.05, 0.05);
	for (int i = 0; i < 8; i++) {
		float x0 = -0.16 + 0.32 * float(i) / 7.0;
		float r = DOT_MM[i] / 2000.0;
		if ((s_arc - x0) * (s_arc - x0) + (h - 0.47) * (h - 0.47) <= r * r) {
			col = dotc;
		}
	}
	for (int i = 0; i < 3; i++) {
		if (abs(h - LINE_H[i]) <= LINE_MM[i] / 2000.0 && abs(s_arc) < 0.12) {
			col = dotc;
		}
	}
	return col;
}
