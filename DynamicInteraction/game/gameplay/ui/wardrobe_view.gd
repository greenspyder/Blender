extends RefCounted
var ui
var game
var mode:Button
var fabric:=OptionButton.new()
var accessory:Button
var options:Dictionary={}
var layer_buttons:Dictionary={}
func build(owner,parent:Control)->void:
    ui=owner
    game=ui.game
    var state:Dictionary=game.cloth.wardrobe_state()
    ui.label(parent,"Figurino",16)
    for id in state.outfits:
        var b:Button=ui.button(parent,state.outfits[id].label,"Vestuário",func():
            if game.cloth.select_catalog_outfit(id):game.save_preferences()
            refresh())
        b.toggle_mode=true
        b.alignment=HORIZONTAL_ALIGNMENT_LEFT
        options[id]=b
    for id in game.cloth.layers:
        var layer=game.cloth.layers[id]
        var button:Button=ui.button(parent,layer.label if not layer.label.is_empty() else layer.id.capitalize(),"Vestuário",func():
            if game.cloth.toggle_catalog_piece(id):game.save_preferences()
            refresh())
        button.toggle_mode=true
        layer_buttons[id]=button
    if not game.profile.layers.is_empty():
        ui.button(parent,"Só roupa íntima","Vestuário",func():
            game.cloth.wear_underlayers()
            game.save_preferences()
            refresh())
    ui.label(parent,"Puxe pela borda. Solte para largar o tecido ou toque nele de novo para continuar.",14)
    ui.label(parent,"Tecido",14)
    parent.add_child(fabric)
    fabric.custom_minimum_size.y=44
    for i in 4:fabric.add_item(game.cloth.Profile.NAMES[i],i)
    fabric.item_selected.connect(func(index):game.select_fabric(fabric.get_item_id(index)))
    mode=ui.button(parent,"Ajustar tecido por toque","Personalizada",func():
        game.set_interaction(0 if game.interaction_mode.mode==1 else 1)
        refresh()
        if game.interaction_mode.mode==1:ui.open_tab(""))
    mode.toggle_mode=true
    ui.button(parent,"Alisar ajustes","",game.interaction_mode.reset)
    accessory=ui.button(parent,"Pano independente","",func():
        game.cloth.set_accessory_enabled(not game.cloth.accessory_enabled)
        game.save_preferences()
        refresh())
    accessory.toggle_mode=true
    ui.button(parent,"Restaurar figurino","",func():
        game.cloth.select_catalog_outfit(game.cloth.outfit_id)
        game.interaction_mode.reset()
        game.save_preferences()
        refresh())
    refresh()
func refresh()->void:
    for id in options:options[id].set_pressed_no_signal(game.cloth.catalog_complete(id))
    for id in layer_buttons:
        var state:String=game.cloth.piece_state(id)
        var label:String=game.cloth.layers[id].label
        if label.is_empty():label=str(id).capitalize()
        layer_buttons[id].set_pressed_no_signal(state=="Vestida")
        layer_buttons[id].text=label+" · "+state.to_lower()
        layer_buttons[id].tooltip_text="Guardar "+label if state=="Vestida" else "Vestir "+label
    mode.set_pressed_no_signal(game.interaction_mode.mode==1)
    mode.text="Voltar ao corpo" if game.interaction_mode.mode==1 else "Ajustar tecido por toque"
    var preset:int=game.cloth.preset_index
    if preset==4 and fabric.get_item_index(4)<0:
        fabric.add_item("Personalizado",4)
        fabric.set_item_disabled(fabric.get_item_index(4),true)
    fabric.select(fabric.get_item_index(preset))
    accessory.set_pressed_no_signal(game.cloth.accessory_enabled)
