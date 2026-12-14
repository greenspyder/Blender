extends SceneTree
## Titjob squeeze v5 DIAG (underside+aducao+simetria+ciclo1.15Hz) base v4/v2 (scratch): pose B ajoelhada (depoisB, corretivos
## 0.499/0.300/0.699), peca penis.001 entre os seios (ponta na altura da
## ponta do seio), maos dele posadas no esqueleto masculino (DEF-f_* curl,
## grip) envolvendo a lateral do seio, squeeze = override DEF-breast
## medial+yaw+avanco+bulge guiado pela grossura (haste 42mm).
## Hide SOMENTE dress_001*/dress.001* + panties_001*/panties.001*;
## NUNCA body_010*/body.010*.
const OUT := "/home/hatch/workspace/scratch/titjob-squeeze-v27-2026-12-14/renders"
const DriverScript := preload("res://aux_driver.gd")
const SQ_DX := 0.009  # v22 canal medial: osso 9 + canal shader 6 (sweep max_local)  # v4: global reduzido + canal local shader 6mm
const SQ_DZ := 0.007  # v22 avanco domo
const SQ_DY := 0.002
const SQ_YAW := 0.0  # yaw era o culpado do max_local (sweep v3)
const SQ_BULGE := 1.030
var world: Node3D
var cam: Camera3D
var vp: SubViewport
var probe := {}
# ---- v4 canal local: shader gaussiano equivalente ao CPU medido ----
# dx global osso 6 + canal 6mm sigma45 em torno do eixo da peca, so na
# malha da pele (body_011*), tanh(x/12mm) evita salto na linha media.
# Replica medida em medir_v4.py: max_local 7,1 folga 0,5 clip 0.
var canal_mats: Array = []


func _find_skel(n: Node) -> Skeleton3D:
	if n is Skeleton3D: return n
	for c in n.get_children():
		var r := _find_skel(c)
		if r: return r
	return null

func _find_mesh(n: Node, out: Array) -> void:
	if n is MeshInstance3D: out.append(n)
	for c in n.get_children(): _find_mesh(c, out)

func _apply_dict(skel: Skeleton3D, path: String) -> int:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var applied := 0
	for bone_name in d.keys():
		var i := skel.find_bone(bone_name)
		if i < 0: continue
		var e: Dictionary = d[bone_name]
		var p: Array = e["pos"]; var r: Array = e["rot"]; var s: Array = e["scale"]
		skel.set_bone_pose_position(i, Vector3(p[0], p[1], p[2]))
		skel.set_bone_pose_rotation(i, Quaternion(r[0], r[1], r[2], r[3]).normalized())
		skel.set_bone_pose_scale(i, Vector3(s[0], s[1], s[2]))
		applied += 1
	return applied

func _bone_global(skel: Skeleton3D, bone_name: String) -> Vector3:
	var i := skel.find_bone(bone_name)
	return skel.global_transform * skel.get_bone_global_pose(i).origin

func _shot(path: String) -> void:
	for i in 6: await process_frame
	var img: Image = vp.get_texture().get_image()
	print("[render] ", path, " err=", img.save_png(path))

# ---- mao dele v20: bind autorado GLB (autorar_bind_v20.py, receita v19
# CMC/juntas/loops + polpa macia); warp CPU removido do render.
func _make_hand(side: String) -> Dictionary:
	# v20 BIND AUTORADO: carrega proj/maos_bind_v20.glb (autorar_bind_v20.py,
	# receita v19 CMC/juntas/loops + polpa macia). SEM warp CPU no render:
	# so placement. Frame/ancora/ponta vem de maos_bind_v20.json (sidecar).
	var holder := Node3D.new()
	holder.name = "HisHand_" + side
	var inst: Node3D = (load("res://maos_bind_v23.glb") as PackedScene).instantiate()
	var sidecar: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://../maos_bind_v23.json"))
	var info: Dictionary = sidecar["maos"][side]
	var mesh_node: Node3D = inst.get_node("HisHandBind_" + side)
	inst.remove_child(mesh_node)
	holder.add_child(mesh_node)
	var meshes: Array = []; _find_mesh(mesh_node, meshes)
	for mi_v in meshes:
		var mi := mi_v as MeshInstance3D
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.36, 0.23, 0.17)  # v21 mais escuro p/ compensar rim (dele escuro, nunca clarear)
		mat.roughness = 0.70  # v21 era 0.85 chapado: massa escura no perfil
		mat.metallic_specular = 0.40
		mat.rim_enabled = true  # v21 separacao de silhueta mao x casaco (body_010)
		mat.rim = 0.35
		mat.rim_tint = 0.6  # float 0-1 Godot4
		mi.set_surface_override_material(0, mat)
		mi.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))
	print("[bind_hand] ", side, " verts=", info["verts"], " tris=", info["tris"],
		" polpa=", info["polpa"], " cmc_deg=", info["cmc_angulo_deg"])
	var f: Array = info["frame_f"]; var w: Array = info["frame_w"]; var n: Array = info["frame_n"]
	var pa: Array = info["palm_anchor"]; var ft: Array = info["fingertip"]
	return {"holder": holder,
		"f": Vector3(f[0], f[1], f[2]), "w": Vector3(w[0], w[1], w[2]),
		"n": Vector3(n[0], n[1], n[2]), "wrist": Vector3.ZERO,
		"verts": int(info["verts"]), "curl_sign": 1.0,
		"palm_center": Vector3(pa[0], pa[1], pa[2]),
		"fingertip": Vector3(ft[0], ft[1], ft[2]), "tip_spread_mm": 0.0}

func _place_hand(h: Dictionary, side_sign: float, squeeze: bool, bob: float = 0.0, press: float = 0.0) -> void:
	# v4: alvo = CENTRO DA PALMA sob o seio (nao pulso). Palma baixo-lateral
	# cupando: normal da palma p/ cima-medial-tras, dedos medial-cima-frente
	# enrolando a frente inferior do seio. Nomeacao espelhada: mao "L" dele
	# no lado x+ da tela (POV), "R" no x- (declarado no relatorio).
	var s := side_sign
	# v22 CAUSA-RAIZ placa v21: f_des/palm_des quase paralelos -> ortogonalizacao
	# jogava a palma p/ tras (dorso frontal = placa, dedos retos no ar).
	# Agora dedos mediais tangentes ao underside + palma p/ cima-medial-tras
	# (quase perpendiculares): mao sob o domo, dedos enrolam p/ frente-medial,
	# polegar (-w) sobe na frente em oposicao.
	var f_des := Vector3(-s * 0.82, -0.02, 0.42).normalized()  # v23 dedos deitados frente-medial
	var palm_des := Vector3(-s * 0.38, 0.74, 0.06)  # v23 palma pressiona medial-cima  # iter2 roll: polegar nao espiga vertical.normalized()
	var n_des := (-palm_des - f_des * (-palm_des).dot(f_des)).normalized()  # dorso = +n local
	var w_des := n_des.cross(f_des).normalized()
	n_des = f_des.cross(w_des).normalized()
	if s < 0.0:
		# v18 CAUSA-RAIZ assimetria x-: geometria R em coords de frame e
		# (f,w,-n) da L; sem este flip o placement x- fica girado 180 graus
		# em torno de f_des vs o espelho (palma/dorso e polegar trocados =
		# pa + espigao lateral). Flip w/n = rotacao propria que espelha.
		w_des = -w_des
		n_des = -n_des
	var local := Basis(h["f"], h["w"], h["n"])
	var desired := Basis(f_des, w_des, n_des)
	var holder: Node3D = h["holder"]
	holder.basis = desired * local.transposed()
	holder.scale = Vector3.ONE * 1.00  # v22 mao dele maior, envolve o domo  # v11 simetrico (v10 x- 0.88 = fina)
	var zoff := 0.010  # v11 simetrico (v10 +28/-12mm jogava x- p/ tras)
	var target := Vector3(s * 0.104, 0.622 + bob, 0.170 + zoff)  # CONTACT
	if squeeze:
		# v23 mao pressiona com a dose: D0 encosta, D1 empurra 16mm medial + 18 cima
		target = Vector3(s * (0.104 - 0.016 * press), 0.622 + 0.018 * press + bob, 0.172 + zoff + 0.004 * press)
	holder.position = target - holder.basis * h["palm_center"]
	print("[place] s=", s, " squeeze=", squeeze, " palm_target=", target,
		" wrist_world=", holder.position, " fingertip_world=", holder.position + holder.basis * h["fingertip"])


# ---- v6 bracos dela: IK dois ossos, cotovelo plantado (polo lateral-tras-baixo),
# maos empilhadas na haste como V30 f083, grip dedos medial-frente + curl.
# Mao dela propria no esqueleto (DEF-*), nunca flutuante. Overrides globais
# rigidos por segmento; dedos .02/.03 com curl extra em torno do eixo de spread.
func _arc_basis(from_dir: Vector3, to_dir: Vector3) -> Basis:
	var f := from_dir.normalized(); var t := to_dir.normalized()
	var axis := f.cross(t)
	if axis.length() < 0.0001:
		return Basis.IDENTITY
	return Basis(axis.normalized(), acos(clampf(f.dot(t), -1.0, 1.0)))


# ---- v10 palma dela ESCULPIDA (loft autorado, especificacao de bind):
# cunha pulso->knuckles, tenar+hipotenar, oco palmar, vinco tenar em
# sulco geometrico, pads na base dos dedos, dorso com knuckles. Substitui
# os 2 elipsoides-ovais do v9. Dedos continuam os dela no esqueleto.
func _gauss2(u: float, v: float, cu: float, cv: float, su: float, sv: float) -> float:
	return exp(-pow((u - cu) / su, 2.0) - pow((v - cv) / sv, 2.0))

func _sculpt_palm(W: Vector3, f: Vector3, w: Vector3, n: Vector3, side: String) -> MeshInstance3D:
	# base esferica esculpida: cunha pulso->knuckles, tenar/hipotenar,
	# oco palmar, vinco tenar, pads; volume redondo (loft lia papel)
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.0
	sm.radial_segments = 40
	sm.rings = 24
	var arr: Array = sm.surface_get_arrays(0)
	var src: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var verts := PackedVector3Array()
	var cols := PackedColorArray()
	var center := W + f * 0.030 - n * 0.010
	var sgn_p := 1.0 if side == "L" else -1.0  # tenar no lado do polegar
	for p0 in src:
		var u := (p0.x * 0.5 + 0.5) * 0.064  # v12 64mm pulso->knuckles (v11 68 ovo)
		var taper := 0.62 + 0.42 * sin(PI * clampf(u / 0.064, 0.0, 1.0) * 0.85)  # pulso estreito, cunha
		var v := p0.y * 0.024 * taper
		var z := p0.z * 0.0095 * (0.70 + 0.38 * sin(PI * clampf(u / 0.064, 0.0, 1.0)))
		# arcos de cupping: transversal + longitudinal (palma nao e placa nem ovo)
		z -= 0.30 * v * v / 0.024 * signf(p0.z if absf(p0.z) > 0.01 else 1.0) * 0.35
		if p0.z > 0.0:  # face palmar: tenar/hipotenar/oco/vincos profundos legiveis
			z += 0.0062 * _gauss2(u, v, 0.016, -sgn_p * 0.012, 0.015, 0.010)  # tenar
			z += 0.0050 * _gauss2(u, v, 0.032, sgn_p * 0.015, 0.018, 0.009)   # hipotenar
			z -= 0.0046 * _gauss2(u, v, 0.038, 0.0, 0.016, 0.011)             # oco palmar
			for pv in [-0.017, -0.006, 0.006, 0.017]:
				z += 0.0028 * _gauss2(u, v, 0.056, pv, 0.008, 0.0055)  # pads base dedos
			var vc := -sgn_p * 0.019 + sgn_p * 0.55 * maxf(u - 0.004, 0.0)
			var win := smoothstep(0.003, 0.012, u) * (1.0 - smoothstep(0.040, 0.052, u))
			z -= 0.0032 * exp(-pow((v - vc) / 0.0022, 2.0)) * win  # vinco tenar
			# vincos transversais proximal/distal
			z -= 0.0022 * exp(-pow((u - 0.044 + 0.25 * v * sgn_p) / 0.0024, 2.0)) * (1.0 - smoothstep(0.012, 0.020, absf(v)))
			z -= 0.0020 * exp(-pow((u - 0.054 + 0.18 * v * sgn_p) / 0.0022, 2.0)) * (1.0 - smoothstep(0.012, 0.020, absf(v)))
		else:  # dorso: achatado + knuckles + sulcos metacarpais (fim do ovo liso)
			z *= 0.44
			for pv in [-0.017, -0.006, 0.006, 0.017]:
				z -= 0.0052 * _gauss2(u, v, 0.058, pv, 0.007, 0.005)  # knuckle
				z += 0.0028 * _gauss2(u, v, 0.038, pv, 0.020, 0.0035)  # sulco entre metacarpos
			z -= 0.0028 * _gauss2(u, v, 0.014, -sgn_p * 0.011, 0.014, 0.010)  # massa tenar dorsal
		var u2 := u
		if u2 > 0.052: u2 = 0.052 + (u2 - 0.052) * 0.50  # extremidade distal achatada (knuckles), sem ovo
		if u2 < 0.010: u2 = 0.010 - (0.010 - u2) * 0.55  # pulso achatado
		verts.append(center + f * (u2 - 0.030) + w * v + n * z)
		var shade := 1.0
		if p0.z > 0.0:
			shade -= 0.16 * _gauss2(u, v, 0.038, 0.0, 0.016, 0.011)  # oco
			var vc2 := -sgn_p * 0.019 + sgn_p * 0.55 * maxf(u - 0.004, 0.0)
			shade -= 0.20 * exp(-pow((v - vc2) / 0.0022, 2.0)) * smoothstep(0.003, 0.012, u) * (1.0 - smoothstep(0.040, 0.052, u))
			shade -= 0.13 * exp(-pow((u - 0.044 + 0.25 * v * sgn_p) / 0.0024, 2.0))
			shade -= 0.13 * exp(-pow((u - 0.054 + 0.18 * v * sgn_p) / 0.0022, 2.0))
		else:
			for pv2 in [-0.017, -0.006, 0.006, 0.017]:
				shade -= 0.14 * _gauss2(u, v, 0.038, pv2, 0.020, 0.0035)  # sulcos dorsais
		cols.append(Color(0.87 * shade, 0.72 * shade, 0.60 * shade))
	var norms := PackedVector3Array()
	norms.resize(verts.size())
	for t in range(0, idx.size(), 3):
		var cr: Vector3 = (verts[idx[t + 1]] - verts[idx[t]]).cross(verts[idx[t + 2]] - verts[idx[t]])
		for e in 3:
			norms[idx[t + e]] += cr
	for i in norms.size():
		norms[i] = norms[i].normalized() if norms[i].length() > 1e-9 else n
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = Color(1, 1, 1)
	mat.roughness = 0.72
	am.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.name = "BindPalmSculpt_" + side
	mi.mesh = am
	mi.custom_aabb = AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4))
	print("[bind_palm_sculpt] ", side, " verts=", verts.size(), " tris=", idx.size() / 3,
		" v12 cunha 64x48x19 tenar/hipotenar/oco/vincos + dorso achatado knuckles/sulcos")
	return mi

# ---- v10 underside: subdivisao midpoint 1 nivel da body_011 (aresta/2,
# spec bind aresta<=20mm = 2 niveis na reconstrucao; aqui 1 nivel prova o
# vinco estreito sem estourar llvmpipe). Preserva skin/blendshapes/uv.
func _subdivide_mesh(mi: MeshInstance3D, levels: int, morph_values: Dictionary) -> void:
	for level in levels:
		var old := mi.mesh as ArrayMesh
		if old == null:
			print("[subdiv] mesh nao-ArrayMesh: ", mi.name, " ", mi.mesh)
			return
		# corretivos DIAG bakeados na base (pose fixa do scratch; blend
		# absoluto mode=0) e blendshapes descartados na malha subdividida
		var new_mesh := ArrayMesh.new()
		for surf in old.get_surface_count():
			var arr: Array = old.surface_get_arrays(surf)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var norms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
			var uvs: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
			var tans: PackedFloat32Array = arr[Mesh.ARRAY_TANGENT] if arr[Mesh.ARRAY_TANGENT] != null else PackedFloat32Array()
			var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES] if arr[Mesh.ARRAY_BONES] != null else PackedInt32Array()
			var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS] if arr[Mesh.ARRAY_WEIGHTS] != null else PackedFloat32Array()
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
			var per := 0
			if not bones.is_empty() and verts.size() > 0:
				per = bones.size() / verts.size()
			if level == 0 and old.get_blend_shape_count() > 0:
				var base_verts := PackedVector3Array(verts)
				var base_norms := PackedVector3Array(norms)
				var ba_all: Array = old.surface_get_blend_shape_arrays(surf)
				for bi in old.get_blend_shape_count():
					var val: float = morph_values.get(old.get_blend_shape_name(bi), 0.0)
					if absf(val) < 1e-6: continue
					var bv: PackedVector3Array = ba_all[bi][Mesh.ARRAY_VERTEX]
					var bn3: PackedVector3Array = ba_all[bi][Mesh.ARRAY_NORMAL]
					for vi in verts.size():
						verts[vi] += (bv[vi] - base_verts[vi]) * val
						if norms.size() == verts.size() and bn3.size() == verts.size():
							norms[vi] = (base_norms[vi] + (bn3[vi] - base_norms[vi]) * val).normalized() if bi == 0 else (norms[vi] + (bn3[vi] - base_norms[vi]) * val).normalized()
				print("[subdiv] morphs DIAG bakeados ", morph_values)
			var blend_arrs: Array = []
			var nv := PackedVector3Array(verts)
			var nn := PackedVector3Array(norms)
			var nu := PackedVector2Array(uvs)
			var nt := PackedFloat32Array(tans)
			var nb := PackedInt32Array(bones)
			var nw := PackedFloat32Array(weights)
			var nblend: Array = []
			for bi in blend_arrs.size():
				var ba: Array = blend_arrs[bi]
				var cp := []
				cp.resize(Mesh.ARRAY_MAX)
				if ba[Mesh.ARRAY_VERTEX] != null: cp[Mesh.ARRAY_VERTEX] = PackedVector3Array(ba[Mesh.ARRAY_VERTEX])
				if ba[Mesh.ARRAY_NORMAL] != null: cp[Mesh.ARRAY_NORMAL] = PackedVector3Array(ba[Mesh.ARRAY_NORMAL])
				if ba[Mesh.ARRAY_TANGENT] != null: cp[Mesh.ARRAY_TANGENT] = PackedFloat32Array(ba[Mesh.ARRAY_TANGENT])
				nblend.append(cp)
			var cache := {}
			var nidx := PackedInt32Array()
			for t in range(0, idx.size(), 3):
				var tri := [idx[t], idx[t + 1], idx[t + 2]]
				var mids := []
				for e in 3:
					var a: int = tri[e]
					var b: int = tri[(e + 1) % 3]
					var key := str(mini(a, b)) + "_" + str(maxi(a, b))
					if cache.has(key):
						mids.append(cache[key])
						continue
					var mid := nv.size()
					cache[key] = mid
					nv.append((verts[a] + verts[b]) * 0.5)
					if nn.size() > 0: nn.append((norms[a] + norms[b]).normalized())
					if nu.size() > 0: nu.append((uvs[a] + uvs[b]) * 0.5)
					if nt.size() > 0:
						for k in 4: nt.append((tans[a * 4 + k] + tans[b * 4 + k]) * 0.5)
					if per > 0:
						var acc := {}
						for src in [a, b]:
							for k in per:
								var bn2: int = bones[src * per + k]
								acc[bn2] = acc.get(bn2, 0.0) + weights[src * per + k] * 0.5
						var keys := acc.keys()
						keys.sort_custom(func(x, y): return acc[x] > acc[y])
						var tot := 0.0
						for k in mini(per, keys.size()): tot += acc[keys[k]]
						for k in per:
							if k < keys.size():
								nb.append(keys[k]); nw.append(acc[keys[k]] / maxf(tot, 1e-9))
							else:
								nb.append(0); nw.append(0.0)
					for bi in nblend.size():
						var cp: Array = nblend[bi]
						var ba: Array = blend_arrs[bi]
						if cp[Mesh.ARRAY_VERTEX] != null:
							var bv: PackedVector3Array = ba[Mesh.ARRAY_VERTEX]
							(cp[Mesh.ARRAY_VERTEX] as PackedVector3Array).append((bv[a] + bv[b]) * 0.5)
						if cp[Mesh.ARRAY_NORMAL] != null:
							var bnn: PackedVector3Array = ba[Mesh.ARRAY_NORMAL]
							(cp[Mesh.ARRAY_NORMAL] as PackedVector3Array).append((bnn[a] + bnn[b]) * 0.5)
						if cp[Mesh.ARRAY_TANGENT] != null:
							var bt: PackedFloat32Array = ba[Mesh.ARRAY_TANGENT]
							for k in 4:
								(cp[Mesh.ARRAY_TANGENT] as PackedFloat32Array).append((bt[a * 4 + k] + bt[b * 4 + k]) * 0.5)
					mids.append(mid)
				nidx.append_array([tri[0], mids[0], mids[2], mids[0], tri[1], mids[1],
					mids[2], mids[1], tri[2], mids[0], mids[1], mids[2]])
			var arrays := []
			arrays.resize(Mesh.ARRAY_MAX)
			arrays[Mesh.ARRAY_VERTEX] = nv
			if nn.size() == nv.size(): arrays[Mesh.ARRAY_NORMAL] = nn
			if nu.size() == nv.size(): arrays[Mesh.ARRAY_TEX_UV] = nu
			if nt.size() == nv.size() * 4: arrays[Mesh.ARRAY_TANGENT] = nt
			if per > 0:
				arrays[Mesh.ARRAY_BONES] = nb
				arrays[Mesh.ARRAY_WEIGHTS] = nw
			arrays[Mesh.ARRAY_INDEX] = nidx
			if nblend.is_empty():
				new_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			else:
				new_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, nblend)
			var mat := old.surface_get_material(surf)
			if mat: new_mesh.surface_set_material(surf, mat)
			print("[subdiv] ", mi.name, " nivel=", level + 1, " verts ", verts.size(), "->", nv.size(),
				" tris ", idx.size() / 3, "->", nidx.size() / 3, " blends=", nblend.size(), " per=", per)
		mi.mesh = new_mesh

func _pose_her_arms(skel: Skeleton3D, probe_out: Dictionary) -> void:
	skel.force_update_all_bone_transforms()
	var rest := {}
	for i in skel.get_bone_count():
		rest[skel.get_bone_name(i)] = skel.get_bone_global_pose(i)
	# pulso alvo empilhado na haste: x- alto (como V30 imagem-esq), x+ baixo
	var wrist_des := {"L": Vector3(0.064, 0.588, 0.176), "R": Vector3(-0.066, 0.645, 0.169)}  # v8 pulso idem v7 +4mm fora/frente (dedos mais curtos)
	for side in ["L", "R"]:
		var sgn := 1.0 if side == "L" else -1.0
		var S: Vector3 = rest["DEF-upper_arm." + side].origin
		var E_cur: Vector3 = rest["DEF-forearm." + side].origin
		var W_cur: Vector3 = rest["DEF-hand." + side].origin
		var W_des: Vector3 = wrist_des[side]
		var l1 := (E_cur - S).length(); var l2 := (W_cur - E_cur).length()
		var d := clampf((W_des - S).length(), 0.01, l1 + l2 - 0.001)
		var u := (W_des - S).normalized()
		var a := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
		var h := sqrt(maxf(l1 * l1 - a * a, 0.0))
		var pole := Vector3(sgn, -0.55, -0.75)
		pole = (pole - u * pole.dot(u)).normalized()
		var E_des: Vector3 = S + a * u + h * pole
		var q_upper := _arc_basis(E_cur - S, E_des - S)
		var q_fore := _arc_basis(W_cur - E_cur, W_des - E_des)
		for bn in ["DEF-upper_arm." + side, "DEF-upper_arm." + side + ".001"]:
			var r: Transform3D = rest[bn]
			var nb := q_upper * r.basis
			var no: Vector3 = S + q_upper * (r.origin - S)
			skel.set_bone_global_pose_override(skel.find_bone(bn), Transform3D(nb, no), 1.0, true)
		for bn in ["DEF-forearm." + side, "DEF-forearm." + side + ".001"]:
			var r: Transform3D = rest[bn]
			var nb := q_fore * r.basis
			var no: Vector3 = E_des + q_fore * (r.origin - E_cur)
			skel.set_bone_global_pose_override(skel.find_bone(bn), Transform3D(nb, no), 1.0, true)
		# grip: base atual dedos/spread -> desejada
		var mid_cur: Vector3 = rest["DEF-f_middle.01." + side].origin
		var idx_cur: Vector3 = rest["DEF-f_index.01." + side].origin
		var pnk_cur: Vector3 = rest["DEF-f_pinky.01." + side].origin
		var f_cur := (mid_cur - W_cur).normalized()
		var w_cur := (pnk_cur - idx_cur).normalized()
		var n_cur := f_cur.cross(w_cur).normalized()
		w_cur = n_cur.cross(f_cur).normalized()
		var f_des := Vector3(-sgn * 0.82, -0.18, 0.50).normalized()  # v7 dedos horizontais cruzando a frente da haste (V30)
		var w_des := Vector3(0.10 * sgn, 1.0, 0.10)  # v7 spread vertical ao longo da haste
		var n_des := f_des.cross(w_des).normalized()
		w_des = n_des.cross(f_des).normalized()
		var q_grip := Basis(f_des, w_des, n_des) * Basis(f_cur, w_cur, n_cur).transposed()
		var curl_axis: Vector3 = w_des
		var hand_bones := ["DEF-hand." + side, "DEF-palm.01." + side, "DEF-palm.02." + side,
			"DEF-palm.03." + side, "DEF-palm.04." + side]
		for fing in ["f_index", "f_middle", "f_ring", "f_pinky", "thumb"]:
			for seg in ["01", "02", "03"]:
				hand_bones.append("DEF-" + fing + "." + seg + "." + side)
		# v7 curl POR JUNTA (v6 girava em torno do pulso = lascas):
		# wrap em torno do eixo da haste, pivos nas juntas .02/.03.
		var placed := {}
		for bn in hand_bones:
			if not rest.has(bn): continue
			var r: Transform3D = rest[bn]
			placed[bn] = Transform3D(q_grip * r.basis, W_des + q_grip * (r.origin - W_cur))
		# v8 ESCALA autorada na pose (morph por osso): palma 95,4->78,2mm,
		# proximal 58,6->36,3, medio 24,6->21,6; basis anisotropica no frame
		# do grip (f=dedo, w=spread, n=normal): curto+grosso, polegar 1,2-1,28x
		# transversal (farpa->grosso). Origens em cadeia a partir do pulso.
		var grip_basis := Basis(f_des, w_des, n_des)
		# v9: proximal 58,6->30,5mm, medio 24,6->19,7; polegar 82,9->31,5
		# (metacarpo dentro do tenar no bind) + 30,0->21,6; grosso transversal
		var seg_f := {"01": 0.48, "02": 0.74}
		var basis_f := {"01": Vector3(0.52, 1.95, 1.85), "02": Vector3(0.72, 1.75, 1.65),
			"03": Vector3(0.64, 1.60, 1.55)}  # v12 dedos dela agrupados grossos, sem lasca
		var thumb_seg_f := {"01": 0.20, "02": 0.40}
		var thumb_basis_f := {"01": Vector3(0.30, 1.35, 1.35), "02": Vector3(0.32, 1.38, 1.38),
			"03": Vector3(0.30, 1.45, 1.45)}  # v10 pad rombudo: curto no f, grosso transversal (fim do gancho)
		var knuckle_arc := {"f_index": -0.002, "f_middle": 0.003, "f_ring": 0.0, "f_pinky": -0.005, "thumb": 0.0}
		var fing_taper := {"f_index": 0.95, "f_middle": 1.0, "f_ring": 0.95, "f_pinky": 0.85, "thumb": 1.0}
		for bn in placed.keys():
			var t: Transform3D = placed[bn]
			var sf := Vector3(0.32, 0.42, 0.42)  # v11 hand-bone colapsado (v10 0.70/0.80 = lascas atras da peca)
			if bn.contains("palm"):
				t.origin = W_des + f_des * 0.030 + (t.origin - W_des - f_des * 0.030) * 0.45
				sf = Vector3(0.28, 0.38, 0.38)  # v11 massa palmar original dentro do volume esculpido
			t.basis = grip_basis * Basis.from_scale(sf) * grip_basis.transposed() * t.basis
			placed[bn] = t
		var mid_ref: Vector3 = W_des + (placed["DEF-f_middle.01." + side].origin - W_des) * 0.78
		for fing in ["f_index", "f_middle", "f_ring", "f_pinky", "thumb"]:
			var is_thumb: bool = fing == "thumb"
			var prev_scaled: Vector3 = W_des
			var prev_orig: Vector3 = W_des
			for seg in ["01", "02", "03"]:
				var bn: String = "DEF-" + fing + "." + seg + "." + side
				if not placed.has(bn): continue
				var t: Transform3D = placed[bn]
				var o_orig: Vector3 = t.origin
				if seg == "01":
					t.origin = W_des + (o_orig - W_des) * (0.60 if is_thumb else 0.78) + f_des * knuckle_arc[fing]
				else:
					var fseg: float = (thumb_seg_f if is_thumb else seg_f)["01" if seg == "02" else "02"] * fing_taper[fing]
					t.origin = prev_scaled + (o_orig - prev_orig) * fseg
				# v8 spread comprimido: dedos juntos leem mao, nao esqueleto
				t.origin -= w_des * (t.origin - mid_ref).dot(w_des) * (0.38 if is_thumb else 0.60)  # v12 agrupados
				var sf: Vector3 = (thumb_basis_f if is_thumb else basis_f)[seg]
				if is_thumb:
					var td := Vector3(-sgn * 0.58, 0.42, 0.30).normalized()
					var tn := td.cross(w_des).normalized()
					var tw := tn.cross(td).normalized()
					var thumb_frame := Basis(td, tw, tn)
					t.basis = thumb_frame * Basis.from_scale(sf) * thumb_frame.transposed() * t.basis
				else:
					t.basis = grip_basis * Basis.from_scale(sf) * grip_basis.transposed() * t.basis
				placed[bn] = t
				prev_scaled = t.origin
				prev_orig = o_orig
		# v9 oposicao do polegar: re-aim da cadeia p/ cima-medial-frente
		# (ao longo da peca, como V30 f083), girando em torno de thumb.01
		var th1: String = "DEF-thumb.01." + side
		var th2: String = "DEF-thumb.02." + side
		if placed.has(th1) and placed.has(th2):
			var cur_dir: Vector3 = (placed[th2].origin - placed[th1].origin).normalized()
			var des_dir := Vector3(-sgn * 0.58, 0.42, 0.30).normalized()
			var q_opp := _arc_basis(cur_dir, des_dir)
			var piv_th: Vector3 = placed[th1].origin
			for seg in ["01", "02", "03"]:
				var bn_th: String = "DEF-thumb." + seg + "." + side
				if placed.has(bn_th):
					var t_th: Transform3D = placed[bn_th]
					placed[bn_th] = Transform3D(q_opp * t_th.basis, piv_th + q_opp * (t_th.origin - piv_th))
			print("[thumb_opp] ", side, " cur=", cur_dir, " des=", des_dir, " piv=", piv_th)
		var wrap_axis := Vector3(0, -sgn, 0.10 * sgn).normalized()
		for fing in ["f_index", "f_middle", "f_ring", "f_pinky", "thumb"]:
			var b1: String = "DEF-" + fing + ".01." + side
			var b2: String = "DEF-" + fing + ".02." + side
			var b3: String = "DEF-" + fing + ".03." + side
			if not (placed.has(b2) and placed.has(b3)): continue
			var a1 := deg_to_rad(8.0 if fing == "thumb" else 40.0)
			var a2 := deg_to_rad(14.0 if fing == "thumb" else 58.0)
			
			var q1 := Basis(wrap_axis, a1)
			var q2 := Basis(wrap_axis, a2)
			var piv2: Vector3 = placed[b2].origin
			var t2: Transform3D = placed[b2]
			placed[b2] = Transform3D(q1 * t2.basis, piv2)
			var t3: Transform3D = placed[b3]
			var o3: Vector3 = piv2 + q1 * (t3.origin - piv2)
			placed[b3] = Transform3D(q2 * q1 * t3.basis, o3)
			# .03 gira tambem em torno da propria junta (pivo=o3, origem fica)
			
		for bn in placed:
			skel.set_bone_global_pose_override(skel.find_bone(bn), placed[bn], 1.0, true)
		# v10 palma esculpida (loft tenar/hipotenar/oco/vinco) no frame do
		# grip, atras dos dedos dela (esqueleto). Spec de bind p/ reconstrucao.
		world.add_child(_sculpt_palm(W_des, f_des, w_des, n_des, side))
		probe_out["her_arm_" + side] = {"S": str(S), "E_cur": str(E_cur), "E_des": str(E_des),
			"W_cur": str(W_cur), "W_des": str(W_des), "l1": l1, "l2": l2,
			"elbow_move_mm": (E_des - E_cur).length() * 1000.0}
		print("[her_arm] ", side, " S=", S, " E_cur=", E_cur, " E_des=", E_des,
			" W_cur=", W_cur, " W_des=", W_des)


# ---- v11 cap areola CONFORMADO ao domo (fim do disco-botao v10):
# aneis concentricos seguindo a curvatura do domo (Rd=52mm), espessura
# tapering 1,6mm centro -> borda afundada -1,2mm sob a superficie, cor de
# vertice desvanecendo p/ pele na borda (borda desenhada, sem flutuar).
# Centro no apice medido do domo (+-0,088/0,712/z0,206 posed subdiv);
# v10 disco em (0,078/0,728) fora do apice = borda flutuando na encosta.
# Bico: lathe r6,8mm altura 3,6mm sobre o cap (razao 0,33 do diametro da
# areola 41mm, como V30 f083), base enterrada, nao bola r7,2 projetando.
func _cap_normals(verts: PackedVector3Array, idx: PackedInt32Array) -> PackedVector3Array:
	var norms := PackedVector3Array(); norms.resize(verts.size())
	for t in range(0, idx.size(), 3):
		var cr: Vector3 = (verts[idx[t + 1]] - verts[idx[t]]).cross(verts[idx[t + 2]] - verts[idx[t]])
		for e in 3: norms[idx[t + e]] += cr
	for i in norms.size():
		norms[i] = norms[i].normalized() if norms[i].length() > 1e-9 else Vector3(0, 0, 1)
	return norms

func _make_areola_cap(side_sign: float) -> Node3D:
	var holder := Node3D.new()
	holder.name = "AreolaCap_" + ("xplus" if side_sign > 0 else "xminus")
	var R := 0.0190  # v27 oval vertical (V30 f080/f083 areola oval, nao disco circular)
	var Ry := 0.0215
	var Rd := 0.070  # v27 curvatura alinhada ao domo (sag borda ~3mm)
	var nr := 20  # v27 aneis finos anti-entalhe
	var nseg := 48
	var verts := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	# v27 bandas spot titjob V t10 (sem duplicar geometria V): centro/contorno/areola
	var c_in := Color(233.0/255.0, 158.0/255.0, 170.0/255.0)  # v27 tdose suave t06-like (tdose NAO decidida, variante)
	var c_cont := Color(216.0/255.0, 132.0/255.0, 147.0/255.0)  # v27 contorno diluido anti-alvo
	var c_mid := Color(236.0/255.0, 168.0/255.0, 176.0/255.0)
	var c_edge := Color(0.94, 0.78, 0.67)  # pele: borda desenhada
	for ri in nr + 1:
		var frac := float(ri) / float(nr)
		var r := R * frac
		var sag := Rd - sqrt(maxf(Rd * Rd - r * r, 1e-9))
		var z := -sag + 0.0012 * pow(maxf(1.0 - frac * frac, 0.0), 0.7) \
			- 0.0016 * smoothstep(0.72, 1.0, frac)  # v27 borda afunda gradual, centro nao flutua
		var col := c_in.lerp(c_cont, smoothstep(0.22, 0.55, frac)).lerp(c_mid, smoothstep(0.45, 0.78, frac)).lerp(c_edge, smoothstep(0.55, 1.0, frac))  # v27 fade largo  # v27 contorno q~0.42 + areola definida + fade curto pele
		for si in nseg:
			var a := TAU * float(si) / float(nseg)
			verts.append(Vector3(cos(a) * r, sin(a) * r * (Ry / R), z))
			cols.append(col)
	for ri in nr:
		for si in nseg:
			var a0 := ri * nseg + si
			var a1 := ri * nseg + (si + 1) % nseg
			var b0 := (ri + 1) * nseg + si
			var b1 := (ri + 1) * nseg + (si + 1) % nseg
			idx.append_array([a0, b0, a1, a1, b0, b1])
	var arrays := []; arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = _cap_normals(verts, idx)
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.65
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	am.surface_set_material(0, mat)
	var cap := MeshInstance3D.new()
	cap.name = "AreolaConformada"
	cap.mesh = am
	cap.custom_aabb = AABB(Vector3(-1, -1, -1), Vector3(2, 2, 2))
	holder.add_child(cap)
	# bico lathe definido, base enterrada no cap
	var prof := [[0.0000, 0.0054], [0.0026, 0.0051], [0.0046, 0.0039],
		[0.0059, 0.0020], [0.0064, 0.0002], [0.0064, -0.0015]]  # v27 bico menor definido (V30 circulo pequeno)
	var tv := PackedVector3Array(); var ti := PackedInt32Array()
	for pi in prof.size():
		for si in nseg:
			var a := TAU * float(si) / float(nseg)
			tv.append(Vector3(cos(a) * prof[pi][0], sin(a) * prof[pi][0] * 1.05, prof[pi][1]))
	for pi in prof.size() - 1:
		for si in nseg:
			var a0 := pi * nseg + si
			var a1 := pi * nseg + (si + 1) % nseg
			var b0 := (pi + 1) * nseg + si
			var b1 := (pi + 1) * nseg + (si + 1) % nseg
			ti.append_array([a0, b0, a1, a1, b0, b1])
	var tarr := []; tarr.resize(Mesh.ARRAY_MAX)
	tarr[Mesh.ARRAY_VERTEX] = tv
	tarr[Mesh.ARRAY_NORMAL] = _cap_normals(tv, ti)
	tarr[Mesh.ARRAY_INDEX] = ti
	var tm2 := ArrayMesh.new()
	tm2.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tarr)
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.88, 0.54, 0.58); tmat.roughness = 0.50  # v27 ponta spot hi, nao vermelho escuro
	tmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	tm2.surface_set_material(0, tmat)
	var tip := MeshInstance3D.new()
	tip.name = "BicoDefinido"
	tip.mesh = tm2
	tip.custom_aabb = AABB(Vector3(-1, -1, -1), Vector3(2, 2, 2))
	holder.add_child(tip)
	print("[areola_cap] s=", side_sign, " R=20.5mm Rd=52mm sag_borda_mm=",
		(Rd - sqrt(Rd * Rd - R * R)) * 1000.0, " bico r6.8 h3.6mm")
	return holder

func _init() -> void: _run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	vp = SubViewport.new(); vp.size = Vector2i(720, 960)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	world = Node3D.new(); vp.add_child(world)
	var env := WorldEnvironment.new(); var e := Environment.new()
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.16, 0.16, 0.18)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.85, 0.85, 0.88); e.ambient_light_energy = 0.82  # v20 exato (sombra key reprovada iter1-4: acne/blobs/exposicao)  # v21 compensa rim lights (v20 0.82)
	env.environment = e; world.add_child(env)
	# v19 iluminacao simetrica: key quase frontal + par de fills espelhados
	# (v18 key yaw+30 + fill tras -140: mao x- lia plana/sem modelagem).
	# Fills sem sombra (nao duplicar sombra), key:fill ~2:1.
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-35, 14, 0)
	sun.light_energy = 0.68  # v20 exato
	# v21 sombra key TESTADA e REPROVADA (iter1-4 acne moire/blobs/pele estourada): sem mexer na sombra v20
	world.add_child(sun)
	for ryaw in [128.0, -128.0]:  # v21 rim espelhado: borda dedos/palma x casaco no perfil
		var rim := DirectionalLight3D.new(); rim.rotation_degrees = Vector3(-12, ryaw, 0)
		rim.light_energy = 0.08  # iter1/2 0.32/0.18 estourou conjunto (+28 lum OFF)
		rim.light_color = Color(1.0, 0.85, 0.72)
		rim.shadow_enabled = false; world.add_child(rim)
	for fyaw in [52.0, -52.0]:
		var fill := DirectionalLight3D.new(); fill.rotation_degrees = Vector3(-18, fyaw, 0)
		fill.light_energy = 0.27  # v20 exato fills espelhados, simetria mantida
		fill.shadow_enabled = false; world.add_child(fill)
	cam = Camera3D.new(); cam.fov = 35.0; world.add_child(cam); cam.current = true

	var inst: Node = (load("res://cage.glb") as PackedScene).instantiate()
	world.add_child(inst)
	var skel := _find_skel(inst)
	var applied := _apply_dict(skel, "res://dicts/depoisB.json")
	var driver = DriverScript.new(); skel.add_child(driver)
	var meshes: Array = []; _find_mesh(inst, meshes)
	var hidden := []
	for mi_v in meshes:
		var m := mi_v as MeshInstance3D
		if m.name.begins_with("dress_001") or m.name.begins_with("dress.001") \
				or m.name.begins_with("panties_001") or m.name.begins_with("panties.001"):
			m.visible = false; hidden.append(m.name)
	for mi_v in meshes:
		var msub := mi_v as MeshInstance3D
		if msub.name.begins_with("body_011") or msub.name.begins_with("body.011"):
			_subdivide_mesh(msub, 1, {"corr_breast_titjob_l": 0.400, "corr_breast_titjob_r": 0.400, "corr_torso_titjob": 0.699})
	var weights := {"corr_breast_titjob_l": 0.400, "corr_breast_titjob_r": 0.400,  # DIAG simetrico v5
		"corr_torso_titjob": 0.699}
	for mi_v in meshes:
		var m := mi_v as MeshInstance3D
		for morph in weights:
			var bi := m.find_blend_shape_by_name(morph)
			if bi >= 0: m.set_blend_shape_value(bi, weights[morph])

	# aplica canal shader so na pele body_011*; dump de materiais p/ prova
	for mi_v in meshes:
		var m := mi_v as MeshInstance3D
		print("[mesh] ", m.name, " surfaces=", m.mesh.get_surface_count(), " visible=", m.visible)
		if not (m.name.begins_with("body_011") or m.name.begins_with("body.011")):
			continue
		for surf in m.mesh.get_surface_count():
			var orig := m.get_surface_override_material(surf)
			if orig == null: orig = m.mesh.surface_get_material(surf)
			var sh: Shader = load("res://squeeze_v27.gdshader")  # v19 byte-identico v18/v17
			var smat := ShaderMaterial.new(); smat.shader = sh
			if orig is StandardMaterial3D:
				var om := orig as StandardMaterial3D
				smat.set_shader_parameter("albedo_color", om.albedo_color)
				smat.set_shader_parameter("roughness_u", om.roughness)
				if om.albedo_texture != null:
					smat.set_shader_parameter("albedo_tex", om.albedo_texture)
					smat.set_shader_parameter("use_tex", 1.0)
				print("[canal] ", m.name, " surf=", surf, " orig=", om.resource_name,
					" albedo=", om.albedo_color, " tex=", om.albedo_texture != null,
					" rough=", om.roughness, " cull=", om.cull_mode, " transp=", om.transparency)
			else:
				print("[canal] ", m.name, " surf=", surf, " orig nao-Standard: ", orig)
			m.set_surface_override_material(surf, smat)
			canal_mats.append(smat)
	probe["canal_shader_mats"] = canal_mats.size()
	for i in 4: await process_frame
	var bl := _bone_global(skel, "DEF-breast.L")
	var br := _bone_global(skel, "DEF-breast.R")
	print("[probe] applied=", applied, " hidden=", hidden)
	print("[probe] breastL=", bl, " breastR=", br,
		" handL=", _bone_global(skel, "DEF-hand.L"),
		" handR=", _bone_global(skel, "DEF-hand.R"))
	probe["applied"] = applied; probe["hidden"] = hidden
	probe["weights"] = weights
	probe["breast_L"] = str(bl); probe["breast_R"] = str(br)

	# peca: eixo A(0,0.58,0.188)->ponta(0,0.905,0.152); geometria bind
	# eixo x=-0.025 z=0.180, ponta y=1.26 (medido no proto anterior)
	var piece_holder := Node3D.new(); piece_holder.name = "PieceHolder"
	piece_holder.position = Vector3(0.025, -0.425, 0.048)
	world.add_child(piece_holder)
	var pinst: Node3D = (load("res://penis_hibana.glb") as PackedScene).instantiate()
	piece_holder.add_child(pinst)
	# v3 peca escura (tom dele, nao branca): haste marrom escuro, glande
	# rosa-marrom legivel. Superficies: 0=skin.coc.001 1=skin.coc.tip.002
	var pmeshes: Array = []; _find_mesh(pinst, pmeshes)
	for mi_v in pmeshes:
		var mi := mi_v as MeshInstance3D
		var shaft := StandardMaterial3D.new()
		shaft.albedo_color = Color(0.38, 0.24, 0.17); shaft.roughness = 0.55
		var glans := StandardMaterial3D.new()
		glans.albedo_color = Color(0.70, 0.38, 0.34); glans.roughness = 0.45
		mi.set_surface_override_material(0, shaft)
		if mi.mesh.get_surface_count() > 1:
			mi.set_surface_override_material(1, glans)
	probe["piece_materials"] = "shaft 0.38/0.24/0.17 glans 0.70/0.38/0.34"

	# v11 cap areola conformado ao domo + bico definido (ver _make_areola_cap)
	var nipples := {}
	for side_sign in [1.0, -1.0]:
		var holder := _make_areola_cap(side_sign)
		holder.rotation_degrees = Vector3(-8, side_sign * 10, 0)
		world.add_child(holder)
		nipples[side_sign] = holder
	probe["nipple"] = "v11 cap conformado R20.5mm Rd52 sag4.2 borda-1.2 fade pele + bico lathe r6.8 h3.6; apice +-0.088/0.712/z0.205 (v10 disco r19 em 0.078/0.728 flutuando)"
	probe["piece_pos"] = str(piece_holder.position)
	probe["piece_tip_est"] = "y~0.83 (protoB pos y-0.535 tip y0.72, delta +0.11)"

	# maos dele: L no lado x+ (POV), R no lado x-
	var hand_xplus := await _make_hand("L")
	var hand_xminus := await _make_hand("R")
	world.add_child(hand_xplus["holder"])
	world.add_child(hand_xminus["holder"])
	probe["his_hand_verts"] = [hand_xplus["verts"], hand_xminus["verts"]]
	probe["curl_sign"] = [hand_xplus["curl_sign"], hand_xminus["curl_sign"]]
	probe["tip_spread_mm"] = [hand_xplus["tip_spread_mm"], hand_xminus["tip_spread_mm"]]
	probe["base"] = "pB depoisB helper DEF-breast.L/R cage 5d7bb3dd corr DIAG simetrico 0.400/0.400 torso 0.699 areola r19"
	probe["ciclo"] = "1.15Hz stroke +-35mm amount clamp(1-0.15*(r-21),0.55,1.22) CAP v16 (sweep: 1.30 max10.102 -> 1.22 max9.931 arestas originais; 1.25=9.995 margem fina demais) baixo1.22 meio1.0 alto0.55"

	var breast_rest := {}
	for bn in ["DEF-breast.L", "DEF-breast.R"]:
		breast_rest[bn] = skel.get_bone_global_pose(skel.find_bone(bn))

	_pose_her_arms(skel, probe)
	probe["her_arms"] = "v10 palma esculpida (esfera deformada) tenar/hipotenar/oco/vinco + proximal28.1 medio18.2 polegar16.6+12.0 pad rombudo oposicao curl40/58 polegar8/14 spread0.52; v9 palma74.4 proximal30.5 polegar23.2+15.0 gancho knuckle-arc; v8 palma78.2 proximal36.3; v7 IK cotovelo plantado, pulso empilhado perto haste, dedos horizontais cruzando frente, curl POR JUNTA wrap eixo haste 34/54 polegar20/30 (v6 curl no pulso=lascas); pesos limpos sem bleed"
	probe["shelf"] = "v10 subdiv midpoint body_011 (aresta/2) + vinco estreito separa8 vale18 sulco16 underside8+arco2 barriga6 dome-z3 + normal gradiente, shelf_amount=max(0.08,1-1.4*amount), shader squeeze_v10.gdshader uniforms squeeze_amount/axis_offset/shelf_amount/debug_encode"
	probe["v21"] = "leitura estatica perfil/silhueta: rim material mao (albedo escuro intacto, rough0.60) + rim lights espelhadas +-128 0.08 quentes + luz v20 exata (sombra key testada/reprovada iter1-4 acne/blobs/exposicao) + albedo mao 0.36/0.23/0.17 rough0.70 rim0.35 + placement medial4+cima3 (contato medido) + cameras DIAG perfil_mao/perfil_lado; shader/bind/doses/portoes v20 intactos; maciez dinamica = fisica 0.2 nao provada"; probe["v20"] = "bind autorado GLB maos_bind_v20 (CMC/juntas/loops receita v19, sem warp render) + polpa polegar squash18/spread14/avanco0.7mm + luz ambient0.82 key0.68 fills0.27; shader byte-id v19, doses/portoes preservados"; probe["v19_base"] = "polegar alongado/afino: eixo bind thumb01->03 decomposicao axial/perp (v18 perp identicamente 0 colapsava secao), arco CMC dir frame(0.94,-0.18,-0.30anat) alonga0.98 taper perp0.92->0.62 axial35-60mm curl20/30/12 secao sw0.94/sn0.90 pad2.1 knk2.0; iluminacao simetrica key(-35,14)0.64 + fills espelhados (-18,+-52)0.32 sem sombra (v18 key yaw30+fill tras: x- plana); receita receita_bind_juntas_v19.json+gerar_receita_v19.py; simetria/contato/indent/AO/cap/shader(byte-id v18)/doses preservados"; probe["v18_base"] = "polegar dele oposicao sobre domo (dir frame 0.92/-0.22/-0.32anat, encurta0.88, flip w/n placement x- + sinal anatomico bend/n_ax/n_bind, curl24/36/16) + simetria x-: ancora palma frame f11.5/w8.4/n17.4mm ambos, inflate1.15/1.14 pad3.0 knk2.8 concha27/11.5 simetricos; contato/indent/AO/cap/shader v17 intactos; doses 0/0.75/1.0"; probe["v17_base"] = "curl MCP/PIP/DIP cascata 28/42/24 34/50/28 40/58/32 46/66/36 + cup transversal dedos + fan + roll por dedo + concha 30/24+13/10; contato/indent/AO/cap v16 intactos; doses 0/0.75/1.0"; probe["v16_base"] = "AO intermediario legivel sem mancha (sigma13/10.5 amps0.42/0.30 nucleo0.08 teto0.46 AO=1-0.55ao crista+6.5%; mantem supressao lateral |x|125-165 -75% tint quente sem duplo) + bulge/vale v15 intactos + ciclo amount CAP1.22 max<=10 original; doses 0.75/1.0 p/ Lucas julgar (sem decidir dose); perfil_close/perfil_baixo_close diagnostico separado (body_010 NAO escondido); base v15"
	probe["his_palm"] = "v11 simetrico inflateR x1.20 escala0.92/0.92 zoff+10/+10 f_des medial0.72 palma SQUEEZE y0.614 cupping lateral-inferior; v10 concha cup transversal10mm+longitudinal4mm theta1.42 inflate dedo1.55/distal1.60/polegar1.40/palma1.28 aducao0.75 escala0.92; CONTACT +-0.106,0.568 SQUEEZE +-0.100,0.586"
	probe["v27"] = "tdose suave t06-like fade largo cap sem alvo (contorno diluido, fade pele 0.55-1.0) + canal topo feather tanh95 udx7.5/udz17/udy6.5 ucy815 (sweep D1 9.71 f0 9.67 clip0 folga>=1; ugate estreito reprovado max11.1) + interface bracos v6/maos v16 SEM empilhar (sem relatorio final, caroço residual declarado); GLB coordenado H16+titjobV+unificado NAO existe (unificado v11 receita nao_incorporado squeeze) = rebase nao aplicada, receita re-medivel; dose/Q18/tdose abertos. " + probe.get("v26x","")
	probe["v26x"] = "campo feathering tanh/gate + canal superior (sweep_v27) + cap oval spot V + cap segue campo medido + strip sigma14 acima dedos dela; base explicita cage 5d7bb3dd v25, GLB coordenado H16/titjobV/unificado NAO fechado (corpo-v10 fechado sem squeeze, protoV/bracos-v6/maos-v15 em curso) = limite declarado, receita re-medivel; maos dela nao tocadas, caroço residual interface; dose/Q18 abertos; maciez 0.2 nao avancada. " + probe.get("v25","")
	probe["v25"] = "gates z largos (ugate z120-210, pil z140-220) dz13.5/udx5.8/dy5.5 canal superior fecha mais, max_local D1 9.23 f0 9.99 clip0 folga>=1.0 + AO centro indent 0.15 + strip 0.60/sigma17 + cap nr16 fade68-100 sink1.8 anti-entalhe/disco; fundacao H16/protoV/corpo-v9 paralela SEM relatorio final ao conferir = limite declarado, mesma base v24, peito grande nao regredido; maos dela interface bracos-v5/maos-v14 donos, nao tocadas; dose/Q18 abertos; maciez 0.2 nao avancada. " + "canal superior ax-gated close5/dz12/dy5 (ax55/y805 sy120 sax45, gate ax30-55 z140-200) + AO borda dedo 0.55/0.42 sigma19/16 + strip medial ate y0.88-0.96 amp0.55 + crista superior + cap areola deforma com dose (escala x0.90/y1.07 D1, tilt) sobre v23; maos dela NAO tocadas (interface bracos-v5/maos-v14 em curso, sem duplicar); dose 0/0.75/1.0 e Q18 NAO decididos; maciez dinamica 0.2 nao avancada"
	probe["v23"] = "deformacao contato legivel dose-guiada: fechamento frontal close8 tanh60 + almofada frontal pillow16 (ax50/y720, so frente z>160) + indent ax-continuo depth8.5 sigmas60/45 centros palma(100,640,195) dedos(68,660,210) bulge ring70/35 amp0.90 + vale enche shelf-0.5dose + AO faixa medial strip38 + mao pressiona com dose (16 medial/18 cima D1) + bind v23 de-curl MCP26-38/PIP40-52/DIP20-26 + cap segue dose; max_local sweep CPU todos<=9.90 clip0 folga>=1.0; dose 0.75x1.0 NAO decidida; maciez dinamica=fisica 0.2 nao avancada"
	probe["v22"] = "placement enrolar underside: f_des(-s0.88,0.05,0.38) dedos mediais tangentes + palm_des(-s0.30,0.88,-0.36) palma cima-medial-tras quase perpendiculares (v21 f/palma quase paralelos = dorso frontal placa); bind v22 curl MCP30-42/PIP48-62/DIP30-42 arco suave cup8 concha32/14 dedos grossos x1.30 escala1.0 polegar frente-medial dir(0.95,0.18,-0.12anat) curl16/26/14 (iter1-3 polegar palmar espigava); canal medial osso SQ_DX9/DZ7 + shader canal6 sigma52 tanh16; shelf sigmas estreitos x1.5 OFF/CONTACT max_local 9.41; bulge amp0.95 dir(-s0.15,0.62,0.77) massa cima-medial; indent/AO centros palma(+-0.108,0.648,0.190) dedos(+-0.072,0.652,0.205); dose 0.75x1.0 NAO decidida; maciez dinamica=fisica 0.2 nao avancada"
	var views := {
		"frontal": [Vector3(0, 0.60, 1.95), Vector3(0, 0.56, 0)],
		"perfil": [Vector3(1.95, 0.64, 0.06), Vector3(0, 0.60, 0.06)],
		"perfil_close": [Vector3(0.72, 0.69, 0.44), Vector3(-0.02, 0.67, 0.12)],  # v15 diag 3/4 apertado, casaco nao domina (nao escondido)
		"perfil_baixo_close": [Vector3(0.78, 0.54, 0.52), Vector3(-0.02, 0.68, 0.12)],  # v15 diag perfil baixo 3/4 (puro ocluido pelo braco/casaco iter1)
		"close": [Vector3(0, 0.66, 0.84), Vector3(0, 0.72, 0.08)],  # v5 baixo underside
		"rosto": [Vector3(0, 1.04, 0.78), Vector3(0, 0.99, 0)],
		"areola": [Vector3(0, 0.72, 0.58), Vector3(0, 0.705, 0.10)],
		"maos": [Vector3(0, 0.52, 0.78), Vector3(0, 0.64, 0.08)],
		"perfil_mao": [Vector3(0.58, 0.66, 0.58), Vector3(0.03, 0.65, 0.14)],  # v21 DIAG 3/4 mao/peito, casaco fora do centro (nao escondido)
		"perfil_lado": [Vector3(0.95, 0.68, 0.30), Vector3(0, 0.66, 0.12)],  # v21 DIAG lado mais puro, mao x manga
	}
	var piece_base: Vector3 = piece_holder.position
	var axis_dir := Vector3(0.0, 0.31, -0.036).normalized()
	# [nome, amount, stroke_mm, bob_mm, views]
	# [nome, amount, stroke_mm, bob_mm, views, indent_dose] v13 dose 1=9mm
	var configs := [
		["OFF", 0.0, 0.0, 0.0, ["close", "frontal", "perfil", "perfil_close", "perfil_baixo_close", "rosto", "areola", "maos"], 0.0],
		["CONTACT", 0.0, 0.0, 0.0, ["close", "frontal", "perfil", "rosto", "areola", "maos"], 0.35],
		["SQUEEZE", 1.0, 0.0, 0.0, ["close", "frontal", "perfil", "perfil_close", "perfil_baixo_close", "perfil_mao", "perfil_lado", "rosto", "areola", "maos"], 1.0],
		["SQUEEZE_D0", 1.0, 0.0, 0.0, ["close", "maos", "perfil_close", "perfil_baixo_close", "perfil_mao"], 0.0],
		["SQUEEZE_D075", 1.0, 0.0, 0.0, ["close", "maos", "areola", "perfil_close", "perfil_baixo_close", "perfil_mao", "perfil_lado"], 0.75],
		["CICLO_f0_baixo", 1.22, -35.0, -6.0, ["close", "perfil"], 1.0],  # v16 cap amount (era 1.30 max10.1)
		["CICLO_f025_meio", 1.0, 0.0, 0.0, ["close", "perfil"], 0.9],
		["CICLO_f05_alto", 0.55, 35.0, 6.0, ["close", "perfil"], 0.55],
		["CICLO_f075_meio", 1.0, 0.0, 0.0, ["close", "perfil"], 0.9],
	]
	if OS.has_environment("V27_ITER"):
		configs = [configs[2]]  # iter so SQUEEZE D1
		for c in configs: c[4] = ["close", "perfil_close", "perfil_mao", "perfil_lado"]
	if OS.has_environment("V27_STATES"):  # recuperacao restart: so estados faltantes
		var want := OS.get_environment("V27_STATES").split(",")
		configs = configs.filter(func(c): return c[0] in want)
	for cfg in configs:
		var state: String = cfg[0]
		var amount: float = cfg[1]
		var squeeze: bool = amount > 0.0
		var off: Vector3 = axis_dir * (cfg[2] / 1000.0)
		for smat in canal_mats:
			smat.set_shader_parameter("squeeze_amount", amount)
			smat.set_shader_parameter("indent_amount", cfg[5])  # v13 dose
			smat.set_shader_parameter("axis_offset", off)
			smat.set_shader_parameter("shelf_amount", maxf(0.08, 1.0 - 1.4 * amount - 0.5 * cfg[5]))  # v23 vale enche com dose
		piece_holder.position = piece_base + off
		piece_holder.visible = state != "OFF"
		hand_xplus["holder"].visible = state != "OFF"
		hand_xminus["holder"].visible = state != "OFF"
		_place_hand(hand_xplus, 1.0, squeeze, cfg[3] / 1000.0, cfg[5])
		_place_hand(hand_xminus, -1.0, squeeze, cfg[3] / 1000.0, cfg[5])
		for side_sign in [1.0, -1.0]:
			var nh: Node3D = nipples[side_sign]
			# v11 segue o domo no campo squeeze/OFF (osso medial+avanco+bulge)
			nh.position = Vector3(side_sign * (0.082 - 0.003 * amount - 0.005 * cfg[5]),
				0.718 + 0.002 * amount + 0.003 * cfg[5] + cfg[3] / 2000.0,
				0.206 + 0.008 * amount + 0.020 * cfg[5])  # v27 iter2 cap D1 74/723/234 (iter1 z226 enterrou: so crescente+bico; v25 z239 disco flutuando; superficie render subdiv+morph ~8mm a frente do LBS)
			nh.rotation_degrees = Vector3(-4.0 - 1.0 * cfg[5], side_sign * (10.0 + 2.0 * cfg[5]), 0)  # v27 normal medial-frente alinhada ao domo
			nh.scale = Vector3(1.0 - 0.04 * cfg[5], 1.0 + 0.06 * cfg[5], 1.0)  # v27 oval alonga com dose
		for bn in breast_rest:
			var i := skel.find_bone(bn)
			if amount <= 0.0:
				skel.set_bone_global_pose_override(i, Transform3D.IDENTITY, 0.0, false)
			else:
				var rest: Transform3D = breast_rest[bn]
				var sgn := -signf(rest.origin.x)
				var basis := rest.basis.scaled(Vector3.ONE * (1.0 + (SQ_BULGE - 1.0) * amount))
				var origin := rest.origin + Vector3(sgn * SQ_DX, SQ_DY, SQ_DZ) * amount + Vector3(0, cfg[3] / 2000.0, 0)
				skel.set_bone_global_pose_override(i, Transform3D(basis, origin), 1.0, true)
		for i in 4: await process_frame
		print("[state] ", state, " amount=", amount, " off=", off)
		for view in cfg[4]:
			cam.position = views[view][0]
			cam.look_at(views[view][1], Vector3.UP)
			await _shot(OUT + "/v27_" + state + "_" + view + ".png")
	var f := FileAccess.open(OUT + "/../probe.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(probe, "\t")); f.close()
	quit(0)
