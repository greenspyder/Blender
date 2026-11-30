extends SceneTree
## Mesmo protocolo para a base e a entrega. Usar 120 ticks/s e --fixed-fps 120.
func _initialize()->void:call_deferred("run")

func run()->void:
    for profile in load("res://gameplay/ui/characters.tres").characters:
        var g=load("res://gameplay/main.tscn").instantiate()
        g.profile=profile
        g.character_catalog=g.character_catalog.duplicate(true)
        g.character_catalog.characters.assign([profile])
        root.add_child(g)
        for i in 180:await physics_frame
        g.select_move(4)
        var single:=0
        var samples:Array[int]=[]
        for i in 160:
            await physics_frame
            var left:bool="foot_l" in g.core.active_support
            var right:bool="foot_r" in g.core.active_support
            if left!=right:single+=1
            samples.append(g.tick_us)
        g.select_move(0)
        for i in 180:await physics_frame
        for body in g.core.bodies.values():
            body.apply_central_impulse(Vector3.RIGHT*.50*sqrt(g.core.leg*g.core.gravity)*body.mass)
        for i in 180:await physics_frame
        samples.sort()
        print("%s | unilateral %d/160 | controle mediano %.3f ms, p95 %.3f ms | apoios finais %s"%[profile.character_id,single,samples[80]*.001,samples[152]*.001,g.core.active_support])
        g.free()
    quit()
