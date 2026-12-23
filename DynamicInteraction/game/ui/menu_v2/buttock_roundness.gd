class_name ButtockRoundness
extends RefCounted
## Menu V2 — morphs de redondeza das nádegas por pose (Corpo Redondo).
##
## O defeito #1 (bunda quadrada, V-VAL-21): na traseira da `base` a
## silhueta da pelve mede redondeza XY 0,65 (Blender-fonte: 0,65 — o
## defeito e, na maior parte, propriedade da fonte, nao do delta;
## BUTTOCKS_FIX_REPORT.md §3) e o render le "cintura pinçada, quadril
## largo de topo quase reto e laterais retas — bloco, nao duas esferas".
## As poses curvadas ja leem redondas (ass/ride 0,81, boner 0,79).
##
## O morph e um deslocamento analitico dos vertices de repouso do GLB
## (espaco local da malha), aplicado UMA VEZ ao carregar a pose — o
## skinning por ossos carrega o deslocamento para a pose deformada
## (a mesma conta que a sonda Python faz: morph no `pos` antes do LBS).
## Nao re-exporta o GLB (o bake de forma do frame 2 nao e tocado) e nao
## muda nenhuma pose: so a malha de pele e as roupas, por pose, com
## peso proprio.
##
## Base (medida no GLB c03fbb8, 27.161 verts; morph_sweep_v3.py;
## os numeros sao os mesmos no c1e5cd9 e no 2fd5d1d a 0,01 — re-medidos
## apos cada rebase):
## - A "arco do topo": (0,3*sgn, 1, 0) * outer^2 * upper^2 — arredonda
##   a queda do topo na borda externa. Sozinho: redXY 0,65 -> 0,69,
##   subida do topo 0,64 -> 0,73, quadril +0,1% (30 mm max).
## - B "plenitude": (0,3*sgn, 0, -1) * back * mid — volume para tras
##   (perfil YZ). Efeito metrico pequeno (+0,01..0,02), julgado no render.
## - Regiao: uniao pelve/coxa (max dos pesos DEF-pelvis.L/R e
##   DEF-thigh.L/R), influencia = smoothstep(0,05 -> 0,50); fade acima
##   do topo da bochecha (nao alarga a cintura).
## - Campos normalizados para max 30 mm (UNIT_MAX_MM); o peso da pose
##   multiplica os dois (kA = kB = peso).
##
## Limites medidos (nao afrouxar): deslocamento max 30 mm; o morph NAO
## move hull/bbox de 0,65 para 0,78 — nenhum morph suave <= 30 mm faz
## isso (a metrica e dominada pela projecao da pose em pe, losango, e
## forca-la exigiria ~100 mm e quadril +31%: morph_sweep_v2). O que o
## morph move, provado por pose: redXY +0,01..+0,05, subida do topo
## +0,04..+0,09, cleft +3..+17 mm, quadril ~0 mm. O veredito final e o
## render antes/depois por pose.
##
## Pesos por pose (calibracao inicial, morph_v3_all_poses.json):
## ass/ride 0 (ja 0,81; peso cheio inverte a subida do topo e o plateau
## vai a 0,30); boner 0,25; base/amazon/blow 0,5 (plateau fica 0,10);
## cum 1,0 (plateau MELHORA 0,15 -> 0,10).

## Constantes medidas no GLB c03fbb8 (morph_v3_constants.json; o GLB
## c03fbb8 aprofunda a fenda — o 2fd5d1d ja arredondava a pelve no
## repouso, cheek equator 231 -> 245 mm por lado — e as constantes
## foram re-medidas nele: half_w 0,248, zback -0,129; os pesos por
## pose foram recalibrados e sao os mesmos nos tres GLBs).
const UNIT_MAX_MM := 0.030
const XC := 0.0
const HALF_W := 0.247588
const ZBACK := -0.128837
const A_RAW_MAX := 0.230956
const B_RAW_MAX := 0.999
## Por lado: centro (centroide da regiao), y_top/y_bot (percentis 95/5
## do Y), sign (para fora: L = -1, R = +1).
const SIDE_L := {"center": Vector3(-0.090226, 0.960714, 0.004845), "y_top": 1.145021, "y_bot": 0.722741, "sign": -1.0}
const SIDE_R := {"center": Vector3(0.089247, 0.960453, 0.004376), "y_top": 1.145283, "y_bot": 0.72288, "sign": 1.0}
const BONES_PELVIS := ["DEF-pelvis.L", "DEF-pelvis.R"]
const BONES_THIGH := ["DEF-thigh.L", "DEF-thigh.R"]
## Malhas que recebem o morph: pele + roupas (os papeis do perfil
## `hibana.tres`). A roupa TEM que acompanhar: a pele com morph sem a
## roupa faz clipping — a pele atravessa o vestido na traseira da
## `base` com roupa ON (manchas de pele maiores que o pre-existente).
## A mesma formula vale para a roupa (mesmo esqueleto, mesmos pesos):
## os vertices do vestido na regiao da pelve/coxa recebem o mesmo
## deslocamento que a pele, preservando a folga relativa.
# `body_010` (casaco) FORA: o casaco tem blend shape (`shortened`, D-N7)
# e o rebuild do morph corrompe a malha quando o blend esta ativo —
# o torso some no palco com `shortened=1.0` (o rebuild preserva as
# superficies/verts/blends no probe, mas o torso nao renderiza; sem o
# morph o casaco renderiza certo encurtado). O casaco e folgado (30-60
# mm da pele nas costas), entao a pele com morph nao o atravessa.
# `panties_001` SÓ nas poses em que ela cobre as nádegas (D-N7b,
# 2026-12-11): o rebuild corrompe os blend shapes da calcinha quando
# o `pulled_down` está ativo — com peso > 0 um delta uniforme de 5 cm
# vira um leque de ~1 m (`cum`/`blow`/`amazon`/`boner`) e o
# `pulled_down` original vira o balão sobre o torso; com o blend
# inativo (`base`, `pulled_down` = 0) o rebuild é seguro e a calcinha
# PRECISA dele: sem ele a pele com morph (+15 mm em `base`) atravessa
# a calcinha justa (6 mm) na traseira. Nas poses de `pulled_down`
# ativo a calcinha fica no meio da coxa, fora da região do morph, e
# os targets por pose (`pulled_down_*`) a posicionam. Mapa do
# guarda-roupa: `pose_stage.gd` PANTIES_PULLED_DOWN (base 0, resto 1).
const PANTIES_COVERED_POSES := ["base"]
const MORPH_ROLES := ["body_011", "dress_001", "panties_001"]

## Transicao coxa/cintura (nadegas6-base, 2026-12-15): campo
## complementar mascarado na casca posterior de repouso. O morph A/B
## nao toca abaixo do centro (mid->0 em y_bot, upper=0) nem acima de
## y_top (topfade): dobra/coxa em painel reto e cintura pinçada
## ficavam intactos. Termos: encher cintura (x fora + z tras),
## afunilar painel externo da coxa (x dentro crescente p/ baixo),
## preencher o corte sob a dobra (z tras, pico y~0,88) e arredondar
## a coroa baixa. So base/boner/amazon; ass/ride/cum/blow = 0.
const TRANSITION_WEIGHT := {
	"base": 0.0,
	"amazon": 0.25,
	"boner": 0.2,
}
## Dose da variante (1.0 = v1; v2 = 1.5 cintura/coxa).
const TRANS_DOSE := 1.0  # v2: doses nos termos

const POSE_WEIGHT := {
	"base": 0.2,
	"ass": 0.0,
	"ride": 0.0,
	"amazon": 0.2,
	"boner": 0.1,
	"cum": 0.4,
	"blow": 0.2,
}


## Aplica o morph da pose ao modelo. `weight_override >= 0` usa esse
## peso em vez do da tabela (sonda/render). Retorna quantos vertices
## foram deslocados. Nao faz nada quando o peso e 0 ou o modelo nao
## tem a malha de pele.
static func apply_to_model(model: Node3D, pose_id: String, weight_override: float = -1.0) -> int:
	var weight := weight_override
	if weight < 0.0:
		weight = float(POSE_WEIGHT.get(pose_id, 0.0))
	if weight <= 0.0 or model == null:
		return 0
	var moved := 0
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var hit := false
		for role in MORPH_ROLES:
			if String(mi.name).contains(role):
				# A calcinha só acompanha o morph nas poses em que cobre
				# as nádegas (blend inativo); nas poses de pulled_down
				# ativo o rebuild corrompe o blend (D-N7b).
				if role == "panties_001" and not (pose_id in PANTIES_COVERED_POSES):
					continue
				hit = true
				break
		if not hit:
			continue
		moved += _morph_mesh(mi, weight, float(TRANSITION_WEIGHT.get(pose_id, 0.0)))
	print("[ButtockRoundness] pose %s peso %.2f: %d vertices deslocados" % [pose_id, weight, moved])
	return moved


## Desloca os vertices de UMA malha (duplicada; o recurso do GLB nunca
## e modificado). Usa ARRAY_BONES/ARRAY_WEIGHTS da propria malha e os
## nomes de junta do Skin para achar pelve/coxa.
static func _morph_mesh(mi: MeshInstance3D, weight: float, trans_weight: float = 0.0) -> int:
	var skin: Skin = mi.skin
	if skin == null:
		push_warning("[ButtockRoundness] %s sem Skin, sem morph." % mi.name)
		return 0
	var joint_of_name := {}
	for j in skin.get_bind_count():
		joint_of_name[String(skin.get_bind_name(j))] = j
	var pelvis_joints: Array[int] = []
	var thigh_joints: Array[int] = []
	for b in BONES_PELVIS:
		if joint_of_name.has(b):
			pelvis_joints.append(int(joint_of_name[b]))
	for b in BONES_THIGH:
		if joint_of_name.has(b):
			thigh_joints.append(int(joint_of_name[b]))
	if pelvis_joints.is_empty() and thigh_joints.is_empty():
		push_warning("[ButtockRoundness] %s sem ossos de pelve/coxa no Skin." % mi.name)
		return 0
	var mesh := mi.mesh as ArrayMesh
	if mesh == null:
		return 0
	# Reconstruir a malha superficie a superficie (nao MeshDataTool:
	# commit_to_surface ANEXA uma superficie nova em vez de substituir
	# no 4.7.2 — o morph dobrava a malha a cada aplicacao: 4 -> 8 ->
	# 16 superficies, casca dupla). Preserva tipo primitivo, material,
	# nome e blend shapes de cada superficie; o Skin fica no
	# MeshInstance3D, nao na malha, e sobrevive a troca.
	var new_mesh := ArrayMesh.new()
	new_mesh.blend_shape_mode = mesh.blend_shape_mode # fonte-morph2026-12-23 RELATIVE do glTF: sem copiar, delta vira posicao absoluta e colapsa
	# Registrar os blend shapes ANTES das superficies: sem isto o
	# add_surface_from_arrays rejeita as matrizes de blend shape
	# ("p_blend_shapes.size() != blend_shapes.size()") e a superficie
	# some — a malha volta vazia. A `panties_001` (D-N7) e a primeira
	# malha de MORPH_ROLES com blend shape (`pulled_down`); sem este
	# registro o morph apagava a calcinha em toda pose com peso > 0.
	for b in mesh.get_blend_shape_count():
		new_mesh.add_blend_shape(mesh.get_blend_shape_name(b))
	var moved := 0
	for s in mesh.get_surface_count():
		var arrays: Array = mesh.surface_get_arrays(s)
		if arrays.is_empty():
			continue
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var verts_normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		var has_skinning := not bones.is_empty() and not weights.is_empty()
		for vi in verts.size():
			var w_pelvis := 0.0
			var w_thigh := 0.0
			if has_skinning:
				for k in 4:
					var w: float = weights[vi * 4 + k]
					if w <= 0.0:
						continue
					var j: int = bones[vi * 4 + k]
					if j in pelvis_joints:
						w_pelvis = maxf(w_pelvis, w)
					if j in thigh_joints:
						w_thigh = maxf(w_thigh, w)
			var infl := smoothstep(0.05, 0.5, maxf(w_pelvis, w_thigh))
			if infl <= 0.0 and trans_weight <= 0.0:
				continue
			var p: Vector3 = verts[vi]
			var side: Dictionary = SIDE_L if p.x < XC else SIDE_R
			var c: Vector3 = side["center"]
			var y_top: float = side["y_top"]
			var y_bot: float = side["y_bot"]
			var sgn: float = side["sign"]
			var half_h := (y_top - y_bot) * 0.5
			var outer: float = clampf(absf(p.x - XC) / HALF_W, 0.0, 1.0)
			outer *= outer
			var upper: float = smoothstep(c.y, y_top, p.y)
			upper *= upper
			var mid: float = clampf(1.0 - absf(p.y - c.y) / maxf(half_h, 0.001), 0.0, 1.0)
			var back: float = smoothstep(0.0, 0.6, clampf((c.z - p.z) / maxf(c.z - ZBACK, 0.001), 0.0, 1.0))
			var topfade: float = 1.0 - smoothstep(y_top, y_top + 0.03, p.y)
			var w_a: float = infl * outer * upper * topfade
			var w_b: float = infl * back * mid
			var raw_a := Vector3(0.3 * sgn * w_a, w_a, 0.0)
			var raw_b := Vector3(0.3 * sgn * w_b, 0.0, -w_b)
			var off: Vector3 = weight * UNIT_MAX_MM * (raw_a / A_RAW_MAX + raw_b / B_RAW_MAX)
			if trans_weight > 0.0:
				var toff := _transition_off(p, verts_normals[vi], infl, trans_weight)
				off += toff
			if off.length_squared() > 0.0:
				verts[vi] = p + off
				moved += 1
		# V3: normais ORIGINAIS (recalcular facetou/manchou na v2).
		arrays[Mesh.ARRAY_VERTEX] = verts
		new_mesh.add_surface_from_arrays(mesh.surface_get_primitive_type(s), arrays, mesh.surface_get_blend_shape_arrays(s))
		var ns := new_mesh.get_surface_count() - 1
		new_mesh.surface_set_material(ns, mesh.surface_get_material(s))
		var nm := mesh.surface_get_name(s)
		if nm != "":
			new_mesh.surface_set_name(ns, nm)
	mi.mesh = new_mesh
	return moved


## Campo de transicao (repouso, casca posterior nz<-0,15, |x|<0,20).
## infl = influencia pelve/coxa; cintura usa mascara propria (spine).
static func _transition_off(p: Vector3, n: Vector3, infl: float, tw: float) -> Vector3:
	# V2: mascara por POSICAO (metade posterior z<0,06), nao por
	# normal: os verts da silhueta lateral (painel/cintura) tem
	# nz~0 e a mascara v1 os excluía — imagem nao mudava.
	if p.z >= 0.06 or absf(p.x) >= 0.20 or p.y < 0.62 or p.y > 1.32:
		return Vector3.ZERO
	var ax := absf(p.x)
	var sgn := signf(p.x) if ax > 0.0005 else 0.0
	var shell := 1.0 - smoothstep(-0.02, 0.06, p.z)
	var d := Vector3.ZERO
	# Cintura: encher o pinçamento acima do quadril (y 1,08-1,28),
	# pico 1,17, banda lateral |x| 0,04-0,17. Fora + tras.
	var waist := smoothstep(1.06, 1.13, p.y) * (1.0 - smoothstep(1.22, 1.30, p.y)) \
		* smoothstep(0.03, 0.08, ax) * (1.0 - smoothstep(0.14, 0.19, ax))
	d.x += sgn * 0.024 * waist
	d.z += -0.009 * waist
	# Topo do quadril: recolher levemente o canto externo da
	# prateleira (y~1,04, |x|~0,17) p/ a silhueta virar arco.
	var shelf := exp(-pow((p.y - 1.04) / 0.045, 2.0)) \
		* smoothstep(0.12, 0.17, ax)
	d.x += -sgn * 0.012 * shelf
	# Dobra: preencher o corte sob a nadega (z tras), pico y 0,88,
	# centro de cada bochecha |x|~0,09; some no sulco e na lateral.
	var fold := exp(-pow((p.y - 0.88) / 0.055, 2.0)) \
		* exp(-pow((ax - 0.09) / 0.055, 2.0))
	d.z += -0.020 * fold
	d.y += -0.010 * fold
	# Coroa baixa: volume posterior y 0,94-1,02 (boner achatado).
	var lowcrown := exp(-pow((p.y - 0.97) / 0.05, 2.0)) \
		* exp(-pow((ax - 0.09) / 0.06, 2.0))
	d.z += -0.010 * lowcrown
	# Painel da coxa: afunilar o externo reto (x dentro), crescente
	# de y 0,92 ate 0,70, so banda lateral |x|>0,10.
	var panel := (1.0 - smoothstep(0.70, 0.92, p.y)) \
		* smoothstep(0.10, 0.15, ax) * smoothstep(0.58, 0.68, p.y)
	d.x += -sgn * 0.016 * panel
	# Coxa posterior media: arredondar (z tras leve) y 0,72-0,86.
	var thigh := exp(-pow((p.y - 0.79) / 0.06, 2.0)) \
		* exp(-pow((ax - 0.08) / 0.06, 2.0))
	d.z += -0.010 * thigh
	var mask := shell * tw * TRANS_DOSE
	# Cintura nao depende de infl (spine); resto exige pelve/coxa.
	return d * mask * clampf(maxf(infl, waist), 0.0, 1.0)


