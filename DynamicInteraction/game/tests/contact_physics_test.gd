extends SceneTree
## 0.0.5 fisica de contato: canais mola-amortecedor a 240 Hz,
## alvos do contato medido, limites anatomicos, olho nunca apaga,
## nadega parte lateral por lado, seio sem aperto inicial forcado.
const CP := preload("res://ui/menu_v2/contact_physics.gd")
var failures := PackedStringArray()


func check(ok: bool, title: String) -> void:
	if not ok:
		failures.append(title)
	print(("PASS " if ok else "FAIL ") + title)


func _initialize() -> void:
	var blow := CP.targets_from_contact({
		"pose_id": "blow_grossa", "canal": "garganta",
		"depth_m": 0.142, "shaft_r_m": 0.045, "lateral_m": 0.0,
		"speed_mps": -0.10, "lubrication": 0.6, "friction": 2.0})
	check(float(blow["mouth_open"]) > 0.75, "boca abre pelo diametro/profundidade")
	check(float(blow["cheek"]) > 0.5, "bochecha acompanha o selo")
	check(float(blow["tongue"]) > 0.9, "lingua pressiona sob a haste")
	check(float(blow["eyelid"]) <= 0.72, "palpebra semicerrada sem apagar o olho")
	var shallow := CP.targets_from_contact({
		"pose_id": "blow_grossa", "canal": "garganta",
		"depth_m": 0.010, "shaft_r_m": 0.035, "lateral_m": 0.0})
	var anticip: Dictionary = CP.targets_from_contact({
		"pose_id": "blow_grossa", "canal": "garganta", "depth_m": 0.030,
		"shaft_r_m": 0.050, "lateral_m": 0.0, "speed_mps": 0.25,
		"lubrication": 0.5})
	var parado: Dictionary = CP.targets_from_contact({
		"pose_id": "blow_grossa", "canal": "garganta", "depth_m": 0.030,
		"shaft_r_m": 0.050, "lateral_m": 0.0, "speed_mps": 0.0,
		"lubrication": 0.5})
	check(float(anticip["mouth_open"]) > float(parado["mouth_open"]),
		"boca antecipatoria abre pelo avanco (HyperDeep)")
	check(float(anticip["tongue"]) > float(parado["tongue"])
		and float(anticip["saliva"]) > float(parado["saliva"]),
		"lingua/saliva preparam pelo avanco")
	check(float(shallow["mouth_open"]) < float(blow["mouth_open"]),
		"boca responde ao contato, nao a fase autorada")
	var ride := CP.targets_from_contact({
		"pose_id": "ride", "canal": "vaginal", "depth_m": 0.115,
		"shaft_r_m": 0.045, "lateral_m": 0.009,
		"buttock_l": 0.9, "buttock_r": 0.2})
	check(float(ride["buttock_l"]) > float(ride["buttock_r"]),
		"nadega por lado independente")
	check(float(ride["buttock_r"]) > 0.3,
		"bandas partem lateral pelo diametro")
	var tit := CP.targets_from_contact({
		"pose_id": "titjob", "canal": "", "shaft_r_m": 0.045})
	check(float(tit["breast_l"]) < 0.4 and float(tit["breast_r"]) < 0.4,
		"titjob sem aperto inicial forcado")
	var moving := CP.targets_from_contact({"body_speed_mps": 0.30})
	var still := CP.targets_from_contact({"body_speed_mps": 0.0})
	check(float(moving["thigh_jiggle"]) > 0.4 and float(still["thigh_jiggle"]) == 0.0,
		"coxa jiggle responde a velocidade do corpo")
	check(float(moving["belly_jiggle"]) > 0.4 and float(still["belly_jiggle"]) == 0.0,
		"barriga jiggle responde a velocidade do corpo")
	check(float(moving["arm_jiggle"]) > 0.4 and float(still["arm_jiggle"]) == 0.0,
		"braco jiggle responde a velocidade do corpo")
	check(float(moving["calf_jiggle"]) > 0.4 and float(still["calf_jiggle"]) == 0.0,
		"panturrilha jiggle responde a velocidade do corpo")
	check(float(moving["forearm_jiggle"]) > 0.4 and float(still["forearm_jiggle"]) == 0.0,
		"antebraco jiggle responde a velocidade do corpo")
	check(float(moving["shoulder_jiggle"]) > 0.4 and float(still["shoulder_jiggle"]) == 0.0,
		"ombro jiggle responde a velocidade do corpo")
	check(float(moving["neck_jiggle"]) > 0.4 and float(still["neck_jiggle"]) == 0.0,
		"pescoco jiggle responde a velocidade do corpo")
	check(float(moving["hip_jiggle"]) > 0.4 and float(still["hip_jiggle"]) == 0.0,
		"quadril jiggle responde a velocidade do corpo")
	check(float(moving["hand_jiggle"]) > 0.4 and float(still["hand_jiggle"]) == 0.0,
		"mao jiggle responde a velocidade do corpo")
	check(float(moving["trunk_jiggle"]) > 0.4 and float(still["trunk_jiggle"]) == 0.0,
		"tronco jiggle responde a velocidade do corpo")
	check(float(moving["foot_jiggle"]) > 0.4 and float(still["foot_jiggle"]) == 0.0,
		"pe jiggle responde a velocidade do corpo")
	var garg_funda := CP.targets_from_contact({"canal": "garganta", "depth_m": 0.145, "shaft_r_m": 0.055})
	var garg_rasa := CP.targets_from_contact({"canal": "garganta", "depth_m": 0.030, "shaft_r_m": 0.055})
	check(float(garg_funda["throat_widen"]) > 0.9 and float(garg_rasa["throat_widen"]) < 0.5,
		"garganta alarga com a peca entrando (fisica de contato)")
	check(float(garg_funda["throat_bend"]) > 0.9 and float(garg_rasa["throat_bend"]) < 0.5,
		"garganta entorta a peca inserida p/ baixo (fisica de contato)")
	var pull_out := CP.targets_from_contact({"canal": "garganta", "depth_m": 0.090, "shaft_r_m": 0.045, "speed_mps": -0.20, "lubrication": 0.3, "friction": 2.0})
	var push_in := CP.targets_from_contact({"canal": "garganta", "depth_m": 0.090, "shaft_r_m": 0.045, "speed_mps": 0.20, "lubrication": 0.3, "friction": 2.0})
	var still_lip := CP.targets_from_contact({"canal": "garganta", "depth_m": 0.090, "shaft_r_m": 0.045, "speed_mps": 0.0, "lubrication": 0.3, "friction": 2.0})
	check(float(pull_out["lip_pull"]) > 0.4 and float(push_in["lip_pull"]) < -0.4 and float(still_lip["lip_pull"]) == 0.0,
		"peca puxa labios na retirada, recolhe no avanco, parado sem avanco")
	# Dinamica: nasce no alvo, persegue mudanca com atraso fisico,
	# estabiliza sem explodir e respeita limites.
	var phys = CP.new()
	phys.step(1.0 / 60.0, {"mouth_open": 0.0, "hair": 0.0})
	for i in 18:
		phys.step(1.0 / 60.0, {"mouth_open": 1.0, "hair": 1.0})
	check(phys.value("mouth_open") > 0.85 and phys.value("mouth_open") <= 1.0,
		"boca persegue o contato e estabiliza no limite")
	check(phys.value("hair") > 0.3 and phys.value("hair") < phys.value("mouth_open"),
		"cabelo com lag secundario mais lento que a boca")
	for i in 120:
		phys.step(1.0 / 60.0, {"mouth_open": 5.0, "eyelid": 5.0})
	check(phys.value("mouth_open") <= 1.0 and phys.value("eyelid") <= 1.0,
		"limites anatomicos clampados")
	print("FAILURES ", failures.size())
	quit(1 if failures.size() > 0 else 0)
