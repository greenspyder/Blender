extends "res://tests/player_input_test.gd"
var folder:String
var serial:=0

func shot(ticks:int,caption:String)->void:
    var label:Label=root.get_node("Legenda")
    label.text=caption
    # Captura a 15 quadros/s. O motor avança oito ticks por quadro a 15 fps.
    for i in ceili(ticks/8.0):
        await process_frame
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_jpg(folder+"/%04d.jpg"%serial,.89)
        serial+=1

func lift_chest(start:Vector3)->void:
    for i in 120:
        var goal:Vector3=start+Vector3.UP*g.core.leg*.8*smoothstep(0.,1.,i/119.)
        motion(15,g.camera.unproject_position(goal))
        await physics_frame

func run()->void:
    if DisplayServer.get_name()=="headless":quit(2);return
    var args:=OS.get_cmdline_user_args()
    folder=args[1]
    var profile=load("res://rig/"+("rose_131" if args[0]=="rose" else "buburosto")+".tres")
    root.size=Vector2i(448,608)
    g=load("res://gameplay/main.tscn").instantiate()
    g.profile=profile
    g.character_catalog=g.character_catalog.duplicate(true)
    g.character_catalog.characters.assign([profile])
    root.add_child(g)
    g.interface.set_minimal(true)
    for id in g.cloth.layers:g.cloth.set_layer_enabled(id,true)
    g.cloth.set_accessory_enabled(false)
    g.framing.yaw=0.
    g.framing.zoom=3.4
    g.framing.target.y=g.core.leg*1.34
    g.framing.apply(g.camera)
    var label:=Label.new()
    label.name="Legenda"
    label.position=Vector2(74,12)
    label.add_theme_font_size_override("font_size",15)
    label.add_theme_constant_override("outline_size",5)
    label.mouse_filter=Control.MOUSE_FILTER_IGNORE
    root.add_child(label)
    await shot(128,profile.display_name+" · Em pé")
    var p:Vector2=g.camera.unproject_position(g.core.bodies.fore_l.global_position)
    var q:Vector2=g.camera.unproject_position(g.core.bodies.fore_r.global_position)
    touch(1,p,true)
    touch(2,q,true)
    motion(1,p+Vector2(28,-49))
    motion(2,q+Vector2(-26,34))
    await shot(120,"Duas pegas")
    touch(1,p,false)
    await shot(64,"Soltura de um lado")
    touch(2,q,false)
    await shot(120,"Retorno dos braços")
    var start:Vector3=g.core.bodies.chest.global_position
    var chest:Vector2=g.camera.unproject_position(start)
    touch(15,chest,true)
    if g.drag_role!="chest":
        push_error("A entrada de suspensão atingiu "+g.drag_role)
        quit(1)
        return
    lift_chest(start)
    await shot(320,"Suspensão por toque no tronco")
    touch(15,chest,false)
    await shot(280,"Soltura e aterrissagem")
    g.select_move(4)
    await shot(200,"Apoio unilateral")
    g.select_move(0)
    await shot(160,"Retorno aos dois pés")
    for body in g.core.bodies.values():body.apply_central_impulse(Vector3.RIGHT*.5*sqrt(g.core.leg*g.core.gravity)*body.mass)
    await shot(144,"Impulso lateral e recuperação")
    g.select_base(1)
    g.request_action("head",true)
    await shot(160,"Sentada · olhar")
    g.select_base(2)
    await shot(144,"Agachada")
    g.select_base(6)
    await shot(224,"Ajoelhada")
    g.framing.yaw=48.
    g.framing.pitch=23.
    g.framing.target.y=g.core.leg*.48
    g.framing.apply(g.camera)
    g.select_base(7)
    await shot(660,"Deitada")
    g.select_base(8)
    await shot(660,"De bruços")
    g.framing.target.y=profile.camera_height
    g.framing.apply(g.camera)
    g.select_base(0)
    await shot(400,"Voltar a ficar em pé")
    g.free()
    quit()
