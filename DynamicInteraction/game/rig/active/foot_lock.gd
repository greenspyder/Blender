extends RefCounted
## R6P2 item 4 — porte S2d: trava de plantio do pé.
## Mecanismo, nunca código copiado: o sandbox trava o pé de um ragdoll
## com um freio de impulso de contato; aqui não há pé plantado dinâmico
## nem N medido, e um impulso no pé seria desfeito pela mola de pose no
## quadro seguinte. O porte é uma âncora de pé em duas camadas:
## (1) referência — congela `solver.foot_goals[side]` na sola medida no
## engate (o atuador já existe; o freeze é aplicado em
## `lab.adjust_reference`, depois que `balance.sense` reescreve os goals
## e antes do `solver.apply`), para a mola parar de arrastar o pé até a
## sola de repouso; (2) físico — corretivo horizontal capado por N
## dentro de `drive()`, mais hold de orientação com cap de COP.
## Nunca empurra para cima (J.y = 0, sem tocar `weight_assist` nem
## `floor_load_ramp`); nunca escreve `targets[]` nem substitui
## `drive()` — a Active Body continua a única autoridade motora.
## Escopo: poses de pé (`core.hold_stance`) e subida ajoelhado→em pé
## (`core.foot_lock_route`, marcada em `gameplay.select_position`);
## nunca em bases de piso (6/8) nem em pé livre.
##
## Limiares RE-MEDIDOS na BUBUROSTO (sondas S1/S1b/S1c, r6-logs/
## r6p2-4-s1*.log; peso 450,8 N, pé 0,649 kg, sola 0,093×0,230 m,
## física a 120 Hz, `weight_assist` 0,72): nenhum limiar do sandbox foi
## copiado. O fato que mais importa: em pé os pés carregam só
## 0,03–0,15× o peso (a mola segura os outros 72%), então N_MIN do
## sandbox (0,05×) quase nunca engataria — o re-medido é 0,02×.
## N é a média móvel do impulso vertical do pé (sensor A, `segment.gd`).
## A velocidade do ponto de contato é a velocidade do corpo rígido no
## ponto de contato ponderado pelo impulso (não a derivada do ponto
## médio, que salta quando o solver troca de contato).
## Desvio medido do esboço do mapeamento: o congelamento de ângulos de
## perna via `apply_roles` NÃO foi implementado — nas poses de pé a
## referência de perna é estática e o `solve_leg` já a reconstrói a
## partir do goal congelado; na subida os ângulos TÊM de mudar para o
## corpo levantar, e congelá-los brigaria com a subida.

const SIDES:=["l","r"]
## Janela da média móvel de N: 8 quadros a 120 Hz = 66 ms, o mesmo
## tempo dos 4 quadros a 60 Hz do sandbox.
const N_WINDOW_S:=0.066
## N mínimo de um pé realmente apoiado: pé plantado assentado mais
## leve (rear L, 0,029×) vs pé pendurado (chair, 0,002× máx).
const N_MIN:=0.02
## Soltura por descarga: N_MIN/2, mesma razão do sandbox.
const LIFT_N:=0.01
## Velocidade do ponto de contato para engatar: pés parados assentados
## ficam ≤0,03 m/s (mediana), o arrasto na subida é ≥0,6 m/s; a janela
## quieta inicial da subida chega a 0,09 m/s.
const V_ENGAGE:=0.10
## Tempos em segundos (o sandbox conta quadros a 60 Hz; 3/2/3 quadros
## são 50/33/50 ms). ENGAGE_TIME engata a ~0,1–0,3 s, antes do arrasto
## da subida (~0,9 s).
const ENGAGE_TIME:=0.05
const SLIP_TIME:=0.05
## Soltura por descarga: 0,08 s, não 0,033 s (2 quadros a 60 Hz). O N
## da ROSE pisca — o pé descarrega por poucos quadros no balanço da
## pelve — e 4 quadros soltavam a trava a cada piscada (S2 run1: 13
## lifts numa subida). A subida descarrega o pé por ~0,5 s, então
## 0,08 s ainda solta lá.
const LIFT_TIME:=0.08
const TIP_TIME:=0.05
## Ganhos do corretivo (adimensionais). ATENÇÃO à escala em dt: o
## sandbox usa BETA=0,2/GAMMA=0,1 a 60 Hz, e a força do corretivo
## escala com 1/dt² (J=-m·BETA·e/dt por quadro, força=J/dt). A 120 Hz
## os mesmos ganhos deixam o laço 4× mais rígido, saturando o cap de
## atrito (N é só 13–68 N por pé) a cada quadro — medido na S2 run1:
## slips em rajada, re-engate imediato e a pelve pior que o baseline.
## Os ganhos abaixo são os do sandbox com a rigidez em força igualada
## (BETA ∝ dt²: 0,2/4 = 0,05; GAMMA 0,1/4 = 0,025). Com eles, e=0,02 m
## pede ~0,08 N·s, dentro do cap a N=13 N (0,11 N·s).
const BETA:=0.05
const GAMMA:=0.025
## Zona morta do corretivo: abaixo de 5 mm de erro e 0,02 m/s o pé
## está parado o bastante; o J só injectaria ruído do solver.
const DEADBAND_E:=0.005
const DEADBAND_V:=0.02
## Espera após um slip antes de re-engatar: sem ela o ciclo
## engata→satura→solta→re-engata roda a ~10 Hz e cada re-engate
## re-congela o goal num ponto novo, balançando a pelve.
const SLIP_COOLDOWN:=0.25
## Cap de atrito. O material de atrito chão/pé não está documentado no
## código; 1,0 é o atrito default do Godot. Demanda medida: máx 1,95
## na subida, 2,04 em rear — o cap liga em transientes, por desenho.
const MU:=1.0
## Engate só com o pé sob o corpo: a âncora é onde o pé estava quando
## engatou, e nas transições entre poses de pé o pé está em trânsito,
## longe da projeção da pelve — ancorar ali congela o pé num ponto
## largo/assimétrico (base de 0,64 m no fim do laço da suíte postural)
## e a transição seguinte para o piso parte de uma base que o pé não
## consegue desfazer em 2,6 s de blend: a memória de perna de chão
## semeia com o pé ainda à frente e o corpo empoleira a pelve a
## 0,69 m em vez de 0,42 m (diag2v3, r6p2-4-diag2-on-v3.log; a suíte
## postural e o contato da peça regrediram por isso). Medido: pés
## assentados ficam a 0,05–0,15 m da projeção da pelve; as âncoras
## que quebraram o prone estavam a 0,32–0,33 m.
const STANCE_MAX:=0.25
## Rolamento do ponto de contato ao longo da sola antes de mover a
## âncora: ~9% do comprimento da sola (0,230 m).
const ROLL_M:=0.02

var enabled:=false
var _feet:Dictionary={}
var stats:Dictionary={}

func reset()->void:
	_feet.clear()
	stats.clear()

func reset_stats()->void:
	stats.clear()
	for side in SIDES:
		stats[side]={"engages":0,"slips":0,"lifts":0,"tips":0,"rolls":0,"held":0,"peak_ratio":0.0,"peak_err":0.0,"peak_n":0.0}

func locked(side:String)->bool:
	return _feet.has(side) and bool(_feet[side]["on"])

func _state(side:String)->Dictionary:
	if not _feet.has(side):
		_feet[side]={"on":false,"still":0.0,"over":0.0,"low":0.0,"tip":0.0,
			"anchor":Transform3D.IDENTITY,"local":Vector3.ZERO,"rot":Quaternion.IDENTITY,
			"n_hist":[],"n_avg":0.0,"acc":Vector3.ZERO,"cool":0.0,
			"local_smooth":Vector3.ZERO,"roll_time":0.0,
			"goal_blend":Transform3D.IDENTITY,"has_goal_blend":false}
	return _feet[side]

## Âncora em espaço do esqueleto, para congelar `solver.foot_goals`.
## (`Node3D.to_local` só aceita ponto; para Transform3D usa-se a
## inversa afim do global — o mesmo que `foot_goals` já usa, via
## `sk.to_local(ponto)` para a origem.)
## O goal NÃO salta para a âncora: ele desliza até ela com tau 0,1 s.
## O salto (S2 run1) mudava a referência de perna em até 0,30 m num
## quadro e balançava a pelve; o blend chega ao mesmo lugar em ~0,25 s,
## antes do arrasto da subida (~0,9 s).
func anchor_goal(core,side:String,dt:float,current_goal:Transform3D)->Transform3D:
	if not locked(side):return current_goal
	var f:Dictionary=_state(side)
	var anchor_sk:Transform3D=core.reference.global_transform.affine_inverse()*(_feet[side]["anchor"] as Transform3D)
	if not bool(f["has_goal_blend"]):
		f["goal_blend"]=current_goal
		f["has_goal_blend"]=true
	var w:float=1.0-exp(-maxf(dt,0.0001)/0.1)
	f["goal_blend"]=(f["goal_blend"] as Transform3D).interpolate_with(anchor_sk,w)
	return f["goal_blend"]

static func _shortest(q:Quaternion)->Quaternion:
	return -q if q.w<0.0 else q

func _contact_point(foot)->Vector3:
	if float(foot.impulse_y)>0.0:return foot.impulse_point
	return foot.support_point

func update(core,dt:float)->void:
	if stats.is_empty():reset_stats()
	var active:bool=enabled and (core.hold_stance or core.foot_lock_route)
	var weight:float=float(core.profile.mass_kg)*float(core.gravity)
	for side in SIDES:
		var foot=core.bodies.get("foot_"+side)
		if foot==null:continue
		var f:Dictionary=_state(side)
		var st:Dictionary=stats[side]
		if not active:
			f["on"]=false
			f["still"]=0.0
			(f["n_hist"] as Array).clear()
			continue
		var n_raw:float=float(foot.impulse_y)/maxf(dt,0.0001)
		var hist:Array=f["n_hist"]
		hist.append(n_raw)
		var win:int=maxi(1,ceili(N_WINDOW_S/maxf(dt,0.0001)))
		while hist.size()>win:hist.pop_front()
		var n_sum:=0.0
		for x in hist:n_sum+=float(x)
		f["n_avg"]=n_sum/float(hist.size())
		var n_avg:float=f["n_avg"]
		st["peak_n"]=maxf(float(st["peak_n"]),n_avg/weight)
		var touch:bool=foot.grounded
		var cp:Vector3=_contact_point(foot)
		var vp:Vector3=foot.linear_velocity+foot.angular_velocity.cross(cp-foot.global_position)
		vp.y=0.0
		var pelvis:Vector3=core.bodies.pelvis.global_position
		var stance_d:float=Vector2(foot.global_position.x-pelvis.x,foot.global_position.z-pelvis.z).length()
		if not bool(f["on"]):
			if float(f["cool"])>0.0:
				f["cool"]=maxf(0.0,float(f["cool"])-dt)
				f["still"]=0.0
			elif touch and n_avg>=N_MIN*weight and vp.length()<V_ENGAGE and stance_d<=STANCE_MAX:
				f["still"]=float(f["still"])+dt
			else:
				f["still"]=0.0
			if float(f["still"])>=ENGAGE_TIME:
				var phys:Transform3D=core.physical_pose("foot_"+side)
				f["on"]=true
				f["over"]=0.0
				f["low"]=0.0
				f["tip"]=0.0
				f["acc"]=Vector3.ZERO
				f["anchor"]=Transform3D(phys.basis,phys*core.profile.sole_for(side))
				f["rot"]=phys.basis.orthonormalized().get_rotation_quaternion()
				f["local"]=foot.global_transform.affine_inverse()*cp
				f["local_smooth"]=f["local"]
				f["roll_time"]=0.0
				f["has_goal_blend"]=false
				st["engages"]=int(st["engages"])+1
			continue
		# Travado.
		if n_avg<LIFT_N*weight:
			f["low"]=float(f["low"])+dt
			if float(f["low"])>=LIFT_TIME:
				f["on"]=false
				f["still"]=0.0
				st["lifts"]=int(st["lifts"])+1
				continue
		else:
			f["low"]=0.0
		# Rolamento não é deslize: o ponto de contato muda de lugar na
		# sola quando o pé balança (calcanhar/ponta); a âncora acompanha.
		# O ponto de contato ponderado pelo impulso SALTA quando o solver
		# troca de contato (N pequeno, 1–2 contatos): comparar o ponto
		# cru soltava a âncora 100–300× por pose na S2 run1. Usa-se a
		# média móvel (tau 0,1 s) e exige-se 0,05 s fora do limite.
		if touch:
			var local_now:Vector3=foot.global_transform.affine_inverse()*cp
			var w_roll:float=1.0-exp(-maxf(dt,0.0001)/0.1)
			f["local_smooth"]=(f["local_smooth"] as Vector3).lerp(local_now,w_roll)
			if (f["local_smooth"] as Vector3).distance_to(f["local"] as Vector3)>ROLL_M:
				f["roll_time"]=float(f["roll_time"])+dt
			else:
				f["roll_time"]=0.0
			if float(f["roll_time"])>=0.05:
				f["local"]=f["local_smooth"]
				f["roll_time"]=0.0
				var phys2:Transform3D=core.physical_pose("foot_"+side)
				f["anchor"]=Transform3D(phys2.basis,phys2*core.profile.sole_for(side))
				st["rolls"]=int(st["rolls"])+1
		var sole_now:Vector3=core.physical_pose("foot_"+side)*core.profile.sole_for(side)
		var e:Vector3=sole_now-(f["anchor"] as Transform3D).origin
		e.y=0.0
		var v:Vector3=foot.linear_velocity
		v.y=0.0
		st["peak_err"]=maxf(float(st["peak_err"]),e.length())
		# Zona morta: erro e velocidade de ruído do solver não pedem J.
		if e.length()<DEADBAND_E and v.length()<DEADBAND_V:
			_flat_hold(core,side,f,st,dt)
			st["held"]=int(st["held"])+1
			continue
		var m:float=float(foot.mass)
		var j_fb:Vector3=-m*(v+e*(BETA/maxf(dt,0.0001)))
		var j_i:Vector3=-m*e*(GAMMA/maxf(dt,0.0001))
		f["acc"]=(f["acc"] as Vector3)+j_i
		var j:Vector3=j_fb+(f["acc"] as Vector3)
		var cap:float=MU*n_avg*maxf(dt,0.0001)
		var ratio:float=j.length()/maxf(cap,1e-6)
		# A razão só existe com cap real: com N~0 o cap vai a zero e a
		# razão explode sem significar nada (S2 run1: picos de 145000).
		if n_avg>=LIFT_N*weight:
			st["peak_ratio"]=maxf(float(st["peak_ratio"]),ratio)
		if ratio>1.0:
			j=j*(cap/j.length())
			f["acc"]=j-j_fb
			f["over"]=float(f["over"])+dt
			if float(f["over"])>=SLIP_TIME:
				f["on"]=false
				f["still"]=0.0
				f["cool"]=SLIP_COOLDOWN
				st["slips"]=int(st["slips"])+1
				continue
		else:
			f["over"]=0.0
		j.y=0.0
		foot.apply_central_impulse(j)
		_flat_hold(core,side,f,st,dt)
		st["held"]=int(st["held"])+1

## Hold de orientação: para pitch/roll e segura a inclinação do
## engate, com impulso angular capado por N × meia-sola (o limite do
## centro de pressão). Yaw livre. Se o cap estourar por TIP_TIME, a
## inclinação guardada passa a ser a atual (o calcanhar ou a borda pode
## levantar; nada a segura).
func _flat_hold(core,side:String,f:Dictionary,st:Dictionary,dt:float)->void:
	var foot=core.bodies["foot_"+side]
	var cur:Quaternion=foot.global_transform.basis.orthonormalized().get_rotation_quaternion()
	var err_q:Quaternion=_shortest((f["rot"] as Quaternion)*cur.inverse())
	var err:Vector3=Vector3.ZERO
	if err_q.get_angle()>1e-5:
		err=err_q.get_axis()*err_q.get_angle()
	err.y=0.0
	var w:Vector3=foot.angular_velocity
	var w_h:=Vector3(w.x,0.0,w.z)
	var want:Vector3=-w_h+err*(BETA/maxf(dt,0.0001))
	var inertia:Basis=foot.get_inverse_inertia_tensor().inverse()
	var l:Vector3=inertia*want
	l.y=0.0
	var b:Basis=foot.global_transform.basis
	var bx:=Vector3(b.x.x,0.0,b.x.z)
	var bz:=Vector3(b.z.x,0.0,b.z.z)
	if bx.length_squared()<0.0001 or bz.length_squared()<0.0001:return
	bx=bx.normalized()
	bz=bz.normalized()
	var n_dt:float=float(f["n_avg"])*maxf(dt,0.0001)
	var cap_pitch:float=n_dt*float(core.profile.sole_half_length)*float(core.leg)
	var cap_roll:float=n_dt*float(core.profile.sole_half_width)*float(core.leg)
	var lp:float=l.dot(bx)
	var lr:float=l.dot(bz)
	var ratio:float=maxf(absf(lp)/maxf(cap_pitch,1e-9),absf(lr)/maxf(cap_roll,1e-9))
	if ratio>1.0:
		f["tip"]=float(f["tip"])+dt
		if float(f["tip"])>=TIP_TIME:
			f["rot"]=cur
			f["tip"]=0.0
			st["tips"]=int(st["tips"])+1
	else:
		f["tip"]=0.0
	lp=clampf(lp,-cap_pitch,cap_pitch)
	lr=clampf(lr,-cap_roll,cap_roll)
	foot.apply_torque_impulse(bx*lp+bz*lr)

func stats_line()->String:
	var parts:=PackedStringArray()
	for side in SIDES:
		var st:Dictionary=stats.get(side,{})
		if st.is_empty():continue
		parts.append("%s on=%d eng=%d slip=%d lift=%d tip=%d roll=%d held=%d peak_ratio=%.2f peak_err=%.3f peak_n=%.2fx"%[
			side.to_upper(),int(locked(side)),int(st.get("engages",0)),int(st.get("slips",0)),
			int(st.get("lifts",0)),int(st.get("tips",0)),int(st.get("rolls",0)),int(st.get("held",0)),
			float(st.get("peak_ratio",0.0)),float(st.get("peak_err",0.0)),float(st.get("peak_n",0.0))])
	return "LOCK "+" | ".join(parts)
