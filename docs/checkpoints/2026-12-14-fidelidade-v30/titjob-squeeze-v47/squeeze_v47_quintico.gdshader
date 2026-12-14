shader_type spatial;
// ROSE 0.0.10 titjob squeeze v35 VARIANTE QUINTICA (smootherstep) (scratch, NAO adotada,
// sem integracao/commit/push, dose/Q18/tdose/largura NAO decididos):
// indent avaliado nos DOIS lados (apice L e R) e misturado por
// w=smootherstep quintico(-h,+h,x) (C2 nas bordas x=+-h, contra C1 do
// smoothstep cubico da v34), h=blend_meia_largura, contra o salto de campo
// 1,17mm dose1 no plano x=0 medido na v33 (troca sgn/apice assimetrico).
// Fora de |x|<h o campo e EXATAMENTE o original (squeeze_v34.gdshader,
// d9a60262); nos apices H16 (|x|~90mm) idem para h<=45mm. Custo: indent
// 2x por disp_of (disp_of roda 4x no vertex p/ normal => indent 8x).
// Medido em CPU (out/metricas_v34.json); NAO compilado/renderizado:
// guarda v32 exit2, trio aberto + fila Godot ocupada. Adocao so apos
// compilar dose0/0.5/1.0 + render sem roupa com zoom x=0 + max_local.
// Base v30: porte da receita v29 ao shader, copia
// da estrutura do squeeze_v25.gdshader (f0720667) SEM shelf/bulge/canal
// (nao empilhar sobre helper_domo_titjob H16 ja espremido; v29).
// Campo = indent_v29 + extra_v29*escala_extra(0.7) + strip_ao_v29,
// centros ancorados no apice H16, gates z largos 140-280mm.
// CONTRATO: aplicar SOMENTE na superficie body.011 (areola/bico pre-tL
// nao recebe campo: apice da areola imovel e preservacao, nao centro
// errado) e somente quando MODEL_MATRIX leva VERTEX ao frame posado
// titjob_OH medido offline (metros, apice L y0.648/z0.276); fora desse
// frame os centros/gates nao valem. Eixo da peca PROVISORIO (v29,
// titjob v11 nao renderizado): sem claim de peca real/folga/clip final.
// Trio bracos v7/maos v16/unificado v11 nao fechou por hash: re-medir
// indent contra palma/dedos reais no frame H16 antes de empilhar
// GLB/decurl. Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma
// pose/enquadramento do video ou declarar sem equivalente direto;
// print isolado nao basta; portao max_local; Lucas/PC/S25 portao final.
uniform vec4 albedo_color : source_color = vec4(1.0);
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform float use_tex = 0.0;
uniform float roughness_u = 0.8;
uniform float indent_amount = 0.0;  // dose (comparacao offline 0.5/1.0; NAO decidida)
uniform float squeeze_amount = 0.0; // amount: so guarda >0 do extra, como no Python v29
uniform float escala_extra = 0.7;   // amplitude re-autorada p/ fundacao H16 (v29: 1.0 estoura max_local 13.76)
uniform float blend_meia_largura = 0.020; // h do blend quintico(x): CANDIDATA medida em CPU v35, NAO decidida (h=0.01/0.02 comparadas vs cubico/linear/cosseno)
uniform float debug_encode = 0.0;
uniform vec3 apex_l = vec3(0.0943, 0.6478, 0.2760);  // apice H16 L (mm 94.3,647.8,276.0)
uniform vec3 apex_r = vec3(-0.0890, 0.6553, 0.2780); // apice H16 R (assimetria preservada)
uniform vec3 axis_a = vec3(-0.0018, 0.5729, 0.1651); // eixo peca PROVISORIO v29
uniform vec3 axis_b = vec3(0.0056, 0.7875, 0.1711);
varying vec3 v_disp;
varying float v_ao;

vec3 indent_lado(vec3 wp, vec3 ap, float sgn) {
	// indent_v29 de UM lado fixo (apice+sgn dados, sem troca em x=0):
	// palma apice+(+10,-70,-11)mm, dedos apice+(-22,-50,+4)mm
	// (x espelhado por lado), depth 8.5mm, sigmas 60/45, gate z 140-280,
	// exclusao do cap por distancia xy ao apice 32-60mm.
	vec3 palma = ap + vec3(0.010 * sgn, -0.070, -0.011);
	vec3 dedos = ap + vec3(-0.022 * sgn, -0.050, 0.004);
	float th = tanh(wp.x / 0.055) * smoothstep(0.140, 0.280, wp.z);
	float mask = (1.0 - smoothstep(ap.y + 0.020, ap.y + 0.120, wp.y))
		* smoothstep(0.040, 0.160, wp.z)
		* smoothstep(ap.y - 0.220, ap.y - 0.100, wp.y);
	float d1 = length((wp - palma) * vec3(0.82, 1.22, 1.0));
	float g1 = exp(-0.5 * pow(d1 / 0.060, 2.0));
	float d2 = length((wp - dedos) * vec3(0.85, 1.25, 1.0));
	float g2 = exp(-0.5 * pow(d2 / 0.045, 2.0));
	vec3 in1 = normalize(vec3(-0.50 * th, 0.28, -0.82));
	vec3 in2 = normalize(vec3(-0.32 * th, 0.48, -0.82));
	float ring = exp(-0.5 * pow((d1 - 0.070) / 0.035, 2.0));
	float dcap = length(wp.xy - ap.xy);
	float mask_b = (1.0 - smoothstep(ap.y + 0.080, ap.y + 0.180, wp.y))
		* smoothstep(0.040, 0.160, wp.z)
		* smoothstep(ap.y - 0.180, ap.y - 0.080, wp.y)
		* smoothstep(0.032, 0.060, dcap);
	vec3 outw = normalize(vec3(-0.35 * th, 0.55, 0.76));
	float depth = 0.0085 * indent_amount;
	return mask * depth * (g1 * in1 + 0.80 * g2 * in2)
		+ mask_b * depth * 0.90 * ring * outw;
}

float peso_quintico(float x, float h) {
	// smootherstep: 6t^5-15t^4+10t^3, t em [0,1]; w'=w''=0 nas bordas (C2),
	// dw/dx max 0.9375/h em x=0 (cubico: 0.75/h) - medido em CPU v35.
	float t = clamp((x + h) / (2.0 * h), 0.0, 1.0);
	return t * t * t * (t * (t * 6.0 - 15.0) + 10.0);
}

vec3 indent_disp(vec3 wp) {
	// blend v35 quintico: w=0 em x<=-h (lado R exato), w=1 em x>=+h
	// (lado L exato), C2 entre; em x=0, media dos dois lados (sem salto).
	float w = peso_quintico(wp.x, blend_meia_largura);
	return mix(indent_lado(wp, apex_r, -1.0), indent_lado(wp, apex_l, 1.0), w);
}

vec3 squeeze_extra(vec3 wp) {
	// extra_v29: close8/pillow16/dz17/dy6.5/udx7.5 (mm) x escala_extra,
	// pillow ax54 cy673 sigmas 60/150, upil cax59 ucy753 usy160 sigma60
	// ugate ax20-75, gates z 140-280. amount so guarda (Python v29).
	if (indent_amount <= 0.0 || squeeze_amount <= 0.0) { return vec3(0.0); }
	float dose = indent_amount;
	float ax = abs(wp.x);
	vec3 ab = axis_b - axis_a;
	float t = clamp(dot(wp - axis_a, ab) / dot(ab, ab), 0.0, 1.0);
	float dist = length(wp - (axis_a + t * ab));
	float g = exp(-0.5 * pow(dist / 0.090, 2.0)) * clamp(1.0 - ax / 0.180, 0.0, 1.0);
	g *= smoothstep(0.500, 0.600, wp.y) * (1.0 - smoothstep(0.820, 0.940, wp.y))
		* smoothstep(0.040, 0.160, wp.z);
	float dx = -tanh(wp.x / 0.095) * 0.008 * dose * g
		* smoothstep(0.140, 0.280, wp.z);
	float pil = exp(-0.5 * pow((ax - 0.054) / 0.060, 2.0))
		* exp(-0.5 * pow((wp.y - 0.673) / 0.150, 2.0))
		* smoothstep(0.180, 0.320, wp.z);
	float ugate = smoothstep(0.020, 0.075, ax) * smoothstep(0.140, 0.280, wp.z);
	float uy = exp(-0.5 * pow((wp.y - 0.753) / 0.160, 2.0));
	float upil = exp(-0.5 * pow((ax - 0.059) / 0.060, 2.0)) * uy * ugate;
	float udx = -tanh(wp.x / 0.095) * 0.0075 * dose * uy * ugate
		* clamp(1.0 - ax / 0.170, 0.0, 1.0);
	return escala_extra * vec3(dx + udx,
		0.003 * dose * pil + 0.0065 * dose * upil,
		0.016 * dose * pil + 0.017 * dose * upil);
}

float strip_ao(vec3 wp) {
	// strip_ao_v29: ax32 sigma26 amp0.6, y gates 558/638/818/898,
	// z gate 100-240. So a faixa medial da receita v29 (sem contact_ao
	// v25: equivalencia e com o campo Python v29, nao com o visual v25).
	float ax = abs(wp.x);
	return 0.6 * indent_amount * exp(-0.5 * pow((ax - 0.032) / 0.026, 2.0))
		* smoothstep(0.558, 0.638, wp.y) * (1.0 - smoothstep(0.818, 0.898, wp.y))
		* smoothstep(0.100, 0.240, wp.z);
}

vec3 disp_of(vec3 wp) {
	return indent_disp(wp) + squeeze_extra(wp);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_disp = disp_of(wp);
	v_ao = strip_ao(wp);
	// normal pelo gradiente (diferenca finita 4mm, herdado v25)
	float e = 0.004;
	vec3 gx = (disp_of(wp + vec3(e, 0.0, 0.0)) - v_disp) / e;
	vec3 gy = (disp_of(wp + vec3(0.0, e, 0.0)) - v_disp) / e;
	vec3 gz = (disp_of(wp + vec3(0.0, 0.0, e)) - v_disp) / e;
	vec3 nw = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 jt_n = vec3(dot(gx, nw), dot(gy, nw), dot(gz, nw));
	vec3 nw2 = normalize(nw - jt_n * 0.65);
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(nw2, 0.0)).xyz);
	VERTEX += (inverse(MODEL_MATRIX) * vec4(v_disp, 0.0)).xyz;
}

void fragment() {
	vec3 alb = albedo_color.rgb;
	if (use_tex > 0.5) { alb *= texture(albedo_tex, UV).rgb; }
	if (debug_encode > 0.5) { alb = clamp(vec3(0.5) + v_disp * 18.0, 0.0, 1.0); }
	else {
		// mapeamento visual do strip herdado v25, PROVISORIO sem render:
		// equivalencia offline e do valor v_ao, nao deste tint.
		alb *= vec3(1.0 - 0.82 * v_ao, 1.0 - v_ao, 1.0 - 1.08 * v_ao);
		AO = 1.0 - 0.55 * v_ao;
	}
	ALBEDO = alb;
	ROUGHNESS = roughness_u;
}
