extends Resource
## Padrão em coordenadas de bind da malha compatível. Distâncias físicas em comprimentos de perna.
const Fabric=preload("res://cloth/material_profile.gd")
@export var id:String
@export var label:String
@export var enabled_by_default:=false
@export var meshes:PackedStringArray
@export var replacements:Dictionary={}
@export var fabric:Fabric
@export var support_band:=Vector2(1.,1.15)
@export var cell_width:=Vector3(.18,.15,.12)
@export var travel:=.052
@export var support_travel:=.009
@export var loose_spring:=90.
@export_range(0.,1.) var authored_rest:=.28
## Contact proxy for detached cloth. LEG_SLEEVE uses the fitted leg geometry at detachment.
enum SkinContact { CAPSULE, LEG_SLEEVE, HULL_26 }
@export var loose_contact: SkinContact = SkinContact.CAPSULE
@export var collider_roles:PackedStringArray
@export var extra_length:=0.
@export var flare:=0.
@export var tint:=Color.WHITE

func free_weight(point:Vector3)->float:
    return 1.-smoothstep(support_band.x,support_band.y,point.y)

func cut(point:Vector3)->Vector3:
    var w:=free_weight(point)
    return Vector3(point.x*(1.+flare*w),point.y-extra_length*w,point.z*(1.+flare*w))

func valid()->bool:
    return not id.is_empty() and not meshes.is_empty() and support_band.y>support_band.x and cell_width[cell_width.min_axis_index()]>.045 and support_travel>0. and travel>=support_travel and travel<=.15 and loose_spring>0. and (fabric==null or fabric.valid())

static func skin_and_attribute_flags(mesh:ArrayMesh,index:int)->int:
    var format:=mesh.surface_get_format(index)
    var custom:=((1<<Mesh.ARRAY_COMPRESS_FLAGS_BASE)-1) & ~((1<<Mesh.ARRAY_FORMAT_CUSTOM_BASE)-1)
    return format & (custom | Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)

func variant(source:ArrayMesh)->ArrayMesh:
    if extra_length==0. and flare==0. and tint==Color.WHITE:return source
    var mesh:=ArrayMesh.new()
    mesh.blend_shape_mode=source.blend_shape_mode
    for j in source.get_blend_shape_count():mesh.add_blend_shape(source.get_blend_shape_name(j))
    for j in source.get_surface_count():
        var arrays:=source.surface_get_arrays(j)
        var verts:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
        var shapes:=source.surface_get_blend_shape_arrays(j)
        for shape in shapes:
            var morph:PackedVector3Array=shape[Mesh.ARRAY_VERTEX]
            for i in morph.size():
                morph[i]=cut(verts[i]+morph[i])-cut(verts[i]) if mesh.blend_shape_mode==Mesh.BLEND_SHAPE_MODE_RELATIVE else cut(morph[i])
            shape[Mesh.ARRAY_VERTEX]=morph
        for i in verts.size():verts[i]=cut(verts[i])
        arrays[Mesh.ARRAY_VERTEX]=verts
        mesh.add_surface_from_arrays(source.surface_get_primitive_type(j),arrays,shapes,{},skin_and_attribute_flags(source,j))
        var mat:=source.surface_get_material(j)
        if mat is BaseMaterial3D and tint!=Color.WHITE:
            mat=mat.duplicate()
            mat.albedo_color*=tint
        mesh.surface_set_material(j,mat)
        mesh.surface_set_name(j,source.surface_get_name(j))
    return mesh
