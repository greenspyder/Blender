// Grava a normal em espaço de mundo como cor (para medir desvio de normal por pixel, ex.: LOD).
shader_type spatial;
render_mode unshaded, specular_disabled;
varying vec3 wn;

void vertex() {
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	ALBEDO = normalize(wn) * 0.5 + 0.5;
}
