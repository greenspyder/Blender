extends "res://tests/wardrobe_recovery_touch_test.gd"
## Captura o viewport do Godot durante remoção por arraste e restauração pelo catálogo.
var folder:=""
var serial:=0
var caption:=Label.new()
func frames(n:int,note:String)->void:
    caption.text=note
    for i in n:
        await process_frame
        await RenderingServer.frame_post_draw
        if root.get_texture().get_image().save_jpg(folder+"/%04d.jpg"%serial,.92)!=OK:
            push_error("Falha ao gravar quadro")
            quit(2)
            return
        serial+=1
func run()->void:
    if DisplayServer.get_name()=="headless":quit(2);return
    var args:=OS.get_cmdline_user_args()
    var model:=args[0]
    folder=args[1]
    var profile=load("res://rig/"+("rose_131" if model=="rose" else "buburosto")+".tres")
    root.size=Vector2i(480,800)
    game=load("res://gameplay/main.tscn").instantiate()
    game.profile=profile
    game.character_catalog=game.character_catalog.duplicate(true)
    game.character_catalog.characters.assign([profile])
    root.add_child(game)
    current_scene=game
    game.set_interaction(1)
    game.cloth.set_quality(0)
    game.cloth.select_catalog_outfit(game.cloth.outfit_id)
    game.cloth.set_accessory_enabled(false)
    game.interface.set_minimal(true)
    caption.position=Vector2(64,12)
    caption.add_theme_font_size_override("font_size",15)
    caption.add_theme_constant_override("outline_size",5)
    caption.mouse_filter=Control.MOUSE_FILTER_IGNORE
    root.add_child(caption)
    game.framing.yaw=0.
    game.framing.pitch=8.
    game.framing.apply(game.camera)
    for j in 100:await physics_frame
    await frames(14,profile.display_name+"  ·  Figurino completo")
    var id:="blusa"
    var p:=locate(game,id)
    if not p.is_finite():push_error("Pega ausente");quit(1);return
    for i in 28:
        var drag:=InputEventScreenDrag.new()
        drag.index=3
        drag.position=p+Vector2(120,-28)*smoothstep(0.,1.,(i+1)/28.)
        root.push_input(drag,true)
        await frames(1,"Arraste pela superfície da peça")
    touch(p+Vector2(120,-28),false)
    if not game.cloth.dropped.has(id):push_error("Peça não removida");quit(1);return
    await frames(20,"Peça solta")
    game.interface.set_minimal(false)
    await open_menu()
    await frames(15,"Catálogo de vestuário")
    await tap_control(game.interface.wardrobe.options[game.cloth.outfit_id])
    for i in 3:await process_frame
    if not visible(id):push_error("Restauração incompleta");quit(1);return
    await close_menu()
    game.interface.set_minimal(true)
    await frames(22,"Figurino restaurado pelo toque")
    game.select_base(2)
    await frames(18,"Joelhos flexionados")
    var lower:="short" if model=="rose" else "calca"
    p=locate(game,lower)
    if not p.is_finite():push_error("Pega ausente na peça inferior");quit(1);return
    for offset:Vector2 in [Vector2(95,8),Vector2(113,15),Vector2(-94,19)]:
        var quick:=InputEventScreenDrag.new()
        quick.index=3
        quick.position=p+offset
        root.push_input(quick,true)
        await frames(3,"Inversão rápida do arraste")
    if not game.cloth.dropped.has(lower):push_error("Peça inferior não se soltou");quit(1);return
    touch(p+Vector2(-94,19),false)
    game.set_interaction(0)
    game.select_base(0)
    await frames(14,"Peça em contato com os membros")
    var start:Vector3=game.core.bodies.chest.global_position
    var chest:Vector2=game.camera.unproject_position(start)
    touch(chest,true)
    if game.drag_id!=3:push_error("Sem pega no tronco");quit(1);return
    for i in 20:
        var lift:=InputEventScreenDrag.new()
        lift.index=3
        lift.position=game.camera.unproject_position(start+Vector3.UP*game.core.leg*.8*smoothstep(0.,1.,(i+1)/18.))
        root.push_input(lift,true)
        await frames(1,"Suspensão pelo tronco")
    await frames(7,"Suspensão pelo tronco")
    touch(chest,false)
    var omega:=Vector3.RIGHT*3.8
    for body in game.core.bodies.values():
        body.apply_central_impulse(omega.cross(body.global_position-game.core.com)*body.mass)
        var inv:Basis=body.get_inverse_inertia_tensor()
        if absf(inv.determinant())>.000001:body.apply_torque_impulse(inv.inverse()*omega)
    var states:Dictionary={}
    var min_height:=INF
    for i in 65:
        var state:String=game.posture_status()
        states[state]=true
        min_height=minf(min_height,game.core.bodies.pelvis.global_position.y)
        await frames(1,"Após soltura  ·  "+state)
    print("Estados após a soltura ",states.keys()," menor altura da pelve ",min_height)
    print(profile.character_id," ",serial," quadros do Godot · ",game.cloth.piece_state(id))
    game.free()
    caption.free()
    quit()
