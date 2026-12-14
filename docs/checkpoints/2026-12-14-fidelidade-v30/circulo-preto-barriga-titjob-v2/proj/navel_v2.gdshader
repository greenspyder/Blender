shader_type spatial;
// Circulo preto barriga titjob v2: SO a receita navel_fill/navel_flat
// re-medida no candidato unificado v11 (titjob OH), sem o campo squeeze
// (fundacao antiga, confundiria e tocaria o peito H16).
// Centro posado medido offline (0, 0.415, 0.093), sigma x42/y50mm,
// gate z 30-70mm e y<0.50-0.54 (peito posado y>=0.57 fora: disp 0).
uniform vec4 albedo_color : source_color = vec4(1.0);
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform float use_tex = 0.0;
uniform float roughness_u = 0.8;
uniform float navel_fill = 0.0;  // m, preenche o dent (+z)
uniform float navel_flat = 0.0;  // achata a normal no dent
float navel_mask(vec3 wp) {
	return exp(-pow(wp.x / 0.042, 2.0)) * exp(-pow((wp.y - 0.415) / 0.050, 2.0))
		* smoothstep(0.03, 0.07, wp.z) * (1.0 - smoothstep(0.50, 0.54, wp.y));
}
void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float m = navel_mask(wp);
	vec3 nw = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 nw2 = normalize(mix(nw, normalize(vec3(0.0, -0.08, 1.0)),
		clamp(navel_flat * m, 0.0, 0.92)));
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(nw2, 0.0)).xyz);
	VERTEX += (inverse(MODEL_MATRIX) * vec4(0.0, 0.0, navel_fill * m, 0.0)).xyz;
}
void fragment() {
	vec3 alb = albedo_color.rgb * COLOR.rgb;
	if (use_tex > 0.5) { alb *= texture(albedo_tex, UV).rgb; }
	ALBEDO = alb;
	ROUGHNESS = roughness_u;
}
