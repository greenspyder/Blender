extends "res://tests/garment_removal_test.gd"
var game
var count_ok:=0
var issues:=PackedStringArray()
func expect(ok:bool,desc:String)->void:
    if not ok:issues.append(desc)
func tap_control(c:Control)->void:
    var ui=game.interface
    if ui.scroll.is_ancestor_of(c):
        ui.scroll.ensure_control_visible(c)
        await process_frame
    var rect:=c.get_global_rect()
    var area:Rect2=ui.scroll.get_global_rect().intersection(rect) if ui.scroll.is_ancestor_of(c) else rect
    var p:=area.get_center()
    # The portrait overlay covers the centre of some wide wardrobe buttons.
    # Tap the exposed label inside the clipped button, as a player can.
    if ui.scroll.is_ancestor_of(c):p.x=area.position.x+minf(18.,area.size.x*.5)
    for pressed in [true,false]:
        var e:=InputEventScreenTouch.new()
        e.index=0
        e.pressed=pressed
        e.position=p
        root.push_input(e,true)
        await process_frame
func close_menu()->void:
    if game.interface.current!="":await tap_control(game.interface.tabs["Vestuário"])
func open_menu()->void:
    await tap_control(game.interface.tabs["Vestuário"])
    for i in 3:await process_frame
func remove(id:String)->bool:
    var p:=locate(game,id)
    if not p.is_finite():return false
    var drag:=InputEventScreenDrag.new()
    drag.index=3
    drag.position=p+Vector2(142,29)
    root.push_input(drag,true)
    touch(drag.position,false)
    await physics_frame
    return game.cloth.dropped.has(id)
func visible(id:String)->bool:
    if not game.cloth.layer_enabled[id] or game.cloth.dropped.has(id):return false
    for slot in game.cloth.layers[id].meshes:
        var n:MeshInstance3D=game.cloth.garment_nodes[slot]
        if not n.visible or n.mesh==null or n.skin==null or n.get_active_material(0)==null:return false
    return true
func run()->void:
    var args:=OS.get_cmdline_user_args()
    var model:=args[0] if args.size() else "rose"
    var cycles:=int(args[1]) if args.size()>1 else 20
    var profile=load("res://rig/"+("rose_131" if model=="rose" else "buburosto")+".tres")
    root.size=Vector2i(480,800)
    game=load("res://gameplay/main.tscn").instantiate()
    game.profile=profile
    game.character_catalog=game.character_catalog.duplicate(true)
    game.character_catalog.characters.assign([profile])
    root.add_child(game)
    current_scene=game
    var cloth=game.cloth
    var ui=game.interface
    game.set_interaction(1)
    for i in 60:await physics_frame
    var list:=["sutia","calcinha","blusa","short" if model=="rose" else "calca"]
    for i in cycles:
        var id:String=list[i%list.size()]
        # Retira camadas de fora para que a peça de baixo possa ser realmente tocada.
        if id in ["sutia","calcinha"]:cloth.wear_underlayers()
        else:cloth.select_catalog_outfit(cloth.outfit_id)
        await close_menu()
        for j in 4:await physics_frame
        if not await remove(id):issues.append("sem pega "+id);continue
        var old:WeakRef=weakref(cloth.dropped[id])
        await open_menu()
        var b:Button=ui.wardrobe.layer_buttons[id]
        expect(not b.button_pressed,"botão marcado para peça solta "+id)
        var method:String=["conjunto","peça","restaurar","peça"][i%4]
        if method=="peça":await tap_control(b)
        elif method=="conjunto":await tap_control(ui.wardrobe.options[cloth.outfit_id])
        else:
            var restore:Button
            for node in ui.sections["Vestuário"].find_children("*","Button",true,false):
                if node.text=="Restaurar figurino":restore=node
            await tap_control(restore)
        for j in 3:await process_frame
        var ok:bool=visible(id) and old.get_ref()==null and cloth.loose_hold==null
        print(model," ciclo ",i+1," ",id," ",method," estado ",cloth.piece_state(id)," visível ",ok)
        expect(ok,"restauração "+method+" "+id)
        if ok:count_ok+=1
    print("Catálogo ",model," ",count_ok,"/",cycles," falhas ",issues)
    game.free()
    quit(int(not issues.is_empty()))
