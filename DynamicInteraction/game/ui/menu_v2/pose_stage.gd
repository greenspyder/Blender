extends "res://ui/menu_v2/pose_stage_camera.gd"

var _boca_lips_pack := {} ## cache skin.lips da boca.fonte (selo segue a fonte)
var _slit_mi: MeshInstance3D = null
var _slit_surf := -1
var _slit_ids: Array = []
var _blow_fr: Dictionary = {}
var _blow_rads: Array = []
var _blow_cl_cache: Array = [] ## centerline do drive (perf S25: nao recalcular por superficie)
var _blow_flush_info := {} ## update de regiao in-place por MI (perf S25)
var _bind_bone_idx := {} ## bind->osso cacheado por MI (perf S25)
var _blow_contact_pass := false
var _mouth_init_live := false

## Blow: pulso na nuca, lados de tras. Offsets no DEF-spine.006 dela,
## o ponto da pele mais perto de cada mao em t=0, 40 mm para fora.
## Antes: mao L a 142 mm da pele, R a 376 mm. A malha do braco
## ficou a 46 mm (t=0), sem cruzar. O giro cheio do dedo entrava
## na cabeca; fica um passo de 0,45 a partir da rotacao autorada.
## Nuca: alvo no lado oposto a camera, ~0,20 m do osso da cabeca.
## Se o pulso fica a mais de 80 mm, volta o alvo antigo (lado da camera,
## alcance medido). Nao acumula: a pose do braco e salva e restaurada.
func _seat_blow_hands() -> void:
	if _skeleton == null or _male_skeleton == null:
		return
	var hi := _skeleton.find_bone("DEF-spine.006")
	if hi < 0:
		return
	var head_g := _skeleton.global_transform * _skeleton.get_bone_global_pose(hi)
	if _pose_id == "blow_grossa" and OS.get_environment("MALE_HAND_V142") != "0":
		# migra-v142: IK analitico (mesmo do grip dela) — CCD
		# antigo errava o alvo ~480 mm e a mao flutuava. L alcanca o
		# lado da cabeca dela (466 mm do ombro dele, braco 483);
		# R desce ao lado do proprio corpo, fora do rosto.
		for side in ["L", "R"]:
			var sh_w := _bone_world(_male_skeleton, "DEF-upper_arm." + side)
			var el_w := _bone_world(_male_skeleton, "DEF-forearm." + side)
			var wr_w := _bone_world(_male_skeleton, "DEF-hand." + side)
			if sh_w == Vector3.ZERO or wr_w == Vector3.ZERO:
				continue
			var target: Vector3
			var pole: Vector3
			var aim_at: Vector3
			if side == "L":
				var lo := Vector3(float(OS.get_environment("MALE_L_DX")) if OS.get_environment("MALE_L_DX") != "" else 0.11, float(OS.get_environment("MALE_L_DY")) if OS.get_environment("MALE_L_DY") != "" else 0.07, float(OS.get_environment("MALE_L_DZ")) if OS.get_environment("MALE_L_DZ") != "" else -0.12)
				target = head_g.origin + lo
				pole = Vector3(0.8, -1.0, 0.3)
				aim_at = head_g.origin + Vector3(float(OS.get_environment("MALE_L_AIM_DX")) if OS.get_environment("MALE_L_AIM_DX") != "" else 0.05, float(OS.get_environment("MALE_L_AIM_DY")) if OS.get_environment("MALE_L_AIM_DY") != "" else 0.10, float(OS.get_environment("MALE_L_AIM_DZ")) if OS.get_environment("MALE_L_AIM_DZ") != "" else 0.02)
			else:
				var ro := Vector3(float(OS.get_environment("MALE_R_DX")) if OS.get_environment("MALE_R_DX") != "" else -0.12, float(OS.get_environment("MALE_R_DY")) if OS.get_environment("MALE_R_DY") != "" else -0.45, float(OS.get_environment("MALE_R_DZ")) if OS.get_environment("MALE_R_DZ") != "" else -0.25) # migra-v155 mao R dele atras/abaixo do corpo: fragmento marrom pendurado some do perfil media/funda/retirada e da borda esquerda de frente, peitos H16 legiveis frente/perfil quadro inteiro (DY-0,55 fragmento maior de frente, DX0,3 fragmento volta, grip dose wdx/curl/hand placas/linhas piores); gate MALE_R_DX=0.12 MALE_R_DY=-0.40 MALE_R_DZ=0.18 volta a base 7c2a154
				target = sh_w + ro
				pole = Vector3(-0.4, -0.2, 1.0)
				aim_at = target + Vector3(0.0, -0.15, 0.0)
			var len_a := sh_w.distance_to(el_w)
			var len_b := el_w.distance_to(wr_w)
			var to_tgt := target - sh_w
			var dist := clampf(to_tgt.length(), 0.05, (len_a + len_b) * 0.999)
			var axis_w := to_tgt.normalized()
			var proj := (len_a * len_a - len_b * len_b + dist * dist) / (2.0 * dist)
			var height := sqrt(maxf(0.0, len_a * len_a - proj * proj))
			var pole_off := (pole - axis_w * pole.dot(axis_w)).normalized()
			var elbow_pos := sh_w + axis_w * proj + pole_off * height
			_aim_bone_once(_male_skeleton, "DEF-upper_arm." + side, "DEF-forearm." + side, elbow_pos, 0.9999, 3.0)
			_male_skeleton.force_update_all_bone_transforms()
			_aim_bone_once(_male_skeleton, "DEF-forearm." + side, "DEF-hand." + side, target, 0.9999, 3.0)
			_male_skeleton.force_update_all_bone_transforms()
			_aim_bone_once(_male_skeleton, "DEF-hand." + side, "DEF-f_middle.01." + side, aim_at, 0.9, 2.0)
			_male_skeleton.force_update_all_bone_transforms()
			if has_meta("seal_log"):
				print("[mao142] ", side, " pulso=", _bone_world(_male_skeleton, "DEF-hand." + side), " alvo=", target, " err_mm=", snapped(_bone_world(_male_skeleton, "DEF-hand." + side).distance_to(target) * 1000.0, 1.0))
		return
	var old := {
		"L": Vector3(-0.101, 0.186, 0.113),
		"R": Vector3(0.091, 0.171, 0.130),
	}
	var nuca := {}
	if _camera != null:
		var cam_l: Vector3 = head_g.affine_inverse() * _camera.global_position
		var away: Vector3 = -cam_l
		away.y *= 0.25
		if away.length() < 0.02:
			away = Vector3(0.0, 0.0, -1.0)
		away = away.normalized()
		var side_l := Vector3(-away.z, 0.0, away.x)
		if side_l.length() < 0.1:
			side_l = Vector3(1.0, 0.0, 0.0)
		side_l = side_l.normalized()
		nuca["L"] = away * 0.155 + side_l * 0.09 + Vector3(0.0, -0.02, 0.0)
		nuca["R"] = away * 0.155 - side_l * 0.09 + Vector3(0.0, -0.02, 0.0)
	# blow_grossa: mao do lado da camera sai do rosto (desce p/ a
	# propria coxa dele); a de tras mira a nuca mais perto. Na blow
	# herdada as duas tentam a nuca e a da camera cai no alvo antigo
	# cobrindo a boca (medido 45-58 mm da pele, sem tocar).
	var cam_side := ""
	if _pose_id == "blow_grossa" and _camera != null:
		var to_cam := (_camera.global_position - head_g.origin).normalized()
		var dot_l := ((head_g * (old["L"] as Vector3)) - head_g.origin).dot(to_cam)
		var dot_r := ((head_g * (old["R"] as Vector3)) - head_g.origin).dot(to_cam)
		cam_side = "L" if dot_l >= dot_r else "R"
	for side in ["L", "R"]:
		var use_nuca := nuca.has(side)
		var target: Vector3 = head_g * (nuca[side] as Vector3) if use_nuca else head_g * (old[side] as Vector3)
		if _pose_id == "blow_grossa" and side == cam_side:
			var thigh_w := _bone_world(_male_skeleton, "DEF-thigh." + side)
			if thigh_w != Vector3.ZERO:
				# Mao da camera desce da coxa dele: o osso da coxa fica
				# ao lado da cabeca dela na funda e a mao lia garra
				# marrom flutuando atras da cabeca (folha 69fcb0b);
				# alvo 0,60 abaixo sai do quadro do rosto.
				target = thigh_w + Vector3(0.0, -0.60, 0.06)
				use_nuca = false
				for _pass_t in 2:
					_ik_hand(side, target)
				var hs_t: String = "." + side
				var hand_t := _male_skeleton.find_bone("DEF-hand" + hs_t)
				if hand_t >= 0 and _male_hand_rot.has(hs_t):
					_male_skeleton.set_bone_pose_rotation(hand_t, _male_hand_rot[hs_t])
				var finger_t: String = "DEF-f_middle.01." + side
				if _male_skeleton.find_bone(finger_t) >= 0:
					_aim_bone("DEF-hand." + side, finger_t, target + Vector3(0.0, -0.15, 0.0), float(OS.get_environment("HAND_AIM")) if OS.get_environment("HAND_AIM") != "" else 0.35)
				if has_meta("seal_log"):
					var wrist_t := _bone_world(_male_skeleton, "DEF-hand." + side)
					print("[seal] mao %s coxa pulso=%s alvo=%s err=%.0fmm" % [side, str(wrist_t), str(target), wrist_t.distance_to(target) * 1000.0])
				continue
		if use_nuca:
			var saved := _arm_rot_save(side)
			for _pass in 2:
				_ik_hand(side, target)
			var err := _bone_world(_male_skeleton, "DEF-hand." + side).distance_to(target)
			if err > (0.16 if _pose_id == "blow_grossa" else 0.12):
				_arm_rot_restore(saved)
				use_nuca = false
				if _pose_id == "blow_grossa":
					# Nuca inalcancavel p/ o IK: alvo antigo lia garra
					# flutuando ao lado da cabeca (pulso a 105 mm do alvo).
					# Desce p/ a propria coxa, fora do rosto dela.
					var thigh_w2 := _bone_world(_male_skeleton, "DEF-thigh." + side)
					target = thigh_w2 + Vector3(0.0, -0.60, 0.06) if thigh_w2 != Vector3.ZERO else head_g * (old[side] as Vector3)
				else:
					target = head_g * (old[side] as Vector3)
				for _pass2 in 2:
					_ik_hand(side, target)
		else:
			for _pass3 in 2:
				_ik_hand(side, target)
		var hs: String = "." + side
		var hand_i := _male_skeleton.find_bone("DEF-hand" + hs)
		if hand_i >= 0 and _male_hand_rot.has(hs):
			_male_skeleton.set_bone_pose_rotation(hand_i, _male_hand_rot[hs])
		var finger: String = "DEF-f_middle.01." + side
		# noite3: mao na coxa dele mirando a cabeca dela lia garra
		# flutuando na funda; dedos acompanham a coxa (baixo), giro leve.
		var aim_at: Vector3 = target if use_nuca else target + Vector3(0.0, -0.15, 0.0)
		if _male_skeleton.find_bone(finger) >= 0:
			_aim_bone("DEF-hand." + side, finger, aim_at, 0.70 if use_nuca else float(OS.get_environment("HAND_AIM")) if OS.get_environment("HAND_AIM") != "" else 0.35)
		if has_meta("seal_log"):
			var wrist := _bone_world(_male_skeleton, "DEF-hand." + side)
			var cam_dot := 0.0
			if _camera != null:
				var to_cam := (_camera.global_position - head_g.origin).normalized()
				cam_dot = (wrist - head_g.origin).dot(to_cam)
			print("[mao] ", side, " nuca ", use_nuca, " pulso_alvo_mm ", snapped(wrist.distance_to(target) * 1000.0, 1.0), " para_cam_mm ", snapped(cam_dot * 1000.0, 1.0))


## migra-v39: maos DELA segurando a peca no blow_grossa (conferido
## HyperDeep: mao guia/segura a base, nao flutua). Bracos dela
## pendiam ao lado do corpo e a haste externa lia tubo flutuando.
## IK analitico dois ossos (mesmo padrao opening) mirando o punho
## sob a haste externa, palma embaixo, dedos enrolando por cima;
## centro do agarre segue a haste no ciclo (contato runtime, nao
## forma congelada). BLOW_GRIP_V39=0 reproduz 1e24f05.
func _seat_blow_grip_hands() -> void:
	if _pose_id != "blow_grossa" or _skeleton == null or _piece_axis.length() < 0.5:
		return
	var dose := float(OS.get_environment("BLOW_GRIP_V39")) if OS.get_environment("BLOW_GRIP_V39") != "" else 1.0
	# migra-v43 (HyperDeep observado): as duas maos seguram o ciclo
	# todo, descem segurando na retirada, nunca soltam. Gate antigo
	# (dose cai na retirada) so com BLOW_GRIP_DEPTH_GATE=1 (reproduz
	# a base 205ae7d junto de SIDES=L/FOLLOW=0.6/FINGER_SCALE=0.65).
	if OS.get_environment("BLOW_GRIP_DEPTH_GATE") == "1":
		dose *= smoothstep(0.025, 0.075, float(_canal_state.get("depth", 0.110)))
	if dose <= 0.0:
		return
	var sides_env := OS.get_environment("BLOW_GRIP_SIDES")
	var sides: Array = ["L", "R"] if sides_env == "" else sides_env.split(",") # migra-v43: R a 70 mm escalonada sob a L (138 cruzava/sumia, folha v39/v43)
	var axis: Vector3 = _piece_axis.normalized()
	var lips := _blow_lips_snapshot()
	if lips.size() < 8:
		return
	var seal_c: Vector3 = _vmean(lips) + Vector3.UP * _aim_center_dy()
	var side_v := axis.cross(Vector3.UP)
	if side_v.length() < 0.2:
		side_v = axis.cross(Vector3.RIGHT)
	var upv: Vector3 = side_v.normalized().cross(axis).normalized()
	var curl_dose := float(OS.get_environment("BLOW_GRIP_CURL")) if OS.get_environment("BLOW_GRIP_CURL") != "" else 2.4 # migra-v157 curl2,4+dedo0,4: placa/concha das maos menor quadro inteiro, dois bicos H16 legiveis frente media/funda/retirada e monte perfil, circulo exposto (hand65/finger45/twist-1,2 placa maior, curl2,6/2,2 e adduct/wrap/roll menores); gate BLOW_GRIP_CURL=3.0 BLOW_GRIP_FINGER_SCALE=0.28 volta a base db645c0 # migra-v151 curl fechado: placa X das maos some quadro inteiro, circulo exposto zoom, dois bicos H16 legiveis frente/perfil; gate BLOW_GRIP_CURL=2.2 BLOW_GRIP_DIST_L=150 BLOW_GRIP_DIST_R=120 BLOW_GRIP_BELOW_MM=70 volta a base ec5d0b4 # migra-v150 dedo curto/grosso enrolando, linhas finas menores zoom; gate acima # migra-v146 curl forte enrola dedos na haste, bigode fino some zoom media/funda; BLOW_GRIP_CURL=1.25 BLOW_GRIP_FINGER_XZ=0.95 volta
	for side in sides:
		var dist_mm := float(OS.get_environment("BLOW_GRIP_DIST_" + side)) if OS.get_environment("BLOW_GRIP_DIST_" + side) != "" else (70.0 if side == "R" else 90.0) # migra-v152 grip no toco externo visivel (170/140 segurava ar abaixo do toco, prece sobre peitos H16; sonda nogrip peitos redondos): maos junto a boca/toco, antebracos diagonais fora dos peitos, dois bicos redondos legiveis frente media/funda/retirada, monte perfil, circulo exposto zoom; gate BLOW_GRIP_DIST_L=170 BLOW_GRIP_DIST_R=140 BLOW_GRIP_BELOW_MM=85 BLOW_GRIP_OUT_MM=64 BLOW_GRIP_ROLL=-0.7 volta a base 3bbdfd8 # migra-v151 grip mais baixo com curl fechado, maos abaixo do queixo sem tocar o circulo; gate acima # migra-v150 grip mais baixo na haste: circulo inteiro exposto, maos abaixo do queixo, dois bicos H16 legiveis quadro inteiro frente/perfil (dist165 maos soltas/aranha perfil, dist140 menor); gate V150_GRIP_SIDE=0 BLOW_GRIP_DIST_L=115 BLOW_GRIP_DIST_R=90 BLOW_GRIP_BELOW_MM=55 BLOW_GRIP_FINGER_SCALE=0.4 BLOW_GRIP_FINGER_XZ=1.15 BLOW_GRIP_CURL=1.8 BLOW_GRIP_HAND_SCALE=0.7 volta a base 71ba057 # migra-v143 maos mais baixas na haste fora do circulo, dois bicos H16 legiveis quadro inteiro; BLOW_GRIP_DIST_L=95 BLOW_GRIP_DIST_R=70 BLOW_GRIP_OUT_MM=48 volta # migra-v111: maos junto a boca legiveis perfil/rosto sem invadir peito (dist45/25+hand0,65 mao no peito, cut150 rabo-de-peixe, aim2832 menor); BLOW_GRIP_DIST_L=70 BLOW_GRIP_DIST_R=45 BLOW_GRIP_HAND_SCALE=0.5 V64_R=0.88 V64_LEN=0.30 V110_SLV_SIDE=-0.08 V110_SLV_UP=-0.07 volta # migra-v51: maos sobem pra junto da boca (HyperDeep) e as linhas de dedo somem do peito na media/funda; BLOW_GRIP_DIST_L=100 BLOW_GRIP_DIST_R=70 volta
		var follow := float(OS.get_environment("BLOW_GRIP_FOLLOW")) if OS.get_environment("BLOW_GRIP_FOLLOW") != "" else 0.15
		dist_mm += clampf(0.110 - float(_canal_state.get("depth", 0.110)), 0.0, 0.090) * 1000.0 * follow
		var grip_c := seal_c - axis * (dist_mm / 1000.0)
		var sh_w := _bone_world(_skeleton, "DEF-upper_arm." + side)
		var el_w := _bone_world(_skeleton, "DEF-forearm." + side)
		var wr_w := _bone_world(_skeleton, "DEF-hand." + side)
		if sh_w == Vector3.ZERO or wr_w == Vector3.ZERO:
			continue
		var sx := 1.0 if sh_w.x >= grip_c.x else -1.0
		var below_mm := float(OS.get_environment("BLOW_GRIP_BELOW_MM")) if OS.get_environment("BLOW_GRIP_BELOW_MM") != "" else 25.0 # migra-v159 punho mais alto sob o queixo + fwd-70 + dedo XZ0,9/escala0,55 + roll0,35: maos em concha fechadas flanqueando a boca, dedos enrolados sem linhas, dois bicos H16 legiveis frente media/funda/retirada e monte perfil, circulo exposto (tw04/tw11/h60/wdx35/csign/add12/wmax05 menores ou linhas, roll0,7 antebraco placa horizontal zoom, bf2 maos nas bochechas); gate BLOW_GRIP_BELOW_MM=45 BLOW_GRIP_FWD_MM=-45 BLOW_GRIP_FINGER_XZ=1.35 BLOW_GRIP_FINGER_SCALE=0.4 BLOW_GRIP_ROLL=0 volta a base e86f6ac # migra-v154 punho sob a haste descruzado (out negativo, ver abaixo); gate BLOW_GRIP_OUT_MM=55 BLOW_GRIP_BELOW_MM=55 V153_HAND_TWIST=-0.5 BLOW_GRIP_HAND_SCALE=0.62 volta a base 6cdee5a # migra-v153 punho mais sob a haste + twist: placas/prece somem, circulo exposto, peitos H16 legiveis frente/perfil; gate V153_HAND_TWIST=0 BLOW_GRIP_BELOW_MM=45 volta a base f6d0c77 # migra-v152 punho junto ao toco; gate acima # migra-v151 punho mais sob a haste com curl fechado; gate acima # migra-v150 punho sob a haste mais baixo, circulo exposto; gate acima # migra-v147 punho mais sob a haste: circulo labial inteiro exposto media/funda, maos segurando embaixo sem cobrir a boca, dois bicos H16 legiveis quadro inteiro frente/perfil (below48 menor, below70 maos soltas/dedos finos, out80/dist130/roll/add/curl195 piores ou menores, bp/up peito sem ganho); BLOW_GRIP_BELOW_MM=40 volta a base 3d1708f # migra-v142 punho sob a haste maos na base sem prece no peito; BLOW_GRIP_BELOW_MM=22 volta # migra-v45 haste 70%: punho sob raio menor (BLOW_GRIP_BELOW_MM=30 volta)
		var out_mm := float(OS.get_environment("BLOW_GRIP_OUT_MM")) if OS.get_environment("BLOW_GRIP_OUT_MM") != "" else -20.0 # migra-v154 sinal do out era invertido: out positivo cruzava antebracos em prece sobre peito interno (out110 X maior, pole positivo X sobre peitos escondendo bico); out-20 punhos no proprio lado, antebracos verticais, maos em concha flanqueando, dois bicos H16 legiveis frente media/funda/retirada e monte perfil, circulo exposto; gate acima # migra-v152; gate acima # migra-v144 antebracos diagonais fora dos peitos H16 quadro inteiro, dois bicos legiveis media/funda/retirada; BLOW_GRIP_POLE_X=-0.6 BLOW_GRIP_OUT_MM=56 volta # migra-v143; BLOW_GRIP_OUT_MM=48 volta # migra-v142; BLOW_GRIP_OUT_MM=36 volta # migra-v45 (BLOW_GRIP_OUT_MM=42 volta)
		var fwd_mm := float(OS.get_environment("BLOW_GRIP_FWD_MM")) if OS.get_environment("BLOW_GRIP_FWD_MM") != "" else -70.0 # migra-v159; gate acima # migra-v158 punho recuado no eixo: maos diagonais fechadas sob o queixo, concha/placa menor quadro inteiro media/funda/retirada, dois bicos H16 legiveis frente e monte perfil, circulo exposto (wrap0/25 placas sobem, straighten-0,10/0,14 cintura mas vazio boca cresce, adduct/fxz/hand65 sem ganho, stag115/fwd25 menores); gate BLOW_GRIP_FWD_MM=0 volta a base a089933 # migra-v142; BLOW_GRIP_FWD_MM=34 volta
		# migra-v150: offset do punho em X do mundo cruzava os antebracos
		# sobre o peito interno (pole invertido revelava o X); lateral da
		# haste (side_v) e o lado do ombro nesse eixo descruzam.
		# V150_GRIP_SIDE=0 volta a base 71ba057.
		var side_n := side_v.normalized()
		var sside := 1.0 if (sh_w - grip_c).dot(side_n) >= 0.0 else -1.0
		var use_side := OS.get_environment("V150_GRIP_SIDE") != "0"
		var out_vec := side_n * (sside * out_mm / 1000.0) if use_side else Vector3(sx * out_mm / 1000.0, 0.0, 0.0)
		var target := grip_c - upv * (below_mm / 1000.0) + out_vec - axis * (fwd_mm / 1000.0)
		target = wr_w.lerp(target, clampf(dose, 0.0, 1.0))
		var len_a := sh_w.distance_to(el_w)
		var len_b := el_w.distance_to(wr_w)
		var to_tgt := target - sh_w
		var dist := clampf(to_tgt.length(), 0.05, (len_a + len_b) * 0.999)
		var axis_w := to_tgt.normalized()
		var proj := (len_a * len_a - len_b * len_b + dist * dist) / (2.0 * dist)
		var height := sqrt(maxf(0.0, len_a * len_a - proj * proj))
		var pole_x_env := OS.get_environment("BLOW_GRIP_POLE_X_" + side)
		if pole_x_env == "":
			pole_x_env = OS.get_environment("BLOW_GRIP_POLE_X")
		var pole_val := float(pole_x_env) if pole_x_env != "" else -1.3
		var pole := (side_n * (sside * pole_val) + Vector3(0.0, -1.0, -0.25)) if use_side else Vector3(sx * pole_val, -1.0, -0.25) # migra-v144 cotovelos pra fora, antebraco diagonal sem cobrir peito interno (pole-0,3/-0,45 bico some, fwd24/44 mao solta, dist125/below28/bp35 menores); BLOW_GRIP_POLE_X=-0.6 volta # migra-v49: cotovelo L pra fora some o bloco palido do antebraco com tracos pretos na media/funda (BLOW_GRIP_POLE_X_L=1.1 volta)
		var pole_off := (pole - axis_w * pole.dot(axis_w)).normalized()
		var elbow_pos := sh_w + axis_w * proj + pole_off * height
		var aim_max := float(OS.get_environment("BLOW_GRIP_AIM_MAX")) if OS.get_environment("BLOW_GRIP_AIM_MAX") != "" else 3.0 # migra-v142 teto 1,4 deixava punho 140-200mm do alvo (prece no peito); BLOW_GRIP_AIM_MAX=1.4 volta
		_aim_bone_once(_skeleton, "DEF-upper_arm." + side, "DEF-forearm." + side, elbow_pos, 0.9999, aim_max)
		_skeleton.force_update_all_bone_transforms()
		_aim_bone_once(_skeleton, "DEF-forearm." + side, "DEF-hand." + side, target, 0.9999, aim_max)
		_skeleton.force_update_all_bone_transforms()
		# Dedos por cima da haste: f_middle mira o topo do agarre e o
		# curl absoluto (base * curl, sem acumular) fecha em volta.
		var wrap_dx := float(OS.get_environment("BLOW_GRIP_WRAP_DX_MM")) if OS.get_environment("BLOW_GRIP_WRAP_DX_MM") != "" else -55.0 # migra-v142; BLOW_GRIP_WRAP_DX_MM=-48 volta # migra-v45 (BLOW_GRIP_WRAP_DX_MM=-60 volta)
		var wrap_dy := float(OS.get_environment("BLOW_GRIP_WRAP_DY_MM")) if OS.get_environment("BLOW_GRIP_WRAP_DY_MM") != "" else 35.0 # migra-v142; BLOW_GRIP_WRAP_DY_MM=28 volta # migra-v45 (BLOW_GRIP_WRAP_DY_MM=38 volta)
		var wrap := grip_c + upv * (wrap_dy / 1000.0) - axis * 0.010 + (side_n * (sside * wrap_dx / 1000.0) if use_side else Vector3(sx * wrap_dx / 1000.0, 0.0, 0.0))
		_aim_bone_once(_skeleton, "DEF-hand." + side, "DEF-f_middle.01." + side, wrap, 0.973, float(OS.get_environment("BLOW_GRIP_WRAP_MAX")) if OS.get_environment("BLOW_GRIP_WRAP_MAX") != "" else 2.0) # migra-v142; BLOW_GRIP_WRAP_MAX=1.05 volta
		_skeleton.force_update_all_bone_transforms()
		var curl := {"01": 0.85, "02": 1.05, "03": 0.85}
		var roll := float(OS.get_environment("BLOW_GRIP_ROLL")) if OS.get_environment("BLOW_GRIP_ROLL") != "" else 0.35 # migra-v159 roll0,35 deita a concha sob o queixo; gate acima # migra-v152 roll -0.7 virava placa/prece, +0.7 tigela horizontal sobre peito rejeitado; gate acima
		if roll != 0.0:
			var ridx := _skeleton.find_bone("DEF-hand." + side)
			if ridx >= 0:
				_skeleton.set_bone_pose_rotation(ridx, _skeleton.get_bone_pose_rotation(ridx) * Quaternion(Vector3.UP, roll * (1.0 if side == "L" else -1.0)))
				_skeleton.force_update_all_bone_transforms()
		# migra-v153: twist da mao em torno do eixo da haste (mecanismo,
		# nao roll local): placa/prece flanqueando a boca era a palma
		# vertical; girar no eixo do contato deita a palma sobre a haste.
		var twist := float(OS.get_environment("V153_HAND_TWIST")) if OS.get_environment("V153_HAND_TWIST") != "" else -0.8 # migra-v154 twist-0,8 com out-20 deita concha sem placa vertical ao lado do rosto (tw0/tw+0,5 maos no rosto, out-55 rendicao); gate acima # migra-v153 twist-0,5+below55: palma deita sobre a haste, maos-placa/prece flanqueando a boca somem quadro inteiro media/funda/retirada, circulo labial exposto zoom, dois bicos H16 legiveis frente e monte perfil, perfil placa menor (twist+0,5/+1,0 placas sobem cobrindo boca, -0,35/-0,7/-1,0 menores, curl1,8 gravata-borboleta, hand0,8 V grande, cup2035 cobre boca, male R baixo fragmento maior); gate acima
		if twist != 0.0:
			var tidx := _skeleton.find_bone("DEF-hand." + side)
			if tidx >= 0:
				var tg: Transform3D = _skeleton.get_bone_global_pose(tidx)
				var tax: Vector3 = (tg.basis.inverse() * (_skeleton.global_transform.basis.inverse() * axis)).normalized()
				_skeleton.set_bone_pose_rotation(tidx, _skeleton.get_bone_pose_rotation(tidx) * Quaternion(tax, twist * (1.0 if side == "L" else -1.0)))
				_skeleton.force_update_all_bone_transforms()
		var adduct := {"f_index": 0.35, "f_middle": 0.11, "f_ring": -0.11, "f_pinky": -0.35}
		var adduct_dose := float(OS.get_environment("BLOW_GRIP_ADDUCT")) if OS.get_environment("BLOW_GRIP_ADDUCT") != "" else 0.6 # migra-v47: dedos agrupados somem as linhas rosas sobre o peito na media/funda (BLOW_GRIP_ADDUCT=0 volta)
		for finger in ["f_index", "f_middle", "f_ring", "f_pinky"]:
			for seg in ["01", "02", "03"]:
				var bn := "DEF-%s.%s.%s" % [finger, seg, side]
				var idx := _skeleton.find_bone(bn)
				if idx >= 0:
					var base_rot: Quaternion = _base_of(bn)["rot"]
					var seg_gain := 1.0 if seg == "01" else (0.5 if seg == "02" else 0.25)
					var side_sign := 1.0 if side == "L" else -1.0
					_skeleton.set_bone_pose_rotation(idx, base_rot * Quaternion(Vector3.RIGHT, float(curl[seg]) * curl_dose * (float(OS.get_environment("BLOW_GRIP_CURL_SIGN")) if OS.get_environment("BLOW_GRIP_CURL_SIGN") != "" else -1.0) * clampf(dose, 0.0, 1.0)) * Quaternion(Vector3.BACK, float(adduct[finger]) * adduct_dose * seg_gain * side_sign))
		var fscale := float(OS.get_environment("BLOW_GRIP_FINGER_SCALE")) if OS.get_environment("BLOW_GRIP_FINGER_SCALE") != "" else 0.55 # migra-v159; gate acima # migra-v157; gate acima # migra-v150; gate acima # migra-v142 dedo legivel enrolando a haste; BLOW_GRIP_FINGER_SCALE=0.18 volta # migra-v49: dedo mais curto some as linhas rosas do peito com o pole L novo (0.3 volta); migra-v48: dedo mais curto some a linha rosa longa na retirada (0.4 volta); migra-v43: dedo curto nao vira aranha na retirada segurando (0.65 aranha, folha v43); migra-v41: 0.8 deixava dedo diagonal sobre o peito; 0.65 enrola curto, gate =0.8
		# migra-v42: escala uniforme afinava o dedo junto (palito rosa sobre a
		# haste). Comprimento (Y do osso) segue fscale; grossura (XZ) 0.95:
		# dedos grossos enrolam atras da haste, pontas espiando do outro
		# lado; 1.1/1.3 vira luva, curl 1.5 volta o palito. Gate XZ=0.65
		# (= fscale) reproduz a v41/ab45b13.
		var fxz := float(OS.get_environment("BLOW_GRIP_FINGER_XZ")) if OS.get_environment("BLOW_GRIP_FINGER_XZ") != "" else 0.9 # migra-v159 dedo menos grosso enrola sem linhas; gate acima # migra-v150; gate acima # migra-v146 dedo grosso agrupado enrolando (XZ1,3 luva, adduct1,1/hand0,82 linhas voltam); BLOW_GRIP_FINGER_XZ=0.95 volta # migra-v48: XZ 1.1 engrossava as linhas do peito na media/funda, rejeitado na folha
		if fscale != 1.0 or fxz != 1.0:
			for finger2 in ["f_index", "f_middle", "f_ring", "f_pinky", "thumb"]:
				var fidx := _skeleton.find_bone("DEF-%s.01.%s" % [finger2, side])
				if fidx >= 0:
					var fbase: Vector3 = _base_of("DEF-%s.01.%s" % [finger2, side]).get("scale", Vector3.ONE)
					_skeleton.set_bone_pose_scale(fidx, Vector3(fbase.x * fxz, fbase.y * fscale, fbase.z * fxz))
		for seg in ["01", "02", "03"]:
			var bn2 := "DEF-thumb.%s.%s" % [seg, side]
			var idx2 := _skeleton.find_bone(bn2)
			if idx2 >= 0:
				var base_rot2: Quaternion = _base_of(bn2)["rot"]
				_skeleton.set_bone_pose_rotation(idx2, base_rot2 * Quaternion(Vector3.RIGHT, 0.45 * curl_dose * clampf(dose, 0.0, 1.0)))
		var hand_scale := float(OS.get_environment("BLOW_GRIP_HAND_SCALE")) if OS.get_environment("BLOW_GRIP_HAND_SCALE") != "" else 0.5 # migra-v154 mao-placa menor flanqueando, peitos H16 legiveis; gate acima # migra-v150 mao-placa menor; gate acima # migra-v142 mao legivel segurando a base; BLOW_GRIP_HAND_SCALE=0.42 volta # migra-v114: hand0,42 linhas de dedo fora do peito funda/media/retirada rosto (up3 afina, slv28/sec82/gripfar/slv66 sem ganho, hand46 rastro); BLOW_GRIP_HAND_SCALE=0.60 volta # migra-v111 gate acima # migra-v52: mao menor some as linhas de dedo da mao L sobre o peito na retirada/media, perfil segue segurando sob a haste (0.72 volta, 0.6 ainda deixava linhas)
		var hidx := _skeleton.find_bone("DEF-hand." + side)
		if hidx >= 0:
			var base_scale: Vector3 = _base_of("DEF-hand." + side).get("scale", Vector3.ONE)
			_skeleton.set_bone_pose_scale(hidx, base_scale * lerpf(1.0, hand_scale, clampf(dose, 0.0, 1.0)))
		if has_meta("seal_log"):
			print("[grip] ", side, " grip_c=", grip_c, " punho=", _bone_world(_skeleton, "DEF-hand." + side), " alvo=", target, " ombro=", sh_w, " cotovelo=", _bone_world(_skeleton, "DEF-forearm." + side), " sside=", sside, " side_n=", side_n, " axis=", axis)
	_skeleton.force_update_all_bone_transforms()

func _arm_rot_save(side: String) -> Dictionary:
	var out := {}
	if _male_skeleton == null:
		return out
	for bn in ["DEF-upper_arm.", "DEF-forearm.", "DEF-hand."]:
		var nm: String = String(bn) + side
		var i: int = _male_skeleton.find_bone(nm)
		if i >= 0:
			out[nm] = _male_skeleton.get_bone_pose_rotation(i)
	return out


func _arm_rot_restore(saved: Dictionary) -> void:
	if _male_skeleton == null:
		return
	for nm in saved.keys():
		var i: int = _male_skeleton.find_bone(String(nm))
		if i >= 0:
			_male_skeleton.set_bone_pose_rotation(i, saved[nm])
	_male_skeleton.force_update_all_bone_transforms()

## Maos e pes dele, sem tocar a malha dela. Ride: maos ao lado das
## coxas dele, abaixo da nadega (o video nao poe mao na nadega).
## Titjob: maos nos joelhos dele, sem aperto inicial. Amazon: pes no
## chao — estavam 11 cm no ar. A pelve dele nao translada, entao a
## peca continua ligada.
func _seal_blow_mouth() -> void:
	if _skeleton == null or _penis == null or _piece_axis.length() < 0.5:
		_reapply_male_hands()
		return
	_update_blow_aim()
	_apply_inserted_bend()
	# 0.0.5b compensacao de mira: a abertura fisica (mandibula/
	# labios) move a entrada depois da mira e a profundidade caiu
	# 142,0->139,9 / lateral 0,0->3,2 mm. Snapshot do centro dos
	# labios antes, delta depois: peca+masculino transladam o
	# mesmo tanto (sem girar, base x pelve constante), contato
	# decide a abertura e a mira acompanha a entrada real.
	var lips_pre := _blow_lips_snapshot()
	var entry_pre := _vmean(lips_pre) if lips_pre.size() >= 8 else Vector3.ZERO
	_jaw_physics()
	_shape_blow_lips()
	_press_blow_tongue()
	_skeleton.force_update_all_bone_transforms()
	if entry_pre != Vector3.ZERO:
		var lips_post := _blow_lips_snapshot()
		if lips_post.size() >= 8:
			var comp := _vmean(lips_post) - entry_pre
			if comp.length() > 0.020:
				comp = comp.normalized() * 0.020
			if comp.length() > 0.0002:
				_aim_corr.origin += comp
				_aim_male_delta += comp
				_piece_root_w += comp
				_piece_tip_w += comp
				_apply_pair_transforms()
				if has_meta("seal_log"):
					print("[fisica] compensacao mira mm ", snapped(comp.length() * 1000.0, 0.1), " ", comp)
	if _penis_skeleton != null:
		_penis_skeleton.force_update_all_bone_transforms()
	_reapply_male_hands()
	_seat_blow_grip_hands()
	_blow_pin_ring()
	_retire_mouth_standins()


## Selo na fonte (boca_haste): manga/anel/pads/esfera da lingua/saliva
## em esfera sao os tetos ja rejeitados (oval, donut, bolinha,
## espinho). Com o morph, a boca.fonte fica visivel tambem na
## funda — a contencao antiga escondia o lábio junto com a lasca.
func _retire_mouth_standins() -> void:
	if _expr == null:
		return
	var mi := _expr.get("_boca_mi") as MeshInstance3D
	if mi == null or mi.mesh == null:
		return
	if mi.find_blend_shape_by_name("boca_haste") < 0:
		return
	_expr.set_source_visible(true)
	if _lip_ring != null and OS.get_environment("V63_RIM") == "0":
		_lip_ring.visible = false # v63: V63_RIM=1 mantem rim labial na frente do cilindro
	if _lip_sleeve != null and OS.get_environment("V64_SLEEVE") == "0":
		_lip_sleeve.visible = false # v64 manga pele haste julgada folha_s6; V64_SLEEVE=0 volta
	if _lip_seal != null:
		_lip_seal.visible = false
	if _oral_cavity != null:
		_oral_cavity.visible = false
	if _tongue_tip != null:
		_tongue_tip.visible = false
	for pad in _lip_pads:
		if pad != null:
			pad.visible = false
	# Saliva NAO sai: Lucas 2026-12-27 pediu peca molhada apos a
	# penetracao e fios de baba boca->peca apos a remocao. O
	# retire escondia gloss/ponte/gota/pescoco todo frame (peca
	# seca, sem fio); quem era espinho era a esfera _saliva[1],
	# ja desligada no update. Ponte/gota seguem contato runtime.


## Fisica de contato da mandibula (V4): alvo = abertura autorada
## da pose; mola-amortecedor a 240 Hz (4 subpassos) persegue o
## alvo com atraso/overshoot de contato real, clamp 0..1 = limite
## anatomico. Aplica so o delta fisico-autorado, teto +-0,06 rad,
## no osso da mandibula — nenhum vertice do rosto e empurrado.
func _jaw_physics() -> void:
	if _pose == null or not _pose.has_method("lip_fraction") or not _pose.has_method("frame_for_time"):
		return
	# 0.0.5: alvo da mandibula e o contato (diametro/profundidade/
	# succao via contact_physics), nao a fase autorada da pose.
	var authored: float = clampf(_pose.lip_fraction(_pose.frame_for_time(_time)), 0.0, 1.0)
	var target: float = _phys_value("mouth_open", authored) if _contact_phys != null else authored
	if not _jaw_phys_init and target > 0.05: # 0.0.5bd HyperDeep: mandibula nasce antecipada no contato, nao fechada atrasando
		_jaw_phys = target
		_jaw_vel = 0.0
		_jaw_phys_init = true
	var dt := 1.0 / 240.0
	for _i in 4:
		var acc := 180.0 * (target - _jaw_phys) - 22.0 * _jaw_vel
		_jaw_vel += acc * dt
		_jaw_phys = clampf(_jaw_phys + _jaw_vel * dt, 0.0, 1.0)
	# Delta fisico sobre a pose autorada: boca abre o quanto o
	# contato pede alem do autorado (limite anatomico no clamp).
	var delta_rad := clampf((_jaw_phys - authored) * 0.03, -0.015, 0.025) # 0.0.5bd sem fechar contra o contato # sem regredir profundidade/lateral
	for bn in ["DEF-jaw", "DEF-chin"]:
		var ji := _skeleton.find_bone(bn)
		if ji >= 0 and absf(delta_rad) > 0.0005:
			var q := _skeleton.get_bone_pose_rotation(ji)
			_skeleton.set_bone_pose_rotation(ji, q * Quaternion(Vector3.RIGHT, delta_rad))
	if has_meta("seal_log"):
		print("[fisica] mandibula alvo ", snapped(target, 0.01), " fisica ", snapped(_jaw_phys, 0.01), " delta_mrad ", snapped(delta_rad * 1000.0, 0.1))


func _shape_blow_lips() -> void:
	if _pose == null or not _pose.has_method("lip_fraction") or not _pose.has_method("frame_for_time"):
		return
	# 0.0.5: labios abrem pelo contato fisico (mouth_open), com
	# massa superior/inferior separando ao redor da haste.
	var frac: float = _phys_value("mouth_open",
		_pose.lip_fraction(_pose.frame_for_time(_time)))
	var extra := clampf(frac, 0.0, 1.0)
	if extra < 0.001:
		return
	for bn in ["DEF-lip.B.L", "DEF-lip.B.R"]:
		var i := _skeleton.find_bone(bn)
		if i >= 0:
			var p := _skeleton.get_bone_pose_position(i)
			p.y -= 0.008 * extra # 0.0.5bd labio inferior acompanha mandibula fisica # 0.0.5 labio inferior desce com a abertura fisica
			_skeleton.set_bone_pose_position(i, p)
	for bn in ["DEF-lip.T.L", "DEF-lip.T.R"]:
		var i := _skeleton.find_bone(bn)
		if i >= 0:
			var p := _skeleton.get_bone_pose_position(i)
			p.y += 0.004 * extra # 0.0.5bd # 0.0.5 labio superior sobe menos (rosto intacto)
			_skeleton.set_bone_pose_position(i, p)


func _press_blow_tongue() -> void:
	if _pose == null or not _pose.has_method("lip_fraction"):
		return
	var frac: float = 1.0 - _phys_value("tongue", 0.5)
	# Lingua sob a haste o ciclo inteiro (ref d9988248), ponta visivel
	# na fase rasa: pressao minima mesmo com a boca aberta no pico.
	var press_raw := clampf(1.20 - frac, 0.45, 1.0)
	var press := clampf(press_raw * press_raw * (3.0 - 2.0 * press_raw) / 0.75, 0.35, 1.0)
	var root_i := _skeleton.find_bone("DEF-tongue")
	if root_i < 0:
		return
	# +Y local entra na boca. -Y avanca a ponta. -Z desce ao labio inferior.
	# Noite R1 (refs novas): pressao um pouco maior para a ponta ler
	# junto ao labio inferior na fase rasa (medida ponta->labio 24-27 mm).
	var p := _skeleton.get_bone_pose_position(root_i)
	p += Vector3(0.0, -0.010 * press, -0.005 * press) # 0.0.5hn lingua recolhida sob haste sem fita rosa lateral
	_skeleton.set_bone_pose_position(root_i, p)


func _blow_snapshot() -> void:
	if _blow_snap_done or _model == null:
		return
	_blow_snap_done = true
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or mi.skin == null or not (mi.mesh is ArrayMesh):
			continue
		if String(mi.name).contains("boca"): # 0.0.5hn morph abre a bolsa; pin de contato esticava rim inferior em fita rosa lateral
			continue
		var mesh := mi.mesh as ArrayMesh
		var pack := {}
		for s in mesh.get_surface_count():
			var mat := mesh.surface_get_material(s)
			var nm := String(mat.resource_name) if mat != null else ""
			if nm != "skin.lips" and nm != "skin.face.003" and nm != "canal.garganta" and nm != "mouth" and nm != "teeth.002" and nm != "tongue" and nm != "skin.001":
				continue
			var arr: Array = mesh.surface_get_arrays(s)
			var sidx := (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).duplicate()
			var nv: int = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			var adj: Array = []
			adj.resize(nv)
			for ai in nv:
				adj[ai] = PackedInt32Array()
			for ti in range(0, sidx.size() - 2, 3):
				for e in 3:
					var va: int = sidx[ti + e]
					var vb: int = sidx[ti + (e + 1) % 3]
					if va < 0 or vb < 0 or va >= nv or vb >= nv:
						continue
					if not (adj[va] as PackedInt32Array).has(vb):
						(adj[va] as PackedInt32Array).append(vb)
					if not (adj[vb] as PackedInt32Array).has(va):
						(adj[vb] as PackedInt32Array).append(va)
			var src_v: PackedVector3Array = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
			var src_n: PackedVector3Array = (arr[Mesh.ARRAY_NORMAL] as PackedVector3Array).duplicate() if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
			var src_b: PackedInt32Array = (arr[Mesh.ARRAY_BONES] as PackedInt32Array).duplicate()
			var src_w: PackedFloat32Array = (arr[Mesh.ARRAY_WEIGHTS] as PackedFloat32Array).duplicate()
			# Perf S25 (Lucas: desempenho no aparelho): classificacoes
			# estaticas uma vez no snapshot, nao por frame — candidato
			# da coluna, osso dominante, flag de olho e normal base
			# (repouso recalculada/blend) p/ update so onde deslocou.
			var per0 := src_b.size() / maxi(nv, 1)
			var dom := PackedInt32Array()
			dom.resize(nv)
			var eye := PackedByteArray()
			eye.resize(nv)
			var cand := PackedInt32Array()
			for vi in nv:
				var best := -1.0
				for k in per0:
					var w0 := src_w[vi * per0 + k]
					if w0 > best:
						best = w0
						dom[vi] = src_b[vi * per0 + k]
					if w0 >= 0.12:
						var bi0: int = src_b[vi * per0 + k]
						if bi0 >= 0 and bi0 < mi.skin.get_bind_count():
							var bn0 := String(mi.skin.get_bind_name(bi0)).to_lower()
							if bn0.contains("lid") or bn0.contains("eye") or bn0.contains("lash") or bn0.contains("brow"):
								eye[vi] = 1
				if nm == "skin.001" and src_v[vi].y >= 1.05:
					cand.append(vi)
				elif nm == "skin.face.003" and src_v[vi].distance_to(Vector3(0.0, 1.586, 0.10)) < 0.26:
					cand.append(vi) # perf: gate ativo e 0,19 m do lip_c
			var cand_tris := PackedInt32Array()
			if nm == "skin.001":
				var is_cand := PackedByteArray()
				is_cand.resize(nv)
				for vi in cand:
					is_cand[vi] = 1
				for ti in range(0, sidx.size() - 2, 3):
					if is_cand[sidx[ti]] == 1 or is_cand[sidx[ti + 1]] == 1 or is_cand[sidx[ti + 2]] == 1:
						cand_tris.append(ti)
			var nbase := PackedVector3Array()
			if nm in ["skin.face.003", "tongue"] and src_n.size() == nv:
				var nrest := PackedVector3Array()
				nrest.resize(nv)
				for ti in range(0, sidx.size() - 2, 3):
					var a0: int = sidx[ti]
					var b0: int = sidx[ti + 1]
					var c0: int = sidx[ti + 2]
					if a0 < 0 or b0 < 0 or c0 < 0 or a0 >= nv or b0 >= nv or c0 >= nv:
						continue
					var fn0 := (src_v[b0] - src_v[a0]).cross(src_v[c0] - src_v[a0])
					nrest[a0] += fn0
					nrest[b0] += fn0
					nrest[c0] += fn0
				nbase.resize(nv)
				for vi in nv:
					var ln0 := nrest[vi].length()
					var nr0 := nrest[vi] / ln0 if ln0 > 1e-9 else Vector3(0, 0, 1)
					nbase[vi] = src_n[vi].lerp(nr0, 0.10).normalized() if nm == "skin.face.003" else nr0
			pack[s] = {
				"v": src_v,
				"n0": src_n,
				"b": src_b,
				"w": src_w,
				"idx": sidx,
				"adj": adj,
				"mat": nm,
				"dom": dom,
				"eye": eye,
				"cand": cand,
				"cand_tris": cand_tris,
				"nbase": nbase,
			}
		if not pack.is_empty():
			_blow_snap[mi.get_instance_id()] = pack



## Labios da malha original (snapshot) skinados: ler do override fazia o
## centro do anel oscilar (lip_c y 0,43-0,89 entre quadros medidos) e a
## origem da haste ir junto, furando bochecha num quadro e nao no outro.
func _blow_lips_snapshot() -> PackedVector3Array:
	var out := PackedVector3Array()
	if _model == null or _skeleton == null:
		return out
	# Selo segue a boca FONTE (2026-12-22 selo-coluna): o snapshot
	# legado excluia a boca.fonte (pin nao toca a bolsa) e o lip_c
	# era o skin.lips legado retraido (media z115,4mm, fixo): recuar
	# a coluna boca/queixo na fonte nao movia mira/selo/rim/cavidade
	# e o selo soltava da boca (focinho nao recuava). Com SEAL_SRC,
	# o centro vem dos loops skin.lips da boca.fonte (media z122,5mm
	# na ponta 2a03f62); o pin de contato segue sem tocar a bolsa.
	if OS.get_environment("SEAL_SRC") != "0": # default vigente selo-coluna; SEAL_SRC=0 = legado
		if _boca_lips_pack.is_empty():
			for node in _model.find_children("*", "MeshInstance3D", true, false):
				var bmi := node as MeshInstance3D
				if not String(bmi.name).contains("boca") or bmi.mesh == null or bmi.skin == null:
					continue
				for s in bmi.mesh.get_surface_count():
					var bmat := bmi.mesh.surface_get_material(s)
					if bmat == null or String(bmat.resource_name) != "skin.lips":
						continue
					var barr: Array = bmi.mesh.surface_get_arrays(s)
					_boca_lips_pack = {"mi": bmi,
						"v": (barr[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate(),
						"b": (barr[Mesh.ARRAY_BONES] as PackedInt32Array).duplicate(),
						"w": (barr[Mesh.ARRAY_WEIGHTS] as PackedFloat32Array).duplicate()}
		if not _boca_lips_pack.is_empty():
			var bmi2 := _boca_lips_pack["mi"] as MeshInstance3D
			var bxf := _bind_xf(bmi2, _skeleton)
			var bsrc: PackedVector3Array = _boca_lips_pack["v"]
			var bbones: PackedInt32Array = _boca_lips_pack["b"]
			var bweights: PackedFloat32Array = _boca_lips_pack["w"]
			var bper := bbones.size() / maxi(bsrc.size(), 1)
			for vi in bsrc.size():
				out.append(_blow_skin_one(bsrc[vi], bbones, bweights, bper, vi, bxf))
			if out.size() >= 8:
				return out
			out.clear()
	_blow_snapshot()
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var id := mi.get_instance_id()
		if not _blow_snap.has(id) or mi.skin == null:
			continue
		var xf := _bind_xf(mi, _skeleton)
		var pack: Dictionary = _blow_snap[id]
		for s in pack.keys():
			if String(pack[s]["mat"]) != "skin.lips":
				continue
			var src: PackedVector3Array = pack[s]["v"]
			var bones: PackedInt32Array = pack[s]["b"]
			var weights: PackedFloat32Array = pack[s]["w"]
			var per := bones.size() / maxi(src.size(), 1)
			for vi in src.size():
				out.append(_blow_skin_one(src[vi], bones, weights, per, vi, xf))
	return out

func _aim_center_dy() -> float:
	# Lucas 2026-12-28 14:56: de frente a peca nao aponta o centro
	# da boca. Centro medido: folha boca.fonte y1591 (lip_c/entrada),
	# anel cheio y1588, labios da cabeca y1580-1583 -- mira alta.
	# Desce entrada+lip_c juntos p/ o centro do loop. =0 volta.
	var e := OS.get_environment("AIM_CENTER_DY_MM")
	return (float(e) if e != "" else -6.0) / 1000.0

func _blow_frame_basis(piece: PackedVector3Array, lips: PackedVector3Array) -> Dictionary:
	var axis := _piece_axis.normalized()
	var lip_c := _vmean(lips) + Vector3.UP * _aim_center_dy()
	# Origem = centro LOCAL da haste na boca. A linha do eixo global
	# passava 50-84 mm do centro dos labios (dobra/escala da peca) e
	# o anel pinava ao redor do centro errado, furando a bochecha.
	var acc := Vector3.ZERO
	var nacc := 0
	for pp in piece:
		if pp.distance_to(lip_c) < 0.06:
			acc += pp
			nacc += 1
	var pcen := _vmean(piece)
	var origin := acc / float(nacc) if nacc > 8 else pcen + axis * ((lip_c - pcen).dot(axis))
	# Centro da secao da haste NO PLANO LABIAL (2026-12-26): a media
	# esferica de 60 mm incluia a parte dobrada interna e enviesava
	# o origin -13,7 mm lateral na funda (anel rosa deslocado da
	# secao na frontal; media -5,5, retirada +4,1). Fatia fina no
	# eixo em torno do lip_c le so o anel da haste que cruza a
	# boca. So rim/sleeve/selo usam seal_c: trocar o origin global
	# quebrou canal/pin (perfil funda virou lamina, folha
	# calibra-conjunto vSlab rejeitada). SEAL_CENTER=0 = origin.
	var seal_c := origin
	if OS.get_environment("SEAL_CENTER") != "0":
		var sacc := Vector3.ZERO
		var sn := 0
		for pp in piece:
			var rel := pp - lip_c
			var along := rel.dot(axis)
			if absf(along) < 0.012 and (rel - axis * along).length() < 0.045:
				sacc += pp
				sn += 1
		if sn > 8:
			seal_c = sacc / float(sn)
	var side := axis.cross(Vector3.UP)
	if side.length() < 0.2:
		side = axis.cross(Vector3.RIGHT)
	side = side.normalized()
	var upv := side.cross(axis).normalized()
	return {"axis": axis, "origin": origin, "side": side, "up": upv, "lip_c": lip_c, "seal_c": seal_c}


func _blow_shaft_bins(piece: PackedVector3Array, fr: Dictionary, along_c := 0.0) -> Array:
	var axis: Vector3 = fr["axis"]
	var origin: Vector3 = fr["origin"]
	var side: Vector3 = fr["side"]
	var upv: Vector3 = fr["up"]
	var bins: Array = []
	bins.resize(16)
	for i in 16:
		bins[i] = []
	for p in piece:
		var relp: Vector3 = p - origin
		if absf(relp.dot(axis) - along_c) > 0.035:
			continue
		var radialp := relp - axis * relp.dot(axis)  # raio no plano do anel
		var ang := atan2(radialp.dot(upv), radialp.dot(side))
		var ia := clampi(int(floor((ang + PI) / TAU * 16.0)), 0, 15)
		(bins[ia] as Array).append(radialp.length())
	var rads: Array = []
	rads.resize(16)
	var filled: Array = []
	for i in 16:
		var acc: Array = bins[i]
		if acc.is_empty():
			rads[i] = -1.0
		else:
			acc.sort()
			rads[i] = float(acc[int(float(acc.size() - 1) * 0.95)])
			filled.append(rads[i])
	if filled.is_empty():
		return rads
	filled.sort()
	# Raio circular unico = maior setor: a seccao da haste e redonda e a
	# variacao por setor e dobra/origem fora do centro; meta por setor
	# subestimava e o triangulo vizinho furava (face 2370 cruzamentos
	# em aabb8a0, cavidade v1 por setor piorou p/ 2410).
	var rmax := 0.0
	for v in filled:
		rmax = maxf(rmax, float(v))
	for i in 16:
		rads[i] = rmax
	return rads



## Curva da garganta (Lucas 2026-12-16): o tubo nao e a placa
## diagonal autorada no GLB (ponta 23,3 mm lateral do eixo da pele
## no maximo do ciclo, tubo grosso descendo ate o peito no raio-X).
## A garganta alarga e curva acompanhando a peca: linha central
## entra pelo eixo de contato (quase horizontal, centro dos labios)
## e desce pelo pescoco depois da ponta; raio = raio local da
## haste + folga fina que cresce ao aprofundar (alarga), afinando
## depois da ponta. A peca curva junto so inserida (ver
## _apply_inserted_bend); fora/saindo volta reta e dura.
## Curva da garganta dela (2026-12-22, sonda peca x tubo): a dobra
## por osso de 25 graus deixava a ponta a along 150/drop 25 mm dos
## labios, horizontal pela bochecha rumo a nuca, enquanto o tubo
## caia 87-117 mm onde a peca caia 13-15 mm. A garganta de verdade
## entra pela boca, curva na faringe e desce pelo pescoco (osso do
## pescoco a along 60/drop 94, peito a along 43/drop 150). A peca
## gelatinosa segue essa curva por contato em runtime (vertices,
## secao preservada); fora/saindo volta reta. Dobra por osso com
## escala nao-uniforme do pai gerava shear (ponta +33 mm lateral e
## segmento 67->83 mm a 80 graus medidos), por isso a curva e por
## vertice, nao por osso. Angulo total cresce com a profundidade.
func _curve_deg(depth_m: float) -> float:
	var env := OS.get_environment("CURVE_DEG")
	var total := float(env) if env != "" else 90.0
	# Blow herdada: mesmo mecanismo, dobra escalada (folha
	# blow-herdada: curva cheia jogava a glande p/ fora do queixo,
	# o frame da blow nao alinha o pescoco como o da grossa).
	# 0,18 mantem a dobra na faixa da telemetria antiga (~9 graus
	# na funda da blow) sem abrir mao do perfil de volume.
	if _pose_id == "blow":
		total *= 0.18
	return total * smoothstep(0.035, 0.100, depth_m) # peca-continua 2026-12-27: entrada max 110 completa a curva descendo; saturar em 145 deixava ponta na bochecha/cerebro


## Centro da curva da garganta no comprimento de arco s (m a partir
## do plano dos labios): retorna [along, drop, phi] no referencial
## eixo/up dos labios. Curvatura constante entre s0 e s0+L.
## A orofaringe fica atrás da cavidade oral e desce no pescoço, não
## pelo triângulo submentoniano (Radiopaedia, Oropharynx). Na funda,
## DEF-spine.005 está em along 68 mm; s0=20 mm e L=45 mm completam
## os 90° em along 49 mm — 19 mm à frente do pescoço, 831 vértices
## da haste entre along 20–60 mm atravessando a pele. s0=46 mm
## termina o arco em along 75 mm, atrás desse osso. L=45 mm permanece
## (L=110 mm era o oval sob o queixo; L=35 mm mostrava dente).
func _garganta_curve(s_m: float, depth_m: float) -> Array:
	var theta := deg_to_rad(_curve_deg(depth_m))
	var s0 := 0.020 # peca-continua: curva comeca atras da cavidade oral e desce antes do pescoco
	var env_s0 := OS.get_environment("CURVE_S0")
	if env_s0 != "":
		s0 = float(env_s0)
	var arc := 0.035
	var env_l := OS.get_environment("CURVE_L")
	if env_l != "":
		arc = float(env_l)
	if s_m <= s0 or theta < 0.001:
		return [s_m, 0.0, 0.0]
	var u := clampf((s_m - s0) / arc, 0.0, 1.0)
	var phi := theta * u
	var radius := arc / theta
	var along := s0 + radius * sin(phi)
	var drop := radius * (1.0 - cos(phi))
	if s_m > s0 + arc:
		var rest := s_m - s0 - arc
		along += rest * cos(theta)
		drop += rest * sin(theta)
	return [along, drop, phi]


func _garganta_drop(s_m: float) -> float:
	return float(_garganta_curve(s_m, s_m)[1])


# Dobra 6deg (loop7 d887d09): 12deg jogava a ponta sob a mandibula
# (massa marrom separada pelo queixo na funda); 6deg mantem a curva
# da garganta e a haste some dentro da boca. 3/0deg expunham a
# lingua da malha como lamina rosa (pinagem removida abaixo).
func _garganta_bend_deg(depth_m: float) -> float:
	# Angulo total da curva gelatinosa por contato (telemetria das
	# duas poses blow, mesmo mecanismo); a aplicacao e por vertice
	# em _blow_curve_piece, nao por osso.
	return _curve_deg(depth_m)


## Peca gelatinosa na garganta (Lucas 2026-12-22): curva descendo
## pelo pescoco seguindo a curva dela, secao preservada e volume
## conservado. A compressao antiga afinava o trecho inserido ate
## 50-76% do raio (secao de ~61 mm na boca para ~17-21 mm dentro,
## massa sumindo sem bojo). Agora a pressao do selo afina leve no
## plano dos labios e a massa aparece no bojo logo fora da boca e
## no bojo antes da glande; o trecho inserido mantem o diametro.
## Fisica de contato runtime: profundidade manda na curva e nos
## bojos; fora/saindo a peca volta reta e dura. O overlay do
## raio-X recebe a mesma malha deformada (sem copia congelada).
func _blow_curve_piece(fr: Dictionary, canal_depth: float) -> void:
	var axis: Vector3 = fr["axis"]
	var origin: Vector3 = fr["origin"]
	var upv: Vector3 = fr["up"]
	var side: Vector3 = fr["side"]
	var contact := smoothstep(0.0, 0.040, canal_depth)
	var deep := smoothstep(0.030, 0.140, canal_depth)
	# Perf S25: env uma vez por chamada, nao por vertice.
	var _e_probe := OS.get_environment("PIECE_PROBE") == "1"
	var _e_sb := OS.get_environment("SEAL_BOJO")
	var _e_rg := OS.get_environment("ROOT_GATHER")
	var _e_cap := OS.get_environment("ROOT_CAP_MM")
	var _e_rs := OS.get_environment("ROOT_STRETCH")
	var _e_rc := OS.get_environment("ROOT_CENTER")
	var _e_cin := OS.get_environment("ROOT_CENTER_IN_MM")
	var _e_chi := OS.get_environment("CENTER_HI_MM")
	var _e_es := OS.get_environment("EXT_SIDE_MM")
	var _e_eu := OS.get_environment("EXT_UP_MM")
	var _e_sic := OS.get_environment("SEC_IN")
	var _e_el := OS.get_environment("EXT_LIFT")
	var _e_ss := OS.get_environment("SEC_SIDE")
	var _e_su := OS.get_environment("SEC_UP")
	var _e_dome := OS.get_environment("SEC_DOME")
	var _e_rot := OS.get_environment("SEC_ROT")
	var _e_show_root := OS.get_environment("SHOW_ROOT") == "1"
	var _e_bh := OS.get_environment("BALL_HIDE")
	var _e_cut := OS.get_environment("ROOT_CUT_MM")
	var _e_clamp := OS.get_environment("ROOT_CLAMP_MM")
	var _e_rrange := OS.get_environment("ROOT_RANGE_MM")
	var _e_clampk := OS.get_environment("ROOT_CLAMP_K")
	var _e_fan := OS.get_environment("ROOT_FAN_MM")
	var _e_flap := OS.get_environment("V73_FLAPCUT_MM")
	var _e_flaprad := OS.get_environment("V73_FLAPRAD_MM")
	var _e_diam := OS.get_environment("PIECE_DIAM")
	var _diam := float(_e_diam) if _e_diam != "" else 0.7 # Lucas 2026-12-29: peca 70% do diametro (folha diam julgada), comprimento/entrada 110 mantidos; PIECE_DIAM=1 volta ao original
	var max_mm := 0.0
	var _bins := {}
	for node in _penis.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if String(mi.name) in ["XrayPieceGhost", "SalivaShell"]:
			continue
		if mi.mesh == null or mi.skin == null or not (mi.mesh is ArrayMesh):
			continue
		var id := mi.get_instance_id()
		var mesh := mi.mesh as ArrayMesh
		if not _piece_snap.has(id):
			# Perf S25: arrays/dom/ball da peca cacheados uma vez;
			# por frame so a deformacao (sem surface_get_arrays).
			var pack := {}
			var saved_idx := {}
			var balls_bind0 := -1
			for bb in mi.skin.get_bind_count():
				if mi.skin.get_bind_name(bb) == "balls.bone":
					balls_bind0 = bb
					break
			for si in mesh.get_surface_count():
				var arr0: Array = mesh.surface_get_arrays(si)
				var v0: PackedVector3Array = arr0[Mesh.ARRAY_VERTEX]
				var b0: PackedInt32Array = arr0[Mesh.ARRAY_BONES]
				var w0: PackedFloat32Array = arr0[Mesh.ARRAY_WEIGHTS]
				var per0 := b0.size() / maxi(v0.size(), 1)
				var dom0 := PackedInt32Array()
				dom0.resize(v0.size())
				var ball0 := PackedByteArray()
				ball0.resize(v0.size())
				for vi in v0.size():
					var best0 := -1.0
					for k in per0:
						if w0[vi * per0 + k] > best0:
							best0 = w0[vi * per0 + k]
							dom0[vi] = b0[vi * per0 + k]
					ball0[vi] = 1 if dom0[vi] == balls_bind0 and balls_bind0 >= 0 else 0
				pack[si] = {"v": v0.duplicate(), "b": b0.duplicate(), "w": w0.duplicate(),
					"n": (arr0[Mesh.ARRAY_NORMAL] as PackedVector3Array).duplicate() if arr0[Mesh.ARRAY_NORMAL] != null else PackedVector3Array(),
					"dom": dom0, "ball": ball0, "cur": v0.duplicate()}
				var idx0: PackedInt32Array = arr0[Mesh.ARRAY_INDEX]
				if idx0.is_empty():
					idx0 = PackedInt32Array()
					for ii in v0.size():
						idx0.append(ii)
				else:
					idx0 = idx0.duplicate()
				saved_idx[si] = idx0
			_piece_snap[id] = pack
			mi.set_meta("piece_idx0", saved_idx)
		var xf := _bind_xf(mi, _penis_skeleton)
		var rebuilt := ArrayMesh.new()
		for si in mesh.get_surface_count():
			var spack: Dictionary = _piece_snap[id][si]
			var src: PackedVector3Array = spack["v"]
			var bones: PackedInt32Array = spack["b"]
			var weights: PackedFloat32Array = spack["w"]
			if src.is_empty() or bones.is_empty():
				var arr: Array = mesh.surface_get_arrays(si)
				rebuilt.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
				rebuilt.surface_set_material(rebuilt.get_surface_count() - 1, mesh.surface_get_material(si))
				continue
			var per := bones.size() / src.size()
			var outv := src.duplicate()
			var alongs := PackedFloat32Array()
			alongs.resize(src.size())
			var radials := PackedFloat32Array()
			radials.resize(src.size())
			var outn: PackedVector3Array = (spack["n"] as PackedVector3Array).duplicate()
			var is_ball: PackedByteArray = spack["ball"]
			var dom_arr: PackedInt32Array = spack["dom"]
			# arr completo so p/ rebuild (atributos alem de v/n/b/w)
			var arr: Array = mesh.surface_get_arrays(si)
			# migra-v100 rota fonte/topologia: a secao da peca na fonte e
			# assimetrica (extent up -51/+21mm, side -34/+30 no plano
			# labial, sonda PIECE_PROBE) -- o centro visual da haste nao
			# e o eixo, e EXT_SIDE/EXT_UP so compensam dose a dose (teto:
			# Lucas segue vendo mira ao lado da boca). Recentraliza a
			# secao pelo centro do extent medido por faixa axial de
			# 10mm (cache uma vez por superficie, sem custo por frame),
			# sem mudar diametro/area. V100_RC=0 volta.
			if not spack.has("rc_bins"):
				var _rcb := {}
				for _vi0 in src.size():
					if is_ball[_vi0] == 1:
						continue
					var _w0 := _blow_skin_one(src[_vi0], bones, weights, per, _vi0, xf)
					var _rel0: Vector3 = _w0 - origin
					var _al0 := _rel0.dot(axis)
					if _al0 < -0.16 or _al0 > 0.19:
						continue
					var _pr0: Vector3 = _rel0 - axis * _al0
					var _bk0 := int(floor(_al0 / 0.01))
					var _sv0 := _pr0.dot(side)
					var _uv0 := _pr0.dot(upv)
					if not _rcb.has(_bk0):
						_rcb[_bk0] = [_sv0, _sv0, _uv0, _uv0]
					else:
						_rcb[_bk0][0] = minf(float(_rcb[_bk0][0]), _sv0)
						_rcb[_bk0][1] = maxf(float(_rcb[_bk0][1]), _sv0)
						_rcb[_bk0][2] = minf(float(_rcb[_bk0][2]), _uv0)
						_rcb[_bk0][3] = maxf(float(_rcb[_bk0][3]), _uv0)
				spack["rc_bins"] = _rcb
			var _rc_on := OS.get_environment("V100_RC") != "0"
			var _rc_bins: Dictionary = spack["rc_bins"]
			for vi in src.size():
				var world := _blow_skin_one(src[vi], bones, weights, per, vi, xf)
				var rel: Vector3 = world - origin
				var along := rel.dot(axis)
				alongs[vi] = along
				radials[vi] = (rel - axis * along).length() * _diam
				var dom: int = dom_arr[vi]
				if _e_probe and canal_depth > 0.09:
					var _bk := int(floor(along / 0.01))
					var _rad0 := (rel - axis * along).length()
					if not _bins.has(_bk):
						_bins[_bk] = [0, 0.0, 0, mi.skin.get_bind_name(dom), 0.0, 0.0, 0, 0.0, 0.0, 0.0, 0.0]
					_bins[_bk][0] += 1
					_bins[_bk][1] = maxf(float(_bins[_bk][1]), _rad0)
					if is_ball[vi] == 1:
						_bins[_bk][2] += 1
					else:
						var _pr: Vector3 = rel - axis * along
						_bins[_bk][4] += _pr.dot(side)
						_bins[_bk][5] += _pr.dot(upv)
						_bins[_bk][6] += 1
						_bins[_bk][7] = minf(float(_bins[_bk][7]), _pr.dot(side)) if int(_bins[_bk][6]) > 1 else _pr.dot(side)
						_bins[_bk][8] = maxf(float(_bins[_bk][8]), _pr.dot(side)) if int(_bins[_bk][6]) > 1 else _pr.dot(side)
						_bins[_bk][9] = minf(float(_bins[_bk][9]), _pr.dot(upv)) if int(_bins[_bk][6]) > 1 else _pr.dot(upv)
						_bins[_bk][10] = maxf(float(_bins[_bk][10]), _pr.dot(upv)) if int(_bins[_bk][6]) > 1 else _pr.dot(upv)
				var _rrange := (float(_e_rrange) if _e_rrange != "" else 140.0) / 1000.0 # migra-v50: raiz alem de -110 fora da deformacao virava capa triangular; range140 recolhe o leque (145/150 rasga some a externa, ROOT_RANGE_MM=110 volta)
				if along < -_rrange or along > 0.19:
					continue
				var radial := rel - axis * along
				var r_side := radial.dot(side) * _diam
				var r_up := radial.dot(upv) * _diam
				if _rc_on and is_ball[vi] == 0:
					var _bk1 := int(floor(along / 0.01))
					if _rc_bins.has(_bk1):
						var _e1: Array = _rc_bins[_bk1]
						# so recentraliza onde a secao e haste (largura
						# 30-90mm); raiz/balls fora. Peso pelo contato.
						var _wid := float(_e1[1]) - float(_e1[0])
						if _wid > 0.03 and _wid < 0.09:
							r_side -= (float(_e1[0]) + float(_e1[1])) * 0.5 * _diam * contact
							r_up -= (float(_e1[2]) + float(_e1[3])) * 0.5 * _diam * contact
				# Perfil de diametro com volume conservado: selo afina
				# leve, bojo fora da boca e antes da glande compensam.
				var f := 1.0
				# Lucas 2026-12-27: sem afinamento no selo/dentro; massa conservada
				f += 0.0 * contact * exp(-pow((along + 0.035) / 0.022, 2.0)) # sem bojo/afinamento: diametro original continuo
				# sem afinamento interno (antes -2% trecho inserido)
				f += 0.0 * deep * exp(-pow((along - 0.125) / 0.020, 2.0))
				# Bojo no plano do selo (selo-toco): crescente de
				# mucosa a esquerda frontal = secao menor que o
				# anel emergido; pressao do selo enche a secao no
				# plano (massa do toco recolhido aparece aqui).
				# SEAL_BOJO=0 volta.
				var _sb_env := _e_sb
				# disco-anel4 2026-12-27 sobre 76eb932: bojo no plano
				# inflava o disco e enterrava o anel; sem bojo +
				# HASTE_DEEP 0,95 + EXT_UP 0 selo rosa emerge
				# media/funda sem notch; SEAL_BOJO=0.15 volta.
				f += (float(_sb_env) if _sb_env != "" else 0.0) * deep * exp(-pow((along + 0.002) / 0.016, 2.0))
				# Massa marrom 3/4 funda (sonda esconder 2026-12-23:
				# dono = peca; sem ela anel le e lingua centra). A base
				# externa abre em leque largo contra boca/queixo. Contato
				# recolhe so o leque alem do raio da haste, suave por
				# profundidade/along, sem mover centro nem rasgar (mesma
				# topologia); retirada rasa intacta. ROOT_GATHER=0 volta.
				var _rg_env := _e_rg
				var _rg := float(_rg_env) if _rg_env != "" else 1.3 # migra-v82: gather1,3+up4 toco cilindro rombudo sem agulha media/funda (side8 apaga externa, side16 rasga perfil, gather0,6 engrossa); EXT_UP_MM=7 ROOT_GATHER=1 volta
				if _rg > 0.0 and along < -0.012:
					var _rlen := Vector2(r_side, r_up).length()
					var _cap_env := _e_cap
					var _cap := (float(_cap_env) if _cap_env != "" else 46.0 * _diam) / 1000.0 # peca-continua: cap23 afinava haste original r35 antes de entrar; 46 so recolhe leque extremo da raiz
					# residual-donos3: clamp axial virava o leque em placa/vela frontal;
					# recolhimento radial do leque cresce longe do selo (along -45..-110)
					# ate o raio da haste, sem afinar a secao no selo. ROOT_FAN_MM=46 volta.
					var _fan := (float(_e_fan) if _e_fan != "" else 7.14 * _diam) / 1000.0 # migra-v69: fan5mm+K8 capa/espinho toco mais estreitos/curtos media/funda sem notch novo perfil (K10/combo10 perfil rasga, cap28/fan5 sozinhos quase nao movem); ROOT_FAN_MM=11 ROOT_CLAMP_K=6 volta; migra-v62: fan11mm+K3,2 a 70% encurta espinho/capa funda/media/perfil/3q sem rachar (fan14/K2,8 menor, mao maior volta linha dedo, thigh2,2/3,0 nao move faceta); ROOT_FAN_MM=18 ROOT_CLAMP_K=2.5 volta; migra-v60: fan18mm a 70% estreita capa do toco media/funda/3q sem rachar (fan13 quase igual, gather1,6 nao move); ROOT_FAN_MM=25.2 volta; residual-donos3 fan36
					_cap = lerpf(_cap, _fan, smoothstep(-0.045, -0.110, along))
					if _rlen > _cap:
						var _gw := _rg * deep * smoothstep(-0.012, -0.045, along)
						f *= lerpf(1.0, _cap / _rlen, clampf(_gw, 0.0, 1.0))
				var curve := _garganta_curve(along, canal_depth)
				var phi := float(curve[2])
				var tangent := axis * cos(phi) - upv * sin(phi)
				var normal := upv * cos(phi) + axis * sin(phi)
				var center := origin + axis * float(curve[0]) - upv * float(curve[1])
				# Toco externo funda: comprimento fora < diametro, lia
				# massa achatada cobrindo boca/queixo (cap radial quase
				# nao moveu: raio ja e o da haste). Contato recolhe a
				# massa recolhendo o toco p/ dentro (base some atras do
				# selo, queixo livre) e centrando o trecho externo no centro
				# labial (vao rosa a esquerda frontal = secao fora do
				# centro); inserido intacto, transicao suave no selo,
				# mesma topologia. ROOT_STRETCH=1/ROOT_CENTER=0 volta.
				if deep > 0.0:
					var _rs_env := _e_rs
					var _rs := float(_rs_env) if _rs_env != "" else 1.0 # sem encurtar toco: peca continua presa
					var _rc_env := _e_rc
					var _rc := float(_rc_env) if _rc_env != "" else 0.0 # sem deslocar centro: desprendimento interno
					var _ew := deep * smoothstep(0.0, -0.030, along)
					if along < 0.0:
						center += axis * along * (_rs - 1.0) * _ew
					# residual-donos: leque da raiz (triangulos longos
					# along -90..-160) lia aba cobrindo metade do
					# rosto frontal; contato recolhe so o leque
					# alem do plano, secao/haste intactas.
					var _cl := (float(_e_clamp) if _e_clamp != "" else 90.0) / 1000.0 # migra-v50: clamp90+range140 toco funda horizontal sem espinho (60 rasga, 75 espinho longo); migra-v34 clamp75; ROOT_CLAMP_MM=75 volta
					var _clk := float(_e_clampk) if _e_clampk != "" else lerpf(2.0, 8.0, smoothstep(0.098, 0.109, canal_depth)) # migra-v100: dobra da raiz por fase -- media K2 haste grossa centrada na boca, funda K8 perfil sem zigzag (K2 fixo zigzag perfil, K8 fixo tabua diagonal ao lado da boca); ROOT_CLAMP_K=8 volta # migra-v69: K8+fan5 (gate acima); migra-v67: K6,0 capa/espinho do toco mais curtos media/funda/perfil/3q sem rachar (K4,5 menor, K8,0 notch perfil, fan7/clamp70/mao maior rejeitados folha); ROOT_CLAMP_K=3.2 volta; migra-v62: K3,2+fan11 (gate acima); migra-v60: K2,5+fan18 capa/espinho mais curtos media/funda sem haste dupla (K2,3/2,7/3,0 renderizadas, clamp80 racha dupla, range150 rasga externa); ROOT_CLAMP_K=2.1 ROOT_FAN_MM=25.2 volta; migra-v59: com peca 70% o leque dobra mais sem rachar (2,0/2,1 renderizadas, capa/espinho encurtam media/funda, retirada/opening/neutra diff 0; 2,2 rachava a 100%); ROOT_CLAMP_K=1.8 volta; migra-v53 1,8
					if along < -_cl:
						# migra-v101: compressao axial saturante por fase na
						# funda (tanh, centro monotonico sem fold) + corte da
						# ponta longe do leque: toco curto grosso centrado no
						# circulo labial, perfil rombudo sem gancho/zigzag
						# (K2/K8/sat sem corte/manga menor/aim rejeitados folha;
						# media/retirada intactas). V101_PHASE=0 volta.
						var _v101 := OS.get_environment("V101_PHASE") != "0"
						var _sat := float(OS.get_environment("V101_SAT_MM")) if OS.get_environment("V101_SAT_MM") != "" else ((lerpf(0.0, 20.0, smoothstep(0.082, 0.109, canal_depth)) if OS.get_environment("V103_PHASE") != "0" else lerpf(0.0, 20.0, smoothstep(0.098, 0.109, canal_depth))) if _v101 else 0.0) # migra-v103: sat ja na media (cone externo some, toco rombudo; slv50/aim42/left08/sat20/cut150-170 rejeitados); V103_PHASE=0 volta
						if _sat > 0.0:
							var _exc := -_cl - along
							var _l := _sat / 1000.0
							center += axis * (_exc - _l * tanh(_exc / _l)) * deep
						else:
							center += axis * (-_cl - along) * _clk * deep
					# Centro da secao no plano do selo (2026-12-23
					# selo-toco): SEALFRAME funda side -8,5 mm -- o
					# centro labial e o da secao nao coincidem e o
					# recolhimento so centrava longe do plano, entao
					# o toco virava cunha/barra no perfil e o buraco
					# com lingua abria a esquerda frontal. Contato
					# centra a secao atravessando o plano (peso cheio
					# fora, some 20 mm dentro: inserido segue a
					# garganta), sem mover mira/profundidade.
					# ROOT_CENTER_IN_MM=0 volta ao peso antigo.
					var _cin_env := _e_cin
					var _cin := (float(_cin_env) if _cin_env != "" else 20.0) / 1000.0
					var _chi_env := _e_chi
					var _chi := (float(_chi_env) if _chi_env != "" else 105.0) / 1000.0 # selo-media 2026-12-27 sobre 1c0699d: centragem satura quando o selo engaja (~105mm), nao so na funda; gate deep 140 deixava disco media cx+13px e aba rosa; CENTER_HI_MM=140 volta
					var _cw := smoothstep(0.030, _chi, canal_depth) * smoothstep(_cin, -0.030, along)
					var _lip_c: Vector3 = fr.get("lip_c", origin)
					var _off := _lip_c - origin
					_off -= axis * _off.dot(axis)
					center += _off * _rc * _cw
					# Extent da secao (sonda bins 2026-12-23): side
					# -16/+35 side e -43/+26 up no plano, centro do
					# extent +9,5 side / -8,5 up do
					# eixo -- centrar a origem deixava a secao
					# deslocada no anel (crescente de mucosa
					# frontal, cunha 3/4). Contato centra o
					# EXTENT no labio. EXT_SIDE_MM=0 volta.
					var _es_env := _e_es
					var _es := (float(_es_env) if _es_env != "" else -6.429 * _diam) / 1000.0 # migra-v156 side-4,5 vazio rosa esquerda menor funda haste enchendo circulo media/funda peitos H16 legiveis frente/perfil quadro inteiro (grip/trunk dose teto: out10 X, wrap0 placas, str10/14 boca vazia, pole05 X bico some, es12 vazio maior, left122/rim05 menores); EXT_SIDE_MM=-9 volta a base ed1e4e2) / 1000.0 # migra-v134: side-6,5+left1,04 crescente rosa esquerda menor funda circulo justo completo media haste centrada sem tubo perfil retirada centrada (side95/left104/rsm09 sozinhos menores, combo1/2/3/5 menores que combo4, side5 vazio volta); EXT_SIDE_MM=-11 V78_LEFT_R=0.98 volta # migra-v133: side-11+left0,98+rimside-0,03 crescente rosa esquerda menor media/funda haste enchendo circulo labial sem tubo perfil retirada centrada (rsm/slv02 quase nao movem, side165 vazio maior, rimup14 circulo pendura, combo1/3/4 menores que combo2); EXT_SIDE_MM=-14.2499 V78_LEFT_R=0.92 RIM_SIDE=0.03 volta # migra-v126: side-15+left0,82 haste centrada no circulo labial funda/media circulo vazio esquerda menor sem tubo perfil (side21 vazio maior, side12 circulo vazio embaixo media, sec88 vazio maior, rim55/left82 sozinhos menores); EXT_SIDE_MM=-18 V78_LEFT_R=0.90 volta # migra-v115: side-18 haste centrada na boca funda/media (Lucas mira ao lado; side26 circulo vazio esquerda, side32 pior, side16 arco some, aim6 mancha rosa, combo slv mancha); EXT_SIDE_MM=-26 volta # migra-v113: side-26 arco labial completo centrado na haste funda/media, perfil sem tubo (side14 arco vazio direita, side30 dente topo, r64 menor); EXT_SIDE_MM=-20 volta # migra-v99: side-20+aim-13/-17+manga0,78/0,22 haste cruza circulo media arco fecha funda (aim16 circulo vazio, side26 afina, slv84 alvo, grip perto sem ganho); EXT_SIDE_MM=-14 AIM_MEDIA_MM=-10 AIM_DEEP_MM=-14 V64_R=0.72 V64_LEN=0.20 volta) / 1000.0 # migra-v89: side-14+up7 circulo labial centrado na haste media, haste grossa funda/perfil sem agulha (side4 perfil agulha, side18 cone); EXT_SIDE_MM=-8.4 EXT_UP_MM=10 volta; migra-v36: EXT_SIDE -12 centra a secao no anel migrado e descobre arco esquerdo media/funda; -8 menor, -16 desloca demais, EXT_SIDE_MM=0 volta
					center -= side * _es * _cw
					var _eu_env := _e_eu
					var _eu := (float(_eu_env) if _eu_env != "" else 22.143 * _diam) / 1000.0 # migra-v139: bottom0,2+up15,5+left1,14 circulo labial justo completo arco inferior escuro vazio topo-esquerda menor funda/media sem tubo perfil retirada centrada (bot30/up155/side75/left114/rims03/slvs08 sozinhos menores, c1/c2/c3/c5 menores, d1 bottom grosso, d2 vazio embaixo media, d3/d4 menores que c4); RIM_BOTTOM=0.1 EXT_UP_MM=14.5 V78_LEFT_R=1.10 volta # migra-v135: up13+left1,10 crescente rosa esquerda menor funda haste enchendo circulo media justa perfil sem tubo retirada centrada (up4 vazio topo maior, up16 vazio embaixo media, aim62/rimup14 sem ganho, combo2/3/4/6 menores que combo5); EXT_UP_MM=7 V78_LEFT_R=1.04 volta # migra-v89 gate acima; migra-v88: sec0,92x1,09+up10+manga0,60/0,12 haste grossa media/funda sem tabua (sec100 serrilha, up8 circulo vazio, far50/side16/slv56 menores, flap8 afina); SEC_SIDE=0.7 SEC_UP=1.43 EXT_UP_MM=12 V64_R=0.64 V64_LEN=0.14 volta; migra-v87: EXT_UP 12mm a 70% haste grossa cobre circulo vazio media/funda, perfil sem agulha (up16 serrilha, flap14-26 cone/haste dupla funda, side0/8 apaga externa, sleeve shift anel duplo); EXT_UP_MM=4 volta; migra-v82 gate abaixo; migra-v37: EXT_UP 10 centra o extent vertical (up -51/+25) e arredonda a aba pontuda do toco media/funda sem cobrir arco esquerdo; 14/18 sobem a mira e cobrem o arco, EXT_UP_MM=0 volta
					center += upv * _eu * _cw
					# SEC_IN tambem centra o extent no plato inserido
					# (o _cw antigo morre 20 mm dentro e a secao oval
					# deslocada furava mandibula/bochecha).
					var _sic_env := _e_sic
					var _sic := float(_sic_env) if _sic_env != "" else 0.6
					var _pw := deep * _sic * smoothstep(-0.005, 0.020, along) \
						* (1.0 - smoothstep(0.140, 0.180, along))
					center += (-side * _es + upv * _eu) * _pw
					# Toco curto funda pendura abaixo do queixo
					# (perfil/3-4: bloco sob a boca, selo nao le):
					# o selo labial guia a haste externa p/ o eixo
					# da boca, levantamento cresce p/ fora do
					# plano, inserido/retirada intactos.
					# EXT_LIFT=0 volta.
					if along < 0.0:
						var _el_env := _e_el
						var _el := float(_el_env) if _el_env != "" else 0.45 # migra-v81: lift0,45+manga0,76/0,16 toco cone limpo sem serrilha e arco junto haste media/funda (lift52 afina agulha, k11/lip90 quase nao movem); EXT_LIFT=0.30 V64_R=0.84 V64_LEN=0.22 volta; migra-v77: lift0,30+flap15/12 toco le cilindro paralelo espinho curto media/funda/perfil/3q (flap10 afina, clamp70/ball2/cut80 piores, lift35 menor); EXT_LIFT=0.45 V73_FLAPCUT_MM=25 V73_FLAPRAD_MM=16 volta; migra-v73: lift0,45+flapcut45/24 toco le cilindro e arco labial aparece media/funda, perfil mais fino (0,55 afina/espinho no olho, rot65 racha haste, clamp65/115 piores); EXT_LIFT=0.32 V73_FLAPCUT_MM=0 volta; migra-v6 lift0,32
						var _elf := float(OS.get_environment("V85_LIFT_FAR")) if OS.get_environment("V85_LIFT_FAR") != "" else 0.2 # migra-v92: sec0,72x1,39+far0,2+manga0,76/0,22 circulo labial completo funda haste rombuda (side11 afina media, lift38/gather15 menor, manga84/26 alvo bochecha); SEC_SIDE=0.78 SEC_UP=1.28 V85_LIFT_FAR=0.35 V64_R=0.68 V64_LEN=0.18 volta; migra-v91: sec0,78x1,28+far0,35+manga0,68/0,18/lipk0,85 haste grossa rombuda funda/perfil, arco labial topo (sec90/far60/lift38 afina, side17up9 agulha media, sec80up9 notch funda); SEC_SIDE=0.85 SEC_UP=1.18 V85_LIFT_FAR=0.45 V64_R=0.60 V64_LEN=0.12 V66_LIPK=1 volta; migra-v90: sec0,85x1,18+far0,45 haste grossa media/funda ponta rombuda sem serrilha (side17up5 agulha, side11up9 serrilha, sleeve72 quase nao move, maos out/fwd nao movem); SEC_SIDE=0.92 SEC_UP=1.09 V85_LIFT_FAR=0.3 volta; migra-v85: lift cai longe do selo, tabua diagonal sai da bochecha e circulo labial aparece media/funda (far-1 desconecta, lift0/neg caverna, k4/rot35/side6/combo afinam); V85_LIFT_FAR=1 volta
						center += upv * _el * lerpf(1.0, _elf, smoothstep(-0.030, -0.090, along)) * (-along) * _ew
				# Mecanismo secao (massa34-mecanismo 2026-12-23):
				# sonda bins: secao no selo mede 52x68 mm (oval
				# alta, desce 43 mm abaixo do eixo) -- e a oval,
				# nao o comprimento do toco, que cobre boca
				# inferior/queixo no 3/4 (dose axial esticar/
				# encurtar piorou). Contato do selo redistribui
				# a secao (area conservada: SEC_SIDE*SEC_UP=1,
				# bojo compensa a cupula externa) e a transicao
				# externa fecha em cupula arredondada em vez de
				# corte plano. Vencedora na folha: SEC_ROT=75
				# (eixo maior alinhado a largura labial, area
				# intacta) + SEC_DOME=0,6 + SEAL_BOJO=0,15 +
				# EXT_LIFT 0,45->0,10 (lift compensava a oval
				# pendurada; com a secao horizontal empurrava a
				# massa pra dentro da boca). Circularizar/elipse
				# sem rotacao = sutil, rejeitados. SEC_ROT=0/
				# SEC_DOME=0/SEAL_BOJO=0,10/EXT_LIFT=0,45 volta.
				# SEC_IN: plato inserido da redistribuicao de secao
				# (selo/toco mantem o peso antigo; estender o fade
				# engordava a secao no selo = bloco na boca).
				var _sin_env := _e_sic
				var _sec_in := float(_sin_env) if _sin_env != "" else 0.6 # rodada888: plato inserido; SEC_IN=0 volta
				var _sec_w := deep * maxf(smoothstep(0.035, -0.010, along),
					_sec_in * smoothstep(-0.005, 0.020, along)
					* (1.0 - smoothstep(0.140, 0.180, along)))
				var _ss_env := _e_ss
				var _su_env := _e_su
				var _fs := lerpf(1.0, float(_ss_env) if _ss_env != "" else 0.97, _sec_w) # migra-v132: sec0,97x1,03+rimside0,03+left0,92 circulo labial completo funda/media haste redonda rombuda menos lamina/vazio esquerda sem tubo perfil retirada centrada (tube85 nao move, rs06/sec94 sozinhos menores, combo1/2/3 menores que combo4); SEC_SIDE=0.88 SEC_UP=1.14 RIM_SIDE=0.12 V78_LEFT_R=0.85 volta # migra-v131: rimside0,12+slv-0,04+left0,85+sec0,88x1,14 arco centrado na haste menos vazio esquerda haste menos lamina funda/media sem tubo perfil (left86/rs10/slv0/sec88 sozinhos menores, combo3/4 menores); RIM_SIDE=0.18 V110_SLV_SIDE=-0.12 V78_LEFT_R=0.79 SEC_SIDE=0.8 SEC_UP=1.25 volta # migra-v117: sec0,80x1,25+manga0,72/0,22+slv-0,28 haste larga centrada arco labial dois lados funda/media sem tubo perfil (aim2024/side14/slv32/combo quase nao movem, sec55 lamina, side22 circulo vazio, sec80aim circulo maior); SEC_SIDE=0.65 SEC_UP=1.54 V64_R=0.64 V64_LEN=0.16 V110_SLV_SIDE=-0.20 volta # migra-v116: sec0,65x1,54+manga0,64/0,16 haste vertical grossa cobre arco vazio funda/media, perfil sem tubo (side21/aim22/slv28 quase nao movem, gripnear/hand55 linhas peito, open13 dedos cruzam centro, lift60 afina, slvbig alvo, lip60 menor); SEC_SIDE=0.9 SEC_UP=1.11 V64_R=0.72 V64_LEN=0.22 volta # migra-v95: sec0,90x1,11 haste grossa cobre circulo vazio funda, arco topo legivel (aim-18/-10/combo circulo vazio, lift20/slv60 circulo vazio, sec82 menor); SEC_SIDE=0.72 SEC_UP=1.39 volta; migra-v90 gate acima; migra-v88 gate acima; migra-v84: secao redistribuida area conservada 0,7x1,43 haste grossa/toco rombudo media/funda/perfil sem agulha (0,8/1,25 menor, 1,25/0,8 afina, side-2 blob, manga96 circulo bochecha); SEC_SIDE=1 SEC_UP=1 volta
				var _fu := lerpf(1.0, float(_su_env) if _su_env != "" else 1.03, _sec_w) # migra-v132 gate acima
				var _dome_env := _e_dome
				var _dome := float(_dome_env) if _dome_env != "" else 0.0 # peca-continua: cupula afinava antes de entrar
				if _dome > 0.0 and along < 0.0:
					var _dt := clampf(-along / 0.045, 0.0, 1.0)
					var _df := lerpf(1.0, sqrt(maxf(0.02, 1.0 - _dt * _dt)), _dome * _sec_w)
					_fs *= _df
					_fu *= _df
				var _rot_env := _e_rot
				var _rot := deg_to_rad(float(_rot_env) if _rot_env != "" else 0.0) * _sec_w # peca-continua: sem girar secao
				var _rs2 := r_side * cos(_rot) - r_up * sin(_rot)
				var _ru2 := r_side * sin(_rot) + r_up * cos(_rot)
				var goal := center + side * _rs2 * f * _fs + normal * _ru2 * f * _fu
				max_mm = maxf(max_mm, goal.distance_to(world) * 1000.0)
				var inv_basis := (xf[dom] as Transform3D).basis.inverse()
				outv[vi] = src[vi] + inv_basis * (goal - world)
				if vi < outn.size():
					var nw := _blow_skin_one(src[vi] + outn[vi], bones, weights, per, vi, xf) - world
					var nr := side * nw.dot(side) + normal * nw.dot(upv) + tangent * nw.dot(axis)
					outn[vi] = (inv_basis * nr).normalized()
			# Sonda esconder (funda, dois drives): o anel marrom do
			# terço inferior frontal é triângulo de balls.bone. A
			# haste sozinha não cobre a bochecha. O escroto é bolsa
			# perineal (StatPearls, Anatomy, Abdomen and Pelvis:
			# Scrotum), não cavidade oral. Cortar a haste fora da
			# boca deixava um toco reto — rejeitado. Tirar só o
			# triângulo do escroto não move vértice, então não
			# rasga. Abaixo de 90 mm (retirada) a malha volta.
			# Lucas 12:55 funda max 90mm: limiar antigo 90 escondia
			# bolas so acima da nova funda (89,8) e o saco lia massa
			# marrom na media/funda. Esconde a partir de 70mm (media
			# 84,3/funda 89,8); retirada 37,0 mostra a peca inteira.
			var hide := _is_blow_pose() and canal_depth > 0.070 and not _e_show_root
			if mi.has_meta("piece_idx0"):
				var saved: Dictionary = mi.get_meta("piece_idx0")
				var src_idx: PackedInt32Array = saved[si]
				if hide:
					var nidx := PackedInt32Array()
					var ti := 0
					while ti + 2 < src_idx.size():
						var ia := src_idx[ti]
						var ib := src_idx[ti + 1]
						var ic := src_idx[ti + 2]
						var _bh_env := _e_bh
						var _bh := int(float(_bh_env)) if _bh_env != "" else 1
						var _nb := int(is_ball[ia]) + int(is_ball[ib]) + int(is_ball[ic])
						# Massa 3/4: triangulos mistos balls+haste (rmax
						# 84-104 mm do eixo) formavam lamina marrom sobre
						# boca/queixo; all-balls escondido nao bastava.
						var _cut := (float(_e_cut) if _e_cut != "" else ((lerpf(lerpf(200.0, 135.0, smoothstep(0.060, 0.095, canal_depth)), 120.0, smoothstep(0.098, 0.109, canal_depth)) if OS.get_environment("V103_PHASE") != "0" else lerpf(200.0, 120.0, smoothstep(0.098, 0.109, canal_depth))) if OS.get_environment("V101_PHASE") != "0" else 0.0)) / 1000.0 # migra-v103: corte 135 ja na media, 120 funda, retirada intacta; V103_PHASE=0 volta; migra-v101 gate acima
						var _root_far := _cut > 0.0 and (alongs[ia] < -_cut or alongs[ib] < -_cut or alongs[ic] < -_cut)
						# migra-v73: capa/espinho do toco = triangulos longos do leque da raiz
						# (centroide longe do selo E fora do raio da haste); dose clamp/fan
						# provou teto e ROOT_CUT apaga a externa. Cortar so o leque por
						# centroide+raio mantem a haste; V73_FLAPCUT_MM=0 volta.
						var _flap := (float(_e_flap) if _e_flap != "" else (30.0 if OS.get_environment("V101_PHASE") != "0" else lerpf(30.0, 12.0, smoothstep(0.098, 0.109, canal_depth)))) / 1000.0 # migra-v101 flap30 constante com sat+cut; migra-v100 gate acima; V73_FLAPCUT_MM=12 volta # migra-v79: flap12/10+left1,0/0,10 espinho toco mais curto e arco junto haste media/funda (lift22 quase nao move); V73_FLAPCUT_MM=15 V73_FLAPRAD_MM=12 V78_LEFT_R=1.12 V78_LEFT_Z=0.20 volta; migra-v77: flap15/12+lift0,30 (gate acima); migra-v74: flapcut25/16 capa/espinho toco mais curtos media/funda, arco labial aparece (35/28 quase nao move, sec115/lift50 rejeitados, 20/14 igual com mais corte); V73_FLAPCUT_MM=45 V73_FLAPRAD_MM=24 volta
						var _flaprad := (float(_e_flaprad) if _e_flaprad != "" else (34.286 * _diam if OS.get_environment("V101_PHASE") != "0" else lerpf(16.0, 10.0, smoothstep(0.098, 0.109, canal_depth)))) / 1000.0 # migra-v136: flaprad24 a 70%+left0,98 -- limiar 16mm era menor que o raio da haste (~24mm a 70%) e cortava a parede da haste a >30mm fora, virando lamina diagonal/crescente rosa (teto da dose EXT/LEFT v124-135); limiar acima do raio so corta leque da raiz, haste redonda enche o circulo funda/media, perfil toco grosso sem agulha, retirada centrada (fr22/26/30 e noflap maiores, nocut/nov101 lamina); V73_FLAPRAD_MM=16 V78_LEFT_R=1.10 volta # migra-v101; migra-v100 gate acima; V73_FLAPRAD_MM=10 volta
						var _cen_along := (alongs[ia] + alongs[ib] + alongs[ic]) / 3.0
						var _cen_rad := (radials[ia] + radials[ib] + radials[ic]) / 3.0
						var _is_flap := _flap > 0.0 and _cen_along < -_flap and _cen_rad > _flaprad
						if _nb < _bh and not _root_far and not _is_flap:
							nidx.append(ia)
							nidx.append(ib)
							nidx.append(ic)
						ti += 3
					if nidx.size() >= 3:
						arr[Mesh.ARRAY_INDEX] = nidx
				else:
					arr[Mesh.ARRAY_INDEX] = src_idx
			arr[Mesh.ARRAY_VERTEX] = outv
			spack["cur"] = outv
			if not outn.is_empty():
				arr[Mesh.ARRAY_NORMAL] = outn
			rebuilt.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			rebuilt.surface_set_material(rebuilt.get_surface_count() - 1, mesh.surface_get_material(si))
		mi.mesh = rebuilt
		for ghost in _xray_ghosts:
			if is_instance_valid(ghost) and ghost.get_parent() == mi.get_parent() \
					and int(ghost.get_meta("xray_source_id", 0)) == mi.get_instance_id():
				(ghost as MeshInstance3D).mesh = rebuilt
		for shell in _saliva_shells:
			if is_instance_valid(shell) and shell.get_parent() == mi.get_parent() \
					and int(shell.get_meta("saliva_source_id", 0)) == mi.get_instance_id():
				(shell as MeshInstance3D).mesh = rebuilt
	if _e_probe and canal_depth > 0.09:
		var _keys := _bins.keys()
		_keys.sort()
		for _bk in _keys:
			print("BIN along_mm=", _bk * 10, " n=", _bins[_bk][0], " rmax_mm=", snapped(float(_bins[_bk][1]) * 1000.0, 1), " balls=", _bins[_bk][2], " dom0=", _bins[_bk][3], " cen_side_mm=", snapped(float(_bins[_bk][4]) / maxf(float(_bins[_bk][6]), 1.0) * 1000.0, 1), " cen_up_mm=", snapped(float(_bins[_bk][5]) / maxf(float(_bins[_bk][6]), 1.0) * 1000.0, 1), " side_range_mm=", snapped(float(_bins[_bk][7]) * 1000.0, 1), "/", snapped(float(_bins[_bk][8]) * 1000.0, 1), " up_range_mm=", snapped(float(_bins[_bk][9]) * 1000.0, 1), "/", snapped(float(_bins[_bk][10]) * 1000.0, 1))
	_blow_compression_mm = max_mm
	if has_meta("seal_log"):
		print("[curva] desloc_mm ", snapped(max_mm, 0.1), " dobra_deg ", snapped(_curve_deg(canal_depth), 0.1), " profundidade_mm ", snapped(canal_depth * 1000.0, 0.1))


## Mecanismo unico das duas poses blow (padronizacao 2026-12-22):
## a blow herdada ainda usava a compressao antiga (frac ate
## 0,50+0,26 no trecho inserido: massa sumindo sem bojo, o defeito
## que a conservacao de massa proibiu). Agora blow e blow_grossa
## usam a mesma curva gelatinosa + perfil de volume conservado;
## a dose segue a profundidade medida de cada pose e a dobra da
## blow e escalada em _curve_deg (curva cheia expunha a glande).
func _blow_compress_piece(fr: Dictionary, canal_depth: float) -> void:
	if _penis == null or _penis_skeleton == null:
		return
	_blow_curve_piece(fr, canal_depth)



func _blow_pin_ring() -> void:
	_blow_snapshot()
	if _blow_snap.is_empty() or _model == null:
		return
	# Mecanismo (2026-12-24 wall8): a telemetria lia a malha JA
	# deformada pelo drive anterior (curva+secao rodada+centrada+
	# bojo), realimentando o raio: shaft_r 28,1 mm no drive 1 ->
	# 38,5 no 20 (haste real ~29,8), abertura/tubo/coluna dosados
	# p/ uma haste que nao existe. Raio vem da peca ORIGINAL
	# skinada (snapshot, estavel); a cavidade/bochecha mede a secao
	# deformada DESTE drive depois da curva. O frame da curva fica
	# na leitura deformada: trocar a origem p/ snapshot desloca o
	# along +19,6 mm e quebra a calibragem da curva (folha wall8
	# perfil: disco sob a mandibula) -- SNAP_FRAME=1 reproduz.
	# SNAP_MEASURE=0 volta a leitura realimentada inteira.
	var snap_measure := OS.get_environment("SNAP_MEASURE") != "0"
	var piece := _blow_piece_verts_snap() \
		if snap_measure and OS.get_environment("SNAP_FRAME") == "1" \
		else _blow_piece_verts()
	if piece.size() < 8:
		piece = _blow_piece_verts()
	var lips := _blow_lips_snapshot()
	if piece.size() < 8 or lips.size() < 8:
		return
	var fr := _blow_frame_basis(piece, lips)
	# 0.0.5ie telemetria: raio p50 da haste no plano labial alimenta
	# a fisica (constante 48 mm era o diametro usado como raio:
	# abertura alvo 93 mm saturada contra diametro real ~51 mm).
	var _tel_piece := _blow_piece_verts_snap() if snap_measure else piece
	if _tel_piece.size() < 8:
		_tel_piece = piece
	var _tel_rads: Array = []
	for _pv in _tel_piece:
		var _al: float = (_pv - (fr["lip_c"] as Vector3)).dot(fr["axis"])
		if absf(_al) < 0.012:
			_tel_rads.append(((_pv - (fr["lip_c"] as Vector3)) - (fr["axis"] as Vector3) * _al).length())
	if _tel_rads.size() > 8:
		_tel_rads.sort()
		var _r_meas: float = float(_tel_rads[_tel_rads.size() / 2]) * (float(OS.get_environment("PIECE_DIAM")) if OS.get_environment("PIECE_DIAM") != "" else 0.7) # migra-v45: raio medido acompanha o diametro 70%
		_mouth_shaft_r_m = _r_meas if _mouth_shaft_r_m <= 0.005 else lerpf(_mouth_shaft_r_m, _r_meas, 0.35)
	var rads := _blow_shaft_bins(piece, fr)
	var rads_cache := {0: rads}
	var axis: Vector3 = fr["axis"]
	var origin: Vector3 = fr["origin"]
	var side: Vector3 = fr["side"]
	var upv: Vector3 = fr["up"]
	var lip_c: Vector3 = fr["lip_c"]
	var margin := 0.0012
	# Coleta do canal em repouso ANTES do flush deformar o tubo:
	# a mira calibrada le entrada/eixo dessa coleta (remover a
	# chamada "inutil" mudava o eixo e a folha inteira, perf).
	_canal_skin_target("garganta")
	var canal_depth := float(_canal_state.get("depth", 0.04))
	_blow_compress_piece(fr, canal_depth)
	if snap_measure:
		# Cobertura/cavidade sobre a secao deformada deste drive:
		# linha central e raio da secao rodada/centrada real, sem
		# atraso de um quadro nem deriva acumulada.
		var piece_def := _blow_piece_verts()
		if piece_def.size() >= 8:
			piece = piece_def
			rads = _blow_shaft_bins(piece, fr)
			rads_cache = {0: rads}
	var cl_shared := _blow_centerline(piece, fr)
	_blow_cl_cache = cl_shared
	var n_pin := 0
	var n_cheek := 0
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var id := mi.get_instance_id()
		if not _blow_snap.has(id) or mi.skin == null:
			continue
		var head_b := -1
		for bb in mi.skin.get_bind_count():
			if mi.skin.get_bind_name(bb) == "DEF-spine.006":
				head_b = bb
				break
		if head_b < 0:
			continue
		var xf := _bind_xf(mi, _skeleton)
		if head_b >= xf.size():
			continue
		var head_xf: Transform3D = xf[head_b]
		var pack: Dictionary = _blow_snap[id]
		for s in pack.keys():
			var mat_name := String(pack[s]["mat"])
			var is_lip := mat_name == "skin.lips"
			var is_canal := mat_name == "canal.garganta"
			var src: PackedVector3Array = pack[s]["v"]
			# Perf S25: face/coluna nao mutam bones/weights; so
			# labio/lingua (reweight p/ cabeca) duplicam.
			var _mut_bw := mat_name == "skin.lips" or mat_name == "tongue" or mat_name == "canal.garganta"
			var bones: PackedInt32Array = (pack[s]["b"] as PackedInt32Array).duplicate() if _mut_bw else pack[s]["b"]
			var weights: PackedFloat32Array = (pack[s]["w"] as PackedFloat32Array).duplicate() if _mut_bw else pack[s]["w"]
			if src.is_empty() or bones.is_empty():
				continue
			var per := bones.size() / src.size()
			# Lucas 2026-12-16: nao alterar o rosto p/ caber a peca.
			# Cavidade so labio/lingua; face/boca/dentes intocados,
			# garganta (canal) alarga por dentro no pin abaixo.
			var is_cavity_mat := mat_name == "tongue" or mat_name == "skin.lips" or mat_name == "skin.face.003" # loop9: bochecha propria acompanha o selo
			if is_cavity_mat and _is_blow_pose():
				var cav := _blow_cavity(src, bones, weights, per, pack[s]["idx"], pack[s]["adj"], pack[s].get("n0", PackedVector3Array()), mi.skin, head_b, head_xf, xf, fr, rads_cache, piece, mat_name, cl_shared, pack[s])
				if not _blow_over.has(id):
					_blow_over[id] = {}
				_blow_over[id][int(s)] = {"v": cav["v"], "n": cav["n"], "nupd": cav.get("nupd", PackedInt32Array())}
				if not _blow_bw.has(id):
					_blow_bw[id] = {}
				_blow_bw[id][int(s)] = {"b": cav["b"], "w": cav["w"]}
				n_pin += int(cav["n_pin"])
				continue
			if mat_name == "mouth" or mat_name == "teeth.002":
				# Interior da boca nao acompanha a peca grande e vazava
				# placa rosa/branca pela bochecha/nuca com o rosto
				# preservado: esconde so nesta pose, rosto intocado.
				if _is_blow_pose() and mi.get_surface_override_material(int(s)) == null:
					var hide := StandardMaterial3D.new()
					hide.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
					hide.albedo_color = Color(0, 0, 0, 0)
					hide.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
					mi.set_surface_override_material(int(s), hide)
				continue
			if mat_name == "tongue":
				continue
			if mat_name == "skin.001":
				# Pescoco/peito acompanham a coluna inserida (Lucas
				# 2026-12-24): sonda sem skin.001 mostra a coluna
				# descendo fora do volume do pescoco fino -- a pele
				# nao abria, so cobria por sorte de angulo. Campo de
				# contato runtime empurra a pele p/ fora da curva da
				# garganta com bojo compensatorio, deep-gated
				# (retirada/neutra limpas). COL_SKIN=0 volta.
				if _is_blow_pose() and OS.get_environment("COL_SKIN") != "0":
					var col := _blow_column_skin(src, bones, weights, per, pack[s]["idx"], pack[s]["adj"], pack[s].get("n0", PackedVector3Array()), xf, fr, canal_depth, pack[s])
					if not col.is_empty():
						if not _blow_over.has(id):
							_blow_over[id] = {}
						_blow_over[id][int(s)] = {"v": col["v"], "n": col["n"], "nupd": col.get("nupd", PackedInt32Array())}
						n_pin += int(col["n_pin"])
				continue
			if _is_blow_pose() and not is_lip and not is_canal:
				continue # rosto preservado: so labio sela e canal alarga
			var outv := src.duplicate()
			for vi in outv.size():
				var world := _blow_skin_one(outv[vi], bones, weights, per, vi, xf)
				if is_canal:
					# Tubo fino centrado na peca: cada vertice do tubo
					# autorado vai p/ o anel ao redor da linha central
					# real da haste (curvada inserida), na profundidade
					# de repouso dele; depois da ponta a linha central
					# curva p/ baixo pelo pescoco e o raio afina.
					var cdef: Dictionary = InternalAnatomy.CANALS["garganta"]
					var entry_rest: Vector3 = cdef["entry"]
					var axis_rest: Vector3 = (cdef["axis"] as Vector3).normalized()
					var s_rest := clampf((src[vi] - entry_rest).dot(axis_rest), 0.0, 0.240)
					var center: Vector3
					var tube_r: float
					# Ref 5e: a garganta alarga por dentro conforme a
					# profundidade — folga fina na rasa, abrindo ate
					# ~6 mm no fundo do engasgo (era 0,6-2,0 mm fixo).
					var widen := 0.0008 + 0.0160 * _phys_value("throat_widen", pow(clampf(canal_depth / 0.060, 0.0, 1.0), 1.15)) # 0.0.5ca canal fisico alarga a garganta
					# Entrada recolhida atras dos labios e tubo comprimido
					# ao longo do eixo: o anel de entrada no plano da boca
					# lia balao magenta no palco e a cauda autorada (240 mm)
					# virava aba pontuda atras do pescoco no perfil.
					# Lucas 2026-12-17 (raio-X): a parede nao esticava
					# ao tamanho da peca nem tinha comprimento — tubo
					# comprimido (0,85x ate 85 mm, cauda 0,14x) acabava
					# aos 88 mm com a ponta a 142 mm. Agora acompanha a
					# profundidade real e segue alem da ponta afinando.
					# 0.0.5ft gap raio-X preso na garota: centro do tubo
					# ancorado na boca dela (lip_c + eixo + queda p/
					# pescoco), nao na linha central da peca — bins da
					# peca faziam tubo/gap deslizarem junto na retirada.
					# Raio autorado da garganta; so estica por contato
					# onde a peca esta inserida (s < profundidade).
					var prof_r := 0.052
					var prof: Array = cdef["radius"]
					for pi in range(prof.size() - 1):
						var p0: Array = prof[pi]
						var p1: Array = prof[pi + 1]
						var u := s_rest / 0.240
						if u >= float(p0[0]) and u <= float(p1[0]):
							prof_r = lerpf(float(p0[1]), float(p1[1]), (u - float(p0[0])) / maxf(float(p1[0]) - float(p0[0]), 0.001))
					# Centro ancorado nela (2026-12-22): curva da garganta
					# a partir dos labios (boca -> faringe -> pescoco), a
					# mesma anatomia que a peca gelatinosa segue por
					# contato. Antes o centro ia reto ate along 135 mm
					# caindo 110 mm em diagonal pelo peito, longe da peca
					# e da garganta. Raio estica por contato onde a peca
					# esta inserida; depois da ponta afina descendo.
					var tcurve := _garganta_curve(s_rest, 0.151)
					var tube_phi := float(tcurve[2])
					center = lip_c + axis * (float(tcurve[0]) - 0.002) - upv * (float(tcurve[1]) + 0.009) - side * 0.006
					if s_rest <= 0.140:
						var contact_frac := smoothstep(0.010, -0.010, s_rest - canal_depth)
						var shaft_r := _mouth_shaft_r_m if _mouth_shaft_r_m > 0.005 else 0.028
						var stretch := maxf(shaft_r + 0.004 - prof_r * 0.60, 0.0) * contact_frac
						# Garganta vazia relaxa (2026-12-22): sem contato
						# alem da ponta o tubo mantinha raio de esticado
						# (~60 mm de diametro) e lia placa rosa descendo
						# vazia na retirada. Repouso = fracao fina do
						# perfil autorado; contato estica ao diametro da
						# peca como antes. Centro segue ancorado nela.
						var rest_env := OS.get_environment("TUBE_REST")
						var rest_frac := float(rest_env) if rest_env != "" else 0.30
						var stretched_r := prof_r * 0.60 + stretch + widen * contact_frac
						tube_r = lerpf(prof_r * rest_frac, stretched_r, contact_frac)
						tube_r *= 0.55 + 0.45 * smoothstep(0.0, 0.050, s_rest)
					else:
						var d := s_rest - 0.140
						var tail_env := OS.get_environment("TUBE_REST")
						var tail_frac := float(tail_env) if tail_env != "" else 0.30
						var tail_start := lerpf(0.034 * tail_frac / 0.60, 0.034, smoothstep(0.060, 0.140, canal_depth))
						tube_r = lerpf(tail_start, 0.006, clampf(d / 0.100, 0.0, 1.0))
					# Angulo do anel preservado do tubo original: radial
					# em relacao ao centro autorado na mesma profundidade.
					# Angulo do anel no repouso do tubo (topologia
					# preservada, sem aba pontuda do centro autorado).
					var rel_rest: Vector3 = src[vi] - entry_rest
					var radial_rest: Vector3 = rel_rest - axis_rest * rel_rest.dot(axis_rest)
					var up_rest := Vector3.RIGHT.cross(axis_rest).normalized()
					var dx := 0.0
					var dy := -1.0
					if radial_rest.length() > 0.002:
						var rn := radial_rest.normalized()
						dx = rn.dot(Vector3.RIGHT)
						dy = rn.dot(up_rest)
					# Garganta oval, nao circulo: topo achatado p/ nao
					# subir ao olho no raio-X (raio da haste grossa +
					# folga punha o topo do anel na altura do olho);
					# fundo mantem volume acompanhando a peca.
					# Oval largo que estica ao diametro da peca (era
					# x0,50/y0,26-0,30: parede a 14-19 mm da linha
					# central contra haste r~50 mm, dentro da peca).
					# Topo segue mais achatado p/ nao subir ao olho.
					var _try_env := OS.get_environment("TUBE_RY")
					var ry := tube_r * ((float(_try_env) if _try_env != "" else 0.98) if dy > 0.0 else 1.05)
					var ring_up := upv * cos(tube_phi) + axis * sin(tube_phi)
					var goal_c := center + side * dx * tube_r * 1.0 + ring_up * dy * ry
					outv[vi] = head_xf.affine_inverse() * goal_c
					var kc: int = 0
					while kc < per:
						bones[vi * per + kc] = head_b if kc == 0 else bones[vi * per + kc]
						weights[vi * per + kc] = 1.0 if kc == 0 else 0.0
						kc += 1
					n_pin += 1
					continue
				var rel: Vector3 = world - origin
				var along := rel.dot(axis)
				# Banda larga: labio interno/bochecha fora dos +-40 mm
				# antigos furavam no pico aberto (13,2 mm). Canal pinado
				# ao longo da profundidade: tubo estica ao diametro local.
				if is_canal:
					if along < -0.05 or along > 0.19:
						continue
				elif absf(along) > 0.075:
					continue
				if not is_lip and not is_canal:
					# blow_grossa: cavidade da boca autorada p/ a grossura —
					# verts da face mais fundo dentro do raio da haste sao
					# empurrados ao anel (antes so bochecha a <=16 mm do
					# anel; o interior cruzava a haste ~13 mm em toda fase).
					var face_dist := 0.09 if _pose_id == "blow_grossa" else 0.07
					if world.distance_to(lip_c) > face_dist:
						continue
					if _blow_eye_w(bones, weights, per, vi, mi.skin):
						continue
				var radial := rel - axis * along
				var r := radial.length()
				if r < 0.002:
					if not is_lip:
						continue
					radial = -upv
					r = 0.002
				var ang := atan2(radial.dot(upv), radial.dot(side))
				var ia := clampi(int(floor((ang + PI) / TAU * 16.0)), 0, 15)
				var bucket := int(round(along / 0.02))
				if not rads_cache.has(bucket):
					rads_cache[bucket] = _blow_shaft_bins(piece, fr, float(bucket) * 0.02)
				var goal_r: float = float((rads_cache[bucket] as Array)[ia]) + margin
				if goal_r < 0.01:
					continue
				var target_r := r
				var do_pin := false
				# Empurra para fora ate o anel: labio sela, bochecha enche
				# ao redor da haste, tubo estica. Nada e puxado para dentro
				# (o pull antigo da bochecha aumentava o cruzamento).
				var seal_r := goal_r + (0.010 if is_canal else (0.0030 if is_lip else 0.006))
				if is_lip or is_canal:
					if r < seal_r:
						target_r = seal_r
						do_pin = true
				elif _blow_cheek(bones, weights, per, vi, mi.skin) and r >= goal_r - (0.040 if _pose_id == "blow_grossa" else 0.016) and r < seal_r:
					# Bochecha so perto do anel: empurrar a face inteira
					# estica triangulos sobre a haste e cria cruzamento novo.
					target_r = seal_r
					do_pin = true
					n_cheek += 1
				if not do_pin:
					continue
				var goal := origin + axis * along + radial / r * target_r
				if goal.distance_to(world) > 0.30:
					continue
				outv[vi] = head_xf.affine_inverse() * goal
				var kk: int = 0
				while kk < per:
					if kk == 0:
						bones[vi * per] = head_b
						weights[vi * per] = 1.0
					else:
						weights[vi * per + kk] = 0.0
					kk += 1
				n_pin += 1
			if not _blow_over.has(id):
				_blow_over[id] = {}
			_blow_over[id][int(s)] = outv
			if not _blow_bw.has(id):
				_blow_bw[id] = {}
			_blow_bw[id][int(s)] = {"b": bones, "w": weights}
	_blow_flush()
	_update_lip_ring(fr, rads)
	if has_meta("seal_log"):
		_blow_log_gap(rads, fr, n_pin, n_cheek)



## Linha central da haste por fatia ao longo do eixo: centroide dos
## vertices da peca + raio maximo da fatia. A haste dobra inserida
## (segue a garganta); tubo reto ao redor do eixo reto cruzava a parede
## da meia no fundo, onde o centro real ja desviou do eixo.
func _blow_centerline(piece: PackedVector3Array, fr: Dictionary) -> Array:
	var axis: Vector3 = fr["axis"]
	var origin: Vector3 = fr["origin"]
	var out: Array = []
	# CL_BIN_MM: meia-largura da fatia (default 20 legado). Fatia
	# larga mistura a parte dobrada interna no centroide da boca.
	# Perf S25: uma passada so (era 14 fatias x 2 varreduras da
	# peca inteira); membros por fatia na mesma ordem, centro/raio
	# identicos.
	var cl_hw := (float(OS.get_environment("CL_BIN_MM")) / 1000.0) if OS.get_environment("CL_BIN_MM") != "" else 0.02
	var members: Array = []
	var accs: Array = []
	for bi in range(-5, 9):
		members.append(PackedVector3Array())
		accs.append(Vector3.ZERO)
	for pp in piece:
		var al := (pp - origin).dot(axis)
		var bi0 := maxi(-5, int(ceil((al - cl_hw) / 0.02)))
		var bi1 := mini(8, int(floor((al + cl_hw) / 0.02)))
		for bi in range(bi0, bi1 + 1):
			(members[bi + 5] as PackedVector3Array).append(pp)
			accs[bi + 5] = (accs[bi + 5] as Vector3) + pp
	for bi in range(-5, 9):
		var a0 := float(bi) * 0.02
		var mem: PackedVector3Array = members[bi + 5]
		var center := origin + axis * a0
		if mem.size() > 8:
			center = (accs[bi + 5] as Vector3) / float(mem.size())
			center = center - axis * ((center - origin).dot(axis) - a0)
		var rads: Array = []
		for pp in mem:
			var rad := pp - center
			rad = rad - axis * rad.dot(axis)
			rads.append(rad.length())
		rads.sort()
		var r90: float = float(rads[int(float(rads.size() - 1) * 0.98)]) if not rads.is_empty() else 0.0
		out.append({"along": a0, "center": center, "radius": r90})
	return out


func _blow_cl_at(cl: Array, along: float) -> Dictionary:
	if cl.is_empty():
		return {}
	if along <= float(cl[0]["along"]):
		return cl[0]
	for i in range(cl.size() - 1):
		var a0: float = cl[i]["along"]
		var a1: float = cl[i + 1]["along"]
		if along <= a1:
			var k := (along - a0) / maxf(a1 - a0, 1e-6)
			return {"center": (cl[i]["center"] as Vector3).lerp(cl[i + 1]["center"], k),
				"radius": lerpf(float(cl[i]["radius"]), float(cl[i + 1]["radius"]), k)}
	return cl[cl.size() - 1]

## Cavidade bucal da blow_grossa: a haste (raio p50 38-61 mm, max ~68)
## dentro da malha fechada do rosto cruzava o interior ~11-15 mm em toda
## fase (2370 cruzamentos em aabb8a0). Empurrar vertice solto ao anel
## radial piorou (2410/2543 medidos): a parede atras da boca e um disco;
## vertice perto do eixo empurrado radial vira espinho e o triangulo
## esticado cruza a haste em outro lugar. Mapeamento certo e meia:
## disco -> tubo. Vertice dentro do cilindro da haste vai p/ a parede do
## tubo (r = selo) e aprofunda proporcional a (selo - r): o centro da
## parede vira fundo da cavidade atras da glande, as linhas radiais do
## disco viram linhas ao longo do tubo, sem cruzar a haste. Vertice
## mapeado fica pinado; vizinho livre difunde (bochecha enche como massa,
## ref d9988248, sem espinho de queixo). Lingua so radial: pressiona sob
## a haste. Olho nao e mapeado direto, so recebe difusao. Normais
## recalculadas da superficie deslocada.
## Envelope da coroa medido da linha central real (0.0.5fs): da
## origem fora do centro o raio inflava ~20 mm e o selo pinava
## para um envelope que a haste nao tem.
func _blow_corona_env(piece: PackedVector3Array, fr: Dictionary, cl: Array) -> float:
	var axis: Vector3 = fr["axis"]
	var origin: Vector3 = fr["origin"]
	var env_r: Array = []
	for pp in piece:
		var apl: float = (pp - origin).dot(axis)
		if apl > -0.006 and apl < 0.042:
			var at := _blow_cl_at(cl, apl)
			if at.is_empty():
				continue
			var rp: Vector3 = pp - (at["center"] as Vector3)
			rp = rp - axis * rp.dot(axis)
			env_r.append(rp.length())
	if env_r.is_empty():
		return 0.0
	env_r.sort()
	return float(env_r[int(float(env_r.size() - 1) * 0.98)])


func _blow_cavity(src: PackedVector3Array, bones: PackedInt32Array, weights: PackedFloat32Array, per: int, sidx: PackedInt32Array, adj: Array, n0: PackedVector3Array, skin: Skin, head_b: int, head_xf: Transform3D, xf: Array, fr: Dictionary, rads_cache: Dictionary, piece: PackedVector3Array, mat_name: String, cl_in: Array = [], pack_in: Dictionary = {}) -> Dictionary:
	var axis: Vector3 = fr["axis"]
	var origin: Vector3 = fr["origin"]
	var side: Vector3 = fr["side"]
	var upv: Vector3 = fr["up"]
	var lip_c: Vector3 = fr["lip_c"]
	var cl := cl_in if not cl_in.is_empty() else _blow_centerline(piece, fr)
	# R6 selo na borda externa (funda): na fase funda o plato da coroa
	# (raio ~68 mm medido) atravessa a pele do labio dos DOIS lados da
	# banda — dentro (along +9..+36) e fora (along -9..-28, onde a
	# coroa avanca alem do plano da boca): os verts alem da banda nao
	# sao pinados e a coroa cruza 12-14 tris (pior 5,3-6,6 mm, R1 §7;
	# localizado in-game na R6: al -14..-3, rad 7-42, peca 64-70).
	# Ate o fim do plato a banda do labio estende dos dois lados e o
	# selo usa o envelope local da coroa (raio da peca na profundidade
	# de chegada do vertice — a rota deep_r da R1 §11). Gate pela
	# profundidade: rasa/meio (t00/t25, 18/41 cruzamentos) ficam
	# byte-identicos; so a funda ativa. Banda ±14 mm simetrica da R1
	# era SEM gate e mediu 42/27 — pior em todas as fases.
	var deep_gate := smoothstep(0.050, 0.058, float(_canal_state.get("depth", 0.0)))
	# Bochecha acompanha o selo (Lucas: overlay e a propria bochecha
	# indo junto): avanco recolhe, retirada/succao projeta com a boca.
	var cheek_shallow := 0.0
	var cheek_suction := 0.0
	if _pose != null and _pose.has_method("engagement_fraction") and _pose.has_method("frame_for_time"):
		cheek_shallow = clampf(1.0 - float(_pose.engagement_fraction(_pose.frame_for_time(_time))), 0.0, 1.0)
		cheek_shallow = cheek_shallow * cheek_shallow * (3.0 - 2.0 * cheek_shallow)
	if _pose != null and _pose.has_method("frame_for_time") and _pose.has_method("_loop_phase"):
		var ccyc: float = float(_pose._loop_phase(_pose.frame_for_time(_time)))
		if ccyc > 0.5:
			cheek_suction = sin(TAU * (ccyc - 0.5))
	var cheek_phys := _phys_value("cheek", cheek_shallow)
	var lip_pull := _phys_value("lip_pull", 0.0)
	var cheek_follow := 0.0 # 0.0.5hv Claude: bochecha sem componente p/ frente # 0.0.5cd mandibula frente recua # 0.0.5bd bochecha cobre mandibula # 0.0.5 bochecha segue o selo fisico
	# Cobertura frontal da bochecha ao redor do flare (Lucas
	# 2026-12-25: volume redondo manda, cobertura so sem achatar):
	# a cobertura radial nao alcanca a frente do flare (disco/
	# manchas/fenda = peca atras do anel); contato projeta a
	# bochecha p/ frente (-axis) ao redor do anel, peso gaussiano
	# na distancia ao selo, gate de contato inclui a retirada
	# (45,9 mm, fora do deep_gate). Neutra intacta. COL_FWD_MM=0
	# volta.
	var _fwd_env := OS.get_environment("COL_FWD_MM")
	var col_fwd := (float(_fwd_env) if _fwd_env != "" else 10.0) / 1000.0 # varI julgada; COL_FWD_MM=0 volta
	# Perf S25: env uma vez por chamada, nao por vertice.
	var _env_col_face := OS.get_environment("COL_FACE") != "0"
	var _env_col_smooth := OS.get_environment("COL_FACE_SMOOTH") != "0"
	var _env_up_ext := OS.get_environment("COL_UP_EXT") != "0"
	var _env_fwd_down := OS.get_environment("COL_FWD_DOWN") != "0"
	var _env_gc := OS.get_environment("COL_GOAL_CAP_MM")
	var _env_pap := OS.get_environment("PAPADA_MM")
	var _env_cf_mm := OS.get_environment("COL_FACE_MM")
	var _env_cf_one := OS.get_environment("COL_FACE_ONESIDED") != "0"
	var _env_ul0 := OS.get_environment("COL_UP_LAT0_MM")
	var _env_ul1 := OS.get_environment("COL_UP_LAT1_MM")
	var _env_cb := OS.get_environment("CHEEK_BULGE_MM")
	var _pack_eye: PackedByteArray = pack_in.get("eye", PackedByteArray())
	var _pack_dom: PackedInt32Array = pack_in.get("dom", PackedInt32Array())
	var _pack_nbase: PackedVector3Array = pack_in.get("nbase", PackedVector3Array())
	var fwd_gate := smoothstep(0.028, 0.048, float(_canal_state.get("depth", 0.0)))
	var corona_env := 0.0
	if mat_name == "skin.lips" and deep_gate > 0.0:
		corona_env = _blow_corona_env(piece, fr, cl) # 0.0.5fs linha central, nao origem
	var n := src.size()
	var worlds := PackedVector3Array()
	worlds.resize(n)
	var disp := PackedVector3Array()
	disp.resize(n)
	var pinned := PackedByteArray()
	pinned.resize(n)
	var active := PackedByteArray()
	active.resize(n)
	var active_list := PackedInt32Array()
	var _pack_cand: PackedInt32Array = pack_in.get("cand", PackedInt32Array())
	var iter_list: Array = []
	if mat_name == "skin.face.003" and not _pack_cand.is_empty():
		for vi in _pack_cand:
			iter_list.append(vi)
	else:
		for vi in n:
			iter_list.append(vi)
	for vi in iter_list:
		var world := _blow_skin_one(src[vi], bones, weights, per, vi, xf)
		worlds[vi] = world
		# Lingua da malha nao pina: pinada no raio da haste (~65 mm)
		# ela saia sob o queixo como lamina rosa; a ponta geometrica
		# sob a haste ja le na rasa (loop6).
		if mat_name == "tongue" or world.distance_to(lip_c) > (0.190 if mat_name == "skin.face.003" else 0.11): # olhos23: campo ate a mandibula
			continue
		if mat_name == "skin.face.003" and ((_pack_eye[vi] == 1) if vi < _pack_eye.size() else _blow_eye_w(bones, weights, per, vi, skin)):
			continue # bochecha acompanha, olho/palpebra intactos
		# 0.0.5eo nariz de gato: difusao do campo subia do selo ate
		# entre os olhos e esticava o crease em espinho rosa (sonda:
		# fica sem pads/anel/saliva/lingua/cavidade; base sem espinho).
		# Acima do plano da boca a pele nao entra no campo.
		if mat_name == "skin.face.003" and (world - lip_c).dot(upv) > -0.028:
			# Lasca ao lado da boca (2026-12-24): pele na altura da
			# boca nem entrava no campo e a secao aparecia atraves
			# dela. Acima de -28 mm so entra quem esta DENTRO da
			# secao (cobertura abaixo); fora dela active=0 p/ a
			# difusao nao puxar crease/nariz (teto 0.0.5eo).
			# Wall8: o topo da secao deformada mede up +36,6 mm do
			# lip_c (extent along 0), mas o gate cortava em +12 --
			# o canto superior-lateral da secao furava a bochecha
			# sem cobertura (lasca). Cobertura segue o extent:
			# acima de +12 so entra pele LATERAL (|lat|>12 mm,
			# bochecha; linha media/nariz/crease fora, olho ja
			# excluido por peso) ate o topo da secao + margem.
			# COL_UP_EXT=0 volta ao corte em +12.
			var _up_rel0 := (world - lip_c).dot(upv)
			var _lat0 := absf((world - lip_c).dot(side))
			var _up_ext := _env_up_ext \
				and deep_gate > 0.0 and _up_rel0 < 0.045 and _lat0 > 0.012
			if not _env_col_face \
					or (_up_rel0 > 0.012 and not _up_ext):
				continue
		var rel: Vector3 = world - origin
		var along := rel.dot(axis)
		# Labio so perto da boca: banda larga esticava o punho p/ fora;
		# +/-9 mm (medido: +/-14 mm piorava o selo em todas as fases,
		# 42/27 contra 18-20/14 cruzamentos; +/-6 mm deixava a borda
		# externa cruzar na rasa, 48/46).
		var along_min := (-0.009 - 0.030 * deep_gate) if mat_name == "skin.lips" else (-0.02 if mat_name == "tongue" else -0.05)
		var along_max := (0.009 + 0.029 * deep_gate) if mat_name == "skin.lips" else (0.06 if mat_name == "tongue" else 0.10)
		if along < along_min or along > along_max:
			continue
		active[vi] = 1
		active_list.append(vi)
		var at := _blow_cl_at(cl, along)
		if at.is_empty():
			continue
		var center: Vector3 = at["center"]
		var radial := world - center
		radial = radial - axis * radial.dot(axis)
		var r := radial.length()
		var goal_r: float = float(at["radius"])
		if goal_r < 0.01:
			continue
		# Labio/lingua encostam na haste (anel selado, ref d9988248);
		# parede/bochecha/dentes mantem folga p/ nao recriar cruzamento,
		# e a folga da parede abre com a profundidade (garganta alarga
		# por dentro, ref 5e).
		var deep_frac := clampf(float(_canal_state.get("depth", 0.0)) / 0.060, 0.0, 1.0)
		var seal_off := 0.0015 if mat_name == "skin.lips" else (0.0040 if mat_name == "tongue" else 0.010 + 0.003 * deep_frac)
		var seal_r := goal_r + seal_off
		# R6: na funda o selo do labio nao fica abaixo do envelope da
		# coroa (o plato ~68 mm atravessava a pele interna pinada a
		# ~60 mm — pior 5,3-6,6 mm medido na R1).
		if mat_name == "skin.lips" and corona_env > 0.0:
			seal_r = maxf(seal_r, corona_env + 0.0015)
		# Cobertura da bochecha: goal_r da centerline (p98 da fatia
		# +-20 mm, peca dobrada+raiz) infla p/ 90+ mm; disp pedido
		# ~78 mm cortado no teto de 30 mm da pele = cunha marrom ao
		# lado do anel. Teto = shaft_r medido da peca fonte (wall8);
		# COL_GOAL_CAP_MM=0 volta, =N sobrescreve em mm.
		var _gc_env := _env_gc
		if mat_name == "skin.face.003" and _gc_env != "0":
			var _gc := (float(_gc_env) / 1000.0) if _gc_env != "" else _mouth_shaft_r_m
			if _gc > 0.005:
				seal_r = minf(seal_r, _gc + seal_off)
		if mat_name == "skin.face.003" and (world - lip_c).dot(upv) > -0.028 and r >= seal_r + 0.025:
			active[vi] = 0 # acima da boca e fora da secao: sem campo nem difusao
			continue
		# Papada alarga acompanhando a coluna (Lucas 2026-12-24):
		# massa sob a mandibula abre p/ fora/baixo ao redor do
		# trecho inserido (profundidade manda, runtime), peca
		# contida dentro dela; queixo/rosto intactos, sem avancar.
		# PAPADA_MM=0 volta.
		var _pap_env := _env_pap
		var _pap := (float(_pap_env) / 1000.0) if _pap_env != "" else 0.007 # ganho-alto: papada metade, sem massa pontuda sob mandibula; PAPADA_MM=0 volta
		var _pap_w := 0.0
		if mat_name == "skin.face.003" and _pap > 0.0 and rel.dot(upv) < -0.020:
			_pap_w = deep_gate * (1.0 - smoothstep(0.030, 0.110, world.distance_to(lip_c))) \
				* smoothstep(-0.020, -0.045, rel.dot(upv))
		var _cf_smooth := _env_col_smooth
		var _up_rel_face := (world - lip_c).dot(upv)
		var _pap_disp := Vector3.ZERO
		if _pap_w > 0.0:
			var _plat: float = radial.dot(side)
			# Rampa suave na linha media (sem rasgo por signf).
			var _pslat := clampf(_plat / 0.022, -1.0, 1.0) if _cf_smooth else signf(_plat)
			_pap_disp = (side * _pslat * 0.85 - upv * 0.55).normalized() * _pap * _pap_w
		if mat_name == "skin.face.003" and r < seal_r + 0.003: # olhos23: exclusao larga matava a bochecha (haste grossa)
			if _pap_w > 0.0 and (not _cf_smooth or _up_rel_face <= -0.028):
				disp[vi] = _pap_disp
				pinned[vi] = 1
			elif _env_col_face and (deep_gate > 0.0 or col_fwd > 0.0) and along > -0.030:
				# Bochecha cobre a secao (Lucas 2026-12-24, lasca
				# marrom ao lado da boca): vert de pele dentro do
				# raio da coluna era excluido e a peca aparecia
				# atraves da bochecha. Envelope C1 (COL_FACE_SMOOTH)
				# elimina o rasgo de 60 mm na linha media e os degraus
				# em up/along/r (flips 209->58 na malha da fonte).
				# COL_FACE=0 volta a exclusao; COL_FACE_SMOOTH=0 volta a37572a.
				var _cf_env := _env_cf_mm
				var _cf := (float(_cf_env) if _cf_env != "" else 0.0) / 1000.0 # round11: cobertura sem sugar p/ dentro da haste; COL_FACE_MM=-9 volta
				var _cf_onesided := _env_cf_one # round11: padrao facelab r6 contato.gdshaderinc:59 (so empurra p/ fora); COL_FACE_ONESIDED=0 volta
				if _cf_smooth:
					var _r_in := smoothstep(0.004, 0.018, r)
					var _cdir := radial / r if r > 0.004 else -upv
					# Fade up so protege a linha media (crease/nariz):
					# bochecha lateral cobre ate o topo da secao.
					var _up_f := 1.0 - smoothstep(-0.016, 0.012, _up_rel_face)
					if _env_up_ext:
						# Lasca 2026-12-24: resgate lateral 12->28 mm deixava
						# bochecha lat 16/up +5 com 20% do push (r final 22
						# vs haste 29,7). Rampa 8->18: linha media/nariz
						# protegidos, bochecha cobre. COL_UP_LAT0/1_MM
						# dosam; 12/28 volta.
						var _ul0 := _env_ul0
						var _ul1 := _env_ul1
						_up_f = maxf(_up_f, smoothstep((float(_ul0) if _ul0 != "" else 8.0) / 1000.0, (float(_ul1) if _ul1 != "" else 18.0) / 1000.0, absf(radial.dot(side))))
					var _al_f := smoothstep(-0.030, -0.002, along) * (1.0 - smoothstep(0.075, 0.100, along))
					var _cf_push := maxf(0.0, seal_r + _cf - r) if _cf_onesided else (seal_r + _cf - r)
					disp[vi] = _cdir * _cf_push * deep_gate * _up_f * _al_f * _r_in + _pap_disp \
						- axis * col_fwd * fwd_gate * _up_f * _al_f * _r_in * (smoothstep(-0.034, -0.020, _up_rel_face) if _env_fwd_down else 1.0) \
						* exp(-pow((r - seal_r) / 0.034, 2.0))
					pinned[vi] = 1 if _r_in > 0.5 else 0
				else:
					var _cdir := radial / r if r > 0.004 else (side * signf(radial.dot(side)) if absf(radial.dot(side)) > 0.001 else -upv)
					disp[vi] = _cdir * (seal_r + _cf - r) * deep_gate + _pap_disp
					pinned[vi] = 1
			else:
				active[vi] = 0 # loop8: fora da difusao (puxava aba pontuda marrom na funda; 0.0.5bc pin virou aba pontuda, rejeitado)
			continue
		if _cf_smooth and mat_name == "skin.face.003" and _env_col_face and (deep_gate > 0.0 or col_fwd > 0.0) and _up_rel_face > -0.028 and r < seal_r + 0.025 and along > -0.030:
			var _cf_env2 := _env_cf_mm
			var _cf2 := (float(_cf_env2) if _cf_env2 != "" else 0.0) / 1000.0
			var _cf2_eff := maxf(0.0, _cf2) if _env_cf_one else _cf2
			var _cdir2 := radial / r if r > 0.004 else -upv
			var _up_f2 := 1.0 - smoothstep(-0.016, 0.012, _up_rel_face)
			if _env_up_ext:
				var _ul0b := _env_ul0
				var _ul1b := _env_ul1
				_up_f2 = maxf(_up_f2, smoothstep((float(_ul0b) if _ul0b != "" else 8.0) / 1000.0, (float(_ul1b) if _ul1b != "" else 18.0) / 1000.0, absf(radial.dot(side))))
			var _al_f2 := smoothstep(-0.030, -0.002, along) * (1.0 - smoothstep(0.075, 0.100, along))
			var _r_out := 1.0 - smoothstep(seal_r + 0.003, seal_r + 0.025, r)
			disp[vi] = _cdir2 * _cf2_eff * deep_gate * _up_f2 * _al_f2 * _r_out + _pap_disp \
				- axis * col_fwd * fwd_gate * _up_f2 * _al_f2 * _r_out * (smoothstep(-0.034, -0.020, _up_rel_face) if _env_fwd_down else 1.0) \
				* exp(-pow((r - seal_r) / 0.034, 2.0))
			pinned[vi] = 1
			continue
		if r >= seal_r:
			# Bochecha cheia da referencia: massa ao redor da haste
			# empurrada p/ fora com queda suave (nao so o tubo da
			# cavidade). So face, perto da boca, sem olho (distancia
			# ao lip_c ja limita a 0,20 m; along limita a banda).
			if mat_name == "skin.face.003" and r < seal_r + 0.095 \
					and along > -0.07 and along < 0.14 and r > 0.004 and rel.dot(upv) < -0.025: # 0.0.5cd campo mais abaixo, fio nariz menor # 0.0.5bq campo abaixo da boca: fio vermelho nariz era crease do campo
				var fall := 1.0 - smoothstep(0.012, 0.075, world.distance_to(lip_c)) # olhos23: queda pela distancia a boca, chega na silhueta
				var _cb_env := _env_cb
				# ganho-alto: bulge 7,5->3 mm, bochecha nao vira hamster
				var bulge := ((float(_cb_env) / 1000.0) if _cb_env != "" else 0.003) * lerpf(0.55, 1.0, clampf(cheek_phys, 0.0, 1.0)) - 0.007 * cheek_suction
				var lat: float = radial.dot(side)
				# olhos31: mandibula/bochecha estreitam p/ o eixo, boca segue selada
				var taper: float = 0.006 * fall * smoothstep(0.020, 0.120, absf(lat)) # malha38: taper suave, sem degrau na bochecha
				var chin_gate := smoothstep(-0.095, -0.045, rel.dot(upv))
				disp[vi] = ((radial / r - upv * 1.0) * bulge + axis * cheek_follow) * fall * chin_gate - side * signf(lat) * taper * chin_gate + _pap_disp \
					- axis * col_fwd * fwd_gate * fall * chin_gate * (smoothstep(-0.034, -0.020, rel.dot(upv)) if _env_fwd_down else 1.0) \
					* exp(-pow((r - seal_r) / 0.034, 2.0))
				pinned[vi] = 1 # olhos23: difusao achatava o bulge, silhueta nao seguia
			continue
		var dir := radial / r if r > 0.004 else -upv
		if mat_name == "tongue" and dir.dot(upv) > -0.15:
			active[vi] = 0
			continue # lingua so pressiona por baixo, nao vira punho
		var target: Vector3
		if mat_name == "tongue" or mat_name == "skin.lips" or along > 0.085:
			# Lingua pressiona sob a haste; parede ja funda so abre caminho.
			target = center + dir * seal_r
		else:
			# Meia: parede do tubo seguindo a curva + fundo atras da glande.
			var deep := along + (seal_r - r) * 3.0
			var at_deep := _blow_cl_at(cl, deep)
			var c_deep: Vector3 = at_deep["center"] if not at_deep.is_empty() else center + axis * (deep - along)
			target = c_deep + dir * seal_r
		disp[vi] = target - world
		if mat_name == "skin.lips":
			disp[vi] -= axis * (0.001 * lip_pull) # 0.0.5hv projecao labial teto Claude 1mm
		pinned[vi] = 1
	for _it in 14: # loopdc B: difusao longa suaviza aba do labio
		var nd := disp.duplicate()
		for vi in active_list: # perf S25: so ativos (inativos nao mudam)
			if active[vi] == 0 or pinned[vi] == 1:
				continue
			var nb: PackedInt32Array = adj[vi] if vi < adj.size() else PackedInt32Array()
			if nb.is_empty():
				continue
			var acc := Vector3.ZERO
			for vj in nb:
				acc += disp[vj]
			nd[vi] = disp[vi] * 0.25 + (acc / float(nb.size())) * 0.75
		disp = nd
	var outv := src.duplicate()
	var n_pin := 0
	var displaced := PackedInt32Array()
	var inv := head_xf.affine_inverse()
	var disp_cap := 0.011 if mat_name == "skin.lips" else ((0.030 if _env_col_face else 0.020) if mat_name == "skin.face.003" else 0.018)
	for vi in active_list: # perf S25: disp so existe em ativo
		if disp[vi].length() < 0.0005:
			continue
		if disp[vi].length() > 0.35:
			disp[vi] = disp[vi].normalized() * 0.35
		if disp[vi].length() > disp_cap:
			disp[vi] = disp[vi].normalized() * disp_cap
		if mat_name == "skin.face.003":
			# Bochecha: delta no repouso pelo osso dominante, pesos
			# originais intactos (reweight p/ cabeca amassava, candD).
			var dom: int = _pack_dom[vi] if vi < _pack_dom.size() else 0
			outv[vi] = src[vi] + (xf[dom] as Transform3D).basis.inverse() * disp[vi]
		else:
			outv[vi] = inv * (worlds[vi] + disp[vi])
			for k in per:
				if k == 0:
					bones[vi * per] = head_b
					weights[vi * per] = 1.0
				else:
					weights[vi * per + k] = 0.0
		n_pin += 1
		displaced.append(vi)
	# Perf S25: labio usa n0 (recalcular era descartado); face/
	# lingua partem da normal base do snapshot e so deslocados+
	# anel recalculam (soma de todas as faces incidentes = exato).
	var normals := PackedVector3Array()
	var upd_list := PackedInt32Array()
	if mat_name == "skin.lips" and n0.size() == n:
		normals = n0.duplicate()
	elif _pack_nbase.size() == n:
		normals = _pack_nbase.duplicate()
		if not displaced.is_empty():
			var upd := PackedByteArray()
			upd.resize(n)
			for vi in displaced:
				if upd[vi] == 0:
					upd[vi] = 1
					upd_list.append(vi)
				if vi < adj.size():
					for vj in adj[vi]:
						if upd[vj] == 0:
							upd[vj] = 1
							upd_list.append(vj)
			var sums := PackedVector3Array()
			sums.resize(n)
			for ti in range(0, sidx.size() - 2, 3):
				var a: int = sidx[ti]
				var b: int = sidx[ti + 1]
				var c: int = sidx[ti + 2]
				if a < 0 or b < 0 or c < 0 or a >= n or b >= n or c >= n:
					continue
				if upd[a] == 0 and upd[b] == 0 and upd[c] == 0:
					continue
				var fn := (outv[b] - outv[a]).cross(outv[c] - outv[a])
				if upd[a] == 1:
					sums[a] += fn
				if upd[b] == 1:
					sums[b] += fn
				if upd[c] == 1:
					sums[c] += fn
			for vi in upd_list:
				var ln := sums[vi].length()
				var nr := sums[vi] / ln if ln > 1e-9 else Vector3(0, 0, 1)
				normals[vi] = n0[vi].lerp(nr, 0.10).normalized() if mat_name == "skin.face.003" and vi < n0.size() else nr
	else:
		normals.resize(n)
		for ti in range(0, sidx.size() - 2, 3):
			var a2: int = sidx[ti]
			var b2: int = sidx[ti + 1]
			var c2: int = sidx[ti + 2]
			if a2 < 0 or b2 < 0 or c2 < 0 or a2 >= n or b2 >= n or c2 >= n:
				continue
			var fn2 := (outv[b2] - outv[a2]).cross(outv[c2] - outv[a2])
			normals[a2] += fn2
			normals[b2] += fn2
			normals[c2] += fn2
		for vi in n:
			var ln2 := normals[vi].length()
			normals[vi] = normals[vi] / ln2 if ln2 > 1e-9 else Vector3(0, 0, 1)
	return {"v": outv, "n": normals, "b": bones, "w": weights, "n_pin": n_pin, "nupd": upd_list if mat_name != "skin.lips" else PackedInt32Array()}

## Campo da coluna na pele do pescoco/peito (Lucas 2026-12-24):
## pescoco e tudo acompanham fisicamente a peca, sem clipping pra
## fora. A coluna inserida segue a curva da garganta descendo pelo
## pescoco; a pele (skin.001) dentro do raio da secao + folga e
## empurrada radialmente p/ fora dela e a faixa logo fora recebe
## bojo compensatorio (massa abre/alarga acompanhando, nao some).
## Deep-gated: so com insercao funda; retirada (46 mm) e neutra
## sem residuo. Queixo nao e skin.001 e o campo comeca 8 mm
## dentro, sem avancar nada. Disp pelo osso dominante, pesos
## intactos (reweight amassava, candD), difusao suaviza a borda.
## COL_SKIN=0 desliga; COL_FOLGA_MM/COL_BOJO_MM/COL_CAP_MM dosam.
func _blow_column_skin(src: PackedVector3Array, bones: PackedInt32Array, weights: PackedFloat32Array, per: int, sidx: PackedInt32Array, adj: Array, n0: PackedVector3Array, xf: Array, fr: Dictionary, canal_depth: float, pack_in: Dictionary = {}) -> Dictionary:
	var deep_gate := smoothstep(0.050, 0.090, canal_depth)
	if deep_gate <= 0.0:
		return {}
	var axis: Vector3 = fr["axis"]
	var side: Vector3 = fr["side"]
	var upv: Vector3 = fr["up"]
	var lip_c: Vector3 = fr["lip_c"]
	var _fol_env := OS.get_environment("COL_FOLGA_MM")
	var folga := (float(_fol_env) if _fol_env != "" else 8.0) / 1000.0
	var _bo_env := OS.get_environment("COL_BOJO_MM")
	var bojo := (float(_bo_env) if _bo_env != "" else 6.0) / 1000.0
	var _cap_env := OS.get_environment("COL_CAP_MM")
	var cap := (float(_cap_env) if _cap_env != "" else 28.0) / 1000.0
	var shaft_r := clampf(_mouth_shaft_r_m if _mouth_shaft_r_m > 0.005 else 0.030, 0.026 * (float(OS.get_environment("PIECE_DIAM")) if OS.get_environment("PIECE_DIAM") != "" else 0.7), 0.042)
	var alvo := shaft_r + folga
	# Tabela da curva: centro da coluna por comprimento de arco s.
	var tab_c := PackedVector3Array()
	var tab_t: Array = []
	var s_max := canal_depth + 0.010
	var n_tab := int(s_max / 0.005) + 1
	for ti in n_tab:
		var s := float(ti) * 0.005
		var cv := _garganta_curve(s, canal_depth)
		tab_c.append(lip_c + axis * (float(cv[0]) - 0.002) - upv * (float(cv[1]) + 0.009) - side * 0.006)
		tab_t.append(axis * cos(float(cv[2])) - upv * sin(float(cv[2])))
	var n := src.size()
	var disp := PackedVector3Array()
	disp.resize(n)
	var active := PackedByteArray()
	active.resize(n)
	var pinned := PackedByteArray()
	pinned.resize(n)
	# Perf S25: candidatos (y>=1,05) e classificacoes do snapshot;
	# env uma vez. Sem pack, varredura completa antiga.
	var _col_smooth := OS.get_environment("COL_SKIN_SMOOTH") != "0"
	var _pack_dom: PackedInt32Array = pack_in.get("dom", PackedInt32Array())
	var _pack_cand: PackedInt32Array = pack_in.get("cand", PackedInt32Array())
	var _pack_cand_tris: PackedInt32Array = pack_in.get("cand_tris", PackedInt32Array())
	var active_list := PackedInt32Array()
	var cand_list: Array = []
	if not _pack_cand.is_empty():
		for vi in _pack_cand:
			cand_list.append(vi)
	else:
		for vi in n:
			if src[vi].y >= 1.05:
				cand_list.append(vi)
	for vi in cand_list:
		var world := _blow_skin_one(src[vi], bones, weights, per, vi, xf)
		if world.distance_to(lip_c) > 0.34:
			continue
		var best_i := -1
		var best_d2 := 1e9
		for ti in n_tab:
			var d2 := world.distance_squared_to(tab_c[ti])
			if d2 < best_d2:
				best_d2 = d2
				best_i = ti
		var s_best := float(best_i) * 0.005
		if s_best < 0.008:
			continue # plano da boca/queixo intocado
		var tang: Vector3 = tab_t[best_i]
		var radial: Vector3 = world - (tab_c[best_i] as Vector3)
		radial -= tang * radial.dot(tang)
		var d := radial.length()
		if d > alvo + 0.040 or d < 0.002:
			continue
		active[vi] = 1
		active_list.append(vi)
		var dir := radial / d
		var push := 0.0
		if d < alvo:
			# Continuidade C0 em d == alvo: soma o bojo p/ nao abrir
			# degrau de 6 mm na transicao entre empurrao e bojo externo.
			push = (alvo - d) + (bojo if _col_smooth else 0.0)
			pinned[vi] = 1
		elif bojo > 0.0:
			push = bojo * (1.0 - smoothstep(alvo, alvo + 0.040, d))
		# Entrada/ponta da coluna: fade suave nos dois extremos (sem degrau s=8 mm).
		var _entry_f := smoothstep(0.008, 0.022, s_best) if _col_smooth else 1.0
		push *= deep_gate * _entry_f * (1.0 - smoothstep(canal_depth - 0.015, canal_depth + 0.010, s_best))
		if push > 0.0004:
			disp[vi] = dir * minf(push, cap)
	for _it in 10:
		var nd := disp.duplicate()
		for vi in active_list: # perf S25
			if active[vi] == 0 or pinned[vi] == 1:
				continue
			var nb: PackedInt32Array = adj[vi] if vi < adj.size() else PackedInt32Array()
			if nb.is_empty():
				continue
			var acc := Vector3.ZERO
			for vj in nb:
				acc += disp[vj]
			nd[vi] = disp[vi] * 0.30 + (acc / float(nb.size())) * 0.70
		disp = nd
	var outv := src.duplicate()
	var n_pin := 0
	var displaced := PackedInt32Array()
	for vi in active_list: # perf S25: disp so em ativo
		if disp[vi].length() < 0.0005:
			continue
		if disp[vi].length() > cap:
			disp[vi] = disp[vi].normalized() * cap
		var dom: int = _pack_dom[vi] if vi < _pack_dom.size() else 0
		outv[vi] = src[vi] + (xf[dom] as Transform3D).basis.inverse() * disp[vi]
		n_pin += 1
		displaced.append(vi)
	if n_pin == 0:
		return {}
	# Perf S25: normal so onde deslocou (sem disp = n0, como antes);
	# soma das faces candidatas incidentes ao deslocado = exato.
	var normals := n0.duplicate() if n0.size() == n else PackedVector3Array()
	if normals.size() != n:
		normals.resize(n)
	var is_disp := PackedByteArray()
	is_disp.resize(n)
	for vi in displaced:
		is_disp[vi] = 1
	var sums := PackedVector3Array()
	sums.resize(n)
	if not _pack_cand_tris.is_empty():
		for ti in _pack_cand_tris:
			var a: int = sidx[ti]
			var b: int = sidx[ti + 1]
			var c: int = sidx[ti + 2]
			if is_disp[a] == 0 and is_disp[b] == 0 and is_disp[c] == 0:
				continue
			var fn := (outv[b] - outv[a]).cross(outv[c] - outv[a])
			if is_disp[a] == 1:
				sums[a] += fn
			if is_disp[b] == 1:
				sums[b] += fn
			if is_disp[c] == 1:
				sums[c] += fn
	else:
		for ti in range(0, sidx.size() - 2, 3):
			var a2: int = sidx[ti]
			var b2: int = sidx[ti + 1]
			var c2: int = sidx[ti + 2]
			if a2 < 0 or b2 < 0 or c2 < 0 or a2 >= n or b2 >= n or c2 >= n:
				continue
			if is_disp[a2] == 0 and is_disp[b2] == 0 and is_disp[c2] == 0:
				continue
			var fn2 := (outv[b2] - outv[a2]).cross(outv[c2] - outv[a2])
			if is_disp[a2] == 1:
				sums[a2] += fn2
			if is_disp[b2] == 1:
				sums[b2] += fn2
			if is_disp[c2] == 1:
				sums[c2] += fn2
	for vi in displaced:
		var ln := sums[vi].length()
		var nr := sums[vi] / ln if ln > 1e-9 else (n0[vi] if vi < n0.size() else Vector3(0, 0, 1))
		normals[vi] = n0[vi].lerp(nr, 0.35).normalized() if vi < n0.size() else nr
	if OS.get_environment("COL_PROBE") == "1":
		print("COL n_pin=", n_pin, " alvo_mm=", alvo * 1000.0, " depth_mm=", canal_depth * 1000.0)
	return {"v": outv, "n": normals, "n_pin": n_pin, "nupd": displaced}

## Anel labial + ponta da lingua como GEOMETRIA (loop 02799cd): a
## pinagem de vertices selava em numero (labios 0 na maioria das
## fases) mas lia linha vermelha sob a haste, nao anel ao redor
## (ref d9988248: labios como anel selado acompanhando o diametro
## local, lingua por baixo pressionando, ponta visivel na fase
## rasa). Toro achatado no plano dos labios, raio = raio local da
## haste + 4 mm, e elipsoide achatado sob a haste avancando p/
## fora. Segue o frame do selo a cada quadro (desliza com o
## vaivem porque origin/axis sao do quadro). So poses orais.
func _make_unit_torus() -> ArrayMesh:
	# Labios naturais, nao toro: caminho assimetrico (arco superior
	# baixo, inferior mais fundo), tubo fino em cima e nas comissuras,
	# cheio embaixo, secao achatada contra o rosto e gradiente de cor
	# pele (borda externa) -> rosa (contato interno) por vertice.
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var idx := PackedInt32Array()
	var major := 64
	var minor := 20
	var bottom_env := OS.get_environment("RIM_BOTTOM")
	var bottom_extra := float(bottom_env) if bottom_env != "" else 0.2 # migra-v139: bottom0,2+up15,5+left1,14 circulo labial justo completo arco inferior escuro vazio topo-esquerda menor funda/media sem tubo perfil retirada centrada (bot30/up155/side75/left114/rims03/slvs08 sozinhos menores, c1/c2/c3/c5 menores, d1 bottom grosso, d2 vazio embaixo media, d3/d4 menores que c4); RIM_BOTTOM=0.1 EXT_UP_MM=14.5 V78_LEFT_R=1.10 volta # migra-v138: side-9+up14,5+bottom0,1 circulo justo haste enchendo vazio topo-esquerda menor arco inferior legivel funda/media sem tubo perfil retirada centrada (r92/left104/rd95/up145 sozinhos menores, side10/11 vazio esquerda maior funda, c2/c3/d2/d3/d5 menores); EXT_SIDE_MM=-6.5 EXT_UP_MM=13 RIM_BOTTOM=0 volta
	var tube_env := OS.get_environment("RIM_TUBE")
	var tube_s := float(tube_env) if tube_env != "" else 0.7 # 2026-12-23 bolinhas: tubo cheio lia oval rosa na funda perfil (sonda ring)
	var skin := Color(0.94, 0.72, 0.63) # malha88 boca aberta legivel no contato
	var lip := Color(0.92, 0.62, 0.58) # 0.0.5b labio palido da ref # malha38: labio palido da ref # olhos30: arco labial rosa encostado na haste # olhos28: labio rosa-palido legivel no selo (ref) # olhos21: labio pele-rosa, sem fio rosa
	var inner := Color(0.78, 0.42, 0.42) # malha88 borda interna escura: abertura le no 3D
	for i in major + 1:
		var a := TAU * float(i) / float(major)
		var ca := cos(a)
		var sa := sin(a)
		# olhos24: labio inferior nao pendura
		# olhos30: labio um pouco mais cheio no selo
		# malha38: arco fino, sem fio rosa pendurado
		# 0.0.5p: formula do tubo restaurada de verdade (comentario no meio
		# da linha anulava pow/comissura: tubo uniforme lia oval rosa);
		# massa cima/baixo, comissura fina seguindo a bochecha (contato)
		# 0.0.5r comissura mais fina seguindo bochecha, massa cima/baixo (contato)
		# 0.0.5y labio contato comissura fina seguindo bochecha
		# 0.0.5bg comissura restaurada (comentario inline anulava o termo)
		var tube := maxf(0.016, 0.038 + 0.150 * pow(absf(sa), 1.6) + bottom_extra * maxf(-sa, 0.0) - 0.085 * pow(absf(ca), 3.0)) * tube_s # 0.0.5ca massa labial cobre juncao haste/bochecha # 0.0.5bh massa labial cheia: tubo 3,5mm lia fio atras da haste
		var center := Vector3(ca * 0.94, sa * (0.98 if sa > 0.0 else 0.90), -0.12 * pow(absf(sa), 2.0)) # 0.0.5r menos laco projetado # malha88 labios superior/inferior avancam sobre a haste (contato runtime)
		var radial := Vector3(ca, sa, 0.0)
		for j in minor + 1:
			var b := TAU * float(j) / float(minor)
			var cb := cos(b)
			var sb := sin(b)
			var axial := tube * 0.95 * sb # 0.0.5p: *sb restaurado (comentario anulava)
			if sb < 0.0:
				axial *= 0.45 # achata contra o rosto, sem argola saliente
			verts.append(center + radial * (tube * cb) + Vector3(0.0, 0.0, axial))
			normals.append(Vector3(radial.x * cb, radial.y * cb, sb).normalized())
			var col := lip
			if cb > 0.35:
				col = lip.lerp(skin, smoothstep(0.35, 1.0, cb) * 0.55)
			elif cb < -0.25:
				col = lip.lerp(inner, smoothstep(-0.25, -1.0, cb))
			if sa > 0.4:
				col = col.lerp(skin, 0.12 * sa)
			elif sa < -0.25:
				col = col.lerp(skin, 0.20 * -sa) # olhos24: labio inferior pele, sem fio rosa no queixo # loop8: labio superior rosa-palido legivel # labio superior palido sobre a glande (ref: labios palidos selados)
			colors.append(col)
	for i in major:
		for j in minor:
			var a0 := i * (minor + 1) + j
			var b0 := (i + 1) * (minor + 1) + j
			idx.append_array([a0, b0, a0 + 1, b0, b0 + 1, a0 + 1])
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = normals
	arr[Mesh.ARRAY_COLOR] = colors
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh

## Manga de contato (Lucas 2026-12-23): o circulo do selo se
## desgrudava da face (vao entre rim e bochecha, haste clipando na
## parede) e o fundo da boca sumiu na contencao da funda. Sonda
## local: circulo persiste sem rim/seal/lingua/pads -- e a
## skin.lips pinada da fonte; esconder nao resolve, preencher sim.
## Cone runtime ao redor da haste: borda interna labio no contato,
## saia alargando ate entrar na bochecha (gradiente labio->pele),
## tubo interno escuro atras = fundo continuo ao redor da haste.
## Fisica de contato, nunca forma congelada; rosto/GLB intocados.
func _make_lip_sleeve() -> ArrayMesh:
	var flare := float(OS.get_environment("SLEEVE_FLARE")) if OS.get_environment("SLEEVE_FLARE") != "" else 0.92
	var length_s := float(OS.get_environment("SLEEVE_LEN")) if OS.get_environment("SLEEVE_LEN") != "" else 0.88
	var inner_s := float(OS.get_environment("SLEEVE_IN")) if OS.get_environment("SLEEVE_IN") != "" else 1.0
	var skin := Color(0.94, 0.72, 0.63)
	var lip := Color(0.90, 0.58, 0.54).lerp(Color(0.62, 0.28, 0.30), clampf(float(OS.get_environment("V66_LIPK")) if OS.get_environment("V66_LIPK") != "" else 1.0, 0.0, 1.0)) # migra-v106: lipk1+manga0,70/0,20+rim0,72/out11 arco labial escuro completo funda/media sem alvo bochecha (rim80 arco rosa maior, aim2230 vazio direita, lip74 menor); V66_LIPK=0.85 V64_R=0.62 V64_LEN=0.16 RIM_S=0.65 RIM_OUT=0.008 volta; migra-v86: manga R0,64/LEN0,14/LIPK1 circulo labial menor sem alvo na bochecha media/funda, anel legivel (far15/50 tabua fica, nosleeve boca abre mas haste passa direita); V64_R=0.88 V64_LEN=0.24 V66_LIPK=0.7 volta; v72 manga mais justa/darker arco junto a haste media/funda sem circulo bochecha (capa toco dose teto, cut apaga externa, bh2 serrilha, hand58 linhas peito); V66_LIPK=0.55 V64_R=1 volta; v71 arco labial junto a haste sem circulo rosa na bochecha media/funda (R1,26/LIPK0,85 arco enorme, nosleeve boca fechada, r0,95 menor); V66_LIPK=0.85 V64_R=1.26 volta; v66 labio legivel
	var inner := Color(0.70, 0.36, 0.36)
	# [z ao longo do eixo (negativo = p/ fora), raio, cor, peso flare]
	# Arruela quase no plano do rim alargando p/ a face (cone longo
	# ao longo do eixo lia placa/lingua pendurada sob a haste na
	# frontal -- variantes manga1-3 rejeitadas na folha).
	var skirt := [
		[-0.12, 0.80, inner, 0.0],
		[-0.05, 0.96, lip, 0.15],
		[0.03, 1.20, lip.lerp(skin, 0.5), 0.45],
		[0.15, 1.50, skin, 0.8],
		[0.36, 1.82, skin, 1.0],
	]
	if OS.get_environment("V64_SLEEVE") != "0":
		# v64: manga curta de pele/labio ao longo da haste p/ fora
		# (camera), afunilando ate encostar na haste; massa topo/base.
		var _l64 := float(OS.get_environment("V64_LEN")) if OS.get_environment("V64_LEN") != "" else 0.30 # migra-v121: manga0,88/0,30+rim0,72 arco labial completo escuro funda sem alvo bochecha/tubo perfil (lipk135/left108/aim-6-10 sem ganho, R0,92 alvo); V64_R=0.80 V64_LEN=0.26 RIM_S=0.65 volta # migra-v120: manga0,80/0,26+rim0,65/out14 arco labial completo funda/media sem tubo perfil (lift35/sec72 menores); V64_R=0.72 V64_LEN=0.22 RIM_S=0.50 RIM_OUT=0.011 volta # migra-v117 gate acima # migra-v116 gate acima # migra-v112: manga0,72/0,22 side-0,20/up-0,18 arco justo na haste menos vazio topo media/funda sem tubo perfil (aim20/32, slv20 sozinho rejeitados); V64_R=0.80 V64_LEN=0.26 V110_SLV_SIDE=-0.14 V110_SLV_UP=-0.12 volta # migra-v111: manga0,80/0,26 side-0,14/up-0,12 arco justo centrado na haste media/funda sem tubo perfil; gate acima # migra-v109: manga0,88/0,30+rim0,50+left0,90/0,05 arco labial completo escuro funda/media sem tubo perfil (gripfar/below/outlinededo/head003 sem ganho, aim22 vazio, slv92 alvo); V64_R=0.80 V64_LEN=0.26 RIM_S=0.60 V78_LEFT_R=1 V78_LEFT_Z=0.10 volta; migra-v108: manga0,80/0,26+rim0,60 arco labial completo escuro funda sem tubo perfil (grip/cut100 quase nao movem, hideeye nao pega lasca); V64_R=0.70 V64_LEN=0.20 RIM_S=0.72 volta; migra-v106 gate acima; migra-v102: aim-6/-10+manga0,62/0,16 circulo menor haste centrada funda/media/retirada (aim-18/-22 circulo vazio maior, aim0/+6 boca desloca, left08 sem ganho); AIM_MEDIA_MM=-13 AIM_DEEP_MM=-17 V64_R=0.78 V64_LEN=0.22 volta; migra-v99 gate acima; migra-v98 gate acima; migra-v94: aim-14+manga0,68/0,18 circulo menos vazio funda, retirada intacta (side20/up10 circulo vazio, sec85/far35 menores); AIM_SIDE_MM=-11 V64_R=0.76 V64_LEN=0.22 volta; migra-v92 gate acima; migra-v91 gate acima; migra-v88 gate acima; migra-v86 gate acima; migra-v83: manga R0,88/LEN0,24 anel labial legivel media/funda/retirada sem circulo bochecha (R1,0/LEN0,30 arco grande, sec75 apaga haste, gather/lift/flap sem ganho); V64_R=0.76 V64_LEN=0.16 volta; migra-v81 gate acima; migra-v80: manga mais curta/justa arco junto haste media/funda sem circulo bochecha (flap<12 afina perfil, hand58 linhas peito, lip50 quase nao move); V64_R=0.92 V64_LEN=0.30 volta
		var _r64 := float(OS.get_environment("V64_R")) if OS.get_environment("V64_R") != "" else 0.96 # migra-v137: rdeep1,0+left1,10+r64 0,96+leftz0,14 circulo labial completo esquerda funda arco esquerdo media sem tubo perfil retirada centrada (rd95/left104/r64 sozinhos menores, c1-c4 menores, d1 rdeep1,05 vazio maior, d3 len0,38/d4 r64 1,0 menores); V110_SLV_R_DEEP=0.85 V78_LEFT_R=0.98 V64_R=0.88 V78_LEFT_Z=0.05 volta # migra-v121 gate acima # migra-v120 gate acima # migra-v117 gate acima # migra-v116 gate acima # migra-v112 gate acima # migra-v111 gate acima # migra-v109 gate acima; migra-v108 gate acima; migra-v106 gate acima; migra-v102 gate acima; migra-v99 gate acima; migra-v98 gate acima; migra-v94 gate acima; migra-v92 gate acima; migra-v91 gate acima; migra-v88 gate acima; v86 gate acima; v83 gate acima; v81 gate acima; v72
		skirt = [
			[0.05, 1.02 * _r64, skin, 0.0],
			[0.0, 1.00 * _r64, lip.lerp(skin, 0.25), 0.0],
			[-0.45 * _l64, 0.97 * _r64, lip, 0.0],
			[-1.0 * _l64, 0.94 * _r64, skin, 0.0],
		]
	var fundo := [
		[0.02, 0.74, Color(0.32, 0.11, 0.11), 0.0],
		[0.38, 0.81, Color(0.19, 0.06, 0.06), 0.2],
		[0.88, 0.90, Color(0.09, 0.03, 0.03), 0.4],
		[0.88, 0.24, Color(0.05, 0.02, 0.02), 0.0],
	]
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var idx := PackedInt32Array()
	var seg := 48
	for pi in 2:
		if pi == 0 and OS.get_environment("SKIRT_OFF") == "1":
			continue
		if pi == 1 and (OS.get_environment("FUNDO_OFF") == "1" or OS.get_environment("V64_SLEEVE") != "0"):
			continue
		var profile: Array = skirt if pi == 0 else fundo
		var base: int = verts.size()
		for ring in profile:
			var z := float(ring[0]) * length_s
			var r := float(ring[1]) * inner_s * lerpf(1.0, flare, float(ring[3]))
			for i in seg + 1:
				# Saia so topo/lados (arco inferior lia espinho/
				# lingua sob a haste); fundo fecha o circulo todo.
				var a := TAU * float(i) / float(seg)
				var ca := cos(a)
				var sa := sin(a)
				# massa cima/baixo, comissura um pouco mais fina;
				# saia inferior recolhe p/ o queixo (cone simetrico
				# lia placa rosa pendurada sob a haste na frontal)
				var rr := r * (1.0 + 0.05 * absf(sa) - 0.04 * absf(ca))
				if OS.get_environment("V64_SLEEVE") != "0":
					rr = r
				var zz := z
				if OS.get_environment("V64_SLEEVE") != "0" and ca < 0.0:
					# Esquerda da camera (-side, ca<0) e o vao:
					# a haste cobre esse arco. Raio um pouco maior
					# e uns mm pra frente fecham sem arco na bochecha.
					var _k := smoothstep(0.05, -0.75, ca)
					rr = r * lerpf(1.0, float(OS.get_environment("V78_LEFT_R")) if OS.get_environment("V78_LEFT_R") != "" else 1.14, _k) # migra-v139: bottom0,2+up15,5+left1,14 circulo labial justo completo arco inferior escuro vazio topo-esquerda menor funda/media sem tubo perfil retirada centrada (bot30/up155/side75/left114/rims03/slvs08 sozinhos menores, c1/c2/c3/c5 menores, d1 bottom grosso, d2 vazio embaixo media, d3/d4 menores que c4); RIM_BOTTOM=0.1 EXT_UP_MM=14.5 V78_LEFT_R=1.10 volta # migra-v137 gate acima # migra-v136 gate acima # migra-v135 gate acima # migra-v134 gate acima # migra-v133: side-11+left0,98+rimside-0,03 crescente rosa esquerda menor media/funda haste enchendo circulo labial sem tubo perfil retirada centrada (rsm/slv02 quase nao movem, side165 vazio maior, rimup14 circulo pendura, combo1/3/4 menores que combo2); EXT_SIDE_MM=-14.2499 V78_LEFT_R=0.92 RIM_SIDE=0.03 volta # migra-v132: sec0,97x1,03+rimside0,03+left0,92 circulo labial completo funda/media haste redonda rombuda menos lamina/vazio esquerda sem tubo perfil retirada centrada (tube85 nao move, rs06/sec94 sozinhos menores, combo1/2/3 menores que combo4); SEC_SIDE=0.88 SEC_UP=1.14 RIM_SIDE=0.12 V78_LEFT_R=0.85 volta # migra-v131: rimside0,12+slv-0,04+left0,85+sec0,88x1,14 arco centrado na haste menos vazio esquerda haste menos lamina funda/media sem tubo perfil (left86/rs10/slv0/sec88 sozinhos menores, combo3/4 menores); RIM_SIDE=0.18 V110_SLV_SIDE=-0.12 V78_LEFT_R=0.79 SEC_SIDE=0.8 SEC_UP=1.25 volta # migra-v126 gate acima # migra-v109 gate acima; v79 gate acima; v78 arco esquerdo manga junto a haste sem espiral bochecha media/funda; V78_LEFT_R=1.38 V78_LEFT_Z=0.42 volta
					zz -= (float(OS.get_environment("V78_LEFT_Z")) if OS.get_environment("V78_LEFT_Z") != "" else 0.14) * _k # migra-v137 gate acima # migra-v109 gate acima
				var col: Color = ring[2]
				if pi == 0 and sa < 0.0 and OS.get_environment("V64_SLEEVE") == "0":
					# arco inferior colapsa p/ a haste: quem preenche
					# e topo/lados (vao do circulo); embaixo ja ha
					# labio inferior/pads, saia cheia lia placa/lingua
					# arco inferior: raio externo colapsa ate a borda
					# interna (ponta aberta da saia lia aba/espinho)
					rr = lerpf(rr, 0.84 * inner_s, smoothstep(0.05, -0.85, sa) * float(ring[3]))
					# borda inferior recolhe p/ dentro da face
					# (avancada lia aba rosa sob a haste) e escurece
					zz = lerpf(zz, 0.30 * length_s, smoothstep(0.0, -0.9, sa) * (1.0 - 0.45 * float(ring[3])))
					col = col.lerp(inner, 0.65 * -sa)
				# Eliptica: flare e lateral (bochecha); vertical
				# cheio passava do queixo e lia espinho/placa.
				var y_s := 0.94
				if pi == 0:
					y_s *= lerpf(1.0, 0.58, float(ring[3]))
				# V64: a base Y*0.92 achatava o circulo e a haste
				# furava topo/base. 1/0.92 deixa redondo no mundo.
				if OS.get_environment("V64_SLEEVE") != "0" and pi == 0:
					y_s = 1.0 / 0.92
				verts.append(Vector3(ca * rr, sa * rr * y_s, zz))
				normals.append(Vector3(ca, sa, -0.35).normalized())
				col.a = 1.0 if (pi == 1 or OS.get_environment("V64_SLEEVE") != "0") else 0.0
				colors.append(col)
		for k in profile.size() - 1:
			for i in seg:
				var a0: int = base + k * (seg + 1) + i
				var b0: int = base + (k + 1) * (seg + 1) + i
				idx.append_array([a0, b0, a0 + 1, b0, b0 + 1, a0 + 1])
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = normals
	arr[Mesh.ARRAY_COLOR] = colors
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


func _refresh_blow_mouth() -> void:
	if not _is_blow_pose() or _blow_fr.is_empty() or _blow_rads.is_empty():
		return
	if not _mouth_init_live:
		_mouth_init_live = true
		_mouth_init = false
	_blow_contact_pass = true
	_update_lip_ring(_blow_fr, _blow_rads)
	_blow_contact_pass = false
	# Ordem drive->canal->morph->render: o refresh pos-canal
	# re-escondia a boca.fonte na funda (deep_contain) e reabria
	# manga/pads depois do retire do drive -- fonte visivel na
	# funda exige retire tambem aqui, por ultimo.
	_retire_mouth_standins()
	var pele := -1.0
	var fonte := -1.0
	var fonte_vis := false
	if _model != null:
		var head := _model.find_child("head_002", true, false) as MeshInstance3D
		if head != null and head.mesh != null:
			var hi := head.find_blend_shape_by_name("boca_abre")
			if hi >= 0:
				pele = head.get_blend_shape_value(hi)
		var src := _model.find_child("boca_fonte", true, false) as MeshInstance3D
		if src != null and src.mesh != null:
			fonte_vis = src.visible
			var si := src.find_blend_shape_by_name("boca_abre")
			if si >= 0:
				fonte = src.get_blend_shape_value(si)
	print("ORDEM_BOCA pele=", snapped(pele, 0.001), " fonte=", snapped(fonte, 0.001),
		" fonte_vis=", fonte_vis, " mouth=", snapped(_phys_value("mouth_open", -1.0), 0.001))


func _update_lip_ring(fr: Dictionary, rads: Array) -> void:
	if not _is_blow_pose() or rads.is_empty():
		return
	_blow_fr = fr
	_blow_rads = rads
	var shaft_r: float = float(rads[0])
	if shaft_r < 0.01:
		return
	var axis: Vector3 = fr["axis"]
	var origin: Vector3 = fr["origin"]
	var side: Vector3 = fr["side"]
	var upv: Vector3 = fr["up"]
	if _lip_ring == null:
		_lip_ring = MeshInstance3D.new()
		_lip_ring.name = "LipRing"
		_lip_ring.mesh = _make_unit_torus()
		var lip_mat := StandardMaterial3D.new()
		lip_mat.albedo_color = Color.WHITE
		lip_mat.vertex_color_use_as_albedo = true
		lip_mat.roughness = 0.88 # 0.0.5q pele/labio sem brilho branco # camada 2: menos plastico, labio de pele
		lip_mat.metallic_specular = 0.08 # 0.0.5q sonda gancho
		_lip_ring.material_override = lip_mat
		_lip_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_lip_ring)
		_tongue_tip = MeshInstance3D.new()
		_tongue_tip.name = "TongueTip"
		var sph := SphereMesh.new()
		sph.radius = 1.0
		sph.height = 2.0
		sph.radial_segments = 24
		sph.rings = 12
		_tongue_tip.mesh = sph
		var tongue_mat := StandardMaterial3D.new()
		tongue_mat.albedo_color = Color(0.82, 0.50, 0.50) # 0.0.5fj menos saturada # olhos20: lingua menos saturada
		tongue_mat.cull_mode = BaseMaterial3D.CULL_DISABLED # base (side,up,axis) determinante negativo: sem isto a esfera some
		tongue_mat.roughness = 0.42
		_tongue_tip.material_override = tongue_mat
		_tongue_tip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_tongue_tip)
		# Saliva visivel (ref d9988248): brilho molhado na haste +
		# fios escorrendo da boca. Elipsoides translucidos brilhantes,
		# sem tocar vertice do rosto; comprimento segue o vaivem e a
		# lubrificacao do canal (retirada estica o fio, mergulho recolhe).
		var saliva_mat := StandardMaterial3D.new()
		saliva_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		saliva_mat.cull_mode = BaseMaterial3D.CULL_DISABLED # base (side,up,axis) tem determinante negativo
		saliva_mat.albedo_color = Color(0.94, 0.99, 1.0, 0.045) # 0.0.5q fio fisico sem icicle branco
		saliva_mat.roughness = 0.03
		saliva_mat.metallic_specular = 1.0
		saliva_mat.emission_enabled = true
		saliva_mat.emission = Color(0.55, 0.72, 0.85)
		saliva_mat.emission_energy_multiplier = 0.012 # 0.0.5q
		saliva_mat.render_priority = 10 # depois do lineart (SCREEN_TEXTURE apagava o transparente)
		var gloss_mat := saliva_mat.duplicate() as StandardMaterial3D
		gloss_mat.albedo_color = Color(0.94, 0.99, 1.0, 0.045)
		gloss_mat.emission_energy_multiplier = 0.015
		for i in 6: # +brilho largo haste +fio queixo (ref: brilho molhado largo)
			var drop := MeshInstance3D.new()
			drop.name = "Saliva%d" % i
			var dsph := SphereMesh.new()
			dsph.radius = 1.0
			dsph.height = 2.0
			dsph.radial_segments = 16
			dsph.rings = 8
			drop.mesh = dsph
			# O fio do queixo ja tem leitura forte: mantem o material original
			# quando os fios labio->glande e a gota ganham opacidade na retirada.
			drop.material_override = gloss_mat if i == 0 or i == 4 else (saliva_mat.duplicate() if i == 2 or i == 5 else saliva_mat)
			drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(drop)
			_saliva.append(drop)
	# 0.0.5: massas labiais + cavidade oral por contato. No perfil
	# 3D o anel sozinho lia fio rosa; boca aberta le como labio
	# superior/inferior separados pela haste com interior escuro.
	if _lip_pads.is_empty():
		for i in 2:
			var pad := MeshInstance3D.new()
			pad.name = "LipPadTop" if i == 0 else "LipPadBottom"
			var psph := SphereMesh.new()
			psph.radius = 1.0; psph.height = 2.0
			psph.radial_segments = 24; psph.rings = 12
			pad.mesh = psph
			var pmat := StandardMaterial3D.new()
			pmat.albedo_color = Color(0.82, 0.47, 0.43) # 0.0.5ia selo retirada legivel # 0.0.5hk labio rosa pele, nao bola branca # 0.0.5fb labio tom pele menos bolinha # 0.0.5fa labio palido pele, sem bolinha rosa # 0.0.5ew labio mais palido, sem bolinha rosa saturada
			pmat.cull_mode = BaseMaterial3D.CULL_DISABLED
			pmat.roughness = 0.55
			pad.material_override = pmat
			pad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pad.visible = true # 0.0.5hk massa labial contato volta: bolsa fonte sozinha lia sorriso sem fundo
			add_child(pad)
			_lip_pads.append(pad)
		_oral_cavity = MeshInstance3D.new()
		_oral_cavity.name = "OralCavity"
		var csph := SphereMesh.new()
		csph.radius = 1.0; csph.height = 2.0
		csph.radial_segments = 24; csph.rings = 12
		_oral_cavity.mesh = csph
		var cmat := StandardMaterial3D.new()
		cmat.albedo_color = Color(0.16, 0.05, 0.05) # 0.0.5hq fundo mais escuro legivel sem fita
		cmat.cull_mode = BaseMaterial3D.CULL_DISABLED
		cmat.roughness = 0.9
		_oral_cavity.material_override = cmat
		_oral_cavity.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_oral_cavity.visible = true # 0.0.5hk fundo oral contato atras da glande, bolsa fonte continua na malha
		add_child(_oral_cavity)
	# malha34: blush e primitiva do GLB; SuckMark fica (contato/succao).
	if _clavicle.is_empty():
		var suck_shader := Shader.new()
		suck_shader.code = "shader_type spatial;\nrender_mode unshaded, blend_mix, depth_draw_never, cull_back, fog_disabled, shadows_disabled;\nvarying vec3 lp;\nvoid vertex() { lp = VERTEX; }\nvoid fragment() { float r = length(lp.xy); ALBEDO = vec3(0.72, 0.40, 0.38); ALPHA = pow(smoothstep(1.0, 0.0, r), 1.6) * 0.15; /* 2026-12-23 bolinhas: mancha fora da silhueta no perfil (sonda suck); olhos30: marca de succao acompanha a boca */ }\n"
		var suck_mat := ShaderMaterial.new()
		suck_mat.shader = suck_shader
		suck_mat.render_priority = 10
		for i in 2:
			var mark := MeshInstance3D.new()
			mark.name = "SuckMark%d" % i
			var msph := SphereMesh.new()
			msph.radius = 1.0
			msph.height = 2.0
			msph.radial_segments = 24
			msph.rings = 12
			mark.mesh = msph
			mark.material_override = suck_mat
			mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mark)
			_clavicle.append(mark)
	# Fase rasa primeiro: ela decide a projecao do anel (sucção).
	var depth := float(_canal_state.get("depth", 0.07))
	var shallow := 0.0
	if _pose != null and _pose.has_method("engagement_fraction") and _pose.has_method("frame_for_time"):
		shallow = clampf(1.0 - float(_pose.engagement_fraction(_pose.frame_for_time(_time))), 0.0, 1.0)
	# Continuidade sem salto (sandbox v2): smoothstep da fase rasa.
	shallow = shallow * shallow * (3.0 - 2.0 * shallow)
	# Succao (ref d9988248, segunda metade do ciclo): no pico de
	# sucção o anel projeta um pouco mais e a boca acompanha a peca
	# (centro puxa para a haste); o raio fecha — sempre sutil, sem
	# circulo solto na frente do rosto.
	var suction := 0.0
	if _pose != null and _pose.has_method("frame_for_time") \
			and _pose.has_method("_loop_phase"):
		var cyc: float = float(_pose._loop_phase(_pose.frame_for_time(_time)))
		if cyc > 0.5:
			suction = sin(TAU * (cyc - 0.5))
	# R8 sucção do fio (refs d9988248 t2.8/t3.4 s: fio estica na retirada
	# e a gota desce; 5edcd3fc t4.4 s: haste sai molhada): na retirada o
	# fio estica sobre a haste recém-exposta, rompe no fim do ciclo
	# (afina/recolhe) e a gota solta continua descendo; no mergulho
	# recolhe. Determinístico pela fase do loop — a sonda R8 mede por
	# fase; nada de vértice de rosto.
	var wet_exit := 0.0
	var snap := 0.0
	var cyc8 := 0.0
	if _pose != null and _pose.has_method("frame_for_time") \
			and _pose.has_method("_loop_phase"):
		cyc8 = float(_pose._loop_phase(_pose.frame_for_time(_time)))
		wet_exit = smoothstep(0.50, 0.78, cyc8) \
			* (1.0 - smoothstep(0.96, 1.00, cyc8)) # recolhe antes do wrap
		snap = smoothstep(0.86, 0.97, cyc8) # fim da retirada: rompe
	# Regra da succao (Lucas 2026-12-16, ref d9988248): o anel so
	# projeta p/ a frente quando a peca e puxada p/ fora — os labios
	# acompanham a retirada selando. No avanco/mergulho o anel
	# recolhe ao plano dos labios (levemente p/ dentro), sem circulo
	# estranho flutuando na frente do rosto. Na retirada o tubo
	# alonga no eixo (labio esticando) e o raio fecha um pouco
	# (succao), sem deformar vertice do rosto.
	# Anel na superficie da haste: fatores antigos punham o topo
	# ~28 mm do centro contra raio ~55 mm (anel dentro da secao,
	# boca lia pontos rosa). Agora sela no diametro local (ref 5e).
	# Raio real da haste ~33 mm; o rmax por setor inflava p/ 72 mm
	# (origem fora do centro) e o anel virava argola na bochecha.
	# 0.0.5ep nariz de gato era arco superior do anel (raio 54mm alcancava o nariz): anel menor e achatado, selo segue pads/cavidade
	# 0.0.5ie selo segue diametro medido, nao clamp fixo 40
	var ring_r := clampf(_mouth_shaft_r_m * 1.18, 0.030 * (float(OS.get_environment("PIECE_DIAM")) if OS.get_environment("PIECE_DIAM") != "" else 0.7), 0.040) \
		* (1.0 - 0.12 * shallow - 0.02 * suction) # olhos25: arco abraça a haste, sem crescente solto
	var cam_dir0 := -axis
	if _camera != null:
		cam_dir0 = (_camera.global_position - origin).normalized()
	var cam_radial0 := cam_dir0 - axis * cam_dir0.dot(axis)
	cam_radial0 = cam_radial0.normalized() if cam_radial0.length() > 0.2 else side
	var ring_tilt := 0.30 # 0.0.5bc # 0.0.5bb HyperDeep selo vira p/ camera # 0.0.5t menos gancho # 0.0.5r menos gancho p/ camera # 0.0.5q selo acompanha haste sem virar gancho p/ camera # malha88 plano do selo vira p/ camera sem soltar da haste
	var ring_up := (upv * cos(ring_tilt) + axis * sin(ring_tilt)).normalized()
	var ring_axis := (-upv * sin(ring_tilt) + axis * cos(ring_tilt)).normalized()
	var mouth_phys := _phys_value("mouth_open", 0.7) # 0.0.5bj abertura fisica escala o selo
	# 0.0.5fg boca fonte fenda->bolsa: morph boca_abre dirigido pelo
	# contato fisico (mouth_open), nao por fase autorada; queixo nao
	# avanca, so o labio da fonte abre ao redor da haste.
	# facelab r2 (sonda stretch: boca.fonte estica p99 7,5x, 47 tri
	# dobrados em boca_aberta): na funda (>90 mm) a bolsa da fonte
	# vira lasca triangular + espeto rosa fora da bochecha; contencao
	# runtime igual mouth/teeth nesta pose -- fundo escuro + rim leem
	# o selo, retirada (45,9 mm) mantem boca.fonte e pads.
	var deep_contain := _is_blow_pose() and float(_canal_state.get("depth", 0.0)) > 0.090
	if _model != null:
		# Mixer de expressao (facelab r3) com indice cacheado no bind:
		# mesma escrita de antes (mouth_phys) via arbitragem
		# max(expressao, contato) -- contato manda, expressao nunca
		# abaixa a boca da fisica. Some a varredura find_children/quadro.
		_expr.set_source_visible(not deep_contain)
		# Pálpebra semicerrada por contato: mesmo lid_close_fraction
		# que gira os ossos DEF-lid.* na pose, agora também no morph
		# da fonte (olho assado não segue osso). Arbitragem max no
		# mixer: física manda, expressão nunca abre o olho.
		var contato_lid := -1.0
		if _pose != null and _pose.has_method("lid_close_fraction") \
				and _pose.has_method("frame_for_time"):
			# Piso 0,8 (combo1 2026-12-22, folha boca-variantes): ref
			# semicerrada o ciclo inteiro, inclusive na retirada
			# (lid_close_fraction autorado cai a ~0,3); dose 0,8
			# mantem iris visivel, 1,0 apaga o olho.
			# nadega-beleza6-2026-12-23: meta lid_floor p/ variante
			# (default 0,8 = comportamento atual; doc do mixer:
			# morph 0,35-0,55 semicerra c/ iris, 0,75 apaga --
			# piso 0,8 x dose 0,85 = 0,68 lia fenda na funda).
			var lid_floor := float(get_meta("lid_floor")) if has_meta("lid_floor") else 0.45 # nadega-beleza6: piso 0,45/teto 0,60 semicerra c/ iris; meta 0,8/1,0 reproduz fenda anterior
			contato_lid = clampf(maxf(_pose.lid_close_fraction(
				_pose.frame_for_time(_time)), lid_floor), 0.0, 1.0)
			var lid_cap := float(get_meta("lid_cap")) if has_meta("lid_cap") else 0.60
			contato_lid = minf(contato_lid, lid_cap)
			# migra-v43 (HyperDeep observado): olho fecha so no fundo
			# do curso (limiar de profundidade medida, nao fase) e
			# reabre na retirada. LID_DEEP=0.6 reproduz a base.
			if _pose_id == "blow_grossa":
				var lid_deep := float(OS.get_environment("LID_DEEP")) if OS.get_environment("LID_DEEP") != "" else 0.9
				contato_lid = maxf(contato_lid, lerpf(lid_cap, lid_deep,
					smoothstep(0.090, 0.110, float(_canal_state.get("depth", 0.0)))))
		# Bochecha acompanha o selo pelo contato: dose sobe com a
		# profundidade medida (retirada ~46 mm -> 0,45; funda
		# ~151 mm -> 0,85), arbitragem no mixer (contato manda).
		var contato_bochecha := lerpf(0.45, 0.85,
			smoothstep(0.040, 0.130, float(_canal_state.get("depth", 0.0))))
		# Boca viva (porte r4): jaw() antes do mixer, step() depois
		# dos pesos-alvo. O drive chama isto antes da fisica: o
		# morph so grava na segunda passada, depois do canal, senao
		# o still le boca_abre 0 com mouth_open 1.
		if _blow_contact_pass:
			if not _mouth_init:
				_mouth_init = true
				for _i in 30:
					_mouth_contact.jaw(mouth_phys, 1.0 / 60.0)
					_mouth_out = _mouth_contact.step(
						{"tongue_out": shallow}, {}, 1.0 / 60.0)
			_mouth_contact.jaw(mouth_phys, _face_dt)
			_mouth_out = _mouth_contact.step(
				{"tongue_out": shallow}, {}, _face_dt)
			# Selo segue a secao real da haste no plano labial:
			# na funda a secao comprimida e menor e o morph cheio
			# abria o anel alem dela (donut frontal vazio, folha
			# selo-eixo 2026-12-23); dose cai com a profundidade
			# medida, retirada (46 mm) mantem o selo cheio.
			# HASTE_DEEP=1 volta a dose cheia nas duas fases.
			# ANTICIP_V22 squeeze guiado pela grossura medida: dose
			# cheia abria o anel alem da haste (donut palido vazio
			# media/funda, folha migra-v22); 0,85 na media (34,2mm)
			# abraca, funda mais grossa (38,7mm) recolhe p/ ~0,80.
			# ANTICIP_V22=0 ou HASTE_DEEP volta ao comportamento.
			var _v22 := OS.get_environment("ANTICIP_V22") != "0"
			var _sq := clampf(0.85 * sqrt(0.0342 / maxf(_mouth_shaft_r_m, 0.020)), 0.78, 0.92) if _v22 else 1.0
			# SEAL_V24 selo arcos sem anel completo: squeeze v22
			# encolhia a dose justamente na haste grossa e o raio
			# mediano do anel (31-32,5mm) ficava dentro da peca
			# (34,2 media/38,7 funda) = so arcos laterais. Dose
			# sobe com a grossura medida p/ o anel fechar em volta
			# (cor labial MIGRA_V24 evita halo/donut palido).
			# SEAL_V24=0 volta ao squeeze v22/v23. Doses na folha
			# migra-v24: 0,3 arco fraco, 0,6 julgada, 1,0 donut.
			# migra-v26 base parcial na media (residual v25): com
			# arco inferior avancado no bake, dose 1,25 fecha topo/
			# base na media/funda sem donut grosso (1,15 menor,
			# 1,4 donut); coeficiente 0,75 faz default 1,0 = 1,25,
			# SEAL_V24=0,8 volta a dose v24/v25.
			var _v24 := float(OS.get_environment("SEAL_V24")) \
				if OS.get_environment("SEAL_V24") != "" else 1.0
			if _v24 != 0.0:
				var _boost := clampf(1.08 * sqrt(maxf(_mouth_shaft_r_m, 0.020) / 0.0342), 0.98, 1.20)
				_sq = lerpf(_sq, _boost, clampf(_v24, 0.0, 1.4) * 0.75)
			var deep_dose := float(OS.get_environment("HASTE_DEEP")) \
				if OS.get_environment("HASTE_DEEP") != "" else _sq # disco-anel5: dose cheia com secao nova emerge anel sem notch; HASTE_DEEP=0.95 volta. disco-anel4 2026-12-27 sobre 76eb932: com SEAL_BOJO=0/EXT_UP=0 a dose 0,95 emerge o anel sem o notch de antes; 0,88/0,92 menores, HASTE_DEEP=0.80 volta. disco-anel2 2026-12-27: anel fonte enterrado a 0,65 (sonda esconder diff media/funda ~0); 0,8 emerge selo sem notch de 0,95, com secao 0,92x1,09/dome0,85. selo-media 2026-12-27: com disco centrado na media, 0,65 encolhe a ponta rosa sob o disco sem apagar o selo da funda (0,75 volta); selo-disco 2026-12-27 sobre c390646: sonda pos-drive notch = lobulo boca.fonte vazando ao lado do disco (sem fonte some, sem anel fica); 0,95 notch vermelho funda, 1,0 pior, 0,65 selo some; 0,75 + EXT_SIDE 24 notch some e selo rosa dos dois lados; 0,95 volta
			var mouth_dose := clampf(mouth_phys, 0.0, 1.0) * lerpf(1.0,
				deep_dose, smoothstep(0.040, 0.130,
					float(_canal_state.get("depth", 0.0))))
			# ANTICIP_V22: antes do contato a boca prepara pela
			# proximidade medida (sensor) x grossura original;
			# velocidade ja entra no prox via tempo-ate-contato
			# da fisica. Fora do eixo prox=0 e nao abre no vazio.
			# ANTICIP_V23: teto pele 0,22 travava a abertura na
			# aproximacao (so o anel abria, labio ficava fenda);
			# antes do contato pele acompanha prox, em contato
			# volta 0,22. Dose sobe teto 0,65->0,80.
			var _v23 := float(OS.get_environment("ANTICIP_V23")) \
				if OS.get_environment("ANTICIP_V23") != "" else 1.0
			var _pele_cap := float(OS.get_environment("PELE_CAP")) if OS.get_environment("PELE_CAP") != "" else 0.22 # migra-v45: teto boca_abre na pele mantido (1,0 distorcia); selo e boca_haste
			if _v22 and float(_canal_state.get("depth", 0.0)) <= 0.005:
				var _gain := float(OS.get_environment("ANTICIP_V22")) if OS.get_environment("ANTICIP_V22") != "" else 1.0
				var _prox := float(_mouth_sensor.get("prox", 0.0))
				mouth_dose = maxf(mouth_dose, clampf(_prox
					* lerpf(1.9, 3.2, clampf(_v23, 0.0, 1.4)) * _gain,
					0.0, lerpf(0.65, 0.85, clampf(_v23, 0.0, 1.4))))
				_pele_cap = lerpf(_pele_cap, _pele_cap + 0.55 * clampf(_prox * 2.6, 0.0, 1.0),
					clampf(_v23, 0.0, 1.4))
			_expr.apply(_expr_sinais, mouth_dose, contato_lid,
				contato_bochecha, _pele_cap)
			# Manga curta (MIGRA_V65): pele na borda da haste, so
			# com a peca fundo. Retirada (~41mm) e neutra ficam 0
			# — sem tubo no perfil raso. MANGA_W força a dose.
			var _manga_w := smoothstep(0.058, 0.092,
				float(_canal_state.get("depth", 0.0)))
			if OS.get_environment("MANGA_W") != "":
				_manga_w = clampf(float(OS.get_environment("MANGA_W")), 0.0, 1.0)
			if not has_meta("_manga_mis"):
				var _found: Array = []
				if _model != null:
					for _mn in _model.find_children("*", "MeshInstance3D", true, false):
						var _mmi := _mn as MeshInstance3D
						if _mmi.mesh == null:
							continue
						var _mbi := _mmi.find_blend_shape_by_name("boca_manga")
						if _mbi >= 0:
							_found.append([_mmi, _mbi])
				set_meta("_manga_mis", _found)
			for _mp in get_meta("_manga_mis"):
				(_mp[0] as MeshInstance3D).set_blend_shape_value(int(_mp[1]), _manga_w)
		# 0.0.5fg sonda: fio rosa vertical na bochecha era o
		# arco lateral do LipRing; com a fenda/bolsa na fonte
		# o anel sai e o selo e a propria boca.
		_lip_ring.visible = false
	# 0.0.5ij rim estrutural: massa labial e arco ao redor do eixo
	# da haste no plano de contato, nao elipsoides sobrepostos.
	var rim_env := OS.get_environment("RIM_TORUS")
	var rim_on := rim_env == "" or float(rim_env) > 0.5
	var rim_s_env := OS.get_environment("RIM_S")
	var rim_s := float(rim_s_env) if rim_s_env != "" else 0.58 # migra-v130: rimout0,03+rim0,58 anel pendurado some na media circulo justo no plano do rosto funda/media sem tubo perfil (rs14up24/rim50/sec74/left72/manga80/gripnear quase nao movem, combo3 oval vazio maior); RIM_OUT=0.05 RIM_S=0.54 volta # migra-v128: rimup0,14+rim0,54 circulo labial justo centrado na haste media sem pendurar no queixo arco envolvendo funda sem tubo perfil (rimout058 anel solto, rim54/side135/slvup06/slvside06/rdeep80/left76/r84 menores, rimup20 faixa forte, combo4 pendura); RIM_UP=0 RIM_S=0.58 volta # migra-v127: rimout0,05+rim0,58+side-14,25+left0,79 circulo labial completo justo media arco cheio funda sem anel solto/tubo perfil (left74/slv06/aim62/r84 quase nao movem, rim5855 anel solto queixo, combo3 anel pendura media, combo5 arco so direita); EXT_SIDE_MM=-15 V78_LEFT_R=0.82 RIM_S=0.62 RIM_OUT=0.042 volta # migra-v124: rimout0,042+rim0,62 arco labial completo justo funda/media sem anel solto (rim52 anel solto queixo, slv24/up06/aim62/side14 quase nao movem); RIM_OUT=0.032 RIM_S=0.72 volta # migra-v121 gate acima # migra-v120 gate acima # migra-v109 gate acima; migra-v108 gate acima; migra-v106 gate acima; migra-v105: rim0,65/out8+aim-18/-26 arco rosa acima boca menor e haste centrada media/funda (cut160 lamina, slv72 circulo vazio, aim-10/-16 vazio); RIM_S=0.85 RIM_OUT=0.018 AIM_MEDIA_MM=-14 AIM_DEEP_MM=-20 volta # v63 rim labial frente cilindro; RIM_S=0.72 volta # noite2: 1.25 lia arco rosa solto; 2026-12-23: 0.9 ainda lia oval rosa na funda perfil, 0.72 ancora no contato (sonda ring, folha cand2)
	var rim_basis := Basis(side * ring_r * rim_s, upv * ring_r * 0.92 * rim_s, axis * ring_r * 0.72 * rim_s)
	var lip_pull := _phys_value("lip_pull", 0.0)
	var rim_cam_env := OS.get_environment("RIM_CAM")
	var rim_cam := float(rim_cam_env) if rim_cam_env != "" else 0.0 # noite2: deslocar p/ camera soltava o arco da bochecha
	var rim_out_env := OS.get_environment("RIM_OUT")
	var rim_out := float(rim_out_env) if rim_out_env != "" else 0.03 # migra-v130 gate acima # migra-v127: rimout0,05+rim0,58+side-14,25+left0,79 circulo labial completo justo media arco cheio funda sem anel solto/tubo perfil (left74/slv06/aim62/r84 quase nao movem, rim5855 anel solto queixo, combo3 anel pendura media, combo5 arco so direita); EXT_SIDE_MM=-15 V78_LEFT_R=0.82 RIM_S=0.62 RIM_OUT=0.042 volta # migra-v124 gate acima # migra-v123: aim2/-2+rimout0,032 arco labial completo media/funda (aim2/rim26/slv04/up4/combo/gripnear/lift60 menores ou sem ganho); AIM_MEDIA_MM=-6 AIM_DEEP_MM=-10 RIM_OUT=0.02 volta # migra-v122 gate acima # migra-v120 gate acima # migra-v106 gate acima; migra-v105 gate acima; v63; RIM_OUT=0.006 volta # noite2: 0.020 projetava o rim p/ fora do plano labial
	# Rim/sleeve/lingua/saliva ancoram em seal_c (secao real no
	# plano labial); canal/pin seguem no origin legado.
	var seal_c: Vector3 = fr.get("seal_c", origin)
	var rim_up := float(OS.get_environment("RIM_UP")) if OS.get_environment("RIM_UP") != "" else 0.20 # migra-v129: rimside0,18+rimup0,20 circulo labial justo centrado na haste funda/media oval vazio esquerda menor sem tubo perfil (rs26/rs22 anel pendura media, rsm10 vazio maior, combo2 pendura, combo3 faixa forte); RIM_SIDE=0 RIM_UP=0.14 volta # migra-v128: centro do circulo pendurava abaixo da haste na media; subir 0,14*ring_r centra sem anel solto; gate acima
	var rim_side := float(OS.get_environment("RIM_SIDE")) if OS.get_environment("RIM_SIDE") != "" else -0.03 # migra-v133: side-11+left0,98+rimside-0,03 crescente rosa esquerda menor media/funda haste enchendo circulo labial sem tubo perfil retirada centrada (rsm/slv02 quase nao movem, side165 vazio maior, rimup14 circulo pendura, combo1/3/4 menores que combo2); EXT_SIDE_MM=-14.2499 V78_LEFT_R=0.92 RIM_SIDE=0.03 volta # migra-v132: sec0,97x1,03+rimside0,03+left0,92 circulo labial completo funda/media haste redonda rombuda menos lamina/vazio esquerda sem tubo perfil retirada centrada (tube85 nao move, rs06/sec94 sozinhos menores, combo1/2/3 menores que combo4); SEC_SIDE=0.88 SEC_UP=1.14 RIM_SIDE=0.12 V78_LEFT_R=0.85 volta # migra-v131: rimside0,12+slv-0,04+left0,85+sec0,88x1,14 arco centrado na haste menos vazio esquerda haste menos lamina funda/media sem tubo perfil (left86/rs10/slv0/sec88 sozinhos menores, combo3/4 menores); RIM_SIDE=0.18 V110_SLV_SIDE=-0.12 V78_LEFT_R=0.79 SEC_SIDE=0.8 SEC_UP=1.25 volta # migra-v129 gate acima
	var rim_c: Vector3 = seal_c - axis * (rim_out + 0.003 * maxf(lip_pull, 0.0)) + cam_radial0 * ring_r * rim_cam + upv * ring_r * rim_up + side * ring_r * rim_side
	_lip_ring.visible = rim_on
	_lip_ring.global_transform = Transform3D(rim_basis, rim_c)
	# Manga rim->rosto + fundo (2026-12-23): preenche o vao onde o
	# circulo se distancia da face; SLEEVE=0 desliga p/ sonda.
	if _lip_sleeve == null:
		_lip_sleeve = MeshInstance3D.new()
		_lip_sleeve.name = "LipSleeve"
		_lip_sleeve.mesh = _make_lip_sleeve()
		# Saia de frente p/ camera le massa; de perfil p/ camera
		# (frontal, eixo de lado) a arruela virava placa vertical
		# sob a haste -- fade pelo angulo normal x vista. Fundo
		# (alpha vertice=1) fica opaco sempre: profundidade legivel.
		var sleeve_shader := Shader.new()
		sleeve_shader.code = "shader_type spatial;\nrender_mode blend_mix, depth_draw_never, cull_disabled, diffuse_lambert, specular_disabled;\nuniform float v64 = 0.0;\nuniform float dose = 1.0;\nvarying vec4 vc;\nvarying vec3 wn;\nvarying vec3 wp;\nvarying vec3 ax;\nvoid vertex() { vc = COLOR; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; ax = normalize((MODEL_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz); }\nvoid fragment() { vec3 vdir = normalize(CAMERA_POSITION_WORLD - wp); float facing = abs(dot(normalize(wn), vdir)); float fade = smoothstep(0.18, 0.55, facing); float axfade = mix(1.0, smoothstep(0.55, 0.75, abs(dot(ax, vdir))), v64); ALBEDO = vc.rgb; ALPHA = max(vc.a, fade) * axfade * dose; ROUGHNESS = 0.75; }\n"
		var sleeve_mat := ShaderMaterial.new()
		sleeve_mat.shader = sleeve_shader
		sleeve_mat.render_priority = 9
		sleeve_mat.set_shader_parameter("v64", 1.0 if OS.get_environment("V64_SLEEVE") != "0" else 0.0)
		_lip_sleeve.material_override = sleeve_mat
		_lip_sleeve.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_lip_sleeve)
	_lip_sleeve.visible = OS.get_environment("SLEEVE") != "0"
	var _slv_side := float(OS.get_environment("V110_SLV_SIDE")) if OS.get_environment("V110_SLV_SIDE") != "" else -0.04 # migra-v131: rimside0,12+slv-0,04+left0,85+sec0,88x1,14 arco centrado na haste menos vazio esquerda haste menos lamina funda/media sem tubo perfil (left86/rs10/slv0/sec88 sozinhos menores, combo3/4 menores); RIM_SIDE=0.18 V110_SLV_SIDE=-0.12 V78_LEFT_R=0.79 SEC_SIDE=0.8 SEC_UP=1.25 volta # migra-v119: aim-10/-14+slv-0,12 haste centrada arco labial funda/media (a14 menor, a10s28 arco vazio); AIM_MEDIA_MM=-18 AIM_DEEP_MM=-22 V110_SLV_SIDE=-0.20 volta # migra-v118: aim-18/-22+slv-0,20 haste centrada no arco labial funda/media, perfil sem tubo (side12/6 arco vazio maior, aim14/22 menores); AIM_MEDIA_MM=-26 AIM_DEEP_MM=-30 V110_SLV_SIDE=-0.28 volta # migra-v117 gate acima # migra-v112 gate acima # migra-v111 gate acima # migra-v110: manga centrada na haste (offset -0,16*ring_r deslocava arco p/ esquerda vazio; side0/down/r82/cut160-190 rejeitados); V110_SLV_SIDE=0.16 V110_SLV_UP=0 volta
	var _slv_up := float(OS.get_environment("V110_SLV_UP")) if OS.get_environment("V110_SLV_UP") != "" else 0.0 # migra-v125: slvup0+rdeep0,85 circulo vazio some funda arco justo media sem tubo perfil (slv0/p12 quase nao movem, up09 menor, rdeep75 arco some); V110_SLV_UP=-0.18 V110_SLV_R_DEEP=1 volta # migra-v112 gate acima # migra-v111 gate acima # migra-v110 gate acima
	var _slv_rd := float(OS.get_environment("V110_SLV_R_DEEP")) if OS.get_environment("V110_SLV_R_DEEP") != "" else 1.0 # migra-v137 gate acima: manga encolhia 0,85 na funda e sumia atras da haste redonda pos-flaprad, arco so topo/direita # migra-v125 gate acima
	var _slv_rf := lerpf(1.0, _slv_rd, smoothstep(0.090, 0.109, float(_canal_state.get("depth", 0.0))))
	_lip_sleeve.global_transform = Transform3D(
		Basis(side * ring_r * _slv_rf, upv * ring_r * 0.92 * _slv_rf, axis * ring_r),
		rim_c + axis * 0.004 - side * ring_r * _slv_side + upv * ring_r * _slv_up)
	if _lip_sleeve.material_override is ShaderMaterial:
		var _sleeve_dose := 1.0
		if OS.get_environment("V64_SLEEVE") != "0":
			_sleeve_dose = lerpf(0.62, 1.0, smoothstep(0.050, 0.090, float(_canal_state.get("depth", 0.0))))
		(_lip_sleeve.material_override as ShaderMaterial).set_shader_parameter("dose", _sleeve_dose)
	var ring_c: Vector3 = rim_c
	var ring_proj := -0.004 - 0.003 * maxf(lip_pull, 0.0)
	# 0.0.5: pads/cavidade seguem o contato fisico (abertura,
	# succao na retirada, bochecha) ao redor da haste real.
	if _lip_pads.size() == 2 and _oral_cavity != null:
		for pad in _lip_pads:
			pad.visible = not deep_contain # boca-fundo/facelab r2: pad na funda vira oval rosa na bochecha sem a boca.fonte; rim sozinho enterra atras da bochecha (sonda esconder=base); massa labial pequena le o selo
		# Centro no contato real da haste (origin), nao no centro
		# dos labios dentro da bochecha (candA: oval rosa na bochecha).
		# 0.0.5bl prova cabeca portada: labio superior ancorado no
		# cranio, inferior segue mandibula/abertura fisica, cantos
		# recuam; fitas chatas na pele, nao ovos nem anel solto.
		var gap := ring_r * lerpf(0.88, 0.96, mouth_phys) # 0.0.5hz abertura pads alvo diametro menos selo # 0.0.5hv selo no plano boca # 0.0.5hq pad inferior nao desce ao queixo (pontinha retirada)
		var _padh_env := OS.get_environment("PAD_H")
		var pad_h := (0.0075 + 0.0025 * mouth_phys) * (float(_padh_env) if _padh_env != "" else 0.35) # noite2: 0.78 lia disco rosa sobre a haste na retirada; fita fina no plano de contato le labio (folha varE)
		var contact_c: Vector3 = (origin - axis * 0.010).lerp(fr["lip_c"], 0.35) - upv * 0.002 # 0.0.5hq centro sobe, labio superior sem bico
		# 2026-12-23 bolinhas (Lucas acordou): cobertura radial do
		# pad superior (c890d78: massa x2,2 + descer p/ haste +
		# offset p/ camera) trouxe de volta o oval rosa flutuante
		# sobre a haste. Pad superior volta a fita fina ancorada
		# no plano de contato, igual ao inferior (53b4845).
		var top_h := pad_h * (float(OS.get_environment("TOPPAD_H")) if OS.get_environment("TOPPAD_H") != "" else 1.0)
		var top_gap := gap * (float(OS.get_environment("TOPPAD_GAP")) if OS.get_environment("TOPPAD_GAP") != "" else 1.0)
		_lip_pads[0].global_transform = Transform3D(
			Basis(side * ring_r * 1.08, upv * top_h, axis * 0.008 * (float(OS.get_environment("PAD_AXIS")) if OS.get_environment("PAD_AXIS") != "" else 0.5)),
			contact_c + upv * top_gap + cam_radial0 * ring_r * (float(OS.get_environment("TOPPAD_CAM")) if OS.get_environment("TOPPAD_CAM") != "" else 0.0) - axis * (0.002 + 0.001 * maxf(lip_pull, 0.0))) # sem offset p/ camera: elemento de contato nao orbita a boca
		_lip_pads[1].global_transform = Transform3D(
			Basis(side * ring_r * 0.97, upv * (pad_h * 1.05), axis * 0.007 * (float(OS.get_environment("PAD_AXIS")) if OS.get_environment("PAD_AXIS") != "" else 0.5)),
			contact_c - upv * (gap * 0.82 + 0.002 * mouth_phys) + cam_radial0 * ring_r * (float(OS.get_environment("PAD_CAM")) if OS.get_environment("PAD_CAM") != "" else 0.0) - axis * (0.002 + 0.001 * maxf(lip_pull, 0.0))) # 0.0.5hq inferior grudado haste
		# 0.0.5id cavidade contida atras do selo: oval na bochecha some
		# 2026-12-23 bolinhas: cavidade grande/rasa lia buraco
		# preto solto ao lado da haste na retirada (sonda cavity);
		# menor e mais funda le fundo oral atras do selo.
		var cav_s := float(OS.get_environment("CAV_S")) if OS.get_environment("CAV_S") != "" else 0.62 # 2026-12-23 fundo sumiu na contencao; manga enquadra, cavidade volta a ler atras do selo sem buraco solto
		var cav_in := float(OS.get_environment("CAV_IN")) if OS.get_environment("CAV_IN") != "" else 0.012
		var cav_cam := float(OS.get_environment("CAV_CAM")) if OS.get_environment("CAV_CAM") != "" else 0.0
		_oral_cavity.visible = OS.get_environment("CAV_HIDE") == "" \
			and not (deep_contain and OS.get_environment("CAV_DEEP_HIDE") != "0") # selo-coluna: cavidade na funda vira cunha preta; rim/selo leem
		_oral_cavity.global_transform = Transform3D(
			Basis(side * ring_r * 0.97 * cav_s, upv * gap * 1.32 * cav_s, axis * 0.026),
			origin.lerp(fr["lip_c"], 0.35) + upv * 0.002 + cam_radial0 * ring_r * cav_cam + axis * cav_in) # boca-fundo: fundo maior e 6mm p/ fora le abertura; dose maior vazava preto na bochecha # 0.0.5hx fundo legivel estreito/alto sem blob
	# Selo labial radial de contato (2026-12-22): toro/pads/lingua
	# ficam atras da parede plana da bochecha unshaded -- dose de
	# rim/pad/lingua quase nao muda a folha (diff 42-1005 px) e o
	# selo nao le funda nem retirada. O que le na parede e cor
	# radial (blush/marca de succao provam): disco shader centrado
	# na entrada da haste, alpha em anel (centro livre p/ haste,
	# pico no labio, borda some na pele), raio segue o diametro de
	# contato (ring_r) e dose segue mouth_phys/profundidade.
	# Default combo1 2026-12-22 (folha boca-variantes): selo menor/
	# mais suave no eixo da haste, sem mancha na bochecha; SEAL_A=0 desliga.
	var seal_env := OS.get_environment("SEAL_A")
	var seal_a := float(seal_env) if seal_env != "" else 0.18 # 2026-12-23 bolinhas: disco cheio lavava bochecha/haste (sonda seal)
	if seal_a > 0.0:
		if _lip_seal == null:
			_lip_seal = MeshInstance3D.new()
			_lip_seal.name = "LipSeal"
			var seal_sph := SphereMesh.new()
			seal_sph.radius = 1.0
			seal_sph.height = 2.0
			seal_sph.radial_segments = 32
			seal_sph.rings = 16
			_lip_seal.mesh = seal_sph
			var seal_shader := Shader.new()
			seal_shader.code = "shader_type spatial;\nrender_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;\nuniform float dose = 1.0;\nvarying vec3 lp;\nvoid vertex() { lp = VERTEX; }\nvoid fragment() { float r = length(lp.xy); ALBEDO = mix(vec3(0.58, 0.25, 0.25), vec3(0.93, 0.62, 0.58), smoothstep(0.10, 0.95, r)); ALPHA = pow(clamp(1.0 - r, 0.0, 1.0), 1.25) * dose; }\n"
			var seal_mat := ShaderMaterial.new()
			seal_mat.shader = seal_shader
			seal_mat.render_priority = 11
			_lip_seal.material_override = seal_mat
			_lip_seal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(_lip_seal)
		var seal_s_env := OS.get_environment("SEAL_S")
		var seal_s := float(seal_s_env) if seal_s_env != "" else 0.65
		var seal_cam_env := OS.get_environment("SEAL_CAM")
		var seal_cam := float(seal_cam_env) if seal_cam_env != "" else 0.0
		# Fade por angulo: depth_test_disabled vazaria atraves da
		# cabeca vista de tras (perfil s/final2). So le de frente p/
		# a boca (camera do lado da haste).
		var seal_facing := smoothstep(-0.65, -0.15, cam_dir0.dot(-axis))
		var seal_dose := seal_a * clampf(0.45 + 0.55 * mouth_phys, 0.0, 1.0) * seal_facing
		(_lip_seal.material_override as ShaderMaterial).set_shader_parameter("dose", seal_dose)
		_lip_seal.visible = true
		# Disco de frente p/ camera: eixo side aponta p/ camera nesta
		# pose e o disco lia fenda vertical na bochecha (sonda s3/s4).
		var seal_right := cam_dir0.cross(upv).normalized()
		if seal_right.length() < 0.2:
			seal_right = side
		var seal_up := seal_right.cross(cam_dir0).normalized()
		_lip_seal.global_transform = Transform3D(
			Basis(seal_right * ring_r * 1.55 * seal_s, seal_up * ring_r * 1.38 * seal_s, cam_dir0 * 0.006),
			seal_c - axis * ring_r * (float(OS.get_environment("SEAL_AXIS")) if OS.get_environment("SEAL_AXIS") != "" else 0.25) + cam_radial0 * ring_r * seal_cam + seal_right * ring_r * (float(OS.get_environment("SEAL_RIGHT")) if OS.get_environment("SEAL_RIGHT") != "" else 0.0) + upv * ring_r * (float(OS.get_environment("SEAL_UP")) if OS.get_environment("SEAL_UP") != "" else 0.0))
	elif _lip_seal != null:
		_lip_seal.visible = false
	if _clavicle.size() == 2 and _skeleton != null:
		for i in 2:
			var cheek_w := _bone_world(_skeleton, "DEF-cheek.B.L" if i == 0 else "DEF-cheek.B.R")
			if cheek_w != Vector3.ZERO:
				var suck_amt := clampf(maxf(suction, _phys_value("cheek", 0.0)), 0.0, 1.0) # 0.0.5bb HyperDeep bochecha acompanha boca pelo contato
				var mscale := 0.25 + 0.75 * suck_amt
				_clavicle[i].visible = suck_amt > 0.08
				_clavicle[i].global_transform = Transform3D(
					Basis(side * 0.016 * mscale, upv * 0.011 * mscale, cam_dir0 * 0.006),
					cheek_w + cam_dir0 * 0.006 - upv * 0.010) # 2026-12-23: 45 mm p/ camera lia mancha flutuante fora do rosto (sonda suck)
	# Lingua sob a haste: na fase rasa (profundidade baixa) avanca p/
	# fora do anel e cresce; no pico recolhe sob a haste (ref d9988248).
	# Camada 2: ponta maior e mais a frente na rasa — a ponta tem de
	# ficar visivel sob a haste (refs novas; d9988248 t=1,5 s).
	# 0.0.5en lingua estreita com espessura, sem pa plana
	var tongue_env := OS.get_environment("TONGUE_S")
	var tongue_s := float(tongue_env) if tongue_env != "" else 2.2 # 2026-12-23 bolinhas: elipsoide 19x12x23 mm lia bola rosa sob a haste (sonda tongue)
	var tongue_out := float(_mouth_out.get("tongue_out", shallow))
	var tongue_basis := Basis(side * (0.0024 + 0.0003 * tongue_out) * tongue_s,
		upv * (0.0014 + 0.0004 * tongue_out) * tongue_s, axis * (0.0024 + 0.0010 * tongue_out) * tongue_s) # 0.0.5hi lingua recolhida lingua menor # 0.0.5fj lingua menor, sem pontinho rosa na retirada # 0.0.5fg lingua menor, sem oval solto # 0.0.5ew lingua menor/chata, sem bola pendurada # 0.0.5bd # malha88 lingua sob a haste legivel # olhos19: lingua recolhe na funda # olhos19: lingua sob a haste legivel
	var tongue_cam_env := OS.get_environment("TONGUE_CAM")
	var tongue_cam := float(tongue_cam_env) if tongue_cam_env != "" else 0.0 # sem offset p/ camera (0,7*ring_r fazia a ponta orbitar a boca ao girar a camera)
	var tongue_pos := ring_c - axis * (0.008 + 0.012 * tongue_out + 0.016 * maxf(lip_pull, 0.0)) \
		- upv * (ring_r * lerpf(0.88, 0.92, shallow)) \
		+ cam_radial0 * ring_r * tongue_cam # 0.0.5bb lingua encaixada, sem oval solto # olhos20: lingua encaixada sob a haste # olhos19: pressiona a haste
	_tongue_tip.global_transform = Transform3D(tongue_basis, tongue_pos)
	var cam_dir := -axis
	if _camera != null:
		cam_dir = (_camera.global_position - ring_c).normalized()
	var cam_radial := cam_dir - axis * cam_dir.dot(axis)
	cam_radial = cam_radial.normalized() if cam_radial.length() > 0.2 else side
	if _saliva.size() == 6 and _blow_entry_hold:
		# Antes da primeira entrada nao ha baba (Lucas 2026-12-27:
		# comeca parada/fora p/ testar; fio so apos contato real).
		for _sd in _saliva:
			_sd.visible = false
		if _saliva_mesh_mi != null:
			_saliva_mesh_mi.visible = false
	elif _saliva.size() == 6:
		if _saliva_mesh_mi != null:
			_saliva_mesh_mi.visible = true
		for _sd in _saliva:
			_sd.visible = true
		# Saliva translucida (Lucas julgou icicle branco na R22): retirada
		# so um pouco mais legivel que o filme base, sem placa branca.
		var exit_saliva := _saliva[1].material_override as StandardMaterial3D
		var exit_gloss := _saliva[0].material_override as StandardMaterial3D
		exit_saliva.albedo_color.a = lerpf(0.018, 0.038, wet_exit) * (0.6 + 0.4 * _phys_value("saliva", 0.5)) # 0.0.5p multiplicador restaurado
		exit_saliva.emission_energy_multiplier = lerpf(0.010, 0.030, wet_exit)
		# Gloss alongado no eixo: de frente (camera no eixo da
		# haste) ele projeta riscos cinza flutuando ao lado do
		# rosto (sonda sem-saliva 2026-12-27, diff media 1,11%);
		# fade por angulo mantem o molhado no perfil/3-4, onde a
		# haste exposta le. SALIVA_GLOSS_FACE=0 volta.
		var gloss_face := 1.0
		if OS.get_environment("SALIVA_GLOSS_FACE") != "0":
			gloss_face = 1.0 - smoothstep(0.45, 0.85, absf(cam_dir0.dot(axis)))
		exit_gloss.albedo_color.a = ((0.05 + 0.23 * _phys_value("saliva", 0.5) * (0.45 + 0.55 * wet_exit)) if OS.get_environment("SALIVA_VOL") != "0" else 0.04 + 0.15 * _phys_value("saliva", 0.5) * (0.45 + 0.55 * wet_exit)) * gloss_face # Lucas 2026-12-27: molhada legivel
		exit_gloss.emission_energy_multiplier = lerpf(0.02, 0.06, wet_exit) * gloss_face
		var exit_gloss2 := _saliva[4].material_override as StandardMaterial3D
		exit_gloss2.albedo_color.a = ((0.04 + 0.18 * _phys_value("saliva", 0.5) * (0.45 + 0.55 * wet_exit)) if OS.get_environment("SALIVA_VOL") != "0" else 0.03 + 0.12 * _phys_value("saliva", 0.5) * (0.45 + 0.55 * wet_exit)) * gloss_face
		exit_gloss2.emission_energy_multiplier = lerpf(0.015, 0.05, wet_exit)
		var lub := clampf(float(_canal_state.get("lubrication", 0.15)), 0.0, 1.0)
		# 0.0.5c: saliva/fluido sao canais fisicos (contato+gravidade),
		# nao fase autorada: molhado segue o canal, queda segue fluido.
		var saliva_phys := _phys_value("saliva", lub)
		var fluid_phys := _phys_value("fluid", 0.0)
		var wet := 0.35 + 0.65 * saliva_phys
		# migra-v55: fio/gota so na retirada/rasa; na media/funda os
		# ganchos brancos flutuavam soltos sob a haste (folha v54
		# perfil). Brilho/camada gradual (gloss) intacto; fio nasce
		# por contato na retirada, igual HyperDeep (brilho antes
		# de fio). SALIVA_HOOK_V55=0 volta.
		var hook_gate := 1.0
		if OS.get_environment("SALIVA_HOOK_V55") != "0":
			hook_gate = clampf(maxf(wet_exit,
				smoothstep(0.35, 0.75, shallow)), 0.0, 1.0)
		# 0: brilho molhado ao longo da haste fora da boca (lubrificacao)
		# Camada 2 (refs novas): brilho mais longo e mais fraco — filme
		# de sheen continuo, nao ovals brancos no zoom.
		# R8: a haste recem-exposta na retirada sai molhada (ref
		# 5edcd3fc t4.4 s) — brilho ganha o termo da retirada.
		var gloss_len := 0.085 + 0.045 * shallow + 0.015 * wet_exit
		# migra-v56: ancora fixa a 105mm punha o brilho alem do toco
		# curto media/funda = riscos cinza flutuando no perfil/3-4
		# (sonda hide=saliva diff 0,39/0,74%). Brilho segue o trecho
		# exposto: perto/curto na funda, longe/longo na retirada.
		# SALIVA_GLOSS_V56=0 volta.
		var gloss_off := 0.105
		var gloss_rad := 0.80
		var gloss_w := 0.0040
		if OS.get_environment("SALIVA_GLOSS_V56") != "0":
			var exposed := clampf(shallow + wet_exit, 0.0, 1.0)
			gloss_off = lerpf(0.040, 0.105, exposed)
			gloss_len *= lerpf(0.45, 1.0, exposed)
			# Elipsoide a 0,80*ring_r do centro flutuava ao lado da
			# haste (sonda hide=saliva0 diff perfil 0,21/3-4 0,35%):
			# cola na superficie e afina na media/funda.
			gloss_rad = lerpf(0.42, 0.80, exposed)
			gloss_w = lerpf(0.0022, 0.0040, exposed)
		_saliva[0].global_transform = Transform3D(
			Basis(side * gloss_w, upv * 0.0020, axis * gloss_len * 0.32), # olhos21: fio de brilho, sem oval cinza
			ring_c - axis * (gloss_off + gloss_len * 0.4) + upv * (ring_r * 0.18) + cam_radial * (ring_r * gloss_rad))
		# 1: fio escorrendo do labio inferior pela haste (estica na retirada)
		# Camada 2: fio mais grosso e mais curto — liga o labio a gota
		# sem o fio invisivel que deixava a gota solta no ar.
		# R8: na retirada o fio ESTICA sobre a haste recem-exposta
		# (+30 mm no pico), ROMPE no fim do ciclo (afina 40% e recolhe
		# metade do esticamento) — d9988248 t2.8→t3.4 s.
		var stretch := 0.030 * wet_exit * (1.0 - 0.5 * snap)
		var strand_len := (0.007 + 0.011 * shallow + stretch * 0.35) * wet * (1.0 + 0.25 * fluid_phys)
		var thin := (1.0 - 0.4 * snap) / sqrt(1.0 + strand_len * 18.0)
		# 0.0.5q: fio viscoelastico preso ao labio inferior e orientado
		# pela gravidade do mundo, nao pelo frame inclinado da cabeca;
		# estica afinando e a gota segue a mesma vertical ao romper.
		var gravity_dir := Vector3.DOWN
		var strand_side := side - gravity_dir * side.dot(gravity_dir)
		strand_side = strand_side.normalized() if strand_side.length() > 0.2 else Vector3.RIGHT
		var strand_axis := strand_side.cross(gravity_dir).normalized()
		var strand_anchor := ring_c - axis * (0.034 + 0.010 * shallow) + cam_radial * (ring_r * 0.82) - upv * (ring_r * 0.72)
		# Porte r4: fio+gota por fase (_saliva[1]/[2]) saem; entra a
		# ponte fisica labio->haste exposta: nasce por contato na
		# funda (ancoras juntas), estica/afina na retirada e rompe
		# por raio critico -- ruptura e fisica, nao snap de fase.
		# Volume conservado; excesso fica no filme (sem sistema de
		# gotas no jogo, declarado). Dose vb/alpha remedida na folha
		# (env SALIVA_VB/SALIVA_A p/ variante; default julgado).
		_saliva[1].visible = false
		# _saliva[2] vira a gota pendente (abaixo); _saliva[5] o pescoco.
		if _saliva_bridge == null:
			var vb_env := OS.get_environment("SALIVA_VB")
			# Dose remedida na folha (saliva-still 2026-12-22):
			# hold2/vb2 zerava o filme das pontas (vb=hold: a ponte
			# bebe o filme inteiro, pe/gota somem) e o fio media
			# 0,06-0,11 mm de diametro na retirada = 0,2 px, invisivel
			# no still. Variantes vb4,5/11 ainda liam ~100 px de diff
			# (fio deitado na haste camufla); a leitura veio de
			# hold>vb (filme nas pontas), vb25 (drool real ~0,025 ml,
			# fio ~0,67 mm com contas), lam0,8 (drenagem capilar
			# viscoelastica lenta: fio persiste segundos, nao 0,16 s),
			# sag0,10 (barriga do fio sob a silhueta da haste) e a
			# gota pendente abaixo. rc0,06 rompe antes do fio virar
			# linha invisivel eterna.
			# Flecha remedida 2026-12-27: sag 0,10 com gap ~58 mm
			# batia no teto de 20 mm e o fio lia colchete branco
			# angular sob a mandibula; 0,015 le fio curvo boca->haste
			# na retirada. SALIVA_SAG=0.10 volta.
			var sag_env := OS.get_environment("SALIVA_SAG")
			_saliva_bridge = SalivaBridgeScript.new(
				{&"vb": float(vb_env) if vb_env != "" else 38.0,
				&"hold": 34.0, &"lam": 0.8, &"rc": 0.06,
				&"sag": float(sag_env) if sag_env != "" else 0.005}) # migra-v48: flecha menor, fio nao le gancho branco no perfil (SALIVA_SAG=0.015 volta)
			_saliva_bridge.add_bridge("labio_haste")
			# Segundo fio lateral mais curto (2026-12-27): um fio so lia
			# V fino discreto no perfil; refs mostram fios multiplos
			# boca->peca apos a remocao. SALIVA_2STRAND=0 volta a um.
			if OS.get_environment("SALIVA_2STRAND") != "0":
				_saliva_bridge.add_bridge("labio_haste_lateral")
			_saliva_mesh_mi = MeshInstance3D.new()
			_saliva_mesh_mi.name = "SalivaBridge"
			_saliva_mesh_mi.mesh = ImmediateMesh.new()
			var bridge_mat := StandardMaterial3D.new()
			bridge_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			bridge_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			var alpha_env := OS.get_environment("SALIVA_A")
			bridge_mat.albedo_color = Color(0.94, 0.99, 1.0,
				float(alpha_env) if alpha_env != "" else 0.68)
			bridge_mat.roughness = 0.03
			bridge_mat.metallic_specular = 1.0
			# Emissao leve igual aos outros elementos de saliva:
			# sem ela o fio translucido some contra a haste na luz
			# do jogo (especular sozinho nao le no still).
			bridge_mat.emission_enabled = true
			bridge_mat.emission = Color(0.55, 0.72, 0.85)
			bridge_mat.emission_energy_multiplier = 0.12 if OS.get_environment("SALIVA_VOL") != "0" else 0.05
			bridge_mat.render_priority = 10
			_saliva_mesh_mi.material_override = bridge_mat
			_saliva_mesh_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			# ImmediateMesh sem AABB util: sem isto o tubo e culled
			# (sonda folha: dose vb14/alpha0,5 nao mudava 1 px).
			_saliva_mesh_mi.custom_aabb = AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4))
			add_child(_saliva_mesh_mi)
		# Ancora A = labio inferior sob a haste; B = parte de baixo
		# da haste exposta. Sonda folha saliva-still: ancora no canto
		# do labio deitava o fio sobre a superficie da haste e ele
		# camuflava (diff ~100 px mesmo com vb200/alpha1, so a ponta
		# aparecia sob a haste). Pendurado sob a haste, o fio le
		# contra fundo/peito com flecha e contas, igual a ref.
		# Na funda A e B coincidem (labio selado na haste, gap
		# 0,5 mm < dc: nasce por contato); na retirada B desliza
		# pela haste molhada recem-exposta seguindo shallow MEDIDO
		# (engajamento), nao wet_exit de fase (sonda: wet_exit=0 na
		# retirada canonica t=0,95), e desce um pouco pela gravidade
		# (filme escorre p/ a parte de baixo da haste).
		var lip_low := ring_c - axis * 0.006 - upv * (ring_r * 0.92) \
			+ cam_radial * (ring_r * 0.38)
		var anchor_a := lip_low * 1000.0
		# Lucas 2026-12-27: fio de baba grudando boca->peca apos a
		# remocao tem que ler no perfil; ancora mais longe na haste
		# exposta (SALIVA_LEN_MM p/ variante).
		var _slen_env := OS.get_environment("SALIVA_LEN_MM")
		var _slen := (float(_slen_env) if _slen_env != "" else 40.0) / 1000.0 # migra-v48: ancora mais perto, arco menor na retirada (SALIVA_LEN_MM=55 volta)
		var anchor_b := (lip_low - axis * (0.0005 + _slen * shallow)
			- cam_radial * (ring_r * 0.10 * shallow)
			+ gravity_dir * (0.016 * shallow)) * 1000.0
		var anchors_a := PackedVector3Array([anchor_a])
		var anchors_b := PackedVector3Array([anchor_b])
		if _saliva_bridge.bridge_count() > 1:
			var lip_side := lip_low + side * (ring_r * 0.55) - upv * (ring_r * 0.18)
			anchors_a.append(lip_side * 1000.0)
			anchors_b.append((lip_side - axis * (0.0005 + _slen * 0.62 * shallow)
				+ gravity_dir * (0.011 * shallow)) * 1000.0)
		if not _saliva_init:
			_saliva_init = true
			for _i in 60:
				_saliva_bridge.step(anchors_a, anchors_a, 1.0 / 60.0, gravity_dir)
		_saliva_bridge.step(anchors_a, anchors_b, _face_dt, gravity_dir)
		(_saliva_mesh_mi.material_override as StandardMaterial3D).albedo_color.a = (float(OS.get_environment("SALIVA_A")) if OS.get_environment("SALIVA_A") != "" else 0.68) * (0.08 + 0.92 * hook_gate)
		_saliva_bridge.build(_saliva_mesh_mi.mesh as ImmediateMesh,
			Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO))
		if OS.get_environment("SALIVA_LOG") != "":
			print("[saliva] mode=", _saliva_bridge.modes[0],
				" dist_mm=", anchor_a.distance_to(anchor_b),
				" thinnest=", _saliva_bridge.thinnest[0],
				" surf=", (_saliva_mesh_mi.mesh as ImmediateMesh).get_surface_count(),
				" a=", anchor_a, " b=", anchor_b,
				" pts0=", _saliva_bridge.points(0)[0],
				" ptsN=", _saliva_bridge.points(0)[11])
		# 2: gota na ponta do fio (menor, junto do fio — ref: gota no
		# labio inferior na retirada, nao blob flutuante)
		# R8: depois do rompimento a gota solta SEGUE DESCENDO (queda
		# própria +16 mm) e pinga no fim do ciclo (fade antes do wrap,
		# novo ciclo recomeça no lábio) — d9988248 t3.4 s.
		var fall := 0.016 * snap + 0.010 * fluid_phys * snap # gravidade do canal fluido
		var dfade := 1.0 - 0.8 * smoothstep(0.96, 0.995, cyc8)
		# _saliva[2] (gota por fase) substituida pela ponte acima.
		# 3: ponte fina de saliva labio->haste no canto da boca
		var bridge_len := 0.020 + 0.030 * shallow
		_saliva[3].global_transform = Transform3D(
			Basis(side * 0.0011, upv * 0.0011, axis * bridge_len * 0.5), # olhos21: ponte fina, sem oval
			ring_c - axis * (0.010 + bridge_len * 0.5) + cam_radial * (ring_r * 0.92) - upv * (ring_r * 0.38))
		# 4: segunda faixa de brilho molhado, lado inferior da haste
		_saliva[4].global_transform = Transform3D(
			Basis(side * 0.0035, upv * 0.0018, axis * gloss_len * 0.28), # olhos21
			ring_c - axis * ((gloss_off - 0.020) + gloss_len * 0.35) - upv * (ring_r * 0.30) + cam_radial * (ring_r * (gloss_rad + 0.06)))
		# Gota pendente + pescoco (_saliva[2]/[5], saliva-still):
		# o fio do queixo por fase sai; entra a gota que forma no
		# labio inferior alimentada pelo filme (taxa segue a saliva
		# fisica do canal), destaca quando o volume vence a retencao
		# capilar (Vcrit ~55 mm3 p/ contato de ~2 mm: gota de
		# ~4,7 mm, legivel no still sem virar icicle), cai so pela
		# gravidade alongando com volume conservado e achata ao
		# tocar o peito (queda de ~60 mm ate a superficie abaixo do
		# queixo nesta pose, aproximacao declarada), some no filme
		# e o ciclo recomeca. Pescoco afina conforme V->Vcrit.
		var drop_anchor := lip_low - axis * 0.018 + cam_radial * (ring_r * 0.22)
		var vcrit := 55.0
		if _drop_mode == 0:
			_drop_vol += 26.0 * saliva_phys * _face_dt
			var r_form := pow(3.0 * _drop_vol / (4.0 * PI), 1.0 / 3.0) * 0.001
			_drop_pos = drop_anchor + gravity_dir * (r_form * 0.85)
			if _drop_vol >= vcrit:
				_drop_mode = 1
				_drop_vel = 0.0
		elif _drop_mode == 1:
			_drop_vel += 9.8 * _face_dt
			_drop_pos += gravity_dir * (_drop_vel * _face_dt)
			if _drop_pos.y < drop_anchor.y - 0.060:
				_drop_mode = 2
				_drop_fade = 0.0
		else:
			_drop_fade += _face_dt
			if _drop_fade > 0.6:
				_drop_mode = 0
				_drop_vol = 4.0
		var drop_r := pow(3.0 * _drop_vol / (4.0 * PI), 1.0 / 3.0) * 0.001
		var drop_sy := 1.15
		var drop_alpha := 0.55 * hook_gate
		if _drop_mode == 1:
			drop_sy = 1.0 + minf(_drop_vel * 0.45, 0.75)
		elif _drop_mode == 2:
			drop_sy = 0.32
			drop_alpha = 0.55 * hook_gate * (1.0 - _drop_fade / 0.6)
		var drop_sxz := drop_r / sqrt(drop_sy)
		_saliva[2].visible = _drop_vol > 6.0
		_saliva[2].global_transform = Transform3D(
			Basis(strand_side * drop_sxz, gravity_dir * (drop_r * drop_sy),
				strand_axis * drop_sxz), _drop_pos)
		var drop_mat := _saliva[2].material_override as StandardMaterial3D
		drop_mat.albedo_color.a = drop_alpha
		drop_mat.emission_energy_multiplier = 0.06
		# Pescoco labio->gota so enquanto forma; afina ate romper.
		var neck_frac := clampf(_drop_vol / vcrit, 0.0, 1.0)
		var neck_r := lerpf(0.0011, 0.00035, neck_frac)
		var neck_top := lip_low + cam_radial * 0.004
		var neck_bot := _drop_pos - gravity_dir * (drop_r * drop_sy * 0.7)
		var neck_mid := (neck_top + neck_bot) * 0.5
		var neck_half := maxf(neck_top.distance_to(neck_bot) * 0.5, 0.0005)
		_saliva[5].visible = _drop_mode == 0 and _drop_vol > 6.0
		_saliva[5].global_transform = Transform3D(
			Basis(strand_side * neck_r, gravity_dir * neck_half,
				strand_axis * neck_r), neck_mid)
		var neck_mat := _saliva[5].material_override as StandardMaterial3D
		neck_mat.albedo_color.a = 0.50 * hook_gate
		neck_mat.emission_energy_multiplier = 0.05
	if has_meta("seal_log"):
		print("[anel] raio_mm ", snapped(ring_r * 1000.0, 0.1), " haste_mm ", snapped(shaft_r * 1000.0, 0.1),
			" proj_mm ", snapped(ring_proj * 1000.0, 0.1),
			" profundidade_mm ", snapped(depth * 1000.0, 0.1), " rasa ", snapped(shallow, 0.01))

func _blow_log_gap(rads: Array, fr: Dictionary, n_pin: int, n_cheek: int) -> void:
	# 0.0.5fs metrica do vao corrigida: espelha o campo de contato
	# (_blow_cavity), nao a origem/raio-maximo-de-setor antigos. A
	# metrica velha media TODOS os verts skin.lips em +-40 mm a partir
	# de uma origem fora do centro contra o maior raio de setor
	# inflado: p10 -32 mm era vertice interno da boca, nao o rim
	# selado, e nunca realimentava o alvo. Agora: linha central real
	# da haste (centro+raio por fatia, como o pin), banda ativa do
	# labio (+-9 mm, estendida na funda pelo envelope da coroa) e so
	# verts do rim a +-20 mm da superficie da haste; vao = r - raio
	# local. Positivo = folga visivel, negativo = labio dentro da
	# haste (pressao/cruzamento), alvo do selo ~+1,5 mm.
	var lips := _blow_verts("skin.lips")
	var piece := _blow_piece_verts()
	if lips.size() < 8 or piece.size() < 8:
		return
	var axis: Vector3 = fr["axis"]
	var origin: Vector3 = fr["origin"]
	var lip_c: Vector3 = fr["lip_c"]
	var off := lip_c - origin
	off = off - axis * off.dot(axis)
	var cl := _blow_cl_cache if not _blow_cl_cache.is_empty() else _blow_centerline(piece, fr)
	var deep_gate := smoothstep(0.050, 0.058, float(_canal_state.get("depth", 0.0)))
	var corona_env := 0.0
	if deep_gate > 0.0:
		corona_env = _blow_corona_env(piece, fr, cl)
	var along_min := -0.009 - 0.030 * deep_gate
	var along_max := 0.009 + 0.029 * deep_gate
	# Por setor angular: o selo visivel e a superficie do labio mais
	# perto da haste vindo de fora; verts da massa/bolsa dentro do
	# volume da haste sao tecido escondido, nao vao. Sem vert fora
	# no setor, o vao do setor e a penetracao (negativo).
	var side: Vector3 = fr["side"]
	var upv: Vector3 = fr["up"]
	var sector_gap: Array = []
	sector_gap.resize(16)
	var sector_in: Array = []
	sector_in.resize(16)
	for i in 16:
		sector_gap[i] = 999.0
		sector_in[i] = -999.0
	var rim_r: Array = []
	for p in lips:
		var rel: Vector3 = p - origin
		var along := rel.dot(axis)
		if along < along_min or along > along_max:
			continue
		var at := _blow_cl_at(cl, along)
		if at.is_empty():
			continue
		var center: Vector3 = at["center"]
		var radial := p - center
		radial = radial - axis * radial.dot(axis)
		var r := radial.length()
		var goal: float = float(at["radius"]) # raio local da fatia; envelope da coroa e alvo de pin, nao superficie
		if goal < 0.01:
			continue
		var gap := r - goal
		if absf(gap) > 0.030:
			continue # longe da superficie: nao e o rim do selo
		var ang := atan2(radial.dot(upv), radial.dot(side))
		var ia := clampi(int(floor((ang + PI) / TAU * 16.0)), 0, 15)
		if gap >= 0.0:
			sector_gap[ia] = minf(float(sector_gap[ia]), gap)
		else:
			sector_in[ia] = maxf(float(sector_in[ia]), gap)
		rim_r.append(r)
	var gaps: Array = []
	for i in 16:
		if float(sector_gap[i]) < 900.0:
			gaps.append(float(sector_gap[i]))
		elif float(sector_in[i]) > -900.0:
			gaps.append(float(sector_in[i]))
	if gaps.size() < 8:
		_seal_gap_p10_mm = 999.0 # sem rim medivel: invalida, nao realimenta
		return
	gaps.sort()
	rim_r.sort()
	var frame := _time
	var phase := -1.0
	var frac := -1.0
	if _pose != null and _pose.has_method("frame_for_time"):
		frame = _pose.frame_for_time(_time)
		phase = _pose._loop_phase(frame)
		frac = _pose.lip_fraction(frame)
	var p10g: float = float(gaps[gaps.size() / 2]) # mediana dos setores: p10 era o 2o pior setor e instabilizava o alvo
	_seal_gap_p10_mm = p10g * 1000.0 ## 0.0.5fs vao do rim p/ realimentar alvo
	var pior: float = float(gaps[0])
	var anel: float = float(rim_r[rim_r.size() / 2])
	var at0 := _blow_cl_at(cl, 0.0)
	var shaft_r: float = float(at0["radius"]) if not at0.is_empty() else 0.0
	print("[selo] frame ", snapped(frame, 0.1), " fase ", snapped(phase, 0.01), " frac ", snapped(frac, 0.01), " rim_p50_mm ", snapped(anel * 1000.0, 0.1), " haste_r_mm ", snapped(shaft_r * 1000.0, 0.1), " vao_med_mm ", snapped(p10g * 1000.0, 0.1), " vao_pior_mm ", snapped(pior * 1000.0, 0.1), " rim_n ", gaps.size(), " fora_eixo_mm ", snapped(off.length() * 1000.0, 0.1), " n_pin ", n_pin, " n_cheek ", n_cheek)
	_blow_log_tongue()


func _blow_log_tongue() -> void:
	if _skeleton == null:
		return
	var ti := _skeleton.find_bone("DEF-tongue.002")
	var li := _skeleton.find_bone("DEF-lip.B.L")
	if ti < 0 or li < 0:
		return
	var tip := _skeleton.to_global(_skeleton.get_bone_global_pose(ti).origin)
	var lipb := _skeleton.to_global(_skeleton.get_bone_global_pose(li).origin)
	var lips := _blow_verts("skin.lips")
	var best := tip.distance_to(lipb)
	if lips.size() > 8:
		var c := _vmean(lips)
		for p in lips:
			if p.y > c.y:
				continue
			best = minf(best, tip.distance_to(p))
	print("[lingua] ponta_labio_mm ", snapped(best * 1000.0, 0.1), " ponta_osso_mm ", snapped(tip.distance_to(lipb) * 1000.0, 0.1))


func _blow_flush() -> void:
	if _model == null or _blow_over.is_empty():
		return
	# Perf S25 (Lucas: desempenho no S25): rebuild de ArrayMesh
	# inteiro por frame (todas as superficies + blend shapes do
	# corpo/cabeca) era ~63 ms locais. Agora update de regiao
	# in-place (vertex/normal/skin) numa copia unica da malha por
	# MI: mesmos vertices/normais/pesos, blend shapes e materiais
	# intactos, sem realocar/upload do resto. PERF_FLUSH=0 volta
	# ao rebuild. AABB custom larga evita culling pelo repouso.
	var in_place := OS.get_environment("PERF_FLUSH") != "0"
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var id := mi.get_instance_id()
		if not _blow_over.has(id) or mi.mesh == null or not (mi.mesh is ArrayMesh):
			continue
		var over: Dictionary = _blow_over[id]
		var bw: Dictionary = _blow_bw[id] if _blow_bw.has(id) else {}
		if in_place and _blow_flush_in_place(mi, id, over, bw):
			continue
		var mesh := mi.mesh as ArrayMesh
		var rebuilt := ArrayMesh.new()
		rebuilt.blend_shape_mode = mesh.blend_shape_mode
		for b in mesh.get_blend_shape_count():
			rebuilt.add_blend_shape(mesh.get_blend_shape_name(b))
		for s in mesh.get_surface_count():
			var arr: Array = mesh.surface_get_arrays(s)
			if over.has(s):
				if over[s] is Dictionary:
					arr[Mesh.ARRAY_VERTEX] = over[s]["v"]
					if (over[s] as Dictionary).has("n"):
						arr[Mesh.ARRAY_NORMAL] = over[s]["n"]
				else:
					arr[Mesh.ARRAY_VERTEX] = over[s]
			if bw.has(s):
				var rec: Dictionary = bw[s]
				arr[Mesh.ARRAY_BONES] = rec["b"]
				arr[Mesh.ARRAY_WEIGHTS] = rec["w"]
			rebuilt.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, mesh.surface_get_blend_shape_arrays(s))
			rebuilt.surface_set_material(rebuilt.get_surface_count() - 1, mesh.surface_get_material(s))
		mi.mesh = rebuilt


func _blow_flush_in_place(mi: MeshInstance3D, id: int, over: Dictionary, bw: Dictionary) -> bool:
	var info: Dictionary = _blow_flush_info.get(id, {})
	if info.is_empty():
		var mesh0 := mi.mesh as ArrayMesh
		var surfs := {}
		for s in over.keys():
			var si := int(s)
			if si < 0 or si >= mesh0.get_surface_count():
				return false
			var fmt := mesh0.surface_get_format(si)
			var arr0: Array = mesh0.surface_get_arrays(si)
			var nv: int = (arr0[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			if nv == 0 or RenderingServer.mesh_surface_get_format_vertex_stride(fmt, nv) != 12:
				return false
			var nstride := RenderingServer.mesh_surface_get_format_normal_tangent_stride(fmt, nv)
			if nstride not in [4, 8]:
				return false
			var noff := RenderingServer.mesh_surface_get_format_offset(fmt, nv, Mesh.ARRAY_NORMAL)
			var data := RenderingServer.mesh_get_surface(mesh0.get_rid(), si)
			var vbytes: PackedByteArray = data.get("vertex_data", PackedByteArray())
			if vbytes.size() < noff + nstride * nv:
				return false
			surfs[si] = {
				"n": nv,
				"voff": RenderingServer.mesh_surface_get_format_offset(fmt, nv, Mesh.ARRAY_VERTEX),
				"noff": noff,
				"nstride": nstride,
				"boff": RenderingServer.mesh_surface_get_format_offset(fmt, nv, Mesh.ARRAY_BONES),
				"woff": RenderingServer.mesh_surface_get_format_offset(fmt, nv, Mesh.ARRAY_WEIGHTS),
				"pnorm": vbytes.slice(noff, noff + nstride * nv),
			}
		# Copia unica: nao mutar o recurso importado compartilhado.
		mi.mesh = mesh0.duplicate() as ArrayMesh
		mi.custom_aabb = AABB(Vector3(-1.0, -1.0, -1.0), Vector3(2.0, 3.0, 2.0))
		info = {"surfs": surfs}
		_blow_flush_info[id] = info
	var mesh := mi.mesh as ArrayMesh
	var surfs2: Dictionary = info["surfs"]
	for s in over.keys():
		var si := int(s)
		if not surfs2.has(si):
			return false
		var rec: Dictionary = surfs2[si]
		var nv: int = rec["n"]
		var verts: PackedVector3Array
		var normals := PackedVector3Array()
		if over[s] is Dictionary:
			verts = over[s]["v"]
			if (over[s] as Dictionary).has("n"):
				normals = over[s]["n"]
		else:
			verts = over[s]
		if verts.size() != nv:
			return false
		mesh.surface_update_vertex_region(si, int(rec["voff"]), verts.to_byte_array())
		if normals.size() == nv:
			var nupd: PackedInt32Array = over[s].get("nupd", PackedInt32Array()) if over[s] is Dictionary else PackedInt32Array()
			# 1o flush escreve o campo de normais inteiro (rebuild
			# antigo escrevia todas); depois so as que mudaram.
			if not bool(rec.get("ninit", false)):
				rec["ninit"] = true
				nupd = PackedInt32Array()
				nupd.resize(nv)
				for vi in nv:
					nupd[vi] = vi
			if not nupd.is_empty():
				var pnorm: PackedByteArray = rec["pnorm"]
				var nstride: int = rec["nstride"]
				for vi in nupd: # perf: so normal que mudou
					var enc := normals[vi].octahedron_encode()
					pnorm.encode_u16(vi * nstride, clampi(roundi(enc.x * 65535.0), 0, 65535))
					pnorm.encode_u16(vi * nstride + 2, clampi(roundi(enc.y * 65535.0), 0, 65535))
				mesh.surface_update_vertex_region(si, int(rec["noff"]), pnorm)
		if bw.has(s):
			var bwrec: Dictionary = bw[s]
			var bones: PackedInt32Array = bwrec["b"]
			var weights: PackedFloat32Array = bwrec["w"]
			var per := bones.size() / maxi(nv, 1)
			if per > 0 and weights.size() == bones.size():
				# skin_data e intercalado por vertice (bones+weights
				# no stride), nao dois blocos contiguos.
				var sstride := per * 4
				var sbytes := PackedByteArray()
				sbytes.resize(nv * sstride)
				for vi in nv:
					for k in per:
						sbytes.encode_u16(vi * sstride + k * 2, clampi(bones[vi * per + k], 0, 65535))
						sbytes.encode_u16(vi * sstride + per * 2 + k * 2, clampi(roundi(weights[vi * per + k] * 65535.0), 0, 65535))
				mesh.surface_update_skin_region(si, 0, sbytes)
	return true


func _blow_skin_one(rest: Vector3, bones: PackedInt32Array, weights: PackedFloat32Array, per: int, vi: int, xf: Array) -> Vector3:
	var p := Vector3.ZERO
	var wsum := 0.0
	for k in per:
		var w := weights[vi * per + k]
		if w < 0.001:
			continue
		p += ((xf[bones[vi * per + k]] as Transform3D) * rest) * w
		wsum += w
	if wsum <= 0.0:
		return rest
	return p / wsum


func _blow_eye_w(bones: PackedInt32Array, weights: PackedFloat32Array, per: int, vi: int, skin: Skin, include_brow := true) -> bool:
	for k in per:
		var w := weights[vi * per + k]
		if w < 0.12:
			continue
		var bi: int = bones[vi * per + k]
		if bi < 0 or bi >= skin.get_bind_count():
			continue
		var nm: String = String(skin.get_bind_name(bi)).to_lower()
		if nm.contains("lid") or nm.contains("eye") or nm.contains("lash") or (include_brow and nm.contains("brow")):
			return true
	return false


func _blow_cheek(bones: PackedInt32Array, weights: PackedFloat32Array, per: int, vi: int, skin: Skin) -> bool:
	var best_w := 0.0
	var best := ""
	for k in per:
		var w := weights[vi * per + k]
		if w <= best_w:
			continue
		best_w = w
		var bi: int = bones[vi * per + k]
		if bi >= 0 and bi < skin.get_bind_count():
			best = skin.get_bind_name(bi).to_lower()
	return best.contains("cheek")


func _blow_verts(mat_name: String) -> PackedVector3Array:
	var out := PackedVector3Array()
	if _model == null or _skeleton == null:
		return out
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or mi.skin == null or not (mi.mesh is ArrayMesh):
			continue
		var mesh := mi.mesh as ArrayMesh
		var xf := _bind_xf(mi, _skeleton)
		for s in mesh.get_surface_count():
			var mat := mesh.surface_get_material(s)
			if mat == null or String(mat.resource_name) != mat_name:
				continue
			var arr: Array = mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
			var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
			# Perf flush in-place: surface_get_arrays devolve o rest;
			# a leitura historica era a malha deformada do rebuild.
			# Override vigente preserva a equivalencia da folha.
			var _over: Dictionary = _blow_over.get(mi.get_instance_id(), {})
			if _over.has(s):
				var _od = _over[s]
				if _od is Dictionary and (_od as Dictionary).has("v"):
					verts = ((_od as Dictionary)["v"] as PackedVector3Array).duplicate()
				elif _od is PackedVector3Array:
					verts = (_od as PackedVector3Array).duplicate()
			var _bw: Dictionary = _blow_bw.get(mi.get_instance_id(), {})
			if _bw.has(s):
				bones = _bw[s]["b"]
				weights = _bw[s]["w"]
			if verts.is_empty() or bones.is_empty():
				continue
			# 0.0.5fs morph entra na leitura: sem boca_abre o rim
			# media fechado e o vao lia -14 mm mesmo selado na tela.
			var bs_arrays: Array = mesh.surface_get_blend_shape_arrays(s)
			for b in mini(bs_arrays.size(), mesh.get_blend_shape_count()):
				var bv: float = mi.get_blend_shape_value(b)
				if absf(bv) < 0.001:
					continue
				var delta: PackedVector3Array = (bs_arrays[b] as Array)[Mesh.ARRAY_VERTEX]
				for vi in mini(verts.size(), delta.size()):
					verts[vi] += delta[vi] * bv
			var per := bones.size() / verts.size()
			for vi in verts.size():
				out.append(_blow_skin_one(verts[vi], bones, weights, per, vi, xf))
	return out


func _blow_piece_verts() -> PackedVector3Array:
	var out := PackedVector3Array()
	if _penis == null or _penis_skeleton == null:
		return out
	for node in _penis.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if String(mi.name) in ["XrayPieceGhost", "SalivaShell"]:
			continue
		if mi.mesh == null or mi.skin == null or not (mi.mesh is ArrayMesh):
			continue
		var xf := _bind_xf(mi, _penis_skeleton)
		var mesh := mi.mesh as ArrayMesh
		var snap: Dictionary = _piece_snap.get(mi.get_instance_id(), {})
		for s in mesh.get_surface_count():
			# Perf S25: verts deformados cacheados pela curva.
			var verts: PackedVector3Array
			var bones: PackedInt32Array
			var weights: PackedFloat32Array
			if snap.has(s):
				verts = snap[s]["cur"]
				bones = snap[s]["b"]
				weights = snap[s]["w"]
			else:
				var arr: Array = mesh.surface_get_arrays(s)
				verts = arr[Mesh.ARRAY_VERTEX]
				bones = arr[Mesh.ARRAY_BONES]
				weights = arr[Mesh.ARRAY_WEIGHTS]
			if verts.is_empty() or bones.is_empty():
				continue
			var per := bones.size() / verts.size()
			for vi in verts.size():
				out.append(_blow_skin_one(verts[vi], bones, weights, per, vi, xf))
	return out


## Peca ORIGINAL skinada (snapshot pre-curva): mesma topologia/pesos
## da malha atual, vertices do snapshot. Antes do primeiro drive o
## snapshot nao existe e a malha atual ainda e a original.
func _blow_piece_verts_snap() -> PackedVector3Array:
	var out := PackedVector3Array()
	if _penis == null or _penis_skeleton == null:
		return out
	for node in _penis.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if String(mi.name) in ["XrayPieceGhost", "SalivaShell"]:
			continue
		if mi.mesh == null or mi.skin == null or not (mi.mesh is ArrayMesh):
			continue
		var xf := _bind_xf(mi, _penis_skeleton)
		var mesh := mi.mesh as ArrayMesh
		var snap: Dictionary = _piece_snap.get(mi.get_instance_id(), {})
		for s in mesh.get_surface_count():
			var verts: PackedVector3Array
			var bones: PackedInt32Array
			var weights: PackedFloat32Array
			if snap.has(s):
				verts = snap[s]["v"]
				bones = snap[s]["b"]
				weights = snap[s]["w"]
			else:
				var arr: Array = mesh.surface_get_arrays(s)
				verts = arr[Mesh.ARRAY_VERTEX]
				bones = arr[Mesh.ARRAY_BONES]
				weights = arr[Mesh.ARRAY_WEIGHTS]
			if verts.is_empty() or bones.is_empty():
				continue
			var per := bones.size() / verts.size()
			for vi in verts.size():
				out.append(_blow_skin_one(verts[vi], bones, weights, per, vi, xf))
	return out


func _bind_xf(mi: MeshInstance3D, skel: Skeleton3D) -> Array:
	# Perf S25: mapa nome->osso e indices de bind cacheados; por
	# frame so os transforms (927 binds x varias malhas).
	# Chave string: id*1000003 transbordava int64 e colidia entre
	# malhas (bind errado -> canal/rosto deformados, folha perf).
	var key := "%d:%d" % [mi.get_instance_id(), skel.get_instance_id()]
	var bind_idx: PackedInt32Array = _bind_bone_idx.get(key, PackedInt32Array())
	if bind_idx.size() != mi.skin.get_bind_count():
		var bone_of := {}
		for i in skel.get_bone_count():
			bone_of[skel.get_bone_name(i)] = i
		bind_idx = PackedInt32Array()
		bind_idx.resize(mi.skin.get_bind_count())
		for b in mi.skin.get_bind_count():
			bind_idx[b] = int(bone_of.get(mi.skin.get_bind_name(b), -1))
		_bind_bone_idx[key] = bind_idx
	var xf: Array = []
	xf.resize(mi.skin.get_bind_count())
	var gxf := skel.global_transform
	for b in mi.skin.get_bind_count():
		var bi: int = bind_idx[b]
		xf[b] = Transform3D.IDENTITY if bi < 0 else gxf * skel.get_bone_global_pose(bi) * mi.skin.get_bind_pose(b)
	return xf


func _vmean(pts: PackedVector3Array) -> Vector3:
	var acc := Vector3.ZERO
	if pts.is_empty():
		return acc
	for p in pts:
		acc += p
	return acc / float(pts.size())


## Centro da abertura no plano labial. O loop interno (40 segmentos,
## indices 80-119 da skin.lips da boca.fonte) e a boca anatomica.
## A media de todos os loops fica ~5 mm abaixo, e a mira antiga
## descia mais 10 mm em cima disso: a haste entrava no queixo.
## O offset e perpendicular ao eixo de contato, entao a profundidade
## medida no mesmo ponto nao muda. AIM_COMP segue so ao longo do eixo.
func _blow_mouth_entry(caxis: Vector3) -> Vector3:
	var lips := _blow_lips_snapshot()
	if lips.size() < 8:
		return Vector3.ZERO
	var center := _vmean(lips)
	if lips.size() >= 120:
		var acc := Vector3.ZERO
		for i in range(80, 120):
			acc += lips[i]
		center = acc / 40.0
	var aim_comp := 0.0
	var env := OS.get_environment("AIM_COMP")
	if env != "":
		aim_comp = float(env)
	# AIM_LEGACY=1: queda de 10 mm da rodada anterior (folha base).
	if OS.get_environment("AIM_LEGACY") == "1":
		var up_aim := caxis.cross(Vector3.UP).cross(caxis).normalized()
		return _vmean(lips) + caxis * (0.012 + aim_comp) - up_aim * 0.010
	var entry := center + Vector3.UP * _aim_center_dy() + caxis * (0.012 + aim_comp)
	# migra-v94 gate acima.
	# migra-v93: mira -11mm centra haste externa no circulo labial
	# media/funda/retirada (Lucas: parecia mirando ao lado da boca;
	# +8/+14/+20 circulo vazio, -17 retirada sai, -11 julgada);
	# AIM_SIDE_MM=0 volta. Perpendicular ao eixo: profundidade intacta.
	var _as_env := OS.get_environment("AIM_SIDE_MM")
	var _side_aim := caxis.cross(Vector3.UP).normalized()
	# migra-v96: mira por profundidade — +4mm media/retirada centra
	# a haste no circulo da pele (Lucas: mirando ao lado da boca na
	# media), -14mm so na funda onde o loop sai p/ o lado; blend
	# suave por engajamento 0,88..1,0, sem salto. AIM_SIDE_MM=-14 volta.
	var _eng := 0.5
	if _pose != null and _pose.has_method("engagement_fraction") and _pose.has_method("frame_for_time"):
		_eng = clampf(float(_pose.engagement_fraction(_pose.frame_for_time(_time))), 0.0, 1.0)
	var _aim_media := float(OS.get_environment("AIM_MEDIA_MM")) if OS.get_environment("AIM_MEDIA_MM") != "" else 2.0 # migra-v123 gate acima # migra-v122: aim-6/-10+rimout0,02 haste centrada arco completo funda/media sem tubo perfil (rimout/lipk/up10/sec72/left125/slv28 sem ganho ou alvo); AIM_MEDIA_MM=-10 AIM_DEEP_MM=-14 RIM_OUT=0.014 volta # migra-v119 gate acima # migra-v118 gate acima # migra-v107: mira media-26/funda-30 centra haste no arco labial media/funda (Lucas mirando ao lado; -14/-20 arco vazio esquerda, -30/-38 haste esquerda arco); AIM_MEDIA_MM=-18 AIM_DEEP_MM=-26 volta; migra-v105 gate acima; migra-v104: mira -14/-20 com fase engajamento centra haste no circulo media/funda sem vazar retirada (Lucas mirando ao lado; aim+8/+16 circulo vazio, side26/slv52/slvside quase nao movem, nosleeve prova circulo pele); AIM_MEDIA_MM=-6 AIM_DEEP_MM=-10 V104_AIM_PHASE=0 volta; migra-v102 gate acima; migra-v99 gate acima; migra-v98: mira media -10+manga0,72/0,20 haste cruza circulo media, arco fecha funda, retirada centrada (aim-2 circulo vazio, aim-14 espinho retirada, lift60 circulo vazio funda); AIM_MEDIA_MM=-6 V64_R=0.60 V64_LEN=0.14 volta; migra-v97: mira media -6+manga0,60/0,14 haste cruza circulo media, arco fecha funda, retirada centrada (aim+4 circulo vazio esquerda, aimconst-4 funda vazia, sec100/lift60 menores); AIM_MEDIA_MM=4 V64_R=0.68 V64_LEN=0.18 volta
	var _aim_deep := float(OS.get_environment("AIM_DEEP_MM")) if OS.get_environment("AIM_DEEP_MM") != "" else -2.0 # migra-v123 gate acima # migra-v122 gate acima # migra-v119 gate acima # migra-v118 gate acima # migra-v107 gate acima; migra-v105 gate acima; migra-v104 gate acima; migra-v102 gate acima; migra-v99 gate acima
	var _aim_mm := float(_as_env) if _as_env != "" else lerpf(_aim_media, _aim_deep, smoothstep(0.88, 1.0, _eng))
	if _as_env == "" and OS.get_environment("V104_AIM_PHASE") != "0":
		_aim_mm = lerpf(-6.0, _aim_mm, smoothstep(0.060, 0.090, float(_canal_state.get("depth", 0.0)))) # migra-v104: retirada mantem -6, media/funda -14/-20 por profundidade
	entry += _side_aim * _aim_mm / 1000.0
	# A fenda da pele e o loop da fonte nao sao o mesmo centro: na
	# funda o loop sai ~10 mm para o lado da fenda e a haste, mirada
	# nele, deixa o buraco preto ao lado. O deslocamento e so
	# perpendicular ao eixo — profundidade e lateral medidas no
	# mesmo ponto nao mudam. AIM_SLIT=0 volta ao loop.
	# Com boca_haste (boca refeita na fonte) o anel labial e o loop:
	# um centro so (fenda/loop/mira) e a mira volta ao loop --
	# mira na fenda media lateral 4,7 mm na funda, no loop 0,08 mm
	# (folha boca-fonte 2026-12-23, mesma camera/medida).
	var _has_haste := false
	if _model != null:
		var _src := _model.find_child("boca_fonte", true, false) as MeshInstance3D
		_has_haste = _src != null and _src.find_blend_shape_by_name("boca_haste") >= 0
	if OS.get_environment("AIM_SLIT") != "0" and not _has_haste:
		var slit := _skin_slit_center()
		if slit != Vector3.ZERO:
			var delta := slit - center
			delta = delta - caxis * delta.dot(caxis)
			entry += delta
	return entry


## Centro geometrico da fenda em skin.face.003 (elipse do corte,
## nao a media dos verts — a borda de cima e mais densa e puxava
## o centro 5 mm). Indices cacheados; so os 4 extremos sao
## skinados por quadro.
func _skin_slit_center() -> Vector3:
	if _model == null or _skeleton == null:
		return Vector3.ZERO
	if _slit_mi == null:
		_blow_snapshot()
		var rx := 0.020
		var ry := 0.005
		var cy := 1.5865
		for node in _model.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			if not _blow_snap.has(mi.get_instance_id()):
				continue
			var pack: Dictionary = _blow_snap[mi.get_instance_id()]
			for s in pack.keys():
				if String(pack[s]["mat"]) != "skin.face.003":
					continue
				var verts: PackedVector3Array = pack[s]["v"]
				var idx: PackedInt32Array = pack[s]["idx"]
				var ec := {}
				var ti := 0
				while ti + 2 < idx.size():
					for e in 3:
						var va: int = idx[ti + e]
						var vb: int = idx[ti + (e + 1) % 3]
						var key := "%d_%d" % [mini(va, vb), maxi(va, vb)]
						ec[key] = int(ec.get(key, 0)) + 1
					ti += 3
				var rim: Array = []
				for key in ec.keys():
					if int(ec[key]) != 1:
						continue
					var parts: PackedStringArray = String(key).split("_")
					for ps in parts:
						var vi := int(ps)
						if vi < 0 or vi >= verts.size() or rim.has(vi):
							continue
						var p: Vector3 = verts[vi]
						var ell := (p.x / rx) * (p.x / rx) + ((p.y - cy) / ry) * ((p.y - cy) / ry)
						if ell > 0.45 and ell < 1.8 and p.z > 0.08 and absf(p.x) < 0.028:
							rim.append(vi)
				if rim.size() < 8:
					continue
				var i_min_x := int(rim[0])
				var i_max_x := i_min_x
				var i_min_y := i_min_x
				var i_max_y := i_min_x
				for vi2 in rim:
					var q: Vector3 = verts[vi2]
					if q.x < verts[i_min_x].x:
						i_min_x = vi2
					if q.x > verts[i_max_x].x:
						i_max_x = vi2
					if q.y < verts[i_min_y].y:
						i_min_y = vi2
					if q.y > verts[i_max_y].y:
						i_max_y = vi2
				_slit_mi = mi
				_slit_surf = int(s)
				_slit_ids = [i_min_x, i_max_x, i_min_y, i_max_y]
	if _slit_mi == null or not _blow_snap.has(_slit_mi.get_instance_id()):
		return Vector3.ZERO
	var pack2: Dictionary = _blow_snap[_slit_mi.get_instance_id()]
	if not pack2.has(_slit_surf):
		return Vector3.ZERO
	var src: PackedVector3Array = pack2[_slit_surf]["v"]
	var bones: PackedInt32Array = pack2[_slit_surf]["b"]
	var weights: PackedFloat32Array = pack2[_slit_surf]["w"]
	var xf: Array = _bind_xf(_slit_mi, _skeleton)
	var per := bones.size() / maxi(src.size(), 1)
	var acc := Vector3.ZERO
	var n := 0
	for vi3 in _slit_ids:
		var vi4 := int(vi3)
		if vi4 < 0 or vi4 >= src.size():
			continue
		acc += _blow_skin_one(src[vi4], bones, weights, per, vi4, xf)
		n += 1
	if n == 0:
		return Vector3.ZERO
	return acc / float(n)
