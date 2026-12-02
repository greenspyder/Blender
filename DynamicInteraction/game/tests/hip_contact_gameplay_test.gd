extends SceneTree
var errors:=PackedStringArray()
var g
var probes:Array=[]
var dest:=""
var serial:=0

func _initialize()->void:call_deferred("run")

func touch(id:int,p:Vector2,down:bool)->void:
    var ev:=InputEventScreenTouch.new()
    ev.index=id
    ev.position=p
    ev.pressed=down
    root.push_input(ev,true)

func ticks(n:int)->void:
    for i in n:
        await physics_frame
        if dest!="" and i%4==0:
            await process_frame
            await RenderingServer.frame_post_draw
            root.get_texture().get_image().save_jpg(dest+"/%04d.jpg"%serial)
            serial+=1

func locate(side:int)->Vector2:
    var picker=g.interaction_mode.picker
    var q:Array=picker.prepare_query()
    var expected:=Vector3(-.084 if side==0 else .084,.925,-.133)
    for s in picker.surfaces:
        if s.node.name!="Corpo":continue
        var best:=0
        for i in s.vertices.size():
            if Vector3(s.vertices[i]).distance_squared_to(expected)<Vector3(s.vertices[best]).distance_squared_to(expected):best=i
        probes.append([s,best])
        var pixel:Vector2=g.camera.unproject_position(picker.vertex(s,best))
        for dx in [0,-4,4,-8,8]:
            var pt:=pixel+Vector2(dx,0)
            var hit:Dictionary=picker.cast(g.camera,pt,0.,q)
            if not hit.is_empty() and hit.surface.node in g.hip_contact.meshes:return pt
    return Vector2.INF

func displacement(side:int)->float:
    var p:Array=probes[side]
    var picker=g.interaction_mode.picker
    picker.update_surface(p[0])
    var moved:Vector3=picker.vertex(p[0],p[1])
    var active:Array=p[0].active.duplicate()
    p[0].active=active.filter(func(a):return not str(p[0].node.mesh.get_blend_shape_name(a[0])).begins_with("contact_"))
    var delta:=moved.distance_to(picker.vertex(p[0],p[1]))
    p[0].active=active
    return delta

func run()->void:
    var args:=OS.get_cmdline_user_args()
    if args.size():dest=args[0]
    root.size=Vector2i(512,640)
    g=load("res://gameplay/main.tscn").instantiate()
    g.profile=load("res://rig/buburosto.tres")
    g.character_catalog=g.character_catalog.duplicate()
    g.character_catalog.characters=g.character_catalog.characters.duplicate()
    g.character_catalog.characters.assign([g.profile])
    root.add_child(g)
    g.interface.set_minimal(true)
    g.set_interaction(0)
    await ticks(32)
    g.framing.yaw=180.
    g.framing.zoom=.90
    g.framing.target=g.core.bodies.pelvis.global_position
    g.framing.eye=g.framing.home_eye()
    g.framing.apply(g.camera)
    await ticks(12)
    var a:=locate(0)
    var b:=locate(1)
    if not a.is_finite() or not b.is_finite():print("Contato não localizado ",a,b);quit(1);return
    touch(2,a,true)
    await ticks(32)
    var unilateral:=displacement(0)
    if unilateral<.006 or displacement(1)>.001:errors.append("unilateral")
    touch(5,b,true)
    await ticks(32)
    if displacement(0)<.006 or displacement(1)<.006:errors.append("multitoque")
    touch(2,a,false)
    await ticks(80)
    if displacement(0)>.001 or displacement(1)<.006:errors.append("soltura independente")
    touch(5,b,false)
    await ticks(80)
    a=locate(0)
    touch(2,a,true)
    var drag:=InputEventScreenDrag.new()
    drag.index=2
    drag.position=a+Vector2(28,4)
    root.push_input(drag,true)
    touch(2,drag.position,false)
    await ticks(8)
    var impact:=displacement(0)
    if impact<.003:errors.append("impacto")
    await ticks(90)
    if displacement(0)>.001:errors.append("recuperação")
    print("Corpo · pressão unilateral %.2f mm · impacto %.2f mm · "%[unilateral*1000.,impact*1000.],errors)
    g.free()
    quit(int(not errors.is_empty()))
