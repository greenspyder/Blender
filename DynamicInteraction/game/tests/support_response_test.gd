extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
    var errors:=[]
    for profile in load("res://gameplay/ui/characters.tres").characters:
        var g=load("res://gameplay/main.tscn").instantiate()
        g.profile=profile
        g.character_catalog=g.character_catalog.duplicate(true)
        g.character_catalog.characters.assign([profile])
        root.add_child(g)
        for i in 140:await physics_frame
        var steps:int=g.core.support_response.steps
        var peak:=0.
        var lift:=0.
        var speed:float=sqrt(g.core.leg*g.core.gravity)*.50
        for body in g.core.bodies.values():body.apply_central_impulse(Vector3.RIGHT*speed*body.mass)
        for i in 180:
            await physics_frame
            peak=maxf(peak,g.core.support_response.brace)
            for offset in g.core.support_response.feet.values():lift=maxf(lift,offset.y)
        print(profile.character_id," · passos ",g.core.support_response.steps-steps," · proteção ",peak," · apoios finais ",g.core.active_support," · altura pelve/perna ",g.core.bodies.pelvis.global_position.y/g.core.leg)
        if g.core.support_response.steps==steps or peak<=0. or lift<.08 or not g.core.com.is_finite() or "foot_l" not in g.core.active_support or "foot_r" not in g.core.active_support:errors.append(profile.character_id)
        g.free()
    print("Perturbação e apoios · ",errors)
    quit(int(not errors.is_empty()))
