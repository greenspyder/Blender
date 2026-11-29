extends SceneTree
const Validator=preload("res://rig/character_validator.gd")

func _initialize()->void:call_deferred("run")

func run()->void:
    var paths:=OS.get_cmdline_user_args()
    if paths.is_empty():
        for profile in load("res://gameplay/ui/characters.tres").characters:paths.append(profile.resource_path)
    var failed:=false
    var ids:Dictionary={}
    for path in paths:
        var profile=load(path)
        var result:=Validator.report()
        if not profile is Validator.Profile or profile.model==null:
            result.erros.append("Selecione um Character Profile com modelo 3D.")
        else:
            if ids.has(profile.character_id):result.erros.append("Use um identificador único no catálogo.")
            ids[profile.character_id]=true
            var model=profile.model.instantiate()
            if model is Node3D:
                root.add_child(model)
                var inspected:=Validator.prepare(model,profile,true)
                for level in result:result[level].append_array(inspected[level])
            else:result.erros.append("Exporte o modelo com raiz Node3D.")
            model.free()
        failed=failed or not result.erros.is_empty()
        print(path," ",JSON.stringify(result))
    quit(1 if failed else 0)
