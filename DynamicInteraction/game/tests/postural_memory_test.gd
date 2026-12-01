extends SceneTree
## Valida a lógica pura da 1.3.5.1.2 — Postural Memory — sem cena física.
const Memory=preload("res://rig/active/postural_memory.gd")
var failures:=PackedStringArray()
var mem:=Memory.new()

func _initialize()->void:call_deferred("run")
func check(ok:bool,what:String)->void:
	if not ok:failures.append(what)

func mid_angles()->Dictionary:
	var angles:Dictionary={}
	for role in Memory.ROLES:angles[role]=Vector3.ZERO
	angles["lumbar"]=Vector3(12.,0.,0.)
	angles["chest"]=Vector3(8.,0.,0.)
	return angles

func wide_limits()->void:
	for role in Memory.ROLES:mem.limits[role]=[Vector3(-80.,-80.,-80.),Vector3(80.,80.,80.)]

func run()->void:
	wide_limits()

	# 1. Classificação de apoios: pé é sustentação, joelho é contato.
	mem.classify_supports(["foot_l","foot_r","shin_l","chest","pelvis","palm_r"])
	check(mem.effective_supports.has("foot_l") and mem.effective_supports.has("pelvis") and mem.effective_supports.has("palm_r"),"pé, pelve e mão são apoios efetivos")
	check(mem.contacts_only.has("shin_l") and mem.contacts_only.has("chest"),"joelho e tórax são apenas contato")
	check(not mem.effective_supports.has("shin_l"),"joelho não é sustentação")

	# 2. Viabilidade: dobras no fim do range são aceitas; travel fora é rejeitado.
	var angles:=mid_angles()
	angles["thigh_l"]=Vector3(75.,0.,0.)
	check(mem.within_limits(angles,Vector3.ZERO),"ângulo próximo ao limite é viável (dobra)")
	var bad_travel:=Vector3(2.,0.,0.)
	check(not mem.within_limits(mid_angles(),bad_travel),"travel fora do range é rejeitado")
	check(not mem.within_limits(mid_angles(),Vector3(0.,909.,0.)),"travel não-finito é rejeitado")

	# 3. Porta de estabilidade: instável não memoriza.
	mem.reset(); wide_limits()
	mem.observe(0.1,1.5,0.01,false,1,["foot_l"],mid_angles(),Vector3.ZERO)
	check(not mem.has_memory,"instável não cria memória")

	# 4. Estado passivo não memoriza (sem autoridade muscular).
	mem.reset(); wide_limits()
	for i in 10:mem.observe(0.1,0.,0.01,false,3,["foot_l"],mid_angles(),Vector3.ZERO)
	check(not mem.has_memory,"passivo não memoriza")

	# 5. Esforço alto não memoriza.
	mem.reset(); wide_limits()
	mem.effort_high=true
	for i in 10:mem.observe(0.1,0.,0.01,false,1,["foot_l"],mid_angles(),Vector3.ZERO)
	check(not mem.has_memory,"esforço alto não memoriza")
	mem.effort_high=false

	# 6. Estável + viável + baixo esforço cria memória após MIN_STABLE.
	mem.reset(); wide_limits()
	for i in 5:mem.observe(0.1,0.,0.01,false,1,["foot_l"],mid_angles(),Vector3.ZERO)
	check(mem.has_memory,"estável cria memória após consolidação")

	# 7. Segurar congela a memória.
	var saved:Vector3=Vector3(mem.memory_angles["lumbar"])
	mem.observe(0.1,0.,0.01,true,1,["foot_l"],mid_angles(),Vector3.ZERO)
	check(mem.last_status=="segurado","segurar congela memória")
	check(mem.memory_angles["lumbar"]==saved,"memória preservada durante pega")

	# 8. Acomodação após soltar: não grava imediatamente a nova pose.
	var altered8:=mid_angles(); altered8["lumbar"]=Vector3(30.,0.,0.)
	mem.observe(0.1,0.,0.01,false,1,["foot_l"],altered8,Vector3.ZERO)
	check(mem.last_status=="acomodando","após soltar entra em acomodação")
	check(mem.memory_angles["lumbar"]==saved,"acomodação não sobrescreve memória")

	# 9. Suspensão: sem apoio efetivo, not held -> suspensão reconhecida.
	mem.reset(); wide_limits()
	mem.observe(0.1,0.,0.01,false,1,[],mid_angles(),Vector3.ZERO)
	check(mem.suspended,"sem apoio efetivo é suspensão")

	# 10. EMA: duas pose próximas convergem parcialmente.
	mem.reset(); wide_limits()
	mem.observe(0.1,0.,0.01,false,1,["foot_l"],mid_angles(),Vector3.ZERO)
	mem.observe(0.1,0.,0.01,false,1,["foot_l"],mid_angles(),Vector3.ZERO)
	mem.observe(0.1,0.,0.01,false,1,["foot_l"],mid_angles(),Vector3.ZERO)
	mem.observe(0.1,0.,0.01,false,1,["foot_l"],mid_angles(),Vector3.ZERO)
	mem.observe(0.1,0.,0.01,false,1,["foot_l"],mid_angles(),Vector3.ZERO)
	var altered:=mid_angles(); altered["chest"]=Vector3(20.,0.,0.)
	mem.observe(0.1,0.,0.01,false,1,["foot_l"],altered,Vector3.ZERO)
	var moved:float=absf(Vector3(mem.memory_angles["chest"]).x-8.)
	check(moved>0.0 and moved<12.,"EMA mistura gradualmente a nova configuração")

	# 11. Blend sem memória não altera a referência.
	var no_mem:=Memory.new()
	var p:Dictionary={"travel":Vector3(0.,-.015,0.),"lumbar":Vector3.ZERO,"chest":Vector3.ZERO,"head":Vector3.ZERO}
	var out:Dictionary=no_mem.blend(p)
	check(out["travel"]==p["travel"],"sem memória o blend é identidade")

	# 12. Blend com memória puxa travel/lumbar/chest, mas não head.
	var m2:=Memory.new(); wide_limits()
	m2.limits=mem.limits
	var cap:=mid_angles(); cap["lumbar"]=Vector3(11.,0.,0.)
	for i in 6:m2.observe(0.1,0.,0.01,false,1,["foot_l"],cap,Vector3(0.,-.05,0.))
	var p2:Dictionary={"travel":Vector3(0.,-.015,0.),"lumbar":Vector3(0.,0.,0.),"chest":Vector3(0.,0.,0.),"head":Vector3(3.,0.,0.)}
	var out2:Dictionary=m2.blend(p2,1.0)
	check(Vector3(out2["travel"]).y<Vector3(p2["travel"]).y,"blend modifica travel")
	check(Vector3(out2["lumbar"]).x>0.,"blend modifica lombar")
	check(Vector3(out2["head"]).x==Vector3(p2["head"]).x,"blend preserva cabeça (independência do olhar)")

	# 13. Âncoras de pé: grava só o lado apoiado e congela durante a pega.
	var mf:=Memory.new()
	mf.observe_feet(false,{"l":true,"r":false},{"l":Vector3(0.1,0.,-0.2),"r":Vector3(9.,9.,9.)})
	check(mf.has_foot("l") and not mf.has_foot("r"),"âncora registrada apenas para pé apoiado")
	check(mf.foot_anchor("l").is_equal_approx(Vector3(0.1,0.,-0.2)),"âncora local da sola capturada")
	mf.observe_feet(true,{"l":true,"r":true},{"l":Vector3(5.,5.,5.),"r":Vector3.ZERO})
	check(mf.foot_anchor("l").is_equal_approx(Vector3(0.1,0.,-0.2)),"âncora congela durante pega")

	# 14. Âncora converge gradualmente por EMA.
	mf.observe_feet(false,{"l":true,"r":false},{"l":Vector3(0.2,0.,-0.2)})
	var moved14:float=(mf.foot_anchor("l")-Vector3(0.1,0.,-0.2)).length()
	check(moved14>0.0 and moved14<0.1,"âncora converge gradualmente por EMA")

	print("Postural Memory · falhas ",failures.size()," ",failures)
	quit(0 if failures.is_empty() else 1)
