extends RefCounted
const DynamicSurface=preload("res://cloth/dynamic_surface.gd")
const FitRegion=preload("res://cloth/fit_region.gd")
const Solver=preload("res://cloth/xpbd.gd")
var solver:=Solver.new()
var picker
var records:Array=[]
var representatives:Array=[]
var regions:Array[FitRegion]=[]
var held_region:FitRegion
var grip_origin:=Vector3.ZERO
var base_targets:=PackedVector3Array()
var grid_count:=0
var rest_to_world:Array[Basis]=[]
var last_rendered:=PackedVector3Array()
var last_fit:=PackedVector3Array()
var part_meshes:Dictionary={}
var mesh_writes:=0
var local_offsets:=PackedVector3Array()
var normals:=PackedVector3Array()
var frames:Array[Basis]=[]
var seams:Array=[]
var radius:=.012
var visual_peak:=0.
var visual_rms:=0.
var max_offset:=0.
var particle_pieces:Array[Resource]=[]
var bind_points:=PackedVector3Array()
var springs:=PackedFloat32Array()
var fabric_support:=1.
var piece_map:Dictionary={}
var quiet_steps:=0
var skipped_steps:=0
var settled_targets:=PackedVector3Array()
var settled_frames:Array[Transform3D]=[]
var economical:=false

func build(source_picker,profile:Resource,length_:float,pieces:Dictionary,quality:int,topology:Dictionary)->void:
    picker=source_picker
    piece_map=pieces
    economical=quality==0
    radius=length_*.028
    var points:=PackedVector3Array();var faces:=PackedInt32Array();var bins:Dictionary={}
    var skin_frames:Dictionary={}
    for s in picker.surfaces:
        var slot:=str(s.node.name)
        if not pieces.has(slot):continue
        var piece:Resource=pieces[slot]
        var cell:float=length_*piece.cell_width[quality]
        if not bins.has(piece):bins[piece]={}
        var piece_bins:Dictionary=bins[piece]
        radius=maxf(radius,length_*piece.travel)
        picker.update_surface(s,skin_frames)
        var source_arrays:Array=s.node.mesh.surface_get_arrays(s.surface_index)
        var mapping:=PackedInt32Array()
        for i in s.vertices.size():
            var bind:Vector3=s.vertices[i]
            var key:=Vector3i((bind/cell).floor())
            if not piece_bins.has(key):
                piece_bins[key]=points.size()
                points.append(picker.vertex(s,i,false))
                bind_points.append(bind)
                particle_pieces.append(piece)
                representatives.append([s,i,source_arrays[Mesh.ARRAY_NORMAL][i]])
            mapping.append(piece_bins[key])
        for f in range(0,s.indices.size(),3):
            var a:=mapping[s.indices[f]];var b:=mapping[s.indices[f+1]];var c:=mapping[s.indices[f+2]]
            if a!=b and a!=c and b!=c:faces.append_array(PackedInt32Array([a,b,c]))
        records.append({"piece":piece,"surface":s,"arrays":source_arrays,"material":s.node.get_active_material(s.surface_index),"original":s.node.mesh,"mapping":mapping,"binding":[],"boundary":{},"rest_normals":PackedVector3Array()})
    for record in records:
        var arrays:Array=record.arrays
        var ids:PackedInt32Array=record.surface.indices
        var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
        var key:=[record.piece,record.surface.node.name,record.surface.surface_index,record.piece.support_band,record.piece.flare,record.piece.extra_length]
        if not topology.has(key):
            topology[key]=authored_topology(vertices,ids,record.piece)
        record.boundary=topology[key].boundary
        record.rest_normals=topology[key].normals
    var seam_groups:Dictionary={}
    for record in records:
        var slot:StringName=record.surface.node.name
        if not seam_groups.has(slot):seam_groups[slot]={}
        var groups:Dictionary=seam_groups[slot]
        var vertices:PackedVector3Array=record.arrays[Mesh.ARRAY_VERTEX]
        for i in vertices.size():
            var key:=Vector3i((vertices[i]*100000.).round())
            if not groups.has(key):groups[key]=[]
            groups[key].append([record,i])
    for groups:Dictionary in seam_groups.values():
        for group in groups.values():
            if group.size()<=1:continue
            var locked:=false
            var directions:Array[Vector3]=[]
            for entry in group:
                locked=locked or entry[0].boundary.has(entry[1])
                var n:Vector3=entry[0].arrays[Mesh.ARRAY_NORMAL][entry[1]]
                var unique:=true
                for direction in directions:
                    if direction.dot(n)>.9999:unique=false;break
                if unique:directions.append(n)
            seams.append({"vertices":group,"locked":locked,"directions":directions})
    grid_count=points.size()
    add_fit_regions(profile,length_,points)
    if points.is_empty():return
    solver.build(points,faces);solver.targets=points.duplicate();solver.tether_radius=radius
    for i in points.size():
        var piece:Resource=particle_pieces[i]
        var free:float=piece.free_weight(bind_points[i])
        solver.radii.append(length_*lerpf(piece.support_travel,piece.travel,free) if i<grid_count else length_*.028)
        springs.append(lerpf(1400.,piece.loose_spring,free) if i<grid_count else 450.)
        solver.rest_share.append(piece.authored_rest*free)
        solver.collider_roles.append(piece.collider_roles)
    for edge in solver.edges:edge[2]=bind_points[edge[0]].distance_to(bind_points[edge[1]])
    solver.areas.fill(0.)
    for record in records:
        var s:Dictionary=record.surface
        # Cada vértice deformado é avaliado uma vez, mesmo se pertencer a várias faces.
        var posed:=PackedVector3Array()
        posed.resize(s.vertices.size())
        for i in posed.size():posed[i]=picker.vertex(s,i)
        for f in range(0,s.indices.size(),3):
            var a:=posed[s.indices[f]]
            var b:=posed[s.indices[f+1]]
            var c:=posed[s.indices[f+2]]
            var area:float=(b-a).cross(c-a).length()/6.
            for j in 3:solver.areas[record.mapping[s.indices[f+j]]]+=area
    for region in regions:
        # Massa do pequeno trecho guiado pela costura.
        solver.areas[region.particle]=maxf(.0001,region.travel*region.travel*3.)
    solver.set_material(solver.material)
    local_offsets.resize(points.size());normals.resize(points.size());frames.resize(points.size())
    base_targets=points.duplicate();rest_to_world.resize(points.size())
    # Os pontos de ajuste não participam da interpolação neutra.
    var grids:Dictionary={}
    for i in grid_count:
        var piece:Resource=particle_pieces[i]
        if not grids.has(piece):grids[piece]=[]
        grids[piece].append(i)
    for record in records:
        var s:Dictionary=record.surface
        for i in s.vertices.size():
            var p:Vector3=s.vertices[i]
            var own:int=record.mapping[i]
            var ids:=Vector3i(own,own,own)
            var d:=Vector3(INF,INF,INF)
            for j:int in grids[record.piece]:
                var dist:=p.distance_squared_to(bind_points[j])
                if dist<d.x:
                    d=Vector3(dist,d.x,d.y);ids=Vector3i(j,ids.x,ids.y)
                elif dist<d.y:
                    d=Vector3(d.x,dist,d.y);ids=Vector3i(ids.x,j,ids.y)
                elif dist<d.z:
                    d.z=dist;ids.z=j
            var weights:=Vector3.ONE/d.max(Vector3.ONE*.000001)
            record.binding.append([ids,weights/(weights.x+weights.y+weights.z)])

    prepare_meshes()

# Cache por cena e peça. Não retém superfícies, nós, posições simuladas ou pegas.
func authored_topology(vertices:PackedVector3Array,ids:PackedInt32Array,piece:Resource)->Dictionary:
    var counts:Dictionary={}
    var quantized:Dictionary={}
    var canonical:=PackedInt32Array()
    var geometry:=PackedVector3Array()
    geometry.resize(vertices.size())
    for p in vertices:
        var position:=Vector3i((p*100000.).round())
        if not quantized.has(position):quantized[position]=quantized.size()
        canonical.append(quantized[position])
    for f in range(0,ids.size(),3):
        var a:=ids[f]
        var b:=ids[f+1]
        var c:=ids[f+2]
        var normal:=(vertices[b]-vertices[a]).cross(vertices[c]-vertices[a])
        geometry[a]+=normal
        geometry[b]+=normal
        geometry[c]+=normal
        for i in 3:
            var u:=ids[f+i]
            var v:=ids[f+(i+1)%3]
            var edge:=Vector2i(mini(canonical[u],canonical[v]),maxi(canonical[u],canonical[v]))
            # Uma segunda ocorrência torna a aresta interna, mesmo em uma costura UV.
            counts[edge]=Vector2i(-1,-1) if counts.has(edge) else Vector2i(u,v)
    var boundary:Dictionary={}
    for pair:Vector2i in counts.values():
        if pair.x<0:continue
        for i:int in [pair.x,pair.y]:
            if piece.free_weight(vertices[i])<.08:boundary[i]=true
    for i in geometry.size():geometry[i]=geometry[i].normalized()
    return {"boundary":boundary,"normals":geometry}

func set_material(material:Resource)->void:
    quiet_steps=0
    solver.particle_materials.clear()
    var natural=solver.Profile.new()
    # Mantém o ajuste de autoria no material Natural e modula o caimento pela massa.
    fabric_support=sqrt(natural.density/material.density)
    var fabrics:Dictionary={}
    for piece in particle_pieces:
        if not fabrics.has(piece):
            var effective:Resource=material.duplicate()
            if piece.fabric!=null:
                effective.thickness=clampf(material.thickness*piece.fabric.thickness/natural.thickness,.0001,.0299)
                for field in solver.Profile.FIELDS:
                    var limits:Array=solver.Profile.FIELDS[field]
                    effective.set(field,clampf(material.get(field)*piece.fabric.get(field)/natural.get(field),limits[1],limits[2]))
            fabrics[piece]=effective
        solver.particle_materials.append(fabrics[piece])
    solver.set_material(material)

## Retira apenas os proxies da peça transferida. Os demais preservam offset e velocidade.
func retire_piece(id:String,length_:float)->void:
    var active:=PackedInt32Array()
    for i in solver.particle_ids:
        if particle_pieces[i].id!=id:active.append(i)
    solver.select_particles(active)
    records=records.filter(func(record):return record.piece.id!=id)
    regions.assign(regions.filter(func(region):return particle_pieces[region.particle].id!=id))
    seams=seams.filter(func(seam):return seam.vertices[0][0].piece.id!=id)
    for node in part_meshes.keys():
        if not node.visible:
            part_meshes.erase(node)
            piece_map.erase(str(node.name))
    radius=length_*.028
    for record in records:radius=maxf(radius,length_*record.piece.travel)
    solver.tether_radius=radius
    quiet_steps=0
    last_rendered.clear()

func capture_motion()->Dictionary:
    var result:Dictionary={}
    for i in solver.particle_ids:
        if i>=grid_count:continue
        var key:String=particle_pieces[i].id
        if not result.has(key):result[key]=[]
        result[key].append([bind_points[i],local_offsets[i],solver.velocity[i]])
    return result

func restore_motion(state:Dictionary)->void:
    for i in representatives.size():
        var offset:=Vector3.ZERO
        if i<grid_count and state.has(particle_pieces[i].id):
            var closest:=INF
            for sample in state[particle_pieces[i].id]:
                var distance:=bind_points[i].distance_squared_to(sample[0])
                if distance<closest:
                    closest=distance
                    offset=rest_to_world[i]*Vector3(sample[1])
                    solver.velocity[i]=sample[2]
        solver.position[i]=solver.targets[i]+offset.limit_length(solver.radii[i])
    update_offsets()
    last_rendered.clear()

func prepare_meshes()->void:
    for record in records:
        var source:ArrayMesh=record.original
        var node:MeshInstance3D=record.surface.node
        if not part_meshes.has(node):
            var mesh:=ArrayMesh.new()
            mesh.blend_shape_mode=source.blend_shape_mode
            for i in source.get_blend_shape_count():mesh.add_blend_shape(source.get_blend_shape_name(i))
            mesh.custom_aabb=source.get_aabb().grow(radius*3.)
            part_meshes[node]={"mesh":mesh,"stream":DisplayServer.get_name()!="headless"}
        var index:int=record.surface.surface_index
        record.shapes=source.surface_get_blend_shape_arrays(index)
        record.surface_name=source.surface_get_name(index)
        var part:Dictionary=part_meshes[node]
        append_surface(part.mesh,record,record.arrays)
        if part.stream:
            record.stream=DynamicSurface.new()
            part.stream=record.stream.configure(part.mesh,index,record.mapping.size())
    for node in part_meshes:
        node.mesh=part_meshes[node].mesh

func append_surface(mesh:ArrayMesh,record:Dictionary,arrays:Array)->void:
    var flags:=Mesh.ARRAY_FLAG_USE_DYNAMIC_UPDATE
    flags|=record.piece.skin_and_attribute_flags(record.original,record.surface.surface_index)
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,record.shapes,{},flags)
    var index:=mesh.get_surface_count()-1
    mesh.surface_set_material(index,record.material)
    mesh.surface_set_name(index,record.surface_name)

func add_fit_regions(profile:Resource,length_:float,points:PackedVector3Array)->void:
    for spec in profile.garment_fit_regions:
        if not (spec.get("center") is Vector3 and spec.get("extent") is Vector3):continue
        if Vector3(spec.extent)[Vector3(spec.extent).min_axis_index()]<=0.:continue
        for side in ([-1.,1.] if spec.get("mirror",false) else [1.]):
            var region:=FitRegion.new()
            region.piece=spec.get("piece","")
            region.label=spec.get("label",region.piece)
            if not piece_map.has(region.piece):continue
            var piece:Resource=piece_map[region.piece]
            region.center=piece.cut(Vector3(spec.center)*Vector3(side,1.,1.))
            region.extent=spec.extent
            region.travel=clampf(spec.get("travel",.02),.001,.05)*length_
            var best:=0.
            var anchor:Array=[]
            for record in records:
                var surface:Dictionary=record.surface
                if str(surface.node.name)!=region.piece:continue
                for i in surface.vertices.size():
                    var weight:=region.weight(surface.vertices[i])
                    if weight<=0.:continue
                    region.vertices.append([record,i,weight])
                    if weight>best:
                        best=weight
                        anchor=[surface,i,record.arrays[Mesh.ARRAY_NORMAL][i]]
            if anchor.is_empty():continue
            region.particle=points.size()
            points.append(picker.vertex(anchor[0],anchor[1],false))
            representatives.append(anchor)
            particle_pieces.append(piece)
            bind_points.append(anchor[0].vertices[anchor[1]])
            regions.append(region)

func fit_at(hit:Dictionary)->FitRegion:
    if hit.is_empty():return null
    var surface:Dictionary=hit.surface
    var p:=Vector3.ZERO
    for j in 3:p+=Vector3(surface.vertices[surface.indices[hit.face+j]])*float(hit.bary[j])
    var best:=.05
    var selected:FitRegion
    for region in regions:
        if region.piece!=str(surface.node.name):continue
        var amount:=region.weight(p)
        if amount>best:
            best=amount
            selected=region
    return selected

func begin_grip(hit:Dictionary)->bool:
    for record in records:
        if not is_same(record.surface,hit.surface):continue
        var ids:=PackedInt32Array()
        var weights:=PackedFloat32Array()
        held_region=fit_at(hit)
        if held_region:
            ids.append(held_region.particle)
            weights.append(1.)
            held_region.previous_rest=held_region.rest_offset
            held_region.was_adjusted=held_region.adjusted
            held_region.bias=local_offsets[held_region.particle]-held_region.offset
            held_region.adjusted=true
        else:
            # Interpolar o proxy no próprio triângulo visual, inclusive em clusters sem face.
            var influence:Dictionary={}
            for j in 3:
                var binding:Array=record.binding[record.surface.indices[hit.face+j]]
                for k in 3:
                    var id:int=binding[0][k]
                    influence[id]=float(influence.get(id,0.))+float(hit.bary[j])*float(binding[1][k])
            for id in influence:
                ids.append(id)
                weights.append(influence[id])
        grip_origin=solver.grip_position(ids,weights)
        solver.begin_weighted_hold(ids,weights,grip_origin)
        return true
    return false

func move_grip(delta:Vector3)->void:
    if solver.hold.is_empty():return
    var limit:=held_region.travel*2. if held_region else radius*2.
    solver.hold.goal=grip_origin+delta.limit_length(limit)

func release_grip(commit:=true)->void:
    if held_region:
        if commit:held_region.rest_offset=held_region.offset
        else:
            held_region.adjusted=held_region.was_adjusted
            held_region.rest_offset=held_region.previous_rest
            held_region.offset=held_region.rest_offset
            var i:=held_region.particle
            solver.position[i]=base_targets[i]+rest_to_world[i]*(held_region.offset+held_region.bias)
            solver.velocity[i]=Vector3.ZERO
        held_region=null
    solver.release()

func update_targets()->void:
    var skin_frames:Dictionary={}
    for record in records:picker.update_surface(record.surface,skin_frames)
    for i in solver.particle_ids:
        var s:Dictionary=representatives[i][0];var id:int=representatives[i][1]
        base_targets[i]=picker.vertex(s,id,false)
        solver.targets[i]=base_targets[i]
        var basis:=Basis(Vector3.ZERO,Vector3.ZERO,Vector3.ZERO)
        if s.slots.is_empty():basis=s.node.global_basis
        else:
            var start:int=id*s.influences
            for j in range(start,start+s.influences):
                var b:Basis=Transform3D(s.matrix[s.joints[j]]).basis
                var w:float=s.weights[j]
                basis.x+=b.x*w;basis.y+=b.y*w;basis.z+=b.z*w
        rest_to_world[i]=basis
        normals[i]=(basis*Vector3(representatives[i][2])).normalized()
        frames[i]=basis.inverse() if absf(basis.determinant())>.000001 else basis.orthonormalized().inverse()
    for region in regions:
        solver.targets[region.particle]+=rest_to_world[region.particle]*region.rest_offset

func still_at_rest(colliders:Array)->bool:
    if settled_targets.size()!=solver.targets.size() or settled_frames.size()!=colliders.size():return false
    for i in solver.particle_ids:
        if settled_targets[i].distance_squared_to(solver.targets[i])>.00000009:return false
    for i in colliders.size():
        var frame:Transform3D=colliders[i].transform
        var saved:=settled_frames[i]
        if frame.origin.distance_squared_to(saved.origin)>.00000009:return false
        if frame.basis.x.distance_squared_to(saved.basis.x)>.000004 or frame.basis.y.distance_squared_to(saved.basis.y)>.000004:return false
    return true

func step(h:float,colliders:Array)->void:
    if solver.particle_ids.is_empty():return
    update_targets()
    if economical and quiet_steps>=20 and solver.hold.is_empty() and still_at_rest(colliders):
        skipped_steps+=1
        return
    # Elastic fitted support acts only on worn particles. Keep independent cloth unchanged.
    var spring_step:=fabric_support*h
    for i in solver.particle_ids:
        solver.velocity[i]+=(solver.targets[i]-solver.position[i])*springs[i]*spring_step
    solver.step(h,colliders)
    max_offset=0.
    var motion:=0.
    for i in solver.particle_ids:
        var delta:=solver.position[i]-solver.targets[i]
        var n:=normals[i]
        var cap:=solver.radii[i]
        var bounded:Vector3=(delta.slide(n).limit_length(cap*.90)+n*clampf(delta.dot(n),0.,cap)).limit_length(cap)
        solver.velocity[i]+=(bounded-delta)/h
        solver.position[i]=solver.targets[i]+bounded
        motion=maxf(motion,solver.position[i].distance_squared_to(solver.previous[i]))
        delta=bounded
        max_offset=maxf(max_offset,delta.length())
    quiet_steps=quiet_steps+1 if economical and motion<.00000006 and solver.hold.is_empty() else 0
    if quiet_steps>=20:
        settled_targets=solver.targets.duplicate()
        settled_frames.clear()
        for collider in colliders:settled_frames.append(collider.transform)
    update_offsets()
    for region in regions:
        if not region.adjusted:continue
        var i:=region.particle
        var displacement:=rest_to_world[i]*(local_offsets[i]-region.bias)
        region.offset=frames[i]*region.limited(displacement,normals[i])
func update_offsets()->void:
    for i in solver.particle_ids:local_offsets[i]=frames[i]*(solver.position[i]-base_targets[i])
func needs_upload()->bool:
    if last_rendered.size()!=local_offsets.size():return not local_offsets.is_empty()
    var tolerance:=radius*.008
    for i in solver.particle_ids:
        if i>=grid_count:continue
        if local_offsets[i].distance_squared_to(last_rendered[i])>tolerance*tolerance:return true
    for i in regions.size():
        if regions[i].offset.distance_squared_to(last_fit[i])>tolerance*tolerance:return true
    return false

func render()->void:
    if not needs_upload():return
    last_rendered=local_offsets.duplicate()
    last_fit.resize(regions.size())
    for i in regions.size():last_fit[i]=regions[i].offset
    mesh_writes+=1
    visual_peak=0.
    var square:=0.
    var vertex_count:=0
    for record in records:
        var vertices:PackedVector3Array=record.arrays[Mesh.ARRAY_VERTEX].duplicate()
        var vertex_normals:PackedVector3Array=record.arrays[Mesh.ARRAY_NORMAL]
        for i in vertices.size():
            if record.boundary.has(i):continue
            var bind:Array=record.binding[i];var ids:Vector3i=bind[0];var w:Vector3=bind[1]
            var offset:Vector3=local_offsets[ids.x]*w.x+local_offsets[ids.y]*w.y+local_offsets[ids.z]*w.z
            var normal:Vector3=vertex_normals[i]
            var applied:Vector3=(normal*maxf(0.,offset.dot(normal))+offset.slide(normal)*.8).limit_length(radius)
            vertices[i]+=applied
        record.render_vertices=vertices
    # UV/material splits share the same displacement; true open borders remain fitted.
    for seam in seams:
        var group:Array=seam.vertices
        var offset:=Vector3.ZERO
        if not seam.locked:
            for entry in group:
                offset+=Vector3(entry[0].render_vertices[entry[1]])-Vector3(entry[0].arrays[Mesh.ARRAY_VERTEX][entry[1]])
            offset/=float(group.size())
            if seam.directions.size()>1:
                for pass_ in 3:
                    for normal in seam.directions:offset-=Vector3(normal)*minf(0.,offset.dot(normal))
        for entry in group:
            var record:Dictionary=entry[0];var id:int=entry[1]
            record.render_vertices[id]=Vector3(record.arrays[Mesh.ARRAY_VERTEX][id])+offset
    # O mesmo campo no bind vale para cópias das costuras em superfícies distintas.
    for region in regions:
        if region.offset.is_zero_approx():continue
        for entry in region.vertices:
            entry[0].render_vertices[entry[1]]+=region.offset*float(entry[2])
    for part in part_meshes.values():
        if not part.stream:part.mesh.clear_surfaces()
    for record in records:
        var part:Dictionary=part_meshes[record.surface.node]
        var arrays:Array=record.arrays.duplicate()
        var vertices:PackedVector3Array=record.render_vertices
        record.surface.display_vertices=vertices
        record.surface.display_margin=Vector3.ONE*(radius*3.)
        var rest_vertices:PackedVector3Array=record.arrays[Mesh.ARRAY_VERTEX]
        for i in vertices.size():
            var applied:=vertices[i]-rest_vertices[i]
            visual_peak=maxf(visual_peak,applied.length())
            square+=applied.length_squared();vertex_count+=1
        arrays[Mesh.ARRAY_VERTEX]=vertices
        var normals_:=PackedVector3Array();normals_.resize(vertices.size())
        var indices:PackedInt32Array=record.surface.indices
        for f in range(0,indices.size(),3):
            var a:=indices[f];var b:=indices[f+1];var c:=indices[f+2]
            var n:Vector3=(vertices[b]-vertices[a]).cross(vertices[c]-vertices[a])
            normals_[a]+=n;normals_[b]+=n;normals_[c]+=n
        var authored:PackedVector3Array=record.arrays[Mesh.ARRAY_NORMAL]
        var rest_geometry:PackedVector3Array=record.rest_normals
        for i in normals_.size():normals_[i]=(authored[i]+normals_[i].normalized()-rest_geometry[i]).normalized()
        arrays[Mesh.ARRAY_NORMAL]=normals_
        if part.stream:record.stream.upload(vertices,normals_)
        else:append_surface(part.mesh,record,arrays)
    visual_rms=sqrt(square/maxi(1,vertex_count))
func reset()->void:
    quiet_steps=0
    release_grip()
    for region in regions:
        region.adjusted=false
        region.rest_offset=Vector3.ZERO
        region.offset=Vector3.ZERO
    solver.targets=base_targets.duplicate()
    solver.position=base_targets.duplicate()
    solver.velocity.fill(Vector3.ZERO)
    local_offsets.fill(Vector3.ZERO)
    last_rendered.clear()
    render()
