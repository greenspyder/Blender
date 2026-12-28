class_name ButtockFlexion
extends RefCounted
## Menu V2 — divisão das nádegas na flexão (Corpo Redondo, frente C).
##
## Defeito: em ride/ass (flexão de quadril profunda) a vista posterior
## no eixo da pelve lê massa única lavada de branco (ombros/vale ~245,
## notch 0–10), sem divisão entre as bandas. A sonda da 1ª rodada
## (retomada-flexao-2026-12-15, variante I) provou a rota: campo
## SIMÉTRICO no espaço de repouso, carregado pelo skinning — o campo
## no quadro da pelve sobre a casca flexionada lê mancha assimétrica
## (a casca é dominada por uma coxa) e pose-space estreito faceta.
##
## Este módulo é a versão de jogo da sonda, no molde do
## buttock_roundness.gd: deslocamento analítico dos vértices de
## repouso, aplicado UMA VEZ ao carregar a pose, pele + roupa pelo
## mesmo campo (a roupa acompanha; sem isso a pele atravessa o tecido
## justo). Não re-exporta o GLB, não toca osso nem pose, peito H16
## intocado.
##
## Peso CONTÍNUO por flexão, não fixo por pose: swing médio das coxas
## (direção thigh→shin no quadro da pelve, DEF-spine) contra a
## direção de referência da pose base; peso = smoothstep(35°, 85°,
## swing). Na base o swing é ~0 → peso 0 → NENHUMA malha é
## reconstruída (zero regressão por construção, provado por diff de
## pixel na folha). Parede/coroa de cada lado usam o swing do próprio
## lado (a ass é assimétrica: um lado flexiona mais); sulco e oclusão
## centrais usam a média.
##
## Campo (variante I + anti-lavagem das coroas):
## - sulco gaussiano centrado x=0: +24 mm para dentro, sigma 40 mm;
## - paredes abrem lateral: ±14 mm em |x|≈65 mm;
## - coroas ganham volume posterior: −12 mm em |x|≈95 mm;
## - oclusão suave em cor de vértice acompanhando o sulco (0,34);
## - normais das paredes/coroas giradas para fora (fora do key/rim);
## - NOVO vs sonda: sombreamento local das coroas em cor de vértice
##   (até −18% no centro da coroa) + normal da coroa mais para fora
##   (0,70): na sonda as coroas clipavam em branco ~245 sob
##   rim+ambiente e a divisão lia só pelo sulco entre lóbulos
##   lavados, sem gradiente redondo. O sombreamento é local à coroa
##   (envelope do campo), não escurece o corpo.
## Envelope: y de repouso 0,72–1,34 (fade nas bordas), só casca
## posterior (normal z < −0,20, fade até −0,55), |x| < 0,24.
##
## Roupa: dress_001 acompanha sempre (geometria+normal; cor só se a
## malha já tiver ARRAY_COLOR). panties_001 só com blend inativo
## (base) — com pulled_down ativo o rebuild corrompe o blend
## (D-N7b, mesmo guarda do buttock_roundness.gd); nas poses de flexão
## a calcinha está afastada da região. body_010 (casaco) fora:
## blend `shortened` corrompe no rebuild e o casaco é folgado.
##
## Limite honesto: não resolve os buracos hachurados da dobra
## nádega×coxa (amazon/ass/boner, frente das explosões) — são
## rasgadura de skinning nas bandas de peso pelvis×thigh, território
## da malha fonte. Este campo desloca repouso; não muda pesos.

## Interruptor p/ sonda/render (antes/depois sem recompilar a pose).
static var enabled := true
## >= 0 força o peso (sonda); -1 = peso pelo swing medido.
static var weight_override := -1.0
## Perf S25: campo de repouso e deterministico por malha+pose+pesos;
## reutilizar a ArrayMesh processada evita reconstruir pele/roupa a
## cada troca de pose. LRU pequeno limita memoria retida.
static var _mesh_cache := {}

static func _mesh_signature(mesh: ArrayMesh) -> String:
	var parts := [str(mesh.get_surface_count()),
		str(mesh.get_blend_shape_count()),
		str(mesh.get_aabb().position), str(mesh.get_aabb().size)]
	for s in mesh.get_surface_count():
		parts.append(str(mesh.surface_get_array_len(s)))
		parts.append(str(mesh.surface_get_array_index_len(s)))
		parts.append(mesh.surface_get_name(s))
	for b in mesh.get_blend_shape_count():
		parts.append(String(mesh.get_blend_shape_name(b)))
	return "|".join(parts)

## Recalibracao rodada5 F1 (2026-12-15): o GLB ja carrega a divisao
## (secao dois-domos corrigida, edit_ass.py); a dose antiga somava
## sulco+AO por cima e reabria a cratera em ass/ride (peso 1).
## DEPTH 18->7mm, AO 0,26->0,10, normais de coroa 0,70->0,35.
const SWING_MIN_DEG := 12.0
const SWING_MAX_DEG := 45.0
## Direção thigh→shin no quadro da pelve na pose base (medida no
## palco, c7e9064; ver RELATORIO da frente). Swing = ângulo contra ela.
const REF_THIGH_DIR := Vector3(0.0, -0.714745, 0.699385)

const DEPTH := 0.0        # sulco, para dentro (+z de repouso)
const GROOVE_SIGMA := 0.024
const LAT := 0.0          # paredes abrem lateral
const WALL_X := 0.065
const WALL_SIGMA := 0.045
const CROWN := 0.006        # volume posterior das coroas (−z)
const CROWN_X := 0.095
const CROWN_SIGMA := 0.050
const AO := 0.0            # oclusão do sulco (cor de vértice)
const CROWN_SHADE := 0.0   # anti-lavagem local das coroas
const N_WALL := 0.30        # normal da parede para fora
const N_CROWN := 0.35       # normal da coroa para fora
const MAX_DISP := 0.100 # 0.0.5bh teto acompanha LOWARC # 0.0.5bg teto saturava LOWARC/BRIDGE
## Nadegas6 (2026-12-15, base 04eb8e2): ID pass posterior ride/ass
## (raycast offline sobre malha skinada do palco) mostrou a prateleira
## = banda sacral de repouso y 1,11-1,18 (peso coluna, z~-0,02,
## nz~-0,80) contra a coroa y 1,00-1,10 (transicao coxa 58-76%);
## residuo escuro = vale COLOR_0 0,74 (y 0,80-1,00, fora do piso da
## rodada5) x AO largo (sigma 40mm). Dose: sulco estreito (sigma
## 24mm), coroa mais cheia com forma em y, helper de transicao por
## peso de coxa (4*wt*(1-wt), maximo no 50/50 coluna x coxa), arco
## do topo sacral preenchendo o degrau, contra-escuro central na
## flexao. Tudo multiplicado pelo peso continuo do swing: base
## (swing ~0) continua sem reconstruir malha.
## Nadegas perfil 2026-12-23: doses de inflacao derrubadas (TOPARC
## 75->12mm, LOWARC 85->12mm, BRIDGE 40->10mm, squash/tuck ~80->15mm).
## Sonda esconder-elemento provou que o empilhamento virava
## prateleira/bico de perfil em ride/amazon/titjob; o arco de perfil
## agora mora na fonte (BUTT_ARC no bake, so z). Este campo fica leve:
## coroa + normais p/ divisao na flexao, sem mover silhueta.
## Perfil5 2026-12-23: doses pela metade (CROWN/BRIDGE/TOPARC/
## LOWARC 12/10->6/5mm) — bico amazon/blob ass/prateleira titjob
## menores no perfil, divisao tras mantida (folha flexhalf).
const BRIDGE := 0.005       # helper transicao coluna x coxa (-z)
const TOPARC := 0.006 # 0.0.5cr topo sacral em arco, sem prateleira       # arco do topo sacral (-z, y~1,14)
const TOPARC_X := 0.0     # abertura lateral do arco/cintura
const LIFT := 0.0          # contra-escuro do vale na flexao
const LOWARC := 0.006 # 0.0.5bh arco inferior mais cheio X travado # 0.0.5bf arco inferior mais cheio, X travado # 0.0.5be arco inferior cheio X travado # 0.0.5bd arco inferior mais cheio, X travado # 0.0.5bc arco inferior cheio X travado # 0.0.5bb arco inferior mais cheio, X travado      # 0.0.5ba arco inferior (bico baixo), so -z, X travado

const PANTIES_COVERED_POSES := ["base"]
const FIELD_ROLES := ["body_011", "dress_001", "panties_001"]


## Swing (graus) de cada coxa contra a referência da base, no quadro
## da pelve. Retorna {"l": float, "r": float, "mean": float,
## "dir_l": Vector3, "dir_r": Vector3} ou {} sem esqueleto/ossos.
static func measure_swing(skeleton: Skeleton3D) -> Dictionary:
	if skeleton == null:
		return {}
	var spine := skeleton.find_bone("DEF-spine")
	if spine < 0:
		return {}
	var pelvis_basis := skeleton.get_bone_global_pose(spine).basis.orthonormalized()
	var out := {}
	var total := 0.0
	var n := 0
	for side in ["L", "R"]:
		var thigh := skeleton.find_bone("DEF-thigh." + side)
		var shin := skeleton.find_bone("DEF-shin." + side)
		if thigh < 0 or shin < 0:
			continue
		var dir_world: Vector3 = skeleton.get_bone_global_pose(shin).origin \
			- skeleton.get_bone_global_pose(thigh).origin
		if dir_world.length() < 0.001:
			continue
		var dir_pelvis := (pelvis_basis.transposed() * dir_world).normalized()
		var dir_yz := Vector3(0.0, dir_pelvis.y, dir_pelvis.z).normalized()
		var deg := rad_to_deg(dir_yz.angle_to(REF_THIGH_DIR))
		out[side.to_lower()] = deg
		out["dir_" + side.to_lower()] = dir_pelvis
		total += deg
		n += 1
	if n == 0:
		return {}
	out["mean"] = total / n
	return out


static func weight_for_swing(swing_deg: float) -> float:
	return smoothstep(SWING_MIN_DEG, SWING_MAX_DEG, swing_deg)


## Aplica o campo ao modelo (pele + roupa). Peso 0 → não reconstrói
## malha nenhuma e retorna moved=0. Retorna
## {"weight", "swing", "moved"} p/ log/sonda.
static func apply_to_model(model: Node3D, skeleton: Skeleton3D, pose_id: String) -> Dictionary:
	var result := {"weight": 0.0, "swing": {}, "moved": 0}
	if not enabled or model == null:
		return result
	# 0.0.5az: so poses de flexao/perfil; base/opening/blow intactos
	# (frente/tras perfeitas, Lucas).
	if not (pose_id in ["ride", "ass", "amazon", "titjob", "cum"]):
		return result
	if model.has_meta("buttock_flexion_applied"):
		return result
	var swing := measure_swing(skeleton)
	result["swing"] = swing
	var w_mean := weight_override
	var w_l := weight_override
	var w_r := weight_override
	if w_mean < 0.0:
		if swing.is_empty():
			return result
		w_mean = weight_for_swing(float(swing["mean"]))
		w_l = weight_for_swing(float(swing.get("l", swing["mean"])))
		w_r = weight_for_swing(float(swing.get("r", swing["mean"])))
	# titjob ajoelhada: swing subestima a flexao do perfil (19 graus)
	if pose_id == "titjob":
		w_mean = maxf(w_mean, 0.65); w_l = maxf(w_l, 0.65); w_r = maxf(w_r, 0.65)
	# posespace2026-12-23: cum excluida lia prancha diagonal sem
	# corretivo; amazon swing 29,9 subestima (peso 0,56). Piso por pose.
	if pose_id == "cum":
		w_mean = maxf(w_mean, 0.90); w_l = maxf(w_l, 0.90); w_r = maxf(w_r, 0.90)
	if pose_id == "amazon":
		w_mean = maxf(w_mean, 0.85); w_l = maxf(w_l, 0.85); w_r = maxf(w_r, 0.85)
	result["weight"] = w_mean
	if w_mean <= 0.0 and w_l <= 0.0 and w_r <= 0.0:
		print("[ButtockFlexion] pose %s swing medio %.1f graus: peso 0, sem efeito" \
			% [pose_id, float(swing.get("mean", -1.0))])
		return result
	model.set_meta("buttock_flexion_applied", true)
	var moved := 0
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var role := ""
		for r in FIELD_ROLES:
			if String(mi.name).contains(r):
				role = r
				break
		if role == "":
			continue
		if role == "panties_001" and not (pose_id in PANTIES_COVERED_POSES):
			continue
		moved += _field_mesh(mi, w_mean, w_l, w_r, role == "body_011", pose_id)
	result["moved"] = moved
	print("[ButtockFlexion] pose %s swing L %.1f R %.1f medio %.1f graus, peso %.2f (L %.2f R %.2f): %d vertices" \
		% [pose_id, float(swing.get("l", -1.0)), float(swing.get("r", -1.0)),
			float(swing.get("mean", -1.0)), w_mean, w_l, w_r, moved])
	return result


## Campo numa malha (duplicada; o recurso do GLB nunca é modificado).
## `with_color`: cria ARRAY_COLOR branco se faltar (pele) p/ oclusão e
## sombreamento da coroa; roupa só usa cor se já tiver.
static func _field_mesh(mi: MeshInstance3D, w_mean: float, w_l: float, w_r: float, with_color: bool, pose_id: String = "") -> int:
	var mesh := mi.mesh as ArrayMesh
	if mesh == null:
		return 0
	var mesh_sig := _mesh_signature(mesh)
	var skin_parts: Array[String] = []
	if mi.skin != null:
		for bi in mi.skin.get_bind_count():
			skin_parts.append(String(mi.skin.get_bind_name(bi)))
	var skin_sig := "|".join(skin_parts)
	var cache_key := "%s|%s|%s|%s|%.6f|%.6f|%.6f|%s" % [
		mesh_sig, skin_sig,
		String(mi.name), pose_id, w_mean, w_l, w_r, str(with_color)]
	if _mesh_cache.has(cache_key):
		var hit: Array = _mesh_cache[cache_key]
		if String(hit[0]) == mesh_sig and String(hit[1]) == skin_sig:
			_mesh_cache.erase(cache_key)
			_mesh_cache[cache_key] = hit
			mi.mesh = hit[2] as ArrayMesh
			if bool(hit[4]):
				for s2 in mi.mesh.get_surface_count():
					var ov := mi.get_surface_override_material(s2)
					if ov is StandardMaterial3D \
							and not (ov as StandardMaterial3D).vertex_color_use_as_albedo:
						var dm2 := (ov as StandardMaterial3D).duplicate() as StandardMaterial3D
						dm2.vertex_color_use_as_albedo = true
						mi.set_surface_override_material(s2, dm2)
			return int(hit[3])
		_mesh_cache.erase(cache_key)
	var new_mesh := ArrayMesh.new()
	new_mesh.blend_shape_mode = mesh.blend_shape_mode # fonte-morph2026-12-23 RELATIVE do glTF: sem copiar, delta vira posicao absoluta e colapsa
	# Blend shapes registrados ANTES das superfícies (mesmo guarda do
	# buttock_roundness.gd: sem isto a superfície com blend some).
	for b in mesh.get_blend_shape_count():
		new_mesh.add_blend_shape(mesh.get_blend_shape_name(b))
	var moved := 0
	var touched_color := false
	for s in mesh.get_surface_count():
		var arrays: Array = mesh.surface_get_arrays(s)
		if arrays.is_empty():
			continue
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR] \
			if arrays[Mesh.ARRAY_COLOR] != null else PackedColorArray()
		var bidx: PackedInt32Array = arrays[Mesh.ARRAY_BONES] \
			if arrays[Mesh.ARRAY_BONES] != null else PackedInt32Array()
		var bw: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS] \
			if arrays[Mesh.ARRAY_WEIGHTS] != null else PackedFloat32Array()
		var per_vert := 0
		if verts.size() > 0 and bidx.size() >= verts.size():
			per_vert = bidx.size() / verts.size()
		var thigh_binds := {}
		if mi.skin != null:
			for bi in mi.skin.get_bind_count():
				if String(mi.skin.get_bind_name(bi)).begins_with("DEF-thigh"):
					thigh_binds[bi] = true
		var has_color := colors.size() == verts.size()
		if not has_color and with_color:
			colors.resize(verts.size())
			for ci in verts.size():
				colors[ci] = Color.WHITE
			has_color = true
		for vi in verts.size():
			var p: Vector3 = verts[vi]
			if absf(p.x) >= 0.24 or p.y <= 0.68 or p.y >= 1.28 or p.z >= 0.02:
				continue
			var n: Vector3 = norms[vi]
			if n.z >= -0.20:
				continue
			var env_base := smoothstep(0.72, 0.84, p.y) \
				* (1.0 - smoothstep(1.26, 1.40, p.y)) \
				* (1.0 - smoothstep(-0.55, -0.25, n.z))
			if env_base <= 0.001:
				continue
			var ax := absf(p.x)
			var sgn := signf(p.x) if ax > 0.0005 else 0.0
			# x<0 é o lado L do repouso (SIDE_L do roundness).
			var w_side := w_l if p.x < 0.0 else w_r
			var env_mean := env_base * w_mean
			var env_side := env_base * w_side
			var groove := exp(-pow(p.x / GROOVE_SIGMA, 2.0))
			var wall := exp(-pow((ax - WALL_X) / WALL_SIGMA, 2.0))
			var crown := exp(-pow((ax - CROWN_X) / CROWN_SIGMA, 2.0)) \
				* (0.45 + 0.55 * exp(-pow((p.y - 0.99) / 0.14, 2.0)))
			# Helper de transicao: volume onde coluna e coxa dividem o
			# vertice (a dobra que vira prateleira/cunha na flexao).
			var wt := 0.0
			if per_vert > 0:
				for k in per_vert:
					if thigh_binds.has(bidx[vi * per_vert + k]):
						wt += bw[vi * per_vert + k]
			var bridge := 4.0 * wt * (1.0 - wt)
			# Arco do topo: banda sacral y~1,14 desce em arco p/ a coroa
			# (sem degrau/prateleira) e abre a cintura pinçada.
			var toparc := exp(-pow((p.y - 1.12) / 0.23, 2.0)) \
				* exp(-pow((ax - 0.075) / 0.065, 2.0))
			# Arco inferior: enche o ombro abaixo da coroa (y~0,86)
			# p/ o perfil fechar em arco, sem bico pontudo embaixo.
			# So -z (profundidade), X travado: frente/tras preservadas.
			# 0.0.5cj arco largo sem bico
			var lowarc := exp(-pow((p.y - 0.88) / 0.20, 2.0)) \
				* exp(-pow((ax - 0.085) / 0.090, 2.0))
			# 0.0.5co janela em arco: deslocamento nasce/morre suave
			# no topo sacral e na dobra, sem prateleira nem bico
			var arc_win := pow(sin(PI * clampf((p.y - 0.68) / 0.60, 0.0, 1.0)), 1.15)
			var tuck := exp(-pow((p.y - 0.74) / 0.13, 2.0)) \
				* exp(-pow((ax - 0.085) / 0.090, 2.0))
			# 0.0.5cr vertical do corretivo: topo sacral desce em arco e
			# dobra inferior sobe (squash sentado), X travado frente/tras
			# nadega-fonte-morph2026-12-23: massa assimetrica cum/amazon
			# virou morph autorado na fonte GLB (nadega_massa, centro
			# baixo 0,94, x travado, sulco protegido; bake BUTT_MORPH).
			# Este campo fica leve (coroa/normais), sem dy/dz por pose:
			# corretivo runtime de uma pose tinha teto baixo. Contato
			# segue fisica runtime, nunca congelado.
			var d := Vector3(
				sgn * (LAT * wall + TOPARC_X * toparc) * env_side,
				(-0.015 * toparc + 0.015 * tuck) * env_side,
				(DEPTH * groove * env_mean - CROWN * crown * env_side \
				- BRIDGE * bridge * env_side - TOPARC * toparc * env_side - LOWARC * lowarc * env_side) * arc_win \
				+ 0.018 * tuck * env_side) # 0.0.5cv tuck moderado: dobra fecha em arco sem bico
			# 0.0.5co clamp suave: plato do clamp duro lia quadrado
			var dl := d.length()
			if dl > 0.0001:
				d = d * (MAX_DISP * tanh(dl / MAX_DISP) / dl)
			if d.length_squared() > 0.0:
				verts[vi] = p + d
				moved += 1
			# Normais para fora do centro: parede e coroa leem volume
			# em vez de clipar no rim; sulco gira p/ dentro.
			var rn := n
			rn.x += sgn * (N_WALL * wall + N_CROWN * crown) * env_side
			rn.y += clampf((p.y - 1.16) / 0.10, -1.0, 1.0) * 0.40 * toparc * env_side
			rn.z += 0.20 * N_WALL * groove * env_mean
			norms[vi] = n.lerp(rn.normalized(), clampf(maxf(env_mean, env_side), 0.0, 1.0)).normalized()
			if has_color:
				var f := (1.0 - AO * groove * env_mean) \
					* (1.0 - CROWN_SHADE * crown * env_side)
				# Contra-escuro: o vale COLOR_0 (0,74) gira p/ a camera
				# entre as pernas na flexao; levanta so o centro, so com
				# swing (na base o sulco escuro e a divisao correta).
				var lift := LIFT * exp(-pow(p.x / 0.045, 2.0)) * env_mean \
					* (1.0 - smoothstep(1.06, 1.22, p.y))
				if f < 0.999 or lift > 0.01:
					var c := colors[vi]
					var r := c.r * f
					var g := c.g * f
					var b := c.b * f
					colors[vi] = Color(r + (1.0 - r) * lift,
						g + (1.0 - g) * lift, b + (1.0 - b) * lift, c.a)
					touched_color = true
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = norms
		if has_color:
			arrays[Mesh.ARRAY_COLOR] = colors
		new_mesh.add_surface_from_arrays(mesh.surface_get_primitive_type(s), arrays,
			mesh.surface_get_blend_shape_arrays(s))
		var ns := new_mesh.get_surface_count() - 1
		var mat: Material = mesh.surface_get_material(s)
		if touched_color and mat is StandardMaterial3D \
				and not (mat as StandardMaterial3D).vertex_color_use_as_albedo:
			var dm := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
			dm.vertex_color_use_as_albedo = true
			mat = dm
		new_mesh.surface_set_material(ns, mat)
		var nm := mesh.surface_get_name(s)
		if nm != "":
			new_mesh.surface_set_name(ns, nm)
	mi.mesh = new_mesh
	# O palco põe material em surface override (aparência V30): sem
	# ligar a cor de vértice também nele, oclusão/sombreamento somem
	# (achado da sonda).
	if touched_color:
		for s2 in new_mesh.get_surface_count():
			var ov := mi.get_surface_override_material(s2)
			if ov is StandardMaterial3D \
					and not (ov as StandardMaterial3D).vertex_color_use_as_albedo:
				var dm2 := (ov as StandardMaterial3D).duplicate() as StandardMaterial3D
				dm2.vertex_color_use_as_albedo = true
				mi.set_surface_override_material(s2, dm2)
	_mesh_cache[cache_key] = [mesh_sig, skin_sig,
		new_mesh, moved, touched_color]
	while _mesh_cache.size() > 8:
		_mesh_cache.erase(_mesh_cache.keys()[0])
	return moved
