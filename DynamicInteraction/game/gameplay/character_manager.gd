extends RefCounted
## Prepara uma instância de cada vez. A cena atual continua jogável em caso de falha.
const Validator=preload("res://rig/character_validator.gd")
var capabilities:Dictionary={}
var last_errors:=PackedStringArray()

func prepare(mount:Node3D,profile:Resource)->Dictionary:
    last_errors.clear()
    if not profile is Validator.Profile or not profile.has_model():
        last_errors.append("Selecione um modelo existente no perfil.")
        return {}
    var asset:PackedScene=profile.model
    if asset==null:
        last_errors.append("O arquivo do modelo precisa ser uma cena 3D.")
        return {}
    var instance=asset.instantiate()
    if not instance is Node3D:
        last_errors.append("Exporte o modelo com raiz Node3D.")
        if instance!=null:instance.free()
        return {}
    mount.add_child(instance)
    var result:=Validator.prepare(instance,profile,true)
    if not result.erros.is_empty():
        last_errors=result.erros
        instance.free()
        return {}
    return {"model":instance,"skeleton":result.skeleton,"profile":profile}

func initial(mount:Node3D,catalog:Dictionary,desired:String,default_profile:Resource)->Dictionary:
    var candidates:Array=[catalog.get(desired),default_profile]
    candidates.append_array(catalog.values())
    var attempted:Dictionary={}
    for candidate in candidates:
        if candidate==null or attempted.has(candidate) or candidate.get("deprecated"):continue
        attempted[candidate]=true
        var prepared:=prepare(mount,candidate)
        if not prepared.is_empty():return prepared
    return {}

func switch_to(game,id:String)->bool:
    if game.next_character!="" or game.get_tree().current_scene!=game:return false
    var catalog:Dictionary=game.character_catalog.entries()
    if not catalog.has(id) or catalog[id].get("deprecated"):return false
    if id==game.profile.character_id:return true
    var prepared:=prepare(game.get_node("Model"),catalog[id])
    if prepared.is_empty():return false
    var scene:=load(game.scene_file_path) as PackedScene
    if scene==null:
        prepared.model.free()
        return false
    var next=scene.instantiate()
    next.character_catalog=game.character_catalog
    prepared.model.reparent(next.get_node("Model"),false)
    next.prepared_character=prepared
    game.next_character=id
    game.save_preferences()
    var error:Error=game.get_tree().change_scene_to_node(next)
    if error==OK:return true
    next.free()
    game.next_character=""
    game.save_preferences()
    return false
