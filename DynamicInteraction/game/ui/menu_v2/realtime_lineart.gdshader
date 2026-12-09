// Menu V2 — real-time, view-dependent lineart for the pose stage.
//
// Screen-space outline from the DEPTH buffer (Roberts cross on
// linearized depth). Computed every frame from the CURRENT view
// (pose + camera), so the lines follow exactly what the user sees —
// unlike the baked GPencil lineart (hibana_lineart.glb), which was
// generated for the frontal frame-2 pose and floats ~5 cm off the
// surface in other poses / from the side (Lucas's print, 2026-12-09).
//
// Based on Roystan's outline shader (Unity) as ported to Godot 4
// (godotshaders.com "Post-Process Outline (Depth/Normal)"), reduced
// to depth-only: this project runs the Compatibility renderer
// (gl_compatibility), where hint_normal_roughness_texture does NOT
// exist (compile error on Compatibility/Mobile — Forward+ only), so
// normal-based crease detection is unavailable here. What depth
// gives: silhouette + occlusion / intersection edges. What it does
// NOT give: interior creases (folds where depth is continuous but
// the normal turns). The silhouette — the defect in Lucas's print —
// is fixed by depth alone.
//
// Depth is linearized from the camera near/far (uniforms, read from
// the stage camera at attach time). Compatibility keeps OpenGL depth
// (0 = near, 1 = far); Forward+/Mobile use reverse-Z (1 = near,
// 0 = far) — both handled with #if CURRENT_RENDERER (Godot 4.4+).
// Sources:
// - Roystan, "Outline Shader" (Unity): https://roystan.net/articles/outline-shader/
// - ERInteractive, "Post-Process Outline (Depth/Normal)" (Godot 4 port):
//   https://godotshaders.com/shader/post-process-outline-depth-normal/
// - Godot docs, "Spatial shaders" (SCREEN_TEXTURE, DEPTH_TEXTURE,
//   CURRENT_RENDERER, CLIP_SPACE_FAR):
//   https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/spatial_shader.html

shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled, shadows_disabled;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D DEPTH_TEXTURE : hint_depth_texture, filter_nearest;

uniform vec4 line_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
// Sample half-distance in pixels (Blender Line Art thickness = 3 px;
// Roberts cross at +/-1.5 px gives ~3 px lines).
uniform float line_width_px : hint_range(1.0, 4.0, 0.5) = 1.5;
// Relative depth step that counts as an edge (0.01 = 1% of the local
// distance: ~24 mm at the 2.4 m stage distance).
uniform float depth_threshold : hint_range(0.001, 0.2, 0.001) = 0.01;
uniform float camera_near = 0.05;
uniform float camera_far = 4000.0;

void vertex() {
	// Fullscreen quad: clip-space position, independent of the quad's
	// transform (it is a child of the camera, but POSITION overrides
	// everything — the quad covers the screen from any camera).
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

// View-space distance (m) from the raw depth buffer value.
float linear_depth(vec2 uv) {
	float raw = texture(DEPTH_TEXTURE, uv).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	// OpenGL depth: 0 = near, 1 = far.
	float d = raw;
#else
	// Reverse-Z (Forward+/Mobile): 1 = near, 0 = far -> OpenGL form.
	float d = 1.0 - raw;
#endif
	// d = far / (far - near) * (1 - near / dist)  ->  dist:
	return camera_near / (1.0 - d * (camera_far - camera_near) / camera_far);
}

void fragment() {
	vec2 px = 1.0 / VIEWPORT_SIZE;
	float s = line_width_px;
	vec2 uv = SCREEN_UV;
	// Roberts cross: two diagonal finite differences of linearized depth.
	float z0 = linear_depth(uv + vec2(-px.x, -px.y) * s);
	float z1 = linear_depth(uv + vec2( px.x,  px.y) * s);
	float z2 = linear_depth(uv + vec2( px.x, -px.y) * s);
	float z3 = linear_depth(uv + vec2(-px.x,  px.y) * s);
	// Relative step (so a 5 cm gap reads the same at any distance).
	float diff0 = abs(z1 - z0) / max(z0, 0.01);
	float diff1 = abs(z3 - z2) / max(z2, 0.01);
	float edge = sqrt(diff0 * diff0 + diff1 * diff1);
	float is_edge = step(depth_threshold, edge);
	vec3 col = texture(SCREEN_TEXTURE, uv).rgb;
	ALBEDO = mix(col, line_color.rgb, is_edge * line_color.a);
	ALPHA = 1.0;
}
