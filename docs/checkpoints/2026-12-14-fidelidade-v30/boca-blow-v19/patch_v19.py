#!/usr/bin/env python3
# V19: conexao peca x pelve dele legivel no wide (camera wide3 do lado
# oposto + ponte com flare + chao de referencia so nos wides, staging
# declarado) + camera v30roll limite corrigida (recuo/lateral) +
# max_local menor (selo osseo mais fraco + morph seal_hug mais forte +
# jaw menor + head_shift mais uniforme) + colo (y_factor/rebirth +
# media de impulso) sem perder hug maioria/haste anel/gramatica.
# Base V18F exata nas demais alavancas. Gera proj/render_v19.gd a
# partir do proj/render_v18.gd da copia.
import pathlib
ROOT = pathlib.Path(__file__).parent
s = (ROOT / "proj/render_v18.gd").read_text()
def rep(a, b, n=1):
    global s
    assert s.count(a) >= n, a[:90]
    s = s.replace(a, b, n)

rep('const OUT := "/home/hatch/workspace/scratch/boca-blow-v18-2026-12-14/renders"',
    'const OUT := "/home/hatch/workspace/scratch/boca-blow-v19-2026-12-14/renders"')
rep('var lip_morph_on := false',
'''var lip_morph_on := false
# v19 wide/colo/max_local
var morph_strong := false
var head_uniform2 := false
var ground_node: MeshInstance3D = null
var light_node: DirectionalLight3D = null
var colo_hist := {}  # role -> Array de impulse_y*120 (ultimos passos)''')

# candidatos v19 antes do V18: base = V18F exata
rep('\telif name.begins_with("V18"):',
'''\telif name.begins_with("V19"):
\t\t# base V18F EXATA + alavancas v19
\t\tauthor_T = Vector3(0.0,-0.020,0.0)
\t\tauthor_rt = Vector3(0.917,-0.389,0.090).normalized()*-0.12
\t\tauthor_rh = Vector3(0.917,-0.389,0.090).normalized()*-0.10
\t\tpitch_deg = 0.0; trunk_ext_rad = 0.35; head_ext_rad = deg_to_rad(25.0)
\t\tmale_pitch_deg = 15.0; canal_up_k = 0.65
\t\tstab_linear = 0.35; stab_tau = 0.35; head_shift_uniform = true
\t\tmale_share = 0.62; bob_share = 0.45; colo_rebirth = true
\t\tdrift_no_y_ant = false; drift_axial_gain = 0.80
\t\tseal_current = true; bob_cap = 0.028
\t\twithdraw_seal = 0.85; withdraw_follow = 0.035; suction_lip_canal = 0.007
\t\tseal_slide = true
\t\tcolo_rebirth_frac = 0.35; colo_y_factor = 0.0
\t\tslit_anchor = true; slit_off = RED_OFF; anchor_canal_off = RED_CANAL_OFF
\t\tred_anchor = true; ring_face_off = 0.004
\t\tcam_canal_off = 0.045
\t\tauthored_lips = true; lip_tube = 0.0070
\t\tbend_on = false
\t\tanticip_seal = 0.45
\t\tcenterline_on = true; shot_slow = true; bridge_on = true
\t\tjaw_max_v = 6.0; lip_spread = 0.009
\t\tseal_pull = 0.70; seal_cap = 0.014; seal_radius_off = 0.006
\t\tlip_morph_on = true
\t\tif name in ["V19A","V19B","V19C","V19F"]:
\t\t\t# max_local: selo osseo fraco, morph forte compensa o hug
\t\t\tseal_pull = 0.45; seal_cap = 0.010; seal_radius_off = 0.004
\t\t\tjaw_max_v = 5.0; lip_spread = 0.007
\t\t\tmorph_strong = true; head_uniform2 = true
\t\tif name in ["V19B"]:
\t\t\t# A piorou max_local antecipacao (55,1): head_uniform2 fora;
\t\t\t# colo acompanha parte do y dele + rebirth mais fundo
\t\t\thead_uniform2 = false
\t\t\tcolo_y_factor = 0.20; colo_rebirth_frac = 0.50
\t\tif name in ["V19C","V19F"]:
\t\t\t# B rejeitado (colo menor = suporte perdido, anchor_y -30..55):
\t\t\t# sem head_uniform2/colo; cabeca viaja menos, ele viaja mais
\t\t\thead_uniform2 = false
\t\t\tbob_cap = 0.020; male_share = 0.72
\t\tprint("[cand-v19] seal_pull=",seal_pull," seal_cap_mm=",seal_cap*1000,
\t\t\t" jaw_max=",jaw_max_v," morph_strong=",morph_strong,
\t\t\t" head_uniform2=",head_uniform2," colo_y_factor=",colo_y_factor,
\t\t\t" colo_rebirth_frac=",colo_rebirth_frac," bridge_on=",bridge_on)
\telif name.begins_with("V18"):''')
rep('cand_name.begins_with("V15") or cand_name.begins_with("V16") or cand_name.begins_with("V17") or cand_name.begins_with("V18")',
    'cand_name.begins_with("V15") or cand_name.begins_with("V16") or cand_name.begins_with("V17") or cand_name.begins_with("V18") or cand_name.begins_with("V19")')

# head_shift mais uniforme (menos stretch diferencial surf0)
rep('var weights14 := [["DEF-spine.001",0.65],["DEF-spine.002",0.8],["DEF-spine.003",0.92],["DEF-spine.006",1.0]] if head_shift_uniform else',
    'var weights14 := ([["DEF-spine.001",0.85],["DEF-spine.002",0.92],["DEF-spine.003",0.97],["DEF-spine.006",1.0]] if head_uniform2 else [["DEF-spine.001",0.65],["DEF-spine.002",0.8],["DEF-spine.003",0.92],["DEF-spine.006",1.0]]) if head_shift_uniform else')

# morph forte: fade axial maior, dr maior, peso com expoente <1
rep('var fade := clampf(1.0 - absf(ax)/0.040, 0.0, 1.0)',
    'var fade := clampf(1.0 - absf(ax)/(0.055 if morph_strong else 0.040), 0.0, 1.0)')
rep('var dr := clampf(0.019-rad, -0.006, 0.012)',
    'var dr := clampf(0.019-rad, -0.009 if morph_strong else -0.006, 0.017 if morph_strong else 0.012)')
rep('var dworld := (radial_vec/rad)*dr*wgt + canal*clampf(-ax*0.3,-0.004,0.004)*wgt',
    'var dworld := (radial_vec/rad)*dr*wgt + canal*clampf(-ax*0.3,-0.006 if morph_strong else -0.004,0.006 if morph_strong else 0.004)*wgt')
rep('head_mi_cached.set_blend_shape_value(0, clampf(seal_k,0.0,1.0))',
    'head_mi_cached.set_blend_shape_value(0, clampf(pow(seal_k,0.75) if morph_strong else seal_k,0.0,1.0))')

# ponte com flare na pelve (le como raiz, nao tubo fino) + entra mais
rep('cyl.top_radius = 0.021; cyl.bottom_radius = 0.031; cyl.height = 1.0',
    'cyl.top_radius = 0.020; cyl.bottom_radius = 0.052; cyl.height = 1.0  # v19 flare pelve')
rep('var b := target + dir*0.045', 'var b := target + dir*0.085  # v19 mergulha na pelve')

# camera v30roll corrigida: recuo + lateral (limite entrava no corpo)
rep('''func cam_v30roll(anch: Vector3) -> void:
\tupdate_face_frame()
\tvar fh3 := Vector3(facing.x,0,facing.z).normalized()
\tcam.fov = 32.0
\tcam.position = anch + canal*cam_canal_off + fh3*0.85 + side*0.18 + Vector3.UP*0.12
\tcam.look_at(anch + canal*cam_canal_off + Vector3(0,-0.06,0), canal)''',
'''func cam_v30roll(anch: Vector3) -> void:
\tupdate_face_frame()
\tvar fh3 := Vector3(facing.x,0,facing.z).normalized()
\tcam.fov = 30.0
\tcam.near = 0.02
\t# v19 recuo 0,85->1,08 + lateral 0,18->0,30: limite nao entra no corpo
\tcam.position = anch + canal*cam_canal_off + fh3*1.08 + side*0.30 + Vector3.UP*0.18
\tcam.look_at(anch + canal*cam_canal_off + Vector3(0,-0.06,0), canal)
func cam_wide3() -> void:
\t# v19 wide do lado oposto ao wide classico, enquadrando boca+raiz+
\t# pelve dele: a conexao peca x pelve tem de ler em perfil
\tupdate_face_frame()
\tvar anch := anchor_now()
\tvar mid := (anch + piece_base_anchor + male_pelvis) / 3.0
\tvar perp := Vector3(canal.z, 0, -canal.x).normalized()
\tif perp.dot(Vector3(1.75,0,-1.75)) < 0: perp = -perp  # mesmo lado do wide (oposto ocluia: DIAG)
\tcam.fov = 40.0
\tcam.near = 0.02
\tcam.position = mid + perp*2.05 + Vector3.UP*0.58
\tcam.look_at(mid + Vector3(0,-0.02,0), Vector3.UP)
\tprint("[wide3-v19] cam=",cam.position," mid=",mid," perp=",perp,
\t\t" px_anchor=",cam.unproject_position(anch),
\t\t" px_root=",cam.unproject_position(piece_base_anchor),
\t\t" px_pelvis=",cam.unproject_position(male_pelvis))''')
# v30roll inline no loop de fases usa a funcao corrigida
rep('''\t\tcam.fov = 32.0
\t\tcam.position = anch_f + canal*cam_canal_off + fh_f*0.85 + side*0.18 + Vector3.UP*0.12
\t\tcam.look_at(anch_f + canal*cam_canal_off + Vector3(0,-0.06,0), canal)
\t\tawait shot("depois_v30roll_"+ph[0])''',
'''\t\tcam_v30roll(anch_f)
\t\tawait shot("depois_v30roll_"+ph[0])''')
rep('''\t\t\tcam.fov = 32.0
\t\t\tcam.position = anch2 + fh*0.85 + side*0.18 + Vector3.UP*0.12
\t\t\tcam.look_at(anch2 + Vector3(0,-0.06,0), canal)  # up=canal: haste vertical no quadro (roll medido)''',
'''\t\t\tcam_v30roll(anch2)  # v19 camera corrigida''')

# chao de referencia + sombra so nos wides (staging declarado)
rep('func cam_close2(anch: Vector3) -> void:',
'''func build_ground(st: Node) -> void:
\tvar disc := CylinderMesh.new()
\tdisc.top_radius = 1.7; disc.bottom_radius = 1.7; disc.height = 0.01
\tdisc.radial_segments = 48
\tground_node = MeshInstance3D.new(); ground_node.name = "ChaoRefV19"
\tground_node.mesh = disc
\tvar gmat := StandardMaterial3D.new()
\tgmat.albedo_color = Color(0.15,0.15,0.17); gmat.roughness = 0.95
\tground_node.set_surface_override_material(0, gmat)
\tground_node.position = Vector3(0.0,-0.006,-0.25)
\tground_node.visible = false
\tst.add_child(ground_node)
\tlight_node = st.get_node_or_null("Light") as DirectionalLight3D
\tprint("[ground-v19] chao ref + light=", light_node != null)
func set_wide_staging(on: bool) -> void:
\tif ground_node: ground_node.visible = on
\tif light_node: light_node.shadow_enabled = on
func cam_close2(anch: Vector3) -> void:''')
rep('\tbuild_lip_morph(stage)\n\tvar phases := [',
    '\tbuild_lip_morph(stage)\n\tbuild_ground(stage)\n\tvar phases := [')
# wide3 + staging no loop de fases
rep('''\t\tcam.fov = 42.0
\t\tcam.position = Vector3(1.75,1.0,-1.75); cam.look_at(Vector3(0.0,0.38,-0.25),Vector3.UP)
\t\tawait shot("depois_wide_"+ph[0])''',
'''\t\tset_wide_staging(true)
\t\tcam.fov = 42.0
\t\tcam.position = Vector3(1.75,1.0,-1.75); cam.look_at(Vector3(0.0,0.38,-0.25),Vector3.UP)
\t\tawait shot("depois_wide_"+ph[0])
\t\tcam_wide3()
\t\tawait shot("depois_wide3_"+ph[0])''')
rep('''\t\tcam_close2(anchor_now())
\t\tawait shot("depois_close2_"+ph[0])''',
'''\t\tset_wide_staging(false)
\t\tcam_close2(anchor_now())
\t\tawait shot("depois_close2_"+ph[0])''')
rep('''\t\tupdate_face_frame()
\t\tvar anch_f := anchor_now()''',
'''\t\tset_wide_staging(true)
\t\tupdate_face_frame()
\t\tvar anch_f := anchor_now()''')
rep('''\t\tcam_v30roll(anch_f)
\t\tawait shot("depois_v30roll_"+ph[0])''',
'''\t\tset_wide_staging(false)
\t\tcam_v30roll(anch_f)
\t\tawait shot("depois_v30roll_"+ph[0])''')

# colo: historico de impulso p/ media (instante e ruidoso)
rep('''\t\t\ts_eff = control(ph[1],ph[2],ph[3],1.0/60.0)
\t\t\tplace_piece_coupled(); apply_wrench(stage)
\t\t\tawait physics_frame''',
'''\t\t\ts_eff = control(ph[1],ph[2],ph[3],1.0/60.0)
\t\t\tplace_piece_coupled(); apply_wrench(stage)
\t\t\tawait physics_frame
\t\t\tif step >= 60:  # v19 media colo ultimos 30 passos da fase
\t\t\t\tvar hyb_h = stage.get("_hybrid"); var core_h = hyb_h.core
\t\t\t\tfor role_h in hyb_h._roles:
\t\t\t\t\tvar b_h = core_h.bodies[role_h]
\t\t\t\t\tif b_h.grounded and b_h.support_body and String(b_h.support_body.name) == "ColoDele":
\t\t\t\t\t\tif not colo_hist.has(role_h): colo_hist[role_h] = []
\t\t\t\t\t\tcolo_hist[role_h].append(b_h.impulse_y*120.0)''')
rep('\t\tmeasure_phase("depois_"+ph[0],s_eff,ph[2],stage)',
    '\t\tmeasure_phase("depois_"+ph[0],s_eff,ph[2],stage)\n\t\tcolo_hist.clear()')
rep('''\tvar hyb = st.get("_hybrid"); var core = hyb.core
\tvar m: Dictionary = hyb.measure()
\tvar colo_roles := []''',
'''\tvar colo_avg := {}
\tfor role_a in colo_hist:
\t\tvar arr_a: Array = colo_hist[role_a]
\t\tif arr_a.size() > 0:
\t\t\tvar sum_a := 0.0
\t\t\tfor v_a in arr_a: sum_a += float(v_a)
\t\t\tcolo_avg[role_a] = snappedf(sum_a/arr_a.size(),0.1)
\tvar hyb = st.get("_hybrid"); var core = hyb.core
\tvar m: Dictionary = hyb.measure()
\tvar colo_roles := []''')
rep('"hug_by_surf":str(hug_surf),',
    '"colo_avg_N":colo_avg,"morph_strong":morph_strong,"head_uniform2":head_uniform2,"hug_by_surf":str(hug_surf),')
rep('print("[v18] fases done', 'print("[v19] fases done')

out = ROOT / "proj/render_v19.gd"
out.write_text(s)
print("ok", out, len(s))
