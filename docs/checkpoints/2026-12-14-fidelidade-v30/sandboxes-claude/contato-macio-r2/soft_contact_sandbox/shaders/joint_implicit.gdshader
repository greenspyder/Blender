// Membro de dois ossos: LBS / DQS / DQS + reprojeção na iso-superfície smin (skinning implícito simplificado).
// Versão GPU de SoftMath.deform_*_v. Pesos procedurais pela altura de repouso (no rig real viriam do skin).
// NORMAL no modo implícito = gradiente analítico do campo (sombreamento redondo mesmo em malha grossa).
// NÃO validado numericamente neste ambiente (sem Godot/GPU).
shader_type spatial;

uniform int mode = 2;          // 0 LBS, 1 DQS, 2 implícito
uniform float theta = 0.0;     // ângulo de dobra (rad)
uniform float R = 0.12;
uniform float L1 = 0.35;
uniform float L2 = 0.35;
uniform float k0R = 0.096;     // 0.8 R
uniform float iso_eps = 0.0;   // offset de volume (LUT), 0 = IMP
uniform vec3 albedo : source_color = vec3(0.93, 0.74, 0.66);

float sstep(float e0, float e1, float x) {
	float t = clamp((x - e0) / (e1 - e0), 0.0, 1.0);
	return t * t * (3.0 - 2.0 * t);
}

vec3 rotz(vec3 p, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec3(c * p.x - s * p.y, s * p.x + c * p.y, p.z);
}

vec3 seg_closest(vec3 p, vec3 a, vec3 b) {
	vec3 d = b - a;
	return a + d * clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0);
}

// xyz = gradiente, w = valor
vec4 smin_field(vec3 p) {
	vec3 d2u = vec3(sin(theta), -cos(theta), 0.0);
	vec3 l1 = p - seg_closest(p, vec3(0.0), vec3(0.0, L1, 0.0));
	vec3 l2 = p - seg_closest(p, vec3(0.0), d2u * L2);
	float a = length(l1);
	float b = length(l2);
	vec3 ga = l1 / max(a, 1e-12);
	vec3 gb = l2 / max(b, 1e-12);
	float k = k0R * (1.0 - cos(theta)) * 0.5;
	if (k < 1e-9) {
		return a <= b ? vec4(ga, a) : vec4(gb, b);
	}
	float hh = max(k - abs(a - b), 0.0) / k;
	float F = min(a, b) - hh * hh * k * 0.25;
	float wa = a <= b ? 1.0 - hh * 0.5 : hh * 0.5;
	return vec4(ga * wa + gb * (1.0 - wa), F);
}

void vertex() {
	vec3 p = VERTEX;
	float wgt = 1.0 - sstep(-R, R, p.y);
	if (mode == 0) {
		VERTEX = p * (1.0 - wgt) + rotz(p, theta) * wgt;
		NORMAL = normalize(NORMAL * (1.0 - wgt) + rotz(NORMAL, theta) * wgt);
	} else {
		float phi = 2.0 * atan(wgt * sin(theta * 0.5), (1.0 - wgt) + wgt * cos(theta * 0.5));
		vec3 pd = rotz(p, phi);
		vec3 nd = rotz(NORMAL, phi);
		if (mode == 2) {
			float zeta = 1.0 - sstep(1.5 * R, 2.5 * R, abs(p.y));
			if (zeta > 0.0) {
				float target = R + iso_eps * zeta;
				vec3 q = pd;
				for (int i = 0; i < 3; i++) {
					vec4 fg = smin_field(q);
					q -= fg.xyz * ((fg.w - target) / max(dot(fg.xyz, fg.xyz), 1e-6));
				}
				pd = pd + (q - pd) * zeta;
				vec3 gn = normalize(smin_field(pd).xyz);
				nd = normalize(mix(nd, gn, zeta));
			}
		}
		VERTEX = pd;
		NORMAL = nd;
	}
}

void fragment() {
	ALBEDO = albedo;
	ROUGHNESS = 0.55;
}
