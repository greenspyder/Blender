## Bake de shader procedural para textura em espaço UV (SubViewport), padding por dilatação em
## passos de shader, canal alfa = cobertura+padding, autoteste de orientação e de codificação de cor.
class_name Baker
extends RefCounted

var host: Node   # nó na árvore onde os SubViewports são pendurados


func _init(p_host: Node) -> void:
	host = p_host


func _make_vp(size: int) -> SubViewport:
	var vp := SubViewport.new()
	vp.size = Vector2i(size, size)
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_DISABLED
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	vp.use_debanding = false
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	host.add_child(vp)
	return vp


func _env() -> WorldEnvironment:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.tonemap_exposure = 1.0
	env.glow_enabled = false
	we.environment = env
	return we


## Renderiza a malha em espaço UV. Retorna Image RGBA8 (RGB sRGB, A = cobertura).
func render_uv(mesh: ArrayMesh, res: int, flip_y: bool, calibration := false) -> Image:
	var vp := _make_vp(res)
	vp.add_child(_env())
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 4.0
	cam.position = Vector3(0, 0.5, 3)
	vp.add_child(cam)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/bake_uv.gdshader")
	mat.set_shader_parameter("flip_y", flip_y)
	mat.set_shader_parameter("calibration", calibration)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.extra_cull_margin = 16384.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	vp.add_child(mi)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	vp.queue_free()
	return img


## Padding: N passes de dilatação de 1 texel (ping-pong entre dois SubViewports 2D).
func dilate(img: Image, passes: int) -> Image:
	if passes <= 0:
		return img
	var res := img.get_width()
	var sh := load("res://shaders/dilate.gdshader") as Shader
	var cur := img
	for i in passes:
		var vp := _make_vp(res)
		vp.transparent_bg = true
		var rect := TextureRect.new()
		rect.texture = ImageTexture.create_from_image(cur)
		rect.size = Vector2(res, res)
		var mat := ShaderMaterial.new()
		mat.shader = sh
		mat.set_shader_parameter("src", rect.texture)
		rect.material = mat
		vp.add_child(rect)
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		cur = vp.get_texture().get_image()
		cur.convert(Image.FORMAT_RGBA8)
		vp.queue_free()
	return cur


## Autotestes: (1) leitura de linear 0.5 deve dar ~188 em sRGB8; (2) orientação: o centro do ponto
## de 16 mm deve cair escuro no atlas.
func self_test(mesh: ArrayMesh) -> Dictionary:
	var out := {}
	var cal := await render_uv(mesh, 256, true, true)
	var c := _first_covered(cal)
	out["calibracao_linear_0.5_lido_como_255"] = c.r8
	out["calibracao_ok_srgb"] = absi(c.r8 - 188) <= 2
	out["calibracao_ok_linear"] = absi(c.r8 - 128) <= 2
	var uv := ProcChar.uv_layout(0.16 / 0.13, 0.47, 0)
	for flip in [true, false]:
		var im := await render_uv(mesh, 512, flip)
		var px := im.get_pixelv(Vector2i(uv * 512.0))
		if px.get_luminance() < 0.2 and px.a > 0.5:
			out["flip_y"] = flip
			break
	return out


func _first_covered(img: Image) -> Color:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.5:
				return c
	return Color(0, 0, 0, 0)


func bake(mesh: ArrayMesh, res: int, padding: int, flip_y: bool) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var raw := await render_uv(mesh, res, flip_y)
	var padded := await dilate(raw, padding)
	padded.generate_mipmaps()   # mips gerados pelo Image (verificar: média em espaço de armazenamento sRGB)
	return {"image": padded, "raw": raw, "ms": Time.get_ticks_msec() - t0, "res": res, "padding": padding}


## Contaminação de costura: amostra o alfa (cobertura) nos mips 0..5 em pontos de borda de ilha.
static func seam_contamination(img: Image, edge_uvs: PackedVector2Array) -> Array:
	var out := []
	var cur := img.duplicate() as Image
	cur.clear_mipmaps()
	for k in 6:
		var w := cur.get_width()
		var worst := 0.0
		for uv in edge_uvs:
			var a := _bilinear_alpha(cur, uv)
			worst = maxf(worst, 1.0 - a)
		out.append(worst)
		if w <= 1:
			break
		cur = _half(cur)
	return out


static func _half(img: Image) -> Image:
	var w := img.get_width() / 2
	var o := Image.create_empty(w, w, false, Image.FORMAT_RGBAF)
	for y in w:
		for x in w:
			var c := (img.get_pixel(2 * x, 2 * y) + img.get_pixel(2 * x + 1, 2 * y)
				+ img.get_pixel(2 * x, 2 * y + 1) + img.get_pixel(2 * x + 1, 2 * y + 1)) * 0.25
			o.set_pixel(x, y, c)
	return o


static func _bilinear_alpha(img: Image, uv: Vector2) -> float:
	var R := img.get_width()
	var x := uv.x * R - 0.5
	var y := uv.y * R - 0.5
	var x0 := floori(x)
	var y0 := floori(y)
	var fx := x - x0
	var fy := y - y0
	var a := func(yy: int, xx: int) -> float: return img.get_pixel(clampi(xx, 0, R - 1), clampi(yy, 0, R - 1)).a
	return a.call(y0, x0) * (1 - fx) * (1 - fy) + a.call(y0, x0 + 1) * fx * (1 - fy) \
		+ a.call(y0 + 1, x0) * (1 - fx) * fy + a.call(y0 + 1, x0 + 1) * fx * fy
