# render_server.gd — servidor de render para Godot 4.x (alvo: 4.7.2).
# NÃO TESTADO NESTE SANDBOX (Godot indisponível no container). Ver README §"O que não foi resolvido".
#
# Fala o mesmo protocolo do motor sintético, mas via TCP (uma linha JSON por mensagem),
# porque ler stdin em Godot é bloqueante. engine/godot_bridge.py traduz stdio <-> TCP,
# então a fila (renderq) não muda.
#
# ATENÇÃO: `--headless` usa o servidor de render "Dummy" e NÃO produz imagens.
# Em Linux sem monitor, rode com display virtual, p.ex.:
#   xvfb-run -a godot --path <proj> --rendering-method gl_compatibility res://render_server.tscn -- --port 47001
# (ou Vulkan via lavapipe). O processo fica vivo entre pedidos => import/cache quente.
extends Node3D

var _server := TCPServer.new()
var _peer: StreamPeerTCP = null
var _buf := ""
var _vp: SubViewport
var _cam: Camera3D
var _root: Node3D
var _busy := false

func _ready() -> void:
	var port := 47001
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--port" and i + 1 < args.size():
			port = int(args[i + 1])
	_vp = SubViewport.new()
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_vp.own_world_3d = true
	add_child(_vp)
	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_cam.size = 2.0                      # = WORLD_HEIGHT do manequim
	_cam.keep_aspect = Camera3D.KEEP_HEIGHT
	_vp.add_child(_cam)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	_vp.add_child(sun)
	_root = Node3D.new()
	_vp.add_child(_root)
	_server.listen(port, "127.0.0.1")
	print(JSON.stringify({"event": "listening", "port": port}))

func _process(_dt: float) -> void:
	if _peer == null and _server.is_connection_available():
		_peer = _server.take_connection()
		_send({"event": "ready", "engine_version": Engine.get_version_info()["string"], "pid": OS.get_process_id()})
	if _peer == null or _busy:
		return
	_peer.poll()
	var n := _peer.get_available_bytes()
	if n > 0:
		_buf += _peer.get_utf8_string(n)
	var nl := _buf.find("\n")
	if nl >= 0:
		var line := _buf.substr(0, nl)
		_buf = _buf.substr(nl + 1)
		var req = JSON.parse_string(line)
		if req is Dictionary:
			_busy = true
			await _handle(req)
			_busy = false

func _send(d: Dictionary) -> void:
	_peer.put_data((JSON.stringify(d) + "\n").to_utf8_buffer())

func _handle(req: Dictionary) -> void:
	if req.get("op") == "quit":
		get_tree().quit()
		return
	var t0 := Time.get_ticks_msec()
	# A ponte envia as primitivas já resolvidas (mesma fonte que o motor sintético).
	for c in _root.get_children():
		c.queue_free()
	var prims: Array = req["prims"]
	for i in prims.size():
		_add_capsule(prims[i], i + 1)
	var res := int(req.get("resolution", 256))
	_vp.size = Vector2i(res, res)
	var yaw := deg_to_rad(float(req["camera"].get("yaw", 0.0)))
	var el := deg_to_rad(float(req["camera"].get("elev", 5.0)))
	var dir := Vector3(sin(yaw) * cos(el), sin(el), cos(yaw) * cos(el))
	_cam.look_at_from_position(Vector3(0, 1.0, 0) + dir * 5.0, Vector3(0, 1.0, 0), Vector3.UP)
	_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var img := _vp.get_texture().get_image()
	var out: String = req["out"]
	var tmp := out + ".tmp"
	img.save_png(tmp)
	DirAccess.rename_absolute(tmp, out)   # escrita atômica (mesmo diretório)
	var sha := FileAccess.get_sha256(out)
	_send({"id": req.get("id"), "ok": true, "sha256": sha, "render_s": (Time.get_ticks_msec() - t0) / 1000.0})

func _add_capsule(p: Dictionary, id: int) -> void:
	var pa := Vector3(p["pa"][0], p["pa"][1], p["pa"][2])
	var pb := Vector3(p["pb"][0], p["pb"][1], p["pb"][2])
	var r := float(p["r"])
	var mi := MeshInstance3D.new()
	var length := pa.distance_to(pb)
	if length < 1e-5:
		var s := SphereMesh.new(); s.radius = r; s.height = 2 * r
		mi.mesh = s
	else:
		var cm := CapsuleMesh.new(); cm.radius = r; cm.height = length + 2 * r
		mi.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.86, 0.66, 0.52)
	mi.material_override = mat
	mi.set_meta("prim_id", id)
	_root.add_child(mi)
	mi.global_position = (pa + pb) * 0.5
	if length >= 1e-5:
		var up := (pb - pa).normalized()
		var ref := Vector3.FORWARD if absf(up.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT
		var x := up.cross(ref).normalized()
		mi.global_basis = Basis(x, up, x.cross(up))
