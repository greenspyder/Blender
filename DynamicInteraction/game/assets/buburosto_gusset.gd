extends RefCounted
## Molde local da entreperna. Mantém as pernas, o cós e os atributos externos de autoria.
## A superfície derivada do corpo continha uma ilha interna e pregas fechadas sem saída.
static func rebuild(src:Array)->Array:
    var p:PackedVector3Array=src[Mesh.ARRAY_VERTEX]
    var indices:PackedInt32Array=src[Mesh.ARRAY_INDEX]
    var kept:=PackedInt32Array()
    var removed:Dictionary={}
    for i in range(0,indices.size(),3):
        var mid:Vector3=(p[indices[i]]+p[indices[i+1]]+p[indices[i+2]])/3.
        if absf(mid.x)<.046 and mid.y>.82 and mid.y<.965 and absf(mid.z+.022)<.105:
            for k in 3:
                var a:=p[indices[i+k]].snappedf(.00001)
                var b:=p[indices[i+(k+1)%3]].snappedf(.00001)
                removed[[a,b]]=true
                removed[[b,a]]=true
        else:
            kept.append_array(indices.slice(i,i+3))
    var border:Dictionary={}
    var seam:=[]
    for i in range(0,kept.size(),3):
        for k in 3:
            var a:=kept[i+k]
            var b:=kept[i+(k+1)%3]
            var ka:=p[a].snappedf(.00001)
            var kb:=p[b].snappedf(.00001)
            if ka==kb or not removed.has([ka,kb]):continue
            border[ka]=a
            border[kb]=b
            seam.append([kb,ka])
    if border.size()<3:
        push_error("Não foi possível localizar a costura da calça")
        return src
    var vertices:=PackedVector3Array()
    var normals:=PackedVector3Array()
    var uv:=PackedVector2Array()
    var joints:=PackedInt32Array()
    var weights:=PackedFloat32Array()
    var remap:Dictionary={}
    for i in kept.size():
        var old:=kept[i]
        if not remap.has(old):
            remap[old]=vertices.size()
            vertices.append(p[old])
            normals.append(src[Mesh.ARRAY_NORMAL][old])
            uv.append(src[Mesh.ARRAY_TEX_UV][old])
            joints.append_array(src[Mesh.ARRAY_BONES].slice(old*8,old*8+8))
            weights.append_array(src[Mesh.ARRAY_WEIGHTS].slice(old*8,old*8+8))
        kept[i]=remap[old]
    var last:Dictionary={}
    for key in border:last[key]=remap[border[key]]
    # Parametriza a faixa ao redor do quadril. Cada ponto novo interpola as
    # bordas externas na mesma seção, inclusive os pesos dos dois membros.
    for layer in range(1,5):
        var t:=float(layer)/4.
        var current:Dictionary={}
        for key:Vector3 in border:
            if layer==4 and not current.is_empty():
                current[key]=current.values()[0]
                continue
            var theta:=angle(key)*(1.-t)
            var x:=key.x*(1.-t)
            var radius:=0.
            var total:=0.
            var blend:Dictionary={}
            for edge:Vector3 in border:
                var diff:=Vector2((angle(edge)-theta)*.12,(edge.x-x)*.85)
                var w:=1./pow(.0001+diff.length_squared(),1.6)
                radius+=w*Vector2(edge.z+.022,.952-edge.y).length()
                total+=w
                var id:int=border[edge]
                for n in 8:
                    var bone:int=src[Mesh.ARRAY_BONES][id*8+n]
                    var weight:float=src[Mesh.ARRAY_WEIGHTS][id*8+n]
                    if weight>0.:blend[bone]=float(blend.get(bone,0.))+weight*w
            radius/=total
            var v:=Vector3(x,.952-cos(theta)*radius,-.022+sin(theta)*radius)
            current[key]=vertices.size()
            vertices.append(v)
            normals.append(Vector3(0.,-cos(theta),sin(theta)))
            uv.append(Vector2(1.-x*9. if v.z<-.025 else x*9.,(1.045-v.y)*7.))
            var ranked:=blend.keys()
            ranked.sort_custom(func(a,b):return blend[a]>blend[b])
            var used:=0.
            for n in mini(8,ranked.size()):used+=float(blend[ranked[n]])
            for n in 8:
                joints.append(ranked[n] if n<ranked.size() else 0)
                weights.append(float(blend[ranked[n]])/used if n<ranked.size() else 0.)
        for edge in seam:
            var a:int=last[edge[0]]
            var b:int=last[edge[1]]
            var c:int=current[edge[0]]
            var d:int=current[edge[1]]
            kept.append_array(PackedInt32Array([a,b,c]))
            if c!=d:kept.append_array(PackedInt32Array([b,d,c]))
        last=current
    var result:=src.duplicate()
    result[Mesh.ARRAY_VERTEX]=vertices
    result[Mesh.ARRAY_NORMAL]=normals
    result[Mesh.ARRAY_TEX_UV]=uv
    result[Mesh.ARRAY_INDEX]=kept
    result[Mesh.ARRAY_BONES]=joints
    result[Mesh.ARRAY_WEIGHTS]=weights
    return result

static func angle(p:Vector3)->float:
    return atan2(p.z+.022,.952-p.y)
