extends SceneTree

func _initialize()->void:call_deferred("run")

func run()->void:
    var model:=preload("res://assets/buburosto.glb").instantiate()
    root.add_child(model)
    var skin:Skeleton3D=model.find_children("*","Skeleton3D",true,false)[0]
    var hair:=model.find_child("hair11*",true,false) as MeshInstance3D
    if not hair:quit(1);return
    var picker:=preload("res://direct/surface_picker.gd").new()
    picker.skeleton=skin
    picker.register(hair,0)
    var s:Dictionary=picker.surfaces[0]
    var idx:=skin.find_bone("Bip001_Head")
    var neck:=skin.find_bone("neck_x")
    picker.update_surface(s)
    var start:Transform3D=skin.global_transform*skin.get_bone_global_pose(idx)
    var reference:=PackedVector3Array()
    for i in range(0,s.vertices.size(),20):
        reference.append(start.affine_inverse()*picker.vertex(s,i))
    skin.set_bone_pose_rotation(neck,skin.get_bone_pose_rotation(neck)*Quaternion(Vector3.RIGHT,.27))
    skin.set_bone_pose_rotation(idx,skin.get_bone_pose_rotation(idx)*Quaternion(Vector3.UP,.63))
    var pose:Transform3D=skin.global_transform*skin.get_bone_global_pose(idx)
    picker.update_surface(s)
    var error:=0.
    for k in reference.size():
        error=maxf(error,(pose*reference[k]).distance_to(picker.vertex(s,k*20)))
    var mat:=hair.mesh.surface_get_material(0) as StandardMaterial3D
    var texture:=mat.albedo_texture
    var valid:bool=s.indices.size()==29535 and texture!=null and texture.get_width()==256 and start.basis.x.distance_to(pose.basis.x)>.1 and error<.0001
    print("hair11 · triângulos ",s.indices.size()/3," · textura ",texture.get_size()," · erro após girar cabeça e pescoço ",error," m")
    model.free()
    quit(int(not valid))
