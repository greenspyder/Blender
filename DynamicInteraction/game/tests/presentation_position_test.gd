extends SceneTree
## Posições de apresentação: pose, lado da câmera e peça na âncora.
## Não valida Android nem a barra de satisfação.

const Game=preload("res://gameplay/main.tscn")
const SPECS=[
	{"id":"chair","zone":"vaginal","base":1,"face":"back","above":true},
	{"id":"prone","zone":"vaginal","base":8,"face":"back","above":"low"},
	{"id":"chest_close","zone":"chest","base":3,"face":"front","above":false},
	{"id":"low_front","zone":"oral","base":2,"face":"front","above":true},
	{"id":"stand_lean","zone":"vaginal","base":0,"face":"back","above":true},
]
var failures:=PackedStringArray()

func _initialize()->void:call_deferred("run")

func check(ok:bool,title:String)->void:
	if not ok:failures.append(title)

func occupy(ticks:int)->void:
	for i in ticks:await physics_frame

func point_of(adult,kind:String)->Vector3:
	if kind=="chest":return (adult.anchor("breast_l")+adult.anchor("breast_r"))*.5
	return adult.anchor(kind)

func run()->void:
	var g=Game.instantiate()
	var test_path:="user://presentation-%d"%OS.get_process_id()
	g.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses.cfg")
	g.customizations.path=test_path+"-muscles.cfg"
	root.add_child(g)
	await occupy(220)
	check(g.ready_to_pose,"jogo inicia")
	check(g.positions.list().size()==10,"o registro lista dez posições (oito jogáveis + surface e chair_lean depreciadas)")
	for spec in SPECS:
		var id:String=spec.id
		g.select_position(id)
		await occupy(200 if id=="prone" else 140)
		var adult:Node=g.adult
		var point:Vector3=point_of(adult,spec.zone)
		var cam:Vector3=g.camera.global_position
		var tip:Vector3=adult.tip.global_position
		var gap:float=tip.distance_to(point)
		print("apresentação ",id," base ",g.composer.base," zona ",adult.zone_mode," vão ",snapped(gap,0.001)," cam ",cam," ponto ",point)
		check(g.positions.id==id,id+" é a posição corrente")
		check(adult.zone_mode==spec.zone,id+" favorece a zona")
		check(g.composer.base==int(spec.base),id+" usa a base pedida")
		check(g.framing.station,id+" abre a estação")
		check(gap<.16,id+" alinha a peça à zona (%.3f)"%gap)
		var side:Vector3=cam-point
		if spec.face=="front":
			var forward:Vector3=g.adult._model_basis().z
			forward.y=0.
			check(side.dot(forward)>.05,id+" põe a câmera na frente")
		elif id=="prone":
			var rear:Vector3=-g.adult._model_basis().z
			rear.y=0.
			check(side.dot(rear)>.2,id+" põe a câmera atrás, na horizontal")
			check(cam.y<.55,id+" mantém a câmera baixa")
		else:
			var posterior:Vector3=(adult.anchor("glute_l")+adult.anchor("glute_r"))*.5-adult.anchor("vaginal")
			posterior.y=0.
			check(side.dot(posterior)>.05,id+" põe a câmera atrás")
		if id!="prone" and spec.above:check(cam.y>point.y-.04,id+" olha de cima")
		elif id!="prone":check(cam.y<point.y+.12,id+" olha de baixo ou na altura")
		var probe:String="breast_l" if spec.zone=="chest" else spec.zone
		check(adult._zone_radius(probe)>adult.ZONE_RADIUS,id+" alarga a zona principal")
		# Round 3: nenhuma zona mostra mao flutuante DELA — a mao real
		# dela vai ao alvo pelo esqueleto (ver s25_presentation_test);
		# prone mostra as flutuantes do parceiro (V4, partner_hands on
		# por padrao); chest_close NAO mostra maos por padrao (S25 round
		# 4, decisao do dono: as duas do parceiro liam como aleatorias;
		# pressionar e interacao opcional do usuario, nao padrao);
		# chair e stand_lean nao mostram nenhuma (ramos legados
		# removidos). Ajuste a decisao do dono, nao afrouxamento: antes
		# todas as zonas mostravam duas maos.
		if spec.zone=="oral":
			check(adult.hand_points().is_empty(),id+" não mostra mão flutuante (a mão real dela segura a peça)")
		elif id=="prone":
			var pts:Array=adult.hand_points()
			var ids:Array=[]
			for p in pts:
				ids.append(int(p.get("id",0)))
			check(pts.size()==2,id+" mostra as duas mãos do parceiro (V4)")
			check(ids.has(-50) and ids.has(-51),id+" usa os slots do parceiro (-50/-51)")
		elif id=="chest_close":
			check(adult.hand_points().is_empty(),id+" não mostra mão por padrão (S25 round 4)")
		else:
			check(adult.hand_points().is_empty(),id+" não mostra mão de apresentação")
	g.select_position("chair")
	await occupy(40)
	g.adult.detach()
	check(g.adult.state==g.adult.State.DETACHED and g.positions.id=="chair","soltar conserva a cadeira")
	g.adult.reattach()
	await occupy(30)
	check(g.adult.state==g.adult.State.ATTACHED and g.positions.id=="chair","reatar devolve a peça na cadeira")
	check(g.adult.tip.global_position.distance_to(g.adult.anchor("vaginal"))<.16,"a peça reatada continua na pelve")
	g.select_position("free")
	await occupy(20)
	check(g.positions.id=="free" and g.adult.zone_mode=="","livre sai da apresentação")
	print("Apresentação · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)
