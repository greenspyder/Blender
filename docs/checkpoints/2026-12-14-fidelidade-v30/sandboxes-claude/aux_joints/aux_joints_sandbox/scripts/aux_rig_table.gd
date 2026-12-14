extends RefCounted
## Tabela orientada a dados: junta -> auxiliares -> curva de resposta.
## Lida de JSON (data/aux_rig_table.json) para ser portável entre projetos e ferramentas.
## Para portar o padrão para outra junta: adicione uma entrada em "joints"; nenhum código muda.

const QU = preload("res://scripts/quat_util.gd")
const Cfg = preload("res://scripts/limb_config.gd")


## Uma regra = um osso auxiliar e como ele responde à pose do osso driver.
class AuxRule:
	var joint_name := ""
	var kind := ""                 # "volume_helper" | "twist_bone"
	var bone := ""
	var parent_bone := ""
	var driver_bone := ""
	var twist_axis := Vector3.UP
	var rest_offset := Vector3.ZERO
	var swing_fraction := 0.0
	var twist_fraction := 0.0
	var push_radius := 0.0
	# curva por ângulo de swing (graus)
	var curve_keys := PackedFloat64Array()
	var curve_push := PackedFloat64Array()
	var curve_scale := PackedFloat64Array()
	# RBF gaussiano sobre a direção do swing
	var has_rbf := false
	var rbf_sigma := 0.0           # rad
	var rbf_dirs := PackedVector3Array()
	var rbf_coef_push := PackedFloat64Array()
	var rbf_coef_scale := PackedFloat64Array()
	# escala radial do twist bone por ângulo de twist (graus)
	var twist_scale_keys := PackedFloat64Array()
	var twist_scale_vals := PackedFloat64Array()

	func rbf_eval(dir: Vector3) -> Vector2:
		var d := dir.normalized()
		var push := 0.0
		var sdelta := 0.0
		for i in rbf_dirs.size():
			var ang := acos(clampf(d.dot(rbf_dirs[i]), -1.0, 1.0))
			var phi := exp(-pow(ang / rbf_sigma, 2.0))
			push += phi * rbf_coef_push[i]
			sdelta += phi * rbf_coef_scale[i]
		return Vector2(push, sdelta)


var data: Dictionary = {}
var load_error := ""


func load_file(path: String = Cfg.TABLE_PATH) -> bool:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		load_error = "não abriu %s (%s)" % [path, error_string(FileAccess.get_open_error())]
		push_error(load_error)
		return false
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		load_error = "JSON inválido em %s" % path
		push_error(load_error)
		return false
	data = parsed
	return true


func _joint(name: String) -> Dictionary:
	for j in data.get("joints", []):
		if String(j.get("name", "")) == name:
			return j
	return {}


static func _v3(a) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


static func _f64(a) -> PackedFloat64Array:
	var out := PackedFloat64Array()
	for x in a:
		out.append(float(x))
	return out


## Posição (y de repouso, espaço do modelo) do k-ésimo twist bone: onde a distribuição u = k/(n+1).
static func twist_bone_y(k: int, n: int, zone: Vector2) -> float:
	var target := float(k) / float(n + 1)
	var lo := zone.x
	var hi := zone.y
	for _i in 60:
		var mid := 0.5 * (lo + hi)
		var t := clampf((mid - zone.x) / (zone.y - zone.x), 0.0, 1.0)
		if t * t * (3.0 - 2.0 * t) < target:
			lo = mid
		else:
			hi = mid
	return 0.5 * (lo + hi)


func twist_zone() -> Vector2:
	var tb: Dictionary = _joint("wrist").get("twist_bones", {})
	var z = tb.get("zone", [Cfg.TWIST_ZONE.x, Cfg.TWIST_ZONE.y])
	return Vector2(float(z[0]), float(z[1]))


func default_twist_count() -> int:
	var tb: Dictionary = _joint("wrist").get("twist_bones", {})
	return int(tb.get("count", 3))


## Gera a lista de regras para um rig com `n_twist` twist bones e (opcional) o helper do cotovelo.
func build_rules(n_twist: int, helper: bool) -> Array:
	var rules: Array = []
	var elbow := _joint("elbow")
	if helper and not elbow.is_empty():
		for a in elbow.get("aux", []):
			var r := AuxRule.new()
			r.joint_name = "elbow"
			r.kind = String(a.get("kind", "volume_helper"))
			r.bone = String(a["bone"])
			r.parent_bone = String(elbow["parent_bone"])
			r.driver_bone = String(elbow["driver_bone"])
			r.twist_axis = _v3(elbow.get("twist_axis", [0, 1, 0])).normalized()
			r.rest_offset = _v3(a.get("rest_offset", [0, 0, 0]))
			r.swing_fraction = float(a.get("swing_fraction", 0.0))
			r.twist_fraction = float(a.get("twist_fraction", 0.0))
			r.push_radius = float(a.get("push_radius", Cfg.RADIUS))
			var cv: Dictionary = a.get("curve", {})
			r.curve_keys = _f64(cv.get("keys", []))
			r.curve_push = _f64(cv.get("push", []))
			r.curve_scale = _f64(cv.get("scale", []))
			var rb: Dictionary = a.get("rbf", {})
			if not rb.is_empty():
				_setup_rbf(r, rb)
			rules.append(r)
	var wrist := _joint("wrist")
	if n_twist > 0 and not wrist.is_empty():
		var tb: Dictionary = wrist.get("twist_bones", {})
		var zone := twist_zone()
		var sc: Dictionary = tb.get("radial_scale_curve", {})
		for k in range(1, n_twist + 1):
			var r := AuxRule.new()
			r.joint_name = "wrist"
			r.kind = "twist_bone"
			r.bone = "T%d" % k
			r.parent_bone = String(wrist["parent_bone"])
			r.driver_bone = String(wrist["driver_bone"])
			r.twist_axis = _v3(wrist.get("twist_axis", [0, 1, 0])).normalized()
			# pivô relativo ao pai (D tem pivô em y=0 no modelo)
			r.rest_offset = Vector3(0.0, twist_bone_y(k, n_twist, zone), 0.0)
			r.twist_fraction = float(k) / float(n_twist + 1)
			r.twist_scale_keys = _f64(sc.get("keys", []))
			r.twist_scale_vals = _f64(sc.get("scale", []))
			rules.append(r)
	return rules


## Interpolação RBF: resolve Φ c = y uma vez na carga (Gauss com pivotamento parcial).
static func _setup_rbf(r: AuxRule, rb: Dictionary) -> void:
	r.rbf_sigma = deg_to_rad(float(rb.get("sigma_deg", 20.0)))
	r.rbf_dirs = PackedVector3Array()
	for d in rb.get("dirs", []):
		r.rbf_dirs.append(_v3(d).normalized())
	var n := r.rbf_dirs.size()
	if n == 0:
		return
	var y_push := _f64(rb.get("push", []))
	var y_scale := _f64(rb.get("scale_delta", []))
	# matriz aumentada n x (n+2): [Φ + 1e-9 I | push | scale]
	var m: Array = []
	for i in n:
		var row := PackedFloat64Array()
		row.resize(n + 2)
		for j in n:
			var ang := acos(clampf(r.rbf_dirs[i].dot(r.rbf_dirs[j]), -1.0, 1.0))
			row[j] = exp(-pow(ang / r.rbf_sigma, 2.0)) + (1e-9 if i == j else 0.0)
		row[n] = y_push[i]
		row[n + 1] = y_scale[i]
		m.append(row)
	for c in n:
		var piv := c
		var best := absf(m[c][c])
		for i in range(c + 1, n):
			var v := absf(m[i][c])
			if v > best:
				best = v
				piv = i
		if piv != c:
			var tmp = m[c]
			m[c] = m[piv]
			m[piv] = tmp
		var prow: PackedFloat64Array = m[c]
		for i in range(c + 1, n):
			var row: PackedFloat64Array = m[i]
			var f := row[c] / prow[c]
			if f == 0.0:
				continue
			for j in range(c, n + 2):
				row[j] -= f * prow[j]
			m[i] = row
	var cp := PackedFloat64Array()
	var cs := PackedFloat64Array()
	cp.resize(n)
	cs.resize(n)
	for i in range(n - 1, -1, -1):
		var row: PackedFloat64Array = m[i]
		var sp := row[n]
		var ss := row[n + 1]
		for j in range(i + 1, n):
			sp -= row[j] * cp[j]
			ss -= row[j] * cs[j]
		cp[i] = sp / row[i]
		cs[i] = ss / row[i]
	r.rbf_coef_push = cp
	r.rbf_coef_scale = cs
	r.has_rbf = true


## Custo de autoria por junta, contado a partir da própria tabela.
func authoring_cost(n_twist: int) -> Array:
	var out: Array = []
	var elbow := _joint("elbow")
	for a in elbow.get("aux", []):
		var cv: Dictionary = a.get("curve", {})
		var rb: Dictionary = a.get("rbf", {})
		out.append({
			"joint": "elbow", "bones": 1,
			"rules": 3,  # fração de swing, empurrão, escala radial
			"curve_keys": cv.get("keys", []).size() * 2,
			"rbf_poses": rb.get("dirs", []).size(),
		})
	out.append({"joint": "wrist", "bones": n_twist, "rules": 1, "curve_keys": 0, "rbf_poses": 0})
	return out
