extends "res://ui/menu_v2/pose_stage_core.gd"

func _frame_camera() -> void:
	_camera.fov = 50.0
	var eye := DEFAULT_EYE
	var look := DEFAULT_LOOK
	if _pose.has_method("camera_eye") and _pose.has_method("camera_look"):
		# Base: já em coordenadas Godot.
		eye = _pose.camera_eye()
		look = _pose.camera_look()
		var vp0 := _camera.get_viewport().get_visible_rect().size
		if vp0.y > vp0.x and _pose_id in ["ass", "titjob", "amazon", "ride"]:
			# malha61 retrato (celular): camera de paisagem deixava o par
			# na metade inferior com topo vazio. Fecha na mesma linha de
			# mira so no retrato; paisagem intacta.
			var pull_p := 0.70 if _pose_id == "ass" else (0.84 if _pose_id == "titjob" else (0.97 if _pose_id == "amazon" else 0.87)) # 0.0.5eo par maior amazon/ride, cabeca inteira
			# 0.0.5dk ride fecha mais no retrato (0,96->0,92), par maior sem cortar cabelo/cadeira.
			# 0.0.5cz par inteiro no retrato: titjob fecha sem vazio lateral,
			# amazon/ride recuam p/ perna/cabelo/cadeira nao cortarem.
			if _pose_id == "titjob":
				look += Vector3(0.06, 0.07, 0.06) # 0.0.5eb margem do cabelo sem encolher o par
			elif _pose_id == "amazon":
				look.y -= 0.13 # 0.0.5es par sobe, topo vazio some
				_camera.fov = 44.0 # 0.0.5es amazon perspectiva achata rosto
				look.y += 0.0 # 0.0.5en amazon sobe menos, cabeca inteira # 0.0.5ef cabeca dela amazon em proporcao, par sobe
				# 0.0.5ee par sobe no retrato, cabeca dela em proporcao
			elif _pose_id == "ride":
				look += Vector3(-0.07, 0.16, 0.0) # 0.0.5ee cabeca dela sai da borda esquerda
			eye = look + (eye - look) * pull_p
		if _pose_id == "blow_grossa":
			# GAP 1 (PLANO_GLM_BLOW_REFERENCIAS §GAP 1): composição
			# retrato e paisagem com as constantes do palco (acima),
			# escolhidas pelo aspecto da janela.
			var vp := _camera.get_viewport().get_visible_rect().size
			var aspect := vp.aspect() if vp.y > 0.0 else 16.0 / 9.0
			if aspect >= 1.0:
				# Paisagem: par alternativo na mesma linha de mira, recuo
				# curto e alvo no peito — cintura corta o rodapé, sem a
				# faixa preta do pull largo nem o corpo dele inteiro.
				# R13 (2026-12-17): fov 50→42 e alvo 0,72→0,74 — fecha o
				# quadro (menos faixa escura no topo, corte mais perto da
				# cintura como na ref d9988248) com GUARDA NUMERICA de
				# cabeca inteira: margem do topo da cabeca/franja ≥ 20 px
				# medida nas 8 fases (t00..t95) contra o estado GAP1
				# (margem 77–83 px). fov 34 da camada 2 cortava a cabeca
				# (revertido); 42 com mira 0,74 mantém folga medida.
				look = GROSSA_CAMERA_LOOK_LAND + Vector3(0.0, 0.03, 0.0) # malha40
				eye = look + (GROSSA_CAMERA_EYE_LAND - look) * 1.12 # malha40: cabeca/peitos inteiros, patch fora
				_camera.fov = 46.0 # loop32c paisagem peitos inteiros
			else:
				# Retrato (celular): a camera fixa de paisagem virava close
				# gigante com a cabeca cortada (teste do Lucas no aparelho).
				# Recuo curto na linha do retrato: cabeca perto do topo,
				# cintura corta o quadro (ref 5e). O pull 2,05 antigo
				# revelava o corpo inteiro diagonal com a perna dele no
				# quadro. Camada 2: fov 36 fecha no torso — corta na cintura
				# (patch so encosta no canto) sem cortar a cabeca (folha lida;
				# fov 40/dy 0,20 cortava o topo da cabeca).
				# R15 (2026-12-17): mira 0,13 -> 0,065 — sobe o alvo ~65 mm
				# (~140 px no quadro): o sliver do patch.mesh.anatomica no
				# canto inferior (a 50 px da borda, x 549–556, t00/t50/t90)
				# sai do quadro e a cabeca inteira ganha margem de topo
				# medida (0 -> ~30 px, guarda >= 20 px, mesmo criterio da
				# R13). Sonda fov 50 na mesma mira mediu o corte do cabelo
				# (~23 px acima do quadro em 0,13->0,09) para dimensionar
				# o valor unico; 0,095/0,09 deixavam o cabelo cortado.
				look.y -= 0.075 # 0.0.5f quadro sobe, topo vazio some # 0.0.5 patch fora do rodapé: mira desce, peitos inteiros sem topo vazio, patch fora
				look.x += 0.05 # 0.0.5f boca sai da borda esquerda # 0.0.5 boca dentro do quadro (ref d9988248 3/4)
				var pull := clampf(0.58 / maxf(aspect, 0.2), 1.0, 1.04) * 1.00 # 0.0.5f fecha no rosto/boca # 0.0.5 recuo: rosto/boca legiveis
				eye = look + (GROSSA_CAMERA_EYE - look) * pull
				eye.x -= 0.34 # 0.0.5bc HyperDeep visual orbita frontal-lateral, selo na frente da haste # 0.0.5 orbita p/ 3/4 frontal, olho/boca leem
				_camera.fov = 39.0 # 0.0.5f
	elif _pose.has_method("camera_pos"):
		# Cum: camera_pos/hips_pos estão em mundo do Blender (Z é a
		# altura) — converte (x, y, z) Blender -> (x, z, y) Godot.
		eye = _blender_to_godot(_pose.camera_pos())
		if _pose.has_method("hips_pos"):
			look = _blender_to_godot(_pose.hips_pos())
		# A câmera explícita corta o topo da cabeça: o crânio está a
		# 30,3° do eixo de visão (limite 25°; o cabelo, a 33,3°).
		# Sobe o alvo 1/4 do caminho pelve→cabeça e afasta a câmera
		# 1,15× — medido: o crânio fica a 21,8° e o cabelo a 24,5°,
		# a pelve continua a 4,3° do eixo (close-up preservado,
		# distância 0,85 m → 0,94 m).
		var head_idx: int = _bone_index.get("DEF-spine.006", -1)
		if head_idx >= 0:
			var head_xf: Transform3D = _skeleton.get_bone_global_pose(head_idx)
			var head_pos: Vector3 = _skeleton.global_transform * head_xf.origin
			look = look + (head_pos - look) * 0.25
			eye = look + (eye - look) * 1.15
	else:
		var framing := _framing_dict()
		if not framing.is_empty():
			var face := _face_for(framing)
			var zoom := float(framing.get("zoom", 1.0))
			var height := float(framing.get("height", 0.10))
			var side := 1.0 if face == "front" else -1.0
			# Enquadra a AABB da pose: a câmera fica na frente/atrás,
			# olhando para o centro da personagem, à distância que cabe
			# a altura e a largura dela no quadro (com margem para a
			# malha além dos ossos). Antes era um ponto fixo (0,1,0) e
			# uma distância fixa (2,4/zoom) para todas as poses — por
			# isso umas ficavam longe demais e outras perto demais.
			var aabb := _skeleton_aabb()
			var center := aabb.get_center()
			if _pose_id == "ass":
				# Centro da AABB caia longe da pelve (cam x 0,264 vs
				# pelve -0,020 medidos): par pequeno no canto. Alvo
				# puxado p/ a pelve, onde banda/mao dele acontecem.
				var pelvis_w := _bone_world(_skeleton, "DEF-spine")
				if pelvis_w != Vector3.ZERO:
					center = pelvis_w.lerp(center, 0.50)
			var vp_size := _camera.get_viewport().get_visible_rect().size
			var aspect := 16.0 / 9.0
			if vp_size.x > 0.0 and vp_size.y > 0.0:
				aspect = vp_size.aspect()
			var fov_rad := deg_to_rad(_camera.fov * 0.5)
			# Fit de perspectiva por osso (não AABB): a câmera fica na
			# frente/atrás, olhando para o centro, à distância mínima
			# para que todos os ossos caibam no quadro. A AABB
			# superestimava a distância em poses horizontais (o `blow`
			# ficava a 2,29 m, altura 0,45 do quadro) e o termo de
			# profundidade (`aabb.size.z * 0,5`) empurrava a câmera
			# para trás sem necessidade. Margem 1,2 para a malha além
			# dos ossos (vestido/saia da `ass` estende além da AABB
			# dos ossos).
			var dir := Vector3(0.0, 0.0, side).normalized()
			var look0 := Vector3(center.x, center.y + height, center.z)
			# Ossos de deformação (DEF-*): são os que movem a malha,
			# incluindo pontas (dedos/pés/cabelo) que a `_bone_index`
			# (só os ossos que a pose define) não cobre — por isso
			# pés/cabelo ficavam cortados. ORG/MCH são controles
			# fora do corpo e não entram (eles empurrariam a câmera
			# para longe, como no fit por todos os ossos).
			var points: Array = []
			for i in range(_skeleton.get_bone_count()):
				var bn := _skeleton.get_bone_name(i)
				if bn.begins_with("DEF-"):
					points.append(_skeleton.global_transform * _skeleton.get_bone_global_pose(i).origin)
			# O masculino também entra no enquadramento (quando presente):
			# as pernas/braços dele estendem além dos ossos dela e
			# ficavam cortados na borda (ride/ass/boner).
			if _male_skeleton != null:
				for i in range(_male_skeleton.get_bone_count()):
					var mbn := _male_skeleton.get_bone_name(i)
					if mbn.begins_with("DEF-"):
						points.append(_male_skeleton.global_transform * _male_skeleton.get_bone_global_pose(i).origin)
			var dist := _fit_distance(points, look0, dir, fov_rad, aspect, 1.2) / maxf(zoom, 0.1)
			eye = Vector3(center.x, center.y + height, center.z + side * dist)
			look = look0
	_camera.position = eye
	_camera.look_at(look, Vector3.UP)
	# N2: guarda a câmera principal e decide se o corte vale nesta pose
	# (só poses traseiras com face "back" explícita — base/blow/cum/amazon
	# não têm face "back" e ficam sem corte).
	_main_eye = eye
	_main_look = look
	_n2_applies = str(_framing_dict().get("face", "")) == "back"
	_in_n2_cut = false
	# Câmera livre: começa no enquadramento principal da pose.
	_enter_free_camera()


## N2 — corte para o close frontal do rosto. Chamado todo frame depois
## de _drive_motion(): durante 4 s a cada 20 s (janelas do V15: ~0–5,
## ~20–23, ~40–47 s), a câmera corta para a frente do rosto em 3/4;
## fora da janela, volta à câmera principal. É um corte (troca
## instantânea), não um movimento de câmera.
func _update_n2_camera() -> void:
	if not _n2_applies or not _lookback_on:
		if _in_n2_cut:
			_camera.position = _main_eye
			_camera.look_at(_main_look, Vector3.UP)
			_in_n2_cut = false
		return
	var head_idx: int = _bone_index.get("DEF-spine.006", -1)
	if head_idx < 0:
		return
	# Rosto no espaço do palco (a pele recebe a pose; com o híbrido ela é
	# sincronizada a partir da referência, então o valor é o visível).
	var head_xf: Transform3D = _skeleton.get_bone_global_pose(head_idx)
	var head_pos: Vector3 = _skeleton.global_transform * head_xf.origin
	# Direção do rosto = eixo Z local da cabeça (na base, ereta e de
	# frente para +Z, é o +Z — medido na sonda probe_n2.gd). Só a
	# componente horizontal: a câmera fica na altura do rosto.
	var face_dir: Vector3 = _skeleton.global_transform.basis * head_xf.basis.z
	face_dir.y = 0.0
	if face_dir.length() < 0.01:
		# Rosto na vertical (olhando para cima/baixo): usa a frente do
		# corpo (da câmera principal ao rosto, no plano horizontal).
		face_dir = head_pos - _main_eye
		face_dir.y = 0.0
		if face_dir.length() < 0.01:
			face_dir = Vector3(0.0, 0.0, 1.0)
	face_dir = face_dir.normalized()
	# 3/4 pela direita dela (~30°): frente + lateral; câmera levemente
	# abaixo do rosto (POV baixo do V15 — rosto no alto do quadro).
	var right := face_dir.cross(Vector3.UP).normalized()
	var framing: Dictionary = N2_POSE_FRAMING.get(_pose_id, {})
	var fwd := float(framing.get("fwd", N2_DIST_FWD))
	var side := float(framing.get("side", N2_DIST_SIDE))
	var look_up := float(framing.get("look_up", 0.0))
	var eye := head_pos + face_dir * fwd + right * side
	eye.y = head_pos.y - N2_EYE_DROP
	_camera.position = eye
	_camera.look_at(head_pos + Vector3(0.0, look_up, 0.0), Vector3.UP)
	_in_n2_cut = true


## Câmera: livre por padrão. Chamado todo frame depois de _drive_motion().
## O Olhar (close do rosto) tem prioridade sobre a livre; fora dele, a
## órbita livre ao redor da personagem.
func _update_camera() -> void:
	if _lookback_on and _n2_applies:
		_update_n2_camera()
		return
	_in_n2_cut = false
	_update_free_camera()


func _update_free_camera() -> void:
	var dir := Vector3(
		sin(_free_yaw) * cos(_free_pitch),
		sin(_free_pitch),
		cos(_free_yaw) * cos(_free_pitch)
	)
	_camera.position = _free_target + dir * _free_dist
	_camera.look_at(_free_target, Vector3.UP)


func _enter_free_camera() -> void:
	_free_target = _main_look
	var dir := _camera.position - _free_target
	_free_dist = clampf(dir.length(), 0.3, 8.0)
	if _free_dist > 0.01:
		var d := dir / _free_dist
		_free_yaw = atan2(d.x, d.z)
		_free_pitch = clampf(asin(clampf(d.y, -1.0, 1.0)), -1.2, 1.2)


## Zoom: roda do mouse e botões +/−. Afasta/aproxima a órbita livre.
func _zoom_by(factor: float) -> void:
	if _cam_locked:
		return
	_free_dist = clampf(_free_dist * factor, 0.3, 8.0)


func _on_zoom_in_pressed() -> void:
	_zoom_by(0.9)


func _on_zoom_out_pressed() -> void:
	_zoom_by(1.0 / 0.9)


## Botão "Travar": trava/destrava a câmera (órbita e zoom não mexem
## quando travada). Para segurar o ângulo achado na câmera livre.
func _on_lock_pressed() -> void:
	_cam_locked = not _cam_locked
	_lock_button.text = "Travar: ON" if _cam_locked else "Travar: OFF"
	print("[PoseStage] trava da câmera %s" % ("ON" if _cam_locked else "OFF"))

