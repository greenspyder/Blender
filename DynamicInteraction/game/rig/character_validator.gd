extends RefCounted
## A instância deve estar na árvore. O adaptador e os binds só alteram esta instância.
const Profile=preload("res://rig/character_profile.gd")
const Muscle=preload("res://rig/active/muscle_profile.gd")
const Outfit=preload("res://cloth/outfit_profile.gd")

static func report()->Dictionary:
    return {"erros":PackedStringArray(),"avisos":PackedStringArray(),"recomendacoes":PackedStringArray(),"opcionais":PackedStringArray()}

static func prepare(model:Node3D,profile:Profile,deep:=false)->Dictionary:
    var result:=report()
    result.skeleton=null
    if model==null or profile==null or profile.character_id.strip_edges().is_empty():
        result.erros.append("Defina um identificador único e um modelo com raiz Node3D.")
        return result
    if not is_finite(profile.model_scale) or profile.model_scale<=0. or not profile.model_orientation_degrees.is_finite():
        result.erros.append("Corrija a escala positiva e a orientação finita do perfil.")
        return result
    model.transform=Transform3D(Basis.from_euler(profile.model_orientation_degrees*PI/180.).scaled(Vector3.ONE*profile.model_scale),Vector3.ZERO)*model.transform
    var skeletons:=model.find_children("*","Skeleton3D",true,false)
    if model is Skeleton3D:skeletons.push_front(model)
    var sk:Skeleton3D
    if not profile.skeleton_path.is_empty():sk=model.get_node_or_null(profile.skeleton_path) as Skeleton3D
    elif skeletons.size()==1:sk=skeletons.front()
    if sk==null:
        result.erros.append("Selecione o caminho do Skeleton3D correto no perfil.")
        return result
    if profile.bind_adapter!=null and not profile.validate(sk).is_empty():
        if not profile.bind_adapter.has_method("prepare") or not profile.bind_adapter.prepare(model,sk,profile):
            result.erros.append("O adaptador de bind é incompatível. Confira o modelo e o perfil selecionados.")
            return result
    attach_garments(model,sk,profile,result)
    var mount:=model.get_parent_node_3d()
    var frame:=mount.global_transform.affine_inverse()*sk.global_transform if mount!=null else sk.global_transform
    var scales:=frame.basis.get_scale()
    if not frame.is_finite() or frame.basis.determinant()<=0. or scales[scales.max_axis_index()]-scales[scales.min_axis_index()]>0.0001:
        result.erros.append("Aplique a escala não uniforme ou negativa da armature no Blender.")
        return result
    if not frame.is_equal_approx(Transform3D.IDENTITY):
        normalize_skin(model,sk,frame)
    result.erros.append_array(profile.validate(sk))
    for i in sk.get_bone_count():
        var rest:=sk.get_bone_rest(i)
        if not rest.is_finite() or rest.basis.determinant()<=0. or not rest.basis.get_scale().is_equal_approx(Vector3.ONE):
            result.erros.append("Aplique transformações de repouso válidas no osso "+sk.get_bone_name(i))
            break
    if not result.erros.is_empty():return result
    var ids:=profile.resolve(sk)
    var pelvis:=sk.get_bone_global_rest(ids.pelvis).origin
    var head:=sk.get_bone_global_rest(ids.head).origin
    var foot:=sk.get_bone_global_rest(ids.foot_l).origin
    if head.y<=pelvis.y or pelvis.y<=foot.y or head.y-foot.y<0.25 or head.y-foot.y>4.0:
        result.erros.append("Confira as unidades e os eixos. Use metros e coloque a cabeça acima da pelve e dos pés.")
    if not profile.muscle_settings is Muscle or not profile.muscle_settings.valid():
        result.erros.append("Atribua um perfil muscular válido com raios, forças e torques positivos.")
    for pair in [profile.knee_limit,profile.elbow_limit]:
        if not pair.is_finite() or pair.x<0. or pair.y<=pair.x or pair.y>=180.:
            result.erros.append("Revise os ângulos mínimo e máximo de joelhos e cotovelos.")
            break
    for limits in [profile.pelvis_limit,profile.lumbar_limit,profile.chest_limit,profile.head_limit,profile.hip_limit,profile.ankle_limit]:
        if not limits.is_finite() or limits[limits.min_axis_index()]<0. or limits[limits.max_axis_index()]>=180.:
            result.erros.append("Corrija os limites de rotação por eixo no perfil.")
            break
    for side in ["l","r"]:
        if not profile.sole_for(side).is_finite() or profile.sole_half_length<=0. or profile.sole_half_width<=0.:
            result.erros.append("Corrija o ponto de contato e as dimensões do colisor do pé "+side)
    for role in profile.reference_angles:
        if not ids.has(role) or not profile.reference_angles[role] is Vector3 or not profile.reference_angles[role].is_finite():
            result.erros.append("Revise os ângulos de referência do papel "+str(role))
    for role in profile.collider_boxes:
        var box=profile.collider_boxes[role]
        if not ids.has(role) or not box is Vector3 or not box.is_finite() or box[box.min_axis_index()]<=0.:
            result.erros.append("Revise as dimensões do colisor de "+str(role))
    if deep:inspect_meshes(model,sk,profile,result)
    result.skeleton=sk
    return result

static func normalize_skin(model:Node3D,sk:Skeleton3D,frame:Transform3D)->void:
    var old:Array[Transform3D]=[]
    var canonical:Array[Transform3D]=[]
    for i in sk.get_bone_count():
        var rest:=sk.get_bone_global_rest(i)
        old.append(rest)
        canonical.append((frame*rest).orthonormalized())
    var changed:Dictionary={}
    for node:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
        if node.skin==null or node.get_node_or_null(node.skeleton)!=sk:continue
        var source:=node.skin
        if not changed.has(source):
            var copy:=source.duplicate() as Skin
            for j in source.get_bind_count():
                var id:=sk.find_bone(source.get_bind_name(j)) if source.get_bind_name(j)!=&"" else source.get_bind_bone(j)
                if id>=0 and id<old.size():copy.set_bind_pose(j,canonical[id].affine_inverse()*frame*old[id]*source.get_bind_pose(j))
            changed[source]=copy
        node.skin=changed[source]
    var children:Dictionary={}
    for child in sk.get_children():
        if child is Node3D:children[child]=child.global_transform
    sk.global_transform=sk.global_transform*frame.affine_inverse()
    for child in children:child.global_transform=children[child]
    for i in sk.get_bone_count():
        var parent:=sk.get_bone_parent(i)
        sk.set_bone_rest(i,canonical[i] if parent<0 else canonical[parent].affine_inverse()*canonical[i])
    sk.reset_bone_poses()

static func attach_garments(model:Node3D,sk:Skeleton3D,profile:Profile,result:Dictionary)->void:
    for asset in profile.garment_models:
        if asset==null:
            result.erros.append("Selecione a cena das peças adicionais.")
            continue
        var clothes=asset.instantiate()
        model.add_child(clothes)
        var parts=clothes.find_children("*","MeshInstance3D",true,false)
        for node:MeshInstance3D in parts:
            var source:=node.get_node_or_null(node.skeleton) as Skeleton3D
            if source==null or node.skin==null:
                result.erros.append("Exporte a peça com skin · "+str(node.name))
                continue
            var matches:=true
            var binds:=node.skin.duplicate() as Skin
            for i in node.skin.get_bind_count():
                var bone:=str(node.skin.get_bind_name(i))
                var a:=source.find_bone(bone)
                var b:=sk.find_bone(bone)
                if a<0 or b<0 or not source.get_bone_global_rest(a).origin.is_equal_approx(sk.get_bone_global_rest(b).origin):
                    matches=false
                    break
                binds.set_bind_pose(i,sk.get_bone_global_rest(b).affine_inverse()*source.get_bone_global_rest(a)*node.skin.get_bind_pose(i))
            if not matches:
                result.erros.append("Exporte a peça sobre o rig e a pose de bind do personagem · "+str(node.name))
                continue
            node.skin=binds
            node.reparent(sk,true)
            node.skeleton=node.get_path_to(sk)
        clothes.free()

static func inspect_meshes(model:Node3D,sk:Skeleton3D,profile:Profile,result:Dictionary)->void:
    var meshes:Dictionary={}
    var materials:Dictionary={}
    for node:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
        if node.mesh==null:continue
        meshes[str(node.name)]=node
        if node.skin!=null and node.get_node_or_null(node.skeleton)!=sk:
            result.erros.append("Ligue a malha %s ao esqueleto selecionado."%node.name)
        for s in node.mesh.get_surface_count():
            var mat:=node.get_active_material(s)
            if mat==null:result.avisos.append("Atribua material a %s, superfície %d."%[node.name,s])
            else:
                materials[str(node.name)+"/"+mat.resource_name]=mat
            if node.skin!=null and node.mesh is ArrayMesh:
                validate_weights(node,s,sk,result)
    if not meshes.has(profile.mesh_roles.get("skin","")):result.erros.append("Associe a malha corporal existente ao papel skin.")
    for slot in profile.textured_materials:
        for name_ in profile.textured_materials[slot]:
            var mat=materials.get(str(slot)+"/"+str(name_))
            if not mat is BaseMaterial3D or mat.albedo_texture==null:
                result.erros.append("Reimporte a textura de cor de %s/%s e confira o nome do material."%[slot,name_])
    for outfit in profile.outfits:
        if not outfit is Outfit or not outfit.compatible(profile.character_id,meshes):
            result.erros.append("Associe um figurino compatível com este personagem, suas malhas e zonas de apoio.")
    var layer_ids:Dictionary={}
    for layer in profile.layers:
        if not layer is Outfit.Piece or not layer.valid() or layer_ids.has(layer.id):
            result.erros.append("Revise o identificador e os parâmetros da camada de vestuário.")
            continue
        layer_ids[layer.id]=true
        for slot in layer.meshes:
            if not meshes.has(slot):result.erros.append("Associe a camada a uma malha existente · "+slot)
    for role in profile.optional_bones:
        if sk.find_bone(profile.optional_bones[role])<0:result.opcionais.append("Osso opcional ausente · "+str(role))
    for channel in ["smile","blink_l","blink_r","brows","jaw","gaze","emotion"]:
        if not profile.facial_channels.has(channel):result.opcionais.append("Canal facial indisponível · "+channel)
        for target in profile.facial_channels.get(channel,[]):
            var path:=str(target)
            if path.begins_with("@"):
                if sk.find_bone(path.substr(1))<0:result.avisos.append("Confira o osso facial "+path)
            else:
                var node:MeshInstance3D=meshes.get(path.get_slice("/",0))
                if node==null or node.find_blend_shape_by_name(path.get_slice("/",1))<0:result.avisos.append("Corrija o alvo facial "+path)
    for part in profile.hair_parts:
        if not meshes.has(part):result.avisos.append("Confira a malha do cabelo "+part)
    if not profile.hair_parts.is_empty() and not profile.bones.has(profile.hair_attachment):
        result.avisos.append("Associe o cabelo a um papel anatômico existente.")
    for bone in profile.hair_auxiliary_bones:
        if sk.find_bone(bone)<0:result.avisos.append("Confira o osso auxiliar do cabelo "+bone)
    result.avisos.append_array(profile.source_warnings)
    if profile.thumbnail==null:result.recomendacoes.append("Capture um retrato do modelo para o seletor.")

static func validate_weights(node:MeshInstance3D,surface:int,sk:Skeleton3D,result:Dictionary)->void:
    var skin:=node.skin
    for i in skin.get_bind_count():
        var bone:=sk.find_bone(skin.get_bind_name(i)) if skin.get_bind_name(i)!=&"" else skin.get_bind_bone(i)
        if bone<0 or bone>=sk.get_bone_count() or not skin.get_bind_pose(i).is_finite():
            result.erros.append("Corrija o bind %d da malha %s."%[i,node.name])
            return
    var a:=node.mesh.surface_get_arrays(surface)
    var vertices:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
    var weights=a[Mesh.ARRAY_WEIGHTS]
    var joints=a[Mesh.ARRAY_BONES]
    if weights==null or joints==null or vertices.is_empty() or weights.size()!=joints.size() or weights.size() not in [vertices.size()*4,vertices.size()*8]:
        result.erros.append("Exporte quatro ou oito influências por vértice em "+str(node.name))
        return
    var stride:int=weights.size()/vertices.size()
    for v in vertices.size():
        var sum:=0.
        for j in range(v*stride,(v+1)*stride):
            var w:float=weights[j]
            if not is_finite(w) or w<0. or (w>0. and (joints[j]<0 or joints[j]>=skin.get_bind_count())):
                result.erros.append("Corrija os índices e os pesos do vértice %d em %s."%[v,node.name])
                return
            sum+=w
        if absf(sum-1.)>.015:
            result.erros.append("Normalize os pesos do vértice %d em %s."%[v,node.name])
            return
