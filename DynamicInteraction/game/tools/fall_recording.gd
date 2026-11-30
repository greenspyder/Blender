extends "res://tests/garment_removal_test.gd"
## Executar com --fixed-fps 15. A entrada e a perturbação são iguais nas duas versões.
var game
var folder:String
var caption:=Label.new()
var serial:=0

func drag(p:Vector2)->void:
    var e:=InputEventScreenDrag.new()
    e.index=3
    e.position=p
    root.push_input(e,true)

func frames(n:int,label_:String)->void:
    for i in n:
        caption.text=label_
        await process_frame
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_jpg(folder+"/%04d.jpg"%serial,.9)
        serial+=1

func scene(profile:Resource)->void:
    game=load("res://gameplay/main.tscn").instantiate()
    game.profile=profile
    game.character_catalog=game.character_catalog.duplicate(true)
    game.character_catalog.characters.assign([profile])
    root.add_child(game)
    current_scene=game
    game.set_interaction(0)
    game.select_base(0)
    game.interface.set_minimal(true)
    for id in game.cloth.layers:game.cloth.set_layer_enabled(id,true)
    game.cloth.set_quality(0)
    game.cloth.set_accessory_enabled(false)
    game.framing.yaw=0.
    game.framing.pitch=10.
    game.framing.zoom=4.1
    game.framing.target.y=game.core.leg*1.27
    game.framing.apply(game.camera)

func run()->void:
    if DisplayServer.get_name()=="headless":quit(2);return
    var args:=OS.get_cmdline_user_args()
    var profile=load("res://rig/"+("rose_131" if args[0]=="rose" else "buburosto")+".tres")
    folder=args[1]
    root.size=Vector2i(448,576)
    scene(profile)
    caption.position=Vector2(72,13)
    caption.add_theme_font_size_override("font_size",17)
    caption.add_theme_constant_override("outline_size",6)
    caption.mouse_filter=Control.MOUSE_FILTER_IGNORE
    root.add_child(caption)
    for i in 160:await physics_frame
    await frames(12,profile.display_name+"  ·  "+args[2])
    var start:Vector3=game.core.bodies.chest.global_position
    var p:Vector2=game.camera.unproject_position(start)
    touch(p,true)
    if game.drag_id!=3:push_error("Sem pega no tronco");quit(1);return
    for i in 20:
        drag(game.camera.unproject_position(start+Vector3.UP*game.core.leg*.8*smoothstep(0.,1.,(i+1)/18.)))
        await frames(1,"Suspensão pelo tronco")
    await frames(7,"Suspensão pelo tronco")
    touch(p,false)
    var omega:=Vector3.RIGHT*3.8
    for b in game.core.bodies.values():
        b.apply_central_impulse(omega.cross(b.global_position-game.core.com)*b.mass)
        var inv:Basis=b.get_inverse_inertia_tensor()
        if absf(inv.determinant())>.000001:b.apply_torque_impulse(inv.inverse()*omega)
    for i in 92:
        var observed:String=game.posture_status() if game.has_method("posture_status") else game.interface.status.text
        await frames(1,"Após soltura  ·  "+observed)
    print("Após soltura: ",game.core.bodies.pelvis.global_position,"  apoios ",game.core.active_support)
    game.free()
    scene(profile)
    game.set_interaction(1)
    game.framing.zoom=3.5
    game.framing.target.y=game.core.leg*.83
    game.framing.apply(game.camera)
    for i in 80:await physics_frame
    await frames(10,"Nova cena  ·  ensaio de tecido")
    var id:String="short" if args[0]=="rose" else "calca"
    p=locate(game,id)
    if not p.is_finite():push_error("Sem pega na peça");quit(1);return
    for i in 24:
        drag(p+Vector2(144.,38.)*smoothstep(0.,1.,(i+1)/23.))
        await frames(1,"Arraste da peça")
    if not game.cloth.dropped.has(id):push_error("Sem remoção");quit(1);return
    touch(p+Vector2(144,38),false)
    var item=game.cloth.dropped[id]
    for i in 45:
        var center:=Vector3.ZERO
        for point:Vector3 in item.solver.position:center+=point
        center/=item.solver.position.size()
        game.framing.target.x=lerpf(game.framing.target.x,center.x*.52,.14)
        game.framing.target.z=lerpf(game.framing.target.z,center.z*.52,.14)
        game.framing.apply(game.camera)
        await frames(1,"Soltura da peça")
    print("Fim do ensaio de tecido: ",item.mesh.get_aabb())
    game.free()
    caption.free()
    quit()
