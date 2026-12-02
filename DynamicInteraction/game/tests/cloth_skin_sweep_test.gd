extends "res://tests/garment_removal_test.gd"
## Mede a malha desenhada contra a pele skinned com duas sondas independentes do collider.
var game
var skin:=TriangleMesh.new()
var audit:=[]
var sampled:=0
var deep:=0
var max_depth:=0.
var triangle_bins:Dictionary={}
var mesh_faces:=PackedVector3Array()
const BIN_SIZE:=.085
var rest_p99:=0.
var failures:=PackedStringArray()
var max_edge:=0.
var deep_frames:=0
var sampled_frames:=0
var trajectory:={}
var crossings:=0
var detailed := false
var lattice_inside := 0
var lattice_samples := 0
var strain_sum := 0.
var strain_edges := 0
var longest_run := 0
var consecutive := 0
var phases := {}
var max_step := 0.
var last_positions := PackedVector3Array()


func bake_skin()->void:
    var picker=game.interaction_mode.picker
    var triangles:=PackedVector3Array()
    for s in picker.surfaces:
        if s.node.name!=game.profile.mesh_roles.skin:continue
        picker.update_surface(s)
        var points:=PackedVector3Array()
        for i in s.vertices.size():points.append(picker.vertex(s,i))
        for i in s.indices:triangles.append(points[i])
    skin.create_from_faces(triangles)
    mesh_faces=triangles
    triangle_bins.clear()
    for f in range(0,triangles.size(),3):
        var a:=triangles[f]
        var b:=triangles[f+1]
        var c:=triangles[f+2]
        var low:=Vector3i((a.min(b).min(c)/BIN_SIZE).floor())
        var high:=Vector3i((a.max(b).max(c)/BIN_SIZE).floor())
        for x in range(low.x,high.x+1):
            for y in range(low.y,high.y+1):
                for z in range(low.z,high.z+1):
                    var cell:=Vector3i(x,y,z)
                    if not triangle_bins.has(cell):triangle_bins[cell]=[]
                    triangle_bins[cell].append(f)

func triangle_distance_sq(p:Vector3,a:Vector3,b:Vector3,c:Vector3)->float:
    var n:=(b-a).cross(c-a)
    if n.length_squared()>1e-18:
        if (b-a).cross(p-a).dot(n)>=0. and (c-b).cross(p-b).dot(n)>=0. and (a-c).cross(p-c).dot(n)>=0.:
            return pow((p-a).dot(n),2.)/n.length_squared()
    var ab:=Geometry3D.get_closest_point_to_segment(p,a,b)
    var bc:=Geometry3D.get_closest_point_to_segment(p,b,c)
    var ca:=Geometry3D.get_closest_point_to_segment(p,c,a)
    return minf(p.distance_squared_to(ab),minf(p.distance_squared_to(bc),p.distance_squared_to(ca)))

func nearest_surface(p:Vector3,upper_bound:float)->float:
    var d2:=upper_bound*upper_bound
    var low:=Vector3i(((p-Vector3.ONE*upper_bound)/BIN_SIZE).floor())
    var high:=Vector3i(((p+Vector3.ONE*upper_bound)/BIN_SIZE).floor())
    for x in range(low.x,high.x+1):
        for y in range(low.y,high.y+1):
            for z in range(low.z,high.z+1):
                var cell:=Vector3i(x,y,z)
                if not triangle_bins.has(cell):continue
                for f:int in triangle_bins[cell]:
                    d2=minf(d2,triangle_distance_sq(p,mesh_faces[f],mesh_faces[f+1],mesh_faces[f+2]))
    return sqrt(d2)


func depth(p:Vector3)->float:
    var smallest:=INF
    for axis:Vector3 in [Vector3(.031,.017,1.).normalized(),Vector3(1.,.024,.019).normalized()]:
        var n:=0
        var x:=p
        var endpoint:Vector3=p+axis*game.core.leg*3.
        for attempt in 14:
            var hit:=skin.intersect_segment(x,endpoint)
            if hit.is_empty():break
            n+=1
            if n==1:smallest=minf(smallest,p.distance_to(hit.position))
            x=hit.position+axis*.00012
        if n%2==0:return 0.
        var back:=skin.intersect_segment(p,p-axis*game.core.leg*3.)
        if back.is_empty():return 0.
        smallest=minf(smallest,p.distance_to(back.position))
    return nearest_surface(p,smallest)

func measure(item,tick:int)->void:
    item.render()
    bake_skin()
    sampled_frames+=1
    var before:=deep
    var panel_id:=0
    var ratios:=PackedFloat32Array()
    if detailed:
        for point in item.solver.position:
            lattice_samples += 1
            lattice_inside += int(depth(point) > .005)
    for panel in item.panels:
        var pts:PackedVector3Array=panel.arrays[Mesh.ARRAY_VERTEX]
        var ids:PackedInt32Array=panel.arrays[Mesh.ARRAY_INDEX]
        for i in range(0,pts.size(),maxi(1,pts.size()/120)):
            var d:=depth(pts[i])
            sampled+=1
            max_depth=maxf(max_depth,d)
            var key:=Vector2i(panel_id,i)
            var inside:=d>.005
            if inside:
                deep+=1
                if trajectory.has(key) and not trajectory[key]:crossings+=1
            trajectory[key]=inside
        for i in range(0,ids.size(),3):
            for side in 3:
                var a:=ids[i+side]
                var b:=ids[i+(side+1)%3]
                var rest:float=panel.vertices[a].distance_to(panel.vertices[b])
                if rest>.001:
                    var ratio:=pts[a].distance_to(pts[b])/rest
                    if detailed:
                        strain_sum += absf(ratio - 1.)
                        strain_edges += 1
                    ratios.append(ratio)
                    max_edge=maxf(max_edge,ratio)
        panel_id+=1
    ratios.sort()
    if not ratios.is_empty():rest_p99=maxf(rest_p99,ratios[floori(ratios.size()*.99)])
    if before<deep:deep_frames+=1
    if detailed:
        consecutive = consecutive + 1 if deep > before else 0
        longest_run = maxi(longest_run, consecutive)
        var phase := "arraste" if tick < 120 else ("sustentado" if tick < 172 else "liberado")
        var counts: Vector2i = phases.get(phase, Vector2i.ZERO)
        phases[phase] = counts + Vector2i(int(deep > before), 1)
    audit.append([tick,deep-before,max_depth])
var observer: SubViewport
var diagnostic_camera: Camera3D

func save_capture(directory: String, model: String, scenario: String, tick: int) -> void:
    if observer == null:
        observer = SubViewport.new()
        observer.size = Vector2i(540, 720)
        observer.world_3d = root.world_3d
        root.add_child(observer)
        diagnostic_camera = Camera3D.new()
        observer.add_child(diagnostic_camera)
        diagnostic_camera.fov = 46.
    var pelvis: Vector3 = game.core.bodies.pelvis.global_position
    var chest: Vector3 = game.core.bodies.chest.global_position
    var focus := pelvis.lerp(chest, .35)
    var forward: Vector3 = game.sk.global_basis.z
    forward.y = 0.
    forward = forward.normalized()
    var side := Vector3.UP.cross(forward)
    diagnostic_camera.global_position = focus + forward * 1.55 + side * 1.15 + Vector3.UP * .55
    diagnostic_camera.look_at(focus)
    observer.render_target_update_mode = SubViewport.UPDATE_ONCE
    await RenderingServer.frame_post_draw
    var name_ := "%s-%s-%03d.png" % [model, scenario, tick]
    if observer.get_texture().get_image().save_png(directory.path_join(name_)) != OK:
        failures.append("Falha na captura " + name_)

func run()->void:
    var capture := OS.get_environment("ROSE_CLOTH_CAPTURE")
    var args:=OS.get_cmdline_user_args()
    detailed = "integration" in args
    var model:=args[0] if args.size() else "rose"
    var pierced_total := 0
    var sampled_total := 0
    var reference_13515 := {"rose": 440. / 59724., "buburosto": 386. / 11623.}
    var profile=load("res://rig/"+("rose_131" if model=="rose" else "buburosto")+".tres")
    root.size=Vector2i(480,800)
    game=load("res://gameplay/main.tscn").instantiate()
    game.profile=profile
    game.character_catalog=game.character_catalog.duplicate(true)
    game.character_catalog.characters.assign([profile])
    root.add_child(game)
    current_scene=game
    game.interface.set_minimal(true)
    game.cloth.set_quality(0)
    game.set_interaction(1)
    game.framing.yaw=0.
    game.framing.apply(game.camera)
    for config in [["lento",0,"blusa"],["rápido",2,"short" if model=="rose" else "calca"],["queda",0,"blusa"]]:
        game.select_base(config[1])
        game.cloth.select_catalog_outfit(game.cloth.outfit_id)
        var id:String=config[2]
        for i in 160:await physics_frame
        if detailed and not capture.is_empty():
            await save_capture(capture, model, config[0] + "-repouso", 0)
        lattice_inside=0
        lattice_samples=0
        strain_sum=0.
        strain_edges=0
        longest_run=0
        consecutive=0
        phases.clear()
        max_step=0.
        last_positions.clear()
        var p:=locate(game,id)
        if not p.is_finite():print("SEM PEGA ",config);quit(1);return
        rest_p99=0.;sampled=0;deep=0;max_depth=0.;max_edge=0.;crossings=0;sampled_frames=0;deep_frames=0;trajectory.clear();audit.clear()
        var cost:=0.
        var mesh:=0.
        var n:=0
        var item
        for i in 260:
            if i<172:
                var drag:=InputEventScreenDrag.new()
                drag.index=3
                var travel:=Vector2(110.,12.)*smoothstep(0.,1.,i/(48. if config[0]=="lento" else 4.))
                travel.x-=210.*smoothstep(.0,1.,(i-50)/(68. if config[0]=="lento" else 5.))
                drag.position=p+travel
                root.push_input(drag,true)
            if detailed and i in [132,140]:
                var second := InputEventScreenTouch.new()
                second.index = 4
                second.position = Vector2(6,6)
                second.pressed = i == 132
                root.push_input(second,true)
                if game.gesture_id != 3 or game.cloth.loose_hold == null:
                    failures.append("A pega primária se perdeu durante o segundo toque")
            if i==172:touch(p,false)
            if i==48:
                if config[0]=="queda":
                    var omega:=Vector3.RIGHT*4.
                    for body in game.core.bodies.values():
                        body.apply_central_impulse((Vector3.UP*1.5+omega.cross(body.global_position-game.core.com))*body.mass)
                        var inv:Basis=body.get_inverse_inertia_tensor()
                        if absf(inv.determinant())>.000001:body.apply_torque_impulse(inv.inverse()*omega)
                else:game.request_action("arms",true)
            await physics_frame
            item=game.cloth.dropped.get(id)
            if item:
                cost+=game.cloth.physics_us;mesh+=game.cloth.render_us;n+=1
                if detailed:
                    var nodes: PackedVector3Array = item.solver.position
                    if last_positions.size() == nodes.size():
                        for k in nodes.size():max_step=maxf(max_step,nodes[k].distance_to(last_positions[k]))
                    last_positions=nodes.duplicate()
                if i%8==0:measure(item,i)
                if not capture.is_empty() and (i in [32, 72] or (detailed and i in [48, 56, 64, 144, 184, 248])):
                    await save_capture(capture, model, config[0], i)
        if not item:quit(1);return
        print("MED ",JSON.stringify({"perfil":model,"caso":config[0],"amostras":sampled,"dentro_5mm":deep,"entradas":crossings,"max_mm":max_depth*1000.,"quadros_dentro":deep_frames,"quadros":sampled_frames,"arestas_max":max_edge,"arestas_p99":rest_p99,"fisica_us":cost/maxi(n,1),"mesh_us":mesh/maxi(n,1),"particulas":item.solver.position.size(),"estado":game.posture_status()}))
        if detailed:
            print("CONTACT ", JSON.stringify({"case":config[0],"lattice_deep":lattice_inside,"lattice_samples":lattice_samples,"mean_absolute_strain":strain_sum/maxi(1,strain_edges),"longest_sample_run":longest_run,"phase_frames":phases,"max_step_mm":1000.*max_step,"faults":item.solver.fault_count}))
            if "contact-gate" in args and config[0]=="rápido":
                # The old solver left the trousers inside the skin throughout
                # the hold and release. Require a clear sampled frame in each.
                for phase in ["sustentado","liberado"]:
                    var frames:Vector2i=phases[phase]
                    if frames.x==frames.y:failures.append("Penetração persistente: "+phase)
        pierced_total += deep
        sampled_total += sampled
        if sampled_frames<25 or not is_finite(max_edge) or item.solver.fault_count>0:
            failures.append("Cobertura ou integridade: "+config[0])
        # A base registrada pode ser executada em modo observacional com -- perfil base.
        if not "base" in args:
            var reference:Dictionary={
                "rose":{"lento":[1669./12214.,134.45],"rápido":[775./35296.,115.27],"queda":[803./12608.,132.80]},
                "buburosto":{"lento":[716./3751.,74.83],"rápido":[149./3872.,70.00],"queda":[133./3872.,55.92]}
            }
            var target:Array=reference[model][config[0]]
            if float(deep)/maxi(sampled,1)>float(target[0])+.002 or max_depth*1000.>float(target[1])+1.:
                failures.append("Regressão frente à 1.3.5.1: "+config[0])
        if detailed and not capture.is_empty():
            game.cloth.select_catalog_outfit(game.cloth.outfit_id)
            for frame in 12:await physics_frame
            await save_capture(capture, model, config[0]+"-restaurada", 260)
        game.request_action("arms",false)
    if not "base" in args and float(pierced_total) / maxi(1, sampled_total) >= float(reference_13515[model]) * .90:
        failures.append("Frequência total de interseções frente à 1.3.5.1.5: " + model)
    print("Falhas de execução: ",failures)
    game.free();quit(int(not failures.is_empty()))
