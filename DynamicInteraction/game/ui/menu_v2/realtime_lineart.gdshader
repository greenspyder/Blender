// Menu V2 — real-time, view-dependent lineart for the pose stage.
//
// Screen-space outline from the DEPTH buffer (Roberts cross on
// linearized depth), computed every frame from the CURRENT view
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
// THIN-FEATURE SUPPRESSION (2026-12-09, lineart quality pass):
// a plain Roberts cross draws EVERY depth discontinuity, including
// the many 1-3 px wide hair strands in front of / around the face —
// they read as a black scribble, not as hair (diagnosed with
// diag_lineart.gd: the color render without lineart is clean, the
// edge-strength map shows the dense strand edges in the hair/face
// region). A real contour is a cliff: the depth step PERSISTS when
// sampled at a wider baseline. A thin strand is a bump: the depth
// returns to the same value on both sides a few pixels out. So each
// Roberts diagonal is measured twice — near (+/-line_width_px) and
// far (+/-line_width_px * far_factor) — and the edge is weighted by
// the persistence ratio far_diff / near_diff (smoothstep).
// Silhouettes and major occlusion edges (arm vs torso, leg vs leg)
// have persistence ~1 and are kept; hair strands have persistence
// ~0 and are dropped. The hair keeps its outer contour (the hair
// mass is wide), only the internal strand fringe is removed — like
// Blender's Line Art, which draws contours and marked edges, not
// every occlusion edge of every strand.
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
// 0.08 (2026-12-23): 0.04 drew black occlusion slits wherever a
// surface lay a few cm in front of another -- partner fingers on
// the thigh/buttock (cum perfil, opening) and buttock-fold slivers
// (cum tras) read as black shards, not contour. Silhouettes and
// real occlusion cliffs (step >> 8% of distance) still draw;
// shallow contact edges are left to shading, which already
// separates hand from skin by tone.
uniform float depth_threshold : hint_range(0.001, 0.2, 0.001) = 0.080;
// Far-sample baseline multiplier for the thin-feature persistence
// test: far samples sit at +/-line_width_px * far_factor. A feature
// thinner than ~2 * far_factor px reads as a bump, not a cliff.
uniform float far_factor : hint_range(1.5, 4.0, 0.5) = 2.0;
// Persistence range for the smoothstep: below persist_low the edge
// is a thin feature (suppressed), above persist_high it is a real
// contour (kept). Between, the weight ramps.
uniform float persist_low : hint_range(0.0, 1.0, 0.05) = 0.45; // Lucas 2026-12-16: sem furos — losango de profundidade na coxa suprimido
uniform float persist_high : hint_range(0.0, 1.0, 0.05) = 0.75;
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

// One Roberts diagonal along `dir` (unit diagonal, e.g. (1,1)).
// The near relative step (at +/-s) is weighted by persistence: the
// far relative step (at +/-S) divided by the near step. A real
// contour persists (ratio ~1); a thin strand vanishes (ratio ~0).
// Relative steps divide by the nearer depth (the visible surface).
float diag_edge(vec2 uv, vec2 px, vec2 dir, float s, float S) {
	float zn0 = linear_depth(uv - dir * px * s);
	float zn1 = linear_depth(uv + dir * px * s);
	float zf0 = linear_depth(uv - dir * px * S);
	float zf1 = linear_depth(uv + dir * px * S);
	float dn = abs(zn1 - zn0) / max(min(zn0, zn1), 0.01);
	float df = abs(zf1 - zf0) / max(min(zf0, zf1), 0.01);
	float persist = df / max(dn, 0.0001);
	return dn * smoothstep(persist_low, persist_high, persist);
}

void fragment() {
	vec2 px = 1.0 / VIEWPORT_SIZE;
	float s = line_width_px;
	float S = s * far_factor;
	vec2 uv = SCREEN_UV;
	// Roberts cross: two diagonal finite differences of linearized depth.
	float e0 = diag_edge(uv, px, vec2(1.0, 1.0), s, S);
	float e1 = diag_edge(uv, px, vec2(1.0, -1.0), s, S);
	// Relative step (so a 5 cm gap reads the same at any distance).
	float edge = sqrt(e0 * e0 + e1 * e1);
	float is_edge = step(depth_threshold, edge);
	vec3 col = texture(SCREEN_TEXTURE, uv).rgb;
	// 0.0.5au: outline width 0 ao redor dos olhos (prova do sandbox):
	// a parede do socket (tom rosado de sombra) tem gradiente de
	// profundidade ingreme e a lineart preenchia a asa/oval de preto.
	if (distance(col, vec3(0.74, 0.55, 0.51)) < 0.22) {
		is_edge = 0.0;
	}
	ALBEDO = mix(col, line_color.rgb, is_edge * line_color.a);
	ALPHA = 1.0;
}
