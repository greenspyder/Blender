extends SceneTree
## Sonda do hibrido (ciclo 6, incremento 1) -- pose `base` apenas.
##
## Protocolo PRE-REGISTRADO (escrito antes de rodar; criterios de
## hybrid_limits.gd do sandbox auditado, sem afrouxar):
## - Alvo: esqueleto de referencia na pose de repouso importada (bake
##   do GLB = pose base = render Blender de referencia).
## - Assentar 3,0 s a s=1,0 e a s=0,6 (reset ao alvo entre fases);
##   tracking = max_deg dos 16 papeis contra o alvo.
##   PASS: <=4,0 graus (s=1,0) e <=8,0 graus (s=0,6).
## - Empurrao: 50 N x 0,2 s no corpo do peito (chest), direcao -Z
##   (de frente, a frente dela e +Z), a s=0,6; deslocamento = pico
##   horizontal (XZ) da origem do corpo do peito vs posicao pre-empurrao.
##   Criterio: >=0,03 m -- ESPERADO FALHAR neste incremento (~0,014 m
##   pelo historico; e o bloqueador do incremento 2, nao se baixa o
##   minimo). Registrado, sem exigir PASS para o aceite do incremento 1.
## - Recuperacao: do fim do empurrao ate o deslocamento ficar <0,01 m
##   sustentado por 0,2 s. PASS: <=1,5 s.
## - Sweep do empurrao s=[0,25; 0,6; 1,0]: deslocamento monotonico
##   decrescente com s.
## - Estabilidade durante empurrao+recuperacao: raiz (pelvis) lin
##   <=0,5 m/s, ang <=2,0 rad/s; osso <=10 rad/s; |pelvis_dy| <=0,05 m;
##   tilt do tronco <=10 graus; support=2 ao assentar.
## - Fisica na frequencia do perfil muscular da Hibana (physics_hz).
## Saida: linhas HYBRID_PROBE + veredito por criterio. Exit 0 = aceite
## do incremento 1 (tracking/recuperacao/estabilidade/sweep); o
## empurrao e reportado a parte (FAIL esperado nao muda o exit, mas
## nunca e maquiado como PASS).

const HybridController := preload("res://ui/menu_v2/hybrid_controller.gd")
const CharacterManagerScript := preload("res://gameplay/character_manager.gd")

const PUSH_FORCE_N := 50.0
const PUSH_SECONDS := 0.2
const PUSH_DIR := Vector3(0, 0, -1)
const SETTLE_SECONDS := 3.0

var _failures: Array[String] = []
var _push_peak := -1.0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String) -> void:
	print("HYBRID_PROBE %s %s" % ["PASS" if ok else "FAIL", what])
	if not ok:
		_failures.append(what)


func _wait_seconds(seconds: float) -> void:
	var ticks := int(round(seconds * Engine.physics_ticks_per_second))
	for i in ticks:
		await physics_frame


func _run() -> void:
	var profile: Resource = load("res://rig/hibana.tres")
	var mount := Node3D.new()
	root.add_child(mount)
	var manager = CharacterManagerScript.new()
	var prepared: Dictionary = manager.prepare(mount, profile)
	if prepared.is_empty():
		push_error("[ProbeHybrid] prepare falhou: " + "; ".join(manager.last_errors))
		quit(2)
		return
	var skeleton: Skeleton3D = prepared["skeleton"]
	var hz: int = int(profile.muscle_settings.physics_hz)
	Engine.physics_ticks_per_second = hz
	print("HYBRID_PROBE physics_hz=%d mass_kg=%.1f hip=%s knee=%s ankle=%s" % [
		hz, profile.mass_kg, str(profile.hip_limit), str(profile.knee_limit),
		str(profile.ankle_limit)])
	var hybrid = HybridController.new()
	root.add_child(hybrid)
	if not hybrid.setup(skeleton, profile):
		quit(2)
		return
	var core = hybrid.core

	# --- Tracking s=1,0 e s=0,6 ---
	var track := {}
	for s in [1.0, 0.6]:
		hybrid.strength = s
		hybrid.reset_to_target()
		await _wait_seconds(SETTLE_SECONDS)
		var t: Dictionary = hybrid.tracking()
		track[s] = t
		print("HYBRID_PROBE track s=%.2f max_deg=%.3f (%s) pelvis_dy=%.4f support=%.0f foot_l=%.2f foot_r=%.2f tilt=%.2f" % [
			s, t.max_deg, t.max_role, t.pelvis_dy, t.support,
			t.foot_l_deg, t.foot_r_deg, t.trunk_tilt_deg])
		var roles: Array = t.per_role.keys()
		roles.sort()
		for role in roles:
			print("HYBRID_PROBE   role %s %.3f deg" % [role, t.per_role[role]])
	_check(track[1.0].max_deg <= 4.0, "tracking s=1.0 %.3f <= 4.0 deg" % track[1.0].max_deg)
	_check(track[0.6].max_deg <= 8.0, "tracking s=0.6 %.3f <= 8.0 deg" % track[0.6].max_deg)
	_check(track[1.0].support == 2.0 and track[0.6].support == 2.0,
		"support=2 ao assentar (s=1: %.0f, s=0.6: %.0f)" % [track[1.0].support, track[0.6].support])
	_check(absf(track[1.0].pelvis_dy) <= 0.05 and absf(track[0.6].pelvis_dy) <= 0.05,
		"|pelvis_dy| <= 0.05 m (s=1: %.4f, s=0.6: %.4f)" % [track[1.0].pelvis_dy, track[0.6].pelvis_dy])
	_check(track[1.0].trunk_tilt_deg <= 10.0 and track[0.6].trunk_tilt_deg <= 10.0,
		"tilt tronco <= 10 deg (s=1: %.2f, s=0.6: %.2f)" % [track[1.0].trunk_tilt_deg, track[0.6].trunk_tilt_deg])

	# --- Empurrao + recuperacao a s=0,6 (com telemetria de estabilidade) ---
	var sweep := {}
	var recovery := -1.0
	var stab := {"root_lin": 0.0, "root_ang": 0.0, "bone_ang": 0.0}
	for s in [0.25, 0.6, 1.0]:
		hybrid.strength = s
		hybrid.reset_to_target()
		await _wait_seconds(SETTLE_SECONDS)
		var chest: RigidBody3D = core.bodies["chest"]
		var pelvis: RigidBody3D = core.bodies["pelvis"]
		var pre: Vector3 = chest.global_position
		var peak := 0.0
		var push_ticks := int(round(PUSH_SECONDS * hz))
		for i in push_ticks:
			chest.apply_central_force(PUSH_DIR * PUSH_FORCE_N)
			await physics_frame
			peak = maxf(peak, Vector2(chest.global_position.x - pre.x,
				chest.global_position.z - pre.z).length())
			if s == 0.6:
				stab.root_lin = maxf(stab.root_lin, pelvis.linear_velocity.length())
				stab.root_ang = maxf(stab.root_ang, pelvis.angular_velocity.length())
				for role in core.bodies:
					stab.bone_ang = maxf(stab.bone_ang,
						core.bodies[role].angular_velocity.length())
		# Janela pos-empurrao: pico pode vir depois do fim da forca.
		var below_since := -1.0
		var t := 0.0
		var dt := 1.0 / hz
		while t < 3.0:
			await physics_frame
			t += dt
			var disp := Vector2(chest.global_position.x - pre.x,
				chest.global_position.z - pre.z).length()
			peak = maxf(peak, disp)
			if s == 0.6:
				stab.root_lin = maxf(stab.root_lin, pelvis.linear_velocity.length())
				stab.root_ang = maxf(stab.root_ang, pelvis.angular_velocity.length())
				for role in core.bodies:
					stab.bone_ang = maxf(stab.bone_ang,
						core.bodies[role].angular_velocity.length())
				if disp < 0.01:
					if below_since < 0.0:
						below_since = t
					elif recovery < 0.0 and t - below_since >= 0.2:
						recovery = below_since
				else:
					below_since = -1.0
			if s != 0.6 and t >= 1.0:
				break
			if s == 0.6 and recovery >= 0.0 and t >= recovery + 0.3:
				break
		sweep[s] = peak
		print("HYBRID_PROBE push s=%.2f peak=%.4f m" % [s, peak])
		if s == 0.6:
			_push_peak = peak
	print("HYBRID_PROBE recovery=%.3f s stab root_lin=%.3f root_ang=%.3f bone_ang=%.3f" % [
		recovery, stab.root_lin, stab.root_ang, stab.bone_ang])
	# Empurrao: criterio registrado, FAIL esperado (incremento 2).
	print("HYBRID_PROBE %s push s=0.6 %.4f >= 0.03 m (esperado falhar no incremento 1)" % [
		"PASS" if _push_peak >= 0.03 else "FAIL", _push_peak])
	_check(recovery >= 0.0 and recovery <= 1.5,
		"recuperacao %.3f <= 1.5 s (hold 0.2 s, <10 mm)" % recovery)
	_check(sweep[0.25] >= sweep[0.6] and sweep[0.6] >= sweep[1.0],
		"sweep monotonico [0.25=%.4f 0.6=%.4f 1.0=%.4f]" % [sweep[0.25], sweep[0.6], sweep[1.0]])
	_check(stab.root_lin <= 0.5, "root lin %.3f <= 0.5 m/s" % stab.root_lin)
	_check(stab.root_ang <= 2.0, "root ang %.3f <= 2.0 rad/s" % stab.root_ang)
	_check(stab.bone_ang <= 10.0, "osso ang %.3f <= 10 rad/s" % stab.bone_ang)
	var final_t: Dictionary = hybrid.tracking()
	print("HYBRID_PROBE final max_deg=%.3f pelvis_dy=%.4f support=%.0f" % [
		final_t.max_deg, final_t.pelvis_dy, final_t.support])
	print("HYBRID_PROBE verdict incremento1=%s push=%s failures=%s" % [
		"PASS" if _failures.is_empty() else "FAIL",
		"PASS" if _push_peak >= 0.03 else "FAIL(esperado)", str(_failures)])
	quit(0 if _failures.is_empty() else 1)
