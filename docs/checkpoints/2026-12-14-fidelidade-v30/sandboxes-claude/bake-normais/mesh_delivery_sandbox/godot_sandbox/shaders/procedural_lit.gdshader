// "Antes": shader procedural avaliado por pixel (o que NÃO sobrevive à exportação glTF).
shader_type spatial;
render_mode specular_disabled, diffuse_lambert;
#include "res://shaders/procedural.gdshaderinc"

void fragment() {
	ALBEDO = albedo_procedural(UV2.x, UV2.y);
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
}
