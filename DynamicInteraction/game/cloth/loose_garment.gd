extends MeshInstance3D
## A mesma superfície visível passa do skin para partículas em coordenadas de mundo.
const Solver=preload("res://cloth/xpbd.gd")
const Picker=preload("res://direct/surface_picker.gd")
var solver:=Solver.new()
var panels:Array[Dictionary]=[]
var grip_ids:=PackedInt32Array()
var grip_weights:=PackedFloat32Array()
var grip_point:=Vector3.ZERO

func build(worn,id:String,hit:Dictionary)->void:
    var points:=PackedVector3Array()
    var faces:=PackedInt32Array()
    var velocities:=PackedVector3Array()
    var clusters:Dictionary={}
    for rec in worn.records:
        if rec.piece.id!=id:continue
        var s:Dictionary=rec.surface
        worn.picker.update_surface(s)
        var vertices:=PackedVector3Array()
        var mapping:=PackedInt32Array()
        for i in s.vertices.size():
            var pos:Vector3=worn.picker.vertex(s,i)
            vertices.append(pos)
            # Use smaller cells for released garments so the two leg openings survive.
            var key:=Vector3i((Vector3(s.vertices[i])/.034).round())
            if not clusters.has(key):
                clusters[key]=points.size()
                points.append(pos)
                velocities.append(worn.solver.velocity[rec.mapping[i]])
            mapping.append(clusters[key])
        var neighbours:=PackedInt32Array()
        var fractions:=PackedVector3Array()
        for i in vertices.size():
            var key:=Vector3i((Vector3(s.vertices[i])/.034).round())
            var ids_local:=Vector3i(mapping[i],mapping[i],mapping[i])
            var distances:=Vector3(INF,INF,INF)
            for offset in [Vector3i.ZERO,Vector3i.UP,Vector3i.DOWN,Vector3i.LEFT,Vector3i.RIGHT,Vector3i.FORWARD,Vector3i.BACK]:
                var candidate:int=clusters.get(key+Vector3i(offset),-1)
                if candidate<0:continue
                var d:=vertices[i].distance_squared_to(points[candidate])
                if d<distances.x:
                    distances=Vector3(d,distances.x,distances.y)
                    ids_local=Vector3i(candidate,ids_local.x,ids_local.y)
                elif d<distances.y:
                    distances=Vector3(distances.x,d,distances.y)
                    ids_local=Vector3i(ids_local.x,candidate,ids_local.y)
                elif d<distances.z:
                    distances.z=d
                    ids_local.z=candidate
            var w:=Vector3.ONE/(distances+Vector3.ONE*.00008)
            fractions.append(w/(w.x+w.y+w.z))
            neighbours.append_array([ids_local.x,ids_local.y,ids_local.z])
        var ids:PackedInt32Array=s.indices
        for f in range(0,ids.size(),3):
            var a:=mapping[ids[f]]
            var b:=mapping[ids[f+1]]
            var c:=mapping[ids[f+2]]
            if a!=b and b!=c and c!=a:faces.append_array([a,b,c])
        if is_same(s,hit.surface):
            for k in 3:
                grip_ids.append(mapping[ids[hit.face+k]])
                grip_weights.append(hit.bary[k])
        var arrays:Array=[]
        arrays.resize(Mesh.ARRAY_MAX)
        arrays[Mesh.ARRAY_INDEX]=ids
        arrays[Mesh.ARRAY_TEX_UV]=rec.arrays[Mesh.ARRAY_TEX_UV]
        panels.append({"arrays":arrays,"vertices":vertices,"map":mapping,"neighbours":neighbours,"fractions":fractions,"material":rec.material})
    solver.build(points,faces)
    solver.velocity=velocities
    # Keep the garment's effective density/friction. A full-hand grip can
    # support the complete panel after its fitted support has been released.
    var piece_material:Resource=worn.solver.particle_materials[worn.particle_pieces.find(worn.piece_map[str(hit.surface.node.name)])].duplicate()
    piece_material.grab_force=minf(30.,piece_material.grab_force*3.)
    solver.set_material(piece_material)
    solver.iterations=4
    grip_point=solver.grip_position(grip_ids,grip_weights)
    solver.begin_weighted_hold(grip_ids,grip_weights,grip_point)
    render()

func pick(camera:Camera3D,pixel:Vector2)->Dictionary:
    var ray:=camera.project_ray_normal(pixel)
    var origin:=camera.project_ray_origin(pixel)
    var best:=INF
    var hit:Dictionary={}
    for panel in panels:
        var indices:PackedInt32Array=panel.arrays[Mesh.ARRAY_INDEX]
        var drawn:PackedVector3Array=panel.arrays[Mesh.ARRAY_VERTEX]
        for f in range(0,indices.size(),3):
            var a:=indices[f]
            var b:=indices[f+1]
            var c:=indices[f+2]
            var crossing:=Picker.intersection(origin,ray,drawn[a],drawn[b],drawn[c])
            if crossing.x<=0. or crossing.x>=best:continue
            best=crossing.x
            hit={"distance":best,"point":origin+ray*best,"ids":PackedInt32Array([panel.map[a],panel.map[b],panel.map[c]]),"weights":PackedFloat32Array([1.-crossing.y-crossing.z,crossing.y,crossing.z])}
    return hit

func render()->void:
    var result:=ArrayMesh.new()
    for panel in panels:
        var points:PackedVector3Array=panel.vertices.duplicate()
        var normals:=PackedVector3Array()
        normals.resize(points.size())
        for i in points.size():
            var w:Vector3=panel.fractions[i]
            for k in 3:
                var proxy:int=panel.neighbours[3*i+k]
                points[i]+=(solver.position[proxy]-solver.rest[proxy])*w[k]
        var indices:PackedInt32Array=panel.arrays[Mesh.ARRAY_INDEX]
        for f in range(0,indices.size(),3):
            var a:=indices[f]
            var b:=indices[f+1]
            var c:=indices[f+2]
            var n:=(points[c]-points[a]).cross(points[b]-points[a])
            normals[a]+=n
            normals[b]+=n
            normals[c]+=n
        for i in normals.size():normals[i]=normals[i].normalized()
        panel.arrays[Mesh.ARRAY_VERTEX]=points
        panel.arrays[Mesh.ARRAY_NORMAL]=normals
        result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,panel.arrays)
        result.surface_set_material(result.get_surface_count()-1,panel.material)
    mesh=result
