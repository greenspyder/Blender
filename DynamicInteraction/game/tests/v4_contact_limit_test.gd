extends SceneTree
## V4 motor>pose: capacidade/estado de contato por canal e rosto
## erguido da blow_grossa (olhar p/ cima, sem quebrar o rosto).
const IA := preload("res://ui/menu_v2/internal_anatomy.gd")
var failures := PackedStringArray()

func check(ok: bool, title: String) -> void:
	if not ok:
		failures.append(title)
	print(("PASS " if ok else "FAIL ") + title)

func _initialize() -> void:
	check(IA.capacity_m("garganta") == 0.135, "garganta teto ref 135mm")
	check(IA.capacity_m("vaginal") == 0.115, "vaginal teto 115mm")
	check(IA.contact_state("garganta", 0.032, 0.0) == "contato", "garganta contato")
	check(IA.contact_state("garganta", 0.135, 0.0) == "no_limite", "garganta no limite")
	check(IA.contact_state("garganta", 0.150, 0.0) == "alem_do_limite", "garganta alem barra")
	check(IA.contact_state("vaginal", 0.095, 0.0) == "contato", "ride 95mm contato")
	check(IA.contact_state("vaginal", 0.130, 0.0) == "alem_do_limite", "vaginal alem barra")
	check(IA.contact_state("vaginal", 0.0, 0.050) == "desalinhado", "desalinhado bloqueia")
	check(IA.contact_state("vaginal", 0.0, 0.010) == "alinhado", "alinhado entra")
	var pose = load("res://poses/hibana_blow_grossa.gd").new()
	var s: Dictionary = pose.sample(0.25)
	check(s.has("DEF-eye.L") and s["DEF-eye.L"]["rot"].x < -0.25 and s["DEF-eye.L"]["rot"].x > -0.30, # limite v3: olhar 16 graus
		"olhar p/ cima DEF-eye")
	check(pose.EXTRA_PITCH_HEAD <= -0.20 and pose.EXTRA_PITCH_NECK <= -0.16,
		"rosto erguido pitch extra")
	print("RESULT ", "PASS" if failures.is_empty() else "FAIL %d" % failures.size())
	quit(0 if failures.is_empty() else 1)
