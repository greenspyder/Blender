extends SceneTree

var game
var dest:String
var failure:=false

func _initialize()->void:call_deferred("run")

func ticks(n:int)->void:
    for i in n:await physics_frame

func capture(name_:String)->void:
    for i in 4:await process_frame
    await RenderingServer.frame_post_draw
    var pixels:=root.get_texture().get_image()
    var path:=dest.path_join(name_+".jpg")
    if pixels==null or pixels.save_jpg(path,.90)!=OK:
        failure=true
        return
    print(name_," · ",pixels.get_size()," · ",game.profile.character_id," · ",game.interface.status.text)

func run()->void:
    if DisplayServer.get_name()=="headless":quit(2);return
    var args:=OS.get_cmdline_user_args()
    if args.is_empty():quit(2);return
    dest=args[0]
    root.size=Vector2i(1100,720)
    game=load("res://gameplay/main.tscn").instantiate()
    root.add_child(game)
    current_scene=game
    await ticks(190)
    if game.profile.character_id!="rose":quit(2);return
    await capture("01_rose")
    game.interface.open_tab("Personagem")
    await ticks(32)
    await capture("02_seletor")
    game.interface.open_tab("")
    game.select_base(1)
    await ticks(225)
    await capture("03_rose_sentada")
    if not game.select_character("buburosto"):quit(1);return
    await scene_changed
    game=current_scene
    await ticks(190)
    await capture("04_buburosto")
    game.select_base(1)
    await ticks(225)
    await capture("05_buburosto_sentada")
    game.select_base(0)
    await ticks(140)
    game.request_action("arms",true,{"repeat":true,"amplitude":.85})
    game.request_action("head",true,{"repeat":true,"amplitude":.85})
    game.interface.open_tab("Ações")
    await ticks(90)
    await capture("06_acoes_simultaneas")
    root.size=Vector2i(486,864)
    game.interface.mobile_override=true
    game.resize_game()
    game.interface.open_tab("Personagem")
    await ticks(32)
    await capture("07_vertical")
    root.size=Vector2i(950,500)
    game.resize_game()
    game.interface.open_tab("Vestuário")
    await ticks(32)
    await capture("08_horizontal_figurinos")
    game.free()
    quit(1 if failure else 0)
