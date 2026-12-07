extends RefCounted
var ui
var game
var graphics:=OptionButton.new()
var physics:=OptionButton.new()
var sensitivity:Dictionary
var piece_size:Dictionary
var haptics:=CheckButton.new()
var character_cards:Dictionary={}

func build(owner)->void:
    ui=owner
    game=ui.game
    var roster:Control=ui.sections["Personagem"]
    var profiles:Dictionary=game.character_catalog.entries()
    for id in profiles:
        var profile:Resource=profiles[id]
        var card:=PanelContainer.new()
        roster.add_child(card)
        var row:=HBoxContainer.new()
        card.add_child(row)
        var portrait:=TextureRect.new()
        portrait.texture=profile.thumbnail if profile.thumbnail!=null else ui.Icons.get_icon("Personagem")
        portrait.custom_minimum_size=Vector2(78,92)
        portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
        portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
        portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
        row.add_child(portrait)
        var stack:=VBoxContainer.new()
        stack.alignment=BoxContainer.ALIGNMENT_CENTER
        stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
        row.add_child(stack)
        var name_:String=profile.display_name if not profile.display_name.is_empty() else id
        var title:Label=ui.label(stack,name_,20)
        title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
        if id==game.profile.character_id:
            var selected:Label=ui.label(stack,"✓  Em jogo",14)
            selected.modulate=Color("#f1b5d2")
        else:
            var status:Label=ui.label(stack,"",13)
            status.hide()
            ui.button(stack,"Selecionar","",func():
                if not game.select_character(id):
                    status.text="Não foi possível carregar."
                    status.show())
        character_cards[id]=card
    var panel:Control=ui.sections["Ajustes"]
    selection(panel,"Qualidade gráfica",graphics,["Econômica","Equilibrada","Detalhada"],game.set_graphics)
    selection(panel,"Qualidade física",physics,["Econômica","Equilibrada","Detalhada"],game.set_physics_quality)
    sensitivity=ui.slider(panel,"Sensibilidade da câmera",.5,2.,.1,game.set_sensitivity)
    # Tamanho da peça (slider único, proporcional: comprimento e grossura
    # juntos; com brilho branco ao aumentar, V10 P-7). Fica em Ajustes,
    # meio escondido, fora da área principal de ações.
    piece_size=ui.slider(panel,"Tamanho da peça",1.,1.5,.05,game.set_piece_size)
    haptics.text="Vibração"
    haptics.toggled.connect(game.set_haptics)
    panel.add_child(haptics)
    ui.button(panel,"Recolher controles","menu",func():ui.set_minimal(true))
    ui.button(panel,"Restaurar padrões","",func():game.restore_preferences();refresh())
    refresh()

func selection(parent:Control,title:String,menu:OptionButton,choices:Array,change:Callable)->void:
    ui.label(parent,title,14)
    parent.add_child(menu)
    menu.custom_minimum_size.y=44
    for choice in choices:menu.add_item(choice)
    menu.item_selected.connect(change)

func refresh()->void:
    graphics.select(game.graphics_quality)
    physics.select(game.cloth.quality)
    sensitivity.slider.set_value_no_signal(game.camera_sensitivity)
    sensitivity.value.text="%.1f×"%game.camera_sensitivity
    var ps:=1.
    if game.adult!=null:ps=game.adult.piece_size
    piece_size.slider.set_value_no_signal(ps)
    piece_size.value.text="%.2f×"%ps
    haptics.set_pressed_no_signal(game.haptics_enabled)
