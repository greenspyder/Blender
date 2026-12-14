// Um passo de padding (dilatação de 1 texel). Repetido N vezes = N px de padding.
shader_type canvas_item;
uniform sampler2D src : filter_nearest, repeat_disable;

void fragment() {
	vec4 c = texture(src, UV);
	if (c.a > 0.5) {
		COLOR = vec4(c.rgb, 1.0);
	} else {
		vec2 px = 1.0 / vec2(textureSize(src, 0));
		vec3 acc = vec3(0.0);
		float n = 0.0;
		for (int y = -1; y <= 1; y++) {
			for (int x = -1; x <= 1; x++) {
				vec4 s = texture(src, UV + vec2(float(x), float(y)) * px);
				if (s.a > 0.5) { acc += s.rgb; n += 1.0; }
			}
		}
		COLOR = n > 0.0 ? vec4(acc / n, 1.0) : vec4(0.0);
	}
}
