extends SceneTree
## Tamanho da peça depreciado (integração Burnice, decisão do dono): o slider
## "Tamanho da peça" sai do menu e `piece_size` fica travado em 1,0 — a peça
## usa sempre o tamanho do modelo (penis_burnice.glb). Mesmo padrão da D5 /
## Surface (surface_deprecation_test) e da chair_lean.
## Não valida Android.

const Game=preload("res://gameplay/main.tscn")
var failures:=PackedStringArray()

func _initialize()->void:call_deferred("run")

func check(ok:bool,title:String)->void:
	if not ok:failures.append(title)

func occupy(ticks:int)->void:
	for i in ticks:await physics_frame

func run()->void:
	var g=Game.instantiate()
	var test_path:="user://piecesize-deprecation-%d"%OS.get_process_id()
	g.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses.cfg")
	g.customizations.path=test_path+"-muscles.cfg"
	root.add_child(g)
	await occupy(220)
	check(g.ready_to_pose,"jogo inicia")
	var adult:Node=g.adult
	# A peça nova está viva: esqueleto do penis_burnice.glb em Form.
	check(adult.model_scene!=null,"peça usa geometria customizada (penis_burnice.glb)")
	check(adult.form.get_child_count()>0,"malha da peça foi instanciada em Form")
	var sk:Skeleton3D=null
	for n in adult.form.find_children("*","Skeleton3D",true,false):
		sk=n
		break
	check(sk!=null,"o modelo novo traz esqueleto (RIG-Armature.001)")
	if sk!=null:
		check(sk.get_bone_count()==15,"o esqueleto tem os 15 ossos")
		check(sk.find_bone("balls.bone")>=0,"o esqueleto tem balls.bone")
		check(sk.find_bone("DEF-Bone")>=0,"o esqueleto tem os DEF da haste")
	check(is_equal_approx(adult.TIP_LENGTH,.141),"TIP_LENGTH é a glande do penis_burnice.glb (0,1405 m)")
	# Cor de pele: as superfícies skin.coc* do GLB exportam brancas (materiais
	# procedurais sem Principled no Blender); o override restaura a cor de pele
	# do produto. Glare (vidro) e CUM ficam como exportados.
	var skin_total:=0
	var skin_overridden:=0
	var other_overridden:=false
	for n in adult.form.find_children("*","MeshInstance3D",true,false):
		var mi:=n as MeshInstance3D
		var mesh:=mi.mesh
		if mesh==null:continue
		for i in mesh.get_surface_count():
			var mat:=mesh.surface_get_material(i)
			if mat==null:continue
			if mat.resource_name.begins_with("skin.coc"):
				skin_total+=1
				if mi.get_surface_override_material(i)==adult.skin_material:skin_overridden+=1
			elif mi.get_surface_override_material(i)!=null:
				other_overridden=true
	check(skin_total>0,"o modelo tem superfícies skin.coc")
	check(skin_overridden==skin_total,"as superfícies de pele usam o override de cor de pele")
	check(not other_overridden,"glare e CUM não recebem override de pele")
	# piece_size travado em 1,0, mesmo quando chamado com outro valor.
	check(is_equal_approx(adult.piece_size,1.),"piece_size é 1,0")
	adult.set_piece_size(1.5)
	check(is_equal_approx(adult.piece_size,1.),"set_piece_size(1.5) não muda piece_size")
	adult.set_piece_size(.5)
	check(is_equal_approx(adult.piece_size,1.),"set_piece_size(0.5) não muda piece_size")
	# Sem multiplicador de tamanho, o alcance do tip é só ereção × TIP_LENGTH.
	adult.erection=1.
	check(is_equal_approx(adult._tip_reach(),adult.ERECTION_MAX*adult.TIP_LENGTH),"o alcance do tip em ereção total é 1,18 × TIP_LENGTH")
	adult.erection=0.
	check(is_equal_approx(adult._tip_reach(),adult.ERECTION_MIN*adult.TIP_LENGTH),"o alcance do tip sem ereção é 0,90 × TIP_LENGTH")
	# O repasse no jogo foi removido.
	check(not g.has_method("set_piece_size"),"o jogo não tem mais set_piece_size")
	# Menu: o slider saiu de Ajustes; o resto do menu continua.
	var ajustes:Control=g.interface.sections["Ajustes"]
	var found_piece:=false
	var found_sensitivity:=false
	for label in ajustes.find_children("*","Label",true,false):
		var text:String=str((label as Label).text)
		if text.contains("Tamanho da peça"):found_piece=true
		if text.contains("Sensibilidade da câmera"):found_sensitivity=true
	check(not found_piece,"o menu não tem mais o slider de tamanho da peça")
	check(found_sensitivity,"o menu continua com a sensibilidade da câmera")
	check(g.interface.options.get("piece_size")==null,"player_options não tem mais piece_size")
	print("Depreciação piece_size · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)
