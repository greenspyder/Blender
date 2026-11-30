extends SceneTree
## Exporta a cena já refinada com cabelo, texturas, morphs e esqueleto em um GLB.
func _initialize()->void:call_deferred("run")
func run()->void:
    var args:=OS.get_cmdline_user_args()
    if args.size()!=1:quit(2);return
    var model:=preload("res://assets/buburosto.glb").instantiate()
    var document:=GLTFDocument.new()
    var state:=GLTFState.new()
    var error:=document.append_from_scene(model,state)
    if error==OK:error=document.write_to_filesystem(state,args[0])
    model.free()
    quit(error)
