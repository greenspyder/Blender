extends SceneTree
## V6 scratch blow: colisor colo/coxa dele (contato real pelve/peito, sem plant
## de tronco) + hibrido CONTINUO durante o ciclo + peca acoplada a pelve dele
## (base ancorada, thrust ao longo do eixo, escala medida) + selo labial na
## centerline. Base v5 K (plant declarado) substituida; nao repete
## trunk_linear/grip/palmas/total.
## Hide normativo: dress_001* + panties_001* (prefixo com *) apenas;
## body_010* nunca oculto (D2). Probe de contagem em make_stage.
## V11: projecao geometrica da raiz sobre a linha do canal (nao so
## distancia), osso raiz ancorado, selo achatado, bend CCD da peca.
const OUT := "/home/hatch/workspace/scratch/boca-blow-v19-2026-12-14/renders"
const JAW_MAX := 4.2
const DEPTH_MAX := 0.055
const ALIGN_MAX := 0.018
const PIECE_RADIUS := 0.019
const PIECE_LEN := 0.230

var vp: SubViewport
var stage: Node
var skin: Skeleton3D
var skel: Skeleton3D
var cam: Camera3D
var facing := Vector3(0,0,1)
var head_up := Vector3.UP
var side := Vector3.RIGHT
var axis := Vector3(0.7,0.6,-0.2).normalized() # base dele -> ponta, entra na boca
var penis: Node3D
var pskel: Skeleton3D
var jaw_deg := 0.0
var jaw_sign := 1.0
var resistance := 0.0
var suction := 0.0
var seal_k := 0.0
var base_local := {}
var ref_base_local := {}
var anchor_offset := Vector3.ZERO
var face_base_verts := PackedVector3Array()
var spine006_base_world := Vector3.ZERO
var hair_nodes := []
var piece_base_anchor := Vector3.ZERO # raiz autorada da peca (pelve dele)
var male_pelvis := Vector3.ZERO
var thrust := 0.0
var head_shift := Vector3.ZERO
var last_wrench := {}
var wrench_budget := 0.0
var limb_torque_factor := 0.0
var stiction_k := 0.0
var wrench_exclude_palm := false
var s_neutral := -0.027
var canal := Vector3.UP
var anchor_settled := Vector3.ZERO
var lean_vec := Vector3.ZERO
var tip_target := Vector3.ZERO
var tip_ext := 0.06
var lip_base_world := {}
var phase_align := 0.0
var phase_s := 0.0
var piece_base_basis := Basis.IDENTITY
var piece_root_tip_len := 0.164
var piece_bone_rots := {}
var cand_name := "L"
var baked := false
var author_T := Vector3(0.205,0.0202,0.1027)
var author_rt := Vector3(0.07152,0.7316,-0.646598)
var author_rh := Vector3(0.014437,0.192913,-0.350602)
var author_M := Vector3(-0.142984,-0.003082,-0.055984)
var ring: MeshInstance3D = null
var ring_k := 0.0
var shaft_axis := Vector3.UP
var tip_offset := Vector3.ZERO
var lip_verts := []  # {pos, binds:[{mat_idx,w}]} surf8 skin.lips lipw>=0.5
var lip_bind_bones := []  # bind idx -> bone idx skin
var lip_bind_poses := []
var head_mi_cached: MeshInstance3D = null
var _anchor_cache := Vector3.ZERO
var _anchor_frame := -1
var thrust_extra := 0.0
var canal_setup := Vector3.UP
var tip_local := Vector3.ZERO
var colo_body: StaticBody3D = null
var male_phase_offset := Vector3.ZERO
var solver_rounds := []
var bend_on := false  # v11b: bend CCD descartado (dobrava/escalava a malha)
var geo_male_total := Vector3.ZERO
var geo_her_total := Vector3.ZERO
var drift_comp_total := Vector3.ZERO  # v12 compensacao drift ancora (ele segue)
var colo_applied := Vector3.ZERO      # v12 quanto o colisor colo acompanhou (creep)
var colo_y_factor := 0.0              # v12 fracao do y que o colo acompanha
var creep_stopped := false
var anchor_y_settled := 0.0
var tip_local_real := Vector3.ZERO
var tip_cached := false
# v13 rotacao do arranjo / face camera / canal desacoplado
var pitch_deg := 0.0        # pitch rigido do arranjo (ela+ele+raiz) em torno do pivo
var head_ext_rad := 0.0     # extensao cabeca (oposta a flexao v12), distribuida
var canal_up_k := 0.0       # desacoplamento canal->vertical do mundo (0=v12)
var canal_face := Vector3.UP
var arranjo_piece_root := Vector3.ZERO
var arranjo_piece_set := false
var shot_prefix := ""
var probe13 := false
var trunk_ext_rad := 0.0    # v13D extensao tronco distribuida (apoio/pernas intactos)
var male_pitch_deg := 0.0   # v13D ele gira em torno da pelve (sentado/de frente)
# v14 estabilizacao extensao + ancora/anel
var stab_linear := 0.1      # linear_spring_factor tronco/cabeca (v13=0,1)
var stab_tau := 0.0         # assist angular lumbar/chest/head, fracao max_torque
var anchor_canal_off := 0.0 # ancora sobe ao longo do canal rumo a boca visual
var male_share := 0.70      # fracao da viagem de fase dele (v13=0,70)
var bob_share := 0.30       # fracao do bob dela (v13=0,30)
var colo_rebirth := false   # colo renasce no y pos-solver (creep lento)
var colo_rebirth_applied := Vector3.ZERO
var head_shift_uniform := false
# v15 drift sem y antecipacao + selo malha + retirada/succao + cameras
var drift_no_y_ant := false # corr.y=0 com s>5mm e vel>0 (antecipacao)
var drift_y_ant_total := 0.0
var seal_pull := 0.55       # v14=0,55
var seal_cap := 0.006       # v14=6mm
var seal_radius_off := -0.002
var withdraw_seal := 0.0    # seal_k alvo durante a retirada (v14=0)
var withdraw_follow := 0.020 # head follow -canal na succao (v14=20mm)
var suction_lip_canal := 0.0 # protracao labial -canal na succao
var bob_cap := 0.040
var seal_current := false   # base labial corrigida pela translacao da ancora
var lip_anchor_base := Vector3.ZERO
const SLIT_OFF := Vector3(0.001, 0.0027, -0.001)  # fenda pares T-B rel centroide (diag contato)
const SLIT_CANAL_OFF := 0.002
const RED_OFF := Vector3(0.0004, 0.0032, 0.0041)  # diag proj: surf6 frontal15 rel centroide
const RED_OFF_HALF := Vector3(0.0007, 0.00295, 0.00155)
const RED_CANAL_OFF := 0.0
# v16 fenda visual + labios autorados
var slit_anchor := false
var slit_off := Vector3.ZERO  # mm->m em (side,head_up,facing) rel centroide surf8
var authored_lips := false
var lip_tube := 0.0038
var jaw_max_v := 4.2
var cam_canal_off := 0.0
var solver_y_clamp := 0.025
# v17 superficie vermelha / selo deslizante / colo desacoplado
var proj_diag := false
var seal_slide := false
var ring_face_off := 0.0
var colo_rebirth_frac := 1.0
var drift_axial_gain := 0.30
var red_anchor := false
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
var lip_morph_on := false
# v19 wide/colo/max_local
var morph_strong := false
var head_uniform2 := false
var ground_node: MeshInstance3D = null
var light_node: DirectionalLight3D = null
var colo_hist := {}  # role -> Array de impulse_y*120 (ultimos passos)

func _init() -> void: _run.call_deferred()
func bg(s: Skeleton3D, n: String) -> Vector3:
	var i := s.find_bone(n)
	return (s.global_transform * s.get_bone_global_pose(i)).origin if i >= 0 else Vector3.ZERO
func mouth_bones(s: Skeleton3D) -> Vector3:
	return (bg(s,"DEF-lip.T.L")+bg(s,"DEF-lip.T.R")+bg(s,"DEF-lip.B.L")+bg(s,"DEF-lip.B.R"))*0.25
func shot(name: String) -> void:
	if shot_slow: Engine.time_scale = 0.02  # v18 staging: fisica quase parada na captura
	if seal_slide and stage != null:
		control(phase_s, phase_align, 0.0, 1.0/240.0); place_piece_coupled()  # v17 resync por shot
	for i in (2 if shot_slow else 4): await process_frame
	if shot_slow and seal_slide and stage != null:
		control(phase_s, phase_align, 0.0, 1.0/240.0); place_piece_coupled()  # v18 resync final
		await process_frame
	var img: Image = vp.get_texture().get_image()

	print("[shot] ", shot_prefix+name, " err=", img.save_png(OUT+"/"+shot_prefix+name+".png"))
	Engine.time_scale = 1.0

func make_stage() -> Node:
	var packed: PackedScene = load("res://ui/menu_v2/pose_stage.tscn")
	var st: Node = packed.instantiate()
	st.set_meta("pose_id","blow")
	st.set_meta("pose_script_path","res://poses/hibana_blow.gd")
	vp.add_child(st)
	for i in 12: await process_frame
	st.get_node("CanvasLayer").visible = false
	var c: Camera3D = st.get_node("Camera3D")
	var la = c.find_child("RealtimeLineart", true, false)
	if la: la.visible = false
	# hide normativo dress_001* + panties_001* com probe de contagem
	# (busca em todo o palco); body_010* nunca oculto.
	var cnt := {"dress_001*":0,"panties_001*":0,"body_010*":0}
	var names := {"dress_001*":[],"panties_001*":[],"body_010*":[]}
	for n in st.find_children("*","MeshInstance3D",true,false):
		var nm := String(n.name)
		for pref in cnt.keys():
			if nm.begins_with(String(pref).trim_suffix("*")):
				cnt[pref] = int(cnt[pref])+1; names[pref].append(nm)
	print("[hide-probe] ", JSON.stringify({"counts":cnt,"names":names}))
	for n in st.find_children("*","MeshInstance3D",true,false):
		var nm2 := String(n.name)
		if nm2.begins_with("dress_001") or nm2.begins_with("panties_001"):
			n.visible = false; print("[hide] ",nm2)
	var body010_vis := 0
	for n in st.find_children("*","MeshInstance3D",true,false):
		if String(n.name).begins_with("body_010") and n.visible: body010_vis += 1
	print("[hide-probe-after] body_010*_visible=",body010_vis,
		" panties_001*_found=",cnt["panties_001*"])
	return st

func drop_stage(st: Node) -> void:
	vp.remove_child(st)
	st.queue_free()
	for i in 6: await process_frame

# ---- colisor colo/coxa dele: capsulas estaticas nos eixos osseos dele,
# camada ground (grounded do segment.gd exige layer&ground_mask e normal.y>=0,45)
func add_capsule(body: StaticBody3D, a: Vector3, b: Vector3, r: float, down: float) -> void:
	var dir := b - a
	var len := dir.length()
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = r
	cap.height = len + r  # altura total incl. calotas (Godot 4)
	col.shape = cap
	col.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, dir.normalized())),
		(a+b)*0.5 + Vector3(0,-down,0))
	body.add_child(col)

func add_lap_colliders(st: Node, variant: String) -> StaticBody3D:
	var male: Skeleton3D = st.get("_male_skeleton")
	var hyb = st.get("_hybrid"); var core = hyb.core
	var r_thigh := 0.060; var r_pelvis := 0.085; var down := 0.0; var fric := 0.8
	if variant.begins_with("M2"): r_thigh = 0.045; r_pelvis = 0.070; down = 0.030
	if variant.begins_with("M3"): r_thigh = 0.075; r_pelvis = 0.100; fric = 1.0
	if variant.begins_with("M5"): down = 0.120  # topo da capsula tangente ao bottom autorado do peito
	if variant.begins_with("S"): r_thigh = 0.058; r_pelvis = 0.070; fric = 0.9
	var body := StaticBody3D.new()
	colo_body = body
	body.name = "ColoDele"
	body.collision_layer = int(core.profile.ground_mask)
	body.collision_mask = 8  # segment_layer
	var mat := PhysicsMaterial.new()
	mat.friction = fric; mat.bounce = 0.0
	body.physics_material_override = mat
	st.add_child(body)
	add_capsule(body, bg(male,"DEF-thigh.R"), bg(male,"DEF-shin.R"), r_thigh, down)
	add_capsule(body, bg(male,"DEF-thigh.L"), bg(male,"DEF-shin.L"), r_thigh, down)
	add_capsule(body, bg(male,"DEF-spine"), bg(male,"DEF-spine.001"), r_pelvis, down)
	add_capsule(body, bg(male,"DEF-shin.R"), bg(male,"DEF-foot.R"), r_thigh*0.8, down)
	print("[colo] variant=",variant," r_thigh=",r_thigh," r_pelvis=",r_pelvis,
		" down=",down," friction=",fric," layer=",body.collision_layer)
	if variant.begins_with("M4"):
		# teste declarado: caixa sob a pelve DELA (topo no bottom autorado) --
		# nao e corpo dele; so mede quanto do erro e falta de apoio da pelve.
		var pel: RigidBody3D = core.bodies["pelvis"]
		var top_y: float = core._segment_bottom_y("pelvis")
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(0.36,0.05,0.32)
		col.shape = box
		col.global_position = Vector3(pel.global_position.x, top_y-0.025, pel.global_position.z)
		body.add_child(col)
		print("[colo] M4 caixa sob pelve dela top_y=",top_y," centro=",col.global_position)
	if variant.begins_with("M6") or variant.begins_with("M7"):
		# superficie de apoio do colo: caixas planas (normal +Y) com topo no
		# bottom autorado de cada segmento, eixo ao longo do tronco dela;
		# forca so via contato/friccao, impulso auditavel por papel.
		var trunk_dir: Vector3 = (core.bodies["chest"].global_position - core.bodies["pelvis"].global_position)
		trunk_dir.y = 0.0; trunk_dir = trunk_dir.normalized()
		var yaw := atan2(-trunk_dir.z, trunk_dir.x)
		var roles := ["pelvis","lumbar","chest"] if variant.begins_with("M6") else ["lumbar","chest"]
		for role in roles:
			var seg: RigidBody3D = core.bodies[role]
			var top_y2: float = core._segment_bottom_y(role)
			var col2 := CollisionShape3D.new()
			var box2 := BoxShape3D.new()
			box2.size = Vector3(0.36,0.05,0.34)
			col2.shape = box2
			col2.global_transform = Transform3D(Basis(Vector3.UP,yaw),
				Vector3(seg.global_position.x, top_y2-0.025, seg.global_position.z))
			body.add_child(col2)
			print("[colo] caixa apoio ",role," top_y=",top_y2," centro=",col2.global_position)
	return body

# capsulas fieis a pele dela: peito r109->65, lombar 69->45, palma esfera
# r51->30, antebraco 26->22 (medidos na sonda; volume gordo ejetava no v6)
func skin_capsules(st: Node, variant: String) -> void:
	if variant.begins_with("S1"): print("[skin] S1 so colo dele fiel; segmentos dela gordos"); return
	var hyb = st.get("_hybrid"); var core = hyb.core
	var radii := {"chest":0.090,"lumbar":0.062,"palm_r":0.030,"fore_r":0.022,"head":0.085}
	for role in radii:
		var b: RigidBody3D = core.bodies[role]
		for ch in b.find_children("*","CollisionShape3D",true,false):
			var sh = ch.shape.duplicate()
			if sh is CapsuleShape3D: sh.radius = radii[role]
			elif sh is SphereShape3D: sh.radius = radii[role]
			ch.shape = sh
			print("[skin] ",role," r->",radii[role])
func configure(st: Node, variant: String) -> void:
	var hyb = st.get("_hybrid"); var core = hyb.core
	core.profile.linear_spring_factor = stab_linear  # v14 (v13=0,1)
	core.settings.weight_assist = 0.72
	core.floor_pose = false; hyb.floor_pose = false
	core.floor_contact_policy = true
	# SEM plant de tronco: so apoio real de chao da perna esquerda
	core.declared_support = ["thigh_l","shin_l","foot_l"]
	if variant.begins_with("S"):
		skin_capsules(st, variant)
		add_lap_colliders(st, variant)
	elif not (variant.begins_with("W5") or variant.begins_with("W6") or variant.begins_with("W7") or variant.begins_with("W8") or variant.begins_with("W9") or variant.begins_with("X1") or variant.begins_with("X2") or variant.begins_with("X3") or variant.begins_with("X4") or variant.begins_with("X5") or variant.begins_with("X6")):
		add_lap_colliders(st, variant)
	else:
		print("[colo] sem capsulas (ejetam peito/palma); so wrench de proximidade")
	wrench_budget = 0.0; limb_torque_factor = 0.0
	if variant.begins_with("W1"): wrench_budget = 350.0
	if variant.begins_with("W2"): wrench_budget = 600.0
	if variant.begins_with("W3"): wrench_budget = 350.0; limb_torque_factor = 1.0
	if variant.begins_with("W4"): wrench_budget = 600.0; limb_torque_factor = 2.0
	if variant.begins_with("W5"): wrench_budget = 350.0
	if variant.begins_with("W6"): wrench_budget = 200.0
	if variant.begins_with("W7"): wrench_budget = 350.0; limb_torque_factor = 0.08
	if variant.begins_with("W8"): wrench_budget = 500.0; limb_torque_factor = 0.08
	stiction_k = 0.0
	if variant.begins_with("W9"): wrench_budget = 350.0; limb_torque_factor = 0.08; stiction_k = 400.0
	if variant.begins_with("X1"): wrench_budget = 350.0; limb_torque_factor = 0.08; stiction_k = 900.0
	wrench_exclude_palm = false
	if variant.begins_with("X2"): wrench_budget = 350.0; limb_torque_factor = 0.08; stiction_k = 1400.0
	if variant.begins_with("X3"): wrench_budget = 350.0; limb_torque_factor = 0.08; stiction_k = 900.0; wrench_exclude_palm = true
	if variant.begins_with("X4"): wrench_budget = 350.0; limb_torque_factor = 0.04; stiction_k = 900.0
	if variant.begins_with("X5"): wrench_budget = 350.0; limb_torque_factor = 0.08; stiction_k = 2000.0
	if variant.begins_with("X6"): wrench_budget = 500.0; limb_torque_factor = 0.08; stiction_k = 1400.0
	if variant.begins_with("S3"): wrench_budget = 120.0; limb_torque_factor = 0.08; stiction_k = 600.0
	if variant.begins_with("S8"): wrench_budget = 350.0; limb_torque_factor = 0.08; stiction_k = 2000.0
	print("[wrench] budget=",wrench_budget," limb_torque_factor=",limb_torque_factor)

# wrench de apoio distribuido: reacao vertical + friccao tangencial so dentro
# da faixa de proximidade do colo/coxa dele (eixos osseos), orcamento total
# medido; pelve dela fora da faixa (505mm) nao recebe forca inventada.
func seg_closest(p: Vector3, a: Vector3, b: Vector3) -> Vector3:
	var ab := b-a
	var t := clampf((p-a).dot(ab)/maxf(ab.length_squared(),1e-9),0,1)
	return a+ab*t
func apply_wrench(st: Node) -> void:
	if wrench_budget <= 0.0: return
	var hyb = st.get("_hybrid"); var core = hyb.core
	var male: Skeleton3D = st.get("_male_skeleton")
	var axes := [[bg(male,"DEF-thigh.R"),bg(male,"DEF-shin.R")],
		[bg(male,"DEF-thigh.L"),bg(male,"DEF-shin.L")],
		[bg(male,"DEF-spine"),bg(male,"DEF-spine.001")]]
	last_wrench.clear()
	for role in (["chest","lumbar","head","fore_r"] if wrench_exclude_palm else ["chest","lumbar","head","palm_r","fore_r"]):
		var b: RigidBody3D = core.bodies[role]
		var dmin := 1e9
		for ax in axes:
			dmin = minf(dmin, b.global_position.distance_to(seg_closest(b.global_position, ax[0], ax[1])))
		var prox := clampf(1.0 - dmin/0.35, 0.0, 1.0)
		if prox <= 0.0: continue
		var target_y: float = core.targets[role].origin.y if core.targets.has(role) else b.global_position.y
		var sink := clampf((target_y - b.global_position.y)/0.09, 0.0, 1.0)
		var f_up := wrench_budget * prox * sink
		var f := Vector3.UP*f_up - Vector3(b.linear_velocity.x,0,b.linear_velocity.z)*18.0*prox
		if stiction_k > 0.0:
			# friccao estatica do contato: puxa p/ o ponto mais proximo do eixo
			# do colo/coxa (horizontal), proporcional a proximidade
			var best_cp := Vector3.ZERO; var bd := 1e9
			for ax in axes:
				var cp := seg_closest(b.global_position, ax[0], ax[1])
				var dd := b.global_position.distance_to(cp)
				if dd < bd: bd = dd; best_cp = cp
			var to_axis := best_cp - b.global_position; to_axis.y = 0.0
			f += to_axis * stiction_k * prox
		b.apply_central_force(f)
		last_wrench[role] = {"dist_mm":snappedf(dmin*1000,0),"prox":snappedf(prox,0.01),
			"sink":snappedf(sink,0.01),"force_N":snappedf(f.length(),0.1)}
	if limb_torque_factor > 0.0:
		# assistencia angular de membros: torque extra rumo ao alvo, teto =
		# max_torque do grupo x fator; sem forca linear/plant.
		for role in ["upper_l","fore_l","palm_l","upper_r","fore_r","palm_r",
				"thigh_r","shin_r","foot_r","foot_l"]:
			var b2: RigidBody3D = core.bodies[role]
			if not core.targets.has(role): continue
			var rel: Basis = core.targets[role].basis.orthonormalized() * b2.global_basis.inverse()
			var q := rel.get_rotation_quaternion()
			if q.w < 0.0: q = -q
			var axv := Vector3(q.x,q.y,q.z)
			var rot := axv.normalized()*2.0*atan2(axv.length(),q.w) if axv.length() > 1e-6 else Vector3.ZERO
			var cap: float = core.settings.max_torque[core.groups[role]] * limb_torque_factor
			var tau := (rot*cap*1.5 - b2.angular_velocity*cap*0.08).limit_length(cap)
			b2.apply_torque(tau)
			last_wrench[role+"_tau"] = snappedf(tau.length(),0.01)

	if stab_tau > 0.0:
		# v14: assist angular da extensao (lumbar/chest/head rumo ao alvo da
		# referencia estendida), teto = fracao de max_torque; sem forca linear.
		for role3 in ["lumbar","chest","head"]:
			if not core.targets.has(role3) or not core.bodies.has(role3): continue
			var b3: RigidBody3D = core.bodies[role3]
			var rel3: Basis = core.targets[role3].basis.orthonormalized() * b3.global_basis.inverse()
			var q3 := rel3.get_rotation_quaternion()
			if q3.w < 0.0: q3 = -q3
			var ax3 := Vector3(q3.x,q3.y,q3.z)
			var rot3 := ax3.normalized()*2.0*atan2(ax3.length(),q3.w) if ax3.length() > 1e-6 else Vector3.ZERO
			var cap3: float = core.settings.max_torque[core.groups[role3]] * stab_tau
			var tau3 := (rot3*cap3*1.2 - b3.angular_velocity*cap3*0.10).limit_length(cap3)
			b3.apply_torque(tau3)
			last_wrench[role3+"_stab_tau"] = snappedf(tau3.length(),0.01)
			last_wrench[role3+"_stab_err_deg"] = snappedf(rad_to_deg(rot3.length()),0.1)

func diag_measure(tag: String, st: Node) -> Dictionary:
	var sk: Skeleton3D = st.get("_skeleton")
	var ref: Skeleton3D = st.get("_pose_skeleton")
	var hyb = st.get("_hybrid"); var core = hyb.core
	var m: Dictionary = hyb.measure()
	var contacts := {}
	var colo_roles := []
	var colo_imp := {}
	for role in hyb._roles:
		var b = core.bodies[role]
		if b.grounded:
			var sb_name := String(b.support_body.name) if b.support_body else "?"
			contacts[role] = {"body":sb_name,"normal_y":snappedf(b.support_normal.y,0.01),
				"impulse_N":snappedf(b.impulse_y*120.0,0.1),
				"point":str(b.support_point)}
			if sb_name == "ColoDele": colo_roles.append(role)
	var d := {"tag":tag,
		"mouth_err_mm":snappedf(mouth_bones(sk).distance_to(mouth_bones(ref))*1000,0.1),
		"mouth_dy_mm":snappedf((mouth_bones(sk).y-mouth_bones(ref).y)*1000,0.1),
		"mouth_skin":str(mouth_bones(sk)),"mouth_ref":str(mouth_bones(ref)),
		"max_deg":snappedf(float(m.get("max_deg",0)),0.1),
		"rms_mm":snappedf(float(m.get("rms",0))*1000,0.1),
		"pelvis_dy_mm":snappedf(float(m.get("pelvis_dy",0))*1000,0.1),
		"support":str(core.active_support),"colo_roles":str(colo_roles),"colo_impulse_N":colo_imp,"ring_k":snappedf(ring_k,0.001),"shaft_canal_deg":snappedf(rad_to_deg(acos(clampf(shaft_axis.dot(canal),-1,1))),0.1),"cand":cand_name,"author_T_mm":str(author_T*1000),"author_M_mm":str(author_M*1000),
		"contacts":contacts,"per_role_deg":m.get("per_role"),
		"declared":str(core.declared_support),"support_scale":core.support_scale,"wrench":last_wrench}
	print("[diag] ", JSON.stringify(d))
	return d

# ---- malha skinada (v5) ----
func skinned(mi: MeshInstance3D, sk: Skeleton3D) -> Array:
	var out := []
	if mi.skin == null or mi.mesh == null: return out
	var mats := []
	for bi in mi.skin.get_bind_count():
		var bname := mi.skin.get_bind_name(bi)
		var bidx := sk.find_bone(bname)
		if bidx < 0: bidx = mi.skin.get_bind_bone(bi)
		mats.append(sk.global_transform * sk.get_bone_global_pose(bidx) * mi.skin.get_bind_pose(bi))
	for si in mi.mesh.get_surface_count():
		var arr := mi.mesh.surface_get_arrays(si)
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		var idxs: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var per := bones.size() / maxi(verts.size(),1)
		var bs_val := mi.get_blend_shape_value(0) if mi.get_blend_shape_count() > 0 else 0.0
		var bs_verts := PackedVector3Array()
		if bs_val > 0.001 and mi.mesh.get_blend_shape_count() > 0:
			var bsa := mi.mesh.surface_get_blend_shape_arrays(si)
			if bsa.size() > 0: bs_verts = bsa[0][Mesh.ARRAY_VERTEX]
		var world := PackedVector3Array(); world.resize(verts.size())
		var lipw := PackedFloat32Array(); lipw.resize(verts.size())
		var lipt := PackedFloat32Array(); lipt.resize(verts.size())
		var lipb := PackedFloat32Array(); lipb.resize(verts.size())
		for vi in verts.size():
			var acc := Vector3.ZERO
			for k in per:
				var w := weights[vi*per+k]
				if w > 0.0001:
					var ev: Vector3 = verts[vi].lerp(bs_verts[vi], bs_val) if bs_verts.size() == verts.size() else verts[vi]
					acc += w * (mats[bones[vi*per+k]] * ev)
					var bn := mi.skin.get_bind_name(bones[vi*per+k])
					if bn.begins_with("DEF-lip"):
						lipw[vi] += w
						if bn.begins_with("DEF-lip.T"): lipt[vi] += w
						if bn.begins_with("DEF-lip.B"): lipb[vi] += w
			world[vi] = acc
		out.append({"surface":si,"world":world,"index":idxs,"lipw":lipw,"lipt":lipt,"lipb":lipb})
	return out

func head_mi(st: Node) -> MeshInstance3D:
	var model: Node = st.get("_model")
	for n in model.find_children("*","MeshInstance3D",true,false):
		if String(n.name) == "head_002": return n
	return null

func oral_anchor(st: Node, sk: Skeleton3D, verbose: bool) -> Dictionary:
	var mi := head_mi(st)
	var wc := Vector3.ZERO; var wsum := 0.0; var n := 0
	var surfs := skinned(mi, sk)
	for surf in surfs:
		if not (surf["surface"] in [0,6,8]): continue
		var world: PackedVector3Array = surf["world"]
		for vi in world.size():
			if surf["lipw"][vi] >= 0.5:
				wc += world[vi]*surf["lipw"][vi]; wsum += surf["lipw"][vi]; n += 1
	var anchor := wc/wsum
	if verbose:
		print("[anchor] lip_verts=",n," anchor=",anchor," mouth_bones=",mouth_bones(sk),
			" offset_mm=",(anchor-mouth_bones(sk))*1000)
	return {"anchor":anchor,"surfs":surfs}

func lip_gap_mesh(surfs: Array) -> float:
	var tc := Vector3.ZERO; var tw := 0.0; var bc := Vector3.ZERO; var bw := 0.0
	for surf in surfs:
		if not (surf["surface"] in [0,6,8]): continue
		var world: PackedVector3Array = surf["world"]
		for vi in world.size():
			if surf["lipt"][vi] >= 0.5: tc += world[vi]*surf["lipt"][vi]; tw += surf["lipt"][vi]
			if surf["lipb"][vi] >= 0.5: bc += world[vi]*surf["lipb"][vi]; bw += surf["lipb"][vi]
	if tw == 0 or bw == 0: return -1
	return (tc/tw).distance_to(bc/bw)*1000

var _piece_local := PackedVector3Array()
var _piece_glans_local := PackedVector3Array()
func piece_mesh() -> Dictionary:
	var all := PackedVector3Array()
	var glans := PackedVector3Array()
	for n in penis.find_children("*","MeshInstance3D",true,false):
		var mi := n as MeshInstance3D
		for surf in skinned(mi, pskel):
			all.append_array(surf["world"])
			if surf["surface"] == 1: glans.append_array(surf["world"])
	var c := Vector3.ZERO
	for p in all: c += p
	c /= all.size()
	var gc := Vector3.ZERO
	for p in glans: gc += p
	gc /= maxi(glans.size(),1)
	var ax := (gc-c).normalized()
	var mn := 1e9; var mx := -1e9; var tip := Vector3.ZERO; var bas := Vector3.ZERO
	for p in all:
		var t := (p-c).dot(ax)
		if t > mx: mx = t; tip = p
		if t < mn: mn = t; bas = p
	var rmax := 0.0; var sc := Vector3.ZERO; var sn := 0
	for p in all:
		var t := (p-c).dot(ax)
		if t > mn+(mx-mn)*0.55 and t < mn+(mx-mn)*0.75:
			sc += p; sn += 1
	if sn > 0:
		sc /= sn
		for p in all:
			var t := (p-c).dot(ax)
			if t > mn+(mx-mn)*0.55 and t < mn+(mx-mn)*0.75:
				rmax = maxf(rmax,(p-sc-ax*(p-sc).dot(ax)).length())
	return {"verts":all,"axis":ax,"tip":tip,"base":bas,"centroid":c,"glans_centroid":gc,
		"len_mm":(mx-mn)*1000,"shaft_rmax_mm":rmax*1000,"shaft_center":sc}

# ---- controlador boca (gramatica v5) + selo labial na centerline ----
func set_bone_world_offset(s: Skeleton3D, bname: String, off_w: Vector3) -> void:
	var idx := s.find_bone(bname)
	if idx < 0 or not base_local.has(bname): return
	var parent := s.get_bone_parent(idx)
	var pbasis := Basis.IDENTITY
	if parent >= 0:
		pbasis = (s.global_transform * s.get_bone_global_pose(parent)).basis.orthonormalized()
	s.set_bone_pose_position(idx, base_local[bname]["pos"] + pbasis.inverse() * off_w)
func suction_offset_lip(bname: String) -> Vector3:
	if suction <= 0.0: return Vector3.ZERO
	var inward := -side if bname.contains(".L") else side
	return facing*(0.008*suction) + inward*(0.004*suction) - canal*(suction_lip_canal*suction)
func seal_offset_lip(bname: String) -> Vector3:
	# selo: osso labial puxado p/ anel da haste (centro no eixo do canal na
	# ancora, raio = raio da haste - 2mm), teto 20mm p/ nao rasgar max_local
	if seal_k <= 0.0 or not lip_base_world.has(bname): return Vector3.ZERO
	var base_w: Vector3 = lip_base_world[bname]
	var anch := anchor_now()
	var radial := (base_w - anch) - canal*(base_w-anch).dot(canal)
	if radial.length() < 0.004: radial = head_up
	radial = radial.normalized()
	if seal_current: base_w += anch - lip_anchor_base  # v15D: base nao fica stale c/ bob/head_shift
	var radial2 := (base_w - anch) - canal*(base_w-anch).dot(canal)
	if radial2.length() >= 0.004: radial = radial2.normalized()
	var desired := anch + radial*(PIECE_RADIUS+seal_radius_off) + canal*0.002
	var cf := 0.55 if (bname.ends_with(".001") and seal_pull > 0.55) else 1.0
	return ((desired - base_w)*seal_pull*cf*seal_k).limit_length(seal_cap*(0.7 if cf < 1.0 else 1.0))
func spread_vec(bname: String, deg: float) -> Vector3:
	if lip_spread <= 0.0 or not bname.ends_with(".001"): return Vector3.ZERO
	return side * (lip_spread * clampf(deg/jaw_max_v,0.0,1.5)) * (1.0 if bname.contains(".R.") else -1.0)
func apply_jaw(deg: float) -> void:
	for s in [skel, skin]:
		var idx: int = s.find_bone("DEF-jaw_master")
		if idx >= 0 and base_local.has("DEF-jaw_master"):
			s.set_bone_pose_rotation(idx, base_local["DEF-jaw_master"]["rot"] * Quaternion(Vector3.RIGHT, jaw_sign*deg_to_rad(deg)))
	for bname in ["DEF-lip.T.L","DEF-lip.T.R","DEF-lip.T.L.001","DEF-lip.T.R.001"]:
		for s in [skel, skin]:
			set_bone_world_offset(s, bname, seal_offset_lip(bname) + spread_vec(bname, deg))
	for bname in ["DEF-lip.B.L","DEF-lip.B.R","DEF-lip.B.L.001","DEF-lip.B.R.001"]:
		for s in [skel, skin]:
			set_bone_world_offset(s, bname, -head_up*(0.0024*deg) + facing*(0.0006*deg)
				+ suction_offset_lip(bname) + seal_offset_lip(bname) + spread_vec(bname, deg))
func apply_suction(k: float) -> void:
	suction = k
	for bname in ["DEF-cheek.B.L","DEF-cheek.B.R","DEF-cheek.B.L.001","DEF-cheek.B.R.001"]:
		var inward := -side if bname.contains(".L") else side
		var amt := 0.018 if bname.ends_with(".001") else 0.010
		for s in [skel, skin]:
			set_bone_world_offset(s, bname, inward*(amt*k) - facing*(0.012*k) - head_up*(0.004*k))
			var idx: int = s.find_bone(bname)
			if idx >= 0 and base_local.has(bname):
				var bs: Vector3 = base_local[bname]["scale"]
				s.set_bone_pose_scale(idx, bs * Vector3(1.0-0.45*k, 1.0-0.20*k, 1.0-0.45*k))
	for h in hair_nodes:
		h["node"].position = h["base_pos"] + h["outward"]*(0.045*k) - facing*(0.020*k) + head_up*(0.010*k)
	apply_jaw(jaw_deg)
func setup_lip_centroid(st: Node) -> void:
	head_mi_cached = head_mi(st)
	var mi := head_mi_cached
	for bi in mi.skin.get_bind_count():
		var bidx := skin.find_bone(mi.skin.get_bind_name(bi))
		if bidx < 0: bidx = mi.skin.get_bind_bone(bi)
		lip_bind_bones.append(bidx)
		lip_bind_poses.append(mi.skin.get_bind_pose(bi))
	var arr := mi.mesh.surface_get_arrays(8)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
	var per := bones.size() / maxi(verts.size(),1)
	for vi in verts.size():
		var lw := 0.0; var binds := []
		for k in per:
			var w := weights[vi*per+k]
			if w > 0.0001:
				binds.append([bones[vi*per+k], w])
				if mi.skin.get_bind_name(bones[vi*per+k]).begins_with("DEF-lip"): lw += w
		if lw >= 0.5:
			lip_verts.append({"pos":verts[vi], "binds":binds, "lw":lw})
	print("[lip-centroid-setup] verts=",lip_verts.size()," de ",verts.size())
func lip_centroid_now() -> Vector3:
	var fr := Engine.get_physics_frames()
	if fr == _anchor_frame and _anchor_cache != Vector3.ZERO: return _anchor_cache
	var mats := {}
	var c := Vector3.ZERO; var wsum := 0.0
	for lv in lip_verts:
		var acc := Vector3.ZERO
		for b in lv["binds"]:
			var bi: int = b[0]
			if not mats.has(bi):
				mats[bi] = skin.global_transform * skin.get_bone_global_pose(lip_bind_bones[bi]) * lip_bind_poses[bi]
			acc += float(b[1]) * (mats[bi] * lv["pos"])
		c += acc * float(lv["lw"]); wsum += float(lv["lw"])
	_anchor_cache = c / wsum
	_anchor_frame = fr
	return _anchor_cache
func update_face_frame() -> void:
	var forehead := (bg(skin,"DEF-forehead.L")+bg(skin,"DEF-forehead.R"))*0.5
	var chin0 := bg(skin,"DEF-chin")
	var up0 := (forehead-chin0).normalized()
	var corner_l := (bg(skin,"DEF-lip.T.L.001")+bg(skin,"DEF-lip.B.L.001"))*0.5
	var corner_r := (bg(skin,"DEF-lip.T.R.001")+bg(skin,"DEF-lip.B.R.001"))*0.5
	var side0 := (corner_r-corner_l).normalized()
	var facing0 := up0.cross(side0).normalized()
	if facing0.dot(lip_centroid_now()-bg(skin,"DEF-spine.006")) < 0.0: facing0 = -facing0
	side = facing0.cross(up0).normalized()
	head_up = side.cross(facing0).normalized()
	facing = facing0
	canal = compute_canal()
func compute_canal() -> Vector3:
	canal_face = (-facing*0.90 - head_up*0.18).normalized()  # v10/v12 eixo oral da face
	if canal_up_k > 0.0:
		# v13: haste autorada rumo a vertical do mundo (ele sentado/de frente,
		# ela face camera tipo V30); selo/servo/drift seguem este canal.
		return canal_face.lerp(Vector3.UP, canal_up_k).normalized()
	return canal_face
func anchor_now() -> Vector3:
	if slit_anchor:
		return lip_centroid_now() + side*slit_off.x + head_up*slit_off.y + facing*slit_off.z + canal*anchor_canal_off
	return lip_centroid_now() - head_up*0.022 + canal*anchor_canal_off  # v14: +canal rumo a boca visual
func slit_diag(tag: String, st: Node) -> void:
	update_face_frame()
	var mi := head_mi(st)
	var mb := mouth_bones(skin)
	var cen := lip_centroid_now()
	var anch := anchor_now()
	print("[slit-diag] ", tag, " mouth_bones=", mb, " centroid=", cen, " anchor=", anch,
		" cen_rel_mb_face_mm=", Vector3((cen-mb).dot(side),(cen-mb).dot(head_up),(cen-mb).dot(facing))*1000,
		" anch_rel_cen_face_mm=", Vector3((anch-cen).dot(side),(anch-cen).dot(head_up),(anch-cen).dot(facing))*1000,
		" anch_rel_cen_canal_mm=", (anch-cen).dot(canal)*1000)
	for si in mi.mesh.get_surface_count():
		var mat = mi.mesh.surface_get_material(si)
		print("[slit-surf] ", si, " mat=", mat.resource_name if mat else "null",
			" verts=", (mi.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
	var surfs := skinned(mi, skin)
	for surf in surfs:
		if not (surf["surface"] in [0,6,8]): continue
		for kind in ["lipt","lipb","lipw"]:
			var pts := []
			var world: PackedVector3Array = surf["world"]
			for vi in world.size():
				if surf[kind][vi] >= 0.5: pts.append(world[vi])
			if pts.is_empty(): continue
			var c := Vector3.ZERO
			for q in pts: c += q
			c /= pts.size()
			# quantis em facing rel mb + subconjunto frontal (top 15% facing)
			var fs := []
			for q in pts: fs.append((q-mb).dot(facing)*1000.0)
			fs.sort()
			var thr: float = fs[int(fs.size()*0.85)]
			var fc := Vector3.ZERO; var fn := 0
			for q in pts:
				if (q-mb).dot(facing)*1000.0 >= thr: fc += q; fn += 1
			fc /= maxi(fn,1)
			print("[slit-verts] surf=", surf["surface"], " kind=", kind, " n=", pts.size(),
				" c_rel_mb_face_mm=", Vector3((c-mb).dot(side),(c-mb).dot(head_up),(c-mb).dot(facing))*1000,
				" c_rel_cen_face_mm=", Vector3((c-cen).dot(side),(c-cen).dot(head_up),(c-cen).dot(facing))*1000,
				" facing_q10/50/90_mm=", [fs[int(fs.size()*0.10)], fs[int(fs.size()*0.50)], fs[int(fs.size()*0.90)]],
				" frontal15_n=", fn, " frontal15_rel_mb_face_mm=", Vector3((fc-mb).dot(side),(fc-mb).dot(head_up),(fc-mb).dot(facing))*1000,
				" frontal15_rel_cen_face_mm=", Vector3((fc-cen).dot(side),(fc-cen).dot(head_up),(fc-cen).dot(facing))*1000)
	# fenda = pontos medios dos pares T-B mais proximos (surf8), dist<10mm
	var tw := []; var bw := []
	for surf in surfs:
		if surf["surface"] != 8: continue
		var world: PackedVector3Array = surf["world"]
		for vi in world.size():
			if surf["lipt"][vi] >= 0.5: tw.append(world[vi])
			if surf["lipb"][vi] >= 0.5: bw.append(world[vi])
	var mids := []; var ds := []
	for q in tw:
		var best := 1e9; var bp := Vector3.ZERO
		for r in bw:
			var d: float = q.distance_squared_to(r)
			if d < best: best = d; bp = r
		if sqrt(best) < 0.010:
			mids.append((q+bp)*0.5); ds.append(sqrt(best)*1000.0)
	if not mids.is_empty():
		var mc := Vector3.ZERO
		for q in mids: mc += q
		mc /= mids.size()
		ds.sort()
		print("[slit-pairs] n=", mids.size(), " dist_p50_mm=", ds[ds.size()/2],
			" mid_rel_mb_face_mm=", Vector3((mc-mb).dot(side),(mc-mb).dot(head_up),(mc-mb).dot(facing))*1000,
			" mid_rel_cen_face_mm=", Vector3((mc-cen).dot(side),(mc-cen).dot(head_up),(mc-cen).dot(facing))*1000,
			" mid_rel_anchor_canal_mm=", (mc-anch).dot(canal)*1000,
			" mid_rel_anchor_face_mm=", Vector3((mc-anch).dot(side),(mc-anch).dot(head_up),(mc-anch).dot(facing))*1000)
	var cl := (bg(skin,"DEF-lip.T.L.001")+bg(skin,"DEF-lip.B.L.001"))*0.5
	var cr := (bg(skin,"DEF-lip.T.R.001")+bg(skin,"DEF-lip.B.R.001"))*0.5
	var cm := (cl+cr)*0.5
	print("[slit-corners] mid_rel_mb_face_mm=", Vector3((cm-mb).dot(side),(cm-mb).dot(head_up),(cm-mb).dot(facing))*1000,
		" mid_rel_cen_face_mm=", Vector3((cm-cen).dot(side),(cm-cen).dot(head_up),(cm-cen).dot(facing))*1000,
		" width_mm=", cl.distance_to(cr)*1000)

# alvo de referencia deslocado (IK target tronco/cabeca): fisica segue com contato
func proj_diag_fn(tag: String, st: Node) -> void:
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
func apply_head_shift(shift: Vector3) -> void:
	head_shift = shift
	var weights14 := ([["DEF-spine.001",0.85],["DEF-spine.002",0.92],["DEF-spine.003",0.97],["DEF-spine.006",1.0]] if head_uniform2 else [["DEF-spine.001",0.65],["DEF-spine.002",0.8],["DEF-spine.003",0.92],["DEF-spine.006",1.0]]) if head_shift_uniform else [["DEF-spine.001",0.25],["DEF-spine.002",0.55],["DEF-spine.003",0.8],["DEF-spine.006",1.0]]
	for bname_w in weights14:
		var bname: String = bname_w[0]; var w: float = bname_w[1]
		var idx := skel.find_bone(bname)
		if idx < 0 or not ref_base_local.has(bname): continue
		var parent := skel.get_bone_parent(idx)
		var pbasis := Basis.IDENTITY
		if parent >= 0:
			pbasis = (skel.global_transform * skel.get_bone_global_pose(parent)).basis.orthonormalized()
		skel.set_bone_pose_position(idx, ref_base_local[bname] + pbasis.inverse() * (shift*w))

func rotate_bone_world(s: Skeleton3D, bname: String, q_world: Quaternion) -> void:
	var idx := s.find_bone(bname)
	if idx < 0: return
	var parent := s.get_bone_parent(idx)
	var parent_basis := Basis.IDENTITY
	if parent >= 0:
		parent_basis = (s.global_transform*s.get_bone_global_pose(parent)).basis.orthonormalized()
	var cur_global := (s.global_transform*s.get_bone_global_pose(idx)).basis.orthonormalized()
	var desired_global := Basis(q_world) * cur_global
	s.set_bone_pose_rotation(idx, (parent_basis.inverse()*desired_global).get_rotation_quaternion())
	s.force_update_all_bone_transforms()

# dobra a peca (IK 2 ossos): base acoplada na pelve dele, segmento da ponta
# tangente a -facing (entra na boca); sem dobra a reta base->boca passa ao
# lado da bochecha (facing x direcao-a-base = -0,33 medido).
func bend_piece() -> void:
	# CCD 2 segmentos + meio guiado por Bezier base->entrada->ponta: tangente
	# final = canal (nao -facing puro); ponta da malha alem do osso final
	# compensada por tip_ext medido.
	if pskel == null: return
	var root_p := bg(pskel,"DEF-Bone")
	var tip_bone_target := tip_target - canal*tip_ext
	var entry := anchor_now() - canal*0.090
	if phase_align > ALIGN_MAX: entry = tip_target - canal*0.090
	var p1 := root_p + canal*0.055
	var mid_desired := root_p*0.125 + p1*0.375 + entry*0.375 + tip_bone_target*0.125
	# IK analitico 2 ossos com tangente final = canal: meio fica atras do
	# alvo da ponta do osso ao longo do canal; raiz mira o meio.
	var l2 := bg(pskel,"DEF-Bone.002").distance_to(bg(pskel,"DEF-Bone.001"))
	var mid_des := tip_bone_target - canal*l2
	var mid_p := bg(pskel,"DEF-Bone.002")
	var cur := (mid_p-root_p).normalized()
	var des := (mid_des-root_p).normalized()
	if cur.dot(des) < 0.9999:
		rotate_bone_world(pskel,"DEF-Bone", Quaternion.IDENTITY.slerp(Quaternion(cur,des), bend_k))  # v18
	mid_p = bg(pskel,"DEF-Bone.002")
	var tip_p := bg(pskel,"DEF-Bone.001")
	var cur2 := (tip_p-mid_p).normalized()
	var des2 := (tip_bone_target-mid_p).normalized()
	if cur2.dot(des2) < 0.9999:
		rotate_bone_world(pskel,"DEF-Bone.002", Quaternion.IDENTITY.slerp(Quaternion(cur2,des2), bend_k))  # v18
func male_verts(st: Node) -> PackedVector3Array:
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
	cyl.top_radius = 0.020; cyl.bottom_radius = 0.052; cyl.height = 1.0  # v19 flare pelve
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
	var b := target + dir*0.085  # v19 mergulha na pelve
	bridge_node.global_transform = Transform3D(Basis(e1, dir*a.distance_to(b), e2), (a+b)*0.5)
func compute_centerline_corr() -> void:
	var pm := piece_mesh()
	var tip_p: Vector3 = pm["tip"]
	var e1 := side - canal*side.dot(canal); e1 = e1.normalized()
	var e2 := canal.cross(e1).normalized()
	var acc := Vector2.ZERO; var cnt := 0
	for station in [40.0,60.0,80.0,100.0,130.0]:
		var lo := Vector2(1e9,1e9); var hi := Vector2(-1e9,-1e9); var nn := 0
		for pp in pm["verts"]:
			var relp: Vector3 = pp - tip_p
			if absf(-relp.dot(canal)*1000.0 - station) < 7.0:
				var perp: Vector3 = relp - canal*relp.dot(canal)
				var uv := Vector2(perp.dot(e1), perp.dot(e2))
				lo = lo.min(uv); hi = hi.max(uv); nn += 1
		if nn > 0:
			acc += (lo+hi)*0.5; cnt += 1
			print("[centerline-v18] station=",station," bbox_centro_mm=",(lo+hi)*500.0," n=",nn)
	if cnt > 0:
		var avg := acc/cnt
		centerline_corr_vec = e1*avg.x + e2*avg.y
	print("[centerline-v18] corr_vec_mm=",centerline_corr_vec*1000)
func place_piece_coupled() -> void:
	for bn in piece_bone_rots:
		pskel.set_bone_pose_rotation(pskel.find_bone(bn), piece_bone_rots[bn])
	pskel.force_update_all_bone_transforms()
	update_face_frame()
	var axis_des := canal
	if phase_align > ALIGN_MAX:
		axis_des = (canal + side*0.38).normalized()
	shaft_axis = axis_des
	penis.global_transform = Transform3D(Basis(Quaternion(canal_setup,axis_des)) * piece_base_basis, penis.global_position)
	# v11: osso raiz (DEF-Bone) ancorado em piece_base_anchor, que o solver
	# geometrico poe sobre a linha do canal; bend CCD endireita o gancho
	# (meio/ponta tangentes ao canal) sem mover a raiz.
	penis.global_position += piece_base_anchor - bg(pskel,"DEF-Bone")
	if bend_on:
		bend_piece()
		penis.global_position += piece_base_anchor - bg(pskel,"DEF-Bone")
	# servo de entrada declarado v9: translada a peca (comprimento fixo,
	# eixo=canal) ate a ponta real (tip_local medido) atingir tip_target;
	# desconexao base vs pelve dele medida (base_male_pelvis_mm).
	# v11 servo direto na ponta real da malha (tip_local aniso era impreciso,
	# saturava e s_mesh/tip_lat erravam); residual medido em base_raiz/servo
	# v12: ponta da malha nao esta sobre o eixo raiz->canal (offset perp
	# ~30mm = gancho/servo v11); gira em torno da raiz alinhando
	# (ponta-raiz) ao eixo desejado e servo fica so axial.
	var root_w := bg(pskel,"DEF-Bone")
	var approx_tip: Vector3
	if tip_cached:
		approx_tip = penis.global_transform * tip_local_real
	else:
		approx_tip = piece_mesh()["tip"]
		tip_local_real = penis.global_transform.affine_inverse() * approx_tip
		tip_cached = true
	var tip_dir := (approx_tip-root_w).normalized()
	if tip_dir.dot(axis_des) < 0.9999:
		var q_tip := Quaternion(tip_dir, axis_des)
		penis.global_transform = Transform3D(Basis(q_tip)*penis.global_transform.basis,
			root_w + q_tip*(penis.global_position-root_w))
		penis.global_position += piece_base_anchor - bg(pskel,"DEF-Bone")
		approx_tip = penis.global_transform * tip_local_real
	var servo_ax := clampf((tip_target-approx_tip).dot(axis_des), -0.080, 0.080)
	var servo := axis_des*servo_ax
	penis.global_position += servo
	thrust_extra = absf(servo_ax)
	if centerline_on and phase_align <= ALIGN_MAX:
		# v18 translacao perp rigida centra haste visivel no anel;
		# ponta dentro da boca desloca ~|corr| (tip_lat declarado)
		penis.global_position -= Quaternion(canal_setup, axis_des) * centerline_corr_vec * clampf(seal_k,0.0,1.0)
	update_bridge()
	update_ring()
func control(s_cmd: float, a: float, vel: float, dt: float) -> float:
	var s := s_cmd
	var blocked := a > ALIGN_MAX and s < 0.004
	if blocked: s = maxf(s, 0.004)
	var depth := maxf(0.0,-s)
	var r_t := clampf(depth/DEPTH_MAX,0,1); r_t = r_t*r_t*(0.7+0.3*clampf(PIECE_RADIUS/0.021,0.5,1.6))
	resistance = lerpf(resistance, clampf(r_t,0,1), clampf(dt*6,0,1))
	var over := depth > DEPTH_MAX
	if over: s = -DEPTH_MAX
	var prox := clampf(1.0-maxf(s,0)/0.16,0,1)
	var anticipate := prox*(0.55+0.45*clampf(vel/0.35,0,1))*(0.8+0.35*clampf((PIECE_RADIUS-0.014)/0.014,0,1))
	var seal := 0.75  # v11
	var target := 0.18 if blocked else (clampf(anticipate,0,1) if s > 0 else seal)
	var withdrawing := vel < -0.02 and s > -0.02 and s < 0.06 and not blocked
	var suc_t := 1.0 if withdrawing else 0.0
	var suc_new := lerpf(suction, suc_t, clampf(dt*5,0,1))
	var seal_t := 1.0 if (s < 0.005 and not blocked) else (withdraw_seal if withdrawing else 0.0)
	if anticip_seal > 0.0 and s > 0.005 and s < 0.070 and vel > 0.0 and not blocked:
		seal_t = maxf(seal_t, anticip_seal)  # v18 boca antecipatoria
	seal_k = lerpf(seal_k, seal_t, clampf(dt*6,0,1))
	if withdrawing:
		target = maxf(target, seal*(1.0-clampf(s/0.06,0,1)))
	jaw_deg = lerpf(jaw_deg, target*jaw_max_v, clampf(dt*10,0,1))
	apply_suction(suc_new)
	# v8 SEM lean: pose reautorada poe a boca sobre a haste; ciclo = bob
	# dela ao longo do canal (<=30mm) + thrust dele clamp +-25mm.
	phase_s = s; phase_align = a
	var depth2 := clampf(-s,0.0,DEPTH_MAX)
	var thrust_t := clampf(depth2*0.62 - maxf(s,0.0)*0.55, -0.025, 0.032)
	if blocked: thrust_t = 0.006
	thrust = lerpf(thrust, thrust_t, clampf(dt*6,0,1))
	# v10 viagem de fase: cabeca 45% ao longo do canal + dele 55% (thrust
	# do corpo/colo), soma = delta s desde o contato (s=-40); sem servo longo
	var bob := clampf((s+0.040)*bob_share, -0.020, bob_cap)  # v14 bob_share, v15 cap
	var head_t := canal*bob
	var male_des := -canal*(s+0.040)*male_share  # v14 male_share
	if blocked: male_des = -canal*0.030*(male_share/0.70)
	var male_new := male_phase_offset.lerp(male_des, clampf(dt*6,0,1))
	var male_delta := male_new - male_phase_offset
	male_phase_offset = male_new
	if male_delta.length() > 0.00001 and stage != null:
		var mm: Node3D = stage.get("_male_model")
		mm.position += male_delta
		if colo_body != null and not creep_stopped:
			var cd := Vector3(male_delta.x, male_delta.y*colo_y_factor, male_delta.z)
			colo_body.position += cd; colo_applied += cd
		piece_base_anchor += male_delta
		male_pelvis += male_delta
	if blocked: head_t = side*0.006
	if over: head_t += -canal*0.014 + head_up*0.006
	if withdrawing: head_t += -canal*withdraw_follow*suc_new  # boca acompanha a saida (v15)
	apply_head_shift(head_shift.lerp(head_t, clampf(dt*6,0,1)))
	# v12 drift comp: raiz persegue desired=ancora-canal*axial_fase com
	# ganho 0,5 teto 1,5mm/passo; ele visual+raiz+pelve transladam juntos,
	# colo creep xz acompanha (sem chunk, sem snap dela). Bloqueio: axial
	# do male_des (-30mm) preservado.
	var anch_d := anchor_now()
	var axial_des := 0.134 + (s+0.040)*(male_share+bob_share)  # v17
	if blocked: axial_des = 0.134 + 0.030*(male_share/0.70)
	var desired_root := anch_d - canal*axial_des
	var err_d := desired_root - piece_base_anchor
	var err_ax := canal*err_d.dot(canal)
	var corr := (err_d-err_ax) + err_ax*drift_axial_gain
	if drift_no_y_ant and s > 0.005 and vel > 0.0: corr.y = 0.0  # v15: nao persegue y na antecipacao (colo nao acompanha y: perseguir so criava mismatch)
	corr = corr.limit_length(0.0012)
	if s > 0.005 and vel > 0.0: drift_y_ant_total += corr.y
	if corr.length() > 0.00001 and stage != null:
		var mm3: Node3D = stage.get("_male_model")
		mm3.position += corr
		piece_base_anchor += corr; male_pelvis += corr; drift_comp_total += corr
		if colo_body != null and not creep_stopped:
			var cd2 := Vector3(corr.x, corr.y*colo_y_factor, corr.z)
			colo_body.position += cd2; colo_applied += cd2
	# alvo da ponta: sobre o canal na ancora desejada; bloqueio NAO segue o
	# desvio lateral (ponta fica fora, encosta no canto/bochecha)
	var anch := anchor_now()
	var dir_ra := (anch - (piece_base_anchor+canal*thrust)).normalized()
	if blocked:
		tip_target = anch - side*a - dir_ra*0.012
	else:
		# ponta sobre a linha do canal na ancora verdadeira (v9)
		tip_target = anch - canal*s
	return s


# ---- v8 reautoria pose dict (solver offline solve_pose.py) ----
func set_candidate(name: String) -> void:
	cand_name = name
	if name == "V11G":  # so geometria: delta her zero sobre dict baked
		author_T = Vector3.ZERO; author_rt = Vector3.ZERO; author_rh = Vector3.ZERO
	elif name == "V11H" or name == "V11HM":  # cabeca baixa colo: desce 35mm + flexao tronco/cabeca
		author_T = Vector3(0.0,-0.035,0.0)
		author_rt = Vector3(0.917,-0.389,0.090).normalized()*-0.16
		author_rh = Vector3(0.917,-0.389,0.090).normalized()*-0.12
	elif name == "V11P":  # geometria PRE-assentamento (sem snap iterativo):
		# delta rodada0 H3 (47,62,14)mm: ele 55% via M (colo nasce no lugar),
		# ela 45% via T + cabeca baixa H; solver so mede a projecao.
		author_T = Vector3(-0.021,-0.063,-0.006)
		author_rt = Vector3(0.917,-0.389,0.090).normalized()*-0.16
		author_rh = Vector3(0.917,-0.389,0.090).normalized()*-0.12
		author_M = Vector3(-0.142984,-0.003082,-0.055984) + Vector3(0.026,0.034,0.008)
	elif name == "V12A":  # flexao extra moderada: tronco -0,12 cabeca -0,10 desce 20
		author_T = Vector3(0.0,-0.020,0.0)
		author_rt = Vector3(0.917,-0.389,0.090).normalized()*-0.12
		author_rh = Vector3(0.917,-0.389,0.090).normalized()*-0.10
	elif name.begins_with("V13"):
		# base V12A intacta (tronco -0,12 cabeca -0,10 desce 20mm)
		author_T = Vector3(0.0,-0.020,0.0)
		author_rt = Vector3(0.917,-0.389,0.090).normalized()*-0.12
		author_rh = Vector3(0.917,-0.389,0.090).normalized()*-0.10
		pitch_deg = 0.0; head_ext_rad = 0.0; canal_up_k = 0.0
		if name == "V13P20": pitch_deg = 20.0  # so pitch rigido (descartada medida)
		elif name == "V13E": head_ext_rad = deg_to_rad(35.0); canal_up_k = 0.65
		elif name == "V13C": pitch_deg = 15.0; head_ext_rad = deg_to_rad(25.0); canal_up_k = 0.65
		elif name == "V13C2": pitch_deg = 15.0; head_ext_rad = deg_to_rad(35.0); canal_up_k = 0.80
		elif name == "V13D": trunk_ext_rad = 0.35; head_ext_rad = deg_to_rad(25.0); male_pitch_deg = 15.0; canal_up_k = 0.65
		print("[cand-v13] pitch_deg=",pitch_deg," head_ext_deg=",rad_to_deg(head_ext_rad)," canal_up_k=",canal_up_k," trunk_ext_rad=",trunk_ext_rad," male_pitch_deg=",male_pitch_deg)
	elif name.begins_with("V19"):
		# base V18F EXATA + alavancas v19
		author_T = Vector3(0.0,-0.020,0.0)
		author_rt = Vector3(0.917,-0.389,0.090).normalized()*-0.12
		author_rh = Vector3(0.917,-0.389,0.090).normalized()*-0.10
		pitch_deg = 0.0; trunk_ext_rad = 0.35; head_ext_rad = deg_to_rad(25.0)
		male_pitch_deg = 15.0; canal_up_k = 0.65
		stab_linear = 0.35; stab_tau = 0.35; head_shift_uniform = true
		male_share = 0.62; bob_share = 0.45; colo_rebirth = true
		drift_no_y_ant = false; drift_axial_gain = 0.80
		seal_current = true; bob_cap = 0.028
		withdraw_seal = 0.85; withdraw_follow = 0.035; suction_lip_canal = 0.007
		seal_slide = true
		colo_rebirth_frac = 0.35; colo_y_factor = 0.0
		slit_anchor = true; slit_off = RED_OFF; anchor_canal_off = RED_CANAL_OFF
		red_anchor = true; ring_face_off = 0.004
		cam_canal_off = 0.045
		authored_lips = true; lip_tube = 0.0070
		bend_on = false
		anticip_seal = 0.45
		centerline_on = true; shot_slow = true; bridge_on = true
		jaw_max_v = 6.0; lip_spread = 0.009
		seal_pull = 0.70; seal_cap = 0.014; seal_radius_off = 0.006
		lip_morph_on = true
		if name in ["V19A","V19B","V19C","V19F"]:
			# max_local: selo osseo fraco, morph forte compensa o hug
			seal_pull = 0.45; seal_cap = 0.010; seal_radius_off = 0.004
			jaw_max_v = 5.0; lip_spread = 0.007
			morph_strong = true; head_uniform2 = true
		if name in ["V19B"]:
			# A piorou max_local antecipacao (55,1): head_uniform2 fora;
			# colo acompanha parte do y dele + rebirth mais fundo
			head_uniform2 = false
			colo_y_factor = 0.20; colo_rebirth_frac = 0.50
		if name in ["V19C","V19F"]:
			# B rejeitado (colo menor = suporte perdido, anchor_y -30..55):
			# sem head_uniform2/colo; cabeca viaja menos, ele viaja mais
			head_uniform2 = false
			bob_cap = 0.020; male_share = 0.72
		print("[cand-v19] seal_pull=",seal_pull," seal_cap_mm=",seal_cap*1000,
			" jaw_max=",jaw_max_v," morph_strong=",morph_strong,
			" head_uniform2=",head_uniform2," colo_y_factor=",colo_y_factor,
			" colo_rebirth_frac=",colo_rebirth_frac," bridge_on=",bridge_on)
	elif name.begins_with("V18"):
		# base V17F EXATA + alavancas v18
		author_T = Vector3(0.0,-0.020,0.0)
		author_rt = Vector3(0.917,-0.389,0.090).normalized()*-0.12
		author_rh = Vector3(0.917,-0.389,0.090).normalized()*-0.10
		pitch_deg = 0.0; trunk_ext_rad = 0.35; head_ext_rad = deg_to_rad(25.0)
		male_pitch_deg = 15.0; canal_up_k = 0.65
		stab_linear = 0.35; stab_tau = 0.35; head_shift_uniform = true
		male_share = 0.62; bob_share = 0.45; colo_rebirth = true
		drift_no_y_ant = false; drift_axial_gain = 0.80
		seal_pull = 0.35; seal_cap = 0.008; seal_current = true; bob_cap = 0.028
		withdraw_seal = 0.85; withdraw_follow = 0.035; suction_lip_canal = 0.007
		seal_radius_off = -0.001; seal_slide = true
		colo_rebirth_frac = 0.35; colo_y_factor = 0.0
		slit_anchor = true; slit_off = RED_OFF; anchor_canal_off = RED_CANAL_OFF
		red_anchor = true; ring_face_off = 0.004
		cam_canal_off = 0.045
		authored_lips = true; lip_tube = 0.0070
		if name in ["V18A","V18B","V18C","V18F"]:
			bend_on = true; bend_k = 1.0
			seal_pull = 0.60; seal_cap = 0.011; seal_radius_off = 0.0
			anticip_seal = 0.30; lip_spread = 0.004
		if name == "V18B":
			seal_pull = 0.80; seal_cap = 0.014; seal_radius_off = 0.001
			anticip_seal = 0.45; lip_spread = 0.006
		if name == "V18C":
			bridge_on = true
		if name in ["V18D","V18E","V18F"]:
			# bend rejeitado (servo satura, malha torce): correcao rigida
			# centerline + staging lento + hug forte
			bend_on = false
			seal_pull = 0.80; seal_cap = 0.016; seal_radius_off = 0.004
			anticip_seal = 0.45; lip_spread = 0.006
			centerline_on = name != "V18E"
			shot_slow = true
			bridge_on = name == "V18F"
		if name == "V18F":
			jaw_max_v = 6.0; lip_spread = 0.009
			seal_pull = 0.70; seal_cap = 0.014; seal_radius_off = 0.006
			lip_morph_on = true
		# V18DIAG: V17F exata + perfil/male diag nas metricas
		print("[cand-v18] bend_on=",bend_on," bend_k=",bend_k,
			" seal_pull=",seal_pull," seal_cap_mm=",seal_cap*1000,
			" seal_radius_off_mm=",seal_radius_off*1000,
			" anticip_seal=",anticip_seal," lip_spread_mm=",lip_spread*1000,
			" bridge_on=",bridge_on," male_share=",male_share)
	elif name.begins_with("V17"):
		# base V16B EXATA + alavancas v17
		author_T = Vector3(0.0,-0.020,0.0)
		author_rt = Vector3(0.917,-0.389,0.090).normalized()*-0.12
		author_rh = Vector3(0.917,-0.389,0.090).normalized()*-0.10
		pitch_deg = 0.0; trunk_ext_rad = 0.35; head_ext_rad = deg_to_rad(25.0)
		male_pitch_deg = 15.0; canal_up_k = 0.65
		stab_linear = 0.35; stab_tau = 0.35; head_shift_uniform = true
		male_share = 0.40; bob_share = 0.45; colo_rebirth = true
		drift_no_y_ant = true
		seal_pull = 0.35; seal_cap = 0.008; seal_current = true; bob_cap = 0.028
		withdraw_seal = 0.50; withdraw_follow = 0.035; suction_lip_canal = 0.007
		seal_radius_off = -0.001
		slit_anchor = true; slit_off = SLIT_OFF; anchor_canal_off = SLIT_CANAL_OFF
		cam_canal_off = 0.045
		authored_lips = true; lip_tube = 0.0070
		if name == "V17DIAG":
			proj_diag = true
		else:
			# selo deslizante + colo desacoplado + servo antecipacao
			seal_slide = true; withdraw_seal = 0.85
			colo_rebirth_frac = 0.35; colo_y_factor = 0.0
			drift_no_y_ant = false; drift_axial_gain = 0.80
			male_share = 0.55; bob_cap = 0.036
		if name == "V17F":
			red_anchor = true; slit_off = RED_OFF; anchor_canal_off = RED_CANAL_OFF
			ring_face_off = 0.004; male_share = 0.62; bob_cap = 0.028
		if name == "V17A":
			# ancora na superficie vermelha medida (diag projecao v17)
			red_anchor = true; slit_off = RED_OFF; anchor_canal_off = RED_CANAL_OFF
			ring_face_off = 0.004
		if name == "V17B":
			# metade do caminho p/ superficie vermelha
			red_anchor = true; slit_off = RED_OFF_HALF; anchor_canal_off = RED_CANAL_OFF
			ring_face_off = 0.004
		# V17C: ancora V16B + selo/colo/servo (controle)
		print("[cand-v17] proj_diag=",proj_diag," seal_slide=",seal_slide,
			" red_anchor=",red_anchor," slit_off_mm=",slit_off*1000,
			" anchor_canal_off_mm=",anchor_canal_off*1000,
			" colo_rebirth_frac=",colo_rebirth_frac," colo_y_factor=",colo_y_factor,
			" drift_no_y_ant=",drift_no_y_ant," drift_axial_gain=",drift_axial_gain,
			" male_share=",male_share," bob_share=",bob_share," bob_cap_mm=",bob_cap*1000,
			" withdraw_seal=",withdraw_seal," ring_face_off_mm=",ring_face_off*1000)
	elif name.begins_with("V16"):
		# base V15D EXATA + fenda/autorados
		author_T = Vector3(0.0,-0.020,0.0)
		author_rt = Vector3(0.917,-0.389,0.090).normalized()*-0.12
		author_rh = Vector3(0.917,-0.389,0.090).normalized()*-0.10
		pitch_deg = 0.0; trunk_ext_rad = 0.35; head_ext_rad = deg_to_rad(25.0)
		male_pitch_deg = 15.0; canal_up_k = 0.65
		stab_linear = 0.35; stab_tau = 0.35; head_shift_uniform = true
		male_share = 0.40; bob_share = 0.45; colo_rebirth = true
		anchor_canal_off = 0.042; drift_no_y_ant = true
		seal_pull = 0.95; seal_cap = 0.014; seal_current = true; bob_cap = 0.028
		withdraw_seal = 0.50; withdraw_follow = 0.035; suction_lip_canal = 0.007
		seal_radius_off = -0.001
		if name != "V16DIAG":
			slit_anchor = true
			slit_off = SLIT_OFF
			anchor_canal_off = SLIT_CANAL_OFF
		cam_canal_off = 0.045 if name != "V16DIAG" else 0.0
		if name in ["V16B","V16C","V16D"]:
			authored_lips = true; lip_tube = 0.0070
			seal_pull = 0.35; seal_cap = 0.008
		if name == "V16C":
			# fenda na superficie visual (frontal +8mm facing, canal compensa)
			# + sem colo_rebirth (colo nao desce c/ raiz baixa)
			slit_off = Vector3(0.001, 0.0027, 0.007); anchor_canal_off = 0.009
			colo_rebirth = false
			lip_tube = 0.0055; seal_cap = 0.012; seal_pull = 0.60; jaw_max_v = 6.0
		if name == "V16D":
			# superficie visual de verdade: facing +7 sem compensar canal
			slit_off = Vector3(0.001, 0.0027, 0.007); anchor_canal_off = 0.002
			colo_rebirth = false; solver_y_clamp = 0.008
			lip_tube = 0.0050; seal_cap = 0.006; seal_pull = 0.25
		print("[cand-v16] slit_anchor=",slit_anchor," slit_off_mm=",slit_off*1000,
			" anchor_canal_off_mm=",anchor_canal_off*1000," authored_lips=",authored_lips,
			" lip_tube_mm=",lip_tube*1000," seal_pull=",seal_pull," seal_cap_mm=",seal_cap*1000,
			" jaw_max=",jaw_max_v)
	elif name.begins_with("V15"):
		# base V14E EXATA (contato a preservar) + alavancas v15
		author_T = Vector3(0.0,-0.020,0.0)
		author_rt = Vector3(0.917,-0.389,0.090).normalized()*-0.12
		author_rh = Vector3(0.917,-0.389,0.090).normalized()*-0.10
		pitch_deg = 0.0; trunk_ext_rad = 0.35; head_ext_rad = deg_to_rad(25.0)
		male_pitch_deg = 15.0; canal_up_k = 0.65
		stab_linear = 0.35; stab_tau = 0.35; head_shift_uniform = true
		male_share = 0.40; bob_share = 0.45; colo_rebirth = true
		anchor_canal_off = 0.042
		drift_no_y_ant = true
		if name in ["V15B","V15C","V15D"]:
			seal_pull = 0.85; seal_cap = 0.010; seal_radius_off = -0.001
			withdraw_seal = 0.65; withdraw_follow = 0.045; suction_lip_canal = 0.010
		if name == "V15C": bob_cap = 0.028
		if name == "V15D":
			seal_pull = 0.95; seal_cap = 0.014; seal_current = true; bob_cap = 0.028
			withdraw_seal = 0.50; withdraw_follow = 0.035; suction_lip_canal = 0.007
		print("[cand-v15] drift_no_y_ant=",drift_no_y_ant," seal_pull=",seal_pull,
			" seal_cap_mm=",seal_cap*1000," withdraw_seal=",withdraw_seal,
			" withdraw_follow_mm=",withdraw_follow*1000," bob_cap_mm=",bob_cap*1000)
	elif name.begins_with("V14"):
		# base V13D intacta: tronco ext 0,35 + cabeca ext 25 + ele pitch 15 + k=0,65
		author_T = Vector3(0.0,-0.020,0.0)
		author_rt = Vector3(0.917,-0.389,0.090).normalized()*-0.12
		author_rh = Vector3(0.917,-0.389,0.090).normalized()*-0.10
		pitch_deg = 0.0; trunk_ext_rad = 0.35; head_ext_rad = deg_to_rad(25.0)
		male_pitch_deg = 15.0; canal_up_k = 0.65
		stab_linear = 0.35; stab_tau = 0.35; head_shift_uniform = true
		male_share = 0.40; bob_share = 0.45
		colo_rebirth = name in ["V14B","V14C","V14D","V14E"]
		if name == "V14C" or name == "V14F": anchor_canal_off = 0.028  # F=A+ancora sem rebirth (fallback)
		elif name == "V14E": anchor_canal_off = 0.042
		elif name == "V14D": anchor_canal_off = 0.028; stab_linear = 0.50; stab_tau = 0.50
		print("[cand-v14] stab_linear=",stab_linear," stab_tau=",stab_tau,
			" anchor_canal_off_mm=",anchor_canal_off*1000," male_share=",male_share,
			" bob_share=",bob_share," colo_rebirth=",colo_rebirth)
	elif name == "V12B":  # flexao extra forte: tronco -0,22 cabeca -0,16 desce 35
		author_T = Vector3(0.0,-0.035,0.0)
		author_rt = Vector3(0.917,-0.389,0.090).normalized()*-0.22
		author_rh = Vector3(0.917,-0.389,0.090).normalized()*-0.16
	elif name == "V12C":  # flexao extra leve: tronco -0,07 cabeca -0,06 desce 10
		author_T = Vector3(0.0,-0.010,0.0)
		author_rt = Vector3(0.917,-0.389,0.090).normalized()*-0.07
		author_rh = Vector3(0.917,-0.389,0.090).normalized()*-0.06
	elif name == "V11H2":  # mais forte: desce 55mm + flexao maior
		author_T = Vector3(0.0,-0.055,0.0)
		author_rt = Vector3(0.917,-0.389,0.090).normalized()*-0.26
		author_rh = Vector3(0.917,-0.389,0.090).normalized()*-0.18
	if name == "I":
		author_T = Vector3(0.222078,0.013736,0.083507); author_rt = Vector3(0.074031,0.646515,-0.984216)
		author_rh = Vector3(0.053805,0.106994,-0.419203); author_M = Vector3(-0.134343,-0.008309,-0.050517)
	elif name == "K":
		author_T = Vector3(0.218654,0.010855,0.085157); author_rt = Vector3(0.09487,0.655272,-0.857026)
		author_rh = Vector3(0.046096,0.126281,-0.388117); author_M = Vector3(-0.132271,-0.006566,-0.051515)
	print("[cand] ",cand_name," T=",author_T," rt=",author_rt," rh=",author_rh," M=",author_M)

func apply_author(st: Node) -> void:
	# masculino: translacao M (bake dict: ossos raiz MALE_BASE_POSE + root peca)
	var male_model: Node3D = st.get("_male_model")
	male_model.position += author_M
	var ref: Skeleton3D = st.get("_pose_skeleton")
	if baked:
		print("[baked] dict reautorado ja no hibana_blow.gd; so masculino M no no")
		var hyb0 = st.get("_hybrid"); hyb0.sync_skin(); hyb0.snap_to_reference()
		print("[author] mouth_ref=",mouth_bones(ref)," chest_ref=",bg(ref,"DEF-spine.003"))
		return
	# ela: translacao T no DEF-spine (local via base do pai)
	var idx := ref.find_bone("DEF-spine")
	var parent := ref.get_bone_parent(idx)
	var pbasis := Basis.IDENTITY
	if parent >= 0:
		pbasis = (ref.global_transform * ref.get_bone_global_pose(parent)).basis.orthonormalized()
	ref.set_bone_pose_position(idx, ref.get_bone_pose_position(idx) + pbasis.inverse()*author_T)
	ref.force_update_all_bone_transforms()
	# tronco distribuido spine.001/.002/.003 (1/3 cada) + cabeca spine.006
	# distribuido p/ juntas do hibrido: pelve 25% -> peito 100%
	for pair in [["DEF-spine",0.25],["DEF-spine.001",0.35],["DEF-spine.002",0.25],["DEF-spine.003",0.15]]:
		rotate_bone_world(ref, pair[0], Quaternion(author_rt.normalized(), author_rt.length()*float(pair[1])))
	var qh := Quaternion(author_rh.normalized(), author_rh.length())
	rotate_bone_world(ref, "DEF-spine.006", qh)
	if head_ext_rad > 0.0:
		# v13 extensao p/ camera distribuida (nao e flexao: sinal oposto)
		var ext_axis := Vector3(0.917,-0.389,0.090).normalized()
		for pair2 in [["DEF-spine.002",0.25],["DEF-spine.003",0.35],["DEF-spine.006",0.40]]:
			rotate_bone_world(ref, pair2[0], Quaternion(ext_axis, head_ext_rad*float(pair2[1])))
	if trunk_ext_rad > 0.0:
		# v13D: rotacao do arranjo sem girar pernas/apoio contra o chao
		# (pitch rigido V13C ejetou: thigh_l 2598N no HybridFloor)
		var ext_axis2 := Vector3(0.917,-0.389,0.090).normalized()
		for pair3 in [["DEF-spine.001",0.30],["DEF-spine.002",0.35],["DEF-spine.003",0.35]]:
			rotate_bone_world(ref, pair3[0], Quaternion(ext_axis2, trunk_ext_rad*float(pair3[1])))
	ref.force_update_all_bone_transforms()
	if male_pitch_deg != 0.0:
		var male_sk2: Skeleton3D = st.get("_male_skeleton")
		var mpivot := bg(male_sk2,"DEF-spine")
		var mq := Quaternion(Vector3(0.917,-0.389,0.090).normalized(), deg_to_rad(male_pitch_deg))
		var mm2: Node3D = st.get("_male_model")
		mm2.global_transform = Transform3D(Basis(mq)*mm2.global_transform.basis,
			mpivot + mq*(mm2.global_position-mpivot))
		arranjo_piece_root = mpivot + mq*((Vector3(st.get("_piece_root_w"))+author_M)-mpivot)
		arranjo_piece_set = true
		print("[arranjo-v13D] male_pitch_deg=",male_pitch_deg," pivot=",mpivot,
			" male_pelvis=",bg(male_sk2,"DEF-spine")," piece_root=",arranjo_piece_root,
			" mouth_ref=",mouth_bones(ref))
	if pitch_deg != 0.0:
		# v13 pitch rigido do arranjo inteiro em torno do pivo boca/pelve dele:
		# ela (raiz DEF-spine), ele (no do modelo) e raiz da peca giram juntos;
		# colo nasce depois (configure) dos ossos dele ja girados; chao/gravidade
		# NAO giram (assentamento mede o custo real de apoio).
		var male_sk: Skeleton3D = st.get("_male_skeleton")
		var pivot := (mouth_bones(ref) + bg(male_sk,"DEF-spine"))*0.5
		var paxis := Vector3(0.917,-0.389,0.090).normalized()
		var qp := Quaternion(paxis, deg_to_rad(pitch_deg))
		var ridx := ref.find_bone("DEF-spine")
		var rpar := ref.get_bone_parent(ridx)
		var rpbasis := Basis.IDENTITY
		if rpar >= 0:
			rpbasis = (ref.global_transform * ref.get_bone_global_pose(rpar)).basis.orthonormalized()
		var root_w := bg(ref,"DEF-spine")
		var root_des := pivot + qp*(root_w-pivot)
		ref.set_bone_pose_position(ridx, ref.get_bone_pose_position(ridx) + rpbasis.inverse()*(root_des-root_w))
		rotate_bone_world(ref, "DEF-spine", qp)
		ref.force_update_all_bone_transforms()
		var mm: Node3D = st.get("_male_model")
		mm.global_transform = Transform3D(Basis(qp)*mm.global_transform.basis,
			pivot + qp*(mm.global_position-pivot))
		arranjo_piece_root = pivot + qp*((Vector3(st.get("_piece_root_w"))+author_M)-pivot)
		arranjo_piece_set = true
		print("[arranjo-v13] pitch_deg=",pitch_deg," pivot=",pivot," axis=",paxis,
			" mouth_ref=",mouth_bones(ref)," male_pelvis=",bg(male_sk,"DEF-spine"),
			" piece_root=",arranjo_piece_root)
	var hyb = st.get("_hybrid")
	hyb.sync_skin(); hyb.snap_to_reference()
	# valores p/ bake no dict scratch (hibana_blow.gd)
	for bn in ["DEF-spine","DEF-spine.001","DEF-spine.002","DEF-spine.003","DEF-spine.006"]:
		var i2 := ref.find_bone(bn)
		print("[bake-her] ",bn," pos=",ref.get_bone_pose_position(i2)," rot=",ref.get_bone_pose_rotation(i2))
	var male: Skeleton3D = st.get("_male_skeleton")
	for i3 in male.get_bone_count():
		if male.get_bone_parent(i3) < 0:
			print("[bake-male-root] ",male.get_bone_name(i3)," pos=",male.get_bone_pose_position(i3))
	print("[author] mouth_ref=",mouth_bones(ref)," chest_ref=",bg(ref,"DEF-spine.003"))

# ---- anel labial autorado: ArrayMesh + blend shape seal + material rosa ----
func build_ring(st: Node) -> void:
	var seg_a := 56; var seg_t := 18
	var verts := PackedVector3Array(); var normals := PackedVector3Array()
	var seal_verts := PackedVector3Array(); var seal_normals := PackedVector3Array()
	var idxs := PackedInt32Array()
	# base aberta (a,b,tubo) -> seal abraçando haste r19 (anel interno ~17mm)
	var open_p := Vector3(0.0240,0.0065,0.0045)
	var seal_p := Vector3(0.0205,0.0205,0.0038)
	if authored_lips:
		open_p = Vector3(0.0230,0.0090,0.0060)
		seal_p = Vector3(0.0200,0.0200,lip_tube)  # v11 anel achatado: tubo 3,8mm (v10 9mm bola rosa), interno 16,7mm < haste r19 abraçando
	for i in seg_a+1:
		var th := TAU*float(i)/seg_a
		for j in seg_t+1:
			var ph := TAU*float(j)/seg_t
			for k in 2:
				var prm: Vector3 = open_p if k == 0 else seal_p
				var c := Vector3(cos(th)*prm.x, sin(th)*prm.y, 0)
				var radial := Vector3(cos(th), sin(th), 0)
				var off := radial*(cos(ph)*prm.z) + Vector3(0,0,sin(ph)*prm.z*0.72)
				var v := c + off
				var n := (radial*cos(ph) + Vector3(0,0,sin(ph))).normalized()
				if k == 0: verts.append(v); normals.append(n)
				else: seal_verts.append(v); seal_normals.append(n)
	for i in seg_a:
		for j in seg_t:
			var a0 := i*(seg_t+1)+j; var b0 := (i+1)*(seg_t+1)+j
			idxs.append_array([a0,b0,a0+1, b0,b0+1,a0+1])
	var arrays := []; arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts; arrays[Mesh.ARRAY_NORMAL] = normals; arrays[Mesh.ARRAY_INDEX] = idxs
	var seal_arrays := []; seal_arrays.resize(Mesh.ARRAY_MAX)
	seal_arrays[Mesh.ARRAY_VERTEX] = seal_verts; seal_arrays[Mesh.ARRAY_NORMAL] = seal_normals
	var mesh := ArrayMesh.new()
	mesh.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
	mesh.add_blend_shape("seal")
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [seal_arrays])
	ring = MeshInstance3D.new(); ring.name = "LabioIntegradoV12"; ring.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.62,0.30,0.34); mat.roughness = 0.42
	mat.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	ring.set_surface_override_material(0, mat)
	st.add_child(ring)
	print("[ring] verts=",verts.size()," blendshapes=",mesh.get_blend_shape_count())
	update_ring()

func build_lip_morph(st: Node) -> void:
	if not lip_morph_on: return
	update_face_frame()
	var mi := head_mi(st)
	if mi == null or mi.skin == null: return
	var anch := anchor_now()
	var mats := []
	for bi in mi.skin.get_bind_count():
		var bidx := skin.find_bone(mi.skin.get_bind_name(bi))
		if bidx < 0: bidx = mi.skin.get_bind_bone(bi)
		mats.append(skin.global_transform * skin.get_bone_global_pose(bidx) * mi.skin.get_bind_pose(bi))
	var newmesh := ArrayMesh.new()
	newmesh.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
	newmesh.add_blend_shape("seal_hug")
	var moved := 0; var maxd := 0.0
	for si in mi.mesh.get_surface_count():
		var arrays := mi.mesh.surface_get_arrays(si)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		var per := bones.size() / maxi(verts.size(),1) if bones.size() > 0 else 0
		var seal_verts := PackedVector3Array(); seal_verts.resize(verts.size())
		for vi in verts.size():
			var delta := Vector3.ZERO
			if si in [6,8] and per > 0:
				var acc := Vector3.ZERO; var lipw := 0.0
				var msum: Basis = Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO)
				for k in per:
					var w := weights[vi*per+k]
					if w > 0.0001:
						acc += w * (mats[bones[vi*per+k]] * verts[vi])
						var bb: Basis = mats[bones[vi*per+k]].basis
						msum = Basis(msum.x+bb.x*w, msum.y+bb.y*w, msum.z+bb.z*w)
						if mi.skin.get_bind_name(bones[vi*per+k]).begins_with("DEF-lip"): lipw += w
				if lipw >= 0.5:
					var rel := acc - anch
					var ax := rel.dot(canal)
					var radial_vec := rel - canal*ax
					var rad := radial_vec.length()
					if rad > 0.001:
						var fade := clampf(1.0 - absf(ax)/(0.055 if morph_strong else 0.040), 0.0, 1.0)
						var wgt := clampf((lipw-0.5)*2.0, 0.0, 1.0) * fade
						var dr := clampf(0.019-rad, -0.009 if morph_strong else -0.006, 0.017 if morph_strong else 0.012)
						var dworld := (radial_vec/rad)*dr*wgt + canal*clampf(-ax*0.3,-0.006 if morph_strong else -0.004,0.006 if morph_strong else 0.004)*wgt
						delta = msum.inverse() * dworld
						if dworld.length() > 0.001: moved += 1
						maxd = maxf(maxd, dworld.length())
			seal_verts[vi] = verts[vi] + delta
		var seal_arrays := []; seal_arrays.resize(Mesh.ARRAY_MAX)
		seal_arrays[Mesh.ARRAY_VERTEX] = seal_verts
		seal_arrays[Mesh.ARRAY_NORMAL] = arrays[Mesh.ARRAY_NORMAL]
		newmesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [seal_arrays])
		var mat = mi.mesh.surface_get_material(si)
		if mat: newmesh.surface_set_material(si, mat)
	mi.mesh = newmesh
	mi.set_blend_shape_value(0, 0.0)
	print("[lip-morph-v18] moved=",moved," max_delta_mm=",maxd*1000," surfaces=",newmesh.get_surface_count())
func update_ring() -> void:
	if ring == null: return
	update_face_frame()
	var anch := anchor_now()
	ring_k = clampf(seal_k,0.0,1.0) * (1.0 if phase_s < 0.005 else 0.5)  # v15 retirada: anel parcial
	if seal_slide: ring_k = clampf(seal_k,0.0,1.0)  # v17 selo inteiro deslizando
	if phase_align > ALIGN_MAX: ring_k = 0.0
	# plano da face (base, integrado a superficie) -> plano perpendicular
	# a haste (seal abraçando): slerp de basis por ring_k
	var face_basis := Basis(side, head_up, -facing)  # right-handed (side=facing x up)
	var shaft_n := shaft_axis.normalized()
	var e1 := side - shaft_n*side.dot(shaft_n)
	if e1.length() < 0.1: e1 = head_up - shaft_n*head_up.dot(shaft_n)
	e1 = e1.normalized()
	var e2 := shaft_n.cross(e1).normalized()
	var seal_basis := Basis(e1, e2, shaft_n)
	var q := face_basis.get_rotation_quaternion().slerp(seal_basis.get_rotation_quaternion(), ring_k)
	var flat := 0.45 if phase_align > ALIGN_MAX else 1.0
	var slide := 0.0
	if seal_slide and phase_s > 0.005 and seal_k > 0.05:
		slide = clampf(phase_s + 0.004, 0.0, 0.045)  # labio atras da ponta saindo
	ring.global_transform = Transform3D(Basis(q) * Basis.from_scale(Vector3(1.0,flat,lerpf(1.0,0.55,ring_k))),
		anch + facing*(0.002+ring_face_off) - shaft_n*(0.002*ring_k + slide))  # v17 slide
	ring.set_blend_shape_value(0, ring_k)
	if lip_morph_on and head_mi_cached != null:
		head_mi_cached.set_blend_shape_value(0, clampf(pow(seal_k,0.75) if morph_strong else seal_k,0.0,1.0))

func build_ground(st: Node) -> void:
	var disc := CylinderMesh.new()
	disc.top_radius = 1.7; disc.bottom_radius = 1.7; disc.height = 0.01
	disc.radial_segments = 48
	ground_node = MeshInstance3D.new(); ground_node.name = "ChaoRefV19"
	ground_node.mesh = disc
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.15,0.15,0.17); gmat.roughness = 0.95
	ground_node.set_surface_override_material(0, gmat)
	ground_node.position = Vector3(0.0,-0.006,-0.25)
	ground_node.visible = false
	st.add_child(ground_node)
	light_node = st.get_node_or_null("Light") as DirectionalLight3D
	print("[ground-v19] chao ref + light=", light_node != null)
func set_wide_staging(on: bool) -> void:
	if ground_node: ground_node.visible = on
	if light_node: light_node.shadow_enabled = on
func cam_close2(anch: Vector3) -> void:
	# v15 close refeita: facing HORIZONTAL (a antiga facing*0,48 entrava na
	# pele/cabelo na pose estabilizada: branco V14E); up=canal (haste vertical)
	update_face_frame()
	var fh := Vector3(facing.x,0,facing.z).normalized()
	cam.fov = 34.0
	cam.position = anch + canal*cam_canal_off + fh*0.58 + side*0.22 + Vector3.UP*0.16
	cam.look_at(anch + canal*(cam_canal_off-0.02), canal)
func cam_frontal2(anch: Vector3) -> void:
	# v15 frontal refeita: de frente ao facing horizontal, up do mundo
	# (roll natural declarado, sem forcar canal)
	update_face_frame()
	var fh2 := Vector3(facing.x,0,facing.z).normalized()
	cam.fov = 36.0
	cam.position = anch + canal*cam_canal_off + fh2*0.82 - side*0.04 + Vector3.UP*0.07
	cam.look_at(anch + canal*cam_canal_off + Vector3(0,-0.03,0), Vector3.UP)
func cam_v30roll(anch: Vector3) -> void:
	update_face_frame()
	var fh3 := Vector3(facing.x,0,facing.z).normalized()
	cam.fov = 30.0
	cam.near = 0.02
	# v19 recuo 0,85->1,08 + lateral 0,18->0,30: limite nao entra no corpo
	cam.position = anch + canal*cam_canal_off + fh3*1.08 + side*0.30 + Vector3.UP*0.18
	cam.look_at(anch + canal*cam_canal_off + Vector3(0,-0.06,0), canal)
func cam_wide3() -> void:
	# v19 wide do lado oposto ao wide classico, enquadrando boca+raiz+
	# pelve dele: a conexao peca x pelve tem de ler em perfil
	update_face_frame()
	var anch := anchor_now()
	var mid := (anch + piece_base_anchor + male_pelvis) / 3.0
	var perp := Vector3(canal.z, 0, -canal.x).normalized()
	if perp.dot(Vector3(1.75,0,-1.75)) < 0: perp = -perp  # mesmo lado do wide (oposto ocluia: DIAG)
	cam.fov = 40.0
	cam.near = 0.02
	cam.position = mid + perp*2.05 + Vector3.UP*0.58
	cam.look_at(mid + Vector3(0,-0.02,0), Vector3.UP)
	print("[wide3-v19] cam=",cam.position," mid=",mid," perp=",perp,
		" px_anchor=",cam.unproject_position(anch),
		" px_root=",cam.unproject_position(piece_base_anchor),
		" px_pelvis=",cam.unproject_position(male_pelvis))
func measure_phase(tag: String, s: float, a: float, st: Node) -> void:
	var oa := oral_anchor(st, skin, false)
	var anchor: Vector3 = anchor_now()
	var pm := piece_mesh()
	var tip: Vector3 = pm["tip"]
	var rel := tip - anchor
	var axial := -rel.dot(canal)
	var lateral_vec := rel - canal*rel.dot(canal)
	var plane_c := Vector3.ZERO; var plane_n := 0
	for p in pm["verts"]:
		if absf((p-anchor).dot(canal)) < 0.012:
			plane_c += p; plane_n += 1
	var plane_lat := -1.0
	if plane_n > 0:
		plane_c /= plane_n
		var pv := plane_c-anchor
		plane_lat = (pv-canal*pv.dot(canal)).length()*1000
	var mi := head_mi(st)
	var surfs := skinned(mi, skin)
	var spine_d := bg(skin,"DEF-spine.006") - spine006_base_world
	var disps := PackedFloat32Array()
	for surf in surfs:
		if surf["surface"] != 0: continue
		var world: PackedVector3Array = surf["world"]
		for vi in mini(world.size(), face_base_verts.size()):
			disps.append(((world[vi]-face_base_verts[vi])-spine_d).length()*1000)
	disps.sort()
	var ml_max: float = disps[disps.size()-1] if disps.size() else -1
	var ml_p95: float = disps[int(disps.size()*0.95)] if disps.size() else -1
	var lip_rad := PackedFloat32Array(); var lip_ax := PackedFloat32Array(); var lip_hug := 0
	var hug_surf := {}; var rad_hist := [0,0,0,0,0]
	for surf2 in oa["surfs"]:
		if not (surf2["surface"] in [0,6,8]): continue
		var w2: PackedVector3Array = surf2["world"]
		for vi2 in w2.size():
			if surf2["lipw"][vi2] >= 0.5:
				var rel2 := w2[vi2]-anchor; var ax2 := rel2.dot(canal)
				var rad2 := (rel2-canal*ax2).length()*1000.0
				lip_rad.append(rad2); lip_ax.append(ax2*1000.0)
				var hug2 := rad2 >= 13.0 and rad2 <= 25.0 and absf(ax2*1000.0) <= 28.0
				if hug2: lip_hug += 1
				var sk2 := str(surf2["surface"])
				if not hug_surf.has(sk2): hug_surf[sk2] = [0,0]
				hug_surf[sk2][1] += 1
				if hug2: hug_surf[sk2][0] += 1
				var hb := 0 if rad2 < 8.0 else (1 if rad2 < 13.0 else (2 if rad2 <= 25.0 else (3 if rad2 <= 35.0 else 4)))
				rad_hist[hb] += 1
	lip_rad.sort(); lip_ax.sort()
	var shaft_plane_rmax := 0.0
	for p2 in pm["verts"]:
		var rel3: Vector3 = p2-anchor
		if absf(rel3.dot(canal)) < 0.012:
			shaft_plane_rmax = maxf(shaft_plane_rmax,(rel3-canal*rel3.dot(canal)).length()*1000.0)
	var mouth_w := ((bg(skin,"DEF-lip.T.L.001")+bg(skin,"DEF-lip.B.L.001"))*0.5).distance_to((bg(skin,"DEF-lip.T.R.001")+bg(skin,"DEF-lip.B.R.001"))*0.5)*1000.0
	# v18 perfil centerline: estacoes atras da ponta, centroide perp (e1,e2)
	var e1p := side - canal*side.dot(canal); e1p = e1p.normalized()
	var e2p := canal.cross(e1p).normalized()
	var profile := []
	for station in [0.0,20.0,40.0,60.0,80.0,100.0,130.0,160.0,190.0]:
		var cc := Vector3.ZERO; var nn := 0
		var lo := Vector3(1e9,1e9,0); var hi := Vector3(-1e9,-1e9,0)
		for p in pm["verts"]:
			var relp: Vector3 = p - anchor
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
	if cam != null:
		cam_close2(anchor)
		print("[proj18] ",tag," px_anchor=",cam.unproject_position(anchor),
			" px_ring=",cam.unproject_position(ring.global_position) if ring else Vector2.ZERO,
			" px_tip=",cam.unproject_position(tip),
			" px_base=",cam.unproject_position(Vector3(pm["base"])),
			" px_station80=",cam.unproject_position(tip-canal*0.080))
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
		vi3 += stride
	var colo_avg := {}
	for role_a in colo_hist:
		var arr_a: Array = colo_hist[role_a]
		if arr_a.size() > 0:
			var sum_a := 0.0
			for v_a in arr_a: sum_a += float(v_a)
			colo_avg[role_a] = snappedf(sum_a/arr_a.size(),0.1)
	var hyb = st.get("_hybrid"); var core = hyb.core
	var m: Dictionary = hyb.measure()
	var colo_roles := []
	var colo_imp := {}
	for role in hyb._roles:
		var b = core.bodies[role]
		if b.grounded and b.support_body and String(b.support_body.name) == "ColoDele":
			colo_roles.append(role)
			colo_imp[role] = snappedf(b.impulse_y*120.0,0.1)
	print("[measure] ", JSON.stringify({"tag":tag,"s_cmd_mm":snappedf(s*1000,0.1),
		"s_mesh_mm":snappedf(axial*1000,0.1),"align_cmd_mm":a*1000,
		"tip_lateral_mm":snappedf(lateral_vec.length()*1000,0.1),
		"shaft_plane_lat_mm":snappedf(plane_lat,0.1),"plane_vec_mm":str((plane_c-anchor)*1000) if plane_n>0 else "none","shaft_plane_n":plane_n,
		"jaw_deg":snappedf(jaw_deg,0.01),"lip_gap_mesh_mm":snappedf(lip_gap_mesh(oa["surfs"]),0.1),
		"resistance":snappedf(resistance,0.001),"suction":snappedf(suction,0.001),
		"seal_k":snappedf(seal_k,0.001),
		"max_local_mesh_mm":snappedf(ml_max,0.1),"max_local_mesh_p95_mm":snappedf(ml_p95,0.1),
		"mouth_err_mm":snappedf(mouth_bones(skin).distance_to(mouth_bones(skel))*1000,0.1),
		"max_deg":snappedf(float(m.get("max_deg",0)),0.1),
		"rms_mm":snappedf(float(m.get("rms",0))*1000,0.1),
		"support":str(core.active_support),"colo_roles":str(colo_roles),"colo_impulse_N":colo_imp,"ring_k":snappedf(ring_k,0.001),"shaft_canal_deg":snappedf(rad_to_deg(acos(clampf(shaft_axis.dot(canal),-1,1))),0.1),"cand":cand_name,"author_T_mm":str(author_T*1000),"author_M_mm":str(author_M*1000),
		"piece_base":str(pm["base"]),"piece_tip":str(tip),
		"base_anchor_dist_mm":snappedf(bg(pskel,"DEF-Bone").distance_to(piece_base_anchor)*1000,0.1),
		"base_male_pelvis_mm":snappedf(bg(pskel,"DEF-Bone").distance_to(male_pelvis)*1000,0.1),
		"tip_target":str(tip_target),"canal":str(canal),"lean_mm":snappedf(lean_vec.length()*1000,0.1),
		"thrust_mm":snappedf(thrust*1000,0.1),"servo_mm":snappedf(thrust_extra*1000,0.1),"head_shift_mm":snappedf(head_shift.length()*1000,0.1),
		"piece_len_mm":snappedf(float(pm["len_mm"]),0.1),
		"shaft_rmax_mm":snappedf(float(pm["shaft_rmax_mm"]),0.1),
		"anchor":str(anchor),"lip_centroid":str(oa["anchor"]),
		"canal_facing_deg":snappedf(rad_to_deg(acos(clampf(canal.dot(-facing),-1,1))),0.1),
		"canal_side_comp":snappedf(canal.dot(side),0.001),
		"canal_headup_comp":snappedf(canal.dot(head_up),0.001),
		"root_anchor_mm":snappedf(piece_base_anchor.distance_to(anchor)*1000,0.1),
		"root_line_perp_mm":snappedf(((piece_base_anchor-anchor)-canal*(piece_base_anchor-anchor).dot(canal)).length()*1000,0.1),
		"root_axial_mm":snappedf((piece_base_anchor-anchor).dot(canal)*1000,0.1),
		"canal_dir_err_deg":snappedf(rad_to_deg(acos(clampf(canal.dot((anchor-piece_base_anchor).normalized()),-1,1))),0.1),
		"base_mesh_raiz_mm":snappedf(Vector3(pm["base"]).distance_to(piece_base_anchor)*1000,0.1),
		"base_mesh_pelve_mm":snappedf(Vector3(pm["base"]).distance_to(male_pelvis)*1000,0.1),
		"anchor_y_mm":snappedf(anchor.y*1000,0.1),"canal_y":snappedf(canal.y,0.001),
		"facing_y":snappedf(facing.y,0.001),"seal_tube_mm":3.8,
		"male_phase_offset_mm":str(male_phase_offset*1000),
		"canal_from_vertical_deg":snappedf(rad_to_deg(acos(clampf(canal.y,-1,1))),0.1),
		"drift_comp_mm":str(drift_comp_total*1000),
		"colo_applied_mm":str(colo_applied*1000),
		"colo_mismatch_mm":str((geo_male_total+male_phase_offset+drift_comp_total-colo_applied)*1000),
		"colo_mismatch_len_mm":snappedf((geo_male_total+male_phase_offset+drift_comp_total-colo_applied).length()*1000,0.1),
		"creep_stopped":creep_stopped,
		"pitch_deg":pitch_deg,"head_ext_deg":snappedf(rad_to_deg(head_ext_rad),0.1),
		"canal_up_k":canal_up_k,"canal_face":str(canal_face),
		"canal_face_vert_deg":snappedf(rad_to_deg(acos(clampf(canal_face.y,-1,1))),0.1),
		"facing":str(facing),"head_up":str(head_up),"head_up_y":snappedf(head_up.y,0.001),
		"stab_linear":stab_linear,"stab_tau":stab_tau,
		"anchor_canal_off_mm":snappedf(anchor_canal_off*1000,0.1),
		"male_share":male_share,"bob_share":bob_share,"colo_rebirth":colo_rebirth,
		"colo_rebirth_mm":str(colo_rebirth_applied*1000),
		"lip_n":lip_rad.size(),
		"lip_rad_p10_mm":snappedf(lip_rad[int(lip_rad.size()*0.10)] if lip_rad.size() else -1,0.1),
		"lip_rad_p50_mm":snappedf(lip_rad[int(lip_rad.size()*0.50)] if lip_rad.size() else -1,0.1),
		"lip_rad_p90_mm":snappedf(lip_rad[int(lip_rad.size()*0.90)] if lip_rad.size() else -1,0.1),
		"lip_ax_p50_mm":snappedf(lip_ax[int(lip_ax.size()*0.50)] if lip_ax.size() else -1,0.1),
		"lip_hug_frac":snappedf(float(lip_hug)/maxi(lip_rad.size(),1),0.001),
		"shaft_plane_diam_mm":snappedf(shaft_plane_rmax*2.0,0.1),
		"mouth_w_mm":snappedf(mouth_w,0.1),
		"shaft_mouth_ratio":snappedf(shaft_plane_rmax*2.0/maxf(mouth_w,1.0),0.001),
		"drift_y_ant_mm":snappedf(drift_y_ant_total*1000,0.1),
		"head_shift_canal_mm":snappedf(head_shift.dot(canal)*1000,0.1),
		"colo_avg_N":colo_avg,"morph_strong":morph_strong,"head_uniform2":head_uniform2,"hug_by_surf":str(hug_surf),"rad_hist":str(rad_hist),"lip_morph_on":lip_morph_on,"centerline_on":centerline_on,"centerline_corr_mm":str(centerline_corr_vec*1000),"shot_slow":shot_slow,"bend_on":bend_on,"bend_k":bend_k,"anticip_seal":anticip_seal,"lip_spread_mm":lip_spread*1000,"bridge_on":bridge_on,"profile_mm":str(profile),"male_nearest_base_mm":snappedf(nb*1000,0.1),"male_nearest_root_mm":snappedf(nr*1000,0.1),"male_axis_dist_mm":snappedf(naxis*1000,0.1),"male_verts_n":mv.size(),"proj_diag":proj_diag,"seal_slide":seal_slide,"red_anchor":red_anchor,"colo_rebirth_frac":colo_rebirth_frac,"colo_y_factor":colo_y_factor,"drift_axial_gain":drift_axial_gain,"ring_face_off_mm":ring_face_off*1000,"slit_anchor":slit_anchor,"slit_off_mm":str(slit_off*1000),"authored_lips":authored_lips,"lip_tube_mm":lip_tube*1000,"jaw_max":jaw_max_v,"drift_no_y_ant":drift_no_y_ant,"seal_current":seal_current,"seal_pull":seal_pull,"seal_cap_mm":seal_cap*1000,
		"withdraw_seal":withdraw_seal,"withdraw_follow_mm":withdraw_follow*1000,"bob_cap_mm":bob_cap*1000,
		"piece_radius_target_mm":PIECE_RADIUS*1000,"piece_len_target_mm":PIECE_LEN*1000,
		"shaft_albedo":"(0.23,0.13,0.10)","glans_albedo":"(0.36,0.20,0.17)",
		"mouth_bones":str(mouth_bones(skin)),
		"anchor_minus_mouth_face_mm":str(Vector3((anchor-mouth_bones(skin)).dot(side),(anchor-mouth_bones(skin)).dot(head_up),(anchor-mouth_bones(skin)).dot(facing))*1000)}))

func _run() -> void:
	Engine.max_physics_steps_per_frame = 32
	vp = SubViewport.new(); vp.size = Vector2i(720,720)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var args := OS.get_cmdline_user_args()
	var mode := "matrix"
	var variant := "S8_colo_solver"
	for arg in args:
		if arg.begins_with("--mode="): mode = arg.trim_prefix("--mode=")
		if arg.begins_with("--variant="): variant = arg.trim_prefix("--variant=")
		if arg.begins_with("--cand="): set_candidate(arg.trim_prefix("--cand="))
		if arg == "--baked": baked = true
		if arg == "--nobend": bend_on = false
		if arg.begins_with("--coloy="): colo_y_factor = float(arg.trim_prefix("--coloy="))
		if arg.begins_with("--prefix="): shot_prefix = arg.trim_prefix("--prefix=")
		if arg == "--probe13": probe13 = true
	print("[v7] mode=",mode," variant=",variant)

	if mode == "probe":
		stage = await make_stage()
		configure(stage, "X5_stiction2000")
		for step in 300:
			apply_wrench(stage)
			await physics_frame
		diag_measure("probe_assentado", stage)
		skin = stage.get("_skeleton"); skel = stage.get("_pose_skeleton")
		penis = stage.get("_penis"); pskel = stage.get("_penis_skeleton")
		var male: Skeleton3D = stage.get("_male_skeleton")
		print("[probe] piece_root_w=", stage.get("_piece_root_w"))
		for i in pskel.get_bone_count():
			print("[pbone] ", pskel.get_bone_name(i), " parent=", pskel.get_bone_parent(i), " pos=", bg(pskel, pskel.get_bone_name(i)))
		for bn in ["DEF-lip.T.L","DEF-lip.T.R","DEF-lip.B.L","DEF-lip.B.R","DEF-lip.T.L.001","DEF-lip.T.R.001","DEF-lip.B.L.001","DEF-lip.B.R.001","DEF-forehead.L","DEF-forehead.R","DEF-chin","DEF-spine.006","DEF-jaw_master","DEF-cheek.B.L","DEF-cheek.B.R"]:
			print("[bone] ", bn, " ", bg(skin,bn))
		print("[mouth_bones] ", mouth_bones(skin))
		var oa := oral_anchor(stage, skin, true)
		# centroides T/B/cantos separados
		for kind in ["lipt","lipb","lipw"]:
			var c := Vector3.ZERO; var w := 0.0; var n := 0
			for surf in oa["surfs"]:
				if not (surf["surface"] in [0,6,8]): continue
				var world: PackedVector3Array = surf["world"]
				for vi in world.size():
					var ww: float = surf[kind][vi]
					if kind == "lipw": ww = surf["lipw"][vi]-surf["lipt"][vi]-surf["lipb"][vi]
					if ww >= 0.5: c += world[vi]*ww; w += ww; n += 1
			if w > 0: print("[lipcent] ", kind, " n=", n, " c=", c/w)
		var hyb = stage.get("_hybrid"); var core = hyb.core
		for role in hyb._roles:
			var b: RigidBody3D = core.bodies[role]
			for ch in b.find_children("*","CollisionShape3D",true,false):
				var sh = ch.shape
				var desc: String = sh.get_class()
				if sh is CapsuleShape3D: desc += " r="+str(sh.radius)+" h="+str(sh.height)
				elif sh is BoxShape3D: desc += " size="+str(sh.size)
				elif sh is SphereShape3D: desc += " r="+str(sh.radius)
				print("[segshape] ", role, " ", desc, " pos=", b.global_position, " mass=", b.mass)
		for n in penis.find_children("*","MeshInstance3D",true,false):
			print("[pmesh] ",n.name," skin=",n.skin!=null)
			if n.skin:
				for bi in n.skin.get_bind_count(): print("[pbind] ",bi," ",n.skin.get_bind_name(bi))
		for n in penis.find_children("*","MeshInstance3D",true,false):
			var mi2 := n as MeshInstance3D
			for si in mi2.mesh.get_surface_count():
				var arr := mi2.mesh.surface_get_arrays(si)
				var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
				var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
				var sums := {}
				for k in bones.size():
					sums[bones[k]] = float(sums.get(bones[k],0.0)) + weights[k]
				print("[pweights] surf=",si," ",sums)
		for bn in ["DEF-thigh.R","DEF-shin.R","DEF-thigh.L","DEF-shin.L","DEF-spine","DEF-spine.001","DEF-foot.R"]:
			print("[malebone] ", bn, " ", bg(male,bn))
		quit(); return
	if mode == "matrix":
		for iv in ["S1_colo_pele_dele","S2_pele_ambos","S3_pele_wrench120","X2_stiction1400","X5_stiction2000"]:
			var st := await make_stage()
			configure(st, iv)
			for step in 300:
				apply_wrench(st)
				await physics_frame
			diag_measure(iv, st)
			var c: Camera3D = st.get_node("Camera3D")
			c.fov = 42.0
			c.position = Vector3(1.9,1.05,-1.9); c.look_at(Vector3(-0.1,0.35,0.0),Vector3.UP)
			await shot("diag_v7_"+iv)
			await drop_stage(st)
		print("[v7] matrix done")
		quit()
		return
	if mode == "rep":
		for rep in 3:
			var st := await make_stage()
			configure(st, variant)
			for step in 300:
				apply_wrench(st)
				await physics_frame
			diag_measure(variant+"_rep"+str(rep+1), st)
			await drop_stage(st)
		print("[v6] rep done")
		quit()
		return
	# ---- fases: hibrido continuo (fisica ligada o ciclo inteiro) ----
	stage = await make_stage()
	stage.set_process(false)
	apply_author(stage)
	configure(stage, variant)
	for step in 300:
		apply_wrench(stage)
		await physics_frame
	diag_measure(variant+"_assentado", stage)
	skin = stage.get("_skeleton"); skel = stage.get("_pose_skeleton")
	cam = stage.get_node("Camera3D")
	penis = stage.get("_penis"); pskel = stage.get("_penis_skeleton")
	var male: Skeleton3D = stage.get("_male_skeleton")
	male_pelvis = bg(male,"DEF-spine")
	piece_base_anchor = arranjo_piece_root if arranjo_piece_set else Vector3(stage.get("_piece_root_w")) + author_M
	# para o _process do palco (sample sobrescreve labios/bochecha na pele);
	# _physics_process (hibrido) continua -- ciclo continuo com contato.
	stage.set_process(false)
	var oa0 := oral_anchor(stage, skin, true)
	# ancora visual da boca: ossos labiais + facing (centroide da malha
	# labial assentado fica 93mm atras do facing -- peca passava ao lado)
	anchor_offset = Vector3.ZERO  # preenchido apos facing, abaixo
	var forehead := (bg(skin,"DEF-forehead.L")+bg(skin,"DEF-forehead.R"))*0.5
	var chin0 := bg(skin,"DEF-chin")
	head_up = (forehead-chin0).normalized()
	# quadro autorado da malha: side dos cantos labiais, facing = up x side
	# (sinal conferido contra spine.006->boca); centroide labial DESCARTADO:
	# patch de peso 71mm acima dos ossos, T/B a 2,7mm (sonda v7)
	var corner_l := (bg(skin,"DEF-lip.T.L.001")+bg(skin,"DEF-lip.B.L.001"))*0.5
	var corner_r := (bg(skin,"DEF-lip.T.R.001")+bg(skin,"DEF-lip.B.R.001"))*0.5
	side = (corner_r-corner_l).normalized()
	facing = head_up.cross(side).normalized()
	if facing.dot(mouth_bones(skin)-bg(skin,"DEF-spine.006")) < 0.0: facing = -facing
	side = facing.cross(head_up).normalized()
	head_up = side.cross(facing).normalized()
	# canal oral: posterior-superior no quadro da face (nao -facing puro)
	canal = compute_canal()
	# ancora visual: boca visual fica ~34mm head_up dos ossos labiais
	# (close v8 A: anel no osso lia 37mm abaixo da boca; centroide
	# surface8/lipw e patch 93mm atras, descartado como na v7)
	setup_lip_centroid(stage)
	update_face_frame()
	oa0["anchor"] = lip_centroid_now()
	print("[anchor-v11] lip_centroid=",oa0["anchor"]," mouth_bones=",mouth_bones(skin),
		" dist_mm=",oa0["anchor"].distance_to(mouth_bones(skin))*1000,
		" face_mm=",Vector3((oa0["anchor"]-mouth_bones(skin)).dot(side),(oa0["anchor"]-mouth_bones(skin)).dot(head_up),(oa0["anchor"]-mouth_bones(skin)).dot(facing))*1000)

	# ---- SOLVER v11 GEOMETRICO: raiz SOBRE A LINHA do canal.
	# Restricao: raiz = ancora - canal*134mm (contato s=-40, root_tip 174),
	# i.e. perpendicular raiz->linha = 0 E axial = -134mm (nao so distancia
	# <=174 como v10, que deixou canal x raiz a 34-41 graus). Projecao
	# iterativa (ponto na linha, estilo FABRIK): ela translada 35% rumo a
	# linha na referencia (cabeca baixa no colo, pose dict; 75% cap65
	# ejetava no snap, H2 descartada), ele 35% com y capado (subir o colo
	# ejetava ela: rodada H descartada), snap +
	# assentamento com contato colo medido a cada rodada. Centroide
	# skin.lips preservado (ancora = centroide -22mm head_up, como v10).
	skin = stage.get("_skeleton"); skel = stage.get("_pose_skeleton")
	for rnd in (10 if canal_up_k > 0.0 else 6):  # v13 canal desacoplado parte de perp ~153mm
		update_face_frame()
		var anch_s := anchor_now()
		var root_s := piece_base_anchor
		var rel_s := root_s - anch_s
		var axial_s := rel_s.dot(canal)
		var perp_vec := rel_s - canal*axial_s
		var perp_s := perp_vec.length()
		var desired_s := anch_s - canal*0.134
		var delta_s := desired_s - root_s
		var dir_s := (anch_s-root_s).normalized()
		var canal_err := rad_to_deg(acos(clampf(canal.dot(dir_s),-1,1)))
		var hyb_s = stage.get("_hybrid"); var core_s = hyb_s.core
		var chest_n := 0.0
		if core_s.bodies.has("chest"):
			var cb = core_s.bodies["chest"]
			if cb.grounded and cb.support_body and String(cb.support_body.name)=="ColoDele":
				chest_n = cb.impulse_y*120.0
		var rec := {"round":rnd,"root_anchor_mm":snappedf(root_s.distance_to(anch_s)*1000,0.1),
			"root_line_perp_mm":snappedf(perp_s*1000,0.1),
			"root_axial_mm":snappedf(axial_s*1000,0.1),
			"canal_dir_err_deg":snappedf(canal_err,0.1),
			"delta_mm":snappedf(delta_s.length()*1000,0.1),
			"anchor":str(anch_s),"root":str(root_s),"desired_root":str(desired_s),
			"canal":str(canal),"anchor_y_mm":snappedf(anch_s.y*1000,0.1),
			"chest_impulse_N":snappedf(chest_n,0.1)}
		solver_rounds.append(rec)
		print("[solver-v11] ", JSON.stringify(rec))
		if perp_s <= 0.003 and absf(axial_s+0.134) <= 0.005: break
		if cand_name.begins_with("V11P"): break  # pre-assentamento: so mede
		var male_only := cand_name == "V11HM" or cand_name.begins_with("V12") or cand_name.begins_with("V13") or cand_name.begins_with("V14") or cand_name.begins_with("V15") or cand_name.begins_with("V16") or cand_name.begins_with("V17") or cand_name.begins_with("V18") or cand_name.begins_with("V19")  # v12: ela nunca snap (ejetava)
		var male_move := (delta_s*(0.45 if male_only else 0.35)).limit_length(0.055 if male_only else 0.040)
		male_move.y = clampf(male_move.y, -solver_y_clamp, solver_y_clamp)
		var mm2: Node3D = stage.get("_male_model")
		mm2.position += male_move
		if colo_body != null and not male_only:
			colo_body.position += male_move; colo_applied += male_move
		piece_base_anchor += male_move; male_pelvis += male_move; author_M += male_move
		geo_male_total += male_move
		var her_move := Vector3.ZERO if male_only else (-delta_s*0.30).limit_length(0.025)
		var idx_sp := skel.find_bone("DEF-spine")
		var par_sp := skel.get_bone_parent(idx_sp)
		var pb_sp := Basis.IDENTITY
		if par_sp >= 0: pb_sp = (skel.global_transform*skel.get_bone_global_pose(par_sp)).basis.orthonormalized()
		skel.set_bone_pose_position(idx_sp, skel.get_bone_pose_position(idx_sp) + pb_sp.inverse()*her_move)
		skel.force_update_all_bone_transforms()
		geo_her_total += her_move
		if not male_only:
			var hyb2 = stage.get("_hybrid")
			hyb2.sync_skin(); hyb2.snap_to_reference()
		var creep_step := Vector3.ZERO
		if colo_body != null and male_only and not creep_stopped:
			creep_step = Vector3(male_move.x, male_move.y*colo_y_factor, male_move.z)/240.0
		for step in 240:
			if creep_step.length() > 0.0:
				colo_body.position += creep_step; colo_applied += creep_step
			apply_wrench(stage)
			await physics_frame
		if anchor_y_settled > 0.0 and anchor_now().y > anchor_y_settled + 0.080:
			creep_stopped = true
			print("[eject-guard] anchor_y subiu >80mm; creep parado anchor_y=",anchor_now().y)
		diag_measure("solver_round"+str(rnd), stage)
	if colo_rebirth and colo_body != null:
		# v14: colo renasce no y do colo visual dele pos-solver. Mismatch y
		# acumulado (geo+drift-colo_applied) desce em creep lento 360 passos
		# (nao e coloy durante o solver: sem realimentacao de convergencia),
		# depois mini-solver male_only re-converge perp/axial com creep xz.
		var mm_y := (geo_male_total + drift_comp_total - colo_applied).y * colo_rebirth_frac  # v17 desacoplado
		print("[colo-rebirth-v14] mismatch_y_mm=",mm_y*1000," anchor_y_antes=",anchor_now().y*1000)
		for step in 360:
			colo_body.position.y += mm_y/360.0; colo_applied.y += mm_y/360.0
			apply_wrench(stage)
			await physics_frame
		colo_rebirth_applied = Vector3(0,mm_y,0)
		diag_measure("colo_rebirth_assentado", stage)
		print("[colo-rebirth-v14] anchor_y_depois=",anchor_now().y*1000)
		for rnd2 in 4:
			update_face_frame()
			var anch2 := anchor_now()
			var delta2 := (anch2 - canal*0.134) - piece_base_anchor
			var perp2 := (delta2 - canal*delta2.dot(canal)).length()
			print("[mini-solver-v14] round=",rnd2," perp_mm=",perp2*1000,
				" axial_err_mm=",delta2.dot(canal)*1000," anchor_y_mm=",anch2.y*1000)
			if perp2 <= 0.003 and absf(delta2.dot(canal)) <= 0.005: break
			var mv2 := (delta2*0.45).limit_length(0.055)
			mv2.y = clampf(mv2.y, -solver_y_clamp, solver_y_clamp)
			var mm3: Node3D = stage.get("_male_model")
			mm3.position += mv2
			piece_base_anchor += mv2; male_pelvis += mv2; author_M += mv2
			geo_male_total += mv2
			var creep2 := Vector3(mv2.x, 0, mv2.z)/240.0
			for step in 240:
				colo_body.position += creep2; colo_applied += creep2
				apply_wrench(stage)
				await physics_frame
			diag_measure("mini_solver_round"+str(rnd2), stage)
	update_face_frame()
	oa0["anchor"] = lip_centroid_now()
	print("[solver-v11-final] anchor_centroid=",oa0["anchor"]," anchor_now=",anchor_now(),
		" root=",piece_base_anchor,
		" root_anchor_mm=",piece_base_anchor.distance_to(anchor_now())*1000,
		" root_line_perp_mm=",((piece_base_anchor-anchor_now())-canal*(piece_base_anchor-anchor_now()).dot(canal)).length()*1000,
		" canal=",canal," facing=",facing," head_up=",head_up,
		" geo_male_total_mm=",geo_male_total*1000," geo_her_total_mm=",geo_her_total*1000,
		" author_M=",author_M)
	# bake her apos solver geometrico (dict v11: translacao DEF-spine final)
	for bn in ["DEF-spine","DEF-spine.001","DEF-spine.002","DEF-spine.003","DEF-spine.006"]:
		var i2 := skel.find_bone(bn)
		print("[bake-her-v11] ",bn," pos=",skel.get_bone_pose_position(i2)," rot=",skel.get_bone_pose_rotation(i2))
	anchor_settled = oa0["anchor"]
	anchor_y_settled = anchor_now().y
	lean_vec = (piece_base_anchor + canal*0.10 - anchor_settled).limit_length(0.13)
	axis = canal
	tip_target = anchor_settled - canal*0.04
	print("[lipbones] T=",bg(skin,"DEF-lip.T.L")," B=",bg(skin,"DEF-lip.B.L"),
		" cornerL=",corner_l," cornerR=",corner_r," mouth_w_mm=",corner_l.distance_to(corner_r)*1000)
	print("[canal] canal=",canal," facing=",facing," head_up=",head_up," side=",side,
		" lean_vec=",lean_vec," lean_mm=",lean_vec.length()*1000)
	print("[quadro] anchor=",oa0["anchor"]," facing=",facing," head_up=",head_up," side=",side,
		" axis_base_ponta=",axis," piece_base_anchor=",piece_base_anchor,
		" male_pelvis=",male_pelvis,
		" base_anchor_mouth_mm=",piece_base_anchor.distance_to(oa0["anchor"])*1000)
	build_ring(stage)
	var head_mi2 := head_mi(stage)
	if head_mi2 != null and head_mi2.mesh.get_surface_count() > 8:
		var lip_mat := StandardMaterial3D.new()
		lip_mat.albedo_color = Color(0.62,0.30,0.34); lip_mat.roughness = 0.42
		head_mi2.set_surface_override_material(8, lip_mat)
		print("[lips-material] surface8 skin.lips -> rosa autorado")
	var penis_global := penis.global_transform
	penis.get_parent().remove_child(penis)
	stage.add_child(penis)
	penis.global_transform = penis_global
	for i in 4: await process_frame
	var model2: Node = stage.get("_model")
	for n in model2.find_children("*","MeshInstance3D",true,false):
		var nm := String(n.name)
		print("[mesh] ",nm," visible=",n.visible)
		if nm.begins_with("hair_front"):
			var cen := Vector3.ZERO; var cnt := 0
			for surf in skinned(n, skin):
				for p in surf["world"]: cen += p; cnt += 1
			if cnt > 0: cen /= cnt
			var lat: float = (cen - oa0["anchor"]).dot(side)
			hair_nodes.append({"node":n,"base_pos":n.position,
				"outward":side*(1.0 if lat >= 0 else -1.0)})
	# peca: escala medida (comprimento 190mm, raio haste ~19mm) + eixo acoplado
	var pm1 := piece_mesh()
	print("[piece-antes] axis=",pm1["axis"]," len_mm=",pm1["len_mm"],
		" shaft_rmax_mm=",pm1["shaft_rmax_mm"]," base=",pm1["base"]," tip=",pm1["tip"])
	var side_mesh := Vector3.UP.cross(Vector3(pm1["axis"])).normalized()
	if side_mesh.length() < 0.1: side_mesh = Vector3.RIGHT
	var up_mesh := Vector3(pm1["axis"]).cross(side_mesh).normalized()
	var side_des := Vector3.UP.cross(axis).normalized()
	var up_des := axis.cross(side_des).normalized()
	var perp_scale := PIECE_RADIUS*1000.0/float(pm1["shaft_rmax_mm"])
	var len_scale := PIECE_LEN*1000.0/float(pm1["len_mm"])
	var aniso := Basis(side_des*perp_scale, axis*len_scale, up_des*perp_scale) * Basis(side_mesh, Vector3(pm1["axis"]), up_mesh).inverse()
	penis.global_transform = Transform3D(aniso*penis.global_transform.basis, penis.global_position)
	var pm_al := piece_mesh()
	var q_al := Quaternion(Vector3(pm_al["axis"]).normalized(), canal.normalized())
	var root_al := bg(pskel,"DEF-Bone")
	penis.global_transform = Transform3D(Basis(q_al)*penis.global_transform.basis,
		root_al + q_al*(penis.global_position-root_al))
	print("[piece-align] axis=",pm_al["axis"]," canal=",canal)
	piece_base_basis = penis.global_transform.basis
	for bn in ["DEF-Bone","DEF-Bone.002","DEF-Bone.001"]:
		piece_bone_rots[bn] = pskel.get_bone_pose_rotation(pskel.find_bone(bn))
	var pm_pre := piece_mesh()
	piece_root_tip_len = Vector3(pm_pre["tip"]).distance_to(bg(pskel,"DEF-Bone"))
	print("[root_tip_len] mm=",piece_root_tip_len*1000)
	tip_ext = clampf((Vector3(pm_pre["tip"])-bg(pskel,"DEF-Bone.001")).dot(canal),0.02,0.09)
	print("[tip_ext-pre] mm=",tip_ext*1000," tip=",pm_pre["tip"]," tip_bone=",bg(pskel,"DEF-Bone.001"))
	place_piece_coupled()
	for i in 4: await process_frame
	var pm2 := piece_mesh()
	print("[piece-depois] axis=",pm2["axis"]," axis_des=",axis,
		" len_mm=",pm2["len_mm"]," shaft_rmax_mm=",pm2["shaft_rmax_mm"],
		" base=",pm2["base"]," tip=",pm2["tip"],
		" base_anchor_dist_mm=",Vector3(pm2["base"]).distance_to(piece_base_anchor)*1000)
	compute_centerline_corr()
	build_bridge(stage)
	tip_offset = Vector3(pm2["tip"]) - (bg(pskel,"DEF-Bone") + canal*piece_root_tip_len)
	canal_setup = canal
	tip_local = penis.global_transform.basis.inverse() * (Vector3(pm2["tip"]) - bg(pskel,"DEF-Bone"))
	print("[tip-local] ",tip_local)
	print("[tip-offset] mm=",tip_offset*1000)
	s_neutral = -(Vector3(pm2["tip"]) - oa0["anchor"]).dot(canal)
	print("[s-neutral] s_mm=",s_neutral*1000)
	# material: haste escura dele (decisao vigente), glande levemente mais clara
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.23,0.13,0.10); dark.roughness = 0.38
	var dark_glans := StandardMaterial3D.new()
	dark_glans.albedo_color = Color(0.36,0.20,0.17); dark_glans.roughness = 0.32
	for n in penis.find_children("*","MeshInstance3D",true,false):
		for si in n.mesh.get_surface_count():
			n.set_surface_override_material(si, dark_glans if si>0 else dark)
	for bname in ["DEF-jaw_master","DEF-lip.T.L","DEF-lip.T.R","DEF-lip.T.L.001","DEF-lip.T.R.001",
			"DEF-lip.B.L","DEF-lip.B.R","DEF-lip.B.L.001","DEF-lip.B.R.001",
			"DEF-cheek.B.L","DEF-cheek.B.R","DEF-cheek.B.L.001","DEF-cheek.B.R.001"]:
		var idx := skin.find_bone(bname)
		base_local[bname] = {"rot":skin.get_bone_pose_rotation(idx),
			"pos":skin.get_bone_pose_position(idx),"scale":skin.get_bone_pose_scale(idx)}
	for bname in ["DEF-spine.001","DEF-spine.002","DEF-spine.003","DEF-spine.006"]:
		ref_base_local[bname] = skel.get_bone_pose_position(skel.find_bone(bname))
	for bname in ["DEF-lip.T.L","DEF-lip.T.R","DEF-lip.T.L.001","DEF-lip.T.R.001",
			"DEF-lip.B.L","DEF-lip.B.R","DEF-lip.B.L.001","DEF-lip.B.R.001"]:
		lip_base_world[bname] = bg(skin,bname)
	lip_anchor_base = anchor_now()
	var gap0 := mouth_bones(skin).distance_to(bg(skin,"DEF-chin"))
	jaw_sign = 1.0; apply_jaw(10.0)
	for i in 3: await process_frame
	var gap_plus := mouth_bones(skin).distance_to(bg(skin,"DEF-chin"))
	if gap_plus < gap0: jaw_sign = -1.0
	print("[jaw-calib] gap0_mm=",gap0*1000," gap+10_mm=",gap_plus*1000," sign=",jaw_sign)
	jaw_deg = 0.0; seal_k = 0.0; apply_suction(0.0)
	for i in 4: await process_frame
	spine006_base_world = bg(skin,"DEF-spine.006")
	var mi := head_mi(stage)
	for surf in skinned(mi, skin):
		if surf["surface"] == 0: face_base_verts = surf["world"]
	build_lip_morph(stage)
	build_ground(stage)
	var phases := [
		["1_antecipacao",0.040,0.0,0.30],
		["2_contato",-0.040,0.0,0.18],
		["3_retirada_succao",0.015,0.0,-0.22],
		["4_bloqueio",-0.040,0.045,0.25],
		["5_limite",-0.14,0.0,0.30],
	]
	if probe13: phases = [["2_contato",-0.040,0.0,0.18]]
	# pre-roll continuo: aproxima de s=160 ate a antecipacao com fisica ligada
	for step in 60:
		var s_pre := lerpf(0.08,0.040,step/59.0)
		control(s_pre,0.0,0.30,1.0/60.0); place_piece_coupled(); apply_wrench(stage)
		await physics_frame
	for ph in phases:
		var s_eff: float = ph[1]
		for step in 90:  # 0,75s a 120Hz por fase, hibrido continuo
			s_eff = control(ph[1],ph[2],ph[3],1.0/60.0)
			place_piece_coupled(); apply_wrench(stage)
			await physics_frame
			if step >= 60:  # v19 media colo ultimos 30 passos da fase
				var hyb_h = stage.get("_hybrid"); var core_h = hyb_h.core
				for role_h in hyb_h._roles:
					var b_h = core_h.bodies[role_h]
					if b_h.grounded and b_h.support_body and String(b_h.support_body.name) == "ColoDele":
						if not colo_hist.has(role_h): colo_hist[role_h] = []
						colo_hist[role_h].append(b_h.impulse_y*120.0)
		measure_phase("depois_"+ph[0],s_eff,ph[2],stage)
		colo_hist.clear()
		if not proj_diag:
			control(s_eff, ph[2], ph[3], 1.0/240.0); place_piece_coupled()  # v17 resync
		if ph[0] in ["1_antecipacao","2_contato"]: slit_diag(ph[0], stage)
		if proj_diag and ph[0] in ["2_contato","3_retirada_succao"]: proj_diag_fn(ph[0], stage)
		set_wide_staging(true)
		cam.fov = 42.0
		cam.position = Vector3(1.75,1.0,-1.75); cam.look_at(Vector3(0.0,0.38,-0.25),Vector3.UP)
		await shot("depois_wide_"+ph[0])
		cam_wide3()
		await shot("depois_wide3_"+ph[0])
		# v12 wide2: lado do side dela, haste nao ocluida pelo cabelo/tronco
		update_face_frame()
		var anch_w := anchor_now()
		cam.fov = 42.0
		cam.position = anch_w + side*1.55 + Vector3.UP*0.55 - facing*0.35
		cam.look_at((anch_w+piece_base_anchor)*0.5, Vector3.UP)
		await shot("depois_wide2_"+ph[0])
		set_wide_staging(false)
		cam_close2(anchor_now())
		await shot("depois_close2_"+ph[0])
		cam_frontal2(anchor_now())
		await shot("depois_frontal2_"+ph[0])
		# v14: widefront (face camera) + v30roll (up=canal) em todas as fases
		set_wide_staging(true)
		update_face_frame()
		var anch_f := anchor_now()
		var fh_f := Vector3(facing.x,0,facing.z).normalized()
		cam.fov = 42.0
		cam.position = anch_f + fh_f*1.55 + Vector3.UP*0.35
		cam.look_at(anch_f + Vector3(0,-0.12,0), Vector3.UP)
		await shot("depois_widefront_"+ph[0])
		set_wide_staging(false)
		cam_v30roll(anch_f)
		await shot("depois_v30roll_"+ph[0])
		if ph[0] in ["2_contato","3_retirada_succao"] and ring != null:
			# DIAG separado (nao normativo): anel oculto p/ julgar selo da malha
			ring.visible = false
			cam_close2(anchor_now()); await shot("diag_ringoff_close2_"+ph[0])
			cam_v30roll(anchor_now()); await shot("diag_ringoff_v30roll_"+ph[0])
			ring.visible = true
		if ph[0] == "2_contato":
			update_face_frame()
			var anch2 := anchor_now()
			# v15: frontal/3-4/v30like antigos removidos (branco); close2/frontal2 no loop
			# v13: camera frontal ao facing (face camera) + roll alinhado ao canal
			var fh := Vector3(facing.x,0,facing.z).normalized()
			cam.fov = 42.0
			cam.position = anch2 + fh*1.55 + Vector3.UP*0.35
			cam.look_at(anch2 + Vector3(0,-0.12,0), Vector3.UP)
			await shot("depois_widefront_2_contato")
			cam_v30roll(anch2)  # v19 camera corrigida
			await shot("depois_v30roll_2_contato")
			print("[quadro-v13] facing=",facing," head_up=",head_up," canal=",canal,
				" canal_face=",canal_face," canal_vert_deg=",rad_to_deg(acos(clampf(canal.y,-1,1))),
				" facing_y=",facing.y," head_up_y=",head_up.y,
				" face_to_v30roll_cam_deg=",rad_to_deg(acos(clampf(facing.dot((cam.position-anch2).normalized()),-1,1))))
	print("[v19] fases done cand=",cand_name," stab_linear=",stab_linear," stab_tau=",stab_tau," anchor_canal_off_mm=",anchor_canal_off*1000," colo_rebirth=",colo_rebirth)
	quit()
