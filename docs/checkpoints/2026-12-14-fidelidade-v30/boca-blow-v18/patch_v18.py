#!/usr/bin/env python3
# V18: haste sobre o anel (bend CCD endireita a cadeia da peca: a malha
# curva p/ fora da linha do canal abaixo da boca, base 31mm perp) +
# hug maioria (selo mais forte + pre-selo antecipatorio + spread dos
# cantos) + conexao peca x pelve dele no wide (perfil centerline +
# distancia a malha dele medidos; ponte autorada opcional declarada).
# Base V17F exata nas demais alavancas. Gera proj/render_v18.gd a partir
# do proj/render_v17.gd da copia.
import pathlib
ROOT = pathlib.Path(__file__).parent
s = (ROOT / "proj/render_v17.gd").read_text()
def rep(a, b, n=1):
    global s
    assert s.count(a) >= n, a[:90]
    s = s.replace(a, b, n)

rep('const OUT := "/home/hatch/workspace/scratch/boca-blow-v17-2026-12-14/renders"',
    'const OUT := "/home/hatch/workspace/scratch/boca-blow-v18-2026-12-14/renders"')
rep('var red_anchor := false',
'''var red_anchor := false
# v18 bend/hug/ponte
var bend_k := 1.0
var anticip_seal := 0.0
var lip_spread := 0.0
var bridge_on := false
var bridge_node: MeshInstance3D = null
var bridge_target_rel := Vector3.ZERO
var bridge_target_set := false
var centerline_on := false
var centerline_corr_vec := Vector3.ZERO
var shot_slow := false
var lip_morph_on := false''')
# candidatos v18 antes do V17
rep('\telif name.begins_with("V17"):',
'''\telif name.begins_with("V18"):
\t\t# base V17F EXATA + alavancas v18
\t\tauthor_T = Vector3(0.0,-0.020,0.0)
\t\tauthor_rt = Vector3(0.917,-0.389,0.090).normalized()*-0.12
\t\tauthor_rh = Vector3(0.917,-0.389,0.090).normalized()*-0.10
\t\tpitch_deg = 0.0; trunk_ext_rad = 0.35; head_ext_rad = deg_to_rad(25.0)
\t\tmale_pitch_deg = 15.0; canal_up_k = 0.65
\t\tstab_linear = 0.35; stab_tau = 0.35; head_shift_uniform = true
\t\tmale_share = 0.62; bob_share = 0.45; colo_rebirth = true
\t\tdrift_no_y_ant = false; drift_axial_gain = 0.80
\t\tseal_pull = 0.35; seal_cap = 0.008; seal_current = true; bob_cap = 0.028
\t\twithdraw_seal = 0.85; withdraw_follow = 0.035; suction_lip_canal = 0.007
\t\tseal_radius_off = -0.001; seal_slide = true
\t\tcolo_rebirth_frac = 0.35; colo_y_factor = 0.0
\t\tslit_anchor = true; slit_off = RED_OFF; anchor_canal_off = RED_CANAL_OFF
\t\tred_anchor = true; ring_face_off = 0.004
\t\tcam_canal_off = 0.045
\t\tauthored_lips = true; lip_tube = 0.0070
\t\tif name in ["V18A","V18B","V18C","V18F"]:
\t\t\tbend_on = true; bend_k = 1.0
\t\t\tseal_pull = 0.60; seal_cap = 0.011; seal_radius_off = 0.0
\t\t\tanticip_seal = 0.30; lip_spread = 0.004
\t\tif name == "V18B":
\t\t\tseal_pull = 0.80; seal_cap = 0.014; seal_radius_off = 0.001
\t\t\tanticip_seal = 0.45; lip_spread = 0.006
\t\tif name == "V18C":
\t\t\tbridge_on = true
\t\tif name in ["V18D","V18E","V18F"]:
\t\t\t# bend rejeitado (servo satura, malha torce): correcao rigida
\t\t\t# centerline + staging lento + hug forte
\t\t\tbend_on = false
\t\t\tseal_pull = 0.80; seal_cap = 0.016; seal_radius_off = 0.004
\t\t\tanticip_seal = 0.45; lip_spread = 0.006
\t\t\tcenterline_on = name != "V18E"
\t\t\tshot_slow = true
\t\t\tbridge_on = name == "V18F"
\t\tif name == "V18F":
\t\t\tjaw_max_v = 6.0; lip_spread = 0.009
\t\t\tseal_pull = 0.70; seal_cap = 0.014; seal_radius_off = 0.006
\t\t\tlip_morph_on = true
\t\t# V18DIAG: V17F exata + perfil/male diag nas metricas
\t\tprint("[cand-v18] bend_on=",bend_on," bend_k=",bend_k,
\t\t\t" seal_pull=",seal_pull," seal_cap_mm=",seal_cap*1000,
\t\t\t" seal_radius_off_mm=",seal_radius_off*1000,
\t\t\t" anticip_seal=",anticip_seal," lip_spread_mm=",lip_spread*1000,
\t\t\t" bridge_on=",bridge_on," male_share=",male_share)
\telif name.begins_with("V17"):''')
rep('cand_name.begins_with("V15") or cand_name.begins_with("V16") or cand_name.begins_with("V17")',
    'cand_name.begins_with("V15") or cand_name.begins_with("V16") or cand_name.begins_with("V17") or cand_name.begins_with("V18")')
# bend parcial (bend_k)
rep('''	if cur.dot(des) < 0.9999:
		rotate_bone_world(pskel,"DEF-Bone", Quaternion(cur,des))''',
'''	if cur.dot(des) < 0.9999:
		rotate_bone_world(pskel,"DEF-Bone", Quaternion.IDENTITY.slerp(Quaternion(cur,des), bend_k))  # v18''')
rep('''	if cur2.dot(des2) < 0.9999:
		rotate_bone_world(pskel,"DEF-Bone.002", Quaternion(cur2,des2))''',
'''	if cur2.dot(des2) < 0.9999:
		rotate_bone_world(pskel,"DEF-Bone.002", Quaternion.IDENTITY.slerp(Quaternion(cur2,des2), bend_k))  # v18''')
# pre-selo antecipatorio (boca pre-forma o O antes do contato)
rep('''	var seal_t := 1.0 if (s < 0.005 and not blocked) else (withdraw_seal if withdrawing else 0.0)''',
'''	var seal_t := 1.0 if (s < 0.005 and not blocked) else (withdraw_seal if withdrawing else 0.0)
	if anticip_seal > 0.0 and s > 0.005 and s < 0.070 and vel > 0.0 and not blocked:
		seal_t = maxf(seal_t, anticip_seal)  # v18 boca antecipatoria''')
# spread dos cantos labiais com a abertura
rep('''func apply_jaw(deg: float) -> void:''',
'''func spread_vec(bname: String, deg: float) -> Vector3:
	if lip_spread <= 0.0 or not bname.ends_with(".001"): return Vector3.ZERO
	return side * (lip_spread * clampf(deg/jaw_max_v,0.0,1.5)) * (1.0 if bname.contains(".R.") else -1.0)
func apply_jaw(deg: float) -> void:''')
rep('''	for bname in ["DEF-lip.T.L","DEF-lip.T.R","DEF-lip.T.L.001","DEF-lip.T.R.001"]:
		for s in [skel, skin]:
			set_bone_world_offset(s, bname, seal_offset_lip(bname))''',
'''	for bname in ["DEF-lip.T.L","DEF-lip.T.R","DEF-lip.T.L.001","DEF-lip.T.R.001"]:
		for s in [skel, skin]:
			set_bone_world_offset(s, bname, seal_offset_lip(bname) + spread_vec(bname, deg))''')
rep('''			set_bone_world_offset(s, bname, -head_up*(0.0024*deg) + facing*(0.0006*deg)
				+ suction_offset_lip(bname) + seal_offset_lip(bname))''',
'''			set_bone_world_offset(s, bname, -head_up*(0.0024*deg) + facing*(0.0006*deg)
				+ suction_offset_lip(bname) + seal_offset_lip(bname) + spread_vec(bname, deg))''')
# malha dele + ponte pelve + perfil centerline
rep('func place_piece_coupled() -> void:',
'''func male_verts(st: Node) -> PackedVector3Array:
	var out := PackedVector3Array()
	var mm: Node = st.get("_male_model"); var msk: Skeleton3D = st.get("_male_skeleton")
	if mm == null: return out
	for n in mm.find_children("*","MeshInstance3D",true,false):
		var mi := n as MeshInstance3D
		if mi.mesh == null: continue
		if mi.skin != null and msk != null:
			for surf in skinned(mi, msk): out.append_array(surf["world"])
		else:
			for si in mi.mesh.get_surface_count():
				for p in mi.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]:
					out.append(mi.global_transform * p)
	return out
func build_bridge(st: Node) -> void:
	if not bridge_on: return
	var mv := male_verts(st)
	var base_p: Vector3 = piece_mesh()["base"]
	var best := Vector3.ZERO; var bd := 1e9
	for p in mv:
		var d := p.distance_squared_to(base_p)
		if d < bd: bd = d; best = p
	bridge_target_rel = best - male_pelvis; bridge_target_set = true
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.021; cyl.bottom_radius = 0.031; cyl.height = 1.0
	cyl.radial_segments = 20; cyl.rings = 1
	bridge_node = MeshInstance3D.new(); bridge_node.name = "PontePelveV18"
	bridge_node.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.23,0.13,0.10); mat.roughness = 0.42
	bridge_node.set_surface_override_material(0, mat)
	st.add_child(bridge_node)
	print("[bridge-v18] alvo_male_mm=", best*1000, " dist_base_mm=", sqrt(bd)*1000,
		" male_verts=", mv.size())
	update_bridge()
func update_bridge() -> void:
	if bridge_node == null or not bridge_target_set: return
	var start := piece_base_anchor - canal*0.030
	var target := male_pelvis + bridge_target_rel
	var dir := target - start
	var len := dir.length()
	if len < 0.030:
		bridge_node.visible = false; return
	bridge_node.visible = true
	dir /= len
	var e1 := Vector3.UP.cross(dir)
	if e1.length() < 0.1: e1 = Vector3.RIGHT.cross(dir)
	e1 = e1.normalized()
	var e2 := dir.cross(e1).normalized()
	var a := start - canal*0.010
	var b := target + dir*0.045
	bridge_node.global_transform = Transform3D(Basis(e1, dir*a.distance_to(b), e2), (a+b)*0.5)
func place_piece_coupled() -> void:''')
rep('''	penis.global_position += servo
	thrust_extra = absf(servo_ax)
	update_ring()''',
'''	penis.global_position += servo
	thrust_extra = absf(servo_ax)
	update_bridge()
	update_ring()''')
# perfil + male nearest nas metricas
rep('''	var mouth_w := ((bg(skin,"DEF-lip.T.L.001")+bg(skin,"DEF-lip.B.L.001"))*0.5).distance_to((bg(skin,"DEF-lip.T.R.001")+bg(skin,"DEF-lip.B.R.001"))*0.5)*1000.0''',
'''	var mouth_w := ((bg(skin,"DEF-lip.T.L.001")+bg(skin,"DEF-lip.B.L.001"))*0.5).distance_to((bg(skin,"DEF-lip.T.R.001")+bg(skin,"DEF-lip.B.R.001"))*0.5)*1000.0
	# v18 perfil centerline: estacoes atras da ponta, centroide perp (e1,e2)
	var e1p := side - canal*side.dot(canal); e1p = e1p.normalized()
	var e2p := canal.cross(e1p).normalized()
	var profile := []
	for station in [0.0,20.0,40.0,60.0,80.0,100.0,130.0,160.0,190.0]:
		var cc := Vector3.ZERO; var nn := 0
		var lo := Vector3(1e9,1e9,0); var hi := Vector3(-1e9,-1e9,0)
		for p in pm["verts"]:
			var relp: Vector3 = p - tip
			if absf(-relp.dot(canal)*1000.0 - station) < 7.0:
				var perp: Vector3 = relp - canal*relp.dot(canal)
				cc += perp; nn += 1
				var u := perp.dot(e1p)*1000.0; var v := perp.dot(e2p)*1000.0
				lo.x = minf(lo.x,u); hi.x = maxf(hi.x,u)
				lo.y = minf(lo.y,v); hi.y = maxf(hi.y,v)
		if nn > 0:
			profile.append([station, snappedf((cc/nn).dot(e1p)*1000,0.1),
				snappedf((cc/nn).dot(e2p)*1000,0.1),
				snappedf((lo.x+hi.x)*0.5,0.1), snappedf((lo.y+hi.y)*0.5,0.1), nn])
	# v18 distancia base/raiz/eixo a malha dele (superficie, nao osso)
	var mv := male_verts(st)
	var stride := maxi(1, mv.size()/40000)
	var nb := 1e9; var nr := 1e9; var naxis := 1e9
	var base_p2: Vector3 = pm["base"]
	var vi3 := 0
	while vi3 < mv.size():
		var p3: Vector3 = mv[vi3]
		nb = minf(nb, p3.distance_to(base_p2))
		nr = minf(nr, p3.distance_to(piece_base_anchor))
		for tt in [0.0,0.25,0.5,0.75,1.0]:
			naxis = minf(naxis, p3.distance_to(base_p2.lerp(anchor, tt)))
		vi3 += stride''')
rep('"proj_diag":proj_diag,',
    '"bend_on":bend_on,"bend_k":bend_k,"anticip_seal":anticip_seal,"lip_spread_mm":lip_spread*1000,"bridge_on":bridge_on,"profile_mm":str(profile),"male_nearest_base_mm":snappedf(nb*1000,0.1),"male_nearest_root_mm":snappedf(nr*1000,0.1),"male_axis_dist_mm":snappedf(naxis*1000,0.1),"male_verts_n":mv.size(),"proj_diag":proj_diag,')
# constroi ponte apos place inicial (pm2) e materiais
rep('''	tip_offset = Vector3(pm2["tip"]) - (bg(pskel,"DEF-Bone") + canal*piece_root_tip_len)''',
'''	build_bridge(stage)
	tip_offset = Vector3(pm2["tip"]) - (bg(pskel,"DEF-Bone") + canal*piece_root_tip_len)''')
rep('print("[v17] fases done', 'print("[v18] fases done')
# --- v18D/E/F: staging lento, centerline rigida, proj diag ---
rep('''func shot(name: String) -> void:
\tif seal_slide and stage != null:
\t\tcontrol(phase_s, phase_align, 0.0, 1.0/240.0); place_piece_coupled()  # v17 resync por shot
\tfor i in 4: await process_frame''',
'''func shot(name: String) -> void:
\tif shot_slow: Engine.time_scale = 0.02  # v18 staging: fisica quase parada na captura
\tif seal_slide and stage != null:
\t\tcontrol(phase_s, phase_align, 0.0, 1.0/240.0); place_piece_coupled()  # v17 resync por shot
\tfor i in (2 if shot_slow else 4): await process_frame
\tif shot_slow and seal_slide and stage != null:
\t\tcontrol(phase_s, phase_align, 0.0, 1.0/240.0); place_piece_coupled()  # v18 resync final
\t\tawait process_frame''')
rep('''\tprint("[shot] ", shot_prefix+name, " err=", img.save_png(OUT+"/"+shot_prefix+name+".png"))''',
'''\tprint("[shot] ", shot_prefix+name, " err=", img.save_png(OUT+"/"+shot_prefix+name+".png"))
\tEngine.time_scale = 1.0''')
rep('func place_piece_coupled() -> void:',
'''func compute_centerline_corr() -> void:
\tvar pm := piece_mesh()
\tvar tip_p: Vector3 = pm["tip"]
\tvar e1 := side - canal*side.dot(canal); e1 = e1.normalized()
\tvar e2 := canal.cross(e1).normalized()
\tvar acc := Vector2.ZERO; var cnt := 0
\tfor station in [40.0,60.0,80.0,100.0,130.0]:
\t\tvar lo := Vector2(1e9,1e9); var hi := Vector2(-1e9,-1e9); var nn := 0
\t\tfor pp in pm["verts"]:
\t\t\tvar relp: Vector3 = pp - tip_p
\t\t\tif absf(-relp.dot(canal)*1000.0 - station) < 7.0:
\t\t\t\tvar perp: Vector3 = relp - canal*relp.dot(canal)
\t\t\t\tvar uv := Vector2(perp.dot(e1), perp.dot(e2))
\t\t\t\tlo = lo.min(uv); hi = hi.max(uv); nn += 1
\t\tif nn > 0:
\t\t\tacc += (lo+hi)*0.5; cnt += 1
\t\t\tprint("[centerline-v18] station=",station," bbox_centro_mm=",(lo+hi)*500.0," n=",nn)
\tif cnt > 0:
\t\tvar avg := acc/cnt
\t\tcenterline_corr_vec = e1*avg.x + e2*avg.y
\tprint("[centerline-v18] corr_vec_mm=",centerline_corr_vec*1000)
func place_piece_coupled() -> void:''')
rep('''\tpenis.global_position += servo
\tthrust_extra = absf(servo_ax)
\tupdate_bridge()''',
'''\tpenis.global_position += servo
\tthrust_extra = absf(servo_ax)
\tif centerline_on and phase_align <= ALIGN_MAX:
\t\t# v18 translacao perp rigida centra haste visivel no anel;
\t\t# ponta dentro da boca desloca ~|corr| (tip_lat declarado)
\t\tpenis.global_position -= Quaternion(canal_setup, axis_des) * centerline_corr_vec * clampf(seal_k,0.0,1.0)
\tupdate_bridge()''')
rep("\tbuild_bridge(stage)", "\tcompute_centerline_corr()\n\tbuild_bridge(stage)")
rep('''\t# v18 distancia base/raiz/eixo a malha dele (superficie, nao osso)''',
'''\tif cam != null:
\t\tcam_close2(anchor)
\t\tprint("[proj18] ",tag," px_anchor=",cam.unproject_position(anchor),
\t\t\t" px_ring=",cam.unproject_position(ring.global_position) if ring else Vector2.ZERO,
\t\t\t" px_tip=",cam.unproject_position(tip),
\t\t\t" px_base=",cam.unproject_position(Vector3(pm["base"])),
\t\t\t" px_station80=",cam.unproject_position(tip-canal*0.080))
\t# v18 distancia base/raiz/eixo a malha dele (superficie, nao osso)''')
rep('"bend_on":bend_on,','"centerline_on":centerline_on,"centerline_corr_mm":str(centerline_corr_vec*1000),"shot_slow":shot_slow,"bend_on":bend_on,')

# --- v18F diag: hug por superficie/histograma + perfil rel ancora ---
rep("\tvar lip_rad := PackedFloat32Array(); var lip_ax := PackedFloat32Array(); var lip_hug := 0",
"\tvar lip_rad := PackedFloat32Array(); var lip_ax := PackedFloat32Array(); var lip_hug := 0\n\tvar hug_surf := {}; var rad_hist := [0,0,0,0,0]")
rep("""\t\t\t\tif rad2 >= 13.0 and rad2 <= 25.0 and absf(ax2*1000.0) <= 28.0: lip_hug += 1""",
"""\t\t\t\tvar hug2 := rad2 >= 13.0 and rad2 <= 25.0 and absf(ax2*1000.0) <= 28.0
\t\t\t\tif hug2: lip_hug += 1
\t\t\t\tvar sk2 := str(surf2["surface"])
\t\t\t\tif not hug_surf.has(sk2): hug_surf[sk2] = [0,0]
\t\t\t\thug_surf[sk2][1] += 1
\t\t\t\tif hug2: hug_surf[sk2][0] += 1
\t\t\t\tvar hb := 0 if rad2 < 8.0 else (1 if rad2 < 13.0 else (2 if rad2 <= 25.0 else (3 if rad2 <= 35.0 else 4)))
\t\t\t\trad_hist[hb] += 1""")
# perfil rel ancora (nao rel ponta): estacao = distancia atras da ancora
rep("\t\tfor p in pm[\"verts\"]:\n\t\t\tvar relp: Vector3 = p - tip\n\t\t\tif absf(-relp.dot(canal)*1000.0 - station) < 7.0:",
"\t\tfor p in pm[\"verts\"]:\n\t\t\tvar relp: Vector3 = p - anchor\n\t\t\tif absf(-relp.dot(canal)*1000.0 - station) < 7.0:")
rep('"centerline_on":centerline_on,','"hug_by_surf":str(hug_surf),"rad_hist":str(rad_hist),"centerline_on":centerline_on,')

# --- v18F morph labial autorado (blend shape seal_hug surf6/8) ---
rep('func update_ring() -> void:',
'''func build_lip_morph(st: Node) -> void:
\tif not lip_morph_on: return
\tupdate_face_frame()
\tvar mi := head_mi(st)
\tif mi == null or mi.skin == null: return
\tvar anch := anchor_now()
\tvar mats := []
\tfor bi in mi.skin.get_bind_count():
\t\tvar bidx := skin.find_bone(mi.skin.get_bind_name(bi))
\t\tif bidx < 0: bidx = mi.skin.get_bind_bone(bi)
\t\tmats.append(skin.global_transform * skin.get_bone_global_pose(bidx) * mi.skin.get_bind_pose(bi))
\tvar newmesh := ArrayMesh.new()
\tnewmesh.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
\tnewmesh.add_blend_shape("seal_hug")
\tvar moved := 0; var maxd := 0.0
\tfor si in mi.mesh.get_surface_count():
\t\tvar arrays := mi.mesh.surface_get_arrays(si)
\t\tvar verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
\t\tvar bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
\t\tvar weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
\t\tvar per := bones.size() / maxi(verts.size(),1) if bones.size() > 0 else 0
\t\tvar seal_verts := PackedVector3Array(); seal_verts.resize(verts.size())
\t\tfor vi in verts.size():
\t\t\tvar delta := Vector3.ZERO
\t\t\tif si in [6,8] and per > 0:
\t\t\t\tvar acc := Vector3.ZERO; var lipw := 0.0
\t\t\t\tvar msum: Basis = Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO)
\t\t\t\tfor k in per:
\t\t\t\t\tvar w := weights[vi*per+k]
\t\t\t\t\tif w > 0.0001:
\t\t\t\t\t\tacc += w * (mats[bones[vi*per+k]] * verts[vi])
\t\t\t\t\t\tvar bb: Basis = mats[bones[vi*per+k]].basis
						msum = Basis(msum.x+bb.x*w, msum.y+bb.y*w, msum.z+bb.z*w)
\t\t\t\t\t\tif mi.skin.get_bind_name(bones[vi*per+k]).begins_with("DEF-lip"): lipw += w
\t\t\t\tif lipw >= 0.5:
\t\t\t\t\tvar rel := acc - anch
\t\t\t\t\tvar ax := rel.dot(canal)
\t\t\t\t\tvar radial_vec := rel - canal*ax
\t\t\t\t\tvar rad := radial_vec.length()
\t\t\t\t\tif rad > 0.001:
\t\t\t\t\t\tvar fade := clampf(1.0 - absf(ax)/0.040, 0.0, 1.0)
\t\t\t\t\t\tvar wgt := clampf((lipw-0.5)*2.0, 0.0, 1.0) * fade
\t\t\t\t\t\tvar dr := clampf(0.019-rad, -0.006, 0.012)
\t\t\t\t\t\tvar dworld := (radial_vec/rad)*dr*wgt + canal*clampf(-ax*0.3,-0.004,0.004)*wgt
\t\t\t\t\t\tdelta = msum.inverse() * dworld
\t\t\t\t\t\tif dworld.length() > 0.001: moved += 1
\t\t\t\t\t\tmaxd = maxf(maxd, dworld.length())
\t\t\tseal_verts[vi] = verts[vi] + delta
\t\tvar seal_arrays := []; seal_arrays.resize(Mesh.ARRAY_MAX)
\t\tseal_arrays[Mesh.ARRAY_VERTEX] = seal_verts
\t\tseal_arrays[Mesh.ARRAY_NORMAL] = arrays[Mesh.ARRAY_NORMAL]
\t\tnewmesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [seal_arrays])
\t\tvar mat = mi.mesh.surface_get_material(si)
\t\tif mat: newmesh.surface_set_material(si, mat)
\tmi.mesh = newmesh
\tmi.set_blend_shape_value(0, 0.0)
\tprint("[lip-morph-v18] moved=",moved," max_delta_mm=",maxd*1000," surfaces=",newmesh.get_surface_count())
func update_ring() -> void:''')
rep("\tring.set_blend_shape_value(0, ring_k)",
"\tring.set_blend_shape_value(0, ring_k)\n\tif lip_morph_on and head_mi_cached != null:\n\t\thead_mi_cached.set_blend_shape_value(0, clampf(seal_k,0.0,1.0))")
rep("\tvar phases := [", "\tbuild_lip_morph(stage)\n\tvar phases := [")
rep('"centerline_on":centerline_on,','"lip_morph_on":lip_morph_on,"centerline_on":centerline_on,')

# skinned() inclui blend shape (metricas hug/max_local veem o morph)
rep("\t\tvar per := bones.size() / maxi(verts.size(),1)",
"\t\tvar per := bones.size() / maxi(verts.size(),1)\n\t\tvar bs_val := mi.get_blend_shape_value(0) if mi.get_blend_shape_count() > 0 else 0.0\n\t\tvar bs_verts := PackedVector3Array()\n\t\tif bs_val > 0.001 and mi.mesh.get_blend_shape_count() > 0:\n\t\t\tvar bsa := mi.mesh.surface_get_blend_shape_arrays(si)\n\t\t\tif bsa.size() > 0: bs_verts = bsa[0][Mesh.ARRAY_VERTEX]")
rep("\t\t\t\t\tacc += w * (mats[bones[vi*per+k]] * verts[vi])",
"\t\t\t\t\tvar ev: Vector3 = verts[vi].lerp(bs_verts[vi], bs_val) if bs_verts.size() == verts.size() else verts[vi]\n\t\t\t\t\tacc += w * (mats[bones[vi*per+k]] * ev)")

out = ROOT / "proj/render_v18.gd"
out.write_text(s)
print("ok", out, len(s))
