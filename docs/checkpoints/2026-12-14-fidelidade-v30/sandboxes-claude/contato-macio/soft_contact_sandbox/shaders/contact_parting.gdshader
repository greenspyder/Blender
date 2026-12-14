// Campo de abertura lateral (canal) + bojo de volume + jiggle afim — versão GPU do caminho CPU em scripts/contact_sim.gd.
// A malha deve estar na pose de repouso, com o MeshInstance3D na origem (coordenadas do modelo = do rig).
// COLOR.r = peso fixo do bojo (beta) por vértice. Amplitude do bojo vem da CPU (uniform bulge_amp).
// NÃO validado numericamente neste ambiente (sem Godot/GPU): paridade com o caminho CPU é por revisão de código.
shader_type spatial;

uniform vec3 region_center;
uniform vec3 root_off;            // raiz + deslocamento de jiggle da região
uniform vec3 squash = vec3(1.0);  // diag(q, s, q), det = 1
uniform int mode = 2;             // 0 nada, 1 abertura, 2 abertura + bojo
uniform vec3 canal_S0;
uniform vec3 canal_a = vec3(0.0, 1.0, 0.0);
uniform vec3 canal_ph = vec3(0.0, 0.0, -1.0);
uniform vec3 canal_n = vec3(-1.0, 0.0, 0.0);
uniform float canal_h = 0.25;
uniform float canal_Lp = 0.0;
uniform float w = 0.033;
uniform float k = 0.0165;
uniform float Le = 0.066;
uniform float sgn = 1.0;
uniform float bulge_amp = 0.0;
uniform vec3 albedo : source_color = vec3(0.93, 0.74, 0.66);

float sstep(float e0, float e1, float x) {
	float t = clamp((x - e0) / (e1 - e0), 0.0, 1.0);
	return t * t * (3.0 - 2.0 * t);
}

float softplus(float x) {
	return x > 20.0 ? x : log(1.0 + exp(x));
}

// magnitude com sinal ao longo de canal_n
float part_mag(vec3 p) {
	vec3 v = p - canal_S0;
	float u_raw = dot(v, canal_a);
	float u = clamp(u_raw, -canal_h, canal_h);
	float t_raw = dot(v, canal_ph);
	float t = clamp(t_raw, 0.0, canal_Lp);
	float e = sqrt((u_raw - u) * (u_raw - u) + (t_raw - t) * (t_raw - t));
	float s = dot(v, canal_n) * sgn;
	float m = k * softplus((w - s) / k);
	return sgn * m * (1.0 - sstep(0.0, Le, e));
}

void vertex() {
	vec3 c = region_center;
	vec3 pa = root_off + c + (VERTEX - c) * squash;
	vec3 na = normalize(NORMAL / squash);
	vec3 disp = vec3(0.0);
	vec3 nout = na;
	if (mode >= 1) {
		float g = part_mag(pa);
		// gradiente de g por diferenças finitas -> normal exata do campo d = n g(x) via Sherman–Morrison:
		// J = I + n gradg^T  =>  J^{-T} na = na - gradg (n.na) / (1 + n.gradg)
		float eps = 0.0015;
		vec3 gg = vec3(part_mag(pa + vec3(eps, 0.0, 0.0)) - g, part_mag(pa + vec3(0.0, eps, 0.0)) - g, part_mag(pa + vec3(0.0, 0.0, eps)) - g) / eps;
		disp = canal_n * g;
		nout = na - gg * (dot(canal_n, na) / max(1.0 + dot(canal_n, gg), 1e-3));
		if (mode >= 2) {
			disp += na * (bulge_amp * COLOR.r);
		}
	}
	VERTEX = pa + disp;
	NORMAL = normalize(nout);
}

void fragment() {
	ALBEDO = albedo;
	ROUGHNESS = 0.55;
}
