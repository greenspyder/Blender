extends MeshInstance3D
## A superfície de autoria acompanha um reticulado tetraédrico no espaço da peça.
const Garment=preload("res://cloth/garment_profile.gd")
const Solver=preload("res://cloth/xpbd.gd")
const Picker=preload("res://direct/surface_picker.gd")
const Stream=preload("res://cloth/dynamic_surface.gd")
var solver:=Solver.new()
var panels:Array[Dictionary]=[]
var grip_ids:=PackedInt32Array()
var grip_weights:=PackedFloat32Array()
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

func grid_key(cell:Vector3i,region:int)->Vector4i:
    return Vector4i(cell.x,cell.y,cell.z,region)

func node_at(cell:Vector3i,points:PackedVector3Array,region:int)->int:
    var key:=grid_key(cell,region)
    if not grid.has(key):
        grid[key]=points.size()
        points.append(origin+Vector3(cell)*spacing)
    return grid[key]

func bind(point:Vector3,points:PackedVector3Array,region:int)->Array:
    var coord:=(point-origin)/spacing
    var cell:=Vector3i(coord.floor())
    var f:=coord-Vector3(cell)
    var first:=0
    var second:=1
    var third:=2
    if f[first]<f[second]:
        first=1
        second=0
    if f[second]<f[third]:
        third=second
        second=2
    if f[first]<f[second]:
        var swap:=first
        first=second
        second=swap
    var mid:=cell
    mid[first]+=1
    var far:=mid
    far[second]+=1
    var ids:=Vector4i(node_at(cell,points,region),node_at(mid,points,region),node_at(far,points,region),node_at(cell+Vector3i.ONE,points,region))
    if not tetra.has(ids):tetra[ids]=Basis(points[ids.y]-points[ids.x],points[ids.z]-points[ids.x],points[ids.w]-points[ids.x]).inverse()
    return [ids,Vector4(1.-f[first],f[first]-f[second],f[second]-f[third],f[third])]

# A folded knee brings two long surfaces into the same joint space. Keep
# the selected support topology throughout this grab, including release.
func support_plane_count(piece:Resource,volumes:Array)->int:
    if piece.loose_contact==Garment.SkinContact.CAPSULE:return 0
    if piece.loose_contact==Garment.SkinContact.LEG_SLEEVE:
        var joints:Dictionary={}
        for volume in volumes:joints[volume.role]=volume.transform.origin
        for side in ["_l","_r"]:
            var hip:String="thigh"+side
            var knee:String="shin"+side
            var ankle:String="foot"+side
            if joints.has(hip) and joints.has(knee) and joints.has(ankle):
                var upper:Vector3=joints[knee]-joints[hip]
                var lower:Vector3=joints[ankle]-joints[knee]
                if upper.dot(lower)<0.:return 9
    return 13

func build(worn,id:String,hit:Dictionary,volumes:Array=[])->void:
    var start:=Time.get_ticks_usec()
    top_level=true
    global_transform=Transform3D.IDENTITY
    var bounds:=AABB()
    var points:=PackedVector3Array()
    var material_profile:Resource
    var area:=0.
    var skin_frames:Dictionary={}
    for rec in worn.records:
        if rec.piece.id!=id:continue
        var s:Dictionary=rec.surface
        material_profile=worn.solver.particle_materials[rec.mapping[0]]
        worn.picker.update_surface(s,skin_frames)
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
    var piece:Resource=panels[0].source.piece
    solver.skin_planes = support_plane_count(piece,volumes)
    var needs_leg_clearance:bool="shin_l" in piece.collider_roles or "shin_r" in piece.collider_roles
    var resolution:=8.
    if worn.economical:resolution=6.5 if needs_leg_clearance else 5.3
    spacing=maxf(bounds.size.length()/resolution,.055*worn.radius/.05)
    var cross_section:=minf(bounds.size.x,bounds.size.z)
    var separate_legs:bool="shin_l" in piece.collider_roles and bounds.size.y>cross_section*1.35
    if separate_legs:spacing*=.81
    origin=bounds.position-Vector3.ONE*spacing*.43
    var hip_line:=0.
    var mirror:=0.
    if separate_legs:
        # A malha de autoria define onde as pernas se unem. Nós próximos nas duas
        # pernas continuam distintos abaixo do quadril mesmo com os joelhos juntos.
        var source_box:=AABB(Vector3(panels[0].source.surface.vertices[0]),Vector3.ZERO)
        for panel in panels:
            for v in panel.source.surface.vertices:source_box=source_box.expand(v)
        mirror=source_box.get_center().x
        hip_line=source_box.position.y+.76*source_box.size.y
    var sums:Dictionary={}
    var contact_samples:Dictionary={}
    for panel in panels:
        var rec:Dictionary=panel.source
        var s:Dictionary=rec.surface
        var binding:Array[Vector4i]=[]
        var weights:Array[Vector4]=[]
        var charts:=PackedInt32Array()
        var normals:=PackedVector3Array()
        normals.resize(panel.vertices.size())
        for i in panel.vertices.size():
            var region:=0
            if separate_legs and s.vertices[i].y<hip_line:region=1 if s.vertices[i].x<mirror else 2
            charts.append(region)
            var link:=bind(panel.vertices[i],points,region)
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
        var stitched:Dictionary={}
        for f in range(0,s.indices.size(),3):
            var a:int=s.indices[f]
            var b:int=s.indices[f+1]
            var c:int=s.indices[f+2]
            for pair:Vector2i in [Vector2i(a,b),Vector2i(b,c),Vector2i(c,a)]:
                if charts[pair.x]==charts[pair.y]:continue
                var key:=Vector2i(mini(pair.x,pair.y),maxi(pair.x,pair.y))
                if stitched.has(key):continue
                stitched[key]=true
                solver.stitches.append([binding[key.x],weights[key.x],binding[key.y],weights[key.y],panel.vertices[key.x].distance_to(panel.vertices[key.y])])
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
        solver.sample_nearest.append(i)
        solver.sample_ids.append(contact_samples[i][1])
        solver.sample_weights.append(contact_samples[i][2])
    # Uma amostra interna por tetraedro cobre painéis que passam entre nós.
    for ids:Vector4i in solver.surface_weights:
        var cloud:Array=solver.surface_weights[ids]
        var mean:=Vector4.ZERO
        for w:Vector4 in cloud:mean+=w
        mean/=float(cloud.size())
        var nearest:=ids[mean.max_axis_index()]
        solver.sample_nearest.append(nearest)
        solver.sample_ids.append(ids)
        solver.sample_weights.append(mean)
    solver.contact_normals.resize(points.size())
    for ids:Vector4i in tetra:
        var a0:=points[ids.x]
        solver.volume_cells.append(ids)
        solver.cell_inverse.append(tetra[ids])
        solver.rest_volumes.append((points[ids.y]-a0).dot((points[ids.z]-a0).cross(points[ids.w]-a0)))
        for a in 4:
            for b in range(a+1,4):
                var diagonal:=points[ids[a]].distance_squared_to(points[ids[b]])>1.1*spacing*spacing
                solver.join(ids[a],ids[b],diagonal)
    # Liga também vizinhos de células ocupadas por superfícies distintas da mesma costura.
    for key:Vector4i in grid:
        var cell:=Vector3i(key.x,key.y,key.z)
        for step in [Vector3i.RIGHT,Vector3i.UP,Vector3i.BACK]:
            var neighbor:=grid_key(cell+step,key.w)
            if grid.has(neighbor):solver.join(grid[key],grid[neighbor],false)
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
    var grip_point:=solver.grip_position(grip_ids,grip_weights)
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
    if solver.sleeping:
        if faults>0:return
        var bounds:=last_bounds.grow(solver.material.thickness)
        for c in colliders:
            if c.kind!="skin":continue
            var world_box: AABB=c.transform*c.box
            if bounds.intersects(world_box) and not c.transform.is_equal_approx(c.previous_frame):
                solver.wake()
                break
        if solver.sleeping:return
    # O solver solto avança a 60 Hz. O ragdoll conserva seu relógio a 120 Hz.
    clock+=dt
    if clock+.000001<1./60.:return
    var h:=minf(clock,1./60.)
    clock-=h
    var before_faults:=solver.fault_count
    var requested:=Vector3.ZERO
    var held:=not solver.hold.is_empty()
    if held:
        requested=solver.hold.goal
        var start:=solver.grip_position(solver.hold.ids,solver.hold.weights)
        var goal:=start.move_toward(requested,spacing*.55)
        for c in colliders:
            if c.kind=="skin":
                goal=Solver.BodyEnvelope.contact(goal,start,c,solver.material.thickness,true)
        solver.hold.goal=goal
    solver.step(h,colliders)
    if held and not solver.hold.is_empty():solver.hold.goal=requested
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
