extends SceneTree
const Game=preload("res://gameplay/main.tscn")
var errors:=PackedStringArray()
func _initialize()->void:call_deferred("run")
func check(ok:bool,msg:String)->void:
    if not ok:errors.append(msg)
func ticks(n:int)->void:
    for i in n:await physics_frame

func garment_motion(worn)->Vector2:
    worn.render()
    var square:=0.
    var largest:=0.
    var count_:=0
    for record in worn.records:
        var vertices:PackedVector3Array=record.surface.node.mesh.surface_get_arrays(record.surface.surface_index)[Mesh.ARRAY_VERTEX]
        for i in vertices.size():
            var bind:Vector3=record.arrays[Mesh.ARRAY_VERTEX][i]
            if record.piece.free_weight(bind)<.85:continue
            var move:=vertices[i].distance_to(bind)
            square+=move*move;largest=maxf(largest,move);count_+=1
    return Vector2(sqrt(square/maxi(count_,1)),largest)

func run()->void:
    var game=Game.instantiate()
    root.add_child(game)
    current_scene=game
    await ticks(30)
    # O figurino arquivado `passeio` e da Rose (compatible_characters
    # ["rose"], meshes Dress/Shorts em rig121.glb); sem selecionar, a
    # suite rodava no inicial (BUBUROSTO) e reprovava 2 asserts de
    # corte/superficie que na Rose medem certos (changed 2, picker
    # 69=69). Sem rig121 (sparse) falhar nomeado, nunca em outra.
    if str(game.profile.character_id)!="rose":
        check(game.select_character("rose"),"entra na Rose")
        await ticks(30)
        game=current_scene
        await ticks(200)
    check(game!=null and str(game.profile.character_id)=="rose","a suite roda na Rose, nunca silenciosamente em outra")
    if game==null or str(game.profile.character_id)!="rose":
        print("Figurinos e malha · ",errors)
        quit(1)
        return
    var cloth=game.cloth
    cloth.set_layer_enabled("short",true)
    cloth.set_layer_enabled("blusa",true)
    cloth.set_quality(0)
    var original:String=cloth.default_outfit
    check(cloth.set_outfit(original),"figurino original instalado")
    var accessory=cloth.accessory.solver
    cloth.set_accessory_enabled(false)
    var fixed:PackedVector3Array=accessory.position.duplicate()
    game.select_base(4)
    await ticks(230)
    var reference:Dictionary={}
    for record in cloth.worn.records:
        var slot:=str(record.surface.node.name)+str(record.surface.surface_index)
        reference[slot]=record.arrays[Mesh.ARRAY_VERTEX]
    var economical:int=cloth.worn.grid_count
    check(not cloth.set_outfit("inexistente") and cloth.outfit_id==original,"troca inválida atômica")
    check(not cloth.outfits.has("passeio"),"túnica ausente do catálogo")
    # O recurso arquivado ainda exercita substituição do corte em catálogo de teste.
    cloth.outfits["passeio"]=load("res://cloth/outfits/passeio.tres")
    check(cloth.set_outfit("passeio"),"troca de conjunto")
    var description:Dictionary=cloth.wardrobe_state()
    check(description.active=="passeio" and description.outfits.passeio.pieces[0].fabric.has("bend"),"perfil de peça consultável")
    var changed:Dictionary={}
    for record in cloth.worn.records:
        var slot:=str(record.surface.node.name)+str(record.surface.surface_index)
        if record.arrays[Mesh.ARRAY_VERTEX]!=reference[slot]:changed[record.piece.id]=true
        var authored:ArrayMesh=cloth.sources[str(record.surface.node.name)]
        var index:int=record.surface.surface_index
        var original_arrays:=authored.surface_get_arrays(index)
        var drawn:Array=record.surface.node.mesh.surface_get_arrays(index)
        for channel in [Mesh.ARRAY_TEX_UV,Mesh.ARRAY_TEX_UV2,Mesh.ARRAY_INDEX,Mesh.ARRAY_BONES,Mesh.ARRAY_WEIGHTS]:
            check(original_arrays[channel]==drawn[channel],"integridade do canal %d · %s"%[channel,slot])
        var mat=record.surface.node.mesh.surface_get_material(index)
        var source_mat=authored.surface_get_material(index)
        if mat is BaseMaterial3D and source_mat is BaseMaterial3D:
            check(mat.albedo_texture==source_mat.albedo_texture,"textura de autoria "+slot)
    check(changed.size()==2,"duas peças mudaram de corte")
    cloth.set_quality(2)
    check(cloth.worn.grid_count>economical,"densidade dos níveis de qualidade")
    check(cloth.accessory.solver==accessory and fixed==accessory.position,"acessório suspenso preservado")
    var prior_count:int=cloth.wardrobe_picker.surfaces.size()
    check(cloth.set_outfit(original),"retorno ao original")
    for record in cloth.worn.records:
        var slot:=str(record.surface.node.name)+str(record.surface.surface_index)
        check(record.arrays[Mesh.ARRAY_VERTEX]==reference[slot],"padrão restaurado "+slot)
    check(cloth.wardrobe_picker.surfaces.size()==prior_count,"superfícies de seleção sem duplicação")
    cloth.set_quality(0)
    var samples:=[]
    for material in [0,3]:
        game.select_base(0)
        await ticks(190)
        cloth.set_profile(cloth.Profile.preset(material))
        cloth.worn.reset()
        game.select_base(4)
        var mean:=0.
        var peak:=0.
        for i in 240:
            await physics_frame
            if i%12==0:
                var m:=garment_motion(cloth.worn)
                mean+=m.x/20.;peak=maxf(peak,m.y)
        samples.append(mean)
        print("Material %d · malha nas áreas soltas RMS %.3f mm · pico %.3f mm"%[material,1000.*mean,1000.*peak])
        check(mean>.002 and peak<.08,"caimento mensurável e limitado")
    check(absf(samples[0]-samples[1])>.0002,"resposta dos materiais")
    cloth.set_accessory_enabled(true)
    await ticks(12)
    check(accessory==cloth.accessory.solver and accessory.position.size()==88,"retomada do acessório")
    print("Figurinos e malha · ",errors)
    game.free()
    quit(0 if errors.is_empty() else 1)
