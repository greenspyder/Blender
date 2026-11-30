extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
    var g=load("res://gameplay/main.tscn").instantiate()
    g.profile=load("res://rig/buburosto.tres")
    g.character_catalog=g.character_catalog.duplicate()
    g.character_catalog.characters=g.character_catalog.characters.duplicate()
    g.character_catalog.characters.assign([g.profile])
    root.add_child(g)
    root.size=Vector2i(520,600)
    for i in 60:await physics_frame
    g.interface.set_minimal(true)
    g.framing.pitch=1
    g.framing.zoom=.69
    for yaw in [0,60,90,180]:
        g.framing.target=g.core.bodies.head.global_position
        g.framing.yaw=yaw
        g.framing.apply(g.camera)
        await process_frame
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_jpg(OS.get_cmdline_user_args()[0]+"/hair_"+str(yaw)+".jpg",.9)
    g.free()
    quit()
