extends SceneTree
var failures:=PackedStringArray()
var scene=preload("res://gameplay/main.tscn")
func _initialize()->void:call_deferred("run")
func check(ok:bool,title:String)->void:
    if not ok:failures.append(title)
func tap(control:Control)->void:
    var pixel:=control.get_global_rect().get_center()
    for down in [true,false]:
        var e:=InputEventScreenTouch.new()
        e.index=4
        e.position=pixel
        e.pressed=down
        root.push_input(e,true)
        await process_frame

func run()->void:
    var g=scene.instantiate()
    root.add_child(g)
    for i in 180:await physics_frame
    var ui=g.interface
    await tap(ui.tabs["Ações"])
    var button_rect:Rect2=g.adult.present_button.get_global_rect()
    print("depurar toque · alvo ",ui.tabs["Ações"].get_global_rect()," · botão ",button_rect," · tela ",g.get_window().size)
    check(ui.current=="Ações" and ui.panel.visible,"toque na navegação abre painel")
    for screen in [Vector2i(360,640),Vector2i(486,864),Vector2i(900,450),Vector2i(1280,800)]:
        root.size=screen
        g.resize_game()
        for i in 5:await process_frame
        if ui.current!="Ações":ui.open_tab("Ações")
        for i in 5:await process_frame
        var rail:Rect2=ui.rail.get_global_rect()
        var panel:Rect2=ui.panel.get_global_rect()
        var bounds:=Rect2(Vector2.ZERO,ui.hud.size)
        check(bounds.encloses(panel) and bounds.encloses(rail) and not rail.intersects(panel),"geometria "+str(screen))
        check(not ui.center.get_global_rect().intersects(panel),"atalho da câmera livre")
        for button in ui.panel.find_children("*","Button",true,false):
            if not button.is_visible_in_tree():continue
            check(button.size.x+.5>=button.get_minimum_size().x,"legenda íntegra "+button.text)
        for tab in ui.tabs.values():
            check(tab.size.y>=44 and tab.get_minimum_size().x<=tab.size.x,"alvo e legenda "+tab.text)
        print(screen," · painel ",panel," · navegação ",rail)
    await tap(ui.actions.cards.head.toggle)
    await tap(ui.actions.cards.arms.toggle)
    check(g.action_state().actions.head.enabled and g.action_state().actions.arms.enabled,"duas ações pelos cartões")
    ui.actions.cards.head.more.pressed.emit()
    check(ui.actions.cards.head.details.visible and not ui.actions.cards.arms.details.visible,"um detalhe expandido")
    ui.actions.cards.head.fields.speed.slider.value=1.8
    ui.actions.cards.head.fields.paused.pressed.emit()
    check(is_equal_approx(g.action_state().actions.head.speed,1.8) and g.action_state().actions.head.paused and not g.action_state().actions.arms.paused,"controles individuais")
    ui.open_tab("Personagem")
    check(ui.options.character_cards.keys()==["rose","buburosto"],"dois perfis reais registrados")
    var previous:Resource=g.character_catalog
    var catalog=previous.duplicate()
    catalog.characters=previous.characters.duplicate()
    var fixture=g.profile.duplicate()
    fixture.character_id="teste"
    catalog.characters.append(fixture)
    check(catalog.entries().size()==3 and previous.entries().size()==2,"registro dinâmico isolado")
    check(not g.select_character("ausente"),"seleção inválida preservada")
    ui.set_minimal(true)
    check(not ui.rail.visible and not ui.panel.visible and ui.restore.visible,"recolher")
    ui.restore.pressed.emit()
    check(ui.rail.visible and not ui.panel.visible,"restaurar navegação")
    g.set_graphics(2);g.set_physics_quality(0);g.set_sensitivity(1.7);g.select_fabric(2)
    g.framing.yaw=43.
    g.save_preferences()
    g.free()
    g=scene.instantiate();root.add_child(g)
    check(g.graphics_quality==2 and g.cloth.quality==0 and g.cloth.preset_index==2 and is_equal_approx(g.camera_sensitivity,1.7) and is_equal_approx(g.framing.yaw,43.),"preferências automáticas após reabrir")
    g.restore_preferences()
    check(is_equal_approx(g.camera_sensitivity,1.) and is_equal_approx(g.framing.yaw,26.),"restaurar padrões")
    # Registro temporário apenas no teste. A troca real deve remontar a cena com o perfil escolhido.
    var registered=g.character_catalog
    var saved=registered.characters.duplicate()
    var alternate=g.profile.duplicate()
    alternate.character_id="fixture"
    alternate.display_name="Fixture"
    alternate.outfits=alternate.outfits.duplicate()
    alternate.outfits.clear()
    registered.characters.append(alternate)
    current_scene=g
    check(g.select_character("fixture"),"comando troca personagem registrado")
    await scene_changed
    g=current_scene
    check(g.profile.character_id=="fixture" and g.interface.options.character_cards.has("fixture"),"perfil e seletor remontados")
    registered.characters=saved
    g.free()
    print("Interface do jogador · ",failures)
    quit(0 if failures.is_empty() else 1)
