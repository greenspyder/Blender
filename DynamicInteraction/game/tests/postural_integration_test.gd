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

	# Assentamento inicial.
	for i in 180:await physics_frame

	# Continuidade: o deslocamento da pelve por quadro não pode "teleportar".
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
	check(max_gap<lab.balance.length_scale*0.035,"erro pivô/pele limitado (%.3f m)"%max_gap)
	check(max_step<0.25,"continuidade da pelve sem teletransporte (maior passo %.3f m)"%max_step)

	# Memória formada após consolidação.
	check(lab.postural_memory.has_memory,"memória postural formada")
	check(lab.postural_memory.last_status in ["memorizado","consolidando"],"status da memória coerente")

	# Classificação de apoios no estado estável em pé.
	check(lab.postural_memory.effective_supports.has("foot_l") or lab.postural_memory.effective_supports.has("foot_r"),"solas são apoios efetivos")
	check(not lab.postural_memory.effective_supports.has("shin_l"),"joelho não é apoio efetivo")

	# Erro RMS e oscilação da última janela.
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

	# Perturbação leve: o corpo deve permanecer finito e se reacomodar.
	var chest:RigidBody3D=lab.core.bodies.chest
	chest.apply_central_impulse(Vector3.BACK*chest.mass*0.6)
	var finite:=true
	for i in 120:
		await physics_frame
		if not lab.core.com.is_finite():finite=false
	check(finite,"estado físico permanece finito após perturbação")
	check(lab.core.com.y>0.5,"reacomodação após perturbação (COM %.3f m)"%lab.core.com.y)

	check(lab.postural_memory.has_memory,"memória persiste após reacomodação")
	check(lab.postural_memory.has_foot("l") or lab.postural_memory.has_foot("r"),"âncoras de pé persistem")
	var mean_tick:float=ticks_us/maxf(1.,samples)/1000.
	print("Inteligência postural · maior passo %.3f m · RMS méd %.3f m máx %.3f m · acomodação %d quadros · %.3f ms/tick"%
		[max_step,mean_rms,max_rms,accommodated_at,mean_tick])
	lab.free()
	print("Integração postural · falhas ",failures.size()," ",failures)
	quit(0 if failures.is_empty() else 1)
