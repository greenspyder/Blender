class_name ButtockSulco
extends RefCounted
## Menu V2 — sulco/nadegas legiveis na luz do jogo (frente 5,
## 2026-12-16). Diagnostico medido no GLB: o sulco geometrico ja
## existe (fundo 54-62 mm a frente das coroas em repouso), mas as
## normais gravadas da parede/coroa apontam todas para tras
## (0,-0,25,-0,9) — sem gradiente lateral a luz do jogo lava a
## divisao e le massa unica/sino fundido com a coxa.
## Campo analitico de repouso (molde buttock_boner_forma), pele +
## vestido, sem tocar osso/pose/peca/patch/canal:
## - normais das paredes giram para fora (gradiente do sulco);
## - AO suave so no fundo do sulco e na dobra inferior (oclusao da
##   fenda, nao escurecer a pele — regra vigente);
## - sulco aprofunda um pouco acima do anus, paredes abrem lateral,
##   coroas ganham volume posterior (massa de cima pendendo);
## - dobra inferior pinca (linha nadega x coxa) e o sino baixo
##   afunila, quebrando a fusao quadril-coxa de base/amazon/titjob.
## Centro baixo (|x|<4 cm, y<0,96) intocado: patch/anus/vagina e o
## engajamento solver medido na pele nao se movem.

# Frente 8: casaco/calcinha seguem o mesmo campo, senao a pele
# corrigida (coroas/paredes) vaza pela roupa (fenda/slits).
const FIELD_ROLES := ["body_011", "dress_001", "body_010", "panties_001"]
const DOSE := {
	"base": 1.0, "titjob": 1.0, "opening": 1.0, "amazon": 0.9,
	"ass": 0.7, "blow": 0.7, "cum": 0.7, "ride": 0.9, "boner": 0.65,
}

static func _gauss(v: float, c: float, s: float) -> float:
	var t := (v - c) / s
	return exp(-0.5 * t * t)

static func apply_to_model(model: Node3D, pose_id: String) -> int:
	if model == null:
		return 0
	if model.has_meta("buttock_sulco_applied"):
		return 0
	model.set_meta("buttock_sulco_applied", true)
	var dose: float = DOSE.get(pose_id, 0.8)
	var moved := 0
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var hit := false
		for role in FIELD_ROLES:
			if String(mi.name).contains(role):
				hit = true
		if not hit:
			continue
		moved += _field_mesh(mi, dose, pose_id)
	print("[ButtockSulco] %s dose %.2f: %d vertices" % [pose_id, dose, moved])
	return moved

static func _disp(v: Vector3, extra: float, dose: float) -> Dictionary:
	var ax := absf(v.x)
	if ax > 0.28 or v.y < 0.74 or v.y > 1.16:
		return {}
	# Esfera por banda (opening, Lucas insatisfeito cc2e6da):
	# centro (0,105; 0,935), raios 0,095x0,105 — perfil
	# sqrt(1-r2) da domo de verdade, nao gaussiana larga/slab.
	var er2 := pow((ax - 0.105) / 0.095, 2.0) + pow((v.y - 0.935) / 0.105, 2.0)
	var esfera_prof := sqrt(maxf(0.0, 1.0 - er2)) if er2 < 1.0 else 0.0
	# Face inferior (z>-0,02) so entra na opening dentro da
	# esfera: era o plano reto sob as bandas, fora do campo.
	var silhueta_extra := extra > 0.0 and ax > 0.045 and (
		(v.y > 0.76 and v.y < 0.985) or (v.y > 1.0 and v.y < 1.145))
	if v.z > -0.02 and not (extra > 0.0 and esfera_prof > 0.05 and v.z < 0.06) \
			and not silhueta_extra:
		return {}
	var sx := signf(v.x) if ax > 0.001 else 0.0
	var yband := smoothstep(0.80, 0.90, v.y) * (1.0 - smoothstep(1.08, 1.16, v.y))
	var post := clampf((-v.z - 0.02) / 0.09, 0.0, 1.0)
	var env := yband * post * dose
	if extra > 0.0:
		env = maxf(env, esfera_prof * yband * dose)
	if env < 0.01 and not silhueta_extra:
		return {}
	var d := Vector3.ZERO
	# Sulco: aprofunda so acima do anus (centro baixo intocado);
	# opening: longo e estreito, do anus ao topo das coroas.
	var sulco_y := smoothstep(0.84, 0.92, v.y) * (1.0 - smoothstep(1.08, 1.15, v.y))
	if extra > 0.0:
		sulco_y = smoothstep(0.940, 0.965, v.y) * (1.0 - smoothstep(1.02, 1.08, v.y))
	d.z += (0.010 + 0.028 * extra) * _gauss(v.x, 0.0, 0.026 - 0.010 * extra) \
		* smoothstep(0.90 - 0.06 * extra, 0.97 - 0.05 * extra, v.y) * (1.0 - smoothstep(1.10, 1.16, v.y))
	# Paredes abrem lateral (bandas partem, nunca afundam)
	d.x += sx * (0.009 + 0.021 * extra) * _gauss(ax, 0.058, 0.036 + 0.010 * extra) * yband
	# Coroas: volume posterior, massa de cima pendendo p/ baixo
	var coroa := _gauss(ax, 0.105 + 0.012 * extra, 0.055 + 0.020 * extra) * _gauss(v.y, 0.96 - 0.035 * extra, 0.085 + 0.025 * extra)
	d.z -= (0.010 + 0.020 * extra) * coroa
	d.x += sx * 0.018 * extra * coroa
	d.y -= 0.018 * extra * coroa
	if extra > 0.0:
		# Domo esferico: centro protrude, borda recolhe —
		# duas esferas separadas pelo sulco (ref 81).
		d.z -= 0.010 * esfera_prof
		d.x += sx * 0.010 * esfera_prof * ((ax - 0.105) / 0.095)
		# Fundo da esfera pende e arredonda (sem plano reto)
		d.y -= 0.020 * esfera_prof * maxf(0.0, (0.935 - v.y) / 0.105)
		d.z -= 0.010 * esfera_prof * maxf(0.0, (0.935 - v.y) / 0.105)
	d.y -= (0.007 + 0.010 * extra) * _gauss(ax, 0.14, 0.065) * _gauss(v.y, 0.93, 0.09)
	# Topo: prateleira plana arredonda caindo p/ os lados
	d.y -= 0.022 * extra * _gauss(ax, 0.125, 0.07) * _gauss(v.y, 1.065, 0.05)
	d.z -= 0.008 * extra * _gauss(ax, 0.125, 0.07) * _gauss(v.y, 1.04, 0.06)
	# Dobra inferior: pinca a linha nadega x coxa. Opening:
	# curva sob cada esfera (minimo em ax=0,105, sobe p/
	# centro e lateral, some no centro) — a reta antiga
	# lia linha horizontal atravessando a bunda.
	var dobra_y := 0.812 + extra * (1.50 * ax * ax - 0.012)
	var dobra := _gauss(v.y, dobra_y, 0.026) * _gauss(ax, 0.135, 0.075)
	if extra > 0.0:
		dobra_y = 0.808 + 1.35 * pow(ax - 0.105, 2.0)
		dobra = _gauss(v.y, dobra_y, 0.020) * _gauss(ax, 0.105, 0.068)
	d.z += (0.013 + 0.012 * extra) * dobra
	d.y += (0.004 + 0.007 * extra) * dobra
	# Sino baixo afunila: quadril nao funde com a coxa
	var sino := smoothstep(0.175, 0.255, ax) \
		* (1.0 - smoothstep(0.87, 0.97, v.y)) * smoothstep(0.75, 0.83, v.y)
	d.x -= sx * (0.016 + 0.016 * extra) * sino
	d *= env
	var e := Vector3.ZERO
	if extra > 0.0:
		# Silhueta fora do envelope post (ele zera nas laterais,
		# onde mora o sino): afunila sino, arredonda canto
		# superior, bojo lateral da banda e fundo curvo.
		e.x -= sx * 0.010 * smoothstep(0.14, 0.28, ax) \
			* (1.0 - smoothstep(0.86, 1.02, v.y)) \
			* smoothstep(0.74, 0.84, v.y)
		e.y -= 0.022 * _gauss(ax, 0.17, 0.07) * _gauss(v.y, 1.05, 0.07)
		e.x -= sx * 0.018 * _gauss(ax, 0.19, 0.06) * _gauss(v.y, 1.02, 0.09)
		e.z += 0.006 * _gauss(ax, 0.18, 0.06) * _gauss(v.y, 1.06, 0.055)
		e.x += sx * 0.008 * _gauss(ax, 0.16, 0.05) * _gauss(v.y, 0.93, 0.07)
		e.y += 0.007 * _gauss(ax, 0.11, 0.07) * _gauss(v.y, 0.815, 0.035)
		e.x -= sx * 0.016 * smoothstep(0.13, 0.24, ax) * _gauss(v.y, 1.09, 0.055)
		e.z += 0.005 * _gauss(ax, 0.12, 0.06) * _gauss(v.y, 0.80, 0.03)
	# Baixo da bunda (Lucas): nao duas asas retangulares unindo
	# as coxas; arco sob cada banda, canto externo/interno sobem
	# e recolhem, coxa alta alarga p/ divisao sutil.
	var low := 1.0 - smoothstep(0.865, 0.965, v.y)
	var outer_low := smoothstep(0.110, 0.210, ax)
	e.x -= sx * 0.046 * low * outer_low
	e.y += 0.038 * low * outer_low
	e.z += 0.024 * low * outer_low
	var inner_low := _gauss(ax, 0.058, 0.028)
	e.y += 0.010 * low * inner_low
	e.z += 0.008 * low * inner_low
	e.y -= 0.007 * _gauss(ax, 0.105, 0.038) * _gauss(v.y, 0.875, 0.038)
	var thigh_top := _gauss(ax, 0.145, 0.048) * _gauss(v.y, 0.835, 0.052)
	e.x += sx * 0.014 * thigh_top
	e.z += 0.006 * thigh_top
	# Topo/cintura: canto superior desce/recolhe, coroa em arco.
	var waist_top := _gauss(v.y, 1.072, 0.058)
	var outer_top := smoothstep(0.115, 0.225, ax)
	e.x -= sx * 0.020 * outer_top * waist_top
	e.y -= 0.018 * outer_top * _gauss(v.y, 1.052, 0.052)
	e.z += 0.014 * outer_top * waist_top
	var extra_env := smoothstep(0.035, 0.09, ax) * smoothstep(0.74, 0.83, v.y) \
		* (1.0 - smoothstep(1.07, 1.16, v.y)) * clampf((0.07 - v.z) / 0.14, 0.0, 1.0)
	d += e * extra_env * 0.9 * extra
	return {"d": d, "sx": sx, "ax": ax, "yband": yband, "coroa": coroa,
		"dobra": dobra, "esfera": esfera_prof, "sulco_y": sulco_y}

static func _field_mesh(mi: MeshInstance3D, dose: float, pose_id: String = "") -> int:
	# Opening (Lucas 2026-12-16): bunda nao lia redondinha igual
	# b1/81/V30 — slab larga plana, sulco fendinha, sino fundido.
	# Extra so nesta pose: coroas esfericas pendendo, sulco fundo
	# com paredes partindo lateral, dobra curva pinçada, sino fora.
	var extra := 1.0 if pose_id == "opening" else 0.0
	var mesh := mi.mesh as ArrayMesh
	if mesh == null:
		return 0
	var new_mesh := ArrayMesh.new()
	# Sem isto o morph "opening" (RELATIVE/delta) vira NORMALIZED
	# (absoluto) e a malha dobra de posicao ao abrir.
	new_mesh.blend_shape_mode = mesh.blend_shape_mode
	for b in mesh.get_blend_shape_count():
		new_mesh.add_blend_shape(mesh.get_blend_shape_name(b))
	var arm_bones := {}
	if mi.skin != null:
		# ARRAY_BONES indexa binds da Skin, nao o Skeleton3D.
		for bi in mi.skin.get_bind_count():
			var bn := String(mi.skin.get_bind_name(bi))
			if bn.contains("DEF-hand") or bn.contains("DEF-f_") or bn.contains("DEF-thumb") \
					or bn.contains("forearm") or bn.contains("upper_arm"):
				arm_bones[bi] = true
	var moved := 0
	for s in mesh.get_surface_count():
		var arrays: Array = mesh.surface_get_arrays(s)
		if arrays.is_empty():
			continue
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var smat_name := ""
		if mesh.surface_get_material(s) != null:
			smat_name = String(mesh.surface_get_material(s).resource_name)
		# Patch/canal moram na mesma malha: campo da bunda nao pode
		# deformar lobos/anel junto (loop 530b717).
		var skip_field := smat_name.contains("patch.mesh") or smat_name.contains("canal.") \
			or smat_name.contains("patch.interior")
		var field_mask := PackedByteArray()
		field_mask.resize(verts.size())
		var bone_ids := PackedInt32Array()
		var bone_ws := PackedFloat32Array()
		if arrays[Mesh.ARRAY_BONES] != null:
			bone_ids = arrays[Mesh.ARRAY_BONES]
		if arrays[Mesh.ARRAY_WEIGHTS] != null:
			bone_ws = arrays[Mesh.ARRAY_WEIGHTS]
		var cols := PackedColorArray()
		if arrays[Mesh.ARRAY_COLOR] != null:
			cols = arrays[Mesh.ARRAY_COLOR]
		var has_col := cols.size() == verts.size()
		# O importador descarta COLOR_0 das superficies skin.001
		# (medido 7f32365: cols=0 no Godot), entao o AO do sulco
		# nunca chegava a pele e a divisao lavava. Recria branco;
		# o albedo da pele multiplica e so a fenda escurece.
		if not has_col:
			var smat := mesh.surface_get_material(s)
			if smat != null and String(smat.resource_name).contains("skin.001"):
				cols.resize(verts.size())
				for ci in verts.size():
					cols[ci] = Color(1, 1, 1, 1)
				has_col = true
		for i in verts.size():
			if skip_field:
				break
			if bone_ids.size() >= (i + 1) * 4 and bone_ws.size() >= (i + 1) * 4:
				var arm_w := 0.0
				for k in 4:
					if arm_bones.has(bone_ids[i * 4 + k]):
						arm_w += bone_ws[i * 4 + k]
				if arm_w > 0.20:
					continue
			field_mask[i] = 1
			var v := verts[i]
			if absf(v.x) > 0.28 or v.y < 0.74 or v.y > 1.16:
				continue
			var r := _disp(v, extra, dose)
			if r.is_empty():
				continue
			var d: Vector3 = r["d"]
			var sx: float = r["sx"]
			var ax: float = r["ax"]
			var yband: float = r["yband"]
			var coroa: float = r["coroa"]
			var dobra: float = r["dobra"]
			var esfera_prof: float = r["esfera"]
			var sulco_y: float = r["sulco_y"]
			if d.length() > 0.0004:
				verts[i] = v + d
				moved += 1
			# Normais: parede gira p/ fora (gradiente), coroa p/ tras,
			# dobra p/ baixo. E o conserto principal do sulco lavado.
			if i < norms.size():
				var nn := norms[i]
				nn.x += sx * (0.62 + 0.78 * extra) * _gauss(ax, 0.040, 0.030) * yband * dose
				nn.z -= (0.30 + 0.35 * extra) * coroa * dose
				nn.y -= (0.45 + 0.40 * extra) * dobra * dose
				nn.y += 0.18 * _gauss(ax, 0.10, 0.06) * _gauss(v.y, 1.05, 0.06) * dose
				if extra > 0.0:
					# Normais esfericas por banda: radial do centro
					# da esfera, gradiente redondo na luz do jogo.
					nn.x += sx * 0.95 * esfera_prof * ((ax - 0.105) / 0.095 + 0.55)
					nn.y += 0.85 * esfera_prof * ((v.y - 0.935) / 0.105)
					nn.z -= 0.55 * esfera_prof
				norms[i] = nn.normalized()
			# AO da fenda (fundo do sulco + dobra), nao da pele
			if has_col:
				var ao := 1.0 - (0.30 + 0.06 * extra) * _gauss(v.x, 0.0, 0.036 - 0.026 * extra) * sulco_y * dose \
					- (0.18 - 0.04 * extra) * dobra * dose
				var c := cols[i]
				cols[i] = Color(c.r * ao, c.g * ao, c.b * ao, c.a)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = norms
		if has_col:
			arrays[Mesh.ARRAY_COLOR] = cols
		var blend_arrays: Array = mesh.surface_get_blend_shape_arrays(s)
		if mesh.blend_shape_mode == Mesh.BLEND_SHAPE_MODE_NORMALIZED and not skip_field:
			# Blend normalizado guarda posicao ABSOLUTA aberta: sem
			# aplicar o campo nela (nas coordenadas dela), a aberta
			# julgada ficava identica e so a fechada mudava.
			for b in blend_arrays.size():
				var ba: Array = blend_arrays[b]
				if ba[Mesh.ARRAY_VERTEX] != null:
					var bv: PackedVector3Array = ba[Mesh.ARRAY_VERTEX]
					for i in mini(bv.size(), field_mask.size()):
						if field_mask[i] == 1 and absf(bv[i].x) < 0.28 \
								and bv[i].y > 0.74 and bv[i].y < 1.16:
							var rr := _disp(bv[i], extra, dose)
							if not rr.is_empty():
								bv[i] += rr["d"]
					ba[Mesh.ARRAY_VERTEX] = bv
				if ba[Mesh.ARRAY_NORMAL] != null and norms.size() == verts.size():
					ba[Mesh.ARRAY_NORMAL] = norms
				blend_arrays[b] = ba
		new_mesh.add_surface_from_arrays(mesh.surface_get_primitive_type(s), arrays, blend_arrays)
		var ns := new_mesh.get_surface_count() - 1
		new_mesh.surface_set_material(ns, mesh.surface_get_material(s))
		var nm := mesh.surface_get_name(s)
		if nm != "":
			new_mesh.surface_set_name(ns, nm)
	mi.mesh = new_mesh
	return moved
