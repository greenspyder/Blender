extends SceneTree
var failures:=PackedStringArray()
var g
func _initialize()->void:call_deferred("run")
func check(ok:bool,label_:String)->void:
    if not ok:failures.append(label_)
func touch(id:int,at:Vector2,pressed:bool,canceled:=false)->void:
    var event:=InputEventScreenTouch.new()
    event.index=id;event.position=at;event.pressed=pressed;event.canceled=canceled
    root.push_input(event,true)
func motion(id:int,at:Vector2)->void:
    var event:=InputEventScreenDrag.new()
    event.index=id;event.position=at
    root.push_input(event,true)
func mouse(at:Vector2,key:MouseButton,pressed:bool)->void:
    var e:=InputEventMouseButton.new()
    e.position=at;e.button_index=key;e.pressed=pressed
    root.push_input(e,true)
func run()->void:
    g=load("res://gameplay/main.tscn").instantiate()
    root.add_child(g)
    for i in 180:await physics_frame
    var center:Vector2=g.camera.unproject_position(g.core.bodies.chest.global_position)
    var empty:=Vector2(g.interface.hud.size.x-75.,77.)
    var yaw:float=g.framing.yaw
    touch(3,center,true)
    check(g.drag_id==3 and not g.drag_role.is_empty(),"toque na silhueta prende segmento")
    motion(3,empty)
    check(g.drag_id==3 and g.framing.yaw==yaw,"arraste corporal mantém intenção fora da silhueta")
    touch(3,empty,false,true)
    check(g.drag_id==-2 and g.grab_force==Vector3.ZERO,"cancelamento libera vínculo")
    touch(6,empty,true)
    motion(6,center)
    check(g.drag_id==-2 and g.framing.yaw!=yaw,"órbita continua sobre a personagem")
    var old_zoom:float=g.framing.zoom
    var other:=center+Vector2(60,40)
    touch(7,other,true)
    motion(7,center+(other-center)*1.6)
    # S25 round 3: o zoom do usuario foi removido — pinca e roda nao
    # mudam mais o zoom (a distancia/FOV e fixa por pose). Ajuste a
    # decisao do dono, nao afrouxamento.
    check(g.framing.zoom==old_zoom,"pinça não muda mais o zoom")
    touch(6,center,false);touch(7,other,false)
    check(g.camera_gestures.is_empty(),"fim do multitouch")
    g.recenter()
    mouse(center,MOUSE_BUTTON_RIGHT,true)
    check(g.camera_gestures.has(-4) and g.drag_id==-2,"botão direito sobre corpo abre câmera")
    mouse(center,MOUSE_BUTTON_RIGHT,false)
    old_zoom=g.framing.zoom
    mouse(empty,MOUSE_BUTTON_WHEEL_DOWN,true)
    check(g.framing.zoom==old_zoom,"roda não muda mais o zoom")
    g.interface.open_tab("Ações")
    for i in 4:await process_frame
    var panel:Vector2=g.interface.panel.get_global_rect().position+Vector2(10,10)
    yaw=g.framing.yaw
    touch(4,panel,true)
    check(g.camera_gestures.is_empty() and g.drag_id==-2,"painel bloqueia no início")
    motion(4,empty);touch(4,empty,false)
    check(is_equal_approx(g.framing.yaw,yaw),"arraste iniciado no painel não orbita")
    check(g.camera_gestures.is_empty() and g.drag_id==-2,"painel protege a cena")
    g.interface.open_tab("")
    mouse(g.camera.unproject_position(g.core.bodies.chest.global_position),MOUSE_BUTTON_LEFT,true)
    check(g.drag_id==-1,"mouse esquerdo seleciona corpo")
    g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
    check(g.drag_id==-2 and g.camera_gestures.is_empty(),"perda de foco")
    g.free()
    print("Entrada contextual · ",failures)
    quit(0 if failures.is_empty() else 1)
