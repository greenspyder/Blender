// Cel-shading de 2-3 bandas (inspeção visual da Parte B4). Custo: 1 dot + 2 step por luz.
shader_type spatial;
render_mode specular_disabled, ambient_light_disabled;
uniform vec3 base_color : source_color = vec3(0.9, 0.8, 0.75);
uniform float t1 = 0.15;
uniform float t2 = 0.6;

void fragment() {
	ALBEDO = base_color;
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float band = 0.35 + 0.35 * step(t1, ndl) + 0.3 * step(t2, ndl);
	DIFFUSE_LIGHT += band * LIGHT_COLOR * ATTENUATION / PI;
}
