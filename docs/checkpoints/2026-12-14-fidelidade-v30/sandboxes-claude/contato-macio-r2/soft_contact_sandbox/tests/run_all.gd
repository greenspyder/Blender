## Teste headless: roda os cenários por 60 s contínuos de tempo simulado (passo fixo 1/60) e grava em res://results/godot/.
## Uso (da pasta do projeto):
##   godot --headless --path . -s res://tests/run_all.gd -- [--contact] [--joint] [--methods=M,M_nb] [--diameters=0.06] [--topos=T4] [--level=3] [--dump-every=6]
## Sem flags (rodada 2): contato com R2A_Le{2.00..0.75}, R2C e R2C_noact x 5 diâmetros. --round1 roda o conjunto da rodada 1 (B0..M + silhueta).
## Nível 4 da varredura: -- --contact --level=4 --methods=R2A_Le1.00,R2A_Le0.75,R2C --dump-every=30
## Depois: python3 tools/analyze_godot.py  (aplica os critérios de criteria/criteria.json aos dumps).
extends SceneTree

const ContactSim = preload("res://scripts/contact_sim.gd")
const JointSim = preload("res://scripts/joint_sim.gd")
## Rodada 2 (padrão): R2A (máscara, alcance original), varredura R2S do alcance, R2C (método final) e ablação.
const R2_METHODS: String = "R2A_Le2.00,R2A_Le1.75,R2A_Le1.50,R2A_Le1.25,R2A_Le1.00,R2A_Le0.75,R2C,R2C_noact"

var out_dir: String


func _init() -> void:
	var args: Dictionary = {}
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--"):
			var kv: PackedStringArray = a.substr(2).split("=", true, 1)
			args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	out_dir = ProjectSettings.globalize_path("res://results/godot")
	DirAccess.make_dir_recursive_absolute(out_dir)
	# rodada 2: por padrão só contato; --joint (ou --round1) roda a silhueta da rodada 1
	var do_contact: bool = args.has("contact") or not args.has("joint")
	var do_joint: bool = args.has("joint") or args.has("round1")
	var crit_sha: String = FileAccess.get_sha256("res://criteria/criteria.json")
	var crit2_sha: String = FileAccess.get_sha256("res://criteria/criteria_r2.json")
	var meta := {"godot_version": Engine.get_version_info(), "criteria_sha256": crit_sha, "criteria_r2_sha256": crit2_sha,
		"processor": OS.get_processor_name(), "os": OS.get_name(), "started_unix": Time.get_unix_time_from_system()}
	_write_text(out_dir + "/run_meta.json", JSON.stringify(meta, " "))
	print("[sandbox] criteria sha256 = ", crit_sha)
	if do_contact:
		var methods: PackedStringArray = args.get("methods", R2_METHODS if not args.has("round1") else "B0,B1,B2,M_nb,M").split(",")
		var diam: PackedStringArray = args.get("diameters", "0.02,0.04,0.06,0.09,0.12").split(",")
		var level: int = int(args.get("level", "3"))
		var every: int = int(args.get("dump-every", "6"))
		for m in methods:
			for ds in diam:
				_run_contact(m, float(ds), level, every)
	if do_joint:
		var jm: PackedStringArray = args.get("methods", "LBS,DQS,IMP,IMP_V,PSD").split(",") if args.has("joint") else PackedStringArray(["LBS", "DQS", "IMP", "IMP_V", "PSD"])
		var topos: PackedStringArray = args.get("topos", "T2,T4,T8,T4J,T4H").split(",")
		for tp in topos:
			for m in jm:
				_run_joint(m, tp)
	print("[sandbox] fim. Rode: python3 tools/analyze_godot.py")
	quit(0)


func _write_text(path: String, txt: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(txt)
	f.close()


func _write_obj(path: String, parts: Array) -> void:
	# parts: Array de [PackedVector3Array, Array[Vector3i]]
	var f := FileAccess.open(path, FileAccess.WRITE)
	var off: int = 0
	for part in parts:
		var p: PackedVector3Array = part[0]
		for v in p:
			f.store_line("v %.6f %.6f %.6f" % [v.x, v.y, v.z])
		for tri in part[1]:
			f.store_line("f %d %d %d" % [tri.x + 1 + off, tri.y + 1 + off, tri.z + 1 + off])
		off += p.size()
	f.close()


func _run_contact(m: String, D: float, level: int, every: int) -> void:
	var t0: int = Time.get_ticks_msec()
	var sim := ContactSim.new(m, D, level)
	var tag: String = "contact_L%d_%s_D%.3f" % [level, m, D]
	_write_obj(out_dir + "/" + tag + "_rest.obj", [[sim.regions[0]["Pr"], sim.regions[0]["F"]], [sim.regions[1]["Pr"], sim.regions[1]["F"]]])
	var csv := FileAccess.open(out_dir + "/" + tag + ".csv", FileAccess.WRITE)
	csv.store_line("frame,t,z,phase,speed,cycle,clear,crater,lateral,maxdisp,volL,volR,ampL,ampR,step_us,metrics_us")
	var bin := FileAccess.open(out_dir + "/" + tag + ".bin", FileAccess.WRITE)
	bin.store_buffer("SBX1".to_ascii_buffer())
	bin.store_32(sim.regions[0]["Pr"].size())
	bin.store_32(sim.regions[1]["Pr"].size())
	bin.store_32(every)
	while not sim.done():
		var i: int = sim.frame
		var ts: int = Time.get_ticks_usec()
		sim.step()
		var step_us: int = Time.get_ticks_usec() - ts
		ts = Time.get_ticks_usec()
		var fm: Dictionary = sim.frame_metrics()
		var met_us: int = Time.get_ticks_usec() - ts
		csv.store_line("%d,%.6f,%.6f,%s,%.3f,%d,%.8f,%.8f,%.8f,%.8f,%.8f,%.8f,%.8f,%.8f,%d,%d" % [
			i, i * ContactSim.DT, sim.sched_z[i], sim.sched_phase[i], sim.sched_speed[i], sim.sched_cycle[i],
			fm["clear"], fm["crater"], fm["lateral"], fm["maxdisp"], fm["volL"], fm["volR"],
			sim.last_amp[0], sim.last_amp[1], step_us, met_us])
		if i % every == 0:
			bin.store_32(i)
			for g in sim.regions:
				for p in (g["Pf"] as PackedVector3Array):
					bin.store_float(p.x)
					bin.store_float(p.y)
					bin.store_float(p.z)
	csv.close()
	bin.close()
	# micro-bench do caminho CPU por região (laços que de fato rodam por quadro em produção)
	var reps: int = 300
	var ts2: int = Time.get_ticks_usec()
	for _r in range(reps):
		sim.bulge_amplitude_only(0, Vector3.ZERO)
	var amp_us: float = float(Time.get_ticks_usec() - ts2) / reps
	var bench := {"tag": tag, "clamp_hits": sim.clamp_hits, "amp_loop_us_per_region": amp_us,
		"n_seam_vertices": (sim.regions[0]["cand"] as PackedInt32Array).size(), "wall_ms": Time.get_ticks_msec() - t0}
	_write_text(out_dir + "/" + tag + "_bench.json", JSON.stringify(bench, " "))
	print("[contact] %s  clamp_hits=%d  amp_loop=%.1f us  (%d ms)" % [tag, sim.clamp_hits, amp_us, Time.get_ticks_msec() - t0])


func _run_joint(m: String, tp: String) -> void:
	var t0: int = Time.get_ticks_msec()
	var sim := JointSim.new(m, tp)
	var tag: String = "joint_%s_%s" % [m, tp]
	_write_obj(out_dir + "/" + tag + "_rest.obj", [[sim.Pr, sim.F]])
	var csv := FileAccess.open(out_dir + "/" + tag + ".csv", FileAccess.WRITE)
	csv.store_line("frame,t,theta_deg,vol_err,deform_us")
	var bin := FileAccess.open(out_dir + "/" + tag + ".bin", FileAccess.WRITE)
	bin.store_buffer("SBJ1".to_ascii_buffer())
	bin.store_32(sim.Pr.size())
	bin.store_32(15)
	while sim.frame < sim.n_frames:
		var i: int = sim.frame
		var ts: int = Time.get_ticks_usec()
		sim.step()
		var us: int = Time.get_ticks_usec() - ts
		csv.store_line("%d,%.6f,%.6f,%.8f,%d" % [i, i * JointSim.DT, rad_to_deg(sim.theta), sim.volume_err(), us])
		if i % 15 == 0:
			bin.store_32(i)
			for p in sim.Q:
				bin.store_float(p.x)
				bin.store_float(p.y)
				bin.store_float(p.z)
	csv.close()
	bin.close()
	print("[joint] %s (%d ms)" % [tag, Time.get_ticks_msec() - t0])
