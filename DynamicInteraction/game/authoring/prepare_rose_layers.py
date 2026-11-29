"""Rosé. Recebe ROSE_Clipes.blend, a base de 16 ossos do Godot e o destino GLB."""
from pathlib import Path
import sys
import bpy
import bmesh
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
from mathutils.geometry import barycentric_transform

def prepare(source, rig_glb, output):
    bpy.ops.wm.open_mainfile(filepath=str(source),use_scripts=False)
    source_piece=next(o for o in bpy.data.objects if o.name.startswith("Calcinha •"))
    panty_mesh=source_piece.data.copy()
    # Mesmo referencial de tools/build_full.py que produziu a malha corporal.
    origin=Matrix.Scale(.14,4) @ Matrix.Translation(Vector((-31.594,-2.20,6.69)))
    panty_mesh.transform(origin @ source_piece.matrix_world, shape_keys=True)
    target=bpy.data.scenes.new("Camadas_Rose")
    bpy.context.window.scene=target
    bpy.ops.import_scene.gltf(filepath=str(rig_glb))
    imported=list(target.objects)
    rig=next(o for o in imported if o.type=="ARMATURE")
    body=next(o for o in imported if o.name=="Body")
    dress=next(o for o in imported if o.name=="Dress")
    # Espaço comum aos binds de jogo e às peças. A malha do vestido dá a forma das alças.
    bra_mesh=dress.data.copy()
    bra_mesh.transform(dress.matrix_world,shape_keys=True)
    bra=bpy.data.objects.new("SutiaRose",bra_mesh)
    target.collection.objects.link(bra)
    if bra_mesh.shape_keys:bra.shape_key_clear()
    bm=bmesh.new()
    bm.from_mesh(bra_mesh)
    bmesh.ops.bisect_plane(bm,geom=[*bm.verts,*bm.edges,*bm.faces],plane_co=(0,0,1.42),
                           plane_no=(0,0,1),dist=1e-6,clear_inner=True)
    for v in bm.verts:
        v.co.x*=.975
        v.co.y*=.975
    bm.to_mesh(bra_mesh)
    bm.free()
    panty=bpy.data.objects.new("CalcinhaRose",panty_mesh)
    target.collection.objects.link(panty)
    body.data.calc_loop_triangles()
    points=[body.matrix_world @ v.co for v in body.data.vertices]
    triangles=[tuple(tri.vertices) for tri in body.data.loop_triangles]
    skin_surface=BVHTree.FromPolygons(points,triangles,all_triangles=True)
    all_bones=set(rig.data.bones.keys())
    for part in (panty,bra):
        part.vertex_groups.clear()
        for vert in part.data.vertices:
            position,_,index,_=skin_surface.find_nearest(vert.co)
            ids=triangles[index]
            coords=[points[i] for i in ids]
            shares=barycentric_transform(position,*coords,Vector((1,0,0)),Vector((0,1,0)),Vector((0,0,1)))
            influences={}
            for i,share in zip(ids,shares):
                for entry in body.data.vertices[i].groups:
                    name=body.vertex_groups[entry.group].name
                    if name in all_bones:
                        influences[name]=influences.get(name,0.)+max(0.,share)*entry.weight
            ordered=sorted(influences.items(), key=lambda pair:-pair[1])[:8]
            total=sum(w for _,w in ordered)
            if total<=0:raise ValueError(f"Sem bind corporal em {part.name} {vert.index}")
            for name,weight in ordered:
                if weight<=0.:continue
                group=part.vertex_groups.get(name) or part.vertex_groups.new(name=name)
                group.add([vert.index],weight/total,"REPLACE")
        part.parent=rig
        part.matrix_world=Matrix.Identity(4)
        part.modifiers.new("Rig corporal","ARMATURE").object=rig
    for obj in imported:
        if obj!=rig:
            for collection in list(obj.users_collection):collection.objects.unlink(obj)
    rig.parent=None
    rig.matrix_world=Matrix.Identity(4)
    bpy.ops.object.select_all(action="SELECT")
    # Os nós do material preto e a renda de autoria acompanham a calcinha.
    bpy.ops.export_scene.gltf(filepath=str(output),use_active_scene=True,export_animations=False,
                              export_morph=False,export_skins=True,export_influence_nb=8)
    print("Camadas da Rosé:", [(p.name,len(p.data.vertices)) for p in (panty,bra)])

if __name__=="__main__":
    args=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else sys.argv[1:]
    prepare(*(Path(arg).resolve() for arg in args))
