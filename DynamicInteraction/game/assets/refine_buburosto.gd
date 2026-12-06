@tool
extends EditorScenePostImport
## Ajuste no bind da própria BUBUROSTO, aplicado uma vez ao importar a derivada.
const Piece = preload("res://cloth/garment_profile.gd")
const FaceColor=preload("res://assets/buburosto_face.png")
const Iris = preload("res://assets/iris_provisoria.svg")

func _post_import(scene:Node)->Object:
    for name_ in ["Cabelo","Mecha1","Mecha2","Mecha3","Mecha4","Mecha5"]:
        var hair:=scene.find_child(name_,true,false)
        if hair:hair.free()
    var eyes:=scene.find_child("Olhos",true,false) as MeshInstance3D
    var eye_material:=eyes.mesh.surface_get_material(0).duplicate() as StandardMaterial3D
    if not eye_material.albedo_texture:
        eye_material.albedo_color=Color.WHITE
        eye_material.albedo_texture=Iris
    eye_material.roughness=.32
    eye_material.metallic_specular=.58
    eye_material.emission_enabled=true
    eye_material.emission=Color.WHITE
    eye_material.emission_energy_multiplier=.08
    eye_material.emission_texture=eye_material.albedo_texture
    eyes.mesh.surface_set_material(0,eye_material)
    attach_hair(scene)
    close_scalp(scene)
    var face:=scene.find_child("Rosto",true,false) as MeshInstance3D
    # Atlas obtido da imagem incorporada ao .blend original.
    var skin_material:=face.mesh.surface_get_material(0).duplicate() as StandardMaterial3D
    skin_material.albedo_texture=FaceColor
    skin_material.transparency=BaseMaterial3D.TRANSPARENCY_DISABLED
    skin_material.metallic=0.
    skin_material.metallic_specular=.42
    skin_material.albedo_color=Color("#ead1c6")
    skin_material.roughness=.52
    skin_material.rim_enabled=true
    skin_material.rim=.12
    skin_material.rim_tint=.2
    face.mesh.surface_set_material(0,skin_material)
    restore_morphs(face,"res://assets/buburosto_face_morphs.bin")
    preload("res://assets/buburosto_oral.gd").apply(face)
    var neck:=scene.find_child("Pescoco",true,false) as MeshInstance3D
    var neck_color:=skin_material.duplicate() as StandardMaterial3D
    neck_color.albedo_texture=null
    neck_color.albedo_color=Color("#dcb39e")
    neck.mesh.surface_set_material(0,neck_color)
    var roots:=StandardMaterial3D.new()
    roots.albedo_color=Color("#413044")
    roots.roughness=.88
    scene.find_child("CouroCabeludo",true,false).mesh.surface_set_material(0,roots)
    var brows:=scene.find_child("Sobrancelhas",true,false) as MeshInstance3D
    var brow_material:=brows.mesh.surface_get_material(0).duplicate() as StandardMaterial3D
    brow_material.albedo_texture=null
    brow_material.transparency=BaseMaterial3D.TRANSPARENCY_DISABLED
    brow_material.albedo_color=Color("#594050")
    brows.mesh.surface_set_material(0,brow_material)
    restore_morphs(brows,"res://assets/buburosto_brow_morphs.bin")
    var body:=scene.find_child("Corpo",true,false) as MeshInstance3D
    var body_color:=body.mesh.surface_get_material(0).duplicate() as StandardMaterial3D
    body_color.albedo_color=Color("#e0c5b7")
    body_color.roughness=.55
    body_color.metallic_specular=.36
    body_color.rim_enabled=true
    body_color.rim=.08
    body_color.rim_tint=.16
    body.mesh.surface_set_material(0,body_color)
    scene.find_child("Quadril",true,false).mesh.surface_set_material(0,body_color)
    var skin:Array=body.mesh.surface_get_arrays(0)
    var vertices:PackedVector3Array=skin[Mesh.ARRAY_VERTEX]
    var indices:PackedInt32Array=skin[Mesh.ARRAY_INDEX]
    var triangles:=PackedVector3Array()
    var lookup:=PackedInt32Array()
    for f in range(0,indices.size(),3):
        var center:Vector3=(vertices[indices[f]]+vertices[indices[f+1]]+vertices[indices[f+2]])/3.
        # Excluir braços/mãos ao projetar a roupa no tronco e nas pernas.
        if absf(center.x)>.16 and center.y>1.04:continue
        for k in 3:
            lookup.append(indices[f+k])
            triangles.append(vertices[indices[f+k]])
    var surface:=TriangleMesh.new()
    surface.create_from_faces(triangles)
    for name_ in ["Forro","Sutia","Calca","Blusa"]:
        var garment:=scene.find_child(name_,true,false) as MeshInstance3D
        if name_ in ["Blusa","Sutia","Calca"]:
            fit_shell(garment,body,skin)
        else:
            fit_lining(garment,body,surface,lookup,skin)
    for slot in ["Corpo","Quadril","Forro","Calca"]:
        add_pressure_shapes(scene.find_child(slot,true,false))
    add_breast_shapes(scene.find_child("Corpo",true,false))
    return scene

func fit_lining(garment:MeshInstance3D,body:MeshInstance3D,surface:TriangleMesh,lookup:PackedInt32Array,skin:Array)->void:
    var source:=garment.mesh as ArrayMesh
    var result:=ArrayMesh.new()
    var body_vertices:PackedVector3Array=skin[Mesh.ARRAY_VERTEX]
    var weights:PackedFloat32Array=skin[Mesh.ARRAY_WEIGHTS]
    var joints:PackedInt32Array=skin[Mesh.ARRAY_BONES]
    var stride:=int(joints.size()/body_vertices.size())
    var joint_map:=PackedInt32Array()
    for i in body.skin.get_bind_count():
        var target:=-1
        for k in garment.skin.get_bind_count():
            if garment.skin.get_bind_name(k)==body.skin.get_bind_name(i):
                target=k
                break
        joint_map.append(target)
    for s in source.get_surface_count():
        var arrays:=source.surface_get_arrays(s)
        var pos:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
        var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
        var bone:PackedInt32Array=arrays[Mesh.ARRAY_BONES]
        var weight:PackedFloat32Array=arrays[Mesh.ARRAY_WEIGHTS]
        var width:=int(weight.size()/pos.size())
        for i in pos.size():
            var v:=pos[i]
            var center:=Vector3(0.,v.y,-.025)
            var direction:=(v-center).normalized()
            var hit:=surface.intersect_segment(center,center+direction*.32)
            if hit.is_empty():continue
            var shell:Vector3=hit.position
            if v.distance_to(shell)>.095:continue
            pos[i]=shell+direction*.003
            var face:=int(hit.face_index)*3
            var tri:=lookup.slice(face,face+3)
            var bary:=Geometry3D.get_triangle_barycentric_coords(shell,body_vertices[tri[0]],body_vertices[tri[1]],body_vertices[tri[2]])
            if not bary.is_finite():continue
            var totals:Dictionary={}
            for k in 3:
                for j in stride:
                    var src:=tri[k]*stride+j
                    var id:=joint_map[joints[src]]
                    var w:=weights[src]*maxf(bary[k],0.)
                    if id>=0 and w>.00001:totals[id]=totals.get(id,0.)+w
            var ids:=totals.keys()
            ids.sort_custom(func(a,b):return totals[a]>totals[b])
            var total:=0.
            for k in mini(width,ids.size()):total+=float(totals[ids[k]])
            if total<=0.:continue
            for k in width:
                bone[i*width+k]=ids[k] if k<ids.size() else 0
                weight[i*width+k]=totals[ids[k]]/total if k<ids.size() else 0.
            var normal:Vector3=hit.normal
            normals[i]=normal if normal.dot(direction)>0 else -normal
        arrays[Mesh.ARRAY_VERTEX]=pos
        arrays[Mesh.ARRAY_NORMAL]=normals
        arrays[Mesh.ARRAY_BONES]=bone
        arrays[Mesh.ARRAY_WEIGHTS]=weight
        result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Piece.skin_and_attribute_flags(source,s))
        result.surface_set_material(s,source.surface_get_material(s))
    garment.mesh=result

# Recorte contínuo sobre o torso de autoria. A curva de decote e as cavas são
# independentes da topologia da Rosé. Vértices novos herdam o bind baricêntrico.
func edge_distance(p:Vector3,kind:String)->float:
    if kind=="Calca":
        return minf(1.045-p.y,p.y-.063)
    var bra:=kind=="Sutia"
    var x:=absf(p.x)
    var strap:=sin(PI*clampf((x-.053)/.087,0.,1.))
    var neckline:=1.228+.116*strap
    var side:=smoothstep(.095,.155,x)*(1.-smoothstep(.025,.086,absf(p.z+.025)))
    neckline=lerpf(neckline,1.158,side)
    var hem:=1.129 if bra else 1.006
    return minf(minf(p.y-hem,neckline-p.y),.156-x)

func fit_shell(garment:MeshInstance3D,body:MeshInstance3D,skin:Array)->void:
    var kind:=str(garment.name)
    var bra:=kind=="Sutia"
    var pants:=kind=="Calca"
    var pos:PackedVector3Array=skin[Mesh.ARRAY_VERTEX]
    var normals:PackedVector3Array=skin[Mesh.ARRAY_NORMAL]
    var joints:PackedInt32Array=skin[Mesh.ARRAY_BONES]
    var weights:PackedFloat32Array=skin[Mesh.ARRAY_WEIGHTS]
    var indices:PackedInt32Array=skin[Mesh.ARRAY_INDEX]
    var stride:=int(weights.size()/pos.size())
    var verts:=PackedVector3Array()
    var norms:=PackedVector3Array()
    var uv_list:=PackedVector2Array()
    var bone_list:=PackedInt32Array()
    var weight_list:=PackedFloat32Array()
    var faces:=PackedInt32Array()
    var unique:Dictionary={}
    for face in range(0,indices.size(),3):
        var tri:=indices.slice(face,face+3)
        # Rejeita os braços que se aproximam da costura lateral.
        var mean:Vector3=(pos[tri[0]]+pos[tri[1]]+pos[tri[2]])/3.
        if pants:
            if mean.y>1.055 or mean.y<.048 or absf(mean.x)>.18:continue
        elif absf(mean.x)>.159 or mean.y<.99 or mean.y>1.35:continue
        var polygon:Array[Vector3]=[]
        for k in 3:
            var a:=Vector3.ZERO
            var b:=Vector3.ZERO
            a[k]=1.
            b[(k+1)%3]=1.
            var d:=edge_distance(pos[tri[k]],kind)
            var e:=edge_distance(pos[tri[(k+1)%3]],kind)
            if d>=0.:polygon.append(a)
            if (d>=0.)!=(e>=0.):polygon.append(a.lerp(b,d/(d-e)))
        for fan in range(1,polygon.size()-1):
            for bary:Vector3 in [polygon[0],polygon[fan],polygon[fan+1]]:
                var p:=Vector3.ZERO
                var n:=Vector3.ZERO
                var totals:Dictionary={}
                for k in 3:
                    p+=pos[tri[k]]*bary[k]
                    n+=normals[tri[k]]*bary[k]
                    for t in stride:
                        var src:=tri[k]*stride+t
                        var w:=weights[src]*bary[k]
                        if w>.00001:totals[joints[src]]=totals.get(joints[src],0.)+w
                n=n.normalized()
                var keys:=totals.keys()
                keys.sort_custom(func(a,b):return totals[a]>totals[b])
                var ids:=PackedInt32Array()
                var ws:=PackedFloat32Array()
                ids.resize(8)
                ws.resize(8)
                var sum:=0.
                for i in mini(8,keys.size()):
                    ids[i]=keys[i]
                    ws[i]=totals[ids[i]]
                    sum+=ws[i]
                for i in 8:ws[i]/=sum
                var uv:=Vector2(.485+p.x*2.6,.31+(1.184-p.y)*3.)
                if bra or p.z<-.025:uv=Vector2(.14+p.x*.45,.65+p.y*.12)
                var radial:=Vector3(p.x,0.,p.z+.025).normalized()
                var point:=p+(radial*.68+n*.32)*(.010 if bra else .022)
                if not pants and p.z>.055:
                    # O tecido faz uma ponte sobre os detalhes finos do busto.
                    var dx:float=(absf(p.x)-.062)/.057
                    var dy:float=(p.y-1.199)/.046
                    var blend:=1.-smoothstep(.45,1.,sqrt(dx*dx+dy*dy))
                    var front:=.112-.014*dx*dx-.015*dy*dy+(.008 if not bra else 0.)
                    point.z=lerpf(point.z,maxf(point.z,front),blend)
                    var facing:=Vector3(.49*dx*signf(p.x),.65*dy,1.).normalized()
                    n=n.lerp(facing,blend).normalized()
                if pants:
                    var leg_center:=signf(p.x)*.087*(1.-smoothstep(.75,.96,p.y))
                    var out:=Vector3(p.x-leg_center,0.,p.z+.025).normalized()
                    var ease:=lerpf(.025,.017,smoothstep(.65,1.04,p.y))
                    point=p+(out*.50+n*.50)*ease
                    uv=Vector2(p.x*9.,(1.045-p.y)*7.)
                    if p.z<-.025:uv.x=1.-uv.x
                var key:=[point.snappedf(.000001),uv.snappedf(.000001),n.snappedf(.00001)]
                if not unique.has(key):
                    unique[key]=verts.size()
                    verts.append(point)
                    norms.append(n)
                    uv_list.append(uv)
                    bone_list.append_array(ids)
                    weight_list.append_array(ws)
                faces.append(unique[key])
    var arrays:=[]
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=verts
    arrays[Mesh.ARRAY_NORMAL]=norms
    arrays[Mesh.ARRAY_TEX_UV]=uv_list
    arrays[Mesh.ARRAY_BONES]=bone_list
    arrays[Mesh.ARRAY_WEIGHTS]=weight_list
    arrays[Mesh.ARRAY_INDEX]=faces
    if pants:arrays=preload("res://assets/buburosto_gusset.gd").rebuild(arrays)
    var result:=ArrayMesh.new()
    result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
    var fabric:=garment.mesh.surface_get_material(0) as StandardMaterial3D
    if pants:
        fabric=fabric.duplicate()
        var atlas:=fabric.albedo_texture.get_image()
        if atlas.is_compressed():atlas.decompress()
        var span:=atlas.get_width()/320.
        var swatch:=atlas.get_region(Rect2i(roundi(174*span),roundi(140*span),roundi(23*span),roundi(23*span)))
        var tile:=Image.create_empty(swatch.get_width()*2,swatch.get_height()*2,false,swatch.get_format())
        var size:=swatch.get_size()
        for y in 2:
            for x in 2:
                tile.blit_rect(swatch,Rect2i(Vector2i.ZERO,size),Vector2i(x,y)*size)
                swatch.flip_x()
            swatch.flip_y()
        tile.generate_mipmaps()
        fabric.albedo_texture=ImageTexture.create_from_image(tile)
        fabric.albedo_color=Color("#dbb8c8")
    result.surface_set_material(0,fabric)
    garment.mesh=result
    garment.skin=body.skin

func close_scalp(scene:Node)->void:
    # A malha facial de estúdio termina aberta onde começava o cabelo.
    var face:=scene.find_child("Rosto",true,false) as MeshInstance3D
    var head:=-1
    for i in face.skin.get_bind_count():
        if face.skin.get_bind_name(i)=="Bip001_Head":
            head=i
            break
    if head<0:return
    var surface:Array=face.mesh.surface_get_arrays(0)
    var points:PackedVector3Array=surface[Mesh.ARRAY_VERTEX]
    var indices:PackedInt32Array=surface[Mesh.ARRAY_INDEX]
    var counts:Dictionary={}
    var uv_at:Dictionary={}
    for f in range(0,indices.size(),3):
        for k in 3:
            var i:=indices[f+k]
            var a:=points[i].snappedf(.00001)
            var b:=points[indices[f+(k+1)%3]].snappedf(.00001)
            var edge:=[a,b] if a<b else [b,a]
            counts[edge]=counts.get(edge,0)+1
            uv_at[a]=surface[Mesh.ARRAY_TEX_UV][i]
    var adjacent:Dictionary={}
    for edge in counts:
        if counts[edge]!=1:continue
        for k in 2:
            if not adjacent.has(edge[k]):adjacent[edge[k]]=[]
            adjacent[edge[k]].append(edge[1-k])
    var start:=Vector3.ZERO
    for v:Vector3 in adjacent:
        if v.y>start.y:start=v
    var ring:Array[Vector3]=[]
    var current:=start
    while not current in ring:
        ring.append(current)
        var next:Vector3=start
        for v:Vector3 in adjacent[current]:
            if not v in ring:
                next=v
                break
        current=next
    if ring.size()<8:return
    # A importação divide as duas metades do rosto na costura mediana.
    var half:Array[Vector3]=[]
    var side:=signf(ring[1].x)
    for v in ring:
        if side*v.x<-.00001:break
        half.append(v)
        if half.size()>4 and absf(v.x)<.00002:break
    if half.size()>5:
        ring=half.duplicate()
        for k in range(half.size()-1,0,-1):
            if absf(half[k].x)>.00002:ring.append(half[k]*Vector3(-1,1,1))
    var pos:=PackedVector3Array()
    var normals:=PackedVector3Array()
    var tex:=PackedVector2Array()
    var bones:=PackedInt32Array()
    var weights:=PackedFloat32Array()
    var triangles:=PackedInt32Array()
    var center:=Vector3(0.,1.477,-.035)
    var rows:=12
    for row in rows+1:
        var angle:float=PI*.5*row/rows
        for k in ring.size():
            var v:=ring[k]
            var offset:=v-center
            var point:=center+offset*cos(angle)+Vector3(0.,.063,-.060)*sin(angle)
            pos.append(point)
            normals.append((point-center).normalized())
            tex.append(uv_at[start])
            bones.append_array(PackedInt32Array([head,0,0,0]))
            weights.append_array(PackedFloat32Array([1.,0.,0.,0.]))
            if row>=rows:continue
            var i:=row*ring.size()+k
            var j:=row*ring.size()+(k+1)%ring.size()
            triangles.append_array(PackedInt32Array([i,j,i+ring.size()]))
            if row<rows-1:triangles.append_array(PackedInt32Array([j,j+ring.size(),i+ring.size()]))
    for f in range(0,triangles.size(),3):
        var i:=triangles[f]
        var j:=triangles[f+1]
        var k:=triangles[f+2]
        if (pos[j]-pos[i]).cross(pos[k]-pos[i]).dot(normals[i])>0.:
            triangles[f+1]=k
            triangles[f+2]=j
    var a:=[]
    a.resize(Mesh.ARRAY_MAX)
    a[Mesh.ARRAY_VERTEX]=pos
    a[Mesh.ARRAY_NORMAL]=normals
    a[Mesh.ARRAY_TEX_UV]=tex
    a[Mesh.ARRAY_INDEX]=triangles
    a[Mesh.ARRAY_BONES]=bones
    a[Mesh.ARRAY_WEIGHTS]=weights
    var scalp:=MeshInstance3D.new()
    scalp.name="CouroCabeludo"
    var mesh:=ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
    var skin_color:=face.mesh.surface_get_material(0).duplicate() as StandardMaterial3D
    skin_color.cull_mode=BaseMaterial3D.CULL_DISABLED
    mesh.surface_set_material(0,skin_color)
    scalp.mesh=mesh
    scalp.skin=face.skin
    face.get_parent().add_child(scalp)
    scalp.owner=scene
    scalp.skeleton=face.skeleton

func add_pressure_shapes(node:MeshInstance3D)->void:
    # Per-side dent (N5): contact_left/right (pressao, ja existiam) mais
    # glute_shear_l/r (abrir lateral, delta so em x, mesmo envelope).
    # Centros/raios em espaco da malha, medidos na BUBUROSTO (PSD1-P1.2):
    # centroide da ndega (+-0.092, 0.910, -0.142); o centro autorado do
    # contato (+-0.084, 0.925, -0.133) fica a ~19 mm dele, dentro do volume.
    var source:=node.mesh as ArrayMesh
    var mesh:=ArrayMesh.new()
    mesh.blend_shape_mode=source.blend_shape_mode
    for k in source.get_blend_shape_count():mesh.add_blend_shape(source.get_blend_shape_name(k))
    for label_ in ["contact_left","contact_right","glute_shear_l","glute_shear_r"]:mesh.add_blend_shape(label_)
    for j in source.get_surface_count():
        var arrays:=source.surface_get_arrays(j)
        var points:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
        var shapes:=source.surface_get_blend_shape_arrays(j)
        for side:float in [-1.,1.]:
            var deltas:=PackedVector3Array()
            for v in points:
                var d:=(v-Vector3(side*.084,.925,-.133))/Vector3(.09,.125,.082)
                var weight:=1.-smoothstep(0.,1.,d.length())
                var delta:=Vector3(-side*.006,-.004,.029)*weight
                deltas.append(delta if mesh.blend_shape_mode==Mesh.BLEND_SHAPE_MODE_RELATIVE else v+delta)
            var shape:Array=[]
            shape.resize(Mesh.ARRAY_MAX)
            shape[Mesh.ARRAY_VERTEX]=deltas
            if arrays[Mesh.ARRAY_NORMAL]!=null:
                var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL].duplicate()
                if mesh.blend_shape_mode==Mesh.BLEND_SHAPE_MODE_RELATIVE:normals.fill(Vector3.ZERO)
                shape[Mesh.ARRAY_NORMAL]=normals
            if arrays[Mesh.ARRAY_TANGENT]!=null:
                var tangents:PackedFloat32Array=arrays[Mesh.ARRAY_TANGENT].duplicate()
                if mesh.blend_shape_mode==Mesh.BLEND_SHAPE_MODE_RELATIVE:tangents.fill(0.)
                shape[Mesh.ARRAY_TANGENT]=tangents
            shapes.append(shape)
        # Shear lateral da ndega: abrir = tecido para fora da linha media.
        # 12 mm a peso 1.0, mesmo centro/raios do contato.
        for side:float in [-1.,1.]:
            var deltas:=PackedVector3Array()
            for v in points:
                var d:=(v-Vector3(side*.084,.925,-.133))/Vector3(.09,.125,.082)
                var weight:=1.-smoothstep(0.,1.,d.length())
                var delta:=Vector3(side*.012,0.,0.)*weight
                deltas.append(delta if mesh.blend_shape_mode==Mesh.BLEND_SHAPE_MODE_RELATIVE else v+delta)
            var shape:Array=[]
            shape.resize(Mesh.ARRAY_MAX)
            shape[Mesh.ARRAY_VERTEX]=deltas
            if arrays[Mesh.ARRAY_NORMAL]!=null:
                var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL].duplicate()
                if mesh.blend_shape_mode==Mesh.BLEND_SHAPE_MODE_RELATIVE:normals.fill(Vector3.ZERO)
                shape[Mesh.ARRAY_NORMAL]=normals
            if arrays[Mesh.ARRAY_TANGENT]!=null:
                var tangents:PackedFloat32Array=arrays[Mesh.ARRAY_TANGENT].duplicate()
                if mesh.blend_shape_mode==Mesh.BLEND_SHAPE_MODE_RELATIVE:tangents.fill(0.)
                shape[Mesh.ARRAY_TANGENT]=tangents
            shapes.append(shape)
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,shapes,{},Piece.skin_and_attribute_flags(source,j))
        mesh.surface_set_material(j,source.surface_get_material(j))
    node.mesh=mesh

# Per-side dent (N5) para os seios, so no Corpo: pressao e shear por lado.
# Centroide em espaco da malha medido na BUBUROSTO (PSD1-P1.2, n=322/324):
# (+-0.063, 1.209, 0.087); raios = semi-eixos do AABB medido +~15% de margem
# (0.067, 0.043, 0.040). Pressao: 15 mm para dentro, em direcao ao ponto
# (0, 1.209, 0.020) da linha media do torax. Shear: 12 mm para fora.
func add_breast_shapes(node:MeshInstance3D)->void:
    var source:=node.mesh as ArrayMesh
    var mesh:=ArrayMesh.new()
    mesh.blend_shape_mode=source.blend_shape_mode
    for k in source.get_blend_shape_count():mesh.add_blend_shape(source.get_blend_shape_name(k))
    for label_ in ["breast_press_l","breast_press_r","breast_shear_l","breast_shear_r"]:mesh.add_blend_shape(label_)
    for j in source.get_surface_count():
        var arrays:=source.surface_get_arrays(j)
        var points:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
        var shapes:=source.surface_get_blend_shape_arrays(j)
        for side:float in [-1.,1.]:
            var deltas:=PackedVector3Array()
            for v in points:
                var d:=(v-Vector3(side*.063,1.209,.087))/Vector3(.067,.043,.040)
                var weight:=1.-smoothstep(0.,1.,d.length())
                var dir:=Vector3(-side*.063,0.,-.067).normalized()
                var delta:=dir*.015*weight
                deltas.append(delta if mesh.blend_shape_mode==Mesh.BLEND_SHAPE_MODE_RELATIVE else v+delta)
            var shape:Array=[]
            shape.resize(Mesh.ARRAY_MAX)
            shape[Mesh.ARRAY_VERTEX]=deltas
            if arrays[Mesh.ARRAY_NORMAL]!=null:
                var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL].duplicate()
                if mesh.blend_shape_mode==Mesh.BLEND_SHAPE_MODE_RELATIVE:normals.fill(Vector3.ZERO)
                shape[Mesh.ARRAY_NORMAL]=normals
            if arrays[Mesh.ARRAY_TANGENT]!=null:
                var tangents:PackedFloat32Array=arrays[Mesh.ARRAY_TANGENT].duplicate()
                if mesh.blend_shape_mode==Mesh.BLEND_SHAPE_MODE_RELATIVE:tangents.fill(0.)
                shape[Mesh.ARRAY_TANGENT]=tangents
            shapes.append(shape)
        for side:float in [-1.,1.]:
            var deltas:=PackedVector3Array()
            for v in points:
                var d:=(v-Vector3(side*.063,1.209,.087))/Vector3(.067,.043,.040)
                var weight:=1.-smoothstep(0.,1.,d.length())
                var delta:=Vector3(side*.012,0.,0.)*weight
                deltas.append(delta if mesh.blend_shape_mode==Mesh.BLEND_SHAPE_MODE_RELATIVE else v+delta)
            var shape:Array=[]
            shape.resize(Mesh.ARRAY_MAX)
            shape[Mesh.ARRAY_VERTEX]=deltas
            if arrays[Mesh.ARRAY_NORMAL]!=null:
                var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL].duplicate()
                if mesh.blend_shape_mode==Mesh.BLEND_SHAPE_MODE_RELATIVE:normals.fill(Vector3.ZERO)
                shape[Mesh.ARRAY_NORMAL]=normals
            if arrays[Mesh.ARRAY_TANGENT]!=null:
                var tangents:PackedFloat32Array=arrays[Mesh.ARRAY_TANGENT].duplicate()
                if mesh.blend_shape_mode==Mesh.BLEND_SHAPE_MODE_RELATIVE:tangents.fill(0.)
                shape[Mesh.ARRAY_TANGENT]=tangents
            shapes.append(shape)
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,shapes,{},Piece.skin_and_attribute_flags(source,j))
        mesh.surface_set_material(j,source.surface_get_material(j))
    node.mesh=mesh

func attach_hair(scene:Node)->void:
    # A standalone export may already carry the module and its skin.
    for child in scene.find_children("*","MeshInstance3D",true,false):
        if str(child.name).begins_with("hair11"):return
    var face:=scene.find_child("Rosto",true,false) as MeshInstance3D
    var head:=-1
    for k in face.skin.get_bind_count():
        if face.skin.get_bind_name(k)=="Bip001_Head":head=k
    if head<0:
        push_error("BUBUROSTO: vínculo facial ausente para hair11.002")
        return
    var document:=GLTFDocument.new()
    var state:=GLTFState.new()
    state.handle_binary_image=GLTFState.HANDLE_BINARY_EMBED_AS_UNCOMPRESSED
    if document.append_from_file("res://assets/hair11.glb",state)!=OK:
        push_error("Falha ao abrir o módulo hair11")
        return
    var source:ArrayMesh=state.get_meshes()[0].mesh.get_mesh()
    var hair:=MeshInstance3D.new()
    hair.name="hair11_002"
    var mesh:=ArrayMesh.new()
    for k in source.get_surface_count():
        var arrays:=source.surface_get_arrays(k)
        var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
        var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
        var fit:=Vector3(1.01,.958,1.025)
        var pivot:=Vector3(0.,1.488,-.025)
        for i in vertices.size():
            vertices[i]=pivot+(vertices[i]-pivot)*fit+Vector3(0.,-.023,.004)
            normals[i]=(normals[i]/fit).normalized()
        arrays[Mesh.ARRAY_VERTEX]=vertices
        arrays[Mesh.ARRAY_NORMAL]=normals
        var joints:=PackedInt32Array()
        var weights:=PackedFloat32Array()
        for i in vertices.size():
            joints.append_array([head,0,0,0])
            weights.append_array([1.,0.,0.,0.])
        arrays[Mesh.ARRAY_BONES]=joints
        arrays[Mesh.ARRAY_WEIGHTS]=weights
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
        mesh.surface_set_material(k,source.surface_get_material(k))
    hair.mesh=mesh
    hair.skin=face.skin
    face.get_parent().add_child(hair)
    hair.owner=scene
    hair.skeleton=face.skeleton

## O importador do Godot zera os morphs esparsos. O arquivo guarda o delta original.
func restore_morphs(node:MeshInstance3D,path:String)->void:
    var source:=node.mesh as ArrayMesh
    if source==null or source.get_surface_count()<1:return
    var file:=FileAccess.open(path,FileAccess.READ)
    if file==null:return
    if file.get_buffer(4).get_string_from_ascii()!="ROMF":return
    if file.get_16()!=2:return
    var shapes:=file.get_16()
    var vertices:=file.get_32()
    var base_arrays:Array=source.surface_get_arrays(0)
    var base:PackedVector3Array=base_arrays[Mesh.ARRAY_VERTEX]
    if base.size()!=vertices:return
    var lookup:Dictionary={}
    for v in vertices:
        var point:=Vector3(file.get_float(),file.get_float(),file.get_float())
        lookup["%.4f,%.4f,%.4f"%[point.x,point.y,point.z]]=v
    var order:=PackedInt32Array()
    order.resize(vertices)
    var missed:=0
    for v in vertices:
        var point:Vector3=base[v]
        var key:String="%.4f,%.4f,%.4f"%[point.x,point.y,point.z]
        if not lookup.has(key):
            missed+=1
            order[v]=-1
        else:order[v]=int(lookup[key])
    if missed>0:push_warning("BUBUROSTO %s: %d vértices sem morph correspondente"%[node.name,missed])
    var names:PackedStringArray=[]
    var deltas:Array=[]
    for i in shapes:
        var label:=file.get_buffer(file.get_16()).get_string_from_utf8()
        var raw:=PackedVector3Array()
        raw.resize(vertices)
        for v in vertices:raw[v]=Vector3(file.get_float(),file.get_float(),file.get_float())
        var points:=PackedVector3Array()
        points.resize(vertices)
        for v in vertices:
            var from:int=order[v]
            var delta:Vector3=raw[from] if from>=0 else Vector3.ZERO
            points[v]=base[v]+delta
        var shape:=[]
        shape.resize(Mesh.ARRAY_MAX)
        shape[Mesh.ARRAY_VERTEX]=points
        if base_arrays[Mesh.ARRAY_NORMAL]!=null:shape[Mesh.ARRAY_NORMAL]=base_arrays[Mesh.ARRAY_NORMAL]
        if base_arrays[Mesh.ARRAY_TANGENT]!=null:shape[Mesh.ARRAY_TANGENT]=base_arrays[Mesh.ARRAY_TANGENT]
        names.append(label)
        deltas.append(shape)
    var mesh:=ArrayMesh.new()
    mesh.blend_shape_mode=Mesh.BLEND_SHAPE_MODE_NORMALIZED
    for label in names:mesh.add_blend_shape(label)
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,base_arrays,deltas,{},Piece.skin_and_attribute_flags(source,0))
    if mesh.get_surface_count()<1:return
    mesh.surface_set_material(0,source.surface_get_material(0))
    node.mesh=mesh

