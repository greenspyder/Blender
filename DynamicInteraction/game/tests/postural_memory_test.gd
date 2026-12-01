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
	check(not mem.within_limits(mid_angles(),Vector3(2.,0.,0.)),"travel fora do range é rejeitado")
	check(not mem.within_limits(mid_angles(),Vector3(0.,909.,0.)),"travel não-finito é rejeitado")

	# 3. Sem manipulação não há memória (evita "sag" espontâneo em repouso).
	mem.reset(); wide_limits()
	for i in 10:mem.observe(0.1,0.,0.01,false,1,["foot_l"],mid_angles(),Vector3.ZERO)
	check(not mem.has_memory,"repouso sem pega não cria memória")
	check(mem.last_status=="sem memória","estado sem memória em repouso")

	# 4. Segurar arma a captura.
	mem.reset(); wide_limits(); mem.effort_high=false
	mem.observe(0.1,0.,0.01,true,1,["foot_l"],mid_angles(),Vector3.ZERO)
	check(mem.last_status=="segurado","segurar arma captura")

	# 5. Após soltar entra em acomodação.
	mem.observe(0.1,0.,0.01,false,1,["foot_l"],mid_angles(),Vector3.ZERO)
	check(mem.last_status=="acomodando","após soltar entra em acomodação")

	# 6. Esforço alto bloqueia a captura.
	mem.reset(); wide_limits(); mem.effort_high=true
	mem.observe(0.1,0.,0.01,true,1,["foot_l"],mid_angles(),Vector3.ZERO)
	for i in 12:mem.observe(0.1,0.,0.01,false,1,["foot_l"],mid_angles(),Vector3.ZERO)
	check(not mem.has_memory,"esforço alto bloqueia captura")
	mem.effort_high=false

	# 7. Estado passivo bloqueia a captura.
	mem.reset(); wide_limits()
	mem.observe(0.1,0.,0.01,true,3,["foot_l"],mid_angles(),Vector3.ZERO)
	for i in 12:mem.observe(0.1,0.,0.01,false,3,["foot_l"],mid_angles(),Vector3.ZERO)
	check(not mem.has_memory,"passivo bloqueia captura")

	# 8. Liberação estável captura uma única vez.
	mem.reset(); wide_limits()
	mem.observe(0.1,0.,0.01,true,1,["foot_l"],mid_angles(),Vector3.ZERO)
	for i in 12:mem.observe(0.1,0.,0.01,false,1,["foot_l"],mid_angles(),Vector3.ZERO)
	check(mem.has_memory,"liberação estável captura memória")
	check(mem.confidence>0.5,"confiança elevada após captura")

	# 9. Alvo é sustentado, não perseguido (não deriva em repouso).
	var saved9:Dictionary=mem.memory_angles.duplicate(true)
	var altered9:=mid_angles(); altered9["chest"]=Vector3(30.,0.,0.)
	for i in 8:mem.observe(0.1,0.,0.01,false,1,["foot_l"],altered9,Vector3.ZERO)
	check(mem.memory_angles["chest"]==saved9["chest"],"alvo não persegue pose divergente sem nova pega")

	# 10. Perturbação distante decai a confiança para permitir recuperação.
	mem.confidence=1.0
	for i in 6:mem.observe(0.1,20.,0.2,false,1,["foot_l"],{},Vector3.ZERO)
	check(mem.confidence<1.0,"perturbação distante (RMS alto) reduz confiança")

	# 11. Suspensão: sem apoio efetivo e sem pega.
	mem.reset(); wide_limits()
	mem.observe(0.1,0.,0.01,true,1,[],mid_angles(),Vector3.ZERO)
	for i in 8:mem.observe(0.1,0.,0.01,false,1,[],mid_angles(),Vector3.ZERO)
	check(mem.suspended,"sem apoio efetivo é suspensão")

	# 12. Blend: sem memória é identidade.
	var no_mem:=Memory.new()
	var p:Dictionary={"travel":Vector3(0.,-.015,0.),"lumbar":Vector3.ZERO,"chest":Vector3.ZERO,"head":Vector3.ZERO}
	check(no_mem.blend(p)["travel"]==p["travel"],"sem memória o blend é identidade")

	# 13. Blend com memória puxa travel/coluna e preserva cabeça.
	wide_limits()
	mem.reset(); wide_limits()
	mem.observe(0.1,0.,0.01,true,1,["foot_l"],mid_angles(),Vector3(0.,-.05,0.))
	for i in 12:mem.observe(0.1,0.,0.01,false,1,["foot_l"],mid_angles(),Vector3(0.,-.05,0.))
	var p2:Dictionary={"travel":Vector3(0.,-.015,0.),"lumbar":Vector3(0.,0.,0.),"chest":Vector3(0.,0.,0.),"head":Vector3(3.,0.,0.)}
	var out2:Dictionary=mem.blend(p2,1.0)
	check(Vector3(out2["travel"]).y<Vector3(p2["travel"]).y,"blend modifica travel")
	check(Vector3(out2["lumbar"]).x>0.,"blend modifica lombar")
	check(Vector3(out2["head"]).x==Vector3(p2["head"]).x,"blend preserva cabeça (independência do olhar)")

	# 14. Âncoras de pé: grava só o lado apoiado e congela durante a pega.
	var mf:=Memory.new()
	mf.observe_feet(false,{"l":true,"r":false},{"l":Vector3(0.1,0.,-0.2),"r":Vector3(9.,9.,9.)})
	check(mf.has_foot("l") and not mf.has_foot("r"),"âncora registrada apenas para pé apoiado")
	check(mf.foot_anchor("l").is_equal_approx(Vector3(0.1,0.,-0.2)),"âncora local da sola capturada")
	mf.observe_feet(true,{"l":true,"r":true},{"l":Vector3(5.,5.,5.),"r":Vector3.ZERO})
	check(mf.foot_anchor("l").is_equal_approx(Vector3(0.1,0.,-0.2)),"âncora congela durante pega")
	mf.observe_feet(false,{"l":true,"r":false},{"l":Vector3(0.2,0.,-0.2)})
	check((mf.foot_anchor("l")-Vector3(0.1,0.,-0.2)).length()>0.0,"âncora converge gradualmente por EMA")

	print("Postural Memory · falhas ",failures.size()," ",failures)
	quit(0 if failures.is_empty() else 1)
