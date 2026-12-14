shader_type spatial;
// ROSE 0.0.10 titjob squeeze v26 feathering tanh80 + dz16 udx7 dy6 (f0 margem recuperada) + AO centro/strip + AO borda dedo (scratch): deformacao contato legivel guiada pela dose (fechamento frontal tanh60 close8 + almofada frontal pillow16 + indent ax-continuo depth8.5 sigmas60/45 + vale enche shelf-0.5dose + AO faixa medial); base v10: canal + anti-prateleira com
// arco inframamario parabolico por domo (sulco/underside sobem medial e
// lateral, nao faixa reta = prateleira) + correcao de normal pelo
// gradiente do campo (topologia underside 55-70mm nao resolve o vinco
// so com deslocamento; bind da reconstrucao precisa loops no vinco).
// So body_011. Uniforms do CPU medido (medir_v9.py replica termo a termo).
uniform vec4 albedo_color : source_color = vec4(1.0);
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform float use_tex = 0.0;
uniform float roughness_u = 0.8;
uniform float squeeze_amount = 0.0;
uniform float indent_amount = 0.0;  // v16 dose<=1.0 (Lucas julga 0.75/1.0): 1.0 = 9mm, AO intermediario legivel sem mancha + bulge perfil v15
uniform float shelf_amount = 1.0;
uniform float navel_fill = 0.0;  // circulo preto: preenche dent umbigo (m)
uniform float belly_scale = 1.0;
uniform float navel_flat = 0.0;  // achata normal no dent (mata sombreamento circular)  // escala do termo belly do shelf
uniform float debug_encode = 0.0;
varying vec3 v_disp;
uniform vec3 axis_offset = vec3(0.0);

// v16 AO intermediario legivel sem mancha (entre v15 sutil diff1,34 e
// v14 suja diff3,24): sigma11/9->13/10.5, amps 0.34/0.24->0.42/0.30,
// nucleo 0.06->0.08, teto 0.38->0.46, AO=1-0.45ao->1-0.55ao, crista
// +5%->+6.5% sigma12->13. MANTEM o que limpou na v15: supressao lateral
// externa |x|125-165mm (-75%), tint quente (R preservado), sem
// escurecimento duplo cinza da v14 (sigma20/16 teto0.58 AO=1-0.8ao).
// Bulge/vale v15 intactos: amp0.72 r49 sigma16 dir(s0.28,0.48,0.84),
// exclusao cap 32-60mm, profundidade 9mm*dose.
varying float v_ao;
varying float v_crest;
vec3 indent_disp(vec3 wp) {
	// v23 forma ax continua: sem flip sign(x) no centro (aresta 70mm
	// centro-domos estourava max_local); dx so na frente (parede medial
	// ja encosta na haste, folga CPU 1.2mm; fechar ali = clipping).
	float ax = abs(wp.x);
	float th = tanh(wp.x / 0.055) * smoothstep(0.12, 0.21, wp.z);  // v26 feathering indent
	float mask = (1.0 - smoothstep(0.70, 0.78, wp.y))
		* smoothstep(0.0, 0.08, wp.z) * smoothstep(0.46, 0.58, wp.y);
	float d1 = length(vec3((ax - 0.100) * 0.82, (wp.y - 0.640) * 1.22, wp.z - 0.195));
	float g1 = exp(-0.5 * pow(d1 / 0.060, 2.0));
	float d2 = length(vec3((ax - 0.068) * 0.85, (wp.y - 0.660) * 1.25, wp.z - 0.210));
	float g2 = exp(-0.5 * pow(d2 / 0.045, 2.0));
	float depth = 0.0085 * indent_amount;
	vec3 in1 = normalize(vec3(-0.50 * th, 0.28, -0.82));
	vec3 in2 = normalize(vec3(-0.32 * th, 0.48, -0.82));
	float ring = exp(-0.5 * pow((d1 - 0.070) / 0.035, 2.0));
	float dcap = length(vec2(ax - 0.080, wp.y - 0.717));
	float mask_b = (1.0 - smoothstep(0.76, 0.84, wp.y))
		* smoothstep(0.0, 0.08, wp.z) * smoothstep(0.50, 0.60, wp.y)
		* smoothstep(0.032, 0.060, dcap);
	vec3 outw = normalize(vec3(-0.35 * th, 0.55, 0.76));
	return mask * depth * (g1 * in1 + 0.80 * g2 * in2)
		+ mask_b * depth * 0.90 * ring * outw;
}
vec2 contact_ao(vec3 wp) {
	float ax = abs(wp.x);
	float dose = clamp(indent_amount, 0.0, 1.0);
	float mask = (1.0 - smoothstep(0.695, 0.750, wp.y))
		* smoothstep(0.0, 0.08, wp.z) * smoothstep(0.46, 0.58, wp.y)
		* (1.0 - 0.75 * smoothstep(0.125, 0.165, ax));
	float d1 = length(vec3((ax - 0.100) * 0.82, (wp.y - 0.640) * 1.22, wp.z - 0.195));
	float d2 = length(vec3((ax - 0.068) * 0.85, (wp.y - 0.660) * 1.25, wp.z - 0.210));
	float edge1 = exp(-0.5 * pow((d1 - 0.055) / 0.019, 2.0));
	float edge2 = exp(-0.5 * pow((d2 - 0.040) / 0.016, 2.0));
	float core = exp(-0.5 * pow(d1 / 0.060, 2.0));
	// v23 faixa de sombra medial: linha de contato peito x haste
	float strip = exp(-0.5 * pow((ax - 0.032) / 0.014, 2.0))
		* smoothstep(0.62, 0.70, wp.y) * (1.0 - smoothstep(0.88, 0.96, wp.y))  // v26 sigma14 acima dedos dela (interface bracos v6)
		* smoothstep(0.10, 0.17, wp.z) * squeeze_amount;
	float ao = dose * clamp(mask * (0.55 * edge1 + 0.42 * edge2 + 0.15 * core)
		+ 0.60 * strip, 0.0, 0.60);
	float dcap = length(vec2(ax - 0.080, wp.y - 0.717));
	float ring = exp(-0.5 * pow((d1 - 0.070) / 0.020, 2.0));
	float pillow_crest = exp(-0.5 * pow((ax - 0.050) / 0.045, 2.0))
		* exp(-0.5 * pow((wp.y - 0.735) / 0.120, 2.0)) * smoothstep(0.16, 0.205, wp.z);
	float upper_crest = exp(-0.5 * pow((ax - 0.055) / 0.045, 2.0))
		* exp(-0.5 * pow((wp.y - 0.805) / 0.120, 2.0)) * smoothstep(0.12, 0.21, wp.z)
		* smoothstep(0.030, 0.055, ax);
	float crest = dose * (mask * smoothstep(0.032, 0.060, dcap) * ring
		+ 0.8 * pillow_crest * squeeze_amount + 0.7 * upper_crest * squeeze_amount);
	return vec2(ao, crest);
}
vec3 squeeze_extra(vec3 wp) {
	// v23 fechamento frontal + almofada: massa escapa frente/cima ao
	// apertar; dose guia (D0 sem, D1 cheio), so com amount>0.
	if (indent_amount <= 0.0 || squeeze_amount <= 0.0) { return vec3(0.0); }
	vec3 a = vec3(0.0, 0.56, 0.194) + axis_offset;
	vec3 b = vec3(0.0, 0.87, 0.158) + axis_offset;
	vec3 ab = b - a;
	float t = clamp(dot(wp - a, ab) / dot(ab, ab), 0.0, 1.0);
	float dist = length(wp - (a + t * ab));
	float g = exp(-0.5 * pow(dist / 0.090, 2.0));
	g *= clamp(1.0 - abs(wp.x) / 0.18, 0.0, 1.0);
	g *= smoothstep(0.58, 0.66, wp.y) * (1.0 - smoothstep(0.88, 0.96, wp.y));
	g *= smoothstep(0.0, 0.08, wp.z);
	float dx = -tanh(wp.x / 0.080) * 0.008 * indent_amount * g
		* smoothstep(0.12, 0.21, wp.z);  // v26 feathering tanh/gate: pico f0 era flip na aresta longa centro
	float ax = abs(wp.x);
	float pil = exp(-0.5 * pow((ax - 0.050) / 0.045, 2.0))
		* exp(-0.5 * pow((wp.y - 0.735) / 0.120, 2.0))
		* smoothstep(0.14, 0.22, wp.z);
	// v25 canal superior gates z largos (pico era gate ingreme): almofada acima/frente ax-gated (ax>30-55mm,
	// z>140-200mm) — massa escapa frente/cima sem tocar a haste;
	// sem ax-gate clipava (verts atras do eixo empurrados p/ dentro).
	float ugate = smoothstep(0.030, 0.055, ax) * smoothstep(0.12, 0.21, wp.z);
	float uy = exp(-0.5 * pow((wp.y - 0.805) / 0.120, 2.0));
	float upil = exp(-0.5 * pow((ax - 0.055) / 0.045, 2.0)) * uy * ugate;
	float udx = -tanh(wp.x / 0.080) * 0.0070 * indent_amount * uy * ugate
		* clamp(1.0 - ax / 0.17, 0.0, 1.0);
	return vec3(dx + udx, 0.003 * indent_amount * pil + 0.0060 * indent_amount * upil,
		0.016 * indent_amount * pil + 0.0160 * indent_amount * upil);  // v26 dz16 dy6 financiados pelo feathering
}
vec3 disp_of(vec3 wp) {
	vec3 a = vec3(0.0, 0.56, 0.194) + axis_offset;
	vec3 b = vec3(0.0, 0.87, 0.158) + axis_offset;
	vec3 ab = b - a;
	float t = clamp(dot(wp - a, ab) / dot(ab, ab), 0.0, 1.0);
	float dist = length(wp - (a + t * ab));
	float g = exp(-0.5 * pow(dist / 0.052, 2.0));  // v22 canal mais largo, gradiente menor
	g *= clamp(1.0 - abs(wp.x) / 0.09, 0.0, 1.0);
	g *= smoothstep(0.60, 0.68, wp.y) * (1.0 - smoothstep(0.90, 0.98, wp.y));
	g *= smoothstep(0.0, 0.08, wp.z);
	float dx = -tanh(wp.x / 0.016) * 0.006 * g * squeeze_amount;  // v22
	float ax = abs(wp.x);
	float front = smoothstep(0.0, 0.12, wp.z);
	float dome = 0.65 * exp(-pow((ax - 0.072) / 0.115, 2.0)) * exp(-pow((wp.y - 0.72) / 0.17, 2.0))
		+ 0.35 * exp(-pow((ax - 0.072) / 0.060, 2.0)) * exp(-pow((wp.y - 0.72) / 0.11, 2.0));
	float valley = (0.6 * exp(-pow(wp.x / 0.062, 2.0)) + 0.4 * exp(-pow(wp.x / 0.045, 2.0)))
		* smoothstep(0.56, 0.70, wp.y) * (1.0 - smoothstep(0.82, 0.95, wp.y));
	float yc = 0.620 + 2.2 * pow(ax - 0.072, 2.0);
	float yu = 0.658 + 0.8 * pow(ax - 0.072, 2.0);
	float ya = 0.640 + 1.8 * pow(ax - 0.072, 2.0);
	float crease = (0.6 * exp(-pow((wp.y - yc) / 0.100, 2.0)) + 0.4 * exp(-pow((wp.y - yc) / 0.042, 2.0)))
		* exp(-pow((ax - 0.072) / 0.095, 2.0));
	float under = (0.6 * exp(-pow((wp.y - yu) / 0.090, 2.0)) + 0.4 * exp(-pow((wp.y - yu) / 0.057, 2.0)))
		* exp(-pow((ax - 0.072) / 0.090, 2.0));
	float belly = smoothstep(0.46, 0.58, wp.y) * (1.0 - smoothstep(0.58, 0.68, wp.y)) * exp(-pow(wp.x / 0.13, 2.0));
	float arc = exp(-pow((ax - 0.072) / 0.052, 2.0)) * exp(-pow((wp.y - ya) / 0.060, 2.0));
	vec3 sdisp = vec3(tanh(wp.x / 0.045) * 0.008 * dome, 0.008 * under + 0.002 * arc,
		0.003 * dome - 0.018 * valley - 0.016 * crease + 0.005 * under - 0.006 * belly * belly_scale) * front * shelf_amount;
	float navel = exp(-pow(wp.x / 0.042, 2.0)) * exp(-pow((wp.y - 0.440) / 0.050, 2.0)) * smoothstep(0.02, 0.06, wp.z) * (1.0 - smoothstep(0.50, 0.56, wp.y));
	sdisp.z += navel_fill * navel;
	return vec3(dx, 0.0, 0.0) + sdisp + indent_disp(wp) + squeeze_extra(wp);
}
void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_disp = disp_of(wp);
	vec2 ao_crest = contact_ao(wp);
	v_ao = ao_crest.x;
	v_crest = ao_crest.y;
	// normal pelo gradiente (diferenca finita 4mm): n' ~ (I - J^T) n
	float e = 0.004;
	vec3 gx = (disp_of(wp + vec3(e, 0.0, 0.0)) - v_disp) / e;
	vec3 gy = (disp_of(wp + vec3(0.0, e, 0.0)) - v_disp) / e;
	vec3 gz = (disp_of(wp + vec3(0.0, 0.0, e)) - v_disp) / e;
	vec3 nw = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 jt_n = vec3(dot(gx, nw), dot(gy, nw), dot(gz, nw));
	vec3 nw2 = normalize(nw - jt_n * 0.65);
	float navel_n = exp(-pow(wp.x / 0.042, 2.0)) * exp(-pow((wp.y - 0.440) / 0.050, 2.0)) * smoothstep(0.02, 0.06, wp.z) * (1.0 - smoothstep(0.50, 0.56, wp.y));
	nw2 = normalize(mix(nw2, normalize(vec3(0.0, 0.18, 1.0)), clamp(navel_flat * navel_n, 0.0, 0.92)));
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(nw2, 0.0)).xyz);
	VERTEX += (inverse(MODEL_MATRIX) * vec4(v_disp, 0.0)).xyz;
}
void fragment() {
	vec3 alb = albedo_color.rgb;
	if (use_tex > 0.5) { alb *= texture(albedo_tex, UV).rgb; }
	if (debug_encode > 0.5) { alb = clamp(vec3(0.5) + v_disp * 18.0, 0.0, 1.0); }
	else {
		alb *= vec3(1.0 - 0.82 * v_ao, 1.0 - v_ao, 1.0 - 1.08 * v_ao);  // v15/v16 tint quente, sem cinza sujo
		alb *= vec3(1.0 + 0.065 * v_crest, 1.0 + 0.026 * v_crest, 1.0);
		AO = 1.0 - 0.55 * v_ao;  // v16 intermediario, sem escurecimento duplo v14
	}
	ALBEDO = alb;
	ROUGHNESS = roughness_u;
}
