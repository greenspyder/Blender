extends MeshInstance3D
## A superfície de autoria acompanha um reticulado tetraédrico no espaço da peça.
const Solver=preload("res://cloth/xpbd.gd")
const Picker=preload("res://direct/surface_picker.gd")
const Stream=preload("res://cloth/dynamic_surface.gd")
var solver:=Solver.new()
var panels:Array[Dictionary]=[]
var grip_ids:=PackedInt32Array()
var grip_weights:=PackedFloat32Array()
var grip_point:=Vector3.ZERO
var stream_enabled:=false
var grid:Dictionary={}
var tetra:Dictionary={}
var origin:=Vector3.ZERO
var spacing:=.1
var faults:=0
var last_fault:=""
var update_count:=0
var build_us:=0
var last_bounds:=AABB()
var sleeping_time:=0.
var clock:=0.
var seal:=PackedVector3Array()

func node_at(cell:Vector3i,points:PackedVector3Array)->int:
    if not grid.has(cell):
        grid[cell]=points.size()
        points.append(origin+Vector3(cell)*spacing)
    return grid[cell]

func bind(point:Vector3,points:PackedVector3Array)->Array:
    var coord:=(point-origin)/spacing
    var cell:=Vector3i(coord.floor())
    var f:=coord-Vector3(cell)
    var axes:=[0,1,2]
    axes.sort_custom(func(a,b):return f[a]>f[b])
    var mid:=cell
    mid[axes[0]]+=1
    var far:=mid
    far[axes[1]]+=1
    var ids:=Vector4i(node_at(cell,points),node_at(mid,points),node_at(far,points),node_at(cell+Vector3i.ONE,points))
    if not tetra.has(ids):tetra[ids]=Basis(points[ids.y]-points[ids.x],points[ids.z]-points[ids.x],points[ids.w]-points[ids.x]).inverse()
    return [ids,Vector4(1.-f[axes[0]],f[axes[0]]-f[axes[1]],f[axes[1]]-f[axes[2]],f[axes[2]])]

func build(worn,id:String,hit:Dictionary)->void:
    var start:=Time.get_ticks_usec()
    top_level=true
    global_transform=Transform3D.IDENTITY
    var bounds:=AABB()
    var points:=PackedVector3Array()
    var velocities:=PackedVector3Array()
    var material_profile:Resource
    var area:=0.
    for rec in worn.records:
        if rec.piece.id!=id:continue
        var s:Dictionary=rec.surface
        material_profile=worn.solver.particle_materials[rec.mapping[0]]
        worn.picker.update_surface(s)
        var vertices:=PackedVector3Array()
        for i in s.vertices.size():
            var pos:Vector3=worn.picker.vertex(s,i)
            bounds=AABB(pos,Vector3.ZERO) if panels.is_empty() and i==0 else bounds.expand(pos)
            vertices.append(pos)
        var arrays:Array=[]
        arrays.resize(Mesh.ARRAY_MAX)
        arrays[Mesh.ARRAY_VERTEX]=vertices.duplicate()
        arrays[Mesh.ARRAY_INDEX]=s.indices
        for channel in [Mesh.ARRAY_TEX_UV,Mesh.ARRAY_TEX_UV2,Mesh.ARRAY_COLOR]:arrays[channel]=rec.arrays[channel]
        panels.append({"vertices":vertices,"arrays":arrays,"material":rec.material,"source":rec})
    # Limite espacial proporcional à dimensão real da peça e à qualidade atual.
    spacing=maxf(bounds.size.length()/(6.5 if worn.economical else 8.),.055*worn.radius/.05)
    origin=bounds.position-Vector3.ONE*spacing*.43
    var sums:Dictionary={}
    var contact_samples:Dictionary={}
    for panel in panels:
        var rec:Dictionary=panel.source
        var s:Dictionary=rec.surface
        var binding:Array[Vector4i]=[]
        var weights:Array[Vector4]=[]
        var normals:=PackedVector3Array()
        normals.resize(panel.vertices.size())
        for i in panel.vertices.size():
            var link:=bind(panel.vertices[i],points)
            var ids:Vector4i=link[0]
            var w:Vector4=link[1]
            binding.append(ids)
            weights.append(w)
            if not solver.surface_weights.has(ids):solver.surface_weights[ids]=[]
            solver.surface_weights[ids].append(w)
            for k in 4:
                var distance:float=points[ids[k]].distance_squared_to(panel.vertices[i])
                if not contact_samples.has(ids[k]) or distance<contact_samples[ids[k]][0]:
                    contact_samples[ids[k]]=[distance,ids,w]
                var motion:Vector4=sums.get(ids[k],Vector4.ZERO)
                var v:Vector3=worn.solver.velocity[rec.mapping[i]]
                sums[ids[k]]=motion+Vector4(v.x,v.y,v.z,1.)*w[k]
        for f in range(0,s.indices.size(),3):
            var a:int=s.indices[f]
            var b:int=s.indices[f+1]
            var c:int=s.indices[f+2]
            var n:Vector3=(panel.vertices[c]-panel.vertices[a]).cross(panel.vertices[b]-panel.vertices[a])
            area+=n.length()*.5
            normals[a]+=n
            normals[b]+=n
            normals[c]+=n
        for i in normals.size():normals[i]=normals[i].normalized()
        panel.binding=binding
        panel.weights=weights
        panel.normals=normals
        panel.arrays[Mesh.ARRAY_NORMAL]=normals.duplicate()
        if is_same(s,hit.surface):
            var grip:=bind_hit(panel,hit.face,hit.bary)
            grip_ids=grip.ids
            grip_weights=grip.weights
        panel.erase("source")
    solver.build(points,PackedInt32Array())
    solver.self_distance=spacing*.30
    solver.sample_margin=spacing*1.74
    for i in points.size():
        solver.sample_ids.append(contact_samples[i][1])
        solver.sample_weights.append(contact_samples[i][2])
    solver.contact_normals.resize(points.size())
    for ids:Vector4i in tetra:
        var a0:=points[ids.x]
        solver.volume_cells.append(ids)
        solver.rest_volumes.append((points[ids.y]-a0).dot((points[ids.z]-a0).cross(points[ids.w]-a0)))
        for a in 4:
            for b in range(a+1,4):
                var diagonal:=points[ids[a]].distance_squared_to(points[ids[b]])>1.1*spacing*spacing
                solver.join(ids[a],ids[b],diagonal)
    # Liga também vizinhos de células ocupadas por superfícies distintas da mesma costura.
    for cell:Vector3i in grid:
        for step in [Vector3i.RIGHT,Vector3i.UP,Vector3i.BACK]:
            if grid.has(cell+step):solver.join(grid[cell],grid[cell+step],false)
    solver.lengths.resize(solver.edges.size())
    solver.areas.fill(maxf(.001,area)/points.size())
    for i in points.size():
        var motion:Vector4=sums.get(i,Vector4.ZERO)
        solver.velocity[i]=Vector3(motion.x,motion.y,motion.z)/maxf(.001,motion.w)
    var fabric:Resource=material_profile.duplicate()
    fabric.grab_force=minf(30.,fabric.grab_force*3.)
    solver.iterations=4
    solver.set_material(fabric)
    seal=points.duplicate()
    grip_point=solver.grip_position(grip_ids,grip_weights)
    solver.begin_weighted_hold(grip_ids,grip_weights,grip_point)
    mesh=ArrayMesh.new()
    stream_enabled=DisplayServer.get_name()!="headless"
    for panel in panels:
        var index:=mesh.get_surface_count()
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,panel.arrays,[],{},Mesh.ARRAY_FLAG_USE_DYNAMIC_UPDATE)
        mesh.surface_set_material(index,panel.material)
        var stream:=Stream.new()
        if stream_enabled:stream_enabled=stream.configure(mesh,index,panel.vertices.size())
        panel.stream=stream
    last_bounds=bounds
    custom_aabb=bounds.grow(spacing)
    build_us=Time.get_ticks_usec()-start

func bind_hit(panel:Dictionary,face:int,bary:Vector3)->Dictionary:
    var values:Dictionary={}
    for k in 3:
        var vert:int=panel.arrays[Mesh.ARRAY_INDEX][face+k]
        var ids:Vector4i=panel.binding[vert]
        var w:Vector4=panel.weights[vert]
        for j in 4:values[ids[j]]=float(values.get(ids[j],0.))+w[j]*bary[k]
    return {"ids":PackedInt32Array(values.keys()),"weights":PackedFloat32Array(values.values())}

func pick(camera:Camera3D,pixel:Vector2)->Dictionary:
    var ray:=camera.project_ray_normal(pixel)
    var eye:=camera.project_ray_origin(pixel)
    if not last_bounds.grow(.02).intersects_ray(eye,ray) is Vector3:return {}
    var best:=INF
    var hit:Dictionary={}
    for panel in panels:
        var indices:PackedInt32Array=panel.arrays[Mesh.ARRAY_INDEX]
        var drawn:PackedVector3Array=panel.arrays[Mesh.ARRAY_VERTEX]
        for f in range(0,indices.size(),3):
            var crossing:=Picker.intersection(eye,ray,drawn[indices[f]],drawn[indices[f+1]],drawn[indices[f+2]])
            if crossing.x<=0. or crossing.x>=best:continue
            best=crossing.x
            hit=bind_hit(panel,f,Vector3(1.-crossing.y-crossing.z,crossing.y,crossing.z))
            hit.merge({"point":eye+ray*best,"distance":best})
    return hit

func step(dt:float,colliders:Array)->void:
    if solver.sleeping:return
    # O solver solto avança a 60 Hz. O ragdoll conserva seu relógio a 120 Hz.
    clock+=dt
    if clock+.000001<1./60.:return
    var h:=minf(clock,1./60.)
    clock-=h
    var before_faults:=solver.fault_count
    solver.step(h,colliders)
    if solver.fault_count!=before_faults:
        faults+=solver.fault_count-before_faults
        last_fault=solver.last_fault
    for i in solver.position.size():
        if not solver.position[i].is_finite() or not solver.velocity[i].is_finite() or solver.velocity[i].length()>35.:
            faults+=1
            last_fault="Estado inválido na partícula "+str(i)
            solver.position=seal.duplicate()
            solver.velocity.fill(Vector3.ZERO)
            solver.release()
            solver.sleeping=true
            push_warning("Tecido solto interrompido: "+last_fault)
            return
    seal=solver.position.duplicate()

func render()->void:
    var affine:Dictionary={}
    var normals:Dictionary={}
    for ids:Vector4i in tetra:
        var r:=solver.rest
        var p:=solver.position
        var frame:=Basis(p[ids.y]-p[ids.x],p[ids.z]-p[ids.x],p[ids.w]-p[ids.x])*Basis(tetra[ids])
        affine[ids]=Transform3D(frame,p[ids.x]-frame*r[ids.x])
        normals[ids]=frame.inverse().transposed() if absf(frame.determinant())>.001 else Basis.IDENTITY
    var fallback:ArrayMesh
    for panel in panels:
        var draw:PackedVector3Array=panel.arrays[Mesh.ARRAY_VERTEX]
        var ns:PackedVector3Array=panel.arrays[Mesh.ARRAY_NORMAL]
        for i in draw.size():
            var ids:Vector4i=panel.binding[i]
            draw[i]=affine[ids]*Vector3(panel.vertices[i])
            ns[i]=(Basis(normals[ids])*Vector3(panel.normals[i])).normalized()
        panel.arrays[Mesh.ARRAY_VERTEX]=draw
        panel.arrays[Mesh.ARRAY_NORMAL]=ns
        if stream_enabled:panel.stream.upload(draw,ns)
        elif DisplayServer.get_name()!="headless":
            if not fallback:fallback=ArrayMesh.new()
            fallback.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,panel.arrays)
            fallback.surface_set_material(fallback.get_surface_count()-1,panel.material)
    if fallback:mesh=fallback
    last_bounds=AABB(solver.position[0],Vector3.ZERO)
    for p in solver.position:last_bounds=last_bounds.expand(p)
    custom_aabb=last_bounds.grow(spacing)
    update_count+=1
