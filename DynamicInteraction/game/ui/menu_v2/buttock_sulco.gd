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
## Interruptor p/ sonda/render (antes/depois sem recompilar a pose).
static var enabled := true
const FIELD_ROLES := ["body_011", "dress_001", "body_010", "panties_001"]
## Perf S25: campo de repouso deterministico por malha+pose+dose;
## cache LRU pequeno evita reconstruir a malha a cada troca de pose.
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
const DOSE := {
	"base": 1.0, "titjob": 1.0, "opening": 0.38, "amazon": 0.9, # opening: so normais/AO do sulco, sem deslocar a casca boa
	"ass": 0.7, "blow": 0.7, "cum": 0.7, "ride": 0.9, "boner": 0.65,
}

static func _gauss(v: float, c: float, s: float) -> float:
	var t := (v - c) / s
	return exp(-0.5 * t * t)

# migra-v19 aresta coxa: o painel palido mora acima do envelope
# v17 (repouso y0,88-1,0, sob a dobra) e a normal da fonte ja e
# suave (1,3 graus vs vizinhos) — suavizar posicao rasgou a
# casca (losangos/rasgos, rejeitado). Envelope radial estende
# ate y1,02 com fade e forca maior so com THIGH_V19; sem ele,
# reproduz 403294a.
static func _thigh_blend(v: Vector3, nn: Vector3, dose: float,
		v19: float = 0.0) -> Vector3:
	var ax := absf(v.x)
	var y_top := 1.02 if v19 > 0.0 else 0.92
	if dose <= 0.0 or v.y <= 0.40 or v.y >= y_top \
			or ax <= 0.025 or ax >= 0.21 or v.z >= 0.04:
		return nn
	var env := smoothstep(0.40, 0.52, v.y) \
		* (1.0 - smoothstep(0.94 if v19 > 0.0 else 0.84, y_top, v.y)) \
		* smoothstep(0.025, 0.05, ax) \
		* (1.0 - smoothstep(0.17, 0.21, ax)) \
		* (1.0 - smoothstep(-0.01, 0.04, v.z))
	if env <= 0.01:
		return nn
	var radial := Vector3(signf(v.x) * (ax - 0.088),
		-0.10, v.z + 0.005).normalized()
	var k := clampf(0.55 * dose, 0.0, 0.85)
	if v19 > 0.0:
		k = clampf(0.55 * dose + 0.30 * v19, 0.0, 0.95)
	return nn.lerp(radial, k * env).normalized()

static func apply_to_model(model: Node3D, pose_id: String) -> int:
	if not enabled:
		return 0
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

static func _field_mesh(mi: MeshInstance3D, dose: float, pose_id: String = "") -> int:
	# Opening (Lucas 2026-12-16): bunda nao lia redondinha igual
	# b1/81/V30 — slab larga plana, sulco fendinha, sino fundido.
	# Extra so nesta pose: coroas esfericas pendendo, sulco fundo
	# com paredes partindo lateral, dobra curva pinçada, sino fora.
	var extra := 0.0 # extra opening removido: ondulava a fechada
	var mesh := mi.mesh as ArrayMesh
	if mesh == null:
		return 0
	var mesh_sig := _mesh_signature(mesh)
	# migra-v17 painel coxas: faceta diagonal grande lia placa
	# plana (sonda sulcooff: persiste, dono e a normal da coxa).
	# Normal radial do eixo da coxa quebra o plano em gradiente.
	# THIGH_V17=0 reproduz a1e2cf3; THIGH_V17_DOSE ajusta.
	var thigh_dose := 0.0
	if OS.get_environment("THIGH_V17") != "0" \
			and String(mi.name).contains("body_011"):
		thigh_dose = float(OS.get_environment("THIGH_V17_DOSE")) \
			if OS.get_environment("THIGH_V17_DOSE") != "" else 1.0
	# THIGH_V19=0 reproduz 403294a; THIGH_V19_DOSE ajusta.
	# migra-v32: aresta diagonal da coxa ainda legivel no zoom
	# opening/base; dose 1,6 funde o painel sem sujar (2,2 suja),
	# fita preta do cabelo e teto de dose (mesh5/6 renderizados
	# recuando/avancando: piora ou perde moldura frontal).
	# THIGH_V19_DOSE=1 reproduz f868789.
	var thigh19_dose := 0.0
	if OS.get_environment("THIGH_V19") != "0" \
			and String(mi.name).contains("body_011"):
		thigh19_dose = float(OS.get_environment("THIGH_V19_DOSE")) \
			if OS.get_environment("THIGH_V19_DOSE") != "" else 1.6
	var cache_key := "%s|%s|%s|%.6f|%.6f|%.6f" % [
		mesh_sig, String(mi.name), pose_id, dose, thigh_dose, thigh19_dose]
	if _mesh_cache.has(cache_key):
		var hit: Array = _mesh_cache[cache_key]
		if String(hit[0]) == mesh_sig:
			_mesh_cache.erase(cache_key)
			_mesh_cache[cache_key] = hit
			mi.mesh = hit[1] as ArrayMesh
			for s2 in mi.mesh.get_surface_count():
				var ov := mi.get_surface_override_material(s2)
				if ov is StandardMaterial3D and not (ov as StandardMaterial3D).vertex_color_use_as_albedo:
					var dm2 := (ov as StandardMaterial3D).duplicate() as StandardMaterial3D
					dm2.vertex_color_use_as_albedo = true
					mi.set_surface_override_material(s2, dm2)
			return int(hit[2])
		_mesh_cache.erase(cache_key)
	var new_mesh := ArrayMesh.new()
	# Sem isto o morph "opening" (RELATIVE/delta) vira NORMALIZED
	# (absoluto) e a malha dobra de posicao ao abrir.
	new_mesh.blend_shape_mode = mesh.blend_shape_mode
	for b in mesh.get_blend_shape_count():
		new_mesh.add_blend_shape(mesh.get_blend_shape_name(b))
	var moved := 0
	for s in mesh.get_surface_count():
		var arrays: Array = mesh.surface_get_arrays(s)
		if arrays.is_empty():
			continue
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var cols := PackedColorArray()
		if arrays[Mesh.ARRAY_COLOR] != null:
			cols = arrays[Mesh.ARRAY_COLOR]
		var has_col := cols.size() == verts.size()
		if not has_col and String(mi.name).contains("body_011"):
			# Importador descarta COLOR_0 da skin: sem recriar, o AO do
			# sulco nunca chega a pele (medido loop b26b9ab).
			cols.resize(verts.size())
			for ci in verts.size():
				cols[ci] = Color.WHITE
			has_col = true
		for i in verts.size():
			var v := verts[i]
			var ax := absf(v.x)
			if thigh_dose > 0.0 and i < norms.size():
				norms[i] = _thigh_blend(v, norms[i], thigh_dose, thigh19_dose)
			if thigh19_dose > 0.0 and has_col \
					and String(mi.name).contains("body_011"):
				# Painel palido plano sob a dobra: sombra de cor
				# suave funde no tom sombreado ao redor (normal
				# sozinha nao apaga a folha, folha v19).
				var panel := _gauss(ax, 0.125, 0.058) \
					* _gauss(v.y, 0.905, 0.075) \
					* clampf((-v.z - 0.01) / 0.06, 0.0, 1.0)
				if panel > 0.01:
					var pk := 1.0 - 0.13 * thigh19_dose * panel
					var pc := cols[i]
					cols[i] = Color(pc.r * pk, pc.g * pk * 0.99,
						pc.b * pk * 0.98, pc.a)
			if ax > 0.28 or v.y < 0.74 or v.y > 1.16:
				continue
			# Esfera por banda (opening, Lucas insatisfeito cc2e6da):
			# centro (0,105; 0,935), raios 0,095x0,105 — perfil
			# sqrt(1-r2) da domo de verdade, nao gaussiana larga/slab.
			var er2 := pow((ax - 0.105) / 0.095, 2.0) + pow((v.y - 0.935) / 0.105, 2.0)
			var esfera_prof := sqrt(maxf(0.0, 1.0 - er2)) if er2 < 1.0 else 0.0
			if pose_id == "opening" and has_col and String(mi.name).contains("body_011"):
				# Isolamento: a "chama palida" e pele atras do buraco
				# central do patch (fora do envelope post). Sombra
				# interior estreita so na opening, sem tocar canal.
				var inner := _gauss(v.x, 0.0, 0.006) \
					* smoothstep(0.832, 0.855, v.y) * (1.0 - smoothstep(0.865, 0.895, v.y))
				if inner > 0.01:
					var cc := cols[i]
					# R4: fenda escura estreita (ref 81), nao blob marrom —
					# lerp 0.96/0.24,0.07,0.08 lia mancha larga no zoom.
					cols[i] = cc.lerp(Color(0.30, 0.09, 0.10, cc.a), 0.72 * inner)
				# Crista palida do sulco (2026-12-23): a parede interna
				# convexa fecha sobre o fundo apresentado e le crista
				# clara no centro da opening (sonda sulcooff: persiste,
				# dono e a parede da malha surf0; relevo tem teto provado).
				# Camada cor: sombra rosada na parede alta do canyon
				# (repouso y0,95-1,10, z tras; sem gate z/y pintava coxa
				# interna — sonda vermelha), so opening: fechadas,
				# contato e frente/tras das outras poses intactos.
				# Folha: k0,55 sutil-claro, k0,80 sujo/largo, k0,68 final.
				var crest := _gauss(v.x, 0.0, 0.023) \
					* smoothstep(0.950, 0.985, v.y) * (1.0 - smoothstep(1.100, 1.145, v.y)) \
					* (1.0 - smoothstep(-0.05, 0.01, v.z))
				if crest > 0.01:
					var ccr := cols[i]
					cols[i] = ccr.lerp(Color(0.66, 0.42, 0.42, ccr.a), 0.68 * crest)
				# Sombra de contato sob os dedos na coroa: mao palida
				# flutuando vira mao pressionando (ref b1/81).
				var contato := _gauss(ax, 0.132, 0.034) * _gauss(v.y, 0.950, 0.044) \
					* clampf((-v.z - 0.06) / 0.08, 0.0, 1.0)
				if contato > 0.01:
					var ck := 1.0 - 0.08 * contato # malha58 sombra contato nao vira mancha na coxa
					var cc2 := cols[i]
					cols[i] = Color(cc2.r * ck, cc2.g * ck, cc2.b * ck, cc2.a)
			# Face inferior (z>-0,02) so entra na opening dentro da
			# esfera: era o plano reto sob as bandas, fora do campo.
			var lower_face := pose_id == "opening" and ax > 0.015 and ax < 0.24 \
				and v.y > 0.76 and v.y < 0.95 and v.z < 0.08
			if v.z > -0.02 and not lower_face and not (extra > 0.0 and esfera_prof > 0.05 and v.z < 0.06):
				continue
			var sx := signf(v.x) if ax > 0.001 else 0.0
			var yband := smoothstep(0.80, 0.90, v.y) * (1.0 - smoothstep(1.08, 1.16, v.y))
			var post := clampf((-v.z - 0.02) / 0.09, 0.0, 1.0)
			var env := yband * post * dose
			if extra > 0.0:
				env = maxf(env, esfera_prof * yband * dose)
			if env < 0.01 and not lower_face:
				continue
			var d := Vector3.ZERO
			# Sulco: aprofunda so acima do anus (centro baixo intocado);
			# opening: longo e estreito, do anus ao topo das coroas.
			var sulco_y := smoothstep(0.84, 0.92, v.y) * (1.0 - smoothstep(1.08, 1.15, v.y))
			if extra > 0.0:
				sulco_y = smoothstep(0.885, 0.925, v.y) * (1.0 - smoothstep(1.03, 1.10, v.y))
			d.z += (0.010 + 0.020 * extra) * _gauss(v.x, 0.0, 0.026 - 0.006 * extra) \
				* smoothstep(0.90 - 0.06 * extra, 0.97 - 0.05 * extra, v.y) * (1.0 - smoothstep(1.08, 1.15, v.y))
			# Paredes abrem lateral (bandas partem, nunca afundam)
			d.x += sx * (0.009 + 0.014 * extra) * _gauss(ax, 0.058, 0.036 + 0.010 * extra) * yband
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
			var dobra := _gauss(v.y, dobra_y, 0.052) * _gauss(ax, 0.135, 0.095) # perfil2: sigma dobrado, pinca estreita lia leque diagonal
			if pose_id == "opening":
				# Dobra curva sob cada banda (ref b1/81): sombra da
				# dobra quebra o plano triangular da face inferior.
				dobra = _gauss(v.y, 0.798 + 1.15 * pow(ax - 0.105, 2.0), 0.090) * _gauss(ax, 0.105, 0.095)
			if extra > 0.0:
				dobra_y = 0.808 + 1.35 * pow(ax - 0.105, 2.0)
				dobra = _gauss(v.y, dobra_y, 0.020) * _gauss(ax, 0.105, 0.068)
			d.z += (0.006 + 0.012 * extra) * dobra # perfil2 13->6mm
			d.y += (0.004 + 0.007 * extra) * dobra
			# Sino baixo afunila: quadril nao funde com a coxa
			var sino := smoothstep(0.175, 0.255, ax) \
				* (1.0 - smoothstep(0.87, 0.97, v.y)) * smoothstep(0.75, 0.83, v.y)
			d.x -= sx * (0.016 + 0.016 * extra) * sino
			d *= env
			if pose_id == "opening":
				d = Vector3.ZERO # sulco continuo suave: gradiente, nao geometria
			if extra > 0.0:
				# Silhueta fora do envelope post (ele zera nas laterais,
				# onde mora o sino): afunila sino, arredonda canto
				# superior, bojo lateral da banda e fundo curvo.
				d.x -= sx * 0.018 * smoothstep(0.14, 0.28, ax) \
					* (1.0 - smoothstep(0.86, 1.02, v.y)) \
					* smoothstep(0.74, 0.84, v.y)
				d.y -= 0.034 * _gauss(ax, 0.17, 0.07) * _gauss(v.y, 1.05, 0.07)
				d.x -= sx * 0.024 * _gauss(ax, 0.19, 0.06) * _gauss(v.y, 1.02, 0.09)
				d.x += sx * 0.016 * _gauss(ax, 0.16, 0.05) * _gauss(v.y, 0.93, 0.07)
				d.y += 0.014 * _gauss(ax, 0.11, 0.07) * _gauss(v.y, 0.815, 0.035)
				d.x -= sx * 0.020 * smoothstep(0.13, 0.24, ax) * _gauss(v.y, 1.09, 0.055)
				d.z += 0.010 * _gauss(ax, 0.12, 0.06) * _gauss(v.y, 0.80, 0.03)
			if d.length() > 0.0004:
				verts[i] = v + d
				moved += 1
			# Normais: parede gira p/ fora (gradiente), coroa p/ tras,
			# dobra p/ baixo. E o conserto principal do sulco lavado.
			if i < norms.size():
				var nn := norms[i]
				# opening: gradiente estreito no sulco; coroa/dobra
				# suaves p/ nao ler plano triangular largo no palco 3/4
				var wall_s := 0.024 if pose_id == "opening" else 0.038
				var soft := 0.45 if pose_id == "opening" else 1.0
				nn.x += sx * (0.62 + 0.85 * extra) * _gauss(ax, 0.038, wall_s) * yband * dose
				if lower_face:
					# Face inferior plana do morph lia triangulo: normal
					# radial da banda quebra o plano em gradiente redondo.
					# Envelope com fade em z/bordas: corte duro lia
					# diagonal reta no zoom (loop a14f316).
					var lw := _gauss(ax, 0.105, 0.26) * _gauss(v.y, 0.88, 0.26) \
						* (1.0 - smoothstep(-0.02, 0.12, v.z)) \
						* (1.0 - smoothstep(0.19, 0.24, ax)) \
						* smoothstep(0.74, 0.82, v.y) * (1.0 - smoothstep(0.90, 1.00, v.y))
					nn.x += sx * 0.10 * ((ax - 0.105) / 0.095) * lw
					nn.y += 0.10 * ((v.y - 0.935) / 0.105) * lw
					nn.z -= 0.05 * lw
				nn.z -= (0.30 + 0.35 * extra) * coroa * dose * soft
				nn.y -= ((0.04 if pose_id == "opening" else 0.18) + 0.40 * extra) * dobra * dose * soft # perfil2 0.45->0.18 # 0.0.5cd mancha coxa opening mais suave # malha58 dobra nao vira mancha na coxa
				nn.y += 0.10 * _gauss(ax, 0.10, 0.06) * _gauss(v.y, 1.05, 0.06) * dose
				if extra > 0.0:
					# Normais esfericas por banda: radial do centro
					# da esfera, gradiente redondo na luz do jogo.
					nn.x += sx * 0.95 * esfera_prof * ((ax - 0.105) / 0.095 + 0.55)
					nn.y += 0.85 * esfera_prof * ((v.y - 0.935) / 0.105)
					nn.z -= 0.55 * esfera_prof
				norms[i] = nn.normalized()
			# AO da fenda (fundo do sulco + dobra), nao da pele
			if has_col:
				var ao_k := 0.30 + 0.18 * extra
				var ao_s := 0.024
				var dobra_k := 0.08 + 0.02 * extra # perfil2 0.18->0.08
				if pose_id == "opening":
					# R4: AO central 0.55->0.35 — o disco interior do patch
					# (vcol salmao assado) lia blob marrom escuro; ref 81 e
					# parede rosada com fenda estreita.
					ao_k = 0.35
					ao_s = 0.013
					dobra_k = 0.0
				var ao := 1.0 - ao_k * _gauss(v.x, 0.0, ao_s) * sulco_y * dose \
					- dobra_k * dobra * dose
				var c := cols[i]
				c = Color(c.r * ao, c.g * ao, c.b * ao, c.a)
				cols[i] = c
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = norms
		if has_col:
			arrays[Mesh.ARRAY_COLOR] = cols
		var blend_arrays: Array = mesh.surface_get_blend_shape_arrays(s)
		if thigh_dose > 0.0:
			# Morph opening sobrescreve a normal base (diff opening
			# 0,000% sem isto): mesmo gradiente nas normais do blend.
			for ba in blend_arrays:
				if ba is Array and ba.size() > Mesh.ARRAY_NORMAL \
						and ba[Mesh.ARRAY_NORMAL] != null:
					var bn: PackedVector3Array = ba[Mesh.ARRAY_NORMAL]
					for i in mini(bn.size(), verts.size()):
						bn[i] = _thigh_blend(verts[i], bn[i], thigh_dose, thigh19_dose)
					ba[Mesh.ARRAY_NORMAL] = bn
		if pose_id == "opening":
			# O morph opening sobrescreve a normal base: sem girar a
			# normal do blend, o sulco some ao abrir (medido b26b9ab).
			for ba in blend_arrays:
				if ba is Array and ba.size() > Mesh.ARRAY_NORMAL and ba[Mesh.ARRAY_NORMAL] != null:
					var bn: PackedVector3Array = ba[Mesh.ARRAY_NORMAL]
					for i in mini(bn.size(), verts.size()):
						var v := verts[i]
						var ax := absf(v.x)
						var lower_face := ax > 0.015 and ax < 0.24 and v.y > 0.76 \
							and v.y < 0.95 and v.z < 0.08
						if ax > 0.28 or v.y < 0.74 or v.y > 1.16 or (v.z > -0.02 and not lower_face):
							continue
						var sx := signf(v.x) if ax > 0.001 else 0.0
						var yband := smoothstep(0.80, 0.90, v.y) * (1.0 - smoothstep(1.08, 1.16, v.y))
						var nn := bn[i]
						nn.x += sx * 0.62 * _gauss(ax, 0.038, 0.024) * yband * dose
						if lower_face:
							var lw := _gauss(ax, 0.105, 0.26) * _gauss(v.y, 0.88, 0.26) \
								* (1.0 - smoothstep(-0.02, 0.12, v.z)) \
								* (1.0 - smoothstep(0.19, 0.24, ax)) \
								* smoothstep(0.74, 0.82, v.y) * (1.0 - smoothstep(0.90, 1.00, v.y))
							nn.x += sx * 0.10 * ((ax - 0.105) / 0.095) * lw
							nn.y += 0.10 * ((v.y - 0.935) / 0.105) * lw
							nn.z -= 0.05 * lw
						bn[i] = nn.normalized()
					ba[Mesh.ARRAY_NORMAL] = bn
		new_mesh.add_surface_from_arrays(mesh.surface_get_primitive_type(s), arrays, blend_arrays)
		var ns := new_mesh.get_surface_count() - 1
		var mat: Material = mesh.surface_get_material(s)
		if has_col and mat is StandardMaterial3D and not (mat as StandardMaterial3D).vertex_color_use_as_albedo:
			var dm := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
			dm.vertex_color_use_as_albedo = true
			mat = dm
		new_mesh.surface_set_material(ns, mat)
		var nm := mesh.surface_get_name(s)
		if nm != "":
			new_mesh.surface_set_name(ns, nm)
	mi.mesh = new_mesh
	for s2 in new_mesh.get_surface_count():
		var ov := mi.get_surface_override_material(s2)
		if ov is StandardMaterial3D and not (ov as StandardMaterial3D).vertex_color_use_as_albedo:
			var dm2 := (ov as StandardMaterial3D).duplicate() as StandardMaterial3D
			dm2.vertex_color_use_as_albedo = true
			mi.set_surface_override_material(s2, dm2)
	_mesh_cache[cache_key] = [mesh_sig, new_mesh, moved]
	while _mesh_cache.size() > 8:
		_mesh_cache.erase(_mesh_cache.keys()[0])
	return moved
