extends SceneTree

const Game=preload("res://gameplay/main.tscn")
var errors:=PackedStringArray()

func _initialize()->void:call_deferred("run")

func check(ok:bool,label_:String)->void:
    if not ok:errors.append(label_)

func settle(n:int)->void:
    for i in n:await physics_frame

func run()->void:
    var game=Game.instantiate()
    var catalog=game.character_catalog.duplicate()
    catalog.characters=game.character_catalog.characters.duplicate()
    var broken:Resource=catalog.characters[0].duplicate()
    broken.character_id="invalido"
    broken.skeleton_path=NodePath("EsqueletoAusente")
    catalog.characters.append(broken)
    game.character_catalog=catalog
    var cfg:=ConfigFile.new()
    cfg.set_value("player","character","invalido")
    cfg.save(game.PREF_PATH)
    root.add_child(game)
    current_scene=game
    await settle(12)
    check(game.profile.character_id=="hibana","recuperação ao abrir perfil inválido")
    var retired:Control=game.interface.options.character_cards["burnice"]
    var retired_buttons:Array[Node]=retired.find_children("*","Button",true,false)
    check(retired_buttons.size()==1 and (retired_buttons[0] as Button).disabled and str((retired_buttons[0] as Button).text)=="Depreciada","Burnice listada como depreciada")
    check(not game.select_character("burnice") and game.profile.character_id=="hibana","a Burnice depreciada não entra em jogo")
    check(not game.select_character("invalido") and current_scene==game and not game.character_manager.last_errors.is_empty(),"falha preserva personagem ativo")
    game.set_sensitivity(1.6)
    game.framing.yaw=41.
    game.set_physics_quality(0)
    game.cloth.set_layer_enabled("upper_clothes",false)
    game.cloth.set_layer_enabled("lower_clothes",false)
    game.request_action("head",true)
    game.save_preferences()
    var loads:=PackedInt32Array()
    var objects:=PackedInt32Array()
    var ids:=["buburosto","rose","hibana"]
    var rose_disabled:=false
    for i in 10:
        var id:String=ids[i % 3]
        var old_scene:WeakRef=weakref(game)
        var old_body:WeakRef=weakref(game.core.bodies.pelvis)
        var old_skin:WeakRef=weakref(game.core.skin)
        game.interface.open_tab("Personagem")
        await process_frame
        var card:Control=game.interface.options.character_cards[id]
        var selection:=card.find_children("*","Button",true,false)
        if selection.size()!=1:
            errors.append("cartão de seleção "+id)
            break
        var now:=Time.get_ticks_usec()
        selection[0].pressed.emit()
        await scene_changed
        game=current_scene
        loads.append((Time.get_ticks_usec()-now)/1000)
        await settle(9)
        objects.append(Performance.get_monitor(Performance.OBJECT_COUNT))
        check(old_scene.get_ref()==null and old_body.get_ref()==null and old_skin.get_ref()==null,"liberação "+str(i))
        check(game.profile.character_id==id and game.character_manager.capabilities.body,"perfil "+id)
        check(game.core.bodies.size()==16 and game.find_children("*","RigidBody3D",true,false).size()==16,"um corpo físico "+id)
        check(game.composer.base==0 and not game.composer.actions.head.enabled,"estado físico novo "+id)
        check(is_equal_approx(game.framing.yaw,41.) and is_equal_approx(game.camera_sensitivity,1.6) and game.cloth.quality==0,"preferências globais "+id)
        if id=="hibana":
            # Sem retrato próprio: o cartão usa o ícone genérico.
            check(game.profile.thumbnail==null,"Hibana sem retrato")
            var new_card:Control=game.interface.options.character_cards[id]
            var portrait:Array[Node]=new_card.find_children("*","TextureRect",true,false)
            check(portrait.size()==1 and (portrait[0] as TextureRect).texture==game.interface.Icons.get_icon("Personagem"),"retrato genérico da Hibana")
            check(not game.cloth.layer_enabled.upper_clothes and not game.cloth.layer_enabled.lower_clothes,"figurino da Hibana restaurado")
        else:
            check(game.profile.thumbnail!=null,"perfil e retrato "+id)
            if id=="rose":
                if not rose_disabled:
                    game.cloth.set_layer_enabled("blusa",false)
                    game.cloth.set_layer_enabled("sutia",false)
                    game.save_preferences()
                    rose_disabled=true
                else:
                    check(not game.cloth.layer_enabled.blusa and not game.cloth.layer_enabled.sutia,"figurino da Rosé restaurado")
            else:
                check(game.cloth.layer_enabled.sutia,"sutiã independente por perfil")
    print("Ciclo de vida · trocas em ms ",loads," · objetos vivos ",objects," · ",errors)
    game.free()
    quit(0 if errors.is_empty() else 1)
