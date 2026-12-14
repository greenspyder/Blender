## Exportação/reimportação glTF (GLTFDocument), inventário, desvio de normal, render comparativo.
class_name MeshPipeline
extends RefCounted

const IMPORT_FLAG_FORCE_DISABLE_MESH_COMPRESSION := 64   # GLTFDocument.ImportFlags (docs 4.x)
const KEY_LIGHT := Vector3(-0.4, 0.5, 0.75)

var host: Node


func _init(p_host: Node) -> void:
	host = p_host


# ------------------------------------------------------------------ glTF
## Exporta com a cena dentro da árvore (transformações globais válidas) e a remove depois.
static func export_gltf(scene: Node, path: String) -> int:
	var tree := Engine.get_main_loop() as SceneTree
	var attached := false
	if not scene.is_inside_tree():
		tree.root.add_child(scene)
		attached = true
	var err := _export(scene, path)
	if attached:
		tree.root.remove_child(scene)
	return err


static func _export(scene: Node, path: String) -> int:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var err := doc.append_from_scene(scene, st)
	if err != OK:
		return err
	return doc.write_to_filesystem(st, path)


static func import_gltf(path: String, flags: int) -> Node:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var err := doc.append_from_file(path, st, flags)
	if err != OK:
		push_error("import falhou %s: %d" % [path, err])
		return null
	return doc.generate_scene(st)


# ------------------------------------------------------------------ inventário
static func inventory(scene: Node) -> Dictionary:
	var mats := {}
	var morphs := {}
	var has_normals := true
	var verts := 0
	for mi in ProcChar.find_meshes(scene):
		var mesh: Mesh = mi.mesh
		for s in mesh.get_surface_count():
			var m := mesh.surface_get_material(s)
			if mi.get_surface_override_material(s):
				m = mi.get_surface_override_material(s)
			var nm := m.resource_name if m else "<sem material>"
			var kind := "nenhum"
			if m is ShaderMaterial:
				kind = "shader"
			elif m is BaseMaterial3D:
				kind = "textura" if (m as BaseMaterial3D).albedo_texture else "cor"
			mats[nm] = kind
			var arr := mesh.surface_get_arrays(s)
			if arr[Mesh.ARRAY_NORMAL] == null or (arr[Mesh.ARRAY_NORMAL] as PackedVector3Array).is_empty():
				has_normals = false
			verts += (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		if mesh is ArrayMesh:
			for b in (mesh as ArrayMesh).get_blend_shape_count():
				morphs[String((mesh as ArrayMesh).get_blend_shape_name(b))] = true
	var bones := []
	var sk := ProcChar.find_skeleton(scene)
	if sk:
		for i in sk.get_bone_count():
			bones.append(sk.get_bone_name(i))
	bones.sort()
	var ml := mats.keys(); ml.sort()
	var mo := morphs.keys(); mo.sort()
	return {"materials": ml, "material_kind": mats, "morphs": mo, "bones": bones, "has_normals": has_normals,
		"vertices": verts}


static func inventory_diff(a: Dictionary, b: Dictionary) -> Array:
	var lost := []
	for k in ["materials", "morphs", "bones"]:
		for x in a[k]:
			if not (x in b[k]):
				lost.append("%s:%s" % [k, x])
	for nm in a["material_kind"]:
		if nm in b["material_kind"] and a["material_kind"][nm] != b["material_kind"][nm]:
			lost.append("material_tipo:%s %s->%s" % [nm, a["material_kind"][nm], b["material_kind"][nm]])
	if a["has_normals"] and not b["has_normals"]:
		lost.append("atributo:NORMAL")
	return lost


# ------------------------------------------------------------------ normais
static func _key(p: Vector3, uv: Vector2) -> String:
	return "%d_%d_%d_%d_%d" % [roundi(p.x * 1e4), roundi(p.y * 1e4), roundi(p.z * 1e4), roundi(uv.x * 1e5), roundi(uv.y * 1e5)]


## Desvio de normal por vértice, correspondência por posição+UV quantizados (normal mais próxima
## entre candidatos com a mesma chave, p/ normais divididas).
static func normal_deviation(src: Node, dst: Node, rotate_deg := 0.0, fraction := 0.0, rng_seed := 0) -> Dictionary:
	var table := {}
	for mi in ProcChar.find_meshes(src):
		for s in mi.mesh.get_surface_count():
			var a: Array = mi.mesh.surface_get_arrays(s)
			var P: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
			var U: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
			for i in P.size():
				var k := _key(P[i], U[i])
				if not table.has(k):
					table[k] = []
				table[k].append(N[i])
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	var angs := PackedFloat32Array()
	var unmatched := 0
	for mi in ProcChar.find_meshes(dst):
		for s in mi.mesh.get_surface_count():
			var a: Array = mi.mesh.surface_get_arrays(s)
			var P: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
			var U: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
			for i in P.size():
				var k := _key(P[i], U[i])
				if not table.has(k):
					unmatched += 1
					continue
				var n := N[i]
				if fraction > 0.0 and rng.randf() < fraction:   # injeção de degradação conhecida
					var ax := n.cross(Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1))).normalized()
					n = n.rotated(ax, deg_to_rad(rotate_deg))
				var best := 180.0
				for c in table[k]:
					best = minf(best, rad_to_deg(n.angle_to(c)))
				angs.append(best)
	var arr := Array(angs)
	arr.sort()
	var p99: float = arr[int(0.99 * (arr.size() - 1))] if arr.size() else -1.0
	var mx: float = arr[-1] if arr.size() else -1.0
	return {"p99_deg": p99, "max_deg": mx, "n": arr.size(), "sem_correspondencia": unmatched}


# ------------------------------------------------------------------ render
func render(scene: Node3D, res: int, center: Vector2, half: float, override: Material = null, lod_threshold := 1.0) -> Image:
	var vp := SubViewport.new()
	vp.size = Vector2i(res, res)
	vp.mesh_lod_threshold = lod_threshold
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_DISABLED
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	host.add_child(vp)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1, 1, 1)
	env.ambient_light_energy = 0.25
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	we.environment = env
	vp.add_child(we)
	var light := DirectionalLight3D.new()
	light.shadow_enabled = false
	vp.add_child(light)
	light.look_at_from_position(KEY_LIGHT.normalized(), Vector3.ZERO, Vector3.UP)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = half * 2.0
	cam.position = Vector3(center.x, center.y, 3.0)
	vp.add_child(cam)
	var parent := scene.get_parent()
	if parent:
		parent.remove_child(scene)
	vp.add_child(scene)
	var saved := {}
	if override:
		for mi in ProcChar.find_meshes(scene):
			saved[mi] = mi.material_override
			mi.material_override = override
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	for mi in saved:
		mi.material_override = saved[mi]
	vp.remove_child(scene)
	vp.queue_free()
	return img


static func box_down(img: Image, f: int) -> Image:
	var w := img.get_width() / f
	var o := Image.create_empty(w, w, false, Image.FORMAT_RGBA8)
	var inv := 1.0 / (f * f)
	for y in w:
		for x in w:
			var c := Color(0, 0, 0, 0)
			for dy in f:
				for dx in f:
					c += img.get_pixel(x * f + dx, y * f + dy)
			o.set_pixel(x, y, c * inv)
	return o


## Estatística de erro: p99 e máximo da média em janelas 8x8 (passo 4), em códigos 0-255.
static func err_stats(a: Image, b: Image) -> Dictionary:
	var W := a.get_width()
	var d := PackedFloat32Array()
	d.resize(W * W)
	var vals := []
	for y in W:
		for x in W:
			var ca := a.get_pixel(x, y)
			var cb := b.get_pixel(x, y)
			if ca.a < 0.999 or cb.a < 0.999:
				continue
			var e := maxf(absf(ca.r8 - cb.r8), maxf(absf(ca.g8 - cb.g8), absf(ca.b8 - cb.b8)))
			d[y * W + x] = e
			vals.append(e)
	vals.sort()
	var best := 0.0
	for y in range(0, W - 7, 4):
		for x in range(0, W - 7, 4):
			var s := 0.0
			for dy in 8:
				for dx in 8:
					s += d[(y + dy) * W + x + dx]
			best = maxf(best, s / 64.0)
	var p99: float = vals[int(0.99 * (vals.size() - 1))] if vals.size() else 0.0
	return {"p99_abs": p99, "max_local8": best}
