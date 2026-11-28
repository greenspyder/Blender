extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
    var game=load("res://gameplay/main.tscn").instantiate()
    root.add_child(game)
    game.cloth.set_quality(0)
    for i in 150:await physics_frame
    var w=game.cloth.worn
    var shapes=game.cloth.collision_shapes()
    var start:int=w.skipped_steps
    for i in 500:w.step(1./120.,shapes)
    var skipped:int=w.skipped_steps
    print("Passos pulados com corpo estático: ",skipped-start)
    var changed:Array=shapes.duplicate(true)
    changed[0].transform.origin.x+=.01
    w.step(1./120.,changed)
    print("Salto após deslocar colisor: ",w.skipped_steps-skipped)
    var ok:bool=skipped>start and w.skipped_steps==skipped
    game.free()
    quit(0 if ok else 1)
