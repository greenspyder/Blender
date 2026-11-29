extends SceneTree
## Executar em X11/Windows com o caminho absoluto da pasta de saída.
var game
var dest:String
func _initialize()->void:call_deferred("run")
func frame(name_:String)->void:
    for i in 18:await process_frame
    await RenderingServer.frame_post_draw
    var image:=root.get_texture().get_image()
    if image==null or image.save_jpg(dest.path_join(name_+".jpg"),.93)!=OK:
        push_error("Captura indisponível: "+name_)
        quit(1)
    print(name_," · ",image.get_size()," · painel ",game.interface.panel.get_global_rect()," · navegação ",game.interface.rail.get_global_rect())
func run()->void:
    if DisplayServer.get_name()=="headless":quit(2);return
    dest=OS.get_cmdline_user_args()[0]
    root.size=Vector2i(1280,800)
    game=load("res://gameplay/main.tscn").instantiate()
    root.add_child(game)
    for i in 210:await physics_frame
    await frame("desktop")
    game.interface.open_tab("Personagem")
    await frame("personagem")
    game.interface.open_tab("Ações")
    game.request_action("head",true)
    game.request_action("squat",true)
    await frame("acoes_simultaneas")
    root.size=Vector2i(486,864)
    game.interface.mobile_override=true
    game.resize_game()
    await frame("android_vertical")
    game.interface.actions.expanded="squat"
    game.interface.refresh_actions()
    await frame("acao_parametros")
    root.size=Vector2i(900,450)
    game.resize_game()
    game.interface.open_tab("Ajustes")
    await frame("android_horizontal_ajustes")
    game.interface.open_tab("Vestuário")
    await frame("vestuario")
    game.interface.set_minimal(true)
    await frame("recolhida")
    game.free()
    quit()
