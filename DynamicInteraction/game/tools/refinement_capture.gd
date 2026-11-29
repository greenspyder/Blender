extends SceneTree
var game
var dest:String
func _initialize()->void:call_deferred("run")
func ticks(n:int)->void:
    for i in n:await physics_frame
func shot(label_:String)->void:
    await process_frame
    await RenderingServer.frame_post_draw
    var image:=root.get_texture().get_image()
    if image.save_jpg(dest.path_join(label_+".jpg"),.9)!=OK:quit(1)
func run()->void:
    if DisplayServer.get_name()=="headless":quit(2);return
    dest=OS.get_cmdline_user_args()[0]
    root.size=Vector2i(640,800)
    game=load("res://gameplay/main.tscn").instantiate()
    root.add_child(game)
    current_scene=game
    for id in ["rose","buburosto"]:
        if game.profile.character_id!=id:
            if not game.select_character(id):quit(1);return
            await scene_changed
            game=current_scene
        for pose in [0,1,2]:
            game.select_base(pose)
            await ticks(105)
            await shot(id+"_"+str(pose))
        game.select_base(0)
        await ticks(110)
        game.interface.open_tab("Vestuário")
        await shot(id+"_menu")
        game.interface.open_tab("")
        for piece in game.cloth.layers:
            game.cloth.set_layer_enabled(piece,piece in ["sutia","calcinha"])
        await ticks(40)
        await shot(id+"_camadas")
        if id=="buburosto":
            game.cloth.reset_outfit()
            game.interface.set_minimal(true)
            game.framing.yaw=4.
            game.framing.pitch=1.
            game.framing.zoom=.7
            game.framing.target=game.core.bodies.head.global_position
            game.framing.apply(game.camera)
            await shot("buburosto_rosto")
    game.free()
    quit()
