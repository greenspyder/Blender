extends RefCounted
const Icons=preload("res://gameplay/ui/icons.gd")
const ThemeAsset=preload("res://gameplay/ui/player_theme.tres")
const Line=preload("res://gameplay/ui/affordance_line.gd")
const TABS=["Personagem","Ações","Vestuário","Ajustes"]
var game
var hud:=Control.new()
var panel:=PanelContainer.new()
var rail:=PanelContainer.new()
var brand:=Label.new()
var status:=Label.new()
var center:Button
var eye:Button
var restore:Button
var stick:Panel
var knob:Panel
var side_buttons:Array[Button]=[]
var height_buttons:Array[Button]=[]
var affordance_buttons:Dictionary={}
var affordance_line:Control
var affordance_text:Label
var affordance_release:Button
var header:Label
var scroll:=ScrollContainer.new()
var content:=VBoxContainer.new()
var nav:BoxContainer
var sections:Dictionary={}
var tabs:Dictionary={}
var current:=""
var minimal:=false
var compact:=false
var mobile_override:=false
var transition:Tween
var clock:=0.
var actions=preload("res://gameplay/ui/actions_view.gd").new()
var wardrobe=preload("res://gameplay/ui/wardrobe_view.gd").new()
var options=preload("res://gameplay/ui/player_options.gd").new()
var last_state:Dictionary={}

func label(parent:Control,caption:String,points:=14)->Label:
    var node:=Label.new()
    node.text=caption
    node.add_theme_font_size_override("font_size",points)
    node.mouse_filter=Control.MOUSE_FILTER_IGNORE
    parent.add_child(node)
    return node

func button(parent:Control,caption:String,icon_key:String,action:Callable)->Button:
    var node:=Button.new()
    node.text=caption
    node.custom_minimum_size.y=48
    if icon_key!="":
        node.icon=Icons.get_icon(icon_key)
        node.add_theme_constant_override("icon_max_width",19)
    node.pressed.connect(action)
    parent.add_child(node)
    return node

func slider(parent:Control,title:String,lo:float,hi:float,step_:float,changed:Callable)->Dictionary:
    var box:=VBoxContainer.new()
    parent.add_child(box)
    var line:=HBoxContainer.new()
    box.add_child(line)
    var caption:=label(line,title,13)
    caption.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    var value:=label(line,"",13)
    var range_:=HSlider.new()
    range_.custom_minimum_size.y=48
    range_.min_value=lo
    range_.max_value=hi
    range_.step=step_
    range_.value_changed.connect(func(v):value.text=str(snappedf(v,.01));changed.call(v))
    box.add_child(range_)
    return {"row":box,"slider":range_,"value":value}

func bind_game()->void:
    actions.build(self,sections["Ações"])
    wardrobe.build(self,sections["Vestuário"])
    options.build(self)
    refresh_actions()

func create(owner)->VBoxContainer:
    game=owner
    var layer:=CanvasLayer.new()
    game.add_child(layer)
    layer.add_child(hud)
    hud.theme=ThemeAsset
    hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
    hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hud.add_child(brand)
    brand.text="R O S E"
    brand.add_theme_font_size_override("font_size",22)
    brand.modulate=Color("#f8dfed")
    brand.mouse_filter=Control.MOUSE_FILTER_IGNORE
    hud.add_child(status)
    status.add_theme_font_size_override("font_size",13)
    status.modulate=Color("#ddccd8")
    status.mouse_filter=Control.MOUSE_FILTER_IGNORE
    hud.add_child(rail)
    rail.theme_type_variation="PlayerRail"
    nav=BoxContainer.new()
    rail.add_child(nav)
    for title in TABS:
        var item:=button(nav,title,title,open_tab.bind(title))
        item.theme_type_variation="NavTab"
        item.toggle_mode=true
        item.size_flags_horizontal=Control.SIZE_EXPAND_FILL
        tabs[title]=item
    center=button(hud,"","center",func():game.recenter())
    center.tooltip_text="Recentralizar câmera"
    center.accessibility_name="Recentralizar câmera"
    eye=button(hud,"","eye_open",_press_eye)
    eye.tooltip_text="Esconder interações"
    eye.accessibility_name="Mostrar ou esconder interações"
    eye.focus_mode=Control.FOCUS_NONE
    restore=button(hud,"","menu",func():set_minimal(false))
    restore.accessibility_name="Mostrar controles"
    restore.hide()
    stick=Panel.new()
    stick.mouse_filter=Control.MOUSE_FILTER_IGNORE
    var base_style:=StyleBoxFlat.new()
    base_style.bg_color=Color(1,1,1,.14)
    base_style.set_corner_radius_all(56)
    stick.add_theme_stylebox_override("panel",base_style)
    knob=Panel.new()
    knob.mouse_filter=Control.MOUSE_FILTER_IGNORE
    knob.size=Vector2(46,46)
    var knob_style:=StyleBoxFlat.new()
    knob_style.bg_color=Color(1,1,1,.42)
    knob_style.set_corner_radius_all(23)
    knob.add_theme_stylebox_override("panel",knob_style)
    stick.add_child(knob)
    hud.add_child(stick)
    stick.hide()
    _build_affordances()
    add_height_button("↑",1.)
    add_height_button("↓",-1.)
    hud.add_child(panel)
    var body:=VBoxContainer.new()
    panel.add_child(body)
    var row:=HBoxContainer.new()
    body.add_child(row)
    header=label(row,"",20)
    header.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    var close:=button(row,"","close",open_tab.bind(""))
    close.theme_type_variation="ToolIcon"
    close.accessibility_name="Fechar painel"
    body.add_child(scroll)
    scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
    scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_AUTO
    scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
    scroll.add_child(content)
    content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    for title in TABS:
        var section:=VBoxContainer.new()
        content.add_child(section)
        section.hide()
        sections[title]=section
    panel.hide()
    return content

func blocks_input(pixel:Vector2)->bool:
    for node in [panel,rail,center,eye,restore,affordance_release]:
        if node!=null and node.is_visible_in_tree() and node.get_global_rect().has_point(pixel):return true
    for form_id in affordance_buttons:
        var node:Button=affordance_buttons[form_id]
        if node!=null and node.is_visible_in_tree() and node.get_global_rect().has_point(pixel):return true
    for node in height_buttons:
        if node!=null and node.is_visible_in_tree() and node.get_global_rect().has_point(pixel):return true
    return false

func open_tab(id:String)->void:
    current="" if current==id else id
    for key in TABS:
        tabs[key].set_pressed_no_signal(key==current)
        sections[key].visible=key==current
    panel.visible=current!=""
    header.text=current
    scroll.scroll_vertical=0
    layout()
    if transition:transition.kill()
    if panel.visible:
        panel.modulate.a=.65
        transition=hud.create_tween()
        transition.tween_property(panel,"modulate:a",1.,.13)
    refresh_actions()
    if panel.visible and game!=null and game.get("affordances")!=null:game.affordances.release()
    call_deferred("layout")

func set_minimal(value:bool)->void:
    minimal=value
    if value:open_tab("")
    rail.visible=not value
    center.visible=true
    if eye!=null:eye.visible=true
    brand.visible=not value
    status.visible=not value
    restore.visible=value
    game.save_preferences()
    layout()

func layout()->void:
    if not is_instance_valid(hud) or not hud.is_inside_tree():return
    var v:=hud.size
    if v.x<1. or v.y<1.:return
    var portrait:=v.y>v.x
    compact=game.mobile_layout()
    var area:=Rect2(Vector2.ZERO,v)
    if OS.get_name()=="Android":
        var safe:=DisplayServer.get_display_safe_area()
        var screen:=DisplayServer.screen_get_size()
        if safe.has_area() and screen.x>0 and screen.y>0:
            area=Rect2(Vector2(safe.position)/Vector2(screen)*v,Vector2(safe.size)/Vector2(screen)*v)
    var pad:=10. if compact else 18.
    var left:=area.position.x+pad
    var top:=area.position.y+pad
    var right:=area.end.x-pad
    var bottom:=area.end.y-pad
    nav.vertical=not compact
    for title in tabs:
        var tab:Button=tabs[title]
        tab.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP if compact else VERTICAL_ALIGNMENT_CENTER
        tab.alignment=HORIZONTAL_ALIGNMENT_CENTER if compact else HORIZONTAL_ALIGNMENT_LEFT
        tab.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER if compact else HORIZONTAL_ALIGNMENT_LEFT
        tab.add_theme_font_size_override("font_size",14)
    rail.reset_size()
    rail.size=Vector2(minf(right-left,640.) if compact else 143.,rail.get_combined_minimum_size().y)
    rail.position=Vector2((left+right-rail.size.x)*.5,bottom-rail.size.y) if compact else Vector2(left,top+57.)
    brand.position=Vector2(left,top)
    status.position=Vector2(left,top+30.)
    center.size=Vector2(44,44)
    center.custom_minimum_size=Vector2(44,44)
    center.position=Vector2(right-96,top)
    if eye!=null:
        eye.custom_minimum_size=Vector2(44,44)
        eye.size=Vector2(44,44)
        eye.position=Vector2(right-44,top)
    restore.position=Vector2(left,top)
    restore.size=Vector2(44,44)
    place_stick(left,bottom,portrait)
    place_height(left,bottom,portrait)
    var bounds:=Rect2()
    if compact and portrait:
        # No celular o painel era curto demais (42% / 380 px): o conteúdo
        # das abas rolava muito e o menu parecia apertado. Sobe para 55% /
        # 520 px para mostrar mais conteúdo sem rolar.
        var h:=minf(area.size.y*.55,520.)
        bounds=Rect2(left,rail.position.y-6.-h,right-left,h)
    elif compact:
        var h:=rail.position.y-top-8.
        bounds=Rect2(left,top,minf(302.,area.size.x*.43),h)
    else:
        var y:=rail.position.y
        bounds=Rect2(rail.position.x+rail.size.x+9.,y,clampf(area.size.x*.265,275.,340.),minf(520.,bottom-y))
    if panel.visible and sections.has(current):
        var required:float=sections[current].get_combined_minimum_size().y+panel.get_theme_stylebox("panel").get_minimum_size().y+header.get_parent().size.y+10.
        var height:=clampf(required,120.,bounds.size.y)
        if compact and portrait:bounds.position.y+=bounds.size.y-height
        bounds.size.y=height
    panel.position=bounds.position
    panel.size=bounds.size
    brand.visible=not minimal and not compact
    status.visible=not minimal and (current!="" or game.touching())
    game.framing.horizontal_share=0.
    game.framing.vertical_share=0.
    game.framing.scale_factor=1.
    if panel.visible and portrait:
        game.framing.vertical_share=-.5*(area.end.y-bounds.position.y)/v.y
        game.framing.scale_factor=1.72
    elif panel.visible:
        game.framing.horizontal_share=-.5*bounds.end.x/v.x
        if compact:
            game.framing.vertical_share=-.06
            game.framing.scale_factor=1.15
    game.update_camera()

func place_stick(left:float,bottom:float,portrait_layout:bool)->void:
    if stick==null:return
    var show:=compact and not panel.visible
    stick.visible=show
    if not show:return
    var side:=112.
    stick.size=Vector2(side,side)
    var y:=bottom-side
    if compact and portrait_layout:y=minf(y,rail.position.y-8.-side)
    stick.position=Vector2(left,maxf(y,0.))
    if Rect2(stick.position,stick.size).intersects(Rect2(rail.position,rail.size)):
        stick.position.y=maxf(rail.position.y-8.-side,0.)
    set_knob(Vector2.ZERO)

func add_height_button(caption:String,direction:float)->void:
    var node:=button(hud,caption,"",func():pass)
    node.custom_minimum_size=Vector2(44,44)
    node.focus_mode=Control.FOCUS_NONE
    node.button_down.connect(_height_down.bind(direction))
    node.button_up.connect(_height_up.bind(direction))
    height_buttons.append(node)

func _height_down(direction:float)->void:
    if game!=null:game.player.lift=direction

func _height_up(direction:float)->void:
    if game!=null and is_equal_approx(game.player.lift,direction):game.player.lift=0.

func place_height(left:float,bottom:float,portrait_layout:bool)->void:
    if height_buttons.size()<2:return
    var show:=not panel.visible
    var side:=112.
    var y:=bottom-side
    if compact and portrait_layout:y=minf(y,rail.position.y-8.-side)
    var anchor:=Vector2(left,maxf(y,0.))
    if stick!=null and stick.visible:anchor=stick.position
    elif Rect2(anchor,Vector2(side,side)).intersects(Rect2(rail.position,rail.size)):
        anchor.y=maxf(rail.position.y-8.-side,0.)
    var button:=44.
    var x:=anchor.x+side+8.
    if x+button>hud.size.x-8.:x=maxf(anchor.x-8.-button,0.)
    var top:=anchor.y+(side-button*2.-6.)*.5
    for index in height_buttons.size():
        var node:Button=height_buttons[index]
        node.visible=show
        node.size=Vector2(button,button)
        node.position=Vector2(x,maxf(top+index*(button+6.),0.))
    refresh_height()

func refresh_height()->void:
    if height_buttons.size()<2 or game==null:return
    var topped:bool=game.player.at_top()
    var bottomed:bool=game.player.at_bottom()
    height_buttons[0].disabled=topped
    height_buttons[1].disabled=bottomed
    height_buttons[0].modulate=Color(1,1,1,.28 if topped else .82)
    height_buttons[1].modulate=Color(1,1,1,.28 if bottomed else .82)
    if topped and game.player.lift>0.:game.player.lift=0.
    if bottomed and game.player.lift<0.:game.player.lift=0.

func set_knob(wish:Vector2)->void:
    if knob==null or stick==null:return
    var radius:=stick.size.x*.32
    var shown:=Vector2(wish.x,-wish.y)
    knob.position=stick.size*.5-knob.size*.5+shown.limit_length(1.)*radius

func refresh_actions()->void:
    if not game.ready_to_pose:return
    last_state=game.action_state()
    var active:=0
    for item in last_state.actions.values():
        if item.enabled:active+=1
    var caption:String=game.posture_status()
    if active>0:caption+=" · %d %s"%[active,"ação" if active==1 else "ações"]
    if game.interaction_mode.mode==1:
        caption+=" · "+(game.cloth.feedback if game.cloth.feedback!="" else "Tecido")
    status.text=caption
    if current=="Ações" and not actions.cards.is_empty():actions.refresh(last_state)
    if current=="Vestuário" and wardrobe.mode!=null:wardrobe.refresh()

func _build_affordances()->void:
    var square:=StyleBoxFlat.new()
    square.bg_color=Color(1,1,1,.10)
    square.set_corner_radius_all(6)
    for form_id in ["F1","F2","F3","F4","F5"]:
        var node:=button(hud,"",gameplay_glyph(form_id),_press_affordance.bind(form_id))
        node.focus_mode=Control.FOCUS_NONE
        node.custom_minimum_size=Vector2(44,44)
        node.add_theme_stylebox_override("normal",square)
        node.add_theme_stylebox_override("hover",square)
        node.add_theme_stylebox_override("pressed",square)
        node.add_theme_constant_override("icon_max_width",28)
        node.modulate=Color(1,1,1,.60)
        node.visible=false
        affordance_buttons[form_id]=node
    affordance_line=Line.new()
    affordance_line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    affordance_line.mouse_filter=Control.MOUSE_FILTER_IGNORE
    hud.add_child(affordance_line)
    hud.move_child(affordance_line,0)
    affordance_text=label(hud,"",13)
    affordance_text.modulate=Color(1,1,1,.92)
    affordance_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    affordance_text.custom_minimum_size=Vector2(380,0)
    affordance_text.size=Vector2(380,48)
    affordance_text.visible=false
    affordance_release=button(hud,"","close",_press_release)
    affordance_release.custom_minimum_size=Vector2(44,44)
    affordance_release.focus_mode=Control.FOCUS_NONE
    affordance_release.tooltip_text="Soltar"
    affordance_release.accessibility_name="Soltar a forma"
    affordance_release.visible=false

func gameplay_glyph(form_id:String)->String:
    return String(game.affordances.GLYPH.get(form_id,"hands_hip")) if game!=null and game.get("affordances")!=null else "hands_hip"

func _press_affordance(form_id:String)->void:
    if game!=null and game.get("affordances")!=null:game.affordances.select(form_id)

func _press_release()->void:
    if game!=null and game.get("affordances")!=null:game.affordances.release()

func _press_eye()->void:
    if game==null or game.get("affordances")==null:return
    game.affordances.visible=not game.affordances.visible
    sync_eye()
    game.save_preferences()

func sync_eye()->void:
    if eye==null or game==null or game.get("affordances")==null:return
    var open:bool=game.affordances.visible
    eye.icon=Icons.get_icon("eye_open" if open else "eye_closed")
    eye.tooltip_text="Esconder interações" if open else "Mostrar interações"

func place_affordances()->void:
    if affordance_line==null or game==null or game.get("affordances")==null:return
    var layer=game.affordances
    var show_icons:bool=layer.visible and not panel.visible
    for form_id in affordance_buttons:
        var node:Button=affordance_buttons[form_id]
        var on:bool=show_icons and layer.icons().has(form_id)
        node.visible=on
        if not on:continue
        if layer.active=="":
            node.modulate=Color(1,1,1,.60)
        elif form_id==layer.active:
            node.modulate=Color(1,1,1,.92)
        else:
            node.modulate=Color(1,1,1,.34)
        var point:Vector3=layer.anchor_of(form_id)
        var pixel:Vector2=game.camera.unproject_position(point) if game.camera!=null else Vector2.ZERO
        if form_id=="F1":pixel.x-=36.
        elif form_id=="F5":pixel.x+=36.
        elif form_id=="F2":pixel+=Vector2(-52.,-40.)
        elif form_id=="F4":pixel+=Vector2(48.,28.)
        node.size=Vector2(44,44)
        node.position=pixel-node.size*.5
    _separate_affordance_icons()
    var ends:Array=layer.line_world() if layer.visible and layer.active!="" else []
    var draw:bool=ends.size()==2 and game.camera!=null
    affordance_line.shown=draw
    affordance_text.visible=draw
    affordance_release.visible=draw
    if draw:
        var pa:Vector2=game.camera.unproject_position(ends[0])
        var pb:Vector2=game.camera.unproject_position(ends[1])
        affordance_line.a=pa
        affordance_line.b=pb
        affordance_line.queue_redraw()
        affordance_text.text=layer.instruction()
        var view:Vector2=game.camera.get_viewport().get_visible_rect().size
        var width:float=minf(380.,maxf(40.,view.x-20.))
        affordance_text.size=Vector2(width,64)
        affordance_text.position=Vector2(10.,clampf(minf(pa.y,pb.y)-56.,8.,maxf(8.,view.y-72.)))
        affordance_release.size=Vector2(44,44)
        affordance_release.position=pb-Vector2(22,22)
    else:
        affordance_line.queue_redraw()

func _separate_affordance_icons()->void:
    var ids:Array=[]
    var centers:Array=[]
    for form_id in ["F2","F1","F3","F5","F4"]:
        var node:Button=affordance_buttons[form_id]
        if not node.visible:continue
        ids.append(form_id)
        centers.append(node.position+node.size*.5)
    for _pass in 8:
        var moved:=false
        for i in ids.size():
            for j in range(i+1,ids.size()):
                var gap:Vector2=centers[j]-centers[i]
                var dist:float=gap.length()
                if dist>=48.:continue
                var dir:Vector2=gap/dist if dist>0.5 else Vector2(1. if j%2==0 else 0.,0. if j%2==0 else 1.)
                var push:float=(48.-dist)*.5+1.
                centers[i]-=dir*push
                centers[j]+=dir*push
                moved=true
        if not moved:break
    for i in ids.size():
        var node2:Button=affordance_buttons[ids[i]]
        node2.position=centers[i]-node2.size*.5

func update(dt:float)->void:
    place_affordances()
    refresh_height()
    clock+=dt
    if clock<.20 or minimal:return
    clock=0.
    if current=="Ações" or current=="Vestuário" or not status.text.begins_with(game.posture_status()):refresh_actions()
