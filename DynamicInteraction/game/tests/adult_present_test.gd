extends SceneTree
## Apresentação removida (S25 round 4, decisão do dono): o botão
## "Apresentar" e o modo PRESENTED sumiram — sem as mãos de apresentação
## o modo não tem propósito. A peça fica sempre engajada na posição
## escolhida. Não valida Android nem imagem final.

const Game=preload("res://gameplay/main.tscn")
var failures:=PackedStringArray()
func _initialize()->void:call_deferred("run")
func check(ok:bool,title:String)->void:
	if not ok:failures.append(title)
func occupy(ticks:int)->void:
	for i in ticks:await physics_frame
func run()->void:
	var g=Game.instantiate()
	var test_path:="user://adult-present-%d"%OS.get_process_id()
	g.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses.cfg")
	g.customizations.path=test_path+"-muscles.cfg"
	root.add_child(g)
	await occupy(220)
	check(g.ready_to_pose,"jogo inicia")
	var adult:Node=g.adult
	# A remoção: sem métodos, sem botão, sem estado PRESENTED.
	check(not adult.has_method("present"),"sem present()")
	check(not adult.has_method("cycle_present"),"sem cycle_present()")
	check(not adult.has_method("leave_present"),"sem leave_present()")
	check(adult.get("present_button")==null,"sem botão Apresentar")
	check(adult.get("present_kind")==null,"sem present_kind")
	# Sem enum de estado (S25 round 4: DETACHED sumiu junto com o botão
	# Soltar) — o engajado é o pai do pivô ser a câmera.
	check(adult.pivot.get_parent()==g.camera,"a peça nasce engajada")
	var hud_buttons:Array=adult.hud.find_children("*","Button",true,false)
	var presented_button:=false
	for b in hud_buttons:
		if str(b.text) in ["Apresentar","Trocar"]:presented_button=true
	check(not presented_button,"o HUD não tem botão de apresentação")
	check(not adult.depth_bar.visible,"a barra de profundidade some sem agarre")
	# O que sobrevive: a mira da peça engajada e a ereção por satisfação.
	var aim_px:Vector2=g.camera.unproject_position(adult.tip.global_position)
	check(adult.begin_penis_touch(61,aim_px),"agarrar a haste presa mira")
	adult.drag_penis(61,aim_px+Vector2(90.,0.))
	check(adult.aim_target.x>adult.aim.x,"a mira chega suavizada")
	for i in 60:adult.step(1./60.)
	check(absf(adult.aim.x-adult.aim_target.x)<.05,"a mira alcança o alvo")
	check(adult.aim.x<=adult.AIM_LIMIT.x+.001,"a mira é limitada")
	adult.end_touch(61,true)
	adult.satisfaction=60.
	var length_before:float=adult.form.scale.z
	var tip_before:float=adult.tip.position.length()
	for i in 40:adult.step(1./30.)
	check(adult.erection>.2,"a satisfação erige a peça")
	check(adult.form.scale.z>length_before and adult.tip.position.length()>tip_before,"a ereção alonga a peça e leva o tip")
	check(is_finite(g.core.rms) and g.core.bodies.size()==16,"o corpo continua íntegro")
	g.free()
	for suffix in ["-poses.cfg","-muscles.cfg"]:DirAccess.remove_absolute(test_path+suffix)
	print("Adulto apresentado · falhas ",failures.size()," ",failures)
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)
