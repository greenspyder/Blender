extends SceneTree
## Mesmo enquadramento e mesma sequência em ambas as revisões. Exige renderizador gráfico.
var game
var destination:String
func _initialize()->void:call_deferred("run")
func ticks(n:int)->void:
    for _i in n:await physics_frame
func photo(name_:String)->void:
    await RenderingServer.frame_post_draw
    var img:=root.get_texture().get_image()
    if img==null or img.save_jpg(destination.path_join(name_+".jpg"),.91)!=OK:
        push_error("Falha na captura "+name_)
        quit(1)
func run()->void:
    destination=OS.get_cmdline_user_args()[0]
    DirAccess.make_dir_recursive_absolute(destination)
    root.size=Vector2i(850,780)
    game=load("res://gameplay/main.tscn").instantiate()
    root.add_child(game)
    game.interface.hud.hide()
    game.cloth.set_quality(0)
    game.framing.yaw=28.;game.framing.pitch=6.;game.framing.zoom=2.3
    game.framing.apply(game.camera)
    game.select_base(1)
    await ticks(300)
    await photo("assento_repouso")
    print("aceitou Agachar sentada: ",game.composer.enable("squat",true))
    await ticks(185)
    await photo("assento_acao")
    game.composer.enable("squat",false)
    game.select_base(4)
    await ticks(310)
    await photo("roupa_caminhada")
    if game.cloth.has_method("set_outfit"):
        if not game.cloth.set_outfit("passeio"):
            push_error("Falha ao vestir o conjunto Passeio")
            quit(1)
            return
        await ticks(180)
        await photo("figurino_passeio")
    game.free()
    quit()
