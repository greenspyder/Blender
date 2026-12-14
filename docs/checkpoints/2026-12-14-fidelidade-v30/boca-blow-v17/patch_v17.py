#!/usr/bin/env python3
# V17: ancora superficie vermelha medida em render (diag projecao) +
# selo deslizante na retirada (sem donut) + colo desacoplado do y da raiz
# (rebirth fracionario, colo_y_factor=0, drift persegue y) sem saturar
# servo da antecipacao (male+bob somam a viagem, ganho axial do drift).
# Base V16B exata nas demais alavancas. Gera proj/render_v17.gd a partir
# do proj/render_v16.gd da copia.
import pathlib
ROOT = pathlib.Path(__file__).parent
s = (ROOT / "proj/render_v16.gd").read_text()
def rep(a, b, n=1):
    global s
    assert s.count(a) >= n, a[:90]
    s = s.replace(a, b, n)

rep('const OUT := "/home/hatch/workspace/scratch/boca-blow-v16-2026-12-14/renders"',
    'const OUT := "/home/hatch/workspace/scratch/boca-blow-v17-2026-12-14/renders"')
rep('var solver_y_clamp := 0.025',
'''var solver_y_clamp := 0.025
# v17 superficie vermelha / selo deslizante / colo desacoplado
var proj_diag := false
var seal_slide := false
var ring_face_off := 0.0
var colo_rebirth_frac := 1.0
var drift_axial_gain := 0.30
var red_anchor := false''')
# candidatos v17 antes do V16
rep('\telif name.begins_with("V16"):',
'''\telif name.begins_with("V17"):
\t\t# base V16B EXATA + alavancas v17
\t\tauthor_T = Vector3(0.0,-0.020,0.0)
\t\tauthor_rt = Vector3(0.917,-0.389,0.090).normalized()*-0.12
\t\tauthor_rh = Vector3(0.917,-0.389,0.090).normalized()*-0.10
\t\tpitch_deg = 0.0; trunk_ext_rad = 0.35; head_ext_rad = deg_to_rad(25.0)
\t\tmale_pitch_deg = 15.0; canal_up_k = 0.65
\t\tstab_linear = 0.35; stab_tau = 0.35; head_shift_uniform = true
\t\tmale_share = 0.40; bob_share = 0.45; colo_rebirth = true
\t\tdrift_no_y_ant = true
\t\tseal_pull = 0.35; seal_cap = 0.008; seal_current = true; bob_cap = 0.028
\t\twithdraw_seal = 0.50; withdraw_follow = 0.035; suction_lip_canal = 0.007
\t\tseal_radius_off = -0.001
\t\tslit_anchor = true; slit_off = SLIT_OFF; anchor_canal_off = SLIT_CANAL_OFF
\t\tcam_canal_off = 0.045
\t\tauthored_lips = true; lip_tube = 0.0070
\t\tif name == "V17DIAG":
\t\t\tproj_diag = true
\t\telse:
\t\t\t# selo deslizante + colo desacoplado + servo antecipacao
\t\t\tseal_slide = true; withdraw_seal = 0.85
\t\t\tcolo_rebirth_frac = 0.35; colo_y_factor = 0.0
\t\t\tdrift_no_y_ant = false; drift_axial_gain = 0.80
\t\t\tmale_share = 0.55; bob_cap = 0.036
\t\tif name == "V17F":
\t\t\tred_anchor = true; slit_off = RED_OFF; anchor_canal_off = RED_CANAL_OFF
\t\t\tring_face_off = 0.004; male_share = 0.62; bob_cap = 0.028
\t\tif name == "V17A":
\t\t\t# ancora na superficie vermelha medida (diag projecao v17)
\t\t\tred_anchor = true; slit_off = RED_OFF; anchor_canal_off = RED_CANAL_OFF
\t\t\tring_face_off = 0.004
\t\tif name == "V17B":
\t\t\t# metade do caminho p/ superficie vermelha
\t\t\tred_anchor = true; slit_off = RED_OFF_HALF; anchor_canal_off = RED_CANAL_OFF
\t\t\tring_face_off = 0.004
\t\t# V17C: ancora V16B + selo/colo/servo (controle)
\t\tprint("[cand-v17] proj_diag=",proj_diag," seal_slide=",seal_slide,
\t\t\t" red_anchor=",red_anchor," slit_off_mm=",slit_off*1000,
\t\t\t" anchor_canal_off_mm=",anchor_canal_off*1000,
\t\t\t" colo_rebirth_frac=",colo_rebirth_frac," colo_y_factor=",colo_y_factor,
\t\t\t" drift_no_y_ant=",drift_no_y_ant," drift_axial_gain=",drift_axial_gain,
\t\t\t" male_share=",male_share," bob_share=",bob_share," bob_cap_mm=",bob_cap*1000,
\t\t\t" withdraw_seal=",withdraw_seal," ring_face_off_mm=",ring_face_off*1000)
\telif name.begins_with("V16"):''')
# offsets vermelhos (preenchidos apos diag; placeholder = mouth_bones rel centroide)
rep('const SLIT_CANAL_OFF := 0.002',
'''const SLIT_CANAL_OFF := 0.002
const RED_OFF := Vector3(0.0004, 0.0032, 0.0041)  # diag proj: surf6 frontal15 rel centroide
const RED_OFF_HALF := Vector3(0.0007, 0.00295, 0.00155)
const RED_CANAL_OFF := 0.0''')
# male_only inclui V17 (armadilha v16)
rep('cand_name.begins_with("V15") or cand_name.begins_with("V16")',
    'cand_name.begins_with("V15") or cand_name.begins_with("V16") or cand_name.begins_with("V17")')
# colo rebirth fracionario (desacopla y do colo do y da raiz)
rep('var mm_y := (geo_male_total + drift_comp_total - colo_applied).y',
    'var mm_y := (geo_male_total + drift_comp_total - colo_applied).y * colo_rebirth_frac  # v17 desacoplado')
# ganho axial do drift
rep('var corr := (err_d-err_ax) + err_ax*0.30',
    'var corr := (err_d-err_ax) + err_ax*drift_axial_gain')
# axial_des coerente com viagem male+bob (raiz persegue s real)
rep('var axial_des := 0.134 + (s+0.040)*male_share',
    'var axial_des := 0.134 + (s+0.040)*(male_share+bob_share)  # v17')
# selo deslizante: anel acompanha a ponta na retirada, sem donut solto
rep('''	ring_k = clampf(seal_k,0.0,1.0) * (1.0 if phase_s < 0.005 else 0.5)  # v15 retirada: anel parcial''',
'''	ring_k = clampf(seal_k,0.0,1.0) * (1.0 if phase_s < 0.005 else 0.5)  # v15 retirada: anel parcial
	if seal_slide: ring_k = clampf(seal_k,0.0,1.0)  # v17 selo inteiro deslizando''')
rep('''	ring.global_transform = Transform3D(Basis(q) * Basis.from_scale(Vector3(1.0,flat,lerpf(1.0,0.55,ring_k))),
		anch + facing*0.002 - shaft_n*0.002*ring_k)  # v11 achatado axial, sem bola sob queixo''',
'''	var slide := 0.0
	if seal_slide and phase_s > 0.005 and seal_k > 0.05:
		slide = clampf(phase_s + 0.004, 0.0, 0.045)  # labio atras da ponta saindo
	ring.global_transform = Transform3D(Basis(q) * Basis.from_scale(Vector3(1.0,flat,lerpf(1.0,0.55,ring_k))),
		anch + facing*(0.002+ring_face_off) - shaft_n*(0.002*ring_k + slide))  # v17 slide''')
# diag projecao render: onde cada ponto cai na tela close2/frontal2/v30roll
rep('func apply_head_shift(shift: Vector3) -> void:',
'''func proj_diag_fn(tag: String, st: Node) -> void:
	update_face_frame()
	var mi := head_mi(st)
	var anch := anchor_now(); var cen := lip_centroid_now(); var mb := mouth_bones(skin)
	var model: Node3D = st.get("_model")
	print("[proj-transforms] ", tag, " head_mi_global=", mi.global_transform,
		" skin_global=", skin.global_transform, " model_global=", model.global_transform,
		" mi_skeleton=", mi.skeleton, " mi_aabb=", mi.get_aabb())
	var surfs := skinned(mi, skin)
	var pts := {"anchor":anch, "centroid":cen, "mouth_bones":mb,
		"corner_mid":(bg(skin,"DEF-lip.T.L.001")+bg(skin,"DEF-lip.B.L.001")+bg(skin,"DEF-lip.T.R.001")+bg(skin,"DEF-lip.B.R.001"))*0.25,
		"chin":bg(skin,"DEF-chin"), "spine006":bg(skin,"DEF-spine.006"),
		"ring":ring.global_position if ring else Vector3.ZERO,
		"tip":piece_mesh()["tip"]}
	for surf in surfs:
		var si: int = surf["surface"]
		if not (si in [0,5,6,7,8]): continue
		var world: PackedVector3Array = surf["world"]
		var c := Vector3.ZERO; var n := 0
		var fc := Vector3.ZERO; var fn := 0
		var fs := []
		for vi in world.size():
			if si in [5,7] or surf["lipw"][vi] >= 0.5:
				c += world[vi]; n += 1; fs.append((world[vi]-mb).dot(facing))
		if n == 0: continue
		c /= n; fs.sort()
		var thr: float = fs[int(fs.size()*0.85)]
		for vi in world.size():
			if (si in [5,7] or surf["lipw"][vi] >= 0.5) and (world[vi]-mb).dot(facing) >= thr:
				fc += world[vi]; fn += 1
		if fn > 0: fc /= fn
		pts["surf"+str(si)+"_centroid"] = c
		pts["surf"+str(si)+"_frontal15"] = fc
		pts["surf"+str(si)+"_frontal15_mi_global"] = mi.global_transform * fc
	for camname in ["close2","frontal2","v30roll"]:
		if camname == "close2": cam_close2(anch)
		elif camname == "frontal2": cam_frontal2(anch)
		else: cam_v30roll(anch)
		for k in pts:
			var p: Vector3 = pts[k]
			print("[proj] ", tag, " cam=", camname, " pt=", k,
				" px=", cam.unproject_position(p),
				" rel_anchor_face_mm=", Vector3((p-anch).dot(side),(p-anch).dot(head_up),(p-anch).dot(facing))*1000,
				" rel_anchor_canal_mm=", (p-anch).dot(canal)*1000,
				" world=", p)
func apply_head_shift(shift: Vector3) -> void:''')
rep('''		if ph[0] in ["1_antecipacao","2_contato"]: slit_diag(ph[0], stage)''',
'''		if ph[0] in ["1_antecipacao","2_contato"]: slit_diag(ph[0], stage)
		if proj_diag and ph[0] in ["2_contato","3_retirada_succao"]: proj_diag_fn(ph[0], stage)''')
# v30roll do loop usa cam_canal_off (v16 so close2/frontal2)
rep('''		cam.fov = 32.0
		cam.position = anch_f + fh_f*0.85 + side*0.18 + Vector3.UP*0.12
		cam.look_at(anch_f + Vector3(0,-0.06,0), canal)
		await shot("depois_v30roll_"+ph[0])''',
'''		cam.fov = 32.0
		cam.position = anch_f + canal*cam_canal_off + fh_f*0.85 + side*0.18 + Vector3.UP*0.12
		cam.look_at(anch_f + canal*cam_canal_off + Vector3(0,-0.06,0), canal)
		await shot("depois_v30roll_"+ph[0])''')
rep("func shot(name: String) -> void:\n\tfor i in 4: await process_frame\n\tvar img: Image = vp.get_texture().get_image()",
    "func shot(name: String) -> void:\n"
    "\tif seal_slide and stage != null:\n"
    "\t\tcontrol(phase_s, phase_align, 0.0, 1.0/240.0); place_piece_coupled()  # v17 resync por shot\n"
    "\tfor i in 4: await process_frame\n"
    "\tvar img: Image = vp.get_texture().get_image()\n"
    "")
# resync staging: fisica segue durante shots wide/wide2 e peca/anel ficavam
# p/ tras da cabeca (boca vermelha acima/dir da haste = lag de staging)
rep("\t\tmeasure_phase(\"depois_\"+ph[0],s_eff,ph[2],stage)",
    "\t\tmeasure_phase(\"depois_\"+ph[0],s_eff,ph[2],stage)\n"
    "\t\tif not proj_diag:\n"
    "\t\t\tcontrol(s_eff, ph[2], ph[3], 1.0/240.0); place_piece_coupled()  # v17 resync")
rep('print("[v16] fases done', 'print("[v17] fases done')
rep('"slit_anchor":slit_anchor,',
    '"proj_diag":proj_diag,"seal_slide":seal_slide,"red_anchor":red_anchor,"colo_rebirth_frac":colo_rebirth_frac,"colo_y_factor":colo_y_factor,"drift_axial_gain":drift_axial_gain,"ring_face_off_mm":ring_face_off*1000,"slit_anchor":slit_anchor,')
out = ROOT / "proj/render_v17.gd"
out.write_text(s)
print("ok", out, len(s))
