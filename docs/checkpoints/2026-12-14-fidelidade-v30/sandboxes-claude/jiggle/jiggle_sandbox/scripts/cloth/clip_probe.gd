class_name ClipProbe
extends RefCounted
## Mede interpenetração por quadro (modo de medição). Recria na CPU o skinning
## que a GPU faz e conta:
##   cloth_in_mass       vértices da casca de roupa DENTRO da massa (alvo 0)
##   mass_out_cloth      vértices da massa (sob a roupa) que FURAM a roupa (alvo 0)
##   band_in_torso       vértices da faixa de roupa abaixo do plano do tronco
##   frill_in_mass       partículas da franja dentro da massa deformada
##   frill_in_torso      partículas da franja abaixo do plano do tronco
##   mass_in_torso       vértices da massa (autorados >5 mm acima do tronco) que afundam nele
##   pair_overlap_proxy  vértices da massa L dentro do elipsoide proxy da massa R
## e o menor afastamento roupa->massa e franja->massa (mm).

const K := 25  # (2*2+1)^2 candidatos por vértice

## Cada item: {"index": int (no driver), "bone": int, "parent": int, "shape": Vector4, "data": Dictionary}
var masses: Array[Dictionary] = []
var cloth: Dictionary = {}
var cloth_mass: int = 0
var _cand_cloth := PackedInt32Array()
var _cand_skin_out := PackedInt32Array()
var _covered := PackedInt32Array()


func setup(p_masses: Array[Dictionary], p_cloth: Dictionary, p_cloth_mass: int) -> void:
	masses = p_masses
	cloth = p_cloth
	cloth_mass = p_cloth_mass
	var segs := SkinMeshBuilder.SEGS
	var shell_rings := PackedInt32Array()
	for r in SkinMeshBuilder.SHELL_RINGS + 1:
		shell_rings.append(r)
	_cand_cloth = CpuSkinning.grid_neighbourhood(shell_rings, segs, SkinMeshBuilder.RINGS, 2)
	var covered_rings := PackedInt32Array()
	_covered = PackedInt32Array()
	for r in range(1, SkinMeshBuilder.SHELL_RINGS):
		covered_rings.append(r)
		for s in segs + 1:
			_covered.append(r * (segs + 1) + s)
	_cand_skin_out = CpuSkinning.grid_neighbourhood(covered_rings, segs, SkinMeshBuilder.SHELL_RINGS, 2)


func measure(driver: JiggleBoneDriver, strands: LooseStrands) -> Dictionary:
	var out := {
		"cloth_in_mass": 0, "mass_out_cloth": 0, "band_in_torso": 0,
		"frill_in_mass": 0, "frill_in_torso": 0, "mass_in_torso": 0,
		"pair_overlap_proxy": 0, "cloth_min_gap_mm": INF, "frill_min_gap_mm": INF,
	}
	var rings := SkinMeshBuilder.RINGS
	var segs := SkinMeshBuilder.SEGS
	var deformed_p: Array[PackedVector3Array] = []
	var deformed_n: Array[PackedVector3Array] = []
	for m in masses:
		var data: Dictionary = m["data"]
		var mj := CpuSkinning.skin_matrix(driver, m["bone"])
		var mp := CpuSkinning.skin_matrix(driver, m["parent"])
		var p := CpuSkinning.skin(data["rest"], data["weights"], mj, mp)
		var n := CpuSkinning.vertex_normals(p, data["indices"], rings, segs, true)
		deformed_p.append(p)
		deformed_n.append(n)
		var ai := driver.anchors[m["index"]].affine_inverse()
		var local: PackedVector3Array = data["local"]
		for v in p.size():
			if local[v].z > 0.005 and (ai * p[v]).z < 0.0:
				out["mass_in_torso"] += 1
	# Pares L/R (índices 0-1 e 2-3 na lista de massas): proxy elipsoidal da R.
	for pair in [[0, 1], [2, 3]]:
		if pair[1] >= masses.size():
			continue
		var right: Dictionary = masses[pair[1]]
		var rworld := driver.bone_global(right["bone"])
		var shape: Vector4 = right["shape"]
		for q in deformed_p[pair[0]]:
			if CpuSkinning.inside_ellipsoid(q, rworld, shape, 0.0):
				out["pair_overlap_proxy"] += 1
	# Roupa sobre a massa cloth_mass.
	var cm: Dictionary = masses[cloth_mass]
	var cmj := CpuSkinning.skin_matrix(driver, cm["bone"])
	var cmp := CpuSkinning.skin_matrix(driver, cm["parent"])
	var c := CpuSkinning.skin(cloth["rest"], cloth["weights"], cmj, cmp)
	var cn := CpuSkinning.vertex_normals(c, cloth["indices"], SkinMeshBuilder.SHELL_RINGS + SkinMeshBuilder.BAND_RINGS, segs, false)
	var mp_def := deformed_p[cloth_mass]
	var mn_def := deformed_n[cloth_mass]
	var shell_count: int = cloth["shell_count"]
	for v in shell_count:
		var sd := CpuSkinning.signed_distance(c[v], mp_def, mn_def, _cand_cloth, v * K, K)
		if sd < 0.0:
			out["cloth_in_mass"] += 1
		out["cloth_min_gap_mm"] = minf(out["cloth_min_gap_mm"], sd * 1000.0)
	for k in _covered.size():
		var sd2 := CpuSkinning.signed_distance(mp_def[_covered[k]], c, cn, _cand_skin_out, k * K, K)
		if sd2 > 0.0:
			out["mass_out_cloth"] += 1
	var cai := driver.anchors[cm["index"]].affine_inverse()
	for v in range(shell_count, c.size()):
		if (cai * c[v]).z < 0.0:
			out["band_in_torso"] += 1
	# Franja.
	if strands != null:
		var fp := strands.positions()
		var st := strands.stride()
		for i in fp.size():
			if i % st == 0:
				continue  # raiz presa na roupa
			var sdf := CpuSkinning.signed_distance_all(fp[i], mp_def, mn_def)
			if sdf < 0.0:
				out["frill_in_mass"] += 1
			out["frill_min_gap_mm"] = minf(out["frill_min_gap_mm"], sdf * 1000.0)
			if (cai * fp[i]).z < 0.0:
				out["frill_in_torso"] += 1
	return out
