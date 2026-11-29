extends SceneTree
const Validator=preload("res://rig/character_validator.gd")
const Rose=preload("res://rig/rose_131.tres")
var failures:=PackedStringArray()

func _initialize()->void:call_deferred("run")

func inspect(profile)->Dictionary:
    var instance=profile.model.instantiate()
    root.add_child(instance)
    var result:=Validator.prepare(instance,profile,true)
    instance.free()
    return result

func check(ok:bool,label_:String)->void:
    if not ok:failures.append(label_)

func run()->void:
    check(inspect(Rose).erros.is_empty(),"perfil real da Rosé")
    var values:Dictionary={"model_scale":0.0,"skeleton_path":NodePath("Inexistente"),"knee_limit":Vector2(100,10),"sole_half_width":-0.1,"mass_kg":-1.0,"textured_materials":{"Body":["Inexistente"]}}
    for field in values:
        var invalid=Rose.duplicate(true)
        invalid.set(field,values[field])
        check(not inspect(invalid).erros.is_empty(),str(field))
    var invalid=Rose.duplicate(true)
    invalid.bones["chest"]="ausente"
    check(not inspect(invalid).erros.is_empty(),"papel obrigatório")
    var scaled=Rose.duplicate(true)
    scaled.model_scale=.85
    check(inspect(scaled).erros.is_empty(),"unidades convertidas e binds preservados")
    print("Validador · ",failures)
    quit(0 if failures.is_empty() else 1)
