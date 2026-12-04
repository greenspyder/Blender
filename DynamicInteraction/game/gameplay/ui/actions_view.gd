extends RefCounted
var ui
var game
var poses:Array[Button]=[]
var positions:Array[Button]=[]
var pose_grid:=GridContainer.new()
var pos_grid:=VBoxContainer.new()
var pose_button:Button
var look_button:Button
var base_button:Button
var edit:=VBoxContainer.new()
var role:="head"
var joint_menu:=OptionButton.new()
var axes:Array=[]
var cards:Dictionary={}
var expanded:=""
var state:Dictionary={}

func build(owner,parent:Control)->void:
    ui=owner
    game=owner.game
    pose_button=ui.button(parent,"Posição","Livre",func():pos_grid.visible=not pos_grid.visible;ui.call_deferred("layout"))
    pose_button.alignment=HORIZONTAL_ALIGNMENT_LEFT
    look_button=ui.button(parent,"Soltar olhar","",func():
        game.toggle_observation()
        refresh(game.action_state()))
    look_button.alignment=HORIZONTAL_ALIGNMENT_LEFT
    parent.add_child(pos_grid)
    pos_grid.hide()
    for key in game.positions.list():
        var title:String=game.positions.name_of(key)
        var b:Button=ui.button(pos_grid,title,title,select_position.bind(key))
        b.toggle_mode=true
        b.alignment=HORIZONTAL_ALIGNMENT_LEFT
        b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
        if game.positions.is_deprecated(key):
            b.text=title+" (depreciada)"
            b.tooltip_text="Posição depreciada — indisponível."
            b.disabled=true
        positions.append(b)
    base_button=ui.button(parent,"Base do corpo","",func():pose_grid.visible=not pose_grid.visible;ui.call_deferred("layout"))
    base_button.alignment=HORIZONTAL_ALIGNMENT_LEFT
    parent.add_child(pose_grid)
    pose_grid.columns=2
    pose_grid.hide()
    for i in game.Library.BASES.size():
        var title:String=game.Library.BASES[i]
        var b:Button=ui.button(pose_grid,title,title,choose_pose.bind(i))
        b.toggle_mode=true
        b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
        poses.append(b)
    parent.add_child(edit)
    edit.hide()
    ui.button(edit,"Capturar postura atual","Personalizada",func():game.capture_custom_pose(true);sync_pose())
    edit.add_child(joint_menu)
    joint_menu.custom_minimum_size.y=44
    for key in game.Pose.ROLES:joint_menu.add_item(game.Pose.ROLES[key])
    joint_menu.select(game.Pose.ROLES.keys().find(role))
    joint_menu.item_selected.connect(func(i):role=game.Pose.ROLES.keys()[i];sync_pose())
    for axis in 3:
        var control:Dictionary=ui.slider(edit,["Inclinar","Girar","Dobrar de lado"][axis],-180,180,1.,func(v):game.edit_joint(role,axis,v))
        axes.append(control)
    ui.label(parent,"Movimentos",16)
    state=game.action_state()
    for key in state.actions:make_card(parent,key,state.actions[key])
    refresh(state)

func select_position(key:String)->void:
    if game!=null:game.select_position(key)
    pos_grid.hide()
    ui.call_deferred("layout")
    sync_pose()

func choose_pose(index:int)->void:
    game.select_base(index)
    pose_grid.hide()
    ui.call_deferred("layout")
    sync_pose()

func sync_pose()->void:
    if game.pose_draft.is_empty():return
    var bounds:Array=game.pose_reference.limits(role)
    for axis in 3:
        var field:Dictionary=axes[axis]
        field.row.visible=bounds[1][axis]>bounds[0][axis]
        field.slider.set_block_signals(true)
        field.slider.min_value=bounds[0][axis]
        field.slider.max_value=bounds[1][axis]
        field.slider.set_value_no_signal(game.pose_draft.angles[role][axis])
        field.slider.set_block_signals(false)
        field.value.text="%d°"%roundi(field.slider.value)

func command(key:String,enabled:bool,params:Dictionary={})->void:
    game.request_action(key,enabled,params)
    refresh(game.action_state())

func make_card(parent:Control,key:String,entry:Dictionary)->void:
    var row:=HBoxContainer.new()
    parent.add_child(row)
    var toggle:Button=ui.button(row,entry.name,"",func():command(key,not state.actions[key].enabled))
    toggle.add_theme_constant_override("icon_max_width",18)
    toggle.alignment=HORIZONTAL_ALIGNMENT_LEFT
    toggle.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    toggle.toggle_mode=true
    var more:Button=ui.button(row,"","more",func():
        expanded="" if expanded==key else key
        ui.call_deferred("layout")
        refresh(game.action_state()))
    more.theme_type_variation="ToolIcon"
    more.accessibility_name="Parâmetros · "+entry.name
    more.custom_minimum_size.x=44
    var reason:Label=ui.label(parent,"",13)
    reason.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    reason.modulate=Color("#f4c6d7")
    var details:=VBoxContainer.new()
    parent.add_child(details)
    var fields:Dictionary={}
    for field in ["speed","intensity","amplitude"]:
        var bounds:Vector2=state.parameters[field]
        var title:String={"speed":"Ritmo","intensity":"Intensidade","amplitude":"Amplitude"}[field]
        fields[field]=ui.slider(details,title,bounds.x,bounds.y,.05,func(v):command(key,state.actions[key].enabled,{field:v}))
    var switches:=HBoxContainer.new()
    details.add_child(switches)
    for field in ["paused","repeat"]:
        var b:Button=ui.button(switches,"Pausar" if field=="paused" else "Repetir","",func():command(key,state.actions[key].enabled,{field:not state.actions[key][field]}))
        b.toggle_mode=true
        b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
        fields[field]=b
    cards[key]={"toggle":toggle,"details":details,"fields":fields,"more":more,"reason":reason}

func refresh(snapshot:Dictionary)->void:
    state=snapshot
    var base:int=state.base
    var name_:String=game.Library.BASES[base]
    var current:String=game.positions.id
    var keys:Array=game.positions.list()
    pose_button.text="Posição desejada  ·  "+game.positions.name_of(current)
    pose_button.icon=ui.Icons.get_icon(game.positions.name_of(current))
    look_button.text="Voltar ao quadro" if game.observation.detached else "Soltar olhar"
    look_button.tooltip_text="A ação continua. Isto só solta ou devolve a câmera."
    for i in positions.size():positions[i].set_pressed_no_signal(keys[i]==current)
    base_button.text="Base do corpo  ·  "+name_
    base_button.icon=ui.Icons.get_icon(name_)
    for i in poses.size():poses[i].set_pressed_no_signal(i==base)
    if base==5 and not edit.visible:sync_pose()
    edit.visible=base==5
    for key in cards:
        var item:Dictionary=state.actions[key]
        var card:Dictionary=cards[key]
        card.toggle.set_pressed_no_signal(item.enabled)
        card.toggle.icon=ui.Icons.get_icon("on") if item.enabled else ui.Icons.get_icon("play")
        card.toggle.disabled=not item.available and not item.enabled
        card.toggle.tooltip_text=item.reason
        card.details.visible=key==expanded
        card.reason.visible=not item.available
        card.reason.text=item.reason
        if not card.details.visible:continue
        for field in ["speed","intensity","amplitude"]:
            var group:Dictionary=card.fields[field]
            group.slider.set_value_no_signal(item[field])
            group.value.text=("%.2f×"%item[field]) if field=="speed" else ("%d%%"%roundi(100*item[field]))
        for field in ["paused","repeat"]:card.fields[field].set_pressed_no_signal(item[field])
