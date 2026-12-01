extends SceneTree
## Integração headless da 1.3.5.1.2 no Active Ragdoll (flag postural_intelligence).
## NÃO é validação em dispositivo Android real.
const PosturalLab=preload("res://rig/active/postural_lab.tscn")
var failures:=PackedStringArray()
func _initialize()->void:call_deferred("run")
func check(ok:bool,what:String)->void:
	if not ok:failures.append(what)

func run()->void:
	var lab=PosturalLab.instantiate()
	root.add_child(lab)

	# Assentamento inicial e prova de que o repouso não cria memória espontânea.
	for i in 180:await physics_frame
	check(not lab.postural_memory.has_memory,"repouso sem manipulação não cria memória")

	# Manipulação sintética do tórax: segurar, deslocar e soltar.
	var touch:=InputEventScreenTouch.new()
	touch.index=2
	touch.position=lab.camera.unproject_position(lab.core.bodies.chest.global_position)
	touch.pressed=true
	lab._unhandled_input(touch)
	for i in 2:await physics_frame
	check(lab.drag_role=="chest","seleção física do tórax")
	var motion:=InputEventScreenDrag.new()
	motion.index=2
	motion.position=lab.camera.unproject_position(lab.drag_goal+Vector3.UP*lab.balance.length_scale)
	lab._input(motion)
	for i in 8:await physics_frame
	touch.pressed=false
	lab._input(touch)
	check(lab.drag_id==-2,"liberação do contato")

	# Acomodação + consolidação: a memória é capturada após a liberação.
	for i in 160:await physics_frame
	check(lab.postural_memory.has_memory,"memória postural formada após liberar")
	check(not lab.postural_memory.armed,"captura concluída (não mais armado)")
	check(lab.postural_memory.effective_supports.has("foot_l") or lab.postural_memory.effective_supports.has("foot_r"),"solas são apoios efetivos")
	check(not lab.postural_memory.effective_supports.has("shin_l"),"joelho não é apoio efetivo")

	# Janela de medição: continuidade, penetração, RMS, oscilação e custo.
	var previous:Vector3=lab.core.com
	var max_step:=0.0
	var max_gap:=0.0
	var accommodated_at:=-1
	var ticks_us:=0.0
	var samples:=0
	var rms_series:=PackedFloat32Array()
	for i in 240:
		await physics_frame
		var now:Vector3=lab.core.com
		max_step=maxf(max_step,(now-previous).length())
		max_gap=maxf(max_gap,lab.core.max_gap)
		if accommodated_at<0 and lab.core.rms<0.045:accommodated_at=i
		previous=now
		if i>=140:
			rms_series.append(lab.core.rms)
			ticks_us+=lab.tick_us
			samples+=1
	check(max_step<0.25,"continuidade da pelve sem teletransporte (maior passo %.3f m)"%max_step)
	check(max_gap<lab.balance.length_scale*0.035,"erro pivô/pele limitado (%.3f m)"%max_gap)
	var mean_rms:=0.0
	var max_rms:=0.0
	var min_rms:=1e9
	for v in rms_series:
		mean_rms+=v
		max_rms=maxf(max_rms,v)
		min_rms=minf(min_rms,v)
	mean_rms/=maxf(1.,rms_series.size())
	check(max_rms<0.08,"RMS limitado (máx %.3f m)"%max_rms)
	check((max_rms-min_rms)<0.08,"oscilação residual limitada (range %.3f m)"%(max_rms-min_rms))

	# Perturbação: permanece finito, reacomoda e a memória persiste.
	var chest:RigidBody3D=lab.core.bodies.chest
	chest.apply_central_impulse(Vector3.BACK*chest.mass*0.6)
	var finite:=true
	for i in 120:
		await physics_frame
		if not lab.core.com.is_finite():finite=false
	check(finite,"estado físico permanece finito após perturbação")
	check(lab.core.com.y>0.5,"reacomodação após perturbação (COM %.3f m)"%lab.core.com.y)
	check(lab.postural_memory.has_memory,"memória persiste após reacomodação")

	var mean_tick:float=ticks_us/maxf(1.,samples)/1000.
	print("Inteligência postural · maior passo %.3f m · RMS méd %.3f m máx %.3f m · acomodação %d quadros · %.3f ms/tick"%
		[max_step,mean_rms,max_rms,accommodated_at,mean_tick])
	lab.free()
	print("Integração postural · falhas ",failures.size()," ",failures)
	quit(0 if failures.is_empty() else 1)
