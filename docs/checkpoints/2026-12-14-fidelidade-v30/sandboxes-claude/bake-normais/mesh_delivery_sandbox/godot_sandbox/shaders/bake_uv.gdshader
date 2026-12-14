// Bake em espaço UV: o vértice é posicionado pela sua UV (rasteriza o atlas), o fragmento avalia o
// procedural com o (theta, h) interpolado. flip_y é decidido pelo autoteste de orientação.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shaders/procedural.gdshaderinc"
uniform bool flip_y = true;
uniform bool calibration = false;   // saída linear 0.5 constante, para checar codificação da leitura

void vertex() {
	vec2 p = UV * 2.0 - 1.0;
	if (flip_y) { p.y = -p.y; }
	POSITION = vec4(p, 0.0, 1.0);
}

void fragment() {
	ALBEDO = calibration ? vec3(0.5) : albedo_procedural(UV2.x, UV2.y);
}
